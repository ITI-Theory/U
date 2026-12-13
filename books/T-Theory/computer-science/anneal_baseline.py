"""The stronger baseline for QUANT-EXP-1 (ISS-176, Computer Science; registered in commit 43aa4858 before any code).

The landscape, measure and quantum anneal exactly as published (paper/soma/quantum-soma-penrose/quantum_experiment.py:
`experiment_hamiltonian`, the 256 classical energies, `quantum_anneal` with its defaults: Gamma 5 -> 0, 400 steps, from
the driver's ground state). The classical rival: simulated annealing on the same 256 states from the Fear state,
computed exactly as a Markov chain: random-scan single-spin Metropolis, 400 (and, reported, 50) sweeps of 8 steps,
T linear from T0 to 0, T0 in {0.25, 0.5, 1, 2, 4}. Success: the final probability of the Awe-dominant states (Awe = 1,
Fear = 0). Writes TTLib/Books/ComputerScience/Anneal.lean (judged in AnnealJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np

U = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(U / "paper" / "soma" / "quantum-soma-penrose"))
import quantum_experiment as q  # noqa: E402

OUT = U / "TTLib" / "Books" / "ComputerScience" / "Anneal.lean"
T0S = [0.25, 0.5, 1.0, 2.0, 4.0]
SWEEPS = [400, 50]


def main():
    W, b = q.experiment_hamiltonian()
    E = q.all_classical_energies(W, b)
    n = q.N
    states = [tuple(int(x) for x in q.bitstring(i)) for i in range(2 ** n)]
    index = {s: i for i, s in enumerate(states)}
    flip = np.array([[index[s[:j] + (1 - s[j],) + s[j + 1:]] for j in range(n)] for s in states])
    awe = np.array([s[q.IDX["Awe"]] == 1 and s[q.IDX["Fear"]] == 0 for s in states])
    start = q.state_index("Fear")

    def step_matrix(T):
        P = np.zeros((2 ** n, 2 ** n))
        for i in range(2 ** n):
            for j in range(n):
                k = flip[i, j]
                dH = E[k] - E[i]
                acc = (1.0 if dH <= 0 else 0.0) if T == 0 else min(1.0, np.exp(-dH / T))
                P[i, k] += acc / n
                P[i, i] += (1 - acc) / n
        return P

    rows = []
    for sweeps in SWEEPS:
        for T0 in T0S:
            p = np.zeros(2 ** n)
            p[start] = 1.0
            for k in range(sweeps):
                T = T0 * (1 - (k + 0.5) / sweeps)
                p = p @ np.linalg.matrix_power(step_matrix(T), n)
            final = float(p[awe].sum())
            rows.append((sweeps, T0, final))
            print(f"classical sweeps {sweeps:3d} T0 {T0:4.2f} final Awe-dominant {final:.4f}", flush=True)
    rec, _ = q.quantum_anneal(W, b)
    qfinal, qpeak = float(rec["awe_total"][-1]), float(rec["awe_total"].max())
    print(f"quantum final {qfinal:.4f} peak {qpeak:.4f}", flush=True)
    body = ",\n".join(f"   ⟨{s}, {round(1000 * t0)}, {round(10000 * f)}⟩" for s, t0, f in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the stronger baseline for QUANT-EXP-1, its record (ISS-176), written by books/T-Theory/computer-science/anneal_baseline.py on {datetime.date.today()}

QUANT-EXP-1's landscape and measure; classical simulated annealing on the same 256 states from the Fear state,
computed exactly (random-scan single-spin Metropolis, T linear from T0 to 0); the published quantum anneal (Gamma
5 -> 0, 400 steps, from the driver's ground state). Registered before any code was written (ISSUES.md, ISS-176, commit
43aa4858); judged in `AnnealJudge`. Occupancies in ten-thousandths, T0 in thousandths. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.Anneal

/-- One classical run: its sweeps, its starting temperature T0, its final Awe-dominant occupancy. -/
structure Run where
  sweeps : Nat
  t0 : Nat
  final : Nat
  deriving Repr, Inhabited

def runs : List Run :=
  [{body.lstrip()}]

/-- The published quantum anneal: its final and its peak Awe-dominant occupancy. -/
def quantumFinal : Nat := {round(10000 * qfinal)}
def quantumPeak : Nat := {round(10000 * qpeak)}

end TTLib.Books.ComputerScience.Anneal
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
