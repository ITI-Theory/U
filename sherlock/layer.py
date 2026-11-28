#!/usr/bin/env python3
"""layer.py (ISS-142 (5), (7): "why can't she ... extend t-theory herself ... let them query the model ... and MODIFY
T-THEORY"): a guest's layer of claims, written in a small language, compiled to Lean against the model, each claim's
state computed by the kernel like any other. The browser reads; this is the install's side (the VS Code extension's
terminal, Neovim, a shell).

    python sherlock/usc.py layer FILE.usc          compile and check; findings in compiler style, then the states
    python sherlock/usc.py layer FILE.usc --lean   only write the Lean (bld/layers/<Layer>.lean)

The language, a line each (# starts a comment):

    layer: a-practitioners-reading            the layer's name (letters, digits, dashes): first
    by: A. Practitioner                        who writes it (optional)
    claim memory-is-past: Old events shape the present response, never the future.
      rests-on: P10.retarded                   a model claim (its id, as in bld/usc/model.json): this claim stands
                                               or falls with it (its statement is that claim's statement)
      why: the retarded kernel is my reading of "the past is in the room"      (optional, kept with the claim)
    claim bilateral-recall: Bilateral attention during recall lowers the barrier for a while.
                                               no rests-on: the writer's own hypothesis, open until someone gives
                                               it a witness (a Lean proof, in the layer's Lean)

A layer never changes the model: it reads it. Its claims are its own layer (the V-model's layers: a guest's claims
are never mixed into the papers'), with the guest's own ids (`<layer>.<claim>`). Needs the model built (`lake build
TTheory`) and exported (`make -C sherlock export`, for the ids).
"""
from __future__ import annotations

import json
import re
import subprocess
import sys
from dataclasses import dataclass, field
from pathlib import Path

U = Path(__file__).resolve().parents[1]
MODEL = U / "bld" / "usc" / "model.json"
OUT = U / "bld" / "layers"
FINDINGS = U / "bld" / "sherlock" / "layer.txt"   # the last layer checked, for the editors' Problems
SLUG = re.compile(r"^[a-z0-9][a-z0-9-]{0,47}$")


@dataclass
class LClaim:
    id: str
    text: str
    line: int
    rests_on: str | None = None
    rests_line: int = 0
    why: str = ""


@dataclass
class Layer:
    name: str = ""
    by: str = ""
    claims: list[LClaim] = field(default_factory=list)


def parse(path: Path) -> tuple[Layer, list[str]]:
    """The layer and the findings (`path:line: error: ...`) its text breaks."""
    layer, errs = Layer(), []
    rel = path.as_posix()
    for n, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        line = raw.split("#", 1)[0].rstrip() if not raw.lstrip().startswith(("claim ",)) else raw.rstrip()
        if not line.strip():
            continue
        s = line.strip()
        if m := re.match(r"^layer:\s*(\S+)$", s):
            if layer.name:
                errs.append(f"{rel}:{n}: error: a second `layer:`; a file is one layer")
            elif not SLUG.match(m[1]):
                errs.append(f"{rel}:{n}: error: the layer's name `{m[1]}`: lowercase letters, digits and dashes")
            else:
                layer.name = m[1]
        elif m := re.match(r"^by:\s*(.+)$", s):
            layer.by = m[1].strip()
        elif m := re.match(r"^claim\s+(\S+?)\s*:\s*(.+)$", s):
            if not layer.name:
                errs.append(f"{rel}:{n}: error: `layer:` must come first")
            if not SLUG.match(m[1]):
                errs.append(f"{rel}:{n}: error: the claim's id `{m[1]}`: lowercase letters, digits and dashes")
            elif any(c.id == m[1] for c in layer.claims):
                errs.append(f"{rel}:{n}: error: the claim `{m[1]}` is already in this layer")
            layer.claims.append(LClaim(m[1], m[2].strip(), n))
        elif m := re.match(r"^rests-on:\s*(\S+)$", s):
            if not layer.claims or not raw[:1].isspace():
                errs.append(f"{rel}:{n}: error: `rests-on:` belongs under a claim, indented")
            else:
                layer.claims[-1].rests_on, layer.claims[-1].rests_line = m[1], n
        elif m := re.match(r"^why:\s*(.+)$", s):
            if not layer.claims or not raw[:1].isspace():
                errs.append(f"{rel}:{n}: error: `why:` belongs under a claim, indented")
            else:
                layer.claims[-1].why = m[1].strip()
        else:
            errs.append(f"{rel}:{n}: error: not a line of the layer language (layer:, by:, claim ID: TEXT, rests-on:, why:)")
    if not layer.name and not errs:
        errs.append(f"{rel}:1: error: no `layer:` line")
    return layer, errs


def lean_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def ident(slug: str) -> str:
    return "c_" + slug.replace("-", "_")


def module_name(slug: str) -> str:
    return "".join(p.capitalize() for p in slug.split("-"))


def compile_lean(layer: Layer, path: Path, names: dict[str, str]) -> tuple[str, list[str]]:
    rel = path.as_posix()
    errs = []
    mod = module_name(layer.name)
    L = ["/-", f"Generated by sherlock/layer.py from {rel}: the layer `{layer.name}`"
         + (f" by {layer.by}" if layer.by else "") + ". Do not edit; edit the layer.", "-/",
         "import TTheory", "", f"namespace Layers.{mod}", "", "open TTheory", ""]
    for c in layer.claims:
        cid = f"{layer.name}.{c.id}"
        doc = f"/-- {c.why} -/\n" if c.why else ""
        if c.rests_on:
            name = names.get(c.rests_on)
            if not name:
                near = [k for k in names if c.rests_on.split(".")[0] == k.split(".")[0]][:6]
                errs.append(f"{rel}:{c.rests_line}: error: `{c.rests_on}` is not a claim of the model"
                            + (f" (in {c.rests_on.split('.')[0]}: {', '.join(near)})" if near else ""))
                continue
            L += [f"{doc}def {ident(c.id)} : Claim where", f"  id := {lean_str(cid)}", f"  text := {lean_str(c.text)}",
                  f"  statement := {name}.statement", "",
                  f"instance [h : Witness {name}] : Witness {ident(c.id)} := .of h.proof",
                  f"instance [r : Refutation {name}] : Refutation {ident(c.id)} := .of r.disproof", ""]
        else:
            L += [f"/-- {c.id}: the writer's hypothesis, open until a witness is given. -/",
                  f"opaque {ident(c.id)}_holds : Prop", "",
                  f"{doc}def {ident(c.id)} : Claim where", f"  id := {lean_str(cid)}", f"  text := {lean_str(c.text)}",
                  f"  statement := {ident(c.id)}_holds", ""]
    ok = [c for c in layer.claims if not c.rests_on or c.rests_on in names]
    L += ["def claims : List Claim := [" + ", ".join(ident(c.id) for c in ok) + "]", "", "#status claims", "",
          f"end Layers.{mod}", ""]
    return "\n".join(L), errs


FOUND: list[str] = []


def emit(line: str = "") -> None:
    """A finding, printed and kept in bld/sherlock/layer.txt (the last layer checked) for the editors' Problems."""
    FOUND.append(line)
    print(line)
    FINDINGS.parent.mkdir(parents=True, exist_ok=True)
    FINDINGS.write_text("\n".join(FOUND) + "\n", encoding="utf-8", newline="\n")


def run(argv: list[str]) -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    if not argv:
        emit(__doc__)
        return 2
    path = Path(argv[0])
    if not path.exists():
        emit(f"{argv[0]}:1: error: no such layer file")
        return 1
    layer, errs = parse(path)
    if not MODEL.exists():
        errs.append(f"{path.as_posix()}:1: error: the model is not exported (make -C sherlock export)")
    for e in errs:
        emit(e)
    if errs:
        return 1
    names = {c["id"]: c["name"] for c in json.loads(MODEL.read_text(encoding="utf-8"))["claims"] if c.get("name")}
    lean, errs = compile_lean(layer, path, names)
    for e in errs:
        emit(e)
    OUT.mkdir(parents=True, exist_ok=True)
    out = OUT / f"{module_name(layer.name)}.lean"
    out.write_text(lean, encoding="utf-8", newline="\n")
    if errs or "--lean" in argv:
        emit(f"layer {layer.name}: {len(layer.claims)} claims -> {out.relative_to(U).as_posix()}")
        return 1 if errs else 0
    r = subprocess.run(["lake", "env", "lean", str(out.relative_to(U))], cwd=U, capture_output=True, text=True,
                       encoding="utf-8", errors="replace")
    text = r.stdout + r.stderr
    # `<layer>.<claim> [state]: text`, one line each; a state may itself hold brackets ("kernel-verified in [X]")
    states = dict(re.findall(rf"^{re.escape(layer.name)}\.([a-z0-9-]+) \[(.+?)\]: ", text, re.M))
    lean_errors = [l for l in text.splitlines() if ": error" in l]
    for l in lean_errors:
        emit(f"{path.as_posix()}:1: error: in the compiled Lean: {l.split(': error', 1)[1].lstrip(':').strip()[:300]}")
    rel = path.as_posix()
    for c in layer.claims:
        st = states.get(c.id, "not compiled")
        kind = "error" if st.startswith(("refuted", "inconsistent", "not compiled")) else "warning" if st.startswith(("open", "frontier")) else "note"
        emit(f"{rel}:{c.line}: {kind}: {c.id} [{st}]" + (f" (rests on {c.rests_on})" if c.rests_on else " (your hypothesis)"))
    # the layer as data, for the browser (read-only: the hall's map lists it; `appaudit.py hall` gathers bld/layers)
    (OUT / f"{module_name(layer.name)}.json").write_text(json.dumps({
        "layer": layer.name, "by": layer.by, "file": rel,
        "claims": [{"id": c.id, "text": c.text, "rests_on": c.rests_on, "state": states.get(c.id, "not compiled"), "line": c.line}
                   for c in layer.claims]}, ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")
    tally = re.search(r"^\d+ kernel-verified,.*$", text, re.M)
    emit(f"layer {layer.name}: {tally[0] if tally else 'no #status line'}")
    return 1 if lean_errors or r.returncode else 0


if __name__ == "__main__":
    raise SystemExit(run(sys.argv[1:]))
