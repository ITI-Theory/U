"""Conditional cooperation as a contraction (ISS-176, PPE, C1-C3; registered in commit 2a5588b7 before any response slope
was computed).

Herrmann, Thoeni and Gaechter 2008 (Dryad doi 10.5061/dryad.87301, CC0), the N experiment (no punishment), read as in
public_goods_herrmann.py. Per subject: for rounds t = 2..10, x = the other three's total contribution in round t-1,
y = the subject's own contribution in round t; written as n, sum x, sum y, sum xy, sum xx (Lean computes the slope),
the count of rounds 2-10 contributing 0, and the subject pool. Per group: the city and the mean contribution over
rounds 8-10 (times 30, an integer). Writes TTLib/Books/PPE/ConditionalCooperation.lean (judged in
ConditionalCooperationJudge.lean). Moves data; decides nothing. BLIND: prints counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import pandas as pd

U = Path(__file__).resolve().parents[3]
CSV = U / "bld" / "data" / "herrmann" / "HerrmannThoeniGaechterDATA.csv"
OUT = U / "TTLib" / "Books" / "PPE" / "ConditionalCooperation.lean"


def main():
    d = pd.read_csv(CSV, skiprows=3, encoding="utf-8-sig",
                    usecols=["groupid", "subjectid", "p", "city", "period", "senderscontribution"])
    d = d[d["p"] == "N-experiment"].drop_duplicates(["subjectid", "period"])
    cities = sorted(d["city"].unique())
    code = {c: i + 1 for i, c in enumerate(cities)}
    tot = d.groupby(["groupid", "period"])["senderscontribution"].sum()
    subjects, groups = [], []
    for (g, s), x in d.groupby(["groupid", "subjectid"]):
        own = x.set_index("period")["senderscontribution"]
        pts = [(int(tot[(g, t - 1)] - own[t - 1]), int(own[t])) for t in range(2, 11)]
        n = len(pts); sx = sum(a for a, _ in pts); sy = sum(b for _, b in pts)
        sxy = sum(a * b for a, b in pts); sxx = sum(a * a for a, _ in pts)
        zeros = sum(1 for _, b in pts if b == 0)
        subjects.append((code[x["city"].iloc[0]], n, sx, sy, sxy, sxx, zeros))
    for g, x in d.groupby("groupid"):
        last = x[x["period"] >= 8]["senderscontribution"]
        groups.append((code[x["city"].iloc[0]], int(round(last.sum() * 30 / len(last)))))
    print(len(subjects), "subjects;", len(groups), "groups;", len(cities), "pools")
    def chunks(name, typ, rows):
        parts = [rows[i:i + 50] for i in range(0, len(rows), 50)]
        defs = "\n\n".join(f"def {name}{k} : List ({typ}) :=\n  [" + ",\n   ".join(part) + "]" for k, part in enumerate(parts))
        return defs + f"\n\ndef {name} : List ({typ}) :=\n  " + " ++ ".join(f"{name}{k}" for k in range(len(parts)))
    sdefs = chunks("subjects", "Nat × Nat × Nat × Nat × Nat × Nat × Nat", ["(" + ", ".join(map(str, r)) + ")" for r in subjects])
    gdefs = chunks("groups", "Nat × Nat", [f"({c}, {m})" for c, m in groups])
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: conditional cooperation, the record (ISS-176, C1-C3), written by books/T-Theory/ppe/conditional_cooperation.py
on {datetime.date.today()}

Herrmann, Thoeni and Gaechter (2008), N experiment. Subjects: (pool, n, sum x, sum y, sum xy, sum xx, rounds at 0),
x the others' total in the round before, y the subject's contribution, rounds 2-10. Groups: (pool, mean contribution
over rounds 8-10 times 30). Registered in commit 2a5588b7. Generated: do not edit.
-/

namespace TTLib.Books.PPE.ConditionalCooperation

{sdefs}

{gdefs}

end TTLib.Books.PPE.ConditionalCooperation
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
