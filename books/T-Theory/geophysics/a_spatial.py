"""a_spatial.py: aftershocks in space, the Yukawa form against a power law (ISS-176, chapter A; registered 4ea6c83d).

Chapter K's catalogue and mainshocks (SED 2010-2024; ML >= 3.5, none within 10 km and 30 days after a larger event);
their aftershocks M >= 1.6, 0.01-10 days after, epicentral distance 0.5-30 km, stacked. Maximum likelihood on the
distances r in [0.5, 30] km, each model with a uniform background (areal density constant, its fraction fitted):
Y, areal density e^(-r/lambda)/r, so the distance density e^(-r/lambda); P, areal density (r^2 + d^2)^(-q), the
distance density r (r^2 + d^2)^(-q). A1: AIC(Y) <= AIC(P).

Writes TTLib/Books/Geophysics/Spatial.lean (judged in AJudge.lean). Moves data; decides nothing.
"""
import math
from datetime import date

import numpy as np
from scipy.optimize import minimize

import k_aftershocks as K
import sed_sensitivity as sens

U = K.U
OUT = U / "TTLib" / "Books" / "Geophysics" / "Spatial.lean"
T1, T2 = 0.01, 10.0
R1, R2 = 0.5, 30.0
BG_NORM = (R2 ** 2 - R1 ** 2) / 2


def distances():
    evs = sorted((e for e in sens.events() if e["mag"] >= K.MMIN - 1e-9), key=lambda e: e["t"])
    mains = K.sequences(evs)
    rs = []
    for m in mains:
        ev = m["event"]
        for e in evs:
            dt = e["t"] - ev["t"]
            if T1 <= dt <= T2:
                r = K.dist_km(ev, e)
                if R1 <= r <= R2:
                    rs.append(r)
    return len(mains), np.array(rs)


def sig(x):
    return 1 / (1 + math.exp(-x))


def nll_y(x, r):
    lam, beta = math.exp(x[0]), sig(x[1])
    z = lam * (math.exp(-R1 / lam) - math.exp(-R2 / lam))
    pdf = (1 - beta) * np.exp(-r / lam) / z + beta * r / BG_NORM
    return -float(np.sum(np.log(pdf)))


def nll_p(x, r):
    d, q, beta = math.exp(x[0]), 0.5 + math.exp(x[1]), sig(x[2])
    if abs(q - 1) < 1e-6:
        z = 0.5 * math.log((R2 ** 2 + d ** 2) / (R1 ** 2 + d ** 2))
    else:
        z = ((R2 ** 2 + d ** 2) ** (1 - q) - (R1 ** 2 + d ** 2) ** (1 - q)) / (2 * (1 - q))
    pdf = (1 - beta) * r * (r ** 2 + d ** 2) ** (-q) / z + beta * r / BG_NORM
    return -float(np.sum(np.log(pdf)))


def best(f, r, starts):
    out = None
    for x0 in starts:
        res = minimize(f, x0, args=(r,), method="Nelder-Mead", options={"maxiter": 20000, "xatol": 1e-8, "fatol": 1e-8})
        if out is None or res.fun < out.fun:
            out = res
    return out


def main():
    nmain, r = distances()
    n = len(r)
    print(f"{nmain} mainshocks; {n} aftershocks within {R1}-{R2} km, {T1}-{T2} days")
    ys = [[math.log(l), b] for l in (0.5, 1, 2, 5, 10) for b in (-3, -1, 0)]
    ps = [[math.log(d), math.log(q - 0.5), b] for d in (0.2, 1, 3) for q in (0.8, 1.2, 2.0, 3.0) for b in (-3, -1)]
    fy, fp = best(nll_y, r, ys), best(nll_p, r, ps)
    aic_y, aic_p = 2 * 2 + 2 * fy.fun, 2 * 3 + 2 * fp.fun
    lam, by = math.exp(fy.x[0]), sig(fy.x[1])
    d, q, bp = math.exp(fp.x[0]), 0.5 + math.exp(fp.x[1]), sig(fp.x[2])
    print(f"Y: lambda {lam:.3f} km, background {by:.3f}, AIC {aic_y:.2f}")
    print(f"P: d {d:.3f} km, q {q:.3f}, background {bp:.3f}, AIC {aic_p:.2f}")
    med = float(np.median(r))

    def qq(x, k=3):
        return f"({int(round(x * 10 ** k))} / {10 ** k} : ℚ)"

    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Geophysics: chapter A's record (ISS-176), written by books/T-Theory/geophysics/a_spatial.py on {date.today()}

Aftershocks in space: chapter K's {nmain} mainshocks, their aftershocks M >= 1.6, 0.01-10 days after and 0.5-30 km away,
stacked; maximum likelihood of the distances under Y (the Yukawa areal density e^(-r/lambda)/r) and P (the power law
(r^2 + d^2)^(-q)), each with a uniform background. Registered before any distance was computed (ISSUES.md, ISS-176,
commit 4ea6c83d); judged in `AJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Geophysics.Spatial

def mainshocks : ℕ := {nmain}
def aftershocks : ℕ := {n}

/-- AIC of each model (Y: 2 parameters; P: 3). -/
def aicY : ℚ := {qq(aic_y, 2)}
def aicP : ℚ := {qq(aic_p, 2)}

/-- Y's range (km) and background fraction; P's core (km), exponent and background fraction. -/
def lambda : ℚ := {qq(lam)}
def backgroundY : ℚ := {qq(by)}
def core : ℚ := {qq(d)}
def exponent : ℚ := {qq(q)}
def backgroundP : ℚ := {qq(bp)}

/-- The median distance (km). -/
def median : ℚ := {qq(med)}

end TTLib.Books.Geophysics.Spatial
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print(f"wrote {OUT}")


if __name__ == "__main__":
    main()
