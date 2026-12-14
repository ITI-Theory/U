"""A third law with a record axis: Minnesota's Standard Grid against von Hirsch's limits (ISS-176, Law; registered in
commit c237b947 before the grid was downloaded; the grid was printed while the parser was written, so the verdicts are
a check, not a blind prediction).

The Minnesota Sentencing Guidelines Commission's 2025 Standard Grid (felonies other than sex and drug offences), cached
in bld/data/mn: for each severity level 1-11, the fixed durations (months) at criminal history scores 0 to 6 or more,
read from the PDF's text: after the level's number, the first seven whole numbers that are neither ranges ("a-b") nor
footnote marks. Writes TTLib/Books/Law/Minnesota.lean (judged in MinnesotaJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import re
import subprocess
from pathlib import Path

from pypdf import PdfReader

U = Path(__file__).resolve().parents[3]
PDF = U / "bld" / "data" / "mn" / "grid.pdf"
URL = "https://mn.gov/sentencing-guidelines/assets/5A2-StandardGrid_tcm30-704112.pdf"
OUT = U / "TTLib" / "Books" / "Law" / "Minnesota.lean"


def main():
    if not PDF.exists():
        PDF.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run(["curl", "-s", "-L", "-o", str(PDF), URL], check=True)
    text = PdfReader(PDF).pages[0].extract_text()
    text = text[text.index("6 or more"):]
    toks = text.split()
    grid = {}
    for i, tok in enumerate(toks):
        if not re.fullmatch(r"\d{1,2}", tok):
            continue
        level = int(tok)
        if not 1 <= level <= 11 or level in grid:
            continue
        vals, j = [], i + 1
        while j < len(toks) and len(vals) < 7:
            t = toks[j].strip(",")
            if re.fullmatch(r"\d+", t):
                vals.append(int(t))
            elif re.fullmatch(r"\d+-\d+", t) or re.fullmatch(r"[¹²,]+", t):
                pass
            else:
                break
            j += 1
        if len(vals) == 7:
            grid[level] = vals
    assert sorted(grid) == list(range(1, 12)), f"levels parsed: {sorted(grid)}"
    for lv in sorted(grid):
        print(lv, grid[lv])
    body = ",\n   ".join(f"⟨{lv}, {grid[lv]}⟩" for lv in sorted(grid))
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: Minnesota's Standard Grid, the record (ISS-176), written by books/T-Theory/law/minnesota.py on
{datetime.date.today()}

The Minnesota Sentencing Guidelines Commission's 2025 Standard Grid: per severity level 1-11, the fixed durations in
months at criminal history scores 0, 1, ..., 6 or more. Registered in commit c237b947 (the grid seen before the verdicts:
a check); judged in `MinnesotaJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Law.Minnesota

structure Level where
  level : Nat
  months : List Nat
  deriving Repr

def grid : List Level :=
  [{body}]

end TTLib.Books.Law.Minnesota
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
