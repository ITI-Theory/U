#!/usr/bin/env python3
"""layer.py (ISS-142 (5), (7): "why can't she ... extend t-theory herself ... let them query the model ... and MODIFY
T-THEORY"): a guest's layer of claims, written in a small language, compiled to Lean against the model, each claim's
state computed by the kernel like any other. The browser reads; this is the install's side (the VS Code extension's
terminal, Neovim, a shell).

    python sherlock/usc.py layer FILE.usc          compile and check; findings in compiler style, then the states
    python sherlock/usc.py layer FILE.usc --lean   only write the Lean (bld/layers/<Layer>.lean)
    python sherlock/layer.py --check               the compiler on a layer of every kind (make -C sherlock layer-check)

The language, a line each (# starts a comment):

    layer: a-practitioners-reading            the layer's name (letters, digits, dashes): first
    by: A. Practitioner                        who writes it (optional)
    claim memory-is-past: Old events shape the present response, never the future.
      rests-on: P10.retarded                   a model claim (its id, as in bld/usc/model.json): this claim stands
                                               or falls with it (its statement is that claim's statement)
      why: the retarded kernel is my reading of "the past is in the room"      (optional, kept with the claim)
    claim bilateral-recall: Bilateral attention during recall lowers the barrier for a while.
                                               no rests-on: the writer's own hypothesis, open until someone gives
                                               it a witness:
    claim two-pokes: The second of two equal pokes lands on a changed field.
      states: ∀ a b : Nat, 0 < b → a < a + b   what the claim says, in Lean over the model (`open TTheory`)
      proof: by intro a b h; omega             its witness, a Lean term or `by` tactics: the kernel checks it
                                               (kernel-verified; through sorry: frontier; on extra axioms:
                                               derived under assumptions); `states:` with no proof: open
      disproof: by ...                         or a proof of its negation: refuted (both: inconsistent)
    The Lean lines (states, proof, disproof) take no `#` comments; a Lean error is reported at its line here.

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
    states: str = ""
    states_line: int = 0
    proof: str = ""
    proof_line: int = 0
    disproof: str = ""
    disproof_line: int = 0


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
        line = raw.split("#", 1)[0].rstrip() if not raw.lstrip().startswith(("claim ",) + LEAN_KEYS) else raw.rstrip()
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
        elif m := re.match(r"^(states|proof|disproof):\s*(.+)$", s):
            key = m[1]
            if not layer.claims or not raw[:1].isspace():
                errs.append(f"{rel}:{n}: error: `{key}:` belongs under a claim, indented")
            elif getattr(layer.claims[-1], key):
                errs.append(f"{rel}:{n}: error: a second `{key}:` for `{layer.claims[-1].id}` (one line each)")
            else:
                setattr(layer.claims[-1], key, m[2].strip())
                setattr(layer.claims[-1], f"{key}_line", n)
        elif m := re.match(r"^why:\s*(.+)$", s):
            if not layer.claims or not raw[:1].isspace():
                errs.append(f"{rel}:{n}: error: `why:` belongs under a claim, indented")
            else:
                layer.claims[-1].why = m[1].strip()
        else:
            errs.append(f"{rel}:{n}: error: not a line of the layer language (layer:, by:, claim ID: TEXT, rests-on:, "
                        "states:, proof:, disproof:, why:)")
    if not layer.name and not errs:
        errs.append(f"{rel}:1: error: no `layer:` line")
    for c in layer.claims:
        if c.rests_on and (c.states or c.proof or c.disproof):
            errs.append(f"{rel}:{c.states_line or c.proof_line or c.disproof_line}: error: `{c.id}` rests on a model claim: "
                        "it stands or falls with it, so it takes no statement or proof of its own")
        elif (c.proof or c.disproof) and not c.states:
            errs.append(f"{rel}:{c.proof_line or c.disproof_line}: error: a proof of `{c.id}` needs what it proves: "
                        "a `states:` line")
    return layer, errs


LEAN_KEYS = ("states:", "proof:", "disproof:")


def lean_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def ident(slug: str) -> str:
    return "c_" + slug.replace("-", "_")


def module_name(slug: str) -> str:
    return "".join(p.capitalize() for p in slug.split("-"))


def compile_lean(layer: Layer, path: Path, names: dict[str, str], where: dict[int, int] | None = None) -> tuple[str, list[str]]:
    """The layer's Lean, and findings; `where` (if given) is filled with each generated line's layer line, so a
    Lean error lands where it was written."""
    rel = path.as_posix()
    errs = []
    where = where if where is not None else {}
    mod = module_name(layer.name)
    L = ["/-", f"Generated by sherlock/layer.py from {rel}: the layer `{layer.name}`"
         + (f" by {layer.by}" if layer.by else "") + ". Do not edit; edit the layer.", "-/",
         "import TTheory", "", f"namespace Layers.{mod}", "", "open TTheory", ""]

    def next_line() -> int:  # the generated line the next entry of L starts on (an entry may hold newlines)
        return sum(s.count("\n") + 1 for s in L) + 1
    for c in layer.claims:
        cid = f"{layer.name}.{c.id}"
        where[next_line()] = c.line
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
        elif c.states:
            # the writer's own statement, and her witness or refutation, stated as she wrote it (so her tactics see
            # her proposition, not the claim's field): the kernel decides
            L += [f"{doc}def {ident(c.id)} : Claim where", f"  id := {lean_str(cid)}", f"  text := {lean_str(c.text)}"]
            where[next_line()] = c.states_line
            L += [f"  statement := ({c.states})", ""]
            if c.proof:
                where[next_line()] = c.proof_line
                L += [f"theorem {ident(c.id)}_witness : ({c.states}) :=", f"  {c.proof}",
                      f"instance : Witness {ident(c.id)} := .of {ident(c.id)}_witness", ""]
            if c.disproof:
                where[next_line()] = c.disproof_line
                L += [f"theorem {ident(c.id)}_refutation : ¬ ({c.states}) :=", f"  {c.disproof}",
                      f"instance : Refutation {ident(c.id)} := .of {ident(c.id)}_refutation", ""]
        else:
            L += [f"/-- {c.id}: the writer's hypothesis, open until a witness is given. -/",
                  f"opaque {ident(c.id)}_holds : Prop", "",
                  f"{doc}def {ident(c.id)} : Claim where", f"  id := {lean_str(cid)}", f"  text := {lean_str(c.text)}",
                  f"  statement := {ident(c.id)}_holds", ""]
    ok = [c for c in layer.claims if not c.rests_on or c.rests_on in names]
    where[next_line()] = 1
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
    where: dict[int, int] = {}
    lean, errs = compile_lean(layer, path, names, where)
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
    lean_errors = [l for l in text.splitlines() if re.search(r":\d+:\d+: error", l)]
    for l in lean_errors:
        at = re.search(r":(\d+):\d+: error", l)
        gen = int(at[1]) if at else 0
        line = next((where[k] for k in sorted(where, reverse=True) if k <= gen), 1)
        emit(f"{path.as_posix()}:{line}: error: in the Lean: {l.split(': error', 1)[1].lstrip(':').strip()[:300]}")
    rel = path.as_posix()
    for c in layer.claims:
        st = states.get(c.id, "not compiled")
        kind = "error" if st.startswith(("refuted", "inconsistent", "not compiled")) else "warning" if st.startswith(("open", "frontier")) else "note"
        emit(f"{rel}:{c.line}: {kind}: {c.id} [{st}]" + (f" (rests on {c.rests_on})" if c.rests_on else " (your statement)" if c.states else " (your hypothesis)"))
    # the layer as data, for the browser (read-only: the hall's map lists it; `appaudit.py hall` gathers bld/layers)
    (OUT / f"{module_name(layer.name)}.json").write_text(json.dumps({
        "layer": layer.name, "by": layer.by, "file": rel,
        "claims": [{"id": c.id, "text": c.text, "rests_on": c.rests_on, "state": states.get(c.id, "not compiled"), "line": c.line}
                   for c in layer.claims]}, ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")
    tally = re.search(r"^\d+ kernel-verified,.*$", text, re.M)
    emit(f"layer {layer.name}: {tally[0] if tally else 'no #status line'}")
    return 1 if lean_errors or r.returncode else 0


CHECK_LAYER = """layer: layer-check
by: sherlock/layer.py --check
claim proved: A sum grows.
  states: ∀ a b : Nat, 0 < b → a < a + b
  proof: by intro a b h; omega
claim stated: Stated, not yet proved.
  states: ∀ n : Nat, n ≤ n * n
claim sketched: Proved through sorry.
  states: 1 + 1 = 2
  proof: sorry
claim refuted: Refuted by its writer.
  states: 2 + 2 = 5
  disproof: by decide
claim broken: A proof that does not prove it.
  states: 2 + 2 = 4
  proof: by exact rfl.symm.trans (by decide : 3 = 3)
claim rests: As the model says.
  rests-on: {rests}
claim hypothesis: The writer's own, with no statement.
"""


def check() -> int:
    """The layer compiler on a layer of every kind (make -C sherlock layer-check): the states the kernel computes,
    a Lean error at the layer line it came from, and the language's own errors. One Lean process."""
    sys.stdout.reconfigure(encoding="utf-8")
    failed = 0

    def ok(cond: bool, what: str) -> None:
        nonlocal failed
        print(("ok   " if cond else "FAIL ") + what)
        failed += 0 if cond else 1
    tmp = OUT / "check"
    tmp.mkdir(parents=True, exist_ok=True)
    bad = tmp / "bad.usc"
    bad.write_text("layer: bad\nclaim a: A.\n  proof: by trivial\nclaim b: B.\n  rests-on: P10.retarded\n  states: True\n",
                   encoding="utf-8", newline="\n")
    _, errs = parse(bad)
    ok(any(":3: error: a proof of `a` needs what it proves" in e for e in errs), "a proof with no statement: refused at its line")
    ok(any(":6: error: `b` rests on a model claim" in e for e in errs), "a statement on a claim that rests on the model: refused")
    names = {c["id"]: c["name"] for c in json.loads(MODEL.read_text(encoding="utf-8"))["claims"] if c.get("name")}
    rests = "P10.retarded" if "P10.retarded" in names else next(iter(names))
    src = tmp / "layer-check.usc"
    src.write_text(CHECK_LAYER.format(rests=rests), encoding="utf-8", newline="\n")
    FOUND.clear()
    code = run([str(src.relative_to(U))])
    found = {re.match(r".*?:(\d+): \w+: (\S+) \[(.+?)\]", f).group(2): f for f in FOUND if re.match(r".*?:\d+: \w+: \S+ \[", f)}
    state = lambda cid: re.search(r"\[(.+?)\]", found.get(cid, "[none]"))[1]
    ok(state("proved") == "kernel-verified", f"her proof: {state('proved')}")
    ok(state("stated") == "open", f"stated, no proof: {state('stated')}")
    ok(state("sketched").startswith("frontier"), f"through sorry: {state('sketched')}")
    ok(state("refuted").startswith("refuted"), f"her disproof: {state('refuted')}")
    ok(state("hypothesis") == "open", f"a hypothesis with no statement: {state('hypothesis')}")
    ok(state("rests") not in ("none", "not compiled"), f"resting on {rests}: {state('rests')}")
    broken_line = CHECK_LAYER.splitlines().index("  proof: by exact rfl.symm.trans (by decide : 3 = 3)") + 1
    ok(any(f"layer-check.usc:{broken_line}: error: in the Lean:" in f for f in FOUND), f"a Lean error at its layer line ({broken_line})")
    ok(code == 1, "a Lean error fails the check")
    print("layer check: PASS" if not failed else f"layer check: {failed} FAILED")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(check() if sys.argv[1:] == ["--check"] else run(sys.argv[1:]))
