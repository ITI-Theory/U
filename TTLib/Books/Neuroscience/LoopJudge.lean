/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.Loop

/-!
# Neuroscience: the alpha line as the cortex-thalamus loop's pole, judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit 9cb2ca46); the record `Loop` is written by
books/T-Theory/neuroscience/eeg_corticothalamic.py: Robinson's corticothalamic model (Rowe, Robinson and Rennie 2004)
fitted to the alpha chapter's 30 eyes-closed EEG spectra, and the alpha pole of its uniform mode.

N1 (the propagator describes the spectrum): R^2 of log power at least 0.9 in at least 20 of 30. N2 (the book's memory
is the loop's damping): among subjects whose pole lies within 2 Hz of the measured peak, its decay time within a factor
1.5 of the measured tau_m in at least two thirds. N3, a check: the loop delay t0 within 60-100 ms in at least 20 of 30.
-/

namespace TTLib.Books.Neuroscience.LoopJudge

open TTLib Loop

opaque fitsObs : List Fit

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  fits : fitsObs = Loop.fits

/-- The record's order: subjects 1 to 30. -/
theorem order : Loop.fits.map (·.id) = (List.range 30).map (· + 1) := rfl

def near (l : List Fit) : List Fit := l.filter (·.near)
/-- The pole's decay time within a factor 1.5 of the measured memory. -/
def agrees (f : Fit) : Bool := 2 * f.tauM ≤ 3 * f.tauPole && 2 * f.tauPole ≤ 3 * f.tauM

def cN1 : Claim where
  id := "Neuroscience.n1-loop-fits-spectrum"
  text := "Registered N1: Robinson's corticothalamic model, a propagator of the cortex-thalamus loop, describes the \
    resting EEG spectrum (R^2 of log power at least 0.9) in at least 20 of 30 subjects. It does in 24."
  statement := ∀ [Recorded], 20 ≤ (fitsObs.filter (900 ≤ ·.r2)).length
  denial := ∀ [Recorded], ¬ 20 ≤ (fitsObs.filter (900 ≤ ·.r2)).length

instance : Witness cN1 := .of fun {h} => by
  rw [h.fits]; decide

def cN2 : Claim where
  id := "Neuroscience.n2-memory-is-loop-damping"
  text := "Registered N2: the memory the book reads from the alpha line's width is the loop's damping: the decay time \
    of the fitted model's alpha pole lies within a factor 1.5 of it in at least two thirds of the subjects whose pole \
    is near the peak. It does in 6 of 28; the pole decays faster than the line implies in 22."
  statement := ∀ [Recorded], 2 * (near fitsObs).length ≤ 3 * ((near fitsObs).filter agrees).length
  denial := ∀ [Recorded], ¬ 2 * (near fitsObs).length ≤ 3 * ((near fitsObs).filter agrees).length

instance : Refutation cN2 := .ofDenial fun {h} => by
  rw [h.fits]; decide

def cN3 : Claim where
  id := "Neuroscience.n3-loop-delay-physiological"
  text := "Registered N3, a check: the fitted cortex-thalamus loop delay lies in the physiological 60 to 100 ms in at \
    least 20 of 30 subjects. It does in 29."
  statement := ∀ [Recorded], 20 ≤ (fitsObs.filter fun f => 60000 ≤ f.t0 && f.t0 ≤ 100000).length
  denial := ∀ [Recorded], ¬ 20 ≤ (fitsObs.filter fun f => 60000 ≤ f.t0 && f.t0 ≤ 100000).length

instance : Witness cN3 := .of fun {h} => by
  rw [h.fits]; decide

def cWhatHolds : Claim where
  id := "Neuroscience.loop-what-holds"
  text := "What holds: the loop model fits 24 of 30 spectra with a physiological delay in 29, its alpha pole lies \
    within 2 Hz of the measured peak in 28, and in 22 of those the pole decays faster than the measured line implies: \
    the model reproduces the line without the line's width being its pole's damping."
  statement := ∀ [Recorded], (fitsObs.filter (900 ≤ ·.r2)).length = 24 ∧
    (fitsObs.filter fun f => 60000 ≤ f.t0 && f.t0 ≤ 100000).length = 29 ∧ (near fitsObs).length = 28 ∧
    ((near fitsObs).filter fun f => f.tauPole < f.tauM).length = 22 ∧ ((near fitsObs).filter agrees).length = 6

instance : Witness cWhatHolds := .of fun {h} => by
  rw [h.fits]; decide

def claims : List Claim := [cN1, cN2, cN3, cWhatHolds]

end TTLib.Books.Neuroscience.LoopJudge
