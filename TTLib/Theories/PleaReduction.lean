/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Order.MinMax
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims

/-!
# Rules as code: the guilty-plea reduction (ISS-176, the Law volume)

The Sentencing Council's guideline "Reduction in sentence for a guilty plea" (first hearing on or after 1 June 2017;
OGL v3.0), written as a program and checked. The reduction is a fraction of the sentence: one third for a plea at the
first stage, at most one quarter after it, falling to one tenth on the first day of trial. Its stated purpose is "to
encourage those who are going to plead guilty to do so as early in the court process as possible". For third domestic
burglary and third class A trafficking (Sentencing Code ss 313, 314) the reduced sentence may not fall below 80 per
cent of the minimum term.

* `reduce_mono`: the reduction preserves rank-ordering: the more serious case stays the more severely punished.
* `earlier_never_worse`: a larger reduction never gives a longer sentence.
* `floor_kills_incentive`: with the floor, where the appropriate sentence is the minimum term itself, every reduction
  from one fifth to one third gives the same sentence, four fifths of the minimum. A plea at the first stage (one
  third) earns nothing over a plea after it (one quarter); a plea costs more only once its reduction falls below one
  fifth, close to trial. The guideline's incentive to plead early is zero in that band.
-/

namespace TTLib.Theories.PleaReduction

/-- The sentence after a reduction of fraction `f`. -/
def reduce (s f : ℚ) : ℚ := s * (1 - f)

/-- With the floor: never below 80 per cent of the minimum term `m`. -/
def reduceFloor (m s f : ℚ) : ℚ := max (reduce s f) (4 / 5 * m)

/-- The reduction preserves rank-ordering. -/
theorem reduce_mono (s s' f : ℚ) (hf : f ≤ 1) (h : s ≤ s') : reduce s f ≤ reduce s' f := by
  unfold reduce; exact mul_le_mul_of_nonneg_right h (by linarith)

/-- An earlier plea (a larger reduction) never gives a longer sentence, with or without the floor. -/
theorem earlier_never_worse (m s f f' : ℚ) (hs : 0 ≤ s) (h : f ≤ f') :
    reduce s f' ≤ reduce s f ∧ reduceFloor m s f' ≤ reduceFloor m s f := by
  have h1 : reduce s f' ≤ reduce s f := by
    unfold reduce; exact mul_le_mul_of_nonneg_left (by linarith) hs
  exact ⟨h1, max_le_max h1 le_rfl⟩

/-- With the floor, where the appropriate sentence is the minimum term, every reduction from one fifth to one third
gives the same sentence, four fifths of the minimum: a first-stage plea and a later one are punished alike. -/
theorem floor_kills_incentive (m f : ℚ) (hm : 0 ≤ m) (h1 : 1 / 5 ≤ f) :
    reduceFloor m m f = 4 / 5 * m := by
  unfold reduceFloor reduce
  apply max_eq_right
  nlinarith

/-- An instance: third domestic burglary, minimum three years (36 months): a first-stage plea and a plea after the
first stage both give 28.8 months; without the floor they would give 24 and 27. -/
theorem burglary_example :
    reduceFloor 36 36 (1 / 3) = 144 / 5 ∧ reduceFloor 36 36 (1 / 4) = 144 / 5 ∧
      reduce 36 (1 / 3) = 24 ∧ reduce 36 (1 / 4) = 27 := by
  unfold reduceFloor reduce; norm_num

def cMono : Claim where
  id := "PleaReduction.preserves-rank"
  text := "The guilty-plea reduction, a fraction of the sentence, preserves rank-ordering: the more serious case stays \
    the more severely punished."
  statement := ∀ s s' f : ℚ, f ≤ 1 → s ≤ s' → reduce s f ≤ reduce s' f

instance : Witness cMono := .of reduce_mono

def cFloor : Claim where
  id := "PleaReduction.floor-kills-incentive"
  text := "With the 80 per cent floor for minimum-term offences, where the appropriate sentence is the minimum term \
    itself, every reduction from one fifth to one third gives the same sentence: a first-stage plea earns nothing over \
    a later one, against the guideline's stated purpose."
  statement := ∀ m f : ℚ, 0 ≤ m → 1 / 5 ≤ f → reduceFloor m m f = 4 / 5 * m

instance : Witness cFloor := .of floor_kills_incentive

def claims : List Claim := [cMono, cFloor]

end TTLib.Theories.PleaReduction
