"""After a legal crisis (ISS-176, Law, H1-H3; registered in commit 3e9885b0 before anything after a trough was computed).

World Bank, Worldwide Governance Indicators, 2026 release (CC BY 4.0), the file PPE's L1-L3 used (bld/data/wgi). For
Rule of Law (rl) and Voice and Accountability (va), annual years 2002 on, estimates in hundredths: each country's
largest fall from a peak to a later trough (PPE's L3 rule, books/T-Theory/ppe/legitimacy.py), kept when at least 0.75
with the trough in 2020 or earlier; for each, the first later year whose estimate regains half the fall (0 if none).
Writes TTLib/Books/Law/AfterCrisis.lean (judged in AfterCrisisJudge.lean). Moves data; decides nothing. BLIND: prints
counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import openpyxl

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ppe"))
from legitimacy import XLSX, series  # noqa: E402

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "Law" / "AfterCrisis.lean"


def episode(s):
    years = sorted(s)
    best = (0, 0, 0)
    for i, p in enumerate(years):
        for q in years[i + 1:]:
            if s[p] - s[q] > best[0]:
                best = (s[p] - s[q], p, q)
    fall, p, q = best
    half = next((y for y in years if y > q and 2 * (s[y] - s[q]) >= fall), 0)
    return fall, p, q, half


def main():
    wb = openpyxl.load_workbook(XLSX, read_only=True)
    blocks = {}
    for k in ("rl", "va"):
        eps = []
        for code, s in sorted(series(wb[k]).items()):
            fall, p, q, half = episode(s)
            if fall >= 75 and q <= 2020:
                eps.append((code, fall, p, q, half))
        blocks[k] = eps
        print(k, len(eps), "declines kept")
    def lean(eps):
        return ",\n   ".join(f"⟨\"{c}\", {f}, {p}, {q}, {h}⟩" for c, f, p, q, h in eps)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: after a legal crisis, the record (ISS-176, H1-H3), written by books/T-Theory/law/after_crisis.py on
{datetime.date.today()}

World Bank WGI 2026 (CC BY 4.0): each country's largest fall (hundredths) from a peak year to a later trough year, at
least 0.75 with the trough in 2020 or earlier, and the first later year regaining half the fall (0: none), for Rule of
Law and Voice and Accountability. Registered in commit 3e9885b0. Generated: do not edit.
-/

namespace TTLib.Books.Law.AfterCrisis

structure Decline where
  code : String
  fall : Nat
  peak : Nat
  trough : Nat
  half : Nat
  deriving Repr

def ruleOfLaw : List Decline :=
  [{lean(blocks["rl"])}]

def voice : List Decline :=
  [{lean(blocks["va"])}]

end TTLib.Books.Law.AfterCrisis
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
