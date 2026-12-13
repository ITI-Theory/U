/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComputerScience.Lz

/-!
# Computer Science: information and complexity, judged (ISS-176)

Registered before any code (ISSUES.md, ISS-176, commit 85870b06); the record `Lz` is written by lz_eeg.py. Z1: the
eyes-open minute more complex than the eyes-closed in at least 20 subjects. Z2: the working model's flat sheet too.
Z3: the model's eyes-closed complexity within the subjects' range.
-/

namespace TTLib.Books.ComputerScience.LzJudge

open TTLib Lz

opaque subjectsObs : List Subject
opaque closedObs : Nat
opaque openObs : Nat

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  subjects : subjectsObs = Lz.subjects
  closed : closedObs = Lz.modelClosed
  opened : openObs = Lz.modelOpen

def rises (ss : List Subject) : Nat := (ss.filter (fun s => decide (s.closedLz < s.openLz))).length
def lo (l : List Nat) : Nat := l.foldl min (l.headD 0)
def hi (l : List Nat) : Nat := l.foldl max 0

theorem thirty : Lz.subjects.length = 30 := rfl

def cZ1 : Claim where
  id := "ComputerScience.z1-eyes-open-complexity"
  text := "Registered Z1: on the raw minute at Oz, binarised at its median, opening the eyes raises Lempel-Ziv \
    complexity in at least 20 of the 30 subjects. It does in 14: about half, no direction."
  statement := ∀ [Recorded], 20 ≤ rises subjectsObs
  denial := ∀ [Recorded], ¬ 20 ≤ rises subjectsObs

set_option maxRecDepth 8000 in
instance : Refutation cZ1 := .ofDenial fun {h} => by rw [h.subjects]; decide

def cZ2 : Claim where
  id := "ComputerScience.z2-model-complexity"
  text := "Registered Z2: the working model's flat sheet, with the data's eyes-open setting, is more complex than with \
    its eyes closed. It is: 0.769 against 0.725."
  statement := ∀ [Recorded], closedObs < openObs

instance : Witness cZ2 := .of fun {h} => by rw [h.closed, h.opened]; decide

def cZ3 : Claim where
  id := "ComputerScience.z3-model-in-range"
  text := "Registered Z3: the model's eyes-closed complexity (0.725) lies within the thirty subjects' (0.375 to 0.766)."
  statement := ∀ [Recorded], lo (subjectsObs.map (·.closedLz)) ≤ closedObs ∧ closedObs ≤ hi (subjectsObs.map (·.closedLz))

set_option maxRecDepth 8000 in
instance : Witness cZ3 := .of fun {h} => by rw [h.subjects, h.closed]; decide

def claims : List Claim := [cZ1, cZ2, cZ3]

end TTLib.Books.ComputerScience.LzJudge
