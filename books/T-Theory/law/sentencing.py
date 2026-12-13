"""Von Hirsch's proportionality against a sentencing scale (ISS-176, Law; registered in commit c27c9ee4 before the table
was downloaded).

The US Sentencing Commission's Sentencing Table (Guidelines Manual 2024, Ch. 5 Pt. A; public domain), cached in
bld/data/ussc: offence levels 1-43 by criminal history categories I-VI, each cell a range of months; life recorded as
the maximum 9999 (no upper bound) and, where it is the whole cell, as minimum 9999 too.

Writes TTLib/Books/Law/Sentencing.lean (judged in SentencingJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import re
from pathlib import Path

from pypdf import PdfReader

U = Path(__file__).resolve().parents[3]
PDF = U / "bld" / "data" / "ussc" / "Sentencing_Table.pdf"
OUT = U / "TTLib" / "Books" / "Law" / "Sentencing.lean"
CELL = re.compile(r"(\d+)\s*[–-]\s*(\d+|life)|(life)", re.I)
LIFE = 9999


def main():
    text = "\n".join(p.extract_text() for p in PdfReader(PDF).pages)
    table = {}
    for line in text.splitlines():
        m = re.match(r"^\s*(\d{1,2})\s+(.*)$", line)
        if not m:
            continue
        level = int(m.group(1))
        cells = []
        for c in CELL.finditer(m.group(2)):
            if c.group(3):
                cells.append((LIFE, LIFE))
            else:
                lo = int(c.group(1))
                hi = LIFE if c.group(2).lower() == "life" else int(c.group(2))
                cells.append((lo, hi))
        if 1 <= level <= 43 and len(cells) == 6 and level not in table:
            table[level] = cells
    missing = [l for l in range(1, 44) if l not in table]
    assert not missing, f"levels not parsed: {missing}"
    for l in (1, 15, 20, 30, 38, 43):
        print(l, table[l])
    body = ",\n   ".join("⟨" + str(l) + ", [" + ", ".join(f"⟨{a}, {b}⟩" for a, b in table[l]) + "]⟩" for l in range(1, 44))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: the US Sentencing Table, the record (ISS-176), written by books/T-Theory/law/sentencing.py on {datetime.date.today()}

The US Sentencing Commission's Sentencing Table (Guidelines Manual 2024, Ch. 5 Pt. A; public domain): for each offence
level 1-43, the six criminal history categories' ranges in months (min, max), life as {LIFE}. Registered before the table
was downloaded (ISSUES.md, ISS-176, commit c27c9ee4); judged in `SentencingJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Law.Sentencing

structure Range where
  lo : Nat
  hi : Nat
  deriving Repr, Inhabited

structure Level where
  level : Nat
  cells : List Range
  deriving Repr, Inhabited

def life : Nat := {LIFE}

def table : List Level :=
  [{body}]

end TTLib.Books.Law.Sentencing
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
