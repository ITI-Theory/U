"""Collective action: basins against a slide, in public goods games (ISS-176, PPE; registered in commit 0c185b0e before
the data were downloaded).

Wang, Hilbe and Zhang, "The dynamics of cooperation in asymmetric public goods games" (Zenodo 10.5281/zenodo.16918146,
CC BY 4.0), cached in bld/data/pgg. Each session-1 pair once: the "_Type1" sheets of every treatment, each four-row
block's first two rows (Player 1, Player 2), the round columns R_1... Per pair: the total contribution per round; its mean
over the first 5 rounds and the last 5. Sarle's bimodality coefficient of the last-5 means, per game. Writes
TTLib/Books/PPE/PublicGoods.lean (judged in PublicGoodsJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import numpy as np
import openpyxl
from scipy.stats import kurtosis, skew

U = Path(__file__).resolve().parents[3]
DATA = U / "bld" / "data" / "pgg"
OUT = U / "TTLib" / "Books" / "PPE" / "PublicGoods.lean"


def pairs(path):
    wb = openpyxl.load_workbook(path, read_only=True)
    out = []
    for name in wb.sheetnames:
        if not name.endswith("_Type1"):
            continue
        rows = list(wb[name].iter_rows(values_only=True))
        head = rows[0]
        cols = [i for i, h in enumerate(head) if isinstance(h, str) and h.startswith("R_")]
        body = rows[1:]
        for b in range(0, len(body) - 1, 4):
            p1 = [body[b][i] for i in cols]
            p2 = [body[b + 1][i] for i in cols]
            tot = [a + c for a, c in zip(p1, p2) if isinstance(a, (int, float)) and isinstance(c, (int, float))]
            if len(tot) >= 10:
                out.append((name.rsplit("_", 1)[0], tot))
    return out


def bc(x):
    n = len(x)
    g = skew(x, bias=False)
    k = kurtosis(x, bias=False)
    return float((g * g + 1) / (k + 3 * (n - 1) ** 2 / ((n - 2) * (n - 3))))


def main():
    res = {}
    for game, f in (("threshold", "ThresholdPGG_ExperimentalData.xlsx"), ("linear", "LinearPGG_ExperimentalData.xlsx")):
        ps = pairs(DATA / f)
        first = [float(np.mean(t[:5])) for _, t in ps]
        last = [float(np.mean(t[-5:])) for _, t in ps]
        res[game] = (len(ps), sum(l < f0 for f0, l in zip(first, last)), bc(np.array(last)), first, last)
        print(f"{game}: pairs {len(ps)}, last5 < first5 in {res[game][1]}, bimodality coefficient {res[game][2]:.3f}")
    body = ",\n   ".join(f'⟨"{g}", {n}, {d}, {round(1000 * b)}⟩' for g, (n, d, b, _, _) in res.items())
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: collective action, basins against a slide, the record (ISS-176), written by books/T-Theory/ppe/public_goods.py on
{datetime.date.today()}

Wang, Hilbe and Zhang's public goods games (Zenodo 10.5281/zenodo.16918146, CC BY 4.0), session-1 pairs. Per game: the
number of pairs, how many contributed less over the last 5 rounds than the first 5, and Sarle's bimodality coefficient
of the pairs' last-5 means (thousandths). Registered in commit 0c185b0e; judged in `PublicGoodsJudge`. Generated: do
not edit.
-/

namespace TTLib.Books.PPE.PublicGoods

structure Game where
  name : String
  pairs : Nat
  declined : Nat
  bimodality : Nat
  deriving Repr

def games : List Game :=
  [{body}]

end TTLib.Books.PPE.PublicGoods
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
