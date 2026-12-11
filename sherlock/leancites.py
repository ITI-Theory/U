#!/usr/bin/env python3
"""leancites.py (ISS-177): every Lean declaration the papers name, with the labels and verbs around it.

Moves data only; sherlock/report/LowLevel.lean decides. For each paper and book (paper/soma/*/*.md, books/T-Theory/*/book-*.md), every backticked name
that is a declaration of paper/proofs (bld/sherlock/towers.json, `make -C sherlock towers`), matched by its full name
or its last component: the document and line, the declarations it may mean, the evidence labels of its paragraph,
the strong verbs of its sentence (proves, derives, shows, establishes, isomorphic, equivalent), and whether that
sentence negates or reports a refutation or calls something proved or verified, and whether its paragraph names
an axiom, an assumption, a placeholder or an open step (a writer discloses it in the next sentence as often as in
the same one). Writes bld/sherlock/leancites.json.
"""
from __future__ import annotations

import json
import re
from pathlib import Path

U = Path(__file__).resolve().parents[1]
TOWERS = U / "bld" / "sherlock" / "towers.json"
OUT = U / "bld" / "sherlock" / "leancites.json"
LABELS = ["kernel-verified", "derived-under-assumptions", "simulated", "empirical-result", "sourced", "interpretive",
          "open-hypothesis"]
VERBS = re.compile(r"\b(prove[sd]?|proving|derive[sd]?|deriving|shows?|showed|shown|establish(?:es|ed)?|"
                   r"isomorphic|isomorphism|equivalen(?:t|ce))\b", re.I)
PROVED = re.compile(r"\b(proved|proven|verified|kernel-checked|machine-checked|lean-checked|formally|"
                    r"theorem|QED)\b", re.I)
ASSUMED = re.compile(r"\b(axiom\w*|assum\w*|placeholder\w*|postulat\w*|open|sorry|conjectur\w*|hypothes\w*)\b", re.I)
NEGATION = re.compile(r"\b(refut\w*|not|no|never|fails?|failed|false|wrong|disprov\w*|without|rather than|instead of|"
                      r"cannot|weaker|stronger than)\b", re.I)


def paragraphs(lines: list[str]) -> list[tuple[int, str]]:
    out, start, buf = [], None, []
    for n, l in enumerate(lines, 1):
        if l.strip():
            if start is None:
                start = n
            buf.append(l)
        elif buf:
            out.append((start, " ".join(buf)))
            start, buf = None, []
    if buf:
        out.append((start, " ".join(buf)))
    return out


def main() -> None:
    towers = json.loads(TOWERS.read_text(encoding="utf-8"))
    full, short = set(), {}
    for t in towers["towers"]:
        for d in t["declarations"]:
            full.add(d["name"])
            short.setdefault(d["name"].split(".")[-1], []).append(d["name"])
    rows = []
    docs = sorted((U / "paper" / "soma").glob("*/*.md")) + sorted((U / "books" / "T-Theory").glob("*/book-*.md"))
    for f in docs:
        for n, p in paragraphs(f.read_text(encoding="utf-8").split("\n")):
            labels = [x for x in LABELS if f"`{x}`" in p]
            for s in re.split(r"(?<=[.;!?])\s+", p):
                for tok in re.findall(r"`([A-Za-z_][\w.'₀-₉]*)`", s):
                    if tok in LABELS:
                        continue
                    names = [tok] if tok in full else short.get(tok.split(".")[-1], [])
                    if names:
                        rows.append({"doc": str(f.relative_to(U)).replace("\\", "/"), "line": n, "token": tok,
                                     "names": names, "labels": labels,
                                     "verbs": sorted({v.lower() for v in VERBS.findall(s)}),
                                     "negated": bool(NEGATION.search(s)), "proved": bool(PROVED.search(s)),
                                     "assumed": bool(ASSUMED.search(p)), "sentence": s[:400]})
    OUT.write_text(json.dumps(rows, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(f"bld/sherlock/leancites.json: {len(rows)} citations of paper/proofs declarations in the papers and books")


if __name__ == "__main__":
    main()
