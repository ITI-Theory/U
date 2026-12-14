/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ClinicalPsychology.EsmCapture

/-!
# Clinical Psychology: state capture in one person's daily life, judged (ISS-176)

Registered in commit cd97c11c before the data were downloaded; the record `EsmCapture` is written by
books/T-Theory/clinical-psychology/esm_capture.py. Values in thousandths.
-/

namespace TTLib.Books.ClinicalPsychology.EsmCaptureJudge

open TTLib EsmCapture

opaque obs : Int × Int × Int
opaque obs95d : Int
opaque comp : Nat × Int × Int

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  values : obs = (EsmCapture.bc, EsmCapture.meanRun, EsmCapture.surrogate95)
  discrete : obs95d = EsmCapture.surrogate95d
  composite : comp = EsmCapture.composite

def cWC1 : Claim where
  id := "ClinicalPsychology.wc1-mood-basins"
  text := "Registered WC1 (the well claim's basins): one person's momentary feeling down, over 239 days, has a bimodal \
    distribution (Sarle's coefficient above 0.555)."
  statement := ∀ [Recorded], 555 < obs.1
  denial := ∀ [Recorded], ¬ 555 < obs.1

instance : Refutation cWC1 := .ofDenial fun {h} => by rw [h.values]; decide

def cWC2 : Claim where
  id := "ClinicalPsychology.wc2-capture-beyond-ar1"
  text := "Registered WC2 (capture beyond linear persistence): with the weekly level removed, its runs above the median \
    are longer than 95% of matched Gaussian AR(1) surrogates'."
  statement := ∀ [Recorded], obs.2.2 < obs.2.1
  denial := ∀ [Recorded], ¬ obs.2.2 < obs.2.1

instance : Refutation cWC2 := .ofDenial fun {h} => by rw [h.values]; decide

def cWC3 : Claim where
  id := "ClinicalPsychology.wc3-capture-discrete"
  text := "Registered WC3 (after WC2's flaw, ties): its runs above the median are longer than 95% of matched AR(1) \
    surrogates rounded to the item's steps and detrended alike."
  statement := ∀ [Recorded], obs95d < obs.2.1
  denial := ∀ [Recorded], ¬ obs95d < obs.2.1

instance : Refutation cWC3 := .ofDenial fun {h} => by rw [h.values, h.discrete]; decide

def cWC4 : Claim where
  id := "ClinicalPsychology.wc4-capture-composite"
  text := "Registered WC4 (the last on this dataset): on the mean of seven negative-affect items, the runs above the \
    median are longer than 95% of matched, rounded, detrended AR(1) surrogates'."
  statement := ∀ [Recorded], comp.2.2 < comp.2.1
  denial := ∀ [Recorded], ¬ comp.2.2 < comp.2.1

instance : Refutation cWC4 := .ofDenial fun {h} => by rw [h.composite]; decide

end TTLib.Books.ClinicalPsychology.EsmCaptureJudge
