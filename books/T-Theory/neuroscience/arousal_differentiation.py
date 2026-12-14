"""Differentiation by arousal (ISS-176, Neuroscience, V1-V2; registered in commit d209492a before the analysis).

Kossakowski et al. 2017 (JOPD, doi 10.5334/jopd.29; OSF j4fg8, CC BY 4.0), ESMdata.csv: one person's momentary
assessments. Arousal A = mean of pat_restl and pat_agitate (1-7). Complete beeps only. Tertiles of A by rank (ties
broken by beep order). D(bin) = 1 - the mean Spearman correlation over the 66 pairs of the twelve mood_* items within
the bin; an item constant within a bin is dropped from that bin's pairs. V1: D(mid) > D(low) and D(mid) > D(high).
V2: D(mid) > D(low). Writes TTLib/Books/Neuroscience/ArousalDiff.lean (judged in ArousalDiffJudge.lean). Moves data and
computes the coefficients; the comparisons are decided in Lean.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import itertools
from pathlib import Path

import pandas as pd

U = Path(__file__).resolve().parents[3]
CSV = U / "bld" / "data" / "esm" / "ESMdata" / "ESMdata.csv"
OUT = U / "TTLib" / "Books" / "Neuroscience" / "ArousalDiff.lean"
MOOD = ["mood_relaxed", "mood_down", "mood_irritat", "mood_satisfi", "mood_lonely", "mood_anxious", "mood_enthus",
        "mood_suspic", "mood_cheerf", "mood_guilty", "mood_doubt", "mood_strong"]


def main():
    d = pd.read_csv(CSV)
    d = d.dropna(subset=["pat_restl", "pat_agitate"] + MOOD).reset_index(drop=True)
    d["A"] = (d["pat_restl"] + d["pat_agitate"]) / 2
    r = d["A"].rank(method="first")
    d["bin"] = pd.qcut(r, 3, labels=["low", "mid", "high"])
    out = {}
    for b in ["low", "mid", "high"]:
        x = d[d["bin"] == b]
        items = [m for m in MOOD if x[m].nunique() > 1]
        rho = x[items].corr(method="spearman")
        pairs = [rho.loc[p, q] for p, q in itertools.combinations(items, 2)]
        D = 1 - sum(pairs) / len(pairs)
        out[b] = (len(x), x["A"].min(), x["A"].max(), len(MOOD) - len(items), D)
        print(f"{b:4}: n {len(x)}, A {x['A'].min()}-{x['A'].max()}, dropped items {len(MOOD) - len(items)}, D {D:.4f}")
    lo, mid, hi = (round(1000 * out[b][4]) for b in ["low", "mid", "high"])
    print(f"V1: mid {mid} > low {lo} and > high {hi}: {mid > lo and mid > hi} | V2: {mid > lo}")
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: differentiation by arousal, the record (ISS-176), written by
books/T-Theory/neuroscience/arousal_differentiation.py on {datetime.date.today()}

Kossakowski et al. 2017 (CC BY 4.0), one person, {len(d)} complete beeps in arousal tertiles (restless and agitated).
Per tertile: beeps, items dropped as constant, and the differentiation 1 - mean Spearman correlation of the twelve
mood items (thousandths). Registered in commit d209492a; judged in `ArousalDiffJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.ArousalDiff

def beeps : List Nat := [{out['low'][0]}, {out['mid'][0]}, {out['high'][0]}]
def dropped : List Nat := [{out['low'][3]}, {out['mid'][3]}, {out['high'][3]}]
def differentiation : List Int := [{lo}, {mid}, {hi}]

end TTLib.Books.Neuroscience.ArousalDiff
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
