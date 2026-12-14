/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import TTLib.Core.Claims
import Mathlib.Data.Rat.Defs
import TTLib.Theories.Proportionality

/-!
# A forward-looking theory of punishment as a second socket (ISS-176, the Law volume)

Von Hirsch's desert theory looks back: a sentence fits the crime, and prior record earns only a small, early-lost
discount. A forward-looking theory, behaviourism's in the extreme (Skinner: behaviour is shaped by its consequences,
and desert and free will drop out), looks only ahead: a sentence is justified by what it prevents, so prior record may
weigh exactly what it predicts and no more. Written as a socket for the same `Scale`: at each offence, the worst
record's severity over the first offender's is at most the ratio of the risks the two records predict (`RiskWeighted`).

The theorem that matters is independence (`verdicts_independent`): a scale can satisfy desert's limited weight and fail
the forward-looking bound, and another can satisfy the forward-looking bound and fail limited weight. The same law can
pass one theory and fail the other; which verdict a law deserves depends on the theory plugged in.
-/

namespace TTLib.Theories.ForwardLooking

open Proportionality

/-- Record weighs no more than it predicts: at every offence, severity with record `r` over severity with no record
(record 0) is at most `risk r / risk 0`. -/
def RiskWeighted {O : Type} (s : Scale O Nat) (risk : Nat → ℚ) : Prop :=
  ∀ a r, (s.severity a r : ℚ) * risk 0 ≤ (s.severity a 0 : ℚ) * risk r

/-- Desert's shape with a heavy record: 10, then 30 for ever (the plateau reached at the first conviction). -/
def heavyPlateau : Scale Unit Nat where
  seriousness _ := 0
  severity _ r := if r = 0 then 10 else 30

/-- Risk that doubles with the first conviction and then stays: 10 per cent, then 20. -/
def riskDoubles : Nat → ℚ := fun r => if r = 0 then 1 / 10 else 1 / 5

/-- An incapacitation shape: severity grows with every conviction, as the risk it answers to does. -/
def tracksRisk : Scale Unit Nat where
  seriousness _ := 0
  severity _ r := 10 * (r + 1)

/-- Risk that rises with every conviction. -/
def riskRises : Nat → ℚ := fun r => (r + 1) / 10

/-- The two theories' requirements are independent. A scale can meet desert's limited weight (a plateau from the first
conviction) and weigh record above what it predicts; another can weigh record exactly as it predicts and meet desert's
plateau at no record count at all. -/
theorem verdicts_independent :
    (LimitedWeight heavyPlateau 1 ∧ ¬ RiskWeighted heavyPlateau riskDoubles) ∧
    (RiskWeighted tracksRisk riskRises ∧ ∀ k, ¬ LimitedWeight tracksRisk k) := by
  refine ⟨⟨⟨?_, ?_⟩, ?_⟩, ?_, ?_⟩
  · intro a r; rcases r with _ | r <;> simp [heavyPlateau]
  · intro a r h; have : r ≠ 0 := by omega
    simp [heavyPlateau, this]
  · intro h; have := h () 1; simp [heavyPlateau, riskDoubles] at this; norm_num at this
  · intro a r; simp only [tracksRisk, riskRises]; push_cast; ring_nf; exact le_refl _
  · intro k h; have := h.2 () (k + 1) (by omega); simp [tracksRisk] at this

def cIndependent : Claim where
  id := "ForwardLooking.verdicts-independent"
  text := "Desert's limited weight of record and the forward-looking bound (record weighs no more than it predicts) are \
    independent requirements: a scale can meet either and fail the other, so the same law can pass one theory of \
    punishment and fail the other."
  statement := (LimitedWeight heavyPlateau 1 ∧ ¬ RiskWeighted heavyPlateau riskDoubles) ∧
    (RiskWeighted tracksRisk riskRises ∧ ∀ k, ¬ LimitedWeight tracksRisk k)

instance : Witness cIndependent := .of verdicts_independent

def claims : List Claim := [cIndependent]

end TTLib.Theories.ForwardLooking
