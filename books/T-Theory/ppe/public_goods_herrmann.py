"""The crowd against the pair, replicated: public goods in groups of four (ISS-176, PPE, HR; G1-G3 registered in
commit e045a3f2, amended in commit b9e04d87, the replication registered in commit 24af837b, all before the download).

Herrmann, Thoeni and Gaechter 2008 (Science 319:1362; Dryad doi 10.5061/dryad.87301, CC0),
HerrmannThoeniGaechterDATA.csv: 16 subject pools, a repeated public goods game without punishment (N) and with (P), ten
rounds each, groups of four. One row per subject, period and other member: each subject counted once per period. A group
is (city, groupid): groupid is fixed for a subject within an experiment, unique across the data, and always has four
subjects and ten rounds; the authors' mgroupid is a matching group (16 or 24 subjects in eight Samara sessions), not
used; sessionid is not in the key, because session 061115NF's P experiment continues as 061115Q3 from round 7 (seven
groups, the same subjects). All checked before any result was computed. G1: in N, the last-three mean is below the first round's in at least two thirds of groups. G2: in
N, the groups' last-three means have Sarle's bimodality coefficient at most 0.555. G3: in P, above 0.555. HR: the same
verdicts as on Arechar et al. (G1 holds, G2 refuted, G3 holds). Writes TTLib/Books/PPE/PublicGoodsHerrmann.lean (judged
in PublicGoodsJudge.lean). Moves data; decides nothing.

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
CSV = U / "bld" / "data" / "herrmann" / "HerrmannThoeniGaechterDATA.csv"
OUT = U / "TTLib" / "Books" / "PPE" / "PublicGoodsHerrmann.lean"


def main():
    d = pd.read_csv(CSV, skiprows=3, encoding="utf-8-sig",
                    usecols=["sessionid", "groupid", "subjectid", "p", "city", "period", "senderscontribution"])
    cities = sorted(d["city"].unique())
    d["code"] = d["city"].map({c: i + 1 for i, c in enumerate(cities)})
    d["p"] = d["p"].map({"N-experiment": 0, "P-experiment": 1})
    d = d.drop_duplicates(["p", "subjectid", "period"])
    rows = {0: [], 1: []}
    for (p, code, g), x in d.groupby(["p", "code", "groupid"]):
        assert x["subjectid"].nunique() == 4 and x["period"].nunique() == 10, (p, g)
        per = x.groupby("period")["senderscontribution"].mean().sort_index()
        rows[int(p)].append((int(code), int(g), float(per.iloc[0]), float(per.iloc[-3:].mean())))
    for p in (0, 1):
        print(f"p={p}: groups {len(rows[p])}")
    n = rows[0]
    fall = sum(r[3] < r[2] for r in n)
    bn = pg.bc([r[3] for r in n])
    bp = pg.bc([r[3] for r in rows[1]])
    print(f"G1: {fall} of {len(n)} N groups fall | G2: BC(N) {bn:.3f} | G3: BC(P) {bp:.3f}")
    for p in (0, 1):
        print(f"diagnostic p={p}: first {sum(r[2] for r in rows[p]) / len(rows[p]):.1f}, "
              f"last three {sum(r[3] for r in rows[p]) / len(rows[p]):.1f}, "
              f"last three <= 4: {sum(r[3] <= 4 for r in rows[p])}, >= 16: {sum(r[3] >= 16 for r in rows[p])}")
    for c in cities:
        k = cities.index(c) + 1
        nn = [r for r in n if r[0] == k]
        pp = [r for r in rows[1] if r[0] == k]
        print(f"  {c:16} N {len(nn):3} fall {sum(r[3] < r[2] for r in nn):3} BC {pg.bc([r[3] for r in nn]):.3f}"
              f" | P {len(pp):3} BC {pg.bc([r[3] for r in pp]):.3f}")

    def body(rs):
        return ", ".join(f"⟨{c}, {g}, {round(1000 * f)}, {round(1000 * l3)}⟩" for c, g, f, l3 in rs)

    names = ", ".join(f"{i + 1} {c}" for i, c in enumerate(cities))
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.PPE.PublicGoodsGroups

/-!
# PPE: public goods in groups of four, the replication record (ISS-176), written by
books/T-Theory/ppe/public_goods_herrmann.py on {datetime.date.today()}

Herrmann, Thoeni and Gaechter 2008 (CC0), 16 subject pools ({names}). Per group (city, groupid; four
subjects, ten rounds): city code, group id, the mean contribution in the experiment's first round and over its last
three (thousandths of a token, of 20). Without punishment ({len(n)} groups) and with ({len(rows[1])}); the bimodality
coefficients of the last-three means (thousandths). Registered in commits e045a3f2, b9e04d87, 24af837b; judged in
`PublicGoodsJudge`. Generated: do not edit.
-/

namespace TTLib.Books.PPE.PublicGoodsHerrmann

open PublicGoodsGroups

def withoutPunishment : List Group := [{body(n)}]
def withPunishment : List Group := [{body(rows[1])}]
def bcWithout : Int := {round(1000 * bn)}
def bcWith : Int := {round(1000 * bp)}

end TTLib.Books.PPE.PublicGoodsHerrmann
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
