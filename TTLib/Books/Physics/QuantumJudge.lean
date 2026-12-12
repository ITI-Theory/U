/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.NormNum
import TTLib.Core.Claims
import TTLib.Books.Physics.Quantum

/-!
# Physics: QUANT-EXP-1's contrast with a matched start, and its adiabaticity, judged (ISS-176)

Registered before anything was run (ISSUES.md, ISS-176, commit 57033f60); the record `Quantum` is written by
books/T-Theory/physics/q_contrast.py. Q0 and the landscape are exact (`TTLib.Books.Physics.Landscape`).

Q1: classical Langevin from a uniformly random bitstring (what measuring the anneal's start gives) reaches Awe in fewer
than 20% of 64 seeds (the paper's contrast survives). Q2a: at the paper's total time, 1, the anneal ends in the
problem's ground space with probability below 1/2. Q2b: at total time 100, at least 9/10.

One departure from the registration's words, recorded: it named the ground state `|Awe⟩`, from the script's docstring;
the problem's minimum is held by 24 states with Awe and Grief (`Landscape.cGround`), so Q2 is judged on that ground
space, the adiabatic theorem's target.
-/

namespace TTLib.Books.Physics.QuantumJudge

open TTLib

opaque matchedObs : ℕ
opaque fearObs : ℕ
opaque seedsObs : ℕ
opaque runsObs : List Quantum.Run

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  matched : matchedObs = Quantum.matchedHits
  fear : fearObs = Quantum.fearHits
  seeds : seedsObs = Quantum.seeds
  runs : runsObs = Quantum.runs

/-- The final ground-space probability of the anneal of total time `τ` (0 if it was not run). -/
def pGroundAt (rs : List Quantum.Run) (τ : ℕ) : ℚ := ((rs.find? (·.tau == τ)).map (·.pGround)).getD 0

def cQ1 : Claim where
  id := "Physics.q1-matched"
  text := "Registered Q1: from a uniformly random bitstring, classical Langevin at T = 0.02 reaches Awe in fewer than \
    20% of 64 seeds (the paper's quantum-classical contrast survives a matched start)."
  statement := ∀ [Recorded], matchedObs * 5 < seedsObs
  denial := ∀ [Recorded], ¬ matchedObs * 5 < seedsObs

instance : Refutation cQ1 := .ofDenial fun {h} => by
  rw [h.matched, h.seeds]; norm_num [Quantum.matchedHits, Quantum.seeds]

def cQ2a : Claim where
  id := "Physics.q2-fast"
  text := "Registered Q2a: at the paper's total time, 1, the anneal ends in the problem's ground space with probability \
    below 1/2: it is not adiabatic."
  statement := ∀ [Recorded], pGroundAt runsObs 1 < 1 / 2

instance : Witness cQ2a := .of fun {h} => by
  rw [h.runs]; simp (config := { decide := true }) [pGroundAt, Quantum.runs]; norm_num

def cQ2b : Claim where
  id := "Physics.q2-slow"
  text := "Registered Q2b: at total time 100 the anneal ends in the problem's ground space with probability at least \
    9/10: the adiabatic theorem's regime."
  statement := ∀ [Recorded], 9 / 10 ≤ pGroundAt runsObs 100
  denial := ∀ [Recorded], ¬ 9 / 10 ≤ pGroundAt runsObs 100

instance : Refutation cQ2b := .ofDenial fun {h} => by
  rw [h.runs]; simp (config := { decide := true }) [pGroundAt, Quantum.runs]; norm_num

/-- The Awe-dominant probability at the end of the anneal of total time `τ`. -/
def pDominantAt (rs : List Quantum.Run) (τ : ℕ) : ℚ := ((rs.find? (·.tau == τ)).map (·.pDominant)).getD 0

def cBasin : Claim where
  id := "Physics.q-basin"
  text := "What holds: the slower the anneal, the more of it ends in the Awe basin (Awe on, Fear off): 0.41, 0.88 and \
    0.9999 at total times 1, 10 and 100; but the ground space itself only 0.17, 0.46 and 0.83, and the classical \
    runs from a matched random start reach Awe in 46 of 64 seeds."
  statement := ∀ [Recorded], pDominantAt runsObs 1 < pDominantAt runsObs 10 ∧
    pDominantAt runsObs 10 < pDominantAt runsObs 100 ∧ 9999 / 10000 ≤ pDominantAt runsObs 100 ∧
    pGroundAt runsObs 100 < 9 / 10 ∧ matchedObs = 46 ∧ seedsObs = 64

instance : Witness cBasin := .of fun {h} => by
  rw [h.runs, h.matched, h.seeds]
  simp (config := { decide := true }) [pDominantAt, pGroundAt, Quantum.runs]
  norm_num

def cFear : Claim where
  id := "Physics.q-fear"
  text := "What the paper measured, reproduced: from the Fear state no classical seed reaches Awe at T = 0.02."
  statement := ∀ [Recorded], fearObs = 0

instance : Witness cFear := .of fun {h} => by rw [h.fear]; rfl

def claims : List Claim := [cQ1, cQ2a, cQ2b, cBasin, cFear]

end TTLib.Books.Physics.QuantumJudge
