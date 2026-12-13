/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.Aperiodic

/-!
# Neuroscience: the eyes-open slope with the spectrum parameterised, judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit e02939a1); the record `Aperiodic` is written by
books/T-Theory/neuroscience/eeg_specparam.py: specparam (fooof 1.1.1) on PhysioNet EEGMMIDB, 30 subjects, eyes open
and closed.

R1 (the programme's reading, retested): the aperiodic exponent smaller with the eyes open at Oz in at least 20 of 30.
R2: the same for the mean over eight occipito-parietal channels. R3, a check on the fits: R^2 at least 0.95 at Oz in
at least 54 of the 60 subject-runs.
-/

namespace TTLib.Books.Neuroscience.AperiodicJudge

open TTLib Aperiodic

opaque subjectsObs : List Subject

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  subjects : subjectsObs = Aperiodic.subjects

/-- The record's order: subjects 1 to 30. -/
theorem order : Aperiodic.subjects.map (·.id) = (List.range 30).map (· + 1) := rfl

def flatterOz (l : List Subject) : Nat := (l.filter fun s => s.ozOpen < s.ozClosed).length
def steeperOz (l : List Subject) : Nat := (l.filter fun s => s.ozClosed < s.ozOpen).length
def flatterSet (l : List Subject) : Nat := (l.filter fun s => s.setOpen < s.setClosed).length
def steeperSet (l : List Subject) : Nat := (l.filter fun s => s.setClosed < s.setOpen).length
def goodFits (l : List Subject) (t : Int) : Nat := (l.filter (t ≤ ·.r2Open)).length + (l.filter (t ≤ ·.r2Closed)).length

def cR1 : Claim where
  id := "Neuroscience.r1-flatter-open-specparam"
  text := "Registered R1: with the spectrum parameterised (specparam), the aperiodic exponent is smaller, the background \
    flatter, with the eyes open at Oz in at least 20 of 30 subjects. It is in 13."
  statement := ∀ [Recorded], 20 ≤ flatterOz subjectsObs
  denial := ∀ [Recorded], ¬ 20 ≤ flatterOz subjectsObs

instance : Refutation cR1 := .ofDenial fun {h} => by
  rw [h.subjects]; decide

def cR2 : Claim where
  id := "Neuroscience.r2-flatter-open-set"
  text := "Registered R2: the same over the mean of eight occipito-parietal channels, in at least 20 of 30. It is in 16."
  statement := ∀ [Recorded], 20 ≤ flatterSet subjectsObs
  denial := ∀ [Recorded], ¬ 20 ≤ flatterSet subjectsObs

instance : Refutation cR2 := .ofDenial fun {h} => by
  rw [h.subjects]; decide

def cR3 : Claim where
  id := "Neuroscience.r3-fits-good"
  text := "Registered R3, a check: specparam's R^2 is at least 0.95 at Oz in at least 54 of the 60 subject-runs. It is in \
    47; ten of the thirteen short of it are eyes-open runs."
  statement := ∀ [Recorded], 54 ≤ goodFits subjectsObs 950
  denial := ∀ [Recorded], ¬ 54 ≤ goodFits subjectsObs 950

instance : Refutation cR3 := .ofDenial fun {h} => by
  rw [h.subjects]; decide

def cNoDirection : Claim where
  id := "Neuroscience.aperiodic-no-direction"
  text := "What holds: with the spectrum parameterised, opening the eyes moves the aperiodic exponent either way about \
    equally: at Oz flatter in 13 subjects and steeper in 16 (one tie), over eight channels flatter in 16 and steeper in \
    14; the simple fit's majority for steeper (19 of 30) does not survive. R^2 is at least 0.9 in 57 of 60 runs."
  statement := ∀ [Recorded], flatterOz subjectsObs = 13 ∧ steeperOz subjectsObs = 16 ∧
    flatterSet subjectsObs = 16 ∧ steeperSet subjectsObs = 14 ∧ goodFits subjectsObs 900 = 57

instance : Witness cNoDirection := .of fun {h} => by
  rw [h.subjects]; decide

def claims : List Claim := [cR1, cR2, cR3, cNoDirection]

end TTLib.Books.Neuroscience.AperiodicJudge
