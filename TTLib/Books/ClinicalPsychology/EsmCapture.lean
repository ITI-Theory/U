/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Clinical Psychology: state capture in one person's daily life, the record (ISS-176), written by
books/T-Theory/clinical-psychology/esm_capture.py on 2026-12-14

Kossakowski et al. 2017 (CC BY 4.0), the item "I feel down", 1474 momentary assessments: the raw item's bimodality
coefficient; the detrended series' lag-1 autocorrelation, its mean run length above the median, and the 95th
percentile of that statistic in 1,000 matched AR(1) surrogates (all thousandths). Registered in commit cd97c11c;
judged in `EsmCaptureJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ClinicalPsychology.EsmCapture

def beeps : Nat := 1474
def bc : Int := 314
def lag1 : Int := 436
def meanRun : Int := 2199
def surrogate95 : Int := 2972
/-- WC3 (registered in commit 20dd31c6): the discrete surrogates' 95th percentile. -/
def surrogate95d : Int := 2212
/-- WC4 (registered in commit 3a039fcd): the negative-affect composite's beeps, mean run and discrete surrogates' 95th. -/
def composite : Nat × Int × Int := (1473, 2401, 2627)

end TTLib.Books.ClinicalPsychology.EsmCapture
