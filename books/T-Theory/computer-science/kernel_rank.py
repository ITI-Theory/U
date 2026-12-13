"""Computer Science: does the swarm propagator's step need N^2? (ISS-176; registered in commit 99b47671 before any code.)

The swarm paper's kernel G_ij = e^(-d_ij) between two cubes of side 2 (unit: the kernel's range), well separated
(centres 4 apart) or touching (centres 2 apart), m points uniform in each; the epsilon-rank of the m x m block (singular
values at least 1e-6 of the largest), and, for separated m = 4096, the relative error of the block truncated to that
rank on a random vector. Moves data only: the verdicts are Lean's (KernelRankJudge.lean). Writes
TTLib/Books/ComputerScience/KernelRank.lean.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import numpy as np
from scipy.spatial.distance import cdist

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "ComputerScience" / "KernelRank.lean"
MS = [64, 256, 1024, 4096]
EPS = 1e-6


def block(m, gap_centre, rng):
    a = rng.uniform(-1, 1, (m, 3))
    b = rng.uniform(-1, 1, (m, 3)) + np.array([gap_centre, 0, 0])
    return np.exp(-cdist(a, b))


def main():
    rows, err = [], None
    for kind, centre in ((0, 4.0), (1, 2.0)):
        for m in MS:
            rng = np.random.default_rng(0)
            B = block(m, centre, rng)
            u, s, vt = np.linalg.svd(B, full_matrices=False)
            r = int(np.sum(s >= EPS * s[0]))
            print(f"{'separated' if kind == 0 else 'touching'} m {m}: rank {r} (sigma_1 {s[0]:.3e})", flush=True)
            rows.append((kind, m, r))
            if kind == 0 and m == 4096:
                x = np.random.default_rng(1).standard_normal(m)
                exact = B @ x
                approx = u[:, :r] @ (s[:r] * (vt[:r] @ x))
                err = float(np.linalg.norm(exact - approx) / np.linalg.norm(exact))
                print(f"truncated product, relative error {err:.3e}", flush=True)
    body = ",\n".join(f"   ⟨{k}, {m}, {r}⟩" for k, m, r in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the propagator's kernel blocks, their ranks (ISS-176), written by books/T-Theory/computer-science/kernel_rank.py on {datetime.date.today()}

The swarm paper's kernel e^(-d) between two cubes of side 2, separated (kind 0, centres 4 apart) or touching (kind 1,
centres 2 apart), m points uniform in each (seed 0). Per block: the kind, m, the epsilon-rank (singular values at
least 1e-6 of the largest). And the relative error of the separated m = 4096 block truncated to its rank, on a random
vector (units of 1e-12). Registered before any code was written (ISSUES.md, ISS-176, commit 99b47671); judged in
`KernelRankJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.KernelRank

/-- One block. -/
structure Block where
  kind : Nat
  m : Nat
  rank : Nat
  deriving Repr, Inhabited

def blocks : List Block :=
  [{body.lstrip()}]

/-- The truncated product's relative error, separated m = 4096 (units of 1e-12). -/
def truncError : Nat := {round(err * 1e12)}

end TTLib.Books.ComputerScience.KernelRank
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
