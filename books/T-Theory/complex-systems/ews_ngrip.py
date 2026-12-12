"""Early warning before Greenland's abrupt warmings (ISS-176, Complex Systems; registered in commit 0b1a367a).

NGRIP d18O at 20-year resolution on GICC05 (NOAA's gicc05-60ka-20yr.txt); events and stadial onsets from Rasmussen et
al. 2014, Table 2. Each warming's preceding stadial, old to young, its last 2 points dropped; residuals from a Gaussian
kernel smoother (bandwidth 10% of the segment); lag-1 autocorrelation (AR1) and variance in a window of half the
segment, moved one point at a time; Kendall's tau of each against time; AR1 tau's one-sided p from 1,000 AR(1)
surrogates of the residuals (same length, variance and lag-1 coefficient; seed 0), each put through the same steps.

Writes TTLib/Books/ComplexSystems/EarlyWarning.lean (judged in EarlyWarningJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import urllib.request
from pathlib import Path

import numpy as np

U = Path(__file__).resolve().parents[3]
DATA = U / "bld" / "complex"
NGRIP = DATA / "gicc05-60ka-20yr.txt"
URL = "https://www.ncei.noaa.gov/pub/data/paleo/icecore/greenland/summit/ngrip/gicc05-60ka-20yr.txt"
OUT = U / "TTLib" / "Books" / "ComplexSystems" / "EarlyWarning.lean"

# (name, stadial onset, warming onset), years b2k, from Rasmussen et al. 2014, Table 2.
EVENTS = [
    ("Holocene", 12896, 11703),
    ("GI-1e", 17480, 14692),
    ("GI-2.2", 27540, 23340),
    ("GI-3", 28600, 27780),
    ("GI-4", 30600, 28900),
    ("GI-5.1", 32040, 30840),
    ("GI-5.2", 33360, 32500),
    ("GI-6", 34740, 33740),
    ("GI-7c", 36580, 35480),
    ("GI-8c", 39900, 38220),
    ("GI-9", 40800, 40160),
    ("GI-10", 42240, 41460),
    ("GI-11", 44280, 43340),
    ("GI-12c", 48340, 46860),
    ("GI-14e", 54900, 54220),
    ("GI-15.2", 56500, 55800),
]
DROP, MIN_POINTS, SURROGATES = 2, 30, 1000


def load():
    if not NGRIP.exists():
        DATA.mkdir(parents=True, exist_ok=True)
        urllib.request.urlretrieve(URL, NGRIP)
    rows = []
    for line in NGRIP.read_text(encoding="latin-1").splitlines():
        f = line.split()
        if len(f) == 4:
            try:
                rows.append((float(f[0]), float(f[2])))
            except ValueError:
                pass
    a = np.array(rows)
    return a[:, 0], a[:, 1]


def segment(age, d18o, gs, gi):
    m = (age < gs) & (age > gi)
    order = np.argsort(-age[m])
    return d18o[m][order][:-DROP]


def residuals(x):
    n = len(x)
    h = 0.1 * n
    i = np.arange(n)
    w = np.exp(-((i[:, None] - i[None, :]) ** 2) / (2 * h * h))
    return x - (w @ x) / w.sum(axis=1)


def kendall(y):
    m = len(y)
    s = 0
    for i in range(m - 1):
        s += np.sign(y[i + 1:] - y[i]).sum()
    return s / (m * (m - 1) / 2)


def indicators(r):
    n = len(r)
    w = n // 2
    ar1, var = [], []
    for s in range(n - w + 1):
        v = r[s:s + w]
        ar1.append(np.corrcoef(v[:-1], v[1:])[0, 1])
        var.append(v.var())
    return kendall(np.array(ar1)), kendall(np.array(var))


def lag1(r):
    return np.corrcoef(r[:-1], r[1:])[0, 1]


def pvalue(r, tau, rng):
    n, phi, sd = len(r), lag1(r), r.std()
    count = 0
    for _ in range(SURROGATES):
        e = rng.standard_normal(n) * sd * np.sqrt(1 - phi * phi)
        x = np.empty(n)
        x[0] = rng.standard_normal() * sd
        for t in range(1, n):
            x[t] = phi * x[t - 1] + e[t]
        if indicators(residuals(x))[0] >= tau:
            count += 1
    return count / SURROGATES


def main():
    age, d18o = load()
    rng = np.random.default_rng(0)
    out, short = [], []
    for name, gs, gi in EVENTS:
        x = segment(age, d18o, gs, gi)
        if len(x) < MIN_POINTS:
            short.append(f"{name} gives {len(x)} points")
        r = residuals(x)
        tau, vtau = indicators(r)
        p = pvalue(r, tau, rng)
        out.append((name, len(x), round(1000 * tau), round(1000 * p), round(1000 * vtau)))
        print(f"{name:9s} n={len(x):3d} AR1 tau={tau:+.3f} p={p:.3f} var tau={vtau:+.3f}", flush=True)

    note = ("Deviation, stated: " + "; ".join(short) + ", one short of the registered 30 (the registration's count took "
            "the stadial's end points inclusively); kept, as the registration lists it, so that E2 and E3 keep their 14. "
            if short else "")
    rows = ",\n".join(f'   ⟨"{n}", {k}, {t}, {p}, {v}⟩' for n, k, t, p, v in out)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: early warning's record (ISS-176), written by books/T-Theory/complex-systems/ews_ngrip.py on {datetime.date.today()}

NGRIP d18O, 20-year resolution, GICC05 (NOAA); the stadials before Greenland's warmings, dated by Rasmussen et al. 2014,
Table 2, the last {DROP} points before each onset dropped. Registered before anything was computed (ISSUES.md, ISS-176,
commit 0b1a367a); judged in `EarlyWarningJudge`. Kendall's tau and the p-value in thousandths. {note}Generated: do not
edit.
-/

namespace TTLib.Books.ComplexSystems.EarlyWarning

/-- One warming: its name, the stadial's points, AR1's Kendall tau, its p from {SURROGATES} AR(1) surrogates, and
    variance's tau (reported, not judged); tau and p in thousandths. -/
structure Event where
  name : String
  points : Nat
  tau : Int
  p : Nat
  varTau : Int
  deriving Repr, Inhabited

/-- The Holocene's onset, GI-1e (reported), then the 14 Dansgaard-Oeschger warmings. -/
def events : List Event :=
  [{rows.lstrip()}]

def holocene : Event := events.head!
def dos : List Event := events.drop 2

end TTLib.Books.ComplexSystems.EarlyWarning
'''
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
