"""Antisocial punishment and the second basin (ISS-176, PPE, A1-A3; registered in commit bc2a5ab1 before the download,
amended in commit 91dcf9a4 to the data's design before any result).

Almeida 2023, "Punishment credibility and cooperation in public good games" (figshare 10.6084/m9.figshare.23680974,
CC BY 4.0), pgg_dataset.csv: 24 groups of four (treatments p100, p80, p20, pooled), ten rounds, endowment 20. A group's
AP share: the points its members gave under the authors' label antisocial (pun_type_g) over all points given (0 if
none). High-AP: share above the groups' median (if the median is 0: above 0). A1: low-AP groups' mean last-three
contribution exceeds high-AP groups'. A2: the share ending near full (last-three mean >= 16) is larger among low-AP
groups. A3: low-AP groups' last-three means bimodal (Sarle's coefficient above 0.555), high-AP groups' not. Writes
TTLib/Books/PPE/AntisocialBasins.lean (judged in PublicGoodsJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from fractions import Fraction
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parent))
import public_goods as pg  # noqa: E402

U = Path(__file__).resolve().parents[3]
CSV = U / "bld" / "data" / "almeida" / "pgg_dataset.csv"
OUT = U / "TTLib" / "Books" / "PPE" / "AntisocialBasins.lean"


def main():
    d = pd.read_csv(CSV, usecols=["id", "period", "group_id", "treat", "contrib", "punish_g", "pun_type_g"])
    groups = []
    for (tr, g), x in d.groupby(["treat", "group_id"]):
        assert x["id"].nunique() == 4 and x["period"].nunique() == 10, (tr, g)
        per = x.groupby("period")["contrib"].mean().sort_index()
        given = float(x["punish_g"].sum())
        anti = float(x.loc[x["pun_type_g"] == "antisocial", "punish_g"].sum())
        groups.append((tr, int(g), anti, given, float(per.iloc[-3:].mean())))
    share = [a / gv if gv > 0 else 0.0 for _, _, a, gv, _ in groups]
    med = sorted(share)[len(share) // 2] if len(share) % 2 else sum(sorted(share)[len(share) // 2 - 1:len(share) // 2 + 1]) / 2
    high = [s > med for s in share] if med > 0 else [s > 0 for s in share]
    lo = [g for g, h in zip(groups, high) if not h]
    hi = [g for g, h in zip(groups, high) if h]
    print(f"groups {len(groups)}, median AP share {med:.3f}, low {len(lo)}, high {len(hi)}")
    m = lambda gs: sum(g[4] for g in gs) / len(gs)
    full = lambda gs: sum(g[4] >= 16 for g in gs)
    print(f"A1: low mean {m(lo):.2f} vs high {m(hi):.2f} | A2: near full low {full(lo)}/{len(lo)} vs high {full(hi)}/{len(hi)}"
          f" | A3: BC low {pg.bc([g[4] for g in lo]):.3f}, high {pg.bc([g[4] for g in hi]):.3f}")
    for (tr, g, a, gv, l3), s, h in zip(groups, share, high):
        print(f"  {tr:5} {g:4} given {gv:5.0f} antisocial {a:5.0f} share {s:.2f} {'HIGH' if h else 'low '} last3 {l3:5.2f}")

    def rec(gs):
        return ", ".join(f"⟨{round(1000 * l3)}⟩" for *_, l3 in gs)

    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: antisocial punishment and the second basin, the record (ISS-176), written by
books/T-Theory/ppe/antisocial_basins.py on {datetime.date.today()}

Almeida 2023 (CC BY 4.0), 24 groups of four, three punishment treatments pooled. Groups split at the median share of
punishment points the authors label antisocial ({len(lo)} low, {len(hi)} high); per group, the mean contribution over
the last three rounds (thousandths of a token, of 20); the bimodality coefficients of each side (thousandths).
Registered in commit bc2a5ab1, amended in commit 91dcf9a4; judged in `PublicGoodsJudge`. Generated: do not edit.
-/

namespace TTLib.Books.PPE.AntisocialBasins

/-- One group's last-three mean contribution (thousandths). -/
structure Ending where
  last3 : Int
  deriving Repr

def lowAP : List Ending := [{rec(lo)}]
def highAP : List Ending := [{rec(hi)}]
def bcLow : Int := {round(1000 * pg.bc([g[4] for g in lo]))}
def bcHigh : Int := {round(1000 * pg.bc([g[4] for g in hi]))}

end TTLib.Books.PPE.AntisocialBasins
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
