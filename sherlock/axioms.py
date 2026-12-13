#!/usr/bin/env python3
"""axioms.py (ISS-141): the programme's axioms as data, for the chapter on them (docs/AXIOMS.md, make -C sherlock axioms).

For every axiom of paper/proofs (bld/sherlock/towers.json, `make -C sherlock towers`) and every named assumption of
paper/FieldAxioms.lean (as Lean lists them: TTLib/Tools/Axioms.lean writes bld/sherlock/field-axioms.json; no
pattern here decides what an axiom is): what it says (its statement, its own docstring), where it is, which documents name it, and
what rests on it: the Lean declarations whose proofs use it (the towers' own_axioms) and the model's claims whose
computed state names it (bld/usc/model.json). Writes bld/sherlock/axioms.json; lib/format/axioms.lua lays it out.
Nothing is judged here: an axiom that asserts only True is marked as the towers mark it.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

U = Path(__file__).resolve().parents[1]
TOWERS = U / "bld" / "sherlock" / "towers.json"
MODEL = U / "bld" / "usc" / "model.json"
OUT = U / "bld" / "sherlock" / "axioms.json"
FIELD = U / "bld" / "sherlock" / "field-axioms.json"  # written by Lean: TTLib/Tools/Axioms.lean


def docstring(source: str, line: int) -> str:
    """The /-- ... -/ just above a declaration's line (1-based), flattened."""
    lines = source.splitlines()[: max(0, line - 1)]
    text = "\n".join(lines).rstrip()
    start, end = text.rfind("/--"), text.rfind("-/")
    # the doc comment must end where the declaration begins, and be one comment (no other one closed inside it)
    if start < 0 or end < start or text.find("-/", start) != end or re.sub(r"@\[[^\]]*\]", "", text[end + 2:]).strip():
        return ""  # the nearest doc comment belongs to something else
    return re.sub(r"\s+", " ", text[start + 3:end]).strip()


def documents() -> dict[Path, str]:
    fs = list((U / "paper" / "soma").glob("*/*.md")) + list((U / "books" / "T-Theory").glob("**/*.md")) + list((U / "Part2" / "book").glob("**/*.md"))
    return {f: f.read_text(encoding="utf-8", errors="replace") for f in fs
            if not re.search(r"\.(de|fr|it|es)\.md$", f.name) and "OBSOLETE" not in str(f)}


def main() -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    if not TOWERS.exists():
        print("axioms: no towers (make -C sherlock towers)")
        return 1
    towers = json.loads(TOWERS.read_text(encoding="utf-8"))
    claims = json.loads(MODEL.read_text(encoding="utf-8"))["claims"] if MODEL.exists() else []
    docs = documents()
    rows = []
    decls = [(t, d) for t in towers["towers"] for d in t["declarations"]]
    for t, d in decls:
        if d.get("kind") != "axiom":
            continue
        src = (U / t["file"]).read_text(encoding="utf-8") if (U / t["file"]).exists() else ""
        rows.append({"name": d["name"], "kind": "axiom", "module": t["module"], "file": t["file"], "line": d.get("line", 0),
                     "statement": d.get("statement", ""), "doc": docstring(src, d.get("line", 0)),
                     "trivial": bool(d.get("trivial")) or bool(re.fullmatch(r"(∀[^,]*,\s*)?True", d.get("statement", "").strip())),
                     "lean": sorted(x["name"] for _, x in decls if d["name"] in (x.get("own_axioms") or []) and x["name"] != d["name"])})
    if not FIELD.exists():
        print("axioms: no field-axioms.json (lake env lean TTLib/Tools/Axioms.lean: Lean lists FieldAxioms' axioms)")
        return 1
    for a in json.loads(FIELD.read_text(encoding="utf-8"))["axioms"]:
        rows.append({"name": a["name"], "kind": "assumption", "module": "FieldAxioms", "file": "paper/FieldAxioms.lean",
                     "line": a["line"], "statement": re.sub(r"\s+", " ", a["statement"]).strip(),
                     "doc": re.sub(r"\s+", " ", a["doc"]).strip(), "trivial": False, "lean": sorted(a["lean"])})
    for r in rows:
        short = r["name"].split(".")[-1]
        r["claims"] = sorted(c["id"] for c in claims if re.search(rf"(?<![\w]){re.escape(short)}(?![\w])", c.get("state", "")))
        r["cited"] = sorted(f.relative_to(U).as_posix() for f, text in docs.items() if f"`{short}`" in text or f"{short}`" in text
                            or re.search(rf"(?<![\w]){re.escape(short)}(?![\w])", text) and len(short) > 12)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps({"towers_commit": towers.get("commit", ""), "axioms": rows}, ensure_ascii=False, indent=1) + "\n",
                   encoding="utf-8", newline="\n")
    print(f"axioms: {sum(r['kind'] == 'axiom' for r in rows)} axioms in paper/proofs, {sum(r['kind'] == 'assumption' for r in rows)} "
          f"named assumptions in FieldAxioms; {sum(bool(r['claims'] or r['lean']) for r in rows)} carry something -> "
          f"{OUT.relative_to(U).as_posix()}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
