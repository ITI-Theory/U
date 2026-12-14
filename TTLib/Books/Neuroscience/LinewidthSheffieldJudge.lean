/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.LinewidthJudge
import TTLib.Books.Neuroscience.LinewidthSheffield

/-!
# Neuroscience: the alpha line replicated on the Sheffield EEG, judged (ISS-176)

Registered in commit f9af052b before any peak was computed; the record `LinewidthSheffield` is written by
books/T-Theory/neuroscience/linewidth_replicate.py (in microvolts: a first run in volts left every fit at its start, a
units fault corrected before any verdict). LinewidthJudge's functions, the same criteria as E1-E3.
-/

namespace TTLib.Books.Neuroscience.LinewidthSheffieldJudge

open TTLib Linewidth LinewidthJudge

opaque subjectsObs : List Linewidth.Subject

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  subjects : subjectsObs = LinewidthSheffield.subjects

def cR1 : Claim where
  id := "Neuroscience.r1-lorentz-replicated"
  text := "Registered R1 (E1 replicated): on independent data the alpha line is a damped oscillator's, the Lorentzian \
    fitting better in at least two thirds of the recordings."
  statement := ∀ [Recorded], 2 * (kept subjectsObs).length ≤ 3 * lorentzWins subjectsObs
  denial := ∀ [Recorded], ¬ 2 * (kept subjectsObs).length ≤ 3 * lorentzWins subjectsObs

set_option maxRecDepth 20000 in
instance : Refutation cR1 := .ofDenial fun {h} => by rw [h.subjects]; decide

def cR2 : Claim where
  id := "Neuroscience.r2-tau-second-replicated"
  text := "Registered R2 (the paper's claim again): the median memory timescale from the linewidth is at least 1 s."
  statement := ∀ [Recorded], 1000 ≤ median ((kept subjectsObs).map (·.tau))
  denial := ∀ [Recorded], ¬ 1000 ≤ median ((kept subjectsObs).map (·.tau))

set_option maxRecDepth 20000 in
instance : Refutation cR2 := .ofDenial fun {h} => by rw [h.subjects]; decide

def cR3 : Claim where
  id := "Neuroscience.r3-alpha-band-replicated"
  text := "Registered R3: the median peak lies in the alpha band, 8 to 13 Hz."
  statement := ∀ [Recorded], 8000 ≤ median ((kept subjectsObs).map (·.peak)) ∧
    median ((kept subjectsObs).map (·.peak)) ≤ 13000

set_option maxRecDepth 20000 in
instance : Witness cR3 := .of fun {h} => by rw [h.subjects]; decide

end TTLib.Books.Neuroscience.LinewidthSheffieldJudge
