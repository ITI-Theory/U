/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.PsychiatryASD.EiSlopeJudge
import TTLib.Books.Neuroscience.LoopLinewidth
import TTLib.Books.Neuroscience.PeakWeighted
import TTLib.Books.Neuroscience.MedoidBrain

/-!
# Neuroscience: is the brevity the fit's? judged (ISS-180)

Registered in commit b6da6b4c (after F1-F4, nothing computed); the record `LoopLinewidth` is written by
books/T-Theory/neuroscience/loop_linewidth.py. Medians as `PsychiatryASD.EiSlopeJudge.twiceMedian`.
-/

namespace TTLib.Books.Neuroscience.LoopLinewidthJudge

open TTLib LoopLinewidth

opaque shefObs : List Row
opaque mmiObs : List Row
opaque wRows : List Row
opaque wBrain : Bool × Int × Int × Int
opaque mBrain : Bool × Int × Int × Int

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  shef : shefObs = LoopLinewidth.sheffield
  mmi : mmiObs = LoopLinewidth.eegmmidb
  wrows : wRows = PeakWeighted.rows
  wbrain : wBrain = (PeakWeighted.stable, PeakWeighted.tauM, PeakWeighted.dfa, PeakWeighted.peak)
  mbrain : mBrain = (MedoidBrain.stable, MedoidBrain.tauM, MedoidBrain.dfa, MedoidBrain.peak)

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

/-! P1-P4, registered in commit 27929d64 after L1-L3: the peak-weighted fit (`PeakWeighted`). The interquartile
ranges are the Sheffield records' (`SheffieldModelJudge`'s rule): 179-342 ms, 679-813, 9046-10618 mHz. -/

def cP1 : Claim where
  id := "Neuroscience.p1-weighted-fit-width"
  text := "Registered P1: weighting the alpha band tenfold, the loop's fit draws the Sheffield alpha lines no more than \
    1.2 times their measured width (median)."
  statement := ∀ [Recorded], PsychiatryASD.EiSlopeJudge.twiceMedian (ratios wRows) ≤ 2400
  denial := ∀ [Recorded], ¬ PsychiatryASD.EiSlopeJudge.twiceMedian (ratios wRows) ≤ 2400

set_option maxRecDepth 20000 in
instance : Witness cP1 := .of fun {h} => by rw [h.wrows]; decide

def cP2 : Claim where
  id := "Neuroscience.p2-weighted-brain-memory"
  text := "Registered P2: the typical brain built from the peak-weighted fits has its line memory within the \
    Sheffield interquartile range."
  statement := ∀ [Recorded], wBrain.1 = true ∧ 179 ≤ wBrain.2.1 ∧ wBrain.2.1 ≤ 342
  denial := ∀ [Recorded], ¬ (wBrain.1 = true ∧ 179 ≤ wBrain.2.1 ∧ wBrain.2.1 ≤ 342)

instance : Refutation cP2 := .ofDenial fun {h} => by rw [h.wbrain]; decide

def cP3 : Claim where
  id := "Neuroscience.p3-weighted-brain-dfa"
  text := "Registered P3: so its amplitude DFA."
  statement := ∀ [Recorded], wBrain.1 = true ∧ 679 ≤ wBrain.2.2.1 ∧ wBrain.2.2.1 ≤ 813
  denial := ∀ [Recorded], ¬ (wBrain.1 = true ∧ 679 ≤ wBrain.2.2.1 ∧ wBrain.2.2.1 ≤ 813)

instance : Refutation cP3 := .ofDenial fun {h} => by rw [h.wbrain]; decide

def cP4 : Claim where
  id := "Neuroscience.p4-weighted-brain-peak"
  text := "Registered P4: so its alpha peak."
  statement := ∀ [Recorded], wBrain.1 = true ∧ 9046 ≤ wBrain.2.2.2 ∧ wBrain.2.2.2 ≤ 10618
  denial := ∀ [Recorded], ¬ (wBrain.1 = true ∧ 9046 ≤ wBrain.2.2.2 ∧ wBrain.2.2.2 ≤ 10618)

instance : Witness cP4 := .of fun {h} => by rw [h.wbrain]; decide

/-! MD1-MD3, registered in commit 72d8d09f after P1-P4: the medoid typical brain (`MedoidBrain`). -/

def cMD1 : Claim where
  id := "Neuroscience.md1-medoid-memory"
  text := "Registered MD1: the typical brain taken as the recording nearest the population's medians, rebuilt from its \
    peak-weighted fit, has its line memory within the Sheffield interquartile range."
  statement := ∀ [Recorded], mBrain.1 = true ∧ 179 ≤ mBrain.2.1 ∧ mBrain.2.1 ≤ 342
  denial := ∀ [Recorded], ¬ (mBrain.1 = true ∧ 179 ≤ mBrain.2.1 ∧ mBrain.2.1 ≤ 342)

instance : Refutation cMD1 := .ofDenial fun {h} => by rw [h.mbrain]; decide

def cMD2 : Claim where
  id := "Neuroscience.md2-medoid-dfa"
  text := "Registered MD2: so its amplitude DFA."
  statement := ∀ [Recorded], mBrain.1 = true ∧ 679 ≤ mBrain.2.2.1 ∧ mBrain.2.2.1 ≤ 813
  denial := ∀ [Recorded], ¬ (mBrain.1 = true ∧ 679 ≤ mBrain.2.2.1 ∧ mBrain.2.2.1 ≤ 813)

instance : Refutation cMD2 := .ofDenial fun {h} => by rw [h.mbrain]; decide

def cMD3 : Claim where
  id := "Neuroscience.md3-medoid-peak"
  text := "Registered MD3: so its alpha peak."
  statement := ∀ [Recorded], mBrain.1 = true ∧ 9046 ≤ mBrain.2.2.2 ∧ mBrain.2.2.2 ≤ 10618
  denial := ∀ [Recorded], ¬ (mBrain.1 = true ∧ 9046 ≤ mBrain.2.2.2 ∧ mBrain.2.2.2 ≤ 10618)

instance : Witness cMD3 := .of fun {h} => by rw [h.mbrain]; decide

end TTLib.Books.Neuroscience.LoopLinewidthJudge
