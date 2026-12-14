/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ClinicalPsychology.FearReturn

/-!
# The Trauma volume: the return of fear, judged (ISS-176)

Registered before any code (ISSUES.md, ISS-176, commit 452c0507); the record `FearReturn` is written by
books/T-Theory/clinical-psychology/fear_return.py. Each condition's ten seeds' per cent of cues from which fear
returned; "at most 20% in the mean" is "at most 200 in the sum".
-/

namespace TTLib.Books.ClinicalPsychology.FearReturnJudge

open TTLib FearReturn

opaque condsObs : List Condition

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  conds : condsObs = FearReturn.conditions

def total (cs : List Condition) (n : String) : Nat := ((cs.find? (·.name == n)).map (·.returns.sum)).getD 0

def cR1 : Claim where
  id := "ClinicalPsychology.r1-extinction-works"
  text := "Registered R1, a check: right after extinction, fear returns from at most a fifth of the cues. From none."
  statement := ∀ [Recorded], total condsObs "extinctionNow" ≤ 200

instance : Witness cR1 := .of fun {h} => by rw [h.conds]; decide

def cR2 : Claim where
  id := "ClinicalPsychology.r2-spontaneous-recovery"
  text := "Registered R2, spontaneous recovery: when the recent learning fades, fear returns after extinction from at \
    least half the cues. From all of them: the old memory was never changed, only outcompeted."
  statement := ∀ [Recorded], 500 ≤ total condsObs "extinctionLater"

instance : Witness cR2 := .of fun {h} => by rw [h.conds]; decide

def cR3 : Claim where
  id := "ClinicalPsychology.r3-update-blocks-return"
  text := "Registered R3: after a reconsolidation update, the same fading brings fear back from at most a fifth of the \
    cues. From none: the original was rewritten, so fading the change leaves it rewritten in part."
  statement := ∀ [Recorded], total condsObs "updateLater" ≤ 200

instance : Witness cR3 := .of fun {h} => by rw [h.conds]; decide

def cR4 : Claim where
  id := "ClinicalPsychology.r4-stress"
  text := "Registered R4: under heat (stress), fear returns after extinction at least as often as cold. As often: every \
    time."
  statement := ∀ [Recorded], total condsObs "extinctionLater" ≤ total condsObs "extinctionLaterHot"

instance : Witness cR4 := .of fun {h} => by rw [h.conds]; decide

def cR5 : Claim where
  id := "ClinicalPsychology.r5-proportional-update"
  text := "Registered R5 (after R3's caveat): a proportional reconsolidation update, which never takes the fear memory \
    below zero, still blocks the return of fear after fading, from at most a fifth of the cues."
  statement := ∀ [Recorded], total condsObs "updatePropLater" ≤ 200
  denial := ∀ [Recorded], ¬ total condsObs "updatePropLater" ≤ 200

instance : Refutation cR5 := .ofDenial fun {h} => by rw [h.conds]; decide

def cR7 : Claim where
  id := "ClinicalPsychology.r7-remembered-not-triggered"
  text := "Registered R7: after the proportional update and fading, the fear memory cued in full is still recalled, in \
    at least 90% of trials."
  statement := ∀ [Recorded], 900 ≤ total condsObs "fearRecalledProp"

instance : Witness cR7 := .of fun {h} => by rw [h.conds]; decide

def cR8 : Claim where
  id := "ClinicalPsychology.r8-remembered-not-triggered-now"
  text := "Registered R8: right after the proportional update, before fading, fear returns from the situation in at most \
    a fifth of cues and the memory cued in full is recalled in at least 90%: remembered, not triggered."
  statement := ∀ [Recorded], total condsObs "updatePropNow" ≤ 200 ∧ 900 ≤ total condsObs "fearRecalledPropNow"
  denial := ∀ [Recorded], ¬ (total condsObs "updatePropNow" ≤ 200 ∧ 900 ≤ total condsObs "fearRecalledPropNow")

instance : Refutation cR8 := .ofDenial fun {h} => by rw [h.conds]; decide

def claims : List Claim := [cR1, cR2, cR3, cR4, cR5, cR7, cR8]

end TTLib.Books.ClinicalPsychology.FearReturnJudge
