/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims

/-!
# The presumption that the machine is right (ISS-176, the Law volume: the Post Office Horizon prosecutions)

English law presumed, from 2000, that a computer was working properly unless shown otherwise. A minimal Bayes model of
what that presumption does to evidence. Shortfalls appear in the accounts of `k` branches. Either the accounting system
has a fault, with prior probability `β`, and the fault produces the shortfalls; or it has none, and each branch's
shortfall is its own keeper's theft, independently, with probability `θ`. The probability of a fault given `k`
shortfalls is `β / (β + (1 - β) θ ^ k)` (`faultGiven`).

* `numbers_speak`: with any prior above zero and `θ < 1`, each further branch with a shortfall makes a fault more
  likely; three branches already take a 1 in 100 prior to above 98 per cent when theft is 1 in 20.
* `presumption_blinds`: with the presumption, `β = 0`, the probability of a fault is zero after any number of
  shortfalls. No count of accused can count as evidence against the machine.
-/

namespace TTLib.Theories.Presumption

/-- The probability of a system fault after shortfalls at `k` branches. -/
def faultGiven (β θ : ℚ) (k : ℕ) : ℚ := β / (β + (1 - β) * θ ^ k)

/-- Under the presumption of reliability (prior zero), no number of shortfalls moves the probability of a fault. -/
theorem presumption_blinds (θ : ℚ) (k : ℕ) : faultGiven 0 θ k = 0 := by
  simp [faultGiven]

/-- With a prior above zero (below one) and theft less than certain, each further shortfall makes a fault more
likely (no less likely). -/
theorem numbers_speak (β θ : ℚ) (k : ℕ) (hβ : 0 < β) (hβ1 : β < 1) (hθ : 0 ≤ θ) (hθ1 : θ < 1) :
    faultGiven β θ k ≤ faultGiven β θ (k + 1) := by
  unfold faultGiven
  have hpow : θ ^ (k + 1) ≤ θ ^ k := by
    rw [pow_succ]; exact mul_le_of_le_one_right (pow_nonneg hθ k) hθ1.le
  have h1 : 0 ≤ (1 - β) * θ ^ (k + 1) := mul_nonneg (by linarith) (pow_nonneg hθ _)
  have h2 : (1 - β) * θ ^ (k + 1) ≤ (1 - β) * θ ^ k := mul_le_mul_of_nonneg_left hpow (by linarith)
  exact div_le_div_of_nonneg_left hβ.le (by linarith) (by linarith)

/-- Three branches: a 1 in 100 prior of a fault, theft at 1 in 20, and a fault is above 98 per cent likely. -/
theorem three_branches : 98 / 100 < faultGiven (1 / 100) (1 / 20) 3 := by
  unfold faultGiven; norm_num

def cBlinds : Claim where
  id := "Presumption.blinds"
  text := "Under a presumption that the system is reliable (a prior probability of fault of zero), shortfalls at any \
    number of branches leave the probability of a system fault at zero: the count of accused cannot be evidence."
  statement := ∀ (θ : ℚ) (k : ℕ), faultGiven 0 θ k = 0

instance : Witness cBlinds := .of presumption_blinds

def cNumbers : Claim where
  id := "Presumption.numbers-speak"
  text := "With any prior probability of a system fault above zero and theft less than certain, each further branch \
    with a shortfall makes a fault more likely; at a prior of 1 in 100 and theft at 1 in 20, three branches put it \
    above 98 per cent."
  statement := (∀ (β θ : ℚ) (k : ℕ), 0 < β → β < 1 → 0 ≤ θ → θ < 1 → faultGiven β θ k ≤ faultGiven β θ (k + 1)) ∧
    98 / 100 < faultGiven (1 / 100) (1 / 20) 3

instance : Witness cNumbers := .of ⟨numbers_speak, three_branches⟩

def claims : List Claim := [cBlinds, cNumbers]

end TTLib.Theories.Presumption
