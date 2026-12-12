/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.NormNum
import TTLib.Core.Claims

/-!
# Physics: QUANT-EXP-1's landscape, exactly (ISS-176)

The B10 problem of QUANT-EXP-1 (paper/soma/quantum-soma-penrose/quantum_experiment.py): eight modes, Safety, Fear,
Curiosity, Awe, Grief, Language, Preverbal, Shame, a state a bitstring (mode 0 the most significant bit), its
Hopfield energy `-½ eᵀWe - bᵀe` with `W[Fear,Awe] = -10`, `W[Awe,Grief] = 0.3`, `W[Language,Preverbal] = -0.6`,
`W[Safety,Fear] = -0.5`, `b[Fear] = 1`, `b[Awe] = 2`. Energies are written times ten, in integers, so the kernel
decides every statement over the 256 states by evaluation.

* `cStart` (Q0, registered 57033f60): 64 of the 256 states are Awe-dominant (Awe on, Fear off), so the uniform
  superposition the anneal starts from already has Awe-dominant probability 1/4, above the script's 0.2.
* `cGround`: the minimum energy is -2.3, held by 24 states, each with Awe and Grief on; the Awe state alone is at -2.0.
  The script's "Awe is the global minimum" is not so.
-/

namespace TTLib.Books.Physics.Landscape

open TTLib

/-- Mode `i` of state `n` (mode 0 the most significant of eight bits). -/
def bit (n i : ℕ) : ℤ := if n.testBit (7 - i) then 1 else 0

/-- Ten times the Hopfield energy of state `n`. -/
def energy10 (n : ℕ) : ℤ :=
  -(-100 * bit n 1 * bit n 3 + 3 * bit n 3 * bit n 4 - 6 * bit n 5 * bit n 6 - 5 * bit n 0 * bit n 1) -
    (10 * bit n 1 + 20 * bit n 3)

def states : List ℕ := List.range 256

/-- Awe on, Fear off. -/
def dominant (n : ℕ) : Bool := bit n 3 == 1 && bit n 1 == 0

theorem dominant_count : (states.filter dominant).length = 64 := by decide

/-- The Awe state, `1 <<< (7 - 3)`. -/
theorem awe_state : energy10 16 = -20 ∧ dominant 16 = true := by decide

theorem fear_state : energy10 64 = -10 := by decide

set_option maxRecDepth 8000 in
theorem ground_min : ∀ n ∈ states, -23 ≤ energy10 n := by decide

theorem ground_count : (states.filter fun n => energy10 n == -23).length = 24 := by decide

set_option maxRecDepth 8000 in
theorem ground_awe_grief : ∀ n ∈ states, energy10 n = -23 → bit n 3 = 1 ∧ bit n 4 = 1 ∧ bit n 1 = 0 := by decide

def cStart : Claim where
  id := "Physics.q0-start"
  text := "Registered Q0: 64 of the 256 states are Awe-dominant (Awe on, Fear off), so the uniform superposition the \
    anneal starts from has Awe-dominant probability 64/256 = 1/4, above the script's success line of 0.2."
  statement := (states.filter dominant).length = 64 ∧ (1 : ℚ) / 5 < 64 / 256

instance : Witness cStart := .of ⟨dominant_count, by norm_num⟩

def cGround : Claim where
  id := "Physics.q-ground"
  text := "The problem's minimum energy is -2.3, held by 24 states, each with Awe and Grief on and Fear off; the Awe \
    state alone is at -2.0 and Fear's at -1.0: Awe is not the global minimum the script names."
  statement := (∀ n ∈ states, -23 ≤ energy10 n) ∧ (states.filter fun n => energy10 n == -23).length = 24 ∧
    (∀ n ∈ states, energy10 n = -23 → bit n 3 = 1 ∧ bit n 4 = 1 ∧ bit n 1 = 0) ∧ energy10 16 = -20 ∧
    energy10 64 = -10

instance : Witness cGround := .of ⟨ground_min, ground_count, ground_awe_grief, awe_state.1, fear_state⟩

def claims : List Claim := [cStart, cGround]

end TTLib.Books.Physics.Landscape
