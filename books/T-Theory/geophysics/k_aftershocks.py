#!/usr/bin/env python3
"""k_aftershocks.py (ISS-176, chapter K): nucleation and aftershocks, Omori-Utsu and ETAS on the Swiss catalogue.

Moves and computes data; Lean decides (TTLib/Books/Geophysics/Aftershocks.lean, written here, judged by
TTLib/Books/Geophysics/KJudge.lean, which also proves the theory: Dieterich's rate against Kramers'). Registered before
it was computed (ISSUES.md, ISS-176, commit af07e746):

  events      the pilot's catalogue (SED, 2010-2024, ML, 0.1 bins) at M >= 1.6 (chapter G's)
  mainshock   ML >= 3.5, not within 10 km and 30 days after a larger event
  aftershocks M >= 1.6, within 10 km (epicentral) and 0.01 to 100 days after the mainshock
  K1          the stacked aftershock times, one Omori-Utsu fit n(t) = K / (t + c)^p by maximum likelihood on
              [0.01, 100] days (Ogata 1983); the 95% interval of p by 1000 bootstrap resamples of the mainshocks
  K2          a temporal ETAS model (mu, K, alpha, c, p; Ogata 1988) by maximum likelihood on the whole catalogue at
              M >= 1.6; n = K beta / (beta - alpha) c^(1-p) / (p - 1), beta = b ln 10, b by Aki-Utsu at 1.6

Usage: python books/T-Theory/geophysics/k_aftershocks.py   (reads the catalogue cached by sed_bvalues.py)
"""
import math
import random
from datetime import datetime, timezone

import numpy as np
from scipy.optimize import minimize

import sed_bvalues as pilot
import sed_sensitivity as sens

U = pilot.U
OUT_LEAN = U / "TTLib" / "Books" / "Geophysics" / "Aftershocks.lean"
MMIN, MMAIN, R_KM, FOREWIN, T1, T2 = 1.6, 3.5, 10.0, 30.0, 0.01, 100.0
BOOT, SEED = 1000, 20261212


def dist_km(a, b):
    la1, la2 = math.radians(a["lat"]), math.radians(b["lat"])
    h = math.sin((la2 - la1) / 2) ** 2 + math.cos(la1) * math.cos(la2) * math.sin(math.radians(b["lon"] - a["lon"]) / 2) ** 2
    return 2 * 6371.0 * math.asin(math.sqrt(h))


def sequences(evs):
    mains = []
    for j, m in enumerate(evs):
        if m["mag"] < MMAIN - 1e-9:
            continue
        shadowed = any(evs[i]["mag"] > m["mag"] + 1e-9 and 0 <= m["t"] - evs[i]["t"] <= FOREWIN
                       and dist_km(evs[i], m) <= R_KM for i in range(j))
        if shadowed:
            continue
        after = [e["t"] - m["t"] for e in evs if T1 <= e["t"] - m["t"] <= T2 and dist_km(m, e) <= R_KM]
        mains.append({"event": m, "times": after})
    return mains


def omori_integral(c, p, a=T1, b=T2):
    if abs(p - 1) < 1e-9:
        return math.log((b + c) / (a + c))
    return ((b + c) ** (1 - p) - (a + c) ** (1 - p)) / (1 - p)


def omori_fit(times):
    t = np.asarray(times)
    n = len(t)

    def nll(x):
        c, p = math.exp(x[0]), x[1]
        integ = omori_integral(c, p)
        if not (integ > 0 and math.isfinite(integ)):
            return 1e30
        k = n / integ
        return -(n * math.log(k) - p * np.log(t + c).sum() - n)

    best = None
    for c0 in (0.01, 0.1, 1.0):
        for p0 in (0.8, 1.0, 1.3):
            r = minimize(nll, [math.log(c0), p0], method="L-BFGS-B", bounds=[(math.log(1e-4), math.log(10.0)), (0.2, 3.0)])
            if best is None or r.fun < best.fun:
                best = r
    c, p = math.exp(best.x[0]), best.x[1]
    return n / omori_integral(c, p), c, p


def etas_nll(params, t, w_mag, T):
    mu, k, alpha, c, p = params
    w = k * np.exp(alpha * w_mag)
    lam = np.full(len(t), mu)
    block = 400
    for s in range(1, len(t), block):
        e = min(s + block, len(t))
        dt = t[s:e, None] - t[None, :e - 1]
        mask = dt > 0
        contrib = np.where(mask, np.power(np.where(mask, dt, 1.0) + c, -p), 0.0)
        lam[s:e] += contrib @ w[:e - 1]
    if np.any(lam <= 0):
        return 1e30
    tail = (np.power(T - t + c, 1 - p) - c ** (1 - p)) / (1 - p) if abs(p - 1) > 1e-9 else np.log((T - t + c) / c)
    return -(np.log(lam).sum() - mu * T - (w * tail).sum())


def etas_fit(evs):
    t0 = evs[0]["t"]
    t = np.array([e["t"] - t0 for e in evs])
    T = t[-1] + 1e-6
    w_mag = np.array([e["mag"] - MMIN for e in evs])

    def f(x):
        return etas_nll([math.exp(x[0]), math.exp(x[1]), x[2], math.exp(x[3]), x[4]], t, w_mag, T)

    x0 = [math.log(len(t) / T * 0.5), math.log(0.02), 1.0, math.log(0.01), 1.1]
    r = minimize(f, x0, method="Nelder-Mead", options={"maxiter": 4000, "xatol": 1e-4, "fatol": 1e-3})
    r = minimize(f, r.x, method="Nelder-Mead", options={"maxiter": 4000, "xatol": 1e-5, "fatol": 1e-4})
    mu, k, alpha, c, p = math.exp(r.x[0]), math.exp(r.x[1]), r.x[2], math.exp(r.x[3]), r.x[4]
    return {"mu": mu, "k": k, "alpha": alpha, "c": c, "p": p, "nll": r.fun, "T": T, "events": len(t)}


def q(x, d=4):
    """A float as an exact Lean rational with d decimals."""
    s = round(x * 10 ** d)
    return f"({s} / {10 ** d} : ℚ)"


def main():
    evs = sorted((e for e in sens.events() if e["mag"] >= MMIN - 1e-9), key=lambda e: e["t"])
    mains = sequences(evs)
    stacked = [x for m in mains for x in m["times"]]
    k1, c1, p1 = omori_fit(stacked)
    print(f"{len(evs)} events at M >= {MMIN}; {len(mains)} mainshocks at ML >= {MMAIN}; {len(stacked)} aftershocks; "
          f"Omori-Utsu K {k1:.2f} c {c1:.4f} p {p1:.3f}")
    rng = random.Random(SEED)
    ps = []
    for _ in range(BOOT):
        sample = [rng.choice(mains) for _ in mains]
        times = [x for m in sample for x in m["times"]]
        if len(times) >= 10:
            ps.append(omori_fit(times)[2])
    ps.sort()
    lo, hi = ps[int(0.025 * len(ps))], ps[int(0.975 * len(ps)) - 1]
    print(f"K1: p {p1:.3f}, 95% interval [{lo:.3f}, {hi:.3f}] from {len(ps)} resamples")
    b = pilot.b_mle([e["mag"] for e in evs], MMIN)[0]
    beta = b * math.log(10)
    et = etas_fit(evs)
    finite = et["p"] > 1 and et["alpha"] < beta
    n = (et["k"] * beta / (beta - et["alpha"]) * et["c"] ** (1 - et["p"]) / (et["p"] - 1)) if finite else float("inf")
    print(f"K2: ETAS mu {et['mu']:.4f}/day K {et['k']:.5f} alpha {et['alpha']:.3f} c {et['c']:.5f} p {et['p']:.4f}; "
          f"b {b:.3f}; n {n:.3f}")
    stamp = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    mlines = "\n".join(f"  ⟨\"{datetime.fromtimestamp(m['event']['t'] * 86400, timezone.utc).strftime('%Y-%m-%d')}\", "
                       f"{q(m['event']['mag'], 1)}, {len(m['times'])}⟩," for m in mains).rstrip(",")
    lean = f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Geophysics: chapter K's record (ISS-176), written by books/T-Theory/geophysics/k_aftershocks.py on {stamp}

The Swiss catalogue (SED, 2010-2024) at M ≥ {MMIN}: the mainshocks (ML ≥ {MMAIN}, none within {R_KM:g} km and
{FOREWIN:g} days after a larger event), their aftershocks ({T1:g} to {T2:g} days, within {R_KM:g} km), the stacked
Omori-Utsu fit and its bootstrap interval for p; the temporal ETAS fit and its branching ratio n. Registered before it
was computed (ISSUES.md, ISS-176, commit af07e746); judged in `KJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Geophysics.Aftershocks

/-- A mainshock: its date, magnitude and number of aftershocks. -/
structure Mainshock where
  date : String
  mag : ℚ
  aftershocks : ℕ
  deriving Repr

def events : ℕ := {len(evs)}

def mainshocks : List Mainshock := [
{mlines}]

/-- The stacked Omori-Utsu fit: p and its 95% bootstrap interval ({len(ps)} resamples). -/
def pHat : ℚ := {q(p1)}
def pLo : ℚ := {q(lo)}
def pHi : ℚ := {q(hi)}
def cHat : ℚ := {q(c1, 5)}

/-- The temporal ETAS fit and b (Aki-Utsu at 1.6). -/
def etasMu : ℚ := {q(et['mu'], 5)}
def etasK : ℚ := {q(et['k'], 6)}
def etasAlpha : ℚ := {q(et['alpha'])}
def etasC : ℚ := {q(et['c'], 6)}
def etasP : ℚ := {q(et['p'])}
def bValue : ℚ := {q(b)}

/-- Is the ETAS branching ratio finite (p > 1 and alpha < beta), and its value (the script's; c^(1-p) is irrational). -/
def nFinite : Bool := {'true' if finite else 'false'}
def nEtas : ℚ := {q(n if finite else 999.0)}

end TTLib.Books.Geophysics.Aftershocks
"""
    OUT_LEAN.write_text(lean, encoding="utf-8", newline="\n")
    print(f"-> {OUT_LEAN.relative_to(U)}")


if __name__ == "__main__":
    main()
