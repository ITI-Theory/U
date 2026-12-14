"""The crowd against the pair: public goods in groups of four (ISS-176, PPE, G1-G3; registered in commit e045a3f2 before
any download, amended in commit b9e04d87 to this dataset before any download).

Arechar, Gaechter and Molleman 2018 (Experimental Economics, doi 10.1007/s10683-017-9527-2, CC BY 4.0), electronic
supplement 2, agm.csv (complete groups only): the authors' own sessions (city 101 Boston, 102 New Haven: laboratory;
103: MTurk), a repeated public goods game without punishment (p = 0) and with (p = 1). Per group and experiment: the mean
contribution in the experiment's first round and over its last three rounds (each subject counted once per period). A
group is (city, session, group); a first run keyed groups by groupid, which lumps MTurk's groups, and its printed
numbers were discarded (disclosed in ISSUES).
G1: in N, the last-three mean is below the first round's in at least two thirds of groups. G2: in N, the groups'
last-three means have Sarle's bimodality coefficient at most 0.555. G3: in P, above 0.555. Writes
TTLib/Books/PPE/PublicGoodsGroups.lean (judged in PublicGoodsJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import public_goods as pg  # noqa: E402

U = Path(__file__).resolve().parents[3]
CSV = U / "bld" / "data" / "arechar" / "data and code" / "agm.csv"
OUT = U / "TTLib" / "Books" / "PPE" / "PublicGoodsGroups.lean"


def main():
    d = pd.read_csv(CSV, usecols=["city", "sessionid", "group", "subject", "p", "period", "senderscontribution"])
    d["city"] = d["city"].map({"Boston 2014": 101, "New Haven": 102, "MTurk": 103})
    d = d[d["city"].isin([101, 102, 103])]
    print("experiments:", sorted(d["p"].unique()))
    d["p"] = d["p"].map({"N-experiment": 0, "P-experiment": 1})
    d = d.drop_duplicates(["city", "p", "sessionid", "group", "subject", "period"])
    rows = {0: [], 1: []}
    for k, ((city, p, s, g), x) in enumerate(d.groupby(["city", "p", "sessionid", "group"])):
        per = x.groupby("period")["senderscontribution"].mean().sort_index()
        first = float(per.iloc[0])
        last3 = float(per.iloc[-3:].mean())
        rows[int(p)].append((int(city), k, len(per), int(x["subject"].nunique()), first, last3))
    for p in (0, 1):
        sizes = sorted({r[3] for r in rows[p]})
        lens = sorted({r[2] for r in rows[p]})
        print(f"p={p}: groups {len(rows[p])}, group sizes {sizes}, rounds {lens}")
    n = rows[0]
    fall = sum(r[5] < r[4] for r in n)
    bn = pg.bc([r[5] for r in n])
    bp = pg.bc([r[5] for r in rows[1]])
    print(f"G1: {fall} of {len(n)} N groups fall | G2: BC(N) {bn:.3f} | G3: BC(P) {bp:.3f}")

    def body(rs):
        return ", ".join(f"⟨{c}, {g}, {round(1000 * f)}, {round(1000 * l3)}⟩" for c, g, _, _, f, l3 in rs)

    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: public goods in groups of four, the record (ISS-176), written by books/T-Theory/ppe/public_goods_groups.py on
{datetime.date.today()}

Arechar, Gaechter and Molleman 2018 (CC BY 4.0), their own sessions (laboratory and MTurk), complete groups. Per group:
city code, an index, the mean contribution in the experiment's first round and over its last three (thousandths of a
token, of 20). Without punishment ({len(n)} groups) and with ({len(rows[1])}); the bimodality coefficients of the
last-three means (thousandths). Registered in commit e045a3f2, amended in commit b9e04d87; judged in `PublicGoodsJudge`.
Generated: do not edit.
-/

namespace TTLib.Books.PPE.PublicGoodsGroups

/-- One group: city, group id, first-round and last-three mean contribution (thousandths). -/
structure Group where
  city : Nat
  id : Nat
  first : Int
  last3 : Int
  deriving Repr

def withoutPunishment : List Group := [{body(n)}]
def withPunishment : List Group := [{body(rows[1])}]
def bcWithout : Int := {round(1000 * bn)}
def bcWith : Int := {round(1000 * bp)}

end TTLib.Books.PPE.PublicGoodsGroups
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
