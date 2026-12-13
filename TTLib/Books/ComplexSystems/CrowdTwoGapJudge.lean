/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.CrowdTwoGap

/-!
# Complex Systems: the two-gap delayed model's ring stability, judged (ISS-176)

Registered in commit 5b9dca76 after A1-A2 (a check of a derivation, labelled so); the record `CrowdTwoGap` is written by
books/T-Theory/complex-systems/crowd_twogap.py.
-/

namespace TTLib.Books.ComplexSystems.CrowdTwoGapJudge

open TTLib CrowdTwoGap

opaque ringsObs : List Ring

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  rings : ringsObs = CrowdTwoGap.rings

def cB1 : Claim where
  id := "ComplexSystems.b1-two-gap-stable-pooled"
  text := "Registered B1: with the measured reaction time and the pooled two-gap weights, every mode of every ring \
    where walkers interact is linearly stable."
  statement := ∀ [Recorded], ringsObs.all (fun r => decide (r.pooled < 0)) = true

instance : Witness cB1 := .of fun {h} => by rw [h.rings]; decide

def cB2 : Claim where
  id := "ComplexSystems.b2-two-gap-stable-own"
  text := "Registered B2: with each run's own two-gap weights, every mode of every ring is linearly stable."
  statement := ∀ [Recorded], ringsObs.all (fun r => decide (r.own < 0)) = true

instance : Witness cB2 := .of fun {h} => by rw [h.rings]; decide

end TTLib.Books.ComplexSystems.CrowdTwoGapJudge
