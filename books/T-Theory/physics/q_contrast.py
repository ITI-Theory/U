"""q_contrast.py: QUANT-EXP-1's contrast with a matched start, and its adiabaticity (ISS-176, registered 57033f60).

Uses paper/soma/quantum-soma-penrose/quantum_experiment.py unchanged (its Hamiltonian, its Langevin, its driver); only
the classical start and the anneal's total time differ, as registered. Writes TTLib/Books/Physics/Quantum.lean, the
record judged in TTLib/Books/Physics/QuantumJudge.lean. Moves data; decides nothing.

Q1: classical Langevin (B10, T = 0.02, dt 0.005, 6000 steps) from a uniformly random bitstring, 64 seeds (4000 + s);
    a seed succeeds if Awe >= 0.5 at any step (the script's criterion).
Q2: the B10 anneal (Gamma 5, linear), H(s) = (1 - s) H_driver + s H_problem, from |+>^8, dt = 1/400, total time
    tau = 1, 10, 100: the final probability of the problem's ground space (its minimum-energy states).
"""
import sys
from datetime import date
from pathlib import Path

import numpy as np
from scipy.linalg import eigh

U = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(U / "paper" / "soma" / "quantum-soma-penrose"))
import quantum_experiment as qe  # noqa: E402

BARRIER = -10.0
GAMMA = 5.0
T_COLD = 0.02
SEEDS = 64
DT = 1.0 / 400
TAUS = [1, 10, 100]


def hamiltonian():
    W, b = qe.experiment_hamiltonian()
    W[qe.IDX["Fear"], qe.IDX["Awe"]] = BARRIER
    W[qe.IDX["Awe"], qe.IDX["Fear"]] = BARRIER
    return W, b


def classical_matched(W, b):
    hits = 0
    for s in range(SEEDS):
        rng = np.random.default_rng(4000 + s)
        e0 = qe.bitstring(int(rng.integers(0, 2 ** qe.N)))
        tr = qe.langevin(W, b, e0, T=T_COLD, steps=6000, seed=4000 + s)
        hits += bool(np.any(tr[:, qe.IDX["Awe"]] >= 0.5))
    return hits


def classical_from_fear(W, b):
    """The script's own start, for the record beside Q1."""
    e0 = qe.bitstring(qe.state_index("Fear"))
    return sum(bool(np.any(qe.langevin(W, b, e0, T=T_COLD, steps=6000, seed=4000 + s)[:, qe.IDX["Awe"]] >= 0.5))
               for s in range(SEEDS))


def masks(W, b):
    E = qe.all_classical_energies(W, b)
    ground = np.isclose(E, E.min())
    dom = np.array([qe.bitstring(i)[qe.IDX["Awe"]] == 1 and qe.bitstring(i)[qe.IDX["Fear"]] == 0
                    for i in range(2 ** qe.N)])
    return E, ground, dom


def anneal(W, b, tau):
    """Final probabilities: the ground space (the problem's minimum-energy states), Awe-dominant, the Awe state."""
    E, ground, dom = masks(W, b)
    Hp = np.diag(E)
    Hd = qe.build_H_driver(qe.N, gamma=GAMMA)
    _, V0 = eigh(Hd)
    psi = V0[:, 0].astype(complex)
    steps = int(round(tau / DT))
    for k in range(steps):
        s = (k + 0.5) / steps
        Ek, V = eigh((1.0 - s) * Hd + s * Hp)
        psi = V @ (np.exp(-1j * Ek * DT) * (V.conj().T @ psi))
        psi /= np.linalg.norm(psi)
    prob = np.abs(psi) ** 2
    return float(prob[ground].sum()), float(prob[dom].sum()), float(prob[qe.state_index("Awe")])


def q(x, d=4):
    n = int(round(x * 10 ** d))
    return f"({n} / {10 ** d} : ℚ)"


def main():
    W, b = hamiltonian()
    awe = qe.state_index("Awe")
    matched = classical_matched(W, b)
    fear = classical_from_fear(W, b)
    print(f"Q1: classical from a random bitstring: {matched}/{SEEDS}; from Fear: {fear}/{SEEDS}")
    E, ground, dom = masks(W, b)
    nground = int(ground.sum())
    assert all(dom[ground]), "every ground state is Awe-dominant"
    print(f"ground space: {nground} states at E = {E.min():.4f}; the Awe state at {E[awe]:.4f}")
    runs = []
    for tau in TAUS:
        pg, pd, pa = anneal(W, b, tau)
        print(f"Q2: tau = {tau}: P(ground) = {pg:.4f}, P(Awe-dominant) = {pd:.4f}, P(|Awe>) = {pa:.4f}")
        runs.append((tau, pg, pd, pa))
    rows = ",\n".join(f"  ⟨{t}, {q(pg)}, {q(pd)}, {q(pa)}⟩" for t, pg, pd, pa in runs)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Physics: QUANT-EXP-1's record (ISS-176), written by books/T-Theory/physics/q_contrast.py on {date.today()}

The B10 case of QUANT-EXP-1 (W[Fear,Awe] = -10): classical Langevin at T = 0.02 from a uniformly random bitstring and
from the Fear state, {SEEDS} seeds each (the seeds reaching Awe >= 0.5); the anneal (Gamma 5, linear) from |+>^8 with
dt = 1/400 and total time tau, the final probabilities of the problem's ground space ({nground} states at the
minimum, all with Awe and Grief: not |Awe> alone, as the registration assumed from the script's docstring), of the
Awe-dominant states and of |Awe>. Registered before it was
run (ISSUES.md, ISS-176, commit 57033f60); judged in `QuantumJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Physics.Quantum

def seeds : ℕ := {SEEDS}

/-- Seeds reaching Awe from a uniformly random bitstring (the matched start). -/
def matchedHits : ℕ := {matched}

/-- Seeds reaching Awe from the Fear state (the script's start). -/
def fearHits : ℕ := {fear}

/-- The problem's ground space: its size and energy (the minimum, every member Awe-dominant). -/
def groundStates : ℕ := {nground}

/-- An anneal: its total time and the final probabilities of the ground space, of the Awe-dominant states (Awe = 1,
    Fear = 0) and of the Awe state alone. -/
structure Run where
  tau : ℕ
  pGround : ℚ
  pDominant : ℚ
  pAwe : ℚ
  deriving Repr

def runs : List Run := [
{rows}]

end TTLib.Books.Physics.Quantum
'''
    out = U / "TTLib" / "Books" / "Physics" / "Quantum.lean"
    out.write_text(lean, encoding="utf-8", newline="\n")
    print(f"wrote {out}")


if __name__ == "__main__":
    main()
