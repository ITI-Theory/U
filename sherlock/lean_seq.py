#!/usr/bin/env python3
"""lean_seq.py (ISS-141): build the Lean model one module at a time, in dependency order, so at most one Lean
process runs (`lake build TTLib` runs modules in parallel and Lake has no jobs limit; the house rule is at most
two Lean processes, so another build or the judge can run beside this one).

    python sherlock/lean_seq.py                    every TTLib module (make lean-seq)
    python sherlock/lean_seq.py TTLib.Papers.P11 ...    those, and everything that imports them (after a change)
    python sherlock/lean_seq.py --plan [...]       the order only

Each module is built after its imports, so each `lake build <module>` compiles that one module. Times and results
go to bld/lean-seq.log; the first failure stops the run and is shown.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import time
from pathlib import Path

U = Path(__file__).resolve().parents[1]
LOG = U / "bld" / "lean-seq.log"
IMPORT = re.compile(r"^import\s+(.+)$", re.M)
# Tools run on demand with `lake env lean FILE`, never built here: their work runs at compile time (Axioms: the
# kernel census, about nine minutes).
ON_DEMAND = {"TTLib.Tools.Axioms"}


def modules() -> dict[str, set[str]]:
    """Every TTLib module and the TTLib modules it imports."""
    out = {}
    for f in (U / "TTLib").rglob("*.lean"):
        name = ".".join(f.relative_to(U).with_suffix("").parts)
        if name in ON_DEMAND:
            continue
        text = f.read_text(encoding="utf-8")
        head = text.split("\nnamespace", 1)[0]
        out[name] = {m for line in IMPORT.findall(head) for m in line.split() if m.startswith("TTLib")}
    root = U / "TTLib.lean"
    if root.exists():
        out["TTLib"] = {m for line in IMPORT.findall(root.read_text(encoding="utf-8")) for m in line.split() if m.startswith("TTLib")}
    return out


def order(graph: dict[str, set[str]], wanted: set[str] | None = None) -> list[str]:
    """Imports first; with `wanted`, only those modules and the ones that (transitively) import them."""
    if wanted:
        users = {m: {k for k, deps in graph.items() if m in deps} for m in graph}
        keep, todo = set(), list(wanted)
        while todo:
            m = todo.pop()
            if m in keep or m not in graph:
                continue
            keep.add(m)
            todo.extend(users[m])
    else:
        keep = set(graph)
    done, out = set(), []

    def visit(m: str, path: tuple = ()) -> None:
        if m in done or m not in graph:
            return
        if m in path:
            raise ValueError(f"an import cycle: {' -> '.join(path + (m,))}")
        for d in sorted(graph[m]):
            visit(d, path + (m,))
        done.add(m)
        if m in keep:
            out.append(m)

    for m in sorted(graph):
        visit(m)
    return out


def main(argv: list[str]) -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    plan_only = "--plan" in argv
    wanted = {a for a in argv if not a.startswith("--")}
    graph = modules()
    unknown = wanted - set(graph)
    if unknown:
        print(f"lean-seq: not TTLib modules: {', '.join(sorted(unknown))}")
        return 2
    seq = order(graph, wanted or None)
    if plan_only:
        print("\n".join(seq))
        print(f"lean-seq: {len(seq)} modules")
        return 0
    LOG.parent.mkdir(parents=True, exist_ok=True)
    env = dict(os.environ, LEAN_NUM_THREADS=os.environ.get("LEAN_NUM_THREADS", "2"))
    with LOG.open("w", encoding="utf-8") as log:
        log.write(f"start {time.strftime('%H:%M:%S')}, {len(seq)} modules\n")
        for n, m in enumerate(seq, 1):
            t0 = time.time()
            r = subprocess.run(["lake", "build", m], cwd=U, env=env, capture_output=True, text=True, encoding="utf-8", errors="replace")
            out_lines = (r.stdout + r.stderr).strip().splitlines()
            last = [l for l in out_lines if re.search(r"Build completed|error", l)][-1:] or out_lines[-1:] or [""]
            line = f"[{n}/{len(seq)}] {m} {time.time() - t0:.0f}s {last[0]}"
            print(line, flush=True)
            log.write(line + "\n")
            log.flush()
            if r.returncode:
                errors = [l for l in (r.stdout + r.stderr).splitlines() if "error" in l][:8]
                log.write("STOPPED\n" + "\n".join(errors) + "\n")
                print("STOPPED\n" + "\n".join(errors))
                return 1
        log.write(f"end {time.strftime('%H:%M:%S')}\n")
    print(f"lean-seq: {len(seq)} modules built, one at a time")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
