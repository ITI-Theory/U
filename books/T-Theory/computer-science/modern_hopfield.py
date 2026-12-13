"""Computer Science: FM-HN against the modern Hopfield network on correlated patterns (ISS-176; registered in commit
67e45ce8 before any code; the chats' own test, Phase Dot 20260516_11).

FM-HN as the programme defines it (paper/proofs/LimbicHopfield.lean): the modern (Ramsauer 2020) update
xi' = X softmax(beta X^T xi) with beta = 1/(T0 + sigma Phi); at Phi = 0 it is the modern network. Correlated patterns
(5 prototypes, 15% flips), cues with 20% flips; classical 1982, modern (beta0 0.1) and FM-HN (Phi 0, 0.5, 1). Writes
TTLib/Books/ComputerScience/Modern.lean (judged in ModernJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import numpy as np

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "ComputerScience" / "Modern.lean"
N, PROTOS, BETA0 = 100, 5, 0.1
MS, PHIS, CUES = [10, 50, 200], [0.0, 0.5, 1.0], 200


def patterns(M, rng):
    protos = rng.choice([-1.0, 1.0], size=(PROTOS, N))
    X = np.repeat(protos, M // PROTOS, axis=0)
    return X * np.where(rng.random(X.shape) < 0.15, -1.0, 1.0)


def classical(X, cue, rng):
    W = X.T @ X / N
    np.fill_diagonal(W, 0)
    s = cue.copy()
    for _ in range(10):
        for i in rng.permutation(N):
            s[i] = 1.0 if W[i] @ s >= 0 else -1.0
    return s


def modern(X, cue, beta):
    xi = cue.copy()
    for _ in range(10):
        z = beta * (X @ xi)
        a = np.exp(z - z.max())
        new = X.T @ (a / a.sum())
        if np.array_equal(np.sign(new), np.sign(xi)):
            xi = new
            break
        xi = new
    return np.sign(xi)


def main():
    rows = []
    for M in MS:
        rng = np.random.default_rng(M)
        X = patterns(M, rng)
        plan = [(rng.integers(M), rng.random(N) < 0.2) for _ in range(CUES)]
        cues = [(mu, np.where(flip, -X[mu], X[mu])) for mu, flip in plan]
        crng = np.random.default_rng(1000 + M)
        c = sum(np.array_equal(classical(X, cue, crng), X[mu]) for mu, cue in cues)
        m = sum(np.array_equal(modern(X, cue, BETA0), X[mu]) for mu, cue in cues)
        f = []
        for phi in PHIS:
            beta = 1 / (1 / BETA0 + (1 / BETA0) * phi)
            f.append(sum(np.array_equal(modern(X, cue, beta), X[mu]) for mu, cue in cues))
        rows.append((M, c, m, *f))
        print(f"M {M}: classical {c}, modern {m}, FM-HN Phi 0/0.5/1: {f}", flush=True)
    body = ",\n".join("   ⟨" + ", ".join(str(int(v)) for v in r) + "⟩" for r in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: FM-HN against the modern Hopfield network, its record (ISS-176), written by books/T-Theory/computer-science/modern_hopfield.py on {datetime.date.today()}

Correlated patterns (N = 100; 5 prototypes, each stored pattern a prototype with 15% of signs flipped), cues with 20%
flipped, 200 cues per M. Per M: the cues retrieved exactly by the classical 1982 network, the modern network (beta
0.1), and FM-HN at Phi = 0, 0.5, 1 (beta = 1/(T0 (1 + Phi)), T0 = 10). Registered before any code was written
(ISSUES.md, ISS-176, commit 67e45ce8); judged in `ModernJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.Modern

/-- One load: M, then cues retrieved by the classical, the modern, and FM-HN at Phi 0, 0.5, 1 (of 200). -/
structure Row where
  m : Nat
  classical : Nat
  modern : Nat
  fm0 : Nat
  fm5 : Nat
  fm10 : Nat
  deriving Repr, Inhabited

def rows : List Row :=
  [{body.lstrip()}]

end TTLib.Books.ComputerScience.Modern
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
