/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims

/-!
# How much doubt is reasonable: standards of proof as thresholds (ISS-176, the Law volume)

The decision-theoretic reading of a standard of proof. A fact-finder believes the defendant guilty with probability
`p`. Convicting an innocent costs `k` times what acquitting a guilty person costs. Convicting has expected cost
`(1 - p) k`, acquitting `p`; so convict exactly when `p` exceeds `k / (k + 1)` (`convict_iff`). Blackstone's "better
that ten guilty persons escape than that one innocent suffer" gives 10/11; the civil standard, errors weighed alike,
gives 1/2; a harsher cost ratio, a higher threshold (`threshold_mono`).

And what the threshold does not give. Blackstone's maxim is often read as a ratio of errors, ten wrongful acquittals
for each wrongful conviction. The threshold does not secure it: the errors a court makes depend on how strong its cases
are, not only on its standard. A docket of cases each at probability 19/20, above 10/11, convicts everyone and makes
one wrongful conviction in twenty cases and no wrongful acquittal (`ratio_not_secured`).
-/

namespace TTLib.Theories.ProofStandard

/-- The threshold for a cost ratio `k`: wrongful conviction costs `k` times wrongful acquittal. -/
def threshold (k : ℚ) : ℚ := k / (k + 1)

/-- Convicting is the cheaper choice in expectation exactly when the probability of guilt exceeds the threshold. -/
theorem convict_iff (k p : ℚ) (hk : 0 < k) : (1 - p) * k < p ↔ threshold k < p := by
  unfold threshold
  rw [div_lt_iff₀ (by linarith)]
  constructor <;> intro h <;> linarith

/-- A harsher cost ratio raises the threshold. -/
theorem threshold_mono (k l : ℚ) (hk : 0 < k) (hkl : k < l) : threshold k < threshold l := by
  unfold threshold
  rw [div_lt_div_iff₀ (by linarith) (by linarith)]
  nlinarith

/-- Blackstone's ten to one, and the civil standard's one to one. -/
theorem blackstone : threshold 10 = 10 / 11 ∧ threshold 1 = 1 / 2 := by
  unfold threshold; norm_num

/-- A docket: for each case, the fact-finder's probability of guilt, taken as calibrated, so that of the cases at
probability `p` a share `p` are guilty. Expected wrongful convictions and wrongful acquittals at a threshold. -/
def wrongConvictions (t : ℚ) (docket : List ℚ) : ℚ := (docket.filter fun p => decide (t < p)).foldr (fun p s => 1 - p + s) 0

def wrongAcquittals (t : ℚ) (docket : List ℚ) : ℚ := (docket.filter fun p => !decide (t < p)).foldr (fun p s => p + s) 0

/-- The threshold does not secure the maxim's ratio of errors: twenty cases at probability 19/20, all above
Blackstone's 10/11, give one expected wrongful conviction and no wrongful acquittal. -/
theorem ratio_not_secured :
    wrongConvictions (threshold 10) (List.replicate 20 (19 / 20)) = 1 ∧
      wrongAcquittals (threshold 10) (List.replicate 20 (19 / 20)) = 0 := by
  unfold threshold; decide +kernel

def cThreshold : Claim where
  id := "ProofStandard.threshold"
  text := "If convicting an innocent costs k times acquitting a guilty person (k > 0), convicting is the cheaper choice \
    in expectation exactly when the probability of guilt exceeds k/(k+1): Blackstone's ten to one gives 10/11."
  statement := ∀ k p : ℚ, 0 < k → ((1 - p) * k < p ↔ threshold k < p)

instance : Witness cThreshold := .of fun k p hk => convict_iff k p hk

def cRatio : Claim where
  id := "ProofStandard.ratio-not-secured"
  text := "A threshold does not secure a ratio of errors: twenty cases at probability 19/20, above Blackstone's 10/11, \
    give one expected wrongful conviction and no wrongful acquittal."
  statement := wrongConvictions (threshold 10) (List.replicate 20 (19 / 20)) = 1 ∧
    wrongAcquittals (threshold 10) (List.replicate 20 (19 / 20)) = 0

instance : Witness cRatio := .of ratio_not_secured

def claims : List Claim := [cThreshold, cRatio]

end TTLib.Theories.ProofStandard
