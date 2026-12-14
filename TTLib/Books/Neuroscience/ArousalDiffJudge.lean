/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.ArousalDiff

/-!
# Neuroscience: differentiation by arousal, judged (ISS-176, V1-V2)

Registered in commit d209492a before the analysis; the record `ArousalDiff` is written by
books/T-Theory/neuroscience/arousal_differentiation.py. Differentiation in thousandths, low, middle, high arousal.
-/

namespace TTLib.Books.Neuroscience.ArousalDiffJudge

open TTLib ArousalDiff

opaque obs : List Int

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  values : obs = differentiation

def dAt (k : Nat) : Int := obs.getD k 0

def cV1 : Claim where
  id := "Neuroscience.v1-arousal-inverted-u"
  text := "Registered V1: one person's emotional differentiation (1 - mean signed Spearman correlation of twelve mood \
    items) is highest at middle arousal, above both low and high (the repaired model's gain cascade)."
  statement := ∀ [Recorded], dAt 0 < dAt 1 ∧ dAt 2 < dAt 1
  denial := ∀ [Recorded], ¬ (dAt 0 < dAt 1 ∧ dAt 2 < dAt 1)

instance : Refutation cV1 := .ofDenial fun {h} => by unfold dAt; rw [h.values]; decide

def cV2 : Claim where
  id := "Neuroscience.v2-arousal-rising"
  text := "Registered V2: differentiation is higher at middle arousal than at low (the rising half)."
  statement := ∀ [Recorded], dAt 0 < dAt 1
  denial := ∀ [Recorded], ¬ dAt 0 < dAt 1

instance : Witness cV2 := .of fun {h} => by unfold dAt; rw [h.values]; decide

def claims : List Claim := [cV1, cV2]

end TTLib.Books.Neuroscience.ArousalDiffJudge
