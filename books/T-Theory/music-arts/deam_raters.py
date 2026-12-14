"""Whose clock? (ISS-176, Music and Arts, R1-R2; registered in commit 59d7e1fc before any value was read.)

DEAM (Aljanaki, Yang and Soleymani; Zenodo 11400122, CC BY 4.0), the per-rater dynamic arousal annotations: per song,
each rater's series with all samples present; tau as deam_dynamics.tau (the first lag at which the demeaned series'
autocorrelation falls below 1/e); songs with at least 5 such raters. ICC(1) of tau by one-way ANOVA, song as the group.
R3 (amended in commit 70382b56: each row begins with the rater's worker id): ICC(1) with the rater as the group, raters
with at least 5 complete series.
Writes TTLib/Books/MusicArts/DeamRaters.lean (judged in DeamJudge.lean). Measures; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import csv
import datetime
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import deam_dynamics as dd  # noqa: E402

U = Path(__file__).resolve().parents[3]
DIR = U / "bld" / "data" / "deam" / "annotations" / "annotations per each rater" / "dynamic (per second annotations)" / "arousal"
OUT = U / "TTLib" / "Books" / "MusicArts" / "DeamRaters.lean"


def icc1(groups):
    k = len(groups)
    n = sum(len(g) for g in groups)
    grand = np.mean([t for g in groups for t in g])
    ssb = sum(len(g) * (np.mean(g) - grand) ** 2 for g in groups)
    ssw = sum(sum((t - np.mean(g)) ** 2 for t in g) for g in groups)
    msb, msw = ssb / (k - 1), ssw / (n - k)
    n0 = (n - sum(len(g) ** 2 for g in groups) / n) / (k - 1)
    return k, n, (msb - msw) / (msb + (n0 - 1) * msw)


def main():
    groups, by_rater = [], {}
    for path in sorted(DIR.glob("*.csv"), key=lambda p: int(p.stem)):
        with open(path, newline="", encoding="utf-8") as f:
            rows = list(csv.reader(f))
        taus = []
        for row in rows[1:]:
            vals = [v.strip() for v in row[1:]]
            if not vals or any(v in ("", "nan", "NaN") for v in vals):
                continue
            tau = dd.tau(np.array([float(v) for v in vals]))
            taus.append(tau)
            by_rater.setdefault(row[0].strip(), []).append(tau)
        if len(taus) >= 5:
            groups.append(taus)
    k, n, icc = icc1(groups)
    kr, nr, iccr = icc1([g for g in by_rater.values() if len(g) >= 5])
    print(f"songs {k}, series {n}: ICC(1) song {icc:.3f} | raters {kr}, series {nr}: ICC(1) rater {iccr:.3f}")
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Music and Arts: whose clock? the record (ISS-176), written by books/T-Theory/music-arts/deam_raters.py on
{datetime.date.today()}

DEAM's per-rater dynamic arousal: {k} songs with at least 5 complete rater series ({n} series); ICC(1) of the series'
timescale tau with song as the group (thousandths). Registered in commit 59d7e1fc; judged in `DeamJudge`. Generated: do
not edit.
-/

namespace TTLib.Books.MusicArts.DeamRaters

def songs : Nat := {k}
def series : Nat := {n}
def icc : Int := {round(1000 * icc)}
/-- R3 (amended in commit 70382b56): raters with at least 5 complete series, their series, ICC(1) by rater. -/
def raters : Nat := {kr}
def raterSeries : Nat := {nr}
def iccRater : Int := {round(1000 * iccr)}

end TTLib.Books.MusicArts.DeamRaters
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
