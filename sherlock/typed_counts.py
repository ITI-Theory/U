"""typed_counts.py (ISS-141 box 17): counts typed in the documents, as candidates for Lean to decide.

    python sherlock/typed_counts.py      # -> bld/sherlock/typed-counts.json; then sherlock/report/TypedCounts.lean decides

A typed count is a number (digits or words) written before something the model counts: "21 levels", "twenty steps",
"61 orders of magnitude", "the 20-scale map". The documents should cite TTLib's value instead (`{{Val levels}}`), so a
count cannot drift. Python only finds the candidates (with the words around them that may name another model, such as
the Field Atlas's thirty-one); TTLib/Lean decides each one (sherlock/report/TypedCounts.lean). Skipped: front matter,
code, math, and the macros themselves.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

U = Path(__file__).resolve().parents[1]
OUT = U / "bld" / "sherlock" / "typed-counts.json"

WORDS = {w: n for n, w in enumerate(
    "zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen "
    "eighteen nineteen twenty".split())}
WORDS.update({"thirty": 30, "forty": 40, "fifty": 50, "sixty": 60})
NUMBER = r"(?P<n>\d{1,3}|(?:twenty|thirty|forty|fifty|sixty)(?:-(?:one|two|three|four|five|six|seven|eight|nine))?|" \
         r"zero|one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|thirteen|fourteen|fifteen|sixteen|" \
         r"seventeen|eighteen|nineteen|twenty)"
NOUN = r"(?P<noun>levels?|scales?|steps|scale[- ]levels|decades|orders of magnitude|sectors|paths|papers|modes|books|" \
       r"dimensions|movements|equations)"
# not after ":" either: a cross-reference label (@ch:eleven-dimensions) is an identifier, not prose
COUNT = re.compile(r"(?<![\w.$\\{/:-])" + NUMBER + r"(?:[- ]|\s+)" + r"(?:(?:named|scale|emotional|affective|domain)\s+)?"
                   + NOUN + r"\b", re.I)
MODEL = re.compile(r"Field Atlas|the Atlas|Atlas's|catalogue|canonical|branch|River Film|BRECVEMA|BFSS|M-theory|"
                   r"heptad|the film|the paper's|of P\d+|Penrose", re.I)


# a dated sentence reports its time's count (history), not today's: "On 12 October 2026 the programme had 24 papers"
DATED = re.compile(r"\b(19|20)\d\d\b|\b(January|February|March|April|May|June|July|August|September|October|"
                   r"November|December)\b")


def value(word: str) -> int:
    w = word.lower()
    if w.isdigit():
        return int(w)
    if "-" in w:
        tens, unit = w.split("-")
        return WORDS[tens] + WORDS[unit]
    return WORDS[w]


def documents() -> list[Path]:
    roots = [U / "paper" / "soma", U / "books" / "T-Theory", U / "Part2" / "book", U / "web"]
    out = []
    for r in roots:
        for f in sorted(r.rglob("*.md")):
            rel = f.relative_to(U).as_posix()
            if ".OBSOLETE" in rel or re.search(r"\.(de|fr|it|es)\.md$", f.name) or "/drafts/" in rel \
                    or any(p.startswith(".") for p in f.relative_to(U).parts):
                continue
            out.append(f)
    return out


def clean(line: str) -> str:
    line = re.sub(r"\{\{.*?\}\}", " ", line)              # the macros (they cite, they do not type)
    line = re.sub(r"`[^`]*`", " ", line)                  # code
    line = re.sub(r"\$\$.*?\$\$|\$[^$]*\$", " ", line)     # math (phase 2: constants in math)
    return line


def main() -> int:
    found = []
    for f in documents():
        text = f.read_text(encoding="utf-8")
        lines = text.split("\n")
        start = 0
        if lines and lines[0].strip() == "---":                          # front matter
            start = next((i for i in range(1, len(lines)) if lines[i].strip() in ("---", "...")), 0) + 1
        in_fence = in_math = False
        for i, raw in enumerate(lines[start:], start + 1):
            s = raw.strip()
            if s.startswith("```") or s.startswith("~~~"):
                in_fence = not in_fence
                continue
            if s == "$$" or (s.startswith("$$") and s.count("$$") == 1):
                in_math = not in_math
                continue
            if in_fence or in_math:
                continue
            line = clean(raw)
            for m in COUNT.finditer(line):
                found.append({"file": f.relative_to(U).as_posix(), "line": i, "number": value(m.group("n")),
                              "typed": m.group(0), "noun": m.group("noun").lower(),
                              "model": bool(MODEL.search(line)), "dated": bool(DATED.search(raw)),
                              "text": raw.strip()[:200]})
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(found, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    print(f"typed counts: {len(found)} candidates in {len({c['file'] for c in found})} documents -> {OUT.relative_to(U).as_posix()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
