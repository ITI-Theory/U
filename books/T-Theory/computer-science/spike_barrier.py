"""Computer Science: the tall thin barrier (ISS-176). Quantum adiabatic, thermal and semiclassical crossing of
Farhi, Goldstone and Gutmann's spike.

Registered before any code was written (ISSUES.md, ISS-176, commit 8face325). Moves data only: the verdicts are
Lean's (TTLib/Books/ComputerScience/SpikeJudge.lean). Writes TTLib/Books/ComputerScience/Spike.lean.
"""
import datetime
import math
from pathlib import Path

import numpy as np
from scipy.linalg import eigh_tridiagonal
from scipy.optimize import minimize_scalar
from scipy.stats import binom

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "TTLib" / "Books" / "ComputerScience" / "Spike.lean"
NS = [16, 32, 64, 128, 256, 512]


def cost(n, kind):
    w = np.arange(n + 1, dtype=float)
    h = math.sqrt(n)
    if kind == "thin":
        spike = w == n // 4
    else:
        spike = np.abs(w - n / 4) < math.sqrt(n) / 2
    return w + h * spike, spike


def gap(n, f, s):
    w = np.arange(n + 1)
    d = (1 - s) * n / 2 + s * f
    e = -(1 - s) * 0.5 * np.sqrt((w[:-1] + 1) * (n - w[:-1]))
    ev = eigh_tridiagonal(d, e, select="i", select_range=(0, 1), eigvals_only=True)
    return ev[1] - ev[0]


def min_gap(n, f):
    grid = np.linspace(0, 1, 2001)
    g = np.array([gap(n, f, s) for s in grid])
    i = int(np.argmin(g))
    lo, hi = grid[max(i - 1, 0)], grid[min(i + 1, len(grid) - 1)]
    r = minimize_scalar(lambda s: gap(n, f, s), bounds=(lo, hi), method="bounded",
                        options={"xatol": 1e-14})
    return min(g[i], r.fun), (r.x if r.fun < g[i] else grid[i])


def hitting(n, f, T):
    """Expected Metropolis steps from w = n/2 to w = 0 (one random bit flip a step)."""
    w = np.arange(n + 1)
    with np.errstate(over="ignore", under="ignore"):
        up = np.zeros(n + 1)
        down = np.zeros(n + 1)
        up[:-1] = (n - w[:-1]) / n * np.minimum(1.0, np.exp(-(f[1:] - f[:-1]) / T))
        down[1:] = w[1:] / n * np.minimum(1.0, np.exp(-(f[:-1] - f[1:]) / T))
    t = [0.0] * (n + 1)
    t[n] = 1 / down[n] if down[n] > 0 else math.inf
    for k in range(n - 1, 0, -1):
        climb = up[k] * t[k + 1] if up[k] > 0 else 0.0
        t[k] = (1 + climb) / down[k] if down[k] > 0 else math.inf
    tau = sum(t[1:n // 2 + 1])
    return tau if math.isfinite(tau) else math.inf


def best_hitting(n, f):
    Ts = np.exp(np.linspace(math.log(0.02), math.log(5), 400))
    taus = [hitting(n, f, T) for T in Ts]
    i = int(np.argmin(taus))
    return taus[i], Ts[i]


def max_minima(n, spike):
    th = np.linspace(0, math.pi, 4001)
    p = np.sin(th / 2) ** 2
    w = np.arange(n + 1)
    pmf = binom.pmf(w[None, :], n, p[:, None])
    mean_f = n * p + math.sqrt(n) * (pmf[:, spike].sum(axis=1))
    worst = 0
    for s in np.linspace(0, 1, 201):
        E = (1 - s) * n / 2 * (1 - np.sin(th)) + s * mean_f
        m = 0
        if E[0] < E[1]:
            m += 1
        if E[-1] < E[-2]:
            m += 1
        m += int(np.sum((E[1:-1] < E[:-2]) & (E[1:-1] < E[2:])))
        worst = max(worst, m)
    return worst


def main():
    rows = []
    for kind in ("thin", "wide"):
        for n in NS:
            f, spike = cost(n, kind)
            g, s_star = min_gap(n, f)
            tau, T = best_hitting(n, f)
            mm = max_minima(n, spike)
            print(f"{kind} n {n}: width {int(spike.sum())} gap {g:.3e} at s {s_star:.4f}; "
                  f"tau {tau:.3e} at T {T:.3f}; semiclassical minima at most {mm}", flush=True)
            rows.append((0 if kind == "thin" else 1, n, int(spike.sum()), round(g * 1e15), round(s_star * 1e6),
                         round(tau), round(T * 1e6), mm))
    body = ",\n".join("   ⟨" + ", ".join(str(x) for x in r) + "⟩" for r in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the tall thin barrier, its record (ISS-176), written by books/T-Theory/computer-science/spike_barrier.py on {datetime.date.today()}

Farhi, Goldstone and Gutmann's spike: cost f(w) = w plus sqrt(n) at w = n/4 (thin, kind 0) or on every w with
|w - n/4| < sqrt(n)/2 (wide, kind 1). Per landscape: the kind, n, the spike's width (weights), the quantum adiabatic
minimum gap in the symmetric subspace (units of 1e-15) and where (s, millionths), the thermal (Metropolis) expected
steps from w = n/2 to w = 0 at the best fixed temperature and that temperature (millionths), and the most local minima
the semiclassical energy has at any s. Registered before any code was written (ISSUES.md, ISS-176, commit 8face325);
judged in `SpikeJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.Spike

/-- One landscape. -/
structure Row where
  kind : Nat
  n : Nat
  width : Nat
  gap : Nat
  sAt : Nat
  tau : Nat
  temp : Nat
  minima : Nat
  deriving Repr, Inhabited

def rows : List Row :=
  [{body.lstrip()}]

end TTLib.Books.ComputerScience.Spike
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
