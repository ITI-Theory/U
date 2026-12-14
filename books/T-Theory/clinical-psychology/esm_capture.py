"""State capture in one person's daily life (ISS-176, Clinical Psychology, WC1-WC2; registered in commit cd97c11c before
the data were downloaded).

Kossakowski, Groot, Haslbeck, Borsboom and Wichers (2017), JOPD doi 10.5334/jopd.29, OSF j4fg8 (CC BY 4.0): one person,
momentary assessments over 239 days. The item mood_down ("I feel down"), beep-level in time order (date, then beep
number), missing beeps dropped. WC1: Sarle's bimodality coefficient of the raw item (ppe/public_goods.bc). WC2: the
series minus a centred rolling median over 70 beeps; the mean length of runs above its median, against 1,000 Gaussian
AR(1) surrogates matched to its mean, variance and lag-1 autocorrelation (numpy seed 0), each run length taken above the
surrogate's own median. --discrete (WC3, registered in commit 20dd31c6 after WC2's flaw): each surrogate an AR(1) matched to
the raw item's mean, variance and lag-1 autocorrelation, rounded to whole steps and clipped to the item's observed
range, then detrended by the same rolling median; adds surrogate95d to the record. --composite (WC4, registered in commit
3a039fcd): the same as WC3 on the beep's mean of seven negative-affect items (steps of 1/7). Writes TTLib/Books/ClinicalPsychology/EsmCapture.lean (judged in EsmCaptureJudge.lean). Moves
data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np
import pandas as pd

U = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(U / "books" / "T-Theory" / "ppe"))
import public_goods as pg  # noqa: E402

CSV = U / "bld" / "data" / "esm" / "ESMdata" / "ESMdata.csv"
OUT = U / "TTLib" / "Books" / "ClinicalPsychology" / "EsmCapture.lean"


NEG = ["mood_down", "mood_irritat", "mood_lonely", "mood_anxious", "mood_suspic", "mood_guilty", "mood_doubt"]


def detrend(z):
    return z - pd.Series(z).rolling(70, center=True, min_periods=1).median().to_numpy()


def discrete_p95(x, step):
    mx, vx = x.mean(), x.var()
    px = float(np.corrcoef(x[:-1], x[1:])[0, 1])
    rng = np.random.default_rng(0)
    out = []
    for _ in range(1000):
        z = np.empty(len(x))
        z[0] = rng.normal(0, np.sqrt(vx))
        e = rng.normal(0, np.sqrt(vx * (1 - px ** 2)), len(x))
        for t in range(1, len(x)):
            z[t] = px * z[t - 1] + e[t]
        z = np.clip(np.round((z + mx) / step) * step, x.min(), x.max())
        out.append(mean_run(detrend(z)))
    return px, float(np.percentile(out, 95)), float(np.median(out))


def mean_run(x):
    above = x > np.median(x)
    runs, n = [], 0
    for a in above:
        if a:
            n += 1
        elif n:
            runs.append(n)
            n = 0
    if n:
        runs.append(n)
    return float(np.mean(runs))


def main():
    d = pd.read_csv(CSV)
    d["when"] = pd.to_datetime(d["date"], dayfirst=True)
    d = d.sort_values(["when", "beepno"])
    x = d["mood_down"].dropna().to_numpy(float)
    print(f"beeps with the item: {len(x)}; dates {d['when'].min().date()} to {d['when'].max().date()}")
    b = pg.bc(x)
    y = x - pd.Series(x).rolling(70, center=True, min_periods=1).median().to_numpy()
    mu, var = y.mean(), y.var()
    phi = float(np.corrcoef(y[:-1], y[1:])[0, 1])
    obs = mean_run(y)
    rng = np.random.default_rng(0)
    sur = []
    for _ in range(1000):
        z = np.empty(len(y))
        z[0] = rng.normal(0, np.sqrt(var))
        e = rng.normal(0, np.sqrt(var * (1 - phi ** 2)), len(y))
        for t in range(1, len(y)):
            z[t] = phi * z[t - 1] + e[t]
        sur.append(mean_run(z + mu))
    p95 = float(np.percentile(sur, 95))
    p95d = None
    if "--discrete" in sys.argv:
        mx, vx = x.mean(), x.var()
        px = float(np.corrcoef(x[:-1], x[1:])[0, 1])
        rng = np.random.default_rng(0)
        surd = []
        for _ in range(1000):
            z = np.empty(len(x))
            z[0] = rng.normal(0, np.sqrt(vx))
            e = rng.normal(0, np.sqrt(vx * (1 - px ** 2)), len(x))
            for t in range(1, len(x)):
                z[t] = px * z[t - 1] + e[t]
            z = np.clip(np.round(z + mx), x.min(), x.max())
            surd.append(mean_run(z - pd.Series(z).rolling(70, center=True, min_periods=1).median().to_numpy()))
        p95d = float(np.percentile(surd, 95))
        print(f"WC3 raw lag-1 {px:.3f}; discrete surrogate 95th {p95d:.3f} (median {np.median(surd):.3f})")
    comp = None
    if "--composite" in sys.argv:
        c = d[NEG].dropna().mean(axis=1).to_numpy(float)
        pc, c95, cmed = discrete_p95(c, 1 / 7)
        comp = (len(c), mean_run(detrend(c)), c95)
        print(f"WC4 composite: {len(c)} beeps, lag-1 {pc:.3f}, mean run {comp[1]:.3f} vs discrete surrogate 95th {c95:.3f} "
              f"(median {cmed:.3f}); rolling median range {np.ptp(c - detrend(c)):.3f}; BC {pg.bc(c):.3f}")
    print(f"WC1 BC {b:.3f} | WC2 lag-1 {phi:.3f}, mean run {obs:.3f} vs surrogate 95th {p95:.3f} "
          f"(median {np.median(sur):.3f})")
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Clinical Psychology: state capture in one person's daily life, the record (ISS-176), written by
books/T-Theory/clinical-psychology/esm_capture.py on {datetime.date.today()}

Kossakowski et al. 2017 (CC BY 4.0), the item "I feel down", {len(x)} momentary assessments: the raw item's bimodality
coefficient; the detrended series' lag-1 autocorrelation, its mean run length above the median, and the 95th
percentile of that statistic in 1,000 matched AR(1) surrogates (all thousandths). Registered in commit cd97c11c;
judged in `EsmCaptureJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ClinicalPsychology.EsmCapture

def beeps : Nat := {len(x)}
def bc : Int := {round(1000 * b)}
def lag1 : Int := {round(1000 * phi)}
def meanRun : Int := {round(1000 * obs)}
def surrogate95 : Int := {round(1000 * p95)}
{f"/-- WC3 (registered in commit 20dd31c6): the discrete surrogates' 95th percentile. -/{chr(10)}def surrogate95d : Int := {round(1000 * p95d)}{chr(10)}" if p95d is not None else ""}{f"/-- WC4 (registered in commit 3a039fcd): the negative-affect composite's beeps, mean run and discrete surrogates' 95th. -/{chr(10)}def composite : Nat × Int × Int := ({comp[0]}, {round(1000 * comp[1])}, {round(1000 * comp[2])}){chr(10)}" if comp is not None else ""}
end TTLib.Books.ClinicalPsychology.EsmCapture
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
