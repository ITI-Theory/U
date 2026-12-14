/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.CrowdFold
import TTLib.Books.ComplexSystems.CrowdFoldSmooth

/-!
# Complex Systems: the single file's fold, judged (ISS-176)

Registered in commit 9a789cfc after B1-B2 and because of their reading; the record `CrowdFold` is written by
books/T-Theory/complex-systems/crowd_fold.py. Observed stop-and-go: N = 52, 55, 59. A runaway reproduces nothing.
-/

namespace TTLib.Books.ComplexSystems.CrowdFoldJudge

open TTLib CrowdFold

opaque ringsObs : List Ring

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  rings : ringsObs = CrowdFold.rings

def observedSG (r : Ring) : Bool := decide (52 ≤ r.n)

def cC1 : Claim where
  id := "ComplexSystems.c1-fold-small-stable"
  text := "Registered C1: the delayed two-gap model with a body's stop is stable to a small ripple at every density: no \
    ring stops and goes."
  statement := ∀ [Recorded], ringsObs.all (fun r => !r.awaySmall && decide (r.slowSmall < 1000)) = true

instance : Witness cC1 := .of fun {h} => by rw [h.rings]; decide

def largeMatches (rs : List Ring) : Bool :=
  decide (5 ≤ rs.countP (fun r => !r.awayLarge && decide (1000 ≤ r.slowLarge) == observedSG r))

def cC2 : Claim where
  id := "ComplexSystems.c2-fold-large-kick"
  text := "Registered C2: after one walker stands for two seconds, the model stops and goes in the same rings as the \
    walkers did, in at least 5 of 6."
  statement := ∀ [Recorded], largeMatches ringsObs = true
  denial := ∀ [Recorded], ¬ largeMatches ringsObs = true

instance : Refutation cC2 := .ofDenial fun {h} => by rw [h.rings]; decide

opaque smoothObs : List CrowdFoldSmooth.Ring

/-- The smooth-stop record, as the script wrote it. -/
class RecordedSmooth : Prop where
  rings : smoothObs = CrowdFoldSmooth.rings

def cZ1 : Claim where
  id := "ComplexSystems.z1-smooth-small-stable"
  text := "Registered Z1: the measured two-gap walker with a smooth stop (no hard stop) is stable to a small ripple at \
    every density."
  statement := ∀ [RecordedSmooth], smoothObs.all (fun r => !r.awaySmall && decide (r.slowSmall < 1000)) = true

instance : Witness cZ1 := .of fun {h} => by rw [h.rings]; decide

def smoothMatches (rs : List CrowdFoldSmooth.Ring) : Bool :=
  decide (5 ≤ rs.countP (fun r => !r.awayLarge && decide (1000 ≤ r.slowLarge) == decide (52 ≤ r.n)))

def cZ2 : Claim where
  id := "ComplexSystems.z2-smooth-large-kick"
  text := "Registered Z2: with the smooth stop, a two-second stop jams the rings exactly where the walkers jammed, in at \
    least 5 of 6."
  statement := ∀ [RecordedSmooth], smoothMatches smoothObs = true
  denial := ∀ [RecordedSmooth], ¬ smoothMatches smoothObs = true

instance : Refutation cZ2 := .ofDenial fun {h} => by rw [h.rings]; decide

end TTLib.Books.ComplexSystems.CrowdFoldJudge
