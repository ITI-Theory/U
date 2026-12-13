"""The single file with the leader's pull: the full velocity difference model (ISS-176, Complex Systems; registered in
commit d5e44236 after crowd_singlefile.py's W1-W3 and because of them).

Same data, preprocessing and pooled even-flow fit V(h) as crowd_singlefile.py (imported from it). The FVD model
dv/dt = a (V(h) - v) + lam (v_ahead - v): a and lam by least squares through the origin, pooled, each run weighted
equally. Per run: the linear margin on a ring of N, m = a (2 - c) V'(hbar) - a^2 - a lam (2 + c) - 2 lam^2 c with
c = 1 - cos(2 pi / N) (positive: unstable); observed and simulated stop-and-go (at least 10% of walker-frames slower than
0.1 m/s; a simulation that runs away, walkers passing through each other, counts as not
reproducing it: resolved against the claim after the first run showed runaways). Writes TTLib/Books/ComplexSystems/CrowdFvd.lean (judged in CrowdFvdJudge.lean). Moves data and fits; decides
nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np
from scipy.optimize import curve_fit

sys.path.insert(0, str(Path(__file__).resolve().parent))
import crowd_singlefile as cs  # noqa: E402

OUT = cs.ROOT / "TTLib" / "Books" / "ComplexSystems" / "CrowdFvd.lean"
SLOW = 0.1


def ahead_dv(S, V, rows):
    D = np.empty((len(rows), S.shape[1]))
    for n, f in enumerate(rows):
        o = np.argsort(np.mod(S[f], cs.L))
        D[n, o] = V[f, np.roll(o, -1)] - V[f, o]
    return D


def simulate(N, p, a, lam):
    hbar = cs.L / N
    x = np.arange(N) * hbar
    x[0] += 0.01 * hbar
    v = np.full(N, cs.V_of(hbar, *p))

    def rhs(x, v):
        h = np.roll(x, -1) - x
        h[-1] += cs.L
        return v, a * (cs.V_of(h, *p) - v) + lam * (np.roll(v, -1) - v)

    dt, T = 0.05, 300.0
    samples, nxt, t = [], 200.0, 0.0
    away = False
    while t < T - 1e-9:
        k1x, k1v = rhs(x, v)
        k2x, k2v = rhs(x + dt / 2 * k1x, v + dt / 2 * k1v)
        k3x, k3v = rhs(x + dt / 2 * k2x, v + dt / 2 * k2v)
        k4x, k4v = rhs(x + dt * k3x, v + dt * k3v)
        xn = x + dt / 6 * (k1x + 2 * k2x + 2 * k3x + k4x)
        vn = v + dt / 6 * (k1v + 2 * k2v + 2 * k3v + k4v)
        while nxt <= t + dt + 1e-12 and nxt < T + 1e-9:
            samples.append(v + (vn - v) * (nxt - t) / dt)
            nxt += 1 / cs.FPS
        x, v, t = xn, vn, t + dt
        h = np.roll(x, -1) - x
        h[-1] += cs.L
        if not (np.all(np.isfinite(v)) and h.min() > 0):
            away = True
            break
    if away:
        return 0.0, True
    return float(np.mean(np.concatenate(samples) < SLOW)), False


def main():
    cs.fetch()
    runs = []
    for i in range(1, 7):
        S, N, _ = cs.load(cs.DATA / f"PHASE_SEP_{i}.h5")
        V, A, rows = cs.derived(S)
        H, _ = cs.headways(S, rows)
        D = ahead_dv(S, V, rows)
        runs.append(dict(i=i, N=N, v=V[rows].ravel(), a=A[rows].ravel(), h=H.ravel(), dv=D.ravel()))
    h = np.concatenate([r["h"] for r in runs])
    v = np.concatenate([r["v"] for r in runs])
    acc = np.concatenate([r["a"] for r in runs])
    dv = np.concatenate([r["dv"] for r in runs])
    wt = np.concatenate([np.full(len(r["h"]), 1 / len(r["h"])) for r in runs])
    p, _ = curve_fit(cs.V_of, h, v, p0=(0.6, 0.8, 0.3), sigma=1 / np.sqrt(wt), bounds=([0, 0, 0.01], [5, 5, 5]),
                     maxfev=20000)
    g = cs.V_of(h, *p) - v
    X = np.column_stack([g, dv]) * np.sqrt(wt)[:, None]
    a, lam = np.linalg.lstsq(X, acc * np.sqrt(wt), rcond=None)[0]
    print(f"fit: v0 {p[0]:.4f} hc {p[1]:.4f} w {p[2]:.4f}  a {a:.4f}  lam {lam:.4f}", flush=True)
    rows = []
    for r in sorted(runs, key=lambda r: r["N"]):
        N = r["N"]
        hbar = cs.L / N
        c = 1 - np.cos(2 * np.pi / N)
        m = a * (2 - c) * cs.dV(hbar, *p) - a * a - a * lam * (2 + c) - 2 * lam * lam * c
        slow = float(np.mean(r["v"] < SLOW))
        sslow, away = simulate(N, p, a, lam)
        print(f"N {N:2} margin {m:+.5f}  observed slow {slow:.3f}  simulated slow {sslow:.3f}  ran away {away}",
              flush=True)
        rows.append((N, round(1e6 * m), round(1e4 * slow), round(1e4 * sslow), str(away).lower()))
    body = ",\n   ".join("⟨" + ", ".join(str(x) for x in row) + "⟩" for row in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the single file with the leader's pull, the record (ISS-176), written by
books/T-Theory/complex-systems/crowd_fvd.py on {datetime.date.today()}

Juelich BaSiGo single file (DOI 10.34735/ped.2013.7), the full velocity difference model fitted pooled: a and lam in
millionths of 1/s. Per run, in order of N: N, the ring margin (millionths; positive: the even flow unstable), the
observed and the simulated fraction of walker-frames slower than 0.1 m/s (ten-thousandths), and whether the simulation
ran away (walkers passing through each other or speeds unbounded; its fraction then 0). Registered in commit d5e44236;
judged in `CrowdFvdJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.CrowdFvd

structure Run where
  n : Nat
  margin : Int
  slowObs : Nat
  slowSim : Nat
  ranAway : Bool
  deriving Repr

def a : Int := {round(1e6 * a)}
def lam : Int := {round(1e6 * lam)}

def runs : List Run :=
  [{body}]

end TTLib.Books.ComplexSystems.CrowdFvd
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
