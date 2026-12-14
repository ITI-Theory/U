/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.List.Sort
import TTLib.Core.Claims
import TTLib.Books.PsychiatryASD.EiSlope

/-!
# Psychiatry and ASD: excitation and inhibition in the resting EEG's background, judged (ISS-176)

Registered in commit 43cdcecb (two rival predictions), dataset amended in commit e51f1598 before any data were seen; the
record `EiSlope` is written by books/T-Theory/psychiatry-asd/ei_slope.py. Medians by Mathlib's insertion sort (kernel
reducible, and proved sorted and a permutation). Framed as difference, not deficit.
-/

namespace TTLib.Books.PsychiatryASD.EiSlopeJudge

open TTLib EiSlope

opaque subjectsObs : List Subject

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  subjects : subjectsObs = EiSlope.subjects

/-- Twice the median of a list of integers. -/
def twiceMedian (l : List Int) : Int :=
  let s := l.insertionSort (· ≤ ·)
  let n := s.length
  if n % 2 == 1 then 2 * s.getD (n / 2) 0 else s.getD (n / 2 - 1) 0 + s.getD (n / 2) 0

def group (ss : List Subject) (autistic : Bool) : List Int := (ss.filter (·.autistic == autistic)).map (·.chi)

def cX1 : Claim where
  id := "PsychiatryASD.x1-ei-steeper"
  text := "Registered X1 (the working model's E/I dial: weaker inhibition steepens the background): the autistic \
    adults' median background slope exceeds the neurotypical adults'."
  statement := ∀ [Recorded], twiceMedian (group subjectsObs false) < twiceMedian (group subjectsObs true)

set_option maxRecDepth 20000 in
instance : Witness cX1 := .of fun {h} => by rw [h.subjects]; decide

def cX2 : Claim where
  id := "PsychiatryASD.x2-ei-flatter"
  text := "Registered X2 (Gao, Peterson and Voytek's mapping: a higher E/I ratio flattens the background): the autistic \
    adults' median below the neurotypical adults'."
  statement := ∀ [Recorded], twiceMedian (group subjectsObs true) < twiceMedian (group subjectsObs false)
  denial := ∀ [Recorded], ¬ twiceMedian (group subjectsObs true) < twiceMedian (group subjectsObs false)

set_option maxRecDepth 20000 in
instance : Refutation cX2 := .ofDenial fun {h} => by rw [h.subjects]; decide

def cX3 : Claim where
  id := "PsychiatryASD.x3-ei-not-trivial"
  text := "Registered X3: the groups' medians differ by at least 0.05."
  statement := ∀ [Recorded], 100 ≤ (twiceMedian (group subjectsObs true) - twiceMedian (group subjectsObs false)).natAbs

set_option maxRecDepth 20000 in
instance : Witness cX3 := .of fun {h} => by rw [h.subjects]; decide

end TTLib.Books.PsychiatryASD.EiSlopeJudge
