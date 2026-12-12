"""The flock renormalised on its own clock (ISS-176, Complex Systems; registered in commit 182ecb8a before any code).

The same ten flocks and blocks as flock_rg.py (R1-R3). A block of b birds is sqrt(b) birds across; its step is
tau = b^(z/2) birds' steps, z = 1 (tau 1, 2, 4, 8) and z = 2 (tau 1, 4, 16, 64). For each start t with t + tau in the
record: the block's turn from t to t + tau (wrapped) fitted through the origin against its drive at t (the angle to
the mean direction of its 6 nearest blocks): a, sigma, R^2 per seed, b and z.

Writes TTLib/Books/ComplexSystems/RGClock.lean (judged in RGClockJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime

import numpy as np

import flock_rg as rg

OUT = rg.U / "TTLib" / "Books" / "ComplexSystems" / "RGClock.lean"
TAU = {1: {1: 1, 4: 2, 16: 4, 64: 8}, 2: {1: 1, 4: 4, 16: 16, 64: 64}}


def series(ths, poss, members):
    """Block headings and drives at every recorded step."""
    nb = len(members)
    k = min(rg.NEAREST, nb - 1)
    hs, ds = [], []
    for t in range(len(ths)):
        u = np.c_[np.cos(ths[t]), np.sin(ths[t])]
        bu = np.array([u[m].mean(axis=0) for m in members])
        bth = np.arctan2(bu[:, 1], bu[:, 0])
        cen = np.array([poss[t][m].mean(axis=0) for m in members])
        d2 = ((cen[:, None, :] - cen[None, :, :]) ** 2).sum(-1)
        np.fill_diagonal(d2, np.inf)
        near = np.argpartition(d2, k - 1, axis=1)[:, :k]
        nu = bu[near].sum(axis=1)
        hs.append(bth)
        ds.append(rg.wrap(np.arctan2(nu[:, 1], nu[:, 0]) - bth))
    return np.array(hs), np.array(ds)


def fit(hs, ds, tau):
    y = rg.wrap(hs[tau:] - hs[:-tau]).ravel()
    x = ds[:-tau].ravel()
    a = float((x * y).sum() / (x * x).sum())
    res = y - a * x
    sigma = float(np.sqrt((res ** 2).mean()))
    r2 = float(1 - (res ** 2).sum() / ((y - y.mean()) ** 2).sum())
    return a, sigma, r2


def main():
    rows = []
    for seed in range(rg.SEEDS):
        ths, poss = rg.simulate(seed)
        for b in rg.BLOCKS:
            members = rg.blocks_of(poss[0], b)
            hs, ds = series(ths, poss, members)
            for z in (1, 2):
                a, sg, r2 = fit(hs, ds, TAU[z][b])
                rows.append((seed, b, z, TAU[z][b], len(members), a, sg, r2))
                print(f"seed {seed} b {b:2d} z {z} tau {TAU[z][b]:2d} blocks {len(members):4d} a {a:.3f} "
                      f"sigma {sg:.5f} R2 {r2:.3f}", flush=True)
    body = ",\n".join(f"   ⟨{s}, {b}, {z}, {tau}, {nb}, {round(1000 * a)}, {round(100000 * sg)}, {round(1000 * r2)}⟩"
                      for s, b, z, tau, nb, a, sg, r2 in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the flock renormalised on its own clock, its record (ISS-176), written by books/T-Theory/complex-systems/flock_rg_clock.py on {datetime.date.today()}

The flocks and blocks of `RG` (seeds 0-{rg.SEEDS - 1}); a block's step tau = b^(z/2) birds' steps, z = 1 and 2.
Registered before any code was written (ISSUES.md, ISS-176, commit 182ecb8a); judged in `RGClockJudge`. The coupling a
and R^2 in thousandths, the noise sigma in hundred-thousandths of a radian. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.RGClock

/-- One seed, block size and clock: the seed, b, z, tau, the blocks kept, the coupling a, the noise sigma, R^2. -/
structure Fit where
  seed : Nat
  block : Nat
  z : Nat
  tau : Nat
  blocks : Nat
  coupling : Int
  noise : Nat
  r2 : Int
  deriving Repr, Inhabited

def fits : List Fit :=
  [{body.lstrip()}]

end TTLib.Books.ComplexSystems.RGClock
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
