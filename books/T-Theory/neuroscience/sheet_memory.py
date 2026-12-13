"""The working model, steps 2b and 3: the nonlinear sheet with its memory layer (ISS-180; registered in commit 9c0ec44a
before any code).

Step 2's sheet (the median set, 32 x 32, RK4 0.5 ms) with the cortical source entering the wave as tanh(u), and the
memory layer: 8 x 8 parcels, Hebbian W over M stored patterns, kappa * W applied to the parcels' mean phi_e. kappa is
calibrated once on one stored pattern without noise; the noise is scaled by the limbic temperature T = T0 (1 + 2 Phi).
W6 (M = 6, cold) and W7 (M = 9, cold against hot). Writes TTLib/Books/Neuroscience/MemoryRun.lean (judged in
MemoryJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import sheet_flat as sf  # noqa: E402

# the readout: "phi" (step 3, the parcels' mean wave field) or "u" (step 3b, the parcels' mean cortical source)
MODE = sys.argv[1] if len(sys.argv) > 1 else "phi"
NAME = "MemoryRun" if MODE == "phi" else "MemoryRunU"
OUT = sf.U / "TTLib" / "Books" / "Neuroscience" / f"{NAME}.lean"
N, P, B = sf.N, 8, 4                  # patches a side, parcels a side, patches per parcel a side
DT, GAMMA, RE = sf.DT, sf.GAMMA, sf.RE
KAPPAS = [0.5, 1, 2, 4, 8, 16]


def parcels(x):
    return x.reshape(P, B, P, B).mean(axis=(1, 3)).ravel()


def to_patches(v):
    return np.kron(v.reshape(P, P), np.ones((B, B)))


def hebb(patterns):
    W = patterns.T @ patterns / len(patterns)
    np.fill_diagonal(W, 0)
    return W


def run(p, seconds, W=None, kappa=0.0, start=None, noise=0.0, linear=False, seed=0, sample_every=20):
    """Integrate the sheet; return the parcel means of phi_e every `sample_every` steps (and u's patch values)."""
    rng = np.random.default_rng(seed)
    a, b = p["alpha"], p["beta"]
    D = max(1, int(round(p["t0"] / 2 / DT)))
    g = dict(ee=p["gee"], ei=p["gei"], es=1.0, se=p["gese"], sr=-1.0, re=-p["gesre"], rs=-p["gsrs"], sn=1.0)
    S = (lambda u: u) if linear else np.tanh
    shape = (N, N)
    y = np.zeros((8,) + shape)
    if start is not None:
        y[0] = to_patches(start)
        y[2] = to_patches(start)
    hist_e = np.zeros((D + 2,) + shape)
    hist_s = np.zeros((D + 2,) + shape)
    steps = int(round(seconds / DT))
    traj, us = [], []

    def deriv(y, de, ds, n):
        pe, pe1, u, u1, s, s1, r, r1 = y
        mem = to_patches(W @ parcels(pe)) * kappa if W is not None and kappa else 0.0
        f = np.empty_like(y)
        f[0] = pe1
        f[1] = GAMMA ** 2 * (S(u) - pe + RE ** 2 * sf.lap(pe)) - 2 * GAMMA * pe1
        f[2] = u1
        f[3] = a * b * (g["ee"] * pe + g["ei"] * S(u) + g["es"] * ds + mem - u) - (a + b) * u1
        f[4] = s1
        f[5] = a * b * (g["se"] * de + g["sr"] * r + g["sn"] * n - s) - (a + b) * s1
        f[6] = r1
        f[7] = a * b * (g["re"] * de + g["rs"] * s - r) - (a + b) * r1
        return f

    for k in range(steps):
        e0, e1 = hist_e[(k - D) % (D + 2)], hist_e[(k - D + 1) % (D + 2)]
        s0, s1 = hist_s[(k - D) % (D + 2)], hist_s[(k - D + 1) % (D + 2)]
        n = rng.standard_normal(shape) * (noise / math.sqrt(DT)) if noise else 0.0
        k1 = deriv(y, e0, s0, n)
        k2 = deriv(y + DT / 2 * k1, (e0 + e1) / 2, (s0 + s1) / 2, n)
        k3 = deriv(y + DT / 2 * k2, (e0 + e1) / 2, (s0 + s1) / 2, n)
        k4 = deriv(y + DT * k3, e1, s1, n)
        y = y + DT / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
        hist_e[(k + 1) % (D + 2)] = y[0]
        hist_s[(k + 1) % (D + 2)] = y[4]
        if not np.isfinite(y[0, 0, 0]):
            return None, None
        if k % sample_every == 0:
            traj.append(parcels(y[0]) if MODE == "phi" else parcels(y[2]))
            us.append(y[2].copy())
    return np.array(traj), np.array(us)


def overlap(xi, pmeans):
    return float(np.mean(xi * np.sign(pmeans)))


def main():
    p = sf.median_params()
    rng = np.random.default_rng(0)
    # T0: the linear sheet's rest fluctuation of u to an RMS of 0.1
    _, us = run(p, 7.0, noise=1.0, linear=True, seed=11)
    rms1 = float(np.sqrt(np.mean(us[len(us) * 2 // 7:] ** 2)))
    T0 = 0.1 / rms1
    print(f"T0 {T0:.4g} (unit-noise RMS of u {rms1:.4g})", flush=True)
    # kappa: the smallest at which one stored pattern persists 2 s without noise
    one = rng.choice([-1.0, 1.0], size=(1, P * P))
    kappa = 0.0
    for kap in KAPPAS:
        traj, _ = run(p, 2.0, W=hebb(one), kappa=kap, start=0.5 * one[0])
        ok = traj is not None and min(overlap(one[0], t) for t in traj[1:]) >= 0.9
        print(f"kappa {kap}: persists {ok}", flush=True)
        if ok:
            kappa = kap
            break

    def trials(M, phi, n, seed):
        r = np.random.default_rng(seed)
        pats = r.choice([-1.0, 1.0], size=(M, P * P))
        W = hebb(pats)
        plan = [(r.integers(M), r.random(P * P) < 0.3, int(r.integers(1 << 30))) for _ in range(n)]
        hits = 0
        for i, (mu, flip, s) in enumerate(plan):
            cue = np.where(flip, -pats[mu], pats[mu])
            traj, _ = run(p, 1.5, W=W, kappa=kappa, start=0.5 * cue, noise=T0 * (1 + 2 * phi), seed=s)
            if traj is not None:
                last = traj[-int(0.5 / (20 * DT)):].mean(axis=0)
                hits += overlap(pats[mu], last) >= 0.9
        return hits

    if kappa == 0.0:
        low = cold = hot = 0
    else:
        low = trials(6, 0.0, 100, 101)
        print(f"W6: M = 6 cold, recalled {low}/100", flush=True)
        cold = trials(9, 0.0, 100, 202)
        hot = trials(9, 1.0, 100, 202)
        print(f"W7: M = 9 cold {cold}/100, hot {hot}/100", flush=True)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, steps 2b and 3: the nonlinear sheet's memory, read through {'the wave field phi_e' if MODE == 'phi' else 'the cortical source u'} (ISS-180), written by books/T-Theory/neuroscience/sheet_memory.py on {datetime.date.today()}

Step 2's sheet with the cortical source through tanh, and the memory layer over 8 x 8 parcels (Hebbian W, kappa times
W on the parcels' mean phi_e). kappa {kappa} (the smallest of {KAPPAS} at which one stored pattern persists 2 s without
noise; 0: none did); T0 {T0:.4g} (the linear sheet's rest RMS of u to 0.1). Recall of 100 cues (30% of signs flipped):
M = 6 cold; M = 9 cold and hot (T = 3 T0). Registered (ISSUES.md, ISS-180, commit
{'9c0ec44a, before any code' if MODE == 'phi' else 'b6bac890, after step 3 and because of it'}); judged in `{'MemoryJudge' if MODE == 'phi' else 'MemoryUJudge'}`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.{NAME}

/-- kappa, in thousandths. -/
def kappa : Nat := {round(1000 * kappa)}

def memory : WorkingModel.Memory := ⟨{low}, {cold}, {hot}⟩

end TTLib.Books.Neuroscience.{NAME}
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
