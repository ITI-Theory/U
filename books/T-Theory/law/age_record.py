"""Age against record (ISS-176, Law, A1-A3; registered in commit 50bb1a7d before age was crossed with record).

NIJ Recidivism Forecasting Challenge, Georgia parole releases 2013-2015 (public domain; bld/data/nij), as in R1-R4.
Per Age_at_Release band (as given, in order): all released and re-arrested within three years; and the same for the
lightest record (0-2 prior felony arrest episodes) and the heaviest (10 or more). Writes TTLib/Books/Law/AgeRecord.lean
(judged in AgeRecordJudge.lean). Moves data; decides nothing. BLIND: prints group sizes only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import pandas as pd

U = Path(__file__).resolve().parents[3]
CSV = U / "bld" / "data" / "nij" / "nij-challenge2021_full_dataset.csv"
OUT = U / "TTLib" / "Books" / "Law" / "AgeRecord.lean"


def cell(x):
    return (len(x), int((x["Recidivism_Within_3years"] == "Yes").sum()))


def main():
    d = pd.read_csv(CSV)
    pf = d["Prior_Arrest_Episodes_Felony"].replace("10 or more", "10").astype(int)
    bands = sorted(d["Age_at_Release"].dropna().unique(), key=lambda s: int(str(s)[:2]))
    rows = []
    for b in bands:
        x = d[d["Age_at_Release"] == b]
        p = pf[x.index]
        rows.append((str(b), cell(x), cell(x[p <= 2]), cell(x[p >= 10])))
        print(b, "sizes:", rows[-1][1][0], rows[-1][2][0], rows[-1][3][0])
    body = ",\n   ".join(f"(\"{b}\", {a}, {l}, {h})" for b, a, l, h in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: age against record, the record (ISS-176, A1-A3), written by books/T-Theory/law/age_record.py on
{datetime.date.today()}

NIJ Georgia parole releases: per age band at release, youngest first, (released, re-arrested within three years) for
all, for the lightest record (0-2 prior felony arrests) and for the heaviest (10 or more). Registered in commit
50bb1a7d. Generated: do not edit.
-/

namespace TTLib.Books.Law.AgeRecord

def bands : List (String × (Nat × Nat) × (Nat × Nat) × (Nat × Nat)) :=
  [{body}]

end TTLib.Books.Law.AgeRecord
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
