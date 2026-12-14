/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.PsychiatryASD.EiSlopeJudge
import TTLib.Books.Neuroscience.LoopLinewidth

/-!
# Neuroscience: is the brevity the fit's? judged (ISS-180)

Registered in commit b6da6b4c (after F1-F4, nothing computed); the record `LoopLinewidth` is written by
books/T-Theory/neuroscience/loop_linewidth.py. Medians as `PsychiatryASD.EiSlopeJudge.twiceMedian`.
-/

namespace TTLib.Books.Neuroscience.LoopLinewidthJudge

open TTLib LoopLinewidth

opaque shefObs : List Row
opaque mmiObs : List Row

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  shef : shefObs = LoopLinewidth.sheffield
  mmi : mmiObs = LoopLinewidth.eegmmidb

def broader (l : List Row) : Nat := (l.filter fun r => r.measured < r.fitted).length
def twoThirds (l : List Row) : Bool := decide (2 * l.length ≤ 3 * broader l)
def ratios (l : List Row) : List Int := l.map fun r => 1000 * r.fitted / r.measured

def cL1 : Claim where
  id := "Neuroscience.l1-fit-broader-sheffield"
  text := "Registered L1: the loop model's fitted spectrum draws the alpha line broader than measured in at least two \
    thirds of the Sheffield recordings."
  statement := ∀ [Recorded], twoThirds shefObs = true
  denial := ∀ [Recorded], ¬ twoThirds shefObs = true

set_option maxRecDepth 20000 in
instance : Witness cL1 := .of fun {h} => by rw [h.shef]; decide

def cL2 : Claim where
  id := "Neuroscience.l2-fit-broader-eegmmidb"
  text := "Registered L2: so in the EEGMMIDB recordings the loop was first fitted to."
  statement := ∀ [Recorded], twoThirds mmiObs = true
  denial := ∀ [Recorded], ¬ twoThirds mmiObs = true

set_option maxRecDepth 20000 in
instance : Witness cL2 := .of fun {h} => by rw [h.mmi]; decide

def cL3 : Claim where
  id := "Neuroscience.l3-fit-ratio"
  text := "Registered L3: in the Sheffield recordings the median ratio of fitted to measured alpha linewidth is at \
    least 1.5."
  statement := ∀ [Recorded], 3000 ≤ PsychiatryASD.EiSlopeJudge.twiceMedian (ratios shefObs)
  denial := ∀ [Recorded], ¬ 3000 ≤ PsychiatryASD.EiSlopeJudge.twiceMedian (ratios shefObs)

set_option maxRecDepth 20000 in
instance : Witness cL3 := .of fun {h} => by rw [h.shef]; decide

end TTLib.Books.Neuroscience.LoopLinewidthJudge
