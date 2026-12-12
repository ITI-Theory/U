/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.NormNum
import TTLib.Core.Claims
import TTLib.Books.Geophysics.Coda2

/-!
# Geophysics: the crust's memory in the right band, judged (ISS-176, chapter C)

Registered before the waveforms were fetched (ISSUES.md, ISS-176, commit ed653d7d); the record `Coda2` is written by
books/T-Theory/geophysics/c2_cwi.py. As chapter C's first test (`CJudge`), but at 1-5 Hz, nights, 5-day stacks, AIC with
n/5 effective days; thresholds unchanged.

C1: at least 70% of the days kept. C2: rain with an exponential memory beats no rain by 10 in AIC, with rain lowering
the speed. C3: it beats rain the same day by 10, with a memory of at least 2 days. C4: fitted on 2021-2022, it predicts
2023 with a smaller RMS error than no rain.
-/

namespace TTLib.Books.Geophysics.C2Judge

open TTLib

opaque keptObs : ℕ
opaque daysObs : ℕ
opaque aic0 : ℚ
opaque aic1 : ℚ
opaque aic2 : ℚ
opaque aObs : ℚ
opaque tauObs : ℕ
opaque rms0 : ℚ
opaque rms1 : ℚ
opaque spreadObs : ℚ

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  kept : keptObs = Coda2.kept
  days : daysObs = Coda2.days
  m0 : aic0 = Coda2.aicM0
  m1 : aic1 = Coda2.aicM1
  m2 : aic2 = Coda2.aicM2
  a : aObs = Coda2.aRain
  tau : tauObs = Coda2.tau
  r0 : rms0 = Coda2.rmsM0
  r1 : rms1 = Coda2.rmsM1
  spread : spreadObs = Coda2.spread

def cC1 : Claim where
  id := "Geophysics.c2-c1-measured"
  text := "Registered C1, at 1-5 Hz: the single-station measurement works, at least 70% of the days kept."
  statement := ∀ [Recorded], 7 * daysObs ≤ 10 * keptObs

instance : Witness cC1 := .of fun {h} => by
  rw [h.days, h.kept]; norm_num [Coda2.days, Coda2.kept]

def cC2 : Claim where
  id := "Geophysics.c2-c2-rain"
  text := "Registered C2, at 1-5 Hz: rain with an exponential memory explains dv/v beyond the seasons (AIC better by \
    at least 10 than no rain), and rain lowers the speed."
  statement := ∀ [Recorded], 10 ≤ aic0 - aic1 ∧ aObs < 0
  denial := ∀ [Recorded], ¬ (10 ≤ aic0 - aic1 ∧ aObs < 0)

instance : Refutation cC2 := .ofDenial fun {h} => by
  rw [h.m0, h.m1, h.a]; norm_num [Coda2.aicM0, Coda2.aicM1, Coda2.aRain]

def cC3 : Claim where
  id := "Geophysics.c2-c3-memory"
  text := "Registered C3, at 1-5 Hz: the memory matters, rain with memory beats rain the same day by at least 10 in \
    AIC, with a memory of at least 2 days."
  statement := ∀ [Recorded], 10 ≤ aic2 - aic1 ∧ 2 ≤ tauObs
  denial := ∀ [Recorded], ¬ (10 ≤ aic2 - aic1 ∧ 2 ≤ tauObs)

instance : Refutation cC3 := .ofDenial fun {h} => by
  rw [h.m2, h.m1, h.tau]; norm_num [Coda2.aicM2, Coda2.aicM1, Coda2.tau]

def cC4 : Claim where
  id := "Geophysics.c2-c4-forecast"
  text := "Registered C4, at 1-5 Hz: fitted on 2021-2022, rain with memory predicts 2023's dv/v with a smaller RMS \
    error than no rain."
  statement := ∀ [Recorded], rms1 < rms0
  denial := ∀ [Recorded], ¬ rms1 < rms0

instance : Refutation cC4 := .ofDenial fun {h} => by
  rw [h.r1, h.r0]; norm_num [Coda2.rmsM1, Coda2.rmsM0]

def cCrust : Claim where
  id := "Geophysics.c2-crust"
  text := "What holds: at 1-5 Hz the measurement works (over 90% of the days kept, dv/v scattering about 0.13%, \
    under a third of the 0.1-0.4 Hz band's), and rain still adds less than 10 in AIC beyond the seasons and predicts 2023 no \
    better than none. The band was not the reason: at CH.WGT the crust shows no rain memory above the seasons."
  statement := ∀ [Recorded], 9 * daysObs ≤ 10 * keptObs ∧ spreadObs < 1300 ∧ aic0 - aic1 < 10 ∧ rms0 ≤ rms1

instance : Witness cCrust := .of fun {h} => by
  rw [h.days, h.kept, h.spread, h.m0, h.m1, h.r0, h.r1]
  refine ⟨by norm_num [Coda2.days, Coda2.kept], by norm_num [Coda2.spread], by norm_num [Coda2.aicM0, Coda2.aicM1],
    by norm_num [Coda2.rmsM0, Coda2.rmsM1]⟩

def claims : List Claim := [cC1, cC2, cC3, cC4, cCrust]

end TTLib.Books.Geophysics.C2Judge
