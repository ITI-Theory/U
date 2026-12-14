/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.List.Sort
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.SheetRun
import TTLib.Books.Neuroscience.LinewidthJudge
import TTLib.Books.Neuroscience.LinewidthSheffield
import TTLib.Books.PsychiatryASD.EiSlope
import TTLib.Books.Neuroscience.SheffieldDfa
import TTLib.Books.Neuroscience.SheffieldBrain

/-!
# Neuroscience: the working model's typical brain against a second population, judged (ISS-180)

Registered in commit 78b5c6ac (seen first: the Sheffield medians and chi's quartiles). The flat sheet's record
(`SheetRun.sheet`) against the Sheffield records (`LinewidthSheffield`, `PsychiatryASD.EiSlope`), both groups.
Quartiles by a simple index rule on the sorted list: Q1 the element at n/4, Q3 at 3n/4.
-/

namespace TTLib.Books.Neuroscience.SheffieldModelJudge

open TTLib

opaque sheetObs : WorkingModel.Sheet
opaque peopleObs : List Linewidth.Subject
opaque slopesObs : List Books.PsychiatryASD.EiSlope.Subject
opaque dfaObs : List Int
opaque fitted : Int × Int × Int × Int

/-- The records, as the scripts wrote them. -/
class Recorded : Prop where
  sheet : sheetObs = SheetRun.sheet
  people : peopleObs = LinewidthSheffield.subjects
  slopes : slopesObs = Books.PsychiatryASD.EiSlope.subjects
  dfa : dfaObs = SheffieldDfa.dfa
  fit : fitted = (SheffieldBrain.peak, SheffieldBrain.tauM, SheffieldBrain.chi, SheffieldBrain.dfa)

def sorted (l : List Int) : List Int := l.insertionSort (· ≤ ·)
def inRange (x : Int) (l : List Int) : Bool := decide ((sorted l).headD 0 ≤ x ∧ x ≤ (sorted l).getLastD 0)
def inIqr (x : Int) (l : List Int) : Bool :=
  let s := sorted l
  decide (s.getD (s.length / 4) 0 ≤ x ∧ x ≤ s.getD (3 * s.length / 4) 0)

def peaks (l : List Linewidth.Subject) : List Int := (LinewidthJudge.kept l).map fun s => (s.peak : Int)
def taus (l : List Linewidth.Subject) : List Int := (LinewidthJudge.kept l).map fun s => (s.tau : Int)
def chis (l : List Books.PsychiatryASD.EiSlope.Subject) : List Int := l.map (·.chi)

def cW1s : Claim where
  id := "Neuroscience.w1s-peak-sheffield"
  text := "Registered W1s: the typical brain's alpha peak lies within the Sheffield adults' range."
  statement := ∀ [Recorded], inRange sheetObs.alphaPeak (peaks peopleObs) = true

set_option maxRecDepth 20000 in
instance : Witness cW1s := .of fun {h} => by rw [h.sheet, h.people]; decide

def cW2s : Claim where
  id := "Neuroscience.w2s-memory-sheffield"
  text := "Registered W2s: the typical brain's line memory lies within the Sheffield adults' range."
  statement := ∀ [Recorded], inRange sheetObs.tauM (taus peopleObs) = true
  denial := ∀ [Recorded], ¬ inRange sheetObs.tauM (taus peopleObs) = true

set_option maxRecDepth 20000 in
instance : Witness cW2s := .of fun {h} => by rw [h.sheet, h.people]; decide

def cW3s : Claim where
  id := "Neuroscience.w3s-slope-sheffield"
  text := "Registered W3s: the typical brain's background slope lies within the Sheffield adults' range."
  statement := ∀ [Recorded], inRange sheetObs.chi (chis slopesObs) = true
  denial := ∀ [Recorded], ¬ inRange sheetObs.chi (chis slopesObs) = true

set_option maxRecDepth 20000 in
instance : Witness cW3s := .of fun {h} => by rw [h.sheet, h.slopes]; decide

def cQ1 : Claim where
  id := "Neuroscience.q1-peak-iqr"
  text := "Registered Q1: the typical brain's alpha peak lies within the Sheffield adults' interquartile range."
  statement := ∀ [Recorded], inIqr sheetObs.alphaPeak (peaks peopleObs) = true
  denial := ∀ [Recorded], ¬ inIqr sheetObs.alphaPeak (peaks peopleObs) = true

set_option maxRecDepth 20000 in
instance : Witness cQ1 := .of fun {h} => by rw [h.sheet, h.people]; decide

def cQ2 : Claim where
  id := "Neuroscience.q2-memory-iqr"
  text := "Registered Q2: the typical brain's line memory lies within the Sheffield adults' interquartile range."
  statement := ∀ [Recorded], inIqr sheetObs.tauM (taus peopleObs) = true
  denial := ∀ [Recorded], ¬ inIqr sheetObs.tauM (taus peopleObs) = true

set_option maxRecDepth 20000 in
instance : Refutation cQ2 := .ofDenial fun {h} => by rw [h.sheet, h.people]; decide

def cQ3 : Claim where
  id := "Neuroscience.q3-slope-iqr"
  text := "Registered Q3: the typical brain's background slope lies within the Sheffield adults' interquartile range."
  statement := ∀ [Recorded], inIqr sheetObs.chi (chis slopesObs) = true
  denial := ∀ [Recorded], ¬ inIqr sheetObs.chi (chis slopesObs) = true

set_option maxRecDepth 20000 in
instance : Refutation cQ3 := .ofDenial fun {h} => by rw [h.sheet, h.slopes]; decide

def cW5s : Claim where
  id := "Neuroscience.w5s-dfa-sheffield"
  text := "Registered W5s: the typical brain's alpha amplitude memory in time (DFA exponent) lies within the Sheffield \
    adults' range."
  statement := ∀ [Recorded], inRange (sheetObs.dfa : Int) dfaObs = true

set_option maxRecDepth 20000 in
instance : Witness cW5s := .of fun {h} => by rw [h.sheet, h.dfa]; decide

def cQ5 : Claim where
  id := "Neuroscience.q5-dfa-iqr"
  text := "Registered Q5: the typical brain's DFA exponent lies within the Sheffield adults' interquartile range."
  statement := ∀ [Recorded], inIqr (sheetObs.dfa : Int) dfaObs = true
  denial := ∀ [Recorded], ¬ inIqr (sheetObs.dfa : Int) dfaObs = true

set_option maxRecDepth 20000 in
instance : Refutation cQ5 := .ofDenial fun {h} => by rw [h.sheet, h.dfa]; decide

def cF1 : Claim where
  id := "Neuroscience.f1-fitted-memory-iqr"
  text := "Registered F1: the typical brain built from the Sheffield fits' median parameters has its line memory within the \
    Sheffield adults' interquartile range."
  statement := ∀ [Recorded], inIqr fitted.2.1 (taus peopleObs) = true
  denial := ∀ [Recorded], ¬ inIqr fitted.2.1 (taus peopleObs) = true

set_option maxRecDepth 20000 in
instance : Refutation cF1 := .ofDenial fun {h} => by rw [h.fit, h.people]; decide

def cF2 : Claim where
  id := "Neuroscience.f2-fitted-slope-iqr"
  text := "Registered F2: the typical brain built from the Sheffield fits' median parameters has its background slope within the \
    Sheffield adults' interquartile range."
  statement := ∀ [Recorded], inIqr fitted.2.2.1 (chis slopesObs) = true
  denial := ∀ [Recorded], ¬ inIqr fitted.2.2.1 (chis slopesObs) = true

set_option maxRecDepth 20000 in
instance : Refutation cF2 := .ofDenial fun {h} => by rw [h.fit, h.slopes]; decide

def cF3 : Claim where
  id := "Neuroscience.f3-fitted-dfa-iqr"
  text := "Registered F3: the typical brain built from the Sheffield fits' median parameters has its DFA exponent within the \
    Sheffield adults' interquartile range."
  statement := ∀ [Recorded], inIqr fitted.2.2.2 (dfaObs) = true
  denial := ∀ [Recorded], ¬ inIqr fitted.2.2.2 (dfaObs) = true

set_option maxRecDepth 20000 in
instance : Refutation cF3 := .ofDenial fun {h} => by rw [h.fit, h.dfa]; decide

def cF4 : Claim where
  id := "Neuroscience.f4-fitted-peak-iqr"
  text := "Registered F4: the typical brain built from the Sheffield fits' median parameters has its alpha peak within the \
    Sheffield adults' interquartile range."
  statement := ∀ [Recorded], inIqr fitted.1 (peaks peopleObs) = true
  denial := ∀ [Recorded], ¬ inIqr fitted.1 (peaks peopleObs) = true

set_option maxRecDepth 20000 in
instance : Witness cF4 := .of fun {h} => by rw [h.fit, h.people]; decide

end TTLib.Books.Neuroscience.SheffieldModelJudge
