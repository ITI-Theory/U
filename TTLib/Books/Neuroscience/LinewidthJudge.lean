/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.Linewidth

/-!
# Neuroscience: the memory timescale from the EEG linewidth, judged (ISS-176)

Registered before any code was written or data downloaded (ISSUES.md, ISS-176, commit 8c4b9cd7); the record
`Linewidth` is written by books/T-Theory/neuroscience/eeg_linewidth.py from PhysioNet's EEGMMIDB (eyes closed, Oz).
The soma-temporal-dynamics paper: the somatic memory timescale is tau_m = 2/gamma, the inverse of the dominant
oscillation's linewidth, and short-term somatic memory lasts seconds to minutes.

E1 (the damped-oscillator reading): the Lorentzian fits better than the Gaussian in at least two thirds of the
subjects kept. E2 (the paper's timescale): the median tau_m is at least 1 s. E3, a check: the median peak frequency
lies in 8-13 Hz. Medians as usual: the middle value, or the mean of the two middle values.
-/

namespace TTLib.Books.Neuroscience.LinewidthJudge

open TTLib Linewidth

opaque subjectsObs : List Subject

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  subjects : subjectsObs = Linewidth.subjects

def kept (l : List Subject) : List Subject := l.filter (·.kept)

/-- Insertion, for a sort the kernel can run (structural recursion; `decide` cannot unfold `mergeSort`). -/
def ins (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: ins x ys

def isort : List Nat → List Nat
  | [] => []
  | x :: xs => ins x (isort xs)

def median (xs : List Nat) : Nat :=
  let s := isort xs
  if s.length % 2 = 1 then s.getD (s.length / 2) 0
  else (s.getD (s.length / 2 - 1) 0 + s.getD (s.length / 2) 0) / 2

def lorentzWins (l : List Subject) : Nat := ((kept l).filter fun s => s.rssL < s.rssG).length

def cE1 : Claim where
  id := "Neuroscience.e1-damped-oscillator"
  text := "Registered E1 (the damped-oscillator reading): the eyes-closed alpha peak is fitted better by a \
    Lorentzian, a damped oscillator's line, than by a Gaussian, in at least two thirds of the subjects kept."
  statement := ∀ [Recorded], 2 * (kept subjectsObs).length ≤ 3 * lorentzWins subjectsObs
  denial := ∀ [Recorded], ¬ 2 * (kept subjectsObs).length ≤ 3 * lorentzWins subjectsObs

instance : Witness cE1 := .of fun {h} => by
  rw [h.subjects]; decide

def cE2 : Claim where
  id := "Neuroscience.e2-memory-seconds"
  text := "Registered E2 (the paper's timescale): the median memory timescale tau_m = 1/(pi FWHM) of the alpha \
    peak is at least 1 s, the paper's 'seconds to minutes'."
  statement := ∀ [Recorded], 1000 ≤ median ((kept subjectsObs).map (·.tau))
  denial := ∀ [Recorded], ¬ 1000 ≤ median ((kept subjectsObs).map (·.tau))

instance : Refutation cE2 := .ofDenial fun {h} => by
  rw [h.subjects]; decide

def cE3 : Claim where
  id := "Neuroscience.e3-alpha-check"
  text := "Registered E3, a check: the median peak frequency lies in the alpha band, 8-13 Hz."
  statement := ∀ [Recorded], 8000 ≤ median ((kept subjectsObs).map (·.peak)) ∧
    median ((kept subjectsObs).map (·.peak)) ≤ 13000
  denial := ∀ [Recorded], ¬ (8000 ≤ median ((kept subjectsObs).map (·.peak)) ∧
    median ((kept subjectsObs).map (·.peak)) ≤ 13000)

instance : Witness cE3 := .of fun {h} => by
  rw [h.subjects]; decide

def cBelowSecond : Claim where
  id := "Neuroscience.linewidth-below-second"
  text := "What holds: every one of the thirty subjects' alpha peaks gives a memory timescale below one second \
    (0.09 to 0.85 s; median about 0.29 s), a tenth of a second to a second, not seconds to minutes."
  statement := ∀ [Recorded], (kept subjectsObs).length = 30 ∧ ∀ s ∈ kept subjectsObs, s.tau < 1000

instance : Witness cBelowSecond := .of fun {h} => by
  rw [h.subjects]; decide

def claims : List Claim := [cE1, cE2, cE3, cBelowSecond]

end TTLib.Books.Neuroscience.LinewidthJudge
