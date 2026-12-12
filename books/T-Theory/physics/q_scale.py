"""q_scale.py: QUANT-EXP-1 at scale, the anneal against classical Langevin on random landscapes (ISS-176; registered c5869f58).

Random Hopfield instances with n = 6, 8, 10 modes, six each (seeds 0-5): W symmetric, W_ij uniform in [-1, 1] for i < j,
zero diagonal; b_i uniform in [0, 1]; energy -1/2 e.We - b.e on bitstrings. Quantum: the paper's anneal, H(s) = (1 - s)
H_driver + s H_problem, H_driver = -Gamma sum sigma_x with Gamma = 2, linear, from |+>^n, total time 10, dt 1/50; P_Q the
final probability of the ground space (within 1e-9 of the minimum). Classical: the paper's Langevin (continuous on
[0, 1]^n, T = 0.02, dt 0.005, 6000 steps) from uniformly random bitstrings, 64 seeds; P_C the fraction whose final
state, rounded at 1/2, is in the ground space. Writes TTLib/Books/Physics/Scaling.lean (judged in ScalingJudge.lean).
"""
from datetime import date
from pathlib import Path

import numpy as np
from scipy.linalg import eigh

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "Physics" / "Scaling.lean"
NS = [6, 8, 10]
LANDSCAPES = 6
GAMMA, TAU, DT = 2.0, 10.0, 1 / 50
T, LDT, LSTEPS, SEEDS = 0.02, 0.005, 6000, 64


def landscape(n, seed):
    rng = np.random.default_rng(1000 * n + seed)
    W = np.zeros((n, n))
    iu = np.triu_indices(n, 1)
    W[iu] = rng.uniform(-1, 1, len(iu[0]))
    W = W + W.T
    b = rng.uniform(0, 1, n)
    return W, b


def bits(n):
    return np.array([[(i >> (n - 1 - k)) & 1 for k in range(n)] for i in range(2 ** n)], dtype=float)


def energies(W, b, B):
    return -0.5 * np.einsum("ij,jk,ik->i", B, W, B) - B @ b


def driver(n):
    sx = np.array([[0.0, 1.0], [1.0, 0.0]])
    H = np.zeros((2 ** n, 2 ** n))
    for i in range(n):
        parts = [np.eye(2)] * n
        parts[i] = sx
        M = parts[0]
        for p in parts[1:]:
            M = np.kron(M, p)
        H -= GAMMA * M
    return H


def anneal(E, Hd, ground):
    Hp = np.diag(E)
    _, V0 = eigh(Hd)
    psi = V0[:, 0].astype(complex)
    steps = int(round(TAU / DT))
    for k in range(steps):
        s = (k + 0.5) / steps
        Ek, V = eigh((1 - s) * Hd + s * Hp)
        psi = V @ (np.exp(-1j * Ek * DT) * (V.conj().T @ psi))
        psi /= np.linalg.norm(psi)
    return float(np.sum(np.abs(psi[ground]) ** 2))


def langevin(W, b, e0, seed):
    rng = np.random.default_rng(seed)
    e = e0.copy()
    n = len(b)
    for _ in range(LSTEPS):
        e = np.clip(e + (W @ e + b) * LDT + np.sqrt(2 * T * LDT) * rng.standard_normal(n), 0.0, 1.0)
    return e


def classical(W, b, gset, n):
    hits = 0
    for s in range(SEEDS):
        rng = np.random.default_rng(5000 + s)
        e0 = np.array([(rng.integers(0, 2 ** n) >> (n - 1 - k)) & 1 for k in range(n)], dtype=float)
        e = langevin(W, b, e0, 5000 + s)
        idx = int("".join("1" if x > 0.5 else "0" for x in e), 2)
        hits += idx in gset
    return hits / SEEDS


def main():
    rows = []
    for n in NS:
        B = bits(n)
        Hd = driver(n)
        for seed in range(LANDSCAPES):
            W, b = landscape(n, seed)
            E = energies(W, b, B)
            ground = np.where(np.abs(E - E.min()) < 1e-9)[0]
            pq = anneal(E, Hd, ground)
            pc = classical(W, b, set(int(g) for g in ground), n)
            print(f"n {n} seed {seed}: ground {len(ground)}, P_Q {pq:.4f}, P_C {pc:.4f}", flush=True)
            rows.append((n, seed, len(ground), pq, pc))

    def q(x):
        return f"({int(round(x * 10000))} / 10000 : ℚ)"

    body = ",\n".join(f"  ⟨{n}, {s}, {g}, {q(pq)}, {q(pc)}⟩" for n, s, g, pq, pc in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Physics: QUANT-EXP-1 at scale, the record (ISS-176), written by books/T-Theory/physics/q_scale.py on {date.today()}

Random Hopfield landscapes (n = 6, 8, 10; six each): the anneal's final ground-space probability P_Q (Gamma 2, total
time 10) and the fraction P_C of 64 cold classical Langevin runs from random bitstrings that end in the ground space.
Registered before it was run (ISSUES.md, ISS-176, commit c5869f58); judged in `ScalingJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Physics.Scaling

/-- One landscape: its size, seed, ground-space size, P_Q and P_C. -/
structure Row where
  n : ℕ
  seed : ℕ
  ground : ℕ
  pQ : ℚ
  pC : ℚ
  deriving Repr

def rows : List Row := [
{body}]

end TTLib.Books.Physics.Scaling
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print(f"wrote {OUT}")


if __name__ == "__main__":
    main()
