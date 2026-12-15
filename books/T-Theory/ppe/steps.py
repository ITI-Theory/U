"""Does punishment bend responses into thresholds? (ISS-176, PPE, K1-K2; registered in commit 1cf2c43e before any step
was fitted or any P-experiment response computed.)

Herrmann, Thoeni and Gaechter 2008 (Dryad doi 10.5061/dryad.87301, CC0), read as in conditional_cooperation.py. Per
subject and experiment (0 = N, 1 = P): for rounds t = 2..10, x = the other three's total in round t-1, y = the subject's
own contribution in round t. Writes TTLib/Books/PPE/Steps.lean; Lean fits line and step (StepsJudge.lean). Moves data;
decides nothing. BLIND: prints counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import pandas as pd

U = Path(__file__).resolve().parents[3]
CSV = U / "bld" / "data" / "herrmann" / "HerrmannThoeniGaechterDATA.csv"
OUT = U / "TTLib" / "Books" / "PPE" / "Steps.lean"
EXPS = {"N-experiment": 0, "P-experiment": 1}


def main():
    d = pd.read_csv(CSV, skiprows=3, encoding="utf-8-sig",
                    usecols=["groupid", "subjectid", "p", "period", "senderscontribution"])
    rows, skipped = [], 0
    for name, e in EXPS.items():
        x = d[d["p"] == name].drop_duplicates(["subjectid", "period"])
        tot = x.groupby(["groupid", "period"])["senderscontribution"].sum()
        for (g, s), y in x.groupby(["groupid", "subjectid"]):
            own = y.set_index("period")["senderscontribution"]
            try:
                pts = [(int(tot[(g, t - 1)] - own[t - 1]), int(own[t])) for t in range(2, 11)]
            except KeyError:
                skipped += 1
                continue
            rows.append(f"({e}, [" + ", ".join(f"({a}, {b})" for a, b in pts) + "])")
    parts = [rows[i:i + 50] for i in range(0, len(rows), 50)]
    defs = "\n\n".join(f"def subjects{k} : List (Nat × List (Nat × Nat)) :=\n  [" + ",\n   ".join(p) + "]"
                       for k, p in enumerate(parts))
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: steps against lines, the record (ISS-176, K1-K2), written by books/T-Theory/ppe/steps.py on
{datetime.date.today()}

Herrmann, Thoeni and Gaechter (2008): (experiment, 0 = N, 1 = P; points (x, y), rounds 2-10), x the others' total in
the round before, y the subject's contribution. Registered in commit 1cf2c43e. Generated: do not edit.
-/

namespace TTLib.Books.PPE.Steps

{defs}

def subjects : List (Nat × List (Nat × Nat)) :=
  {" ++ ".join(f"subjects{k}" for k in range(len(parts)))}

end TTLib.Books.PPE.Steps
""", encoding="utf-8", newline="\n")
    print(len(rows), "subject-experiments;", skipped, "with a missing round left out")


if __name__ == "__main__":
    main()
