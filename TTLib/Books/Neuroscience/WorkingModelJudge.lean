/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.SheetRun

/-!
# The working model, step 2: the flat sheet, judged (ISS-180)

Registered before any code was written (ISSUES.md, ISS-180, commit 656918f3); the record `SheetRun` is written by
books/T-Theory/neuroscience/sheet_flat.py. The acceptance tests are `WorkingModel`'s predicates, their thresholds taken
from the records of the Neuroscience book's own tests; here they are applied to the flat sheet's run.
-/

namespace TTLib.Books.Neuroscience.WorkingModelJudge

open TTLib WorkingModel

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  sheet : sheetObs = SheetRun.sheet

theorem stable : SheetRun.stable = true := rfl

def cV1 : Claim where
  id := "WorkingModel.v1-alpha-peak-flat"
  text := "W1 on the flat sheet: with the median of the thirty fits the model's alpha peak, 9.80 Hz, lies within the \
    subjects' range."
  statement := ∀ [Recorded], w1 sheetObs = true
  denial := ∀ [Recorded], ¬ w1 sheetObs = true

instance : Witness cV1 := .of fun {h} => by rw [h.sheet]; decide

def cV2 : Claim where
  id := "WorkingModel.v2-alpha-line-flat"
  text := "W2 on the flat sheet: its alpha line's memory, 111 ms, lies within the subjects' range (89 to 851 ms), near \
    its short end."
  statement := ∀ [Recorded], w2 sheetObs = true
  denial := ∀ [Recorded], ¬ w2 sheetObs = true

instance : Witness cV2 := .of fun {h} => by rw [h.sheet]; decide

def cV3 : Claim where
  id := "WorkingModel.v3-background-flat"
  text := "W3 on the flat sheet: its eyes-closed aperiodic exponent, 0.479, lies within the subjects' range (0.403 to \
    1.849), near its flat end."
  statement := ∀ [Recorded], w3 sheetObs = true
  denial := ∀ [Recorded], ¬ w3 sheetObs = true

set_option maxRecDepth 8000 in
instance : Witness cV3 := .of fun {h} => by rw [h.sheet]; decide

def cV4 : Claim where
  id := "WorkingModel.v4-eyes-open-flat"
  text := "W4 on the flat sheet: the eyes-open setting (corticothalamic gains times 0.7) halves the alpha power at \
    least. It does not: 65% remains."
  statement := ∀ [Recorded], w4 sheetObs = true
  denial := ∀ [Recorded], ¬ w4 sheetObs = true

instance : Refutation cV4 := .ofDenial fun {h} => by rw [h.sheet]; decide

def cV5 : Claim where
  id := "WorkingModel.v5-memory-in-time-flat"
  text := "W5 on the flat sheet: its alpha amplitude's DFA exponent, 0.588, lies within the subjects' range."
  statement := ∀ [Recorded], w5 sheetObs = true
  denial := ∀ [Recorded], ¬ w5 sheetObs = true

instance : Witness cV5 := .of fun {h} => by rw [h.sheet]; decide

def cV8 : Claim where
  id := "WorkingModel.v8-propagator-flat"
  text := "W8: on the flat periodic sheet the simulated spectrum matches the analytic loop spectrum to 0.042 decades \
    RMS over 2-40 Hz (at most 0.05 required)."
  statement := ∀ [Recorded], w8 sheetObs = true
  denial := ∀ [Recorded], ¬ w8 sheetObs = true

instance : Witness cV8 := .of fun {h} => by rw [h.sheet]; decide

def claims : List Claim := [cV1, cV2, cV3, cV4, cV5, cV8]

end TTLib.Books.Neuroscience.WorkingModelJudge
