/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.Arousal

/-!
# Neuroscience: the field's temperature with the eyes open, judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit c82d1550); the record `Arousal` is written by
books/T-Theory/neuroscience/eeg_arousal.py from PhysioNet's EEGMMIDB (runs 1 and 2, Oz). The FM-HN reading: a more
aroused state is hotter; hotter means a flatter aperiodic spectrum and broader lines. Assumed: eyes open is the more
aroused resting state.

A1 (flatter when open): chi smaller eyes open in at least two thirds of the subjects. A2 (broader when open): the FWHM
larger eyes open in at least two thirds of those with a peak in both. A3, a check (Berger): the alpha height lower eyes
open in at least 90% of those with a peak in both.
-/

namespace TTLib.Books.Neuroscience.ArousalJudge

open TTLib Arousal

opaque pairsObs : List Pair

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  pairs : pairsObs = Arousal.pairs

def both (l : List Pair) : List Pair := l.filter fun p => p.peakOpen && p.peakClosed

def flatter (l : List Pair) : Nat := (l.filter fun p => p.chiOpen < p.chiClosed).length
def broader (l : List Pair) : Nat := ((both l).filter fun p => p.fwhmClosed < p.fwhmOpen).length
def weaker (l : List Pair) : Nat := ((both l).filter fun p => p.heightOpen < p.heightClosed).length

def cA1 : Claim where
  id := "Neuroscience.a1-flatter-open"
  text := "Registered A1 (the FM-HN's hotter-when-aroused, as the aperiodic slope): the 1/f exponent is smaller \\
    with the eyes open than closed in at least two thirds of the subjects."
  statement := ∀ [Recorded], 2 * pairsObs.length ≤ 3 * flatter pairsObs
  denial := ∀ [Recorded], ¬ 2 * pairsObs.length ≤ 3 * flatter pairsObs

instance : Refutation cA1 := .ofDenial fun {h} => by
  rw [h.pairs]; decide

def cA2 : Claim where
  id := "Neuroscience.a2-broader-open"
  text := "Registered A2 (hotter means broader lines, a shorter memory): the alpha line is broader with the eyes \\
    open in at least two thirds of the subjects with a peak in both runs."
  statement := ∀ [Recorded], 2 * (both pairsObs).length ≤ 3 * broader pairsObs
  denial := ∀ [Recorded], ¬ 2 * (both pairsObs).length ≤ 3 * broader pairsObs

instance : Refutation cA2 := .ofDenial fun {h} => by
  rw [h.pairs]; decide

def cA3 : Claim where
  id := "Neuroscience.a3-berger-check"
  text := "Registered A3, a check (the Berger effect): alpha is weaker with the eyes open in at least 90% of the \\
    subjects with a peak in both runs."
  statement := ∀ [Recorded], 9 * (both pairsObs).length ≤ 10 * weaker pairsObs
  denial := ∀ [Recorded], ¬ 9 * (both pairsObs).length ≤ 10 * weaker pairsObs

instance : Refutation cA3 := .ofDenial fun {h} => by
  rw [h.pairs]; decide

def cSteeper : Claim where
  id := "Neuroscience.arousal-steeper"
  text := "What holds: with the eyes open the aperiodic spectrum is steeper, not flatter, in 19 of the 30 subjects; \
    the alpha peak is found in both runs in 18, weaker with the eyes open in 16 of them and broader in 11."
  statement := ∀ [Recorded], (pairsObs.filter fun p => p.chiClosed < p.chiOpen).length = 19 ∧
    (both pairsObs).length = 18 ∧ weaker pairsObs = 16 ∧ broader pairsObs = 11

instance : Witness cSteeper := .of fun {h} => by
  rw [h.pairs]; decide

def claims : List Claim := [cA1, cA2, cA3, cSteeper]

end TTLib.Books.Neuroscience.ArousalJudge
