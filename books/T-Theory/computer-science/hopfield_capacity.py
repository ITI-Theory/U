"""Temperature near capacity (ISS-176, Computer Science; registered in commit 9d1a8927 before any code was written).

A classical Hopfield network: N = 400 binary units, P random patterns by the Hebb rule (zero diagonal), load
alpha = P/N in {0.05, 0.10, 0.12, 0.14, 0.16, 0.20}; ten seeds a load, twenty retrievals a seed (a stored pattern with
10% of its units flipped), run as one batch. Zero temperature: asynchronous sign updates in a random order each sweep
until no unit changes (at most 50 sweeps). Annealed: Glauber dynamics with T linear from 0.3 to 0 over 30 sweeps, then
the zero-temperature updates. Success: final overlap at least 0.95. Writes TTLib/Books/ComputerScience/Capacity.lean
(judged in CapacityJudge.lean): per load and method, the successes out of 200. Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import numpy as np

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "ComputerScience" / "Capacity.lean"
N, SEEDS, TRIALS, FLIP = 400, 10, 20, 0.10
ALPHAS = [0.05, 0.10, 0.12, 0.14, 0.16, 0.20]


def zero_T(W, X, rng):
    for _ in range(50):
        changed = False
        for i in rng.permutation(N):
            h = X @ W[i]
            new = np.where(h >= 0, 1, -1)
            if np.any(new != X[:, i]):
                changed = True
                X[:, i] = new
        if not changed:
            break
    return X


def anneal(W, X, rng):
    for k in range(30):
        T = 0.3 * (1 - (k + 0.5) / 30)
        for i in rng.permutation(N):
            h = X @ W[i]
            p = 1 / (1 + np.exp(np.clip(-2 * h / T, -50, 50)))
            X[:, i] = np.where(rng.random(len(X)) < p, 1, -1)
    return zero_T(W, X, rng)


def main():
    rows = []
    for alpha in ALPHAS:
        P = round(alpha * N)
        res = {"zero": 0, "anneal": 0}
        for seed in range(SEEDS):
            rng = np.random.default_rng([seed, P])
            xi = rng.choice([-1, 1], size=(P, N))
            W = (xi.T @ xi).astype(float) / N
            np.fill_diagonal(W, 0)
            which = rng.integers(0, P, TRIALS)
            X0 = xi[which].copy()
            mask = rng.random((TRIALS, N)) < FLIP
            X0[mask] *= -1
            for method, f in (("zero", zero_T), ("anneal", anneal)):
                X = f(W, X0.copy(), np.random.default_rng([seed, P, 1 if method == "anneal" else 0]))
                m = (X * xi[which]).sum(axis=1) / N
                res[method] += int((m >= 0.95).sum())
        rows.append((round(1000 * alpha), P, res["zero"], res["anneal"]))
        print(f"alpha {alpha:.2f} P {P} zero {res['zero']}/200 anneal {res['anneal']}/200", flush=True)
    body = ",\n".join(f"   ⟨{a}, {p}, {z}, {an}⟩" for a, p, z, an in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: temperature near capacity, its record (ISS-176), written by books/T-Theory/computer-science/hopfield_capacity.py on {datetime.date.today()}

A classical Hopfield network of {N} units, Hebbian storage, loads alpha = 0.05 ... 0.20; per load 200 retrievals from
10% noise, at zero temperature and annealed (Glauber, T from 0.3 to 0 over 30 sweeps). Registered before any code was
written (ISSUES.md, ISS-176, commit 9d1a8927); judged in `CapacityJudge`. alpha in thousandths. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.Capacity

/-- One load: alpha, the patterns stored, the successes out of 200 at zero temperature and annealed. -/
structure Load where
  alpha : Nat
  patterns : Nat
  zero : Nat
  annealed : Nat
  deriving Repr, Inhabited

def loads : List Load :=
  [{body.lstrip()}]

end TTLib.Books.ComputerScience.Capacity
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
