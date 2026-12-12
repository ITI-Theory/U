"""The flock renormalised (ISS-176, Complex Systems; registered in commit e23c4fc7 before any code was written).

flock_sim.py's zero centre (each agent averages itself and its 7 nearest neighbours; noise sd 0.1; speed 0.1) at
N = 1600 in a disc of radius 20, no informed, no stubborn, headings 0 at the start; 300 steps to settle, 200 recorded;
seeds 0-9. Blocks (Kadanoff): at the first recorded step, a square grid on positions relative to the flock's centre,
its side set so that occupied cells hold b agents on average (b = 4, 16, 64); cells with fewer than b/2 dropped; the
membership kept; b = 1 each bird alone. A block's heading: its members' mean direction; its drive: the angle from its
heading to the mean direction of its 6 nearest blocks (by centroid, each step). Least squares through the origin of
the block's turn on its drive: the coupling a_b, the residual noise sigma_b, R^2_b. x: the slope of -log sigma_b on
log b over b = 1, 4, 16, 64, from the seeds' mean sigma_b.

Writes TTLib/Books/ComplexSystems/RG.lean (judged in RGJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import numpy as np

import flock_sim as f

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "ComplexSystems" / "RG.lean"
N, RADIUS, SETTLE, RECORD, SEEDS = 1600, 20.0, 300, 200, 10
BLOCKS = [1, 4, 16, 64]
NEAREST = 6


def wrap(x):
    return (x + np.pi) % (2 * np.pi) - np.pi


def simulate(seed):
    rng = np.random.default_rng(seed)
    r = RADIUS * np.sqrt(rng.random(N))
    phi = 2 * np.pi * rng.random(N)
    pos = np.c_[r * np.cos(phi), r * np.sin(phi)]
    theta = rng.normal(0.0, f.SD0, N)
    noise = np.random.default_rng([seed, 1]).normal(0.0, f.SD, (SETTLE + RECORD, N))
    ths, poss = [], []
    for t in range(SETTLE + RECORD):
        u = np.c_[np.cos(theta), np.sin(theta)]
        m = f.knn_graph(pos) @ u
        theta = np.arctan2(m[:, 1], m[:, 0]) + noise[t]
        pos = pos + f.SPEED * np.c_[np.cos(theta), np.sin(theta)]
        if t >= SETTLE:
            ths.append(theta.copy())
            poss.append(pos.copy())
    return np.array(ths), np.array(poss)


def blocks_of(pos0, b):
    if b == 1:
        return [np.array([i]) for i in range(len(pos0))]
    rel = pos0 - pos0.mean(axis=0)
    lo, hi = 0.05, 50.0
    for _ in range(60):
        s = (lo + hi) / 2
        cells = {}
        for i, (x, y) in enumerate(rel):
            cells.setdefault((int(np.floor(x / s)), int(np.floor(y / s))), []).append(i)
        mean_occ = np.mean([len(v) for v in cells.values()])
        if mean_occ < b:
            lo = s
        else:
            hi = s
    return [np.array(v) for v in cells.values() if len(v) >= b / 2]


def fit(ths, poss, members):
    nb = len(members)
    turns, drives = [], []
    for t in range(len(ths) - 1):
        u = np.c_[np.cos(ths[t]), np.sin(ths[t])]
        bu = np.array([u[m].mean(axis=0) for m in members])
        bth = np.arctan2(bu[:, 1], bu[:, 0])
        cen = np.array([poss[t][m].mean(axis=0) for m in members])
        u1 = np.c_[np.cos(ths[t + 1]), np.sin(ths[t + 1])]
        bu1 = np.array([u1[m].mean(axis=0) for m in members])
        bth1 = np.arctan2(bu1[:, 1], bu1[:, 0])
        d2 = ((cen[:, None, :] - cen[None, :, :]) ** 2).sum(-1)
        np.fill_diagonal(d2, np.inf)
        k = min(NEAREST, nb - 1)
        near = np.argpartition(d2, k - 1, axis=1)[:, :k]
        nu = bu[near].sum(axis=1)
        drive = wrap(np.arctan2(nu[:, 1], nu[:, 0]) - bth)
        turns.append(wrap(bth1 - bth))
        drives.append(drive)
    y = np.concatenate(turns)
    x = np.concatenate(drives)
    a = float((x * y).sum() / (x * x).sum())
    res = y - a * x
    sigma = float(np.sqrt((res ** 2).mean()))
    r2 = float(1 - (res ** 2).sum() / ((y - y.mean()) ** 2).sum())
    return a, sigma, r2, nb


def main():
    rows = []
    for seed in range(SEEDS):
        ths, poss = simulate(seed)
        for b in BLOCKS:
            members = blocks_of(poss[0], b)
            a, sigma, r2, nb = fit(ths, poss, members)
            rows.append((seed, b, nb, a, sigma, r2))
            print(f"seed {seed} b {b:2d} blocks {nb:4d} a {a:.3f} sigma {sigma:.5f} R2 {r2:.3f}", flush=True)
    sig = {b: np.mean([r[4] for r in rows if r[1] == b]) for b in BLOCKS}
    x = float(-np.polyfit(np.log(BLOCKS), np.log([sig[b] for b in BLOCKS]), 1)[0])
    print("mean sigma", {b: round(s, 5) for b, s in sig.items()}, "x", round(x, 4))
    body = ",\n".join(f"   ⟨{s}, {b}, {nb}, {round(1000 * a)}, {round(100000 * sg)}, {round(1000 * r2)}⟩"
                      for s, b, nb, a, sg, r2 in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the flock renormalised, its record (ISS-176), written by books/T-Theory/complex-systems/flock_rg.py on {datetime.date.today()}

The zero-centre flock at N = {N} (radius {RADIUS:g}), {SETTLE} steps to settle, {RECORD} recorded, seeds 0-{SEEDS - 1}; blocks of
b = 1, 4, 16, 64 agents on average. Registered before any code was written (ISSUES.md, ISS-176, commit e23c4fc7); judged
in `RGJudge`. The coupling a and R^2 in thousandths, the noise sigma in hundred-thousandths of a radian, the exponent x
in thousandths. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.RG

/-- One seed at one block size: the seed, b, the blocks kept, the coupling a, the noise sigma, R^2. -/
structure Fit where
  seed : Nat
  block : Nat
  blocks : Nat
  coupling : Int
  noise : Nat
  r2 : Int
  deriving Repr, Inhabited

def fits : List Fit :=
  [{body.lstrip()}]

/-- The exponent x of sigma_b ~ b^-x, from the seeds' mean noise at b = 1, 4, 16, 64 (thousandths). -/
def exponent : Int := {round(1000 * x)}

end TTLib.Books.ComplexSystems.RG
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
