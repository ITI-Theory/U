"""Recidivism as a basin (ISS-176, Law and Psychiatry, R1-R4; registered in commit 6121638c before the download).

NIJ's Recidivism Forecasting Challenge full dataset (Georgia Department of Community Supervision; parole releases
2013-2015; a US government work, public domain). Re-arrest for a new felony or misdemeanour in years 1, 2, 3 of
supervision. Hazards: h1 = arrested in year 1; h2 = arrested in year 2 among those not in year 1; h3 = arrested in
year 3 among those not in years 1-2. Counts per group (all, Condition_MH_SA no/yes, prior felony arrest episodes 0-2,
3-5, 6-9, 10+): n, year-1 arrests, at risk in year 2, year-2 arrests, at risk in year 3, year-3 arrests, arrested
within 3 years. Writes TTLib/Books/Law/Recidivism.lean (judged in RecidivismJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import pandas as pd

U = Path(__file__).resolve().parents[3]
CSV = U / "bld" / "data" / "nij" / "nij-challenge2021_full_dataset.csv"
OUT = U / "TTLib" / "Books" / "Law" / "Recidivism.lean"


def counts(x):
    y1 = x["Recidivism_Arrest_Year1"] == "Yes"
    y2 = x["Recidivism_Arrest_Year2"] == "Yes"
    y3 = x["Recidivism_Arrest_Year3"] == "Yes"
    r2 = ~y1
    r3 = ~y1 & ~y2
    return (len(x), int(y1.sum()), int(r2.sum()), int((y2 & r2).sum()), int(r3.sum()), int((y3 & r3).sum()),
            int((x["Recidivism_Within_3years"] == "Yes").sum()))


def main():
    d = pd.read_csv(CSV)
    y1, y2, y3 = (d[f"Recidivism_Arrest_Year{k}"] == "Yes" for k in (1, 2, 3))
    print("coding: Y1&Y2", int((y1 & y2).sum()), "Y1&Y3", int((y1 & y3).sum()), "Y2&Y3", int((y2 & y3).sum()),
          "| within3 == any:", bool(((y1 | y2 | y3) == (d["Recidivism_Within_3years"] == "Yes")).all()))
    pf = d["Prior_Arrest_Episodes_Felony"].replace("10 or more", "10").astype(int)
    band = pd.cut(pf, [-1, 2, 5, 9, 10], labels=["p0_2", "p3_5", "p6_9", "p10"])
    groups = [("all", d), ("mhsaNo", d[d["Condition_MH_SA"] == "No"]), ("mhsaYes", d[d["Condition_MH_SA"] == "Yes"])]
    groups += [(b, d[band == b]) for b in ["p0_2", "p3_5", "p6_9", "p10"]]
    rows = []
    for name, x in groups:
        c = counts(x)
        n, a1, r2, a2, r3, a3, w3 = c
        print(f"{name:8} n {n:6} h1 {a1 / n:.4f} h2 {a2 / r2:.4f} h3 {a3 / r3:.4f} h3/h1 {(a3 / r3) / (a1 / n):.4f}"
              f" 3yr {w3 / n:.4f}")
        rows.append((name, c))
    body = "\n".join(f"def {nm} : Hazards := ⟨{', '.join(map(str, c))}⟩" for nm, c in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law and Psychiatry: recidivism as a basin, the record (ISS-176), written by books/T-Theory/law/recidivism.py on
{datetime.date.today()}

NIJ's Recidivism Forecasting Challenge (Georgia parole releases 2013-2015, public domain), {len(d)} people. Per group:
the number of people, arrests in year 1, those at risk in year 2 and their arrests, those at risk in year 3 and their
arrests, and those arrested within three years. Groups: all; parole conditions with or without mental health or
substance abuse programming; prior felony arrest episodes 0-2, 3-5, 6-9, 10+. Registered in commit 6121638c; judged in
`RecidivismJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Law.Recidivism

/-- One group's counts. -/
structure Hazards where
  n : Nat
  arrests1 : Nat
  atRisk2 : Nat
  arrests2 : Nat
  atRisk3 : Nat
  arrests3 : Nat
  within3 : Nat
  deriving Repr

{body}

end TTLib.Books.Law.Recidivism
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
