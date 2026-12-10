#!/usr/bin/env python3
"""aff.py (ISS-141): check every affidavit (`.aff`, beside its document, in U and Dist) and report them.

    python sherlock/aff.py            # make -C sherlock aff: build every .aff, then the reports
    python sherlock/aff.py --list     # the .aff files and their modules
    python sherlock/aff.py ID ...     # only these affidavits (by id), no reports

The language is Lean (sherlock/Affidavits/DSL.lean); this script only moves files (AI → Python, I/O): each
`<doc>.aff` is written as the module `AffDocs.<id>` (bld/sherlock/aff/AffDocs/, its `uses` lines as imports, one
line above the .aff's own lines) and built one module at a time (`lake build`, at most one Lean process), so an
unchanged affidavit is not checked again. Errors are shown at the .aff's own line. Then
sherlock/report/Affidavits.lean reads every record and writes bld/sherlock/affidavits.md, values.md, palace.json
and bld/usc/affidavits.json.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
from pathlib import Path

U = Path(__file__).resolve().parents[1]
REPOS = {"U": U, "Dist": U.parent / "Dist"}
OUT = U / "bld" / "sherlock" / "aff"
HEAD = re.compile(r'^affidavit\s+"([^"]+)"', re.M)


def files() -> list[tuple[str, Path]]:
    """Every .aff (committed or new, not ignored) in U and Dist: (repo-relative path for messages, file)."""
    found = []
    for name, root in REPOS.items():
        if not root.exists():
            continue
        r = subprocess.run(["git", "ls-files", "-co", "--exclude-standard", "*.aff"], cwd=root, capture_output=True,
                           text=True, encoding="utf-8", check=True)
        for rel in r.stdout.split():
            if ".OBSOLETE" in rel or rel.endswith(".symbolic.aff"):  # an affidavit Lean wrote out in symbols (examples/)
                continue
            shown = rel if name == "U" else f"../{name}/{rel}"
            found.append((shown, root / rel))
    return found


def module(text: str) -> str:
    m = HEAD.search(text)
    if not m:
        raise ValueError("no `affidavit \"id\" ...` line")
    return "AffDocs." + re.sub(r"[^A-Za-z0-9_]", "_", m.group(1))


def wrap(text: str) -> str:
    uses = [m for line in text.splitlines() if line.startswith("uses ") for m in line[5:].split()]
    body = "\n".join("-- " + l if l.startswith("uses ") else l for l in text.splitlines())
    return " ".join(["import Affidavits.DSL"] + [f"import {m}" for m in uses]) + "\n" + body + "\n"


def write(path: Path, text: str) -> None:
    if not path.exists() or path.read_text(encoding="utf-8") != text:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8", newline="\n")


def lake(args: list[str]) -> subprocess.CompletedProcess:
    env = dict(os.environ, LEAN_NUM_THREADS=os.environ.get("LEAN_NUM_THREADS", "2"))
    return subprocess.run(["lake", *args], cwd=U, env=env, capture_output=True, text=True, encoding="utf-8",
                          errors="replace")


def main(argv: list[str]) -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    mods: dict[str, str] = {}
    for shown, f in files():
        m = module(f.read_text(encoding="utf-8"))
        if m in mods:
            print(f"{shown}:1: error: the id of {mods[m]} again")
            return 1
        mods[m] = shown
        write(OUT / (m.replace(".", "/") + ".lean"), wrap(f.read_text(encoding="utf-8")))
    if "--list" in argv:
        for m, shown in sorted(mods.items()):
            print(f"{m}  {shown}")
        return 0
    for stale in (OUT / "AffDocs").glob("*.lean"):
        if f"AffDocs.{stale.stem}" not in mods:
            stale.unlink()
    write(OUT / "AffDocs.lean", "".join(f"import {m}\n" for m in sorted(mods)))
    r = lake(["build", "Affidavits", "TTLib.Observations"])
    if r.returncode:
        print((r.stdout + r.stderr)[-3000:])
        return 1
    only = {"AffDocs." + re.sub(r"[^A-Za-z0-9_]", "_", a) for a in argv if not a.startswith("--")}
    todo = sorted((m, shown) for m, shown in mods.items() if not only or m in only)
    failed = 0
    for n, (m, shown) in enumerate(todo, 1):
        r = lake(["build", m])
        out = r.stdout + r.stderr
        wrapper = re.escape(str(Path("bld/sherlock/aff") / (m.replace(".", "/") + ".lean")).replace("\\", "/"))
        msgs = []
        for line in out.splitlines():
            line = line.replace("\\", "/")
            hit = re.search(rf"(?:[A-Za-z]:)?[^ ]*{wrapper}:(\d+):(\d+): (.*)", line)
            if hit and line.startswith("error"):
                msgs.append(f"{shown}:{int(hit.group(1)) - 1}:{hit.group(2)}: error: {hit.group(3)}")
            elif hit is None and line.startswith("info:") and "quotes found" in line:
                msgs.append(f"{shown}: {line[5:].strip()}")
        if r.returncode:
            failed += 1
            print("\n".join(msgs or [l for l in out.splitlines() if "error" in l][:10]) or out[-2000:])
        else:
            print(f"[{n}/{len(todo)}] {shown}", flush=True)
    if failed:
        print(f"aff: {failed} of {len(todo)} affidavits fail")
        return 1
    if only:
        return 0
    r = lake(["build", "AffDocs"])
    if r.returncode:
        print((r.stdout + r.stderr)[-3000:])
        return 1
    r = lake(["env", "lean", "sherlock/report/Affidavits.lean"])
    print((r.stdout + r.stderr).strip())
    return r.returncode


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
