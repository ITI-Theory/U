/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.NormNum
import TTLib.Core.Claims
import TTLib.Books.Geophysics.Coda

/-!
# Geophysics: the crust's memory, judged (ISS-176, chapter C)

Registered before any waveform was fetched (ISSUES.md, ISS-176, commit 4bd53660); the record `Coda` is written by
books/T-Theory/geophysics/c_cwi.py; the kernel's shape is proved in `CKernel`.

C1: at least 70% of the days kept. C2: rain with an exponential memory beats no rain by 10 in AIC, with rain lowering
the speed. C3: it beats rain the same day by 10, with a memory of at least 2 days. C4: fitted on 2021-2022, it predicts
2023 with a smaller RMS error than no rain.
-/

namespace TTLib.Books.Geophysics.CJudge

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
  kept : keptObs = Coda.kept
  days : daysObs = Coda.days
  m0 : aic0 = Coda.aicM0
  m1 : aic1 = Coda.aicM1
  m2 : aic2 = Coda.aicM2
  a : aObs = Coda.aRain
  tau : tauObs = Coda.tau
  r0 : rms0 = Coda.rmsM0
  r1 : rms1 = Coda.rmsM1
  spread : spreadObs = Coda.spread

def cC1 : Claim where
  id := "Geophysics.c1-measured"
  text := "Registered C1: the single-station measurement works, at least 70% of the days kept (stretching correlation \
    at least 0.5 in all three component pairs)."
  statement := ∀ [Recorded], 7 * daysObs ≤ 10 * keptObs
  denial := ∀ [Recorded], ¬ 7 * daysObs ≤ 10 * keptObs

instance : Refutation cC1 := .ofDenial fun {h} => by
  rw [h.days, h.kept]; norm_num [Coda.days, Coda.kept]

def cC2 : Claim where
  id := "Geophysics.c2-rain"
  text := "Registered C2: rain with an exponential memory explains dv/v beyond the seasons (AIC better by at least 10 \
    than no rain), and rain lowers the speed."
  statement := ∀ [Recorded], 10 ≤ aic0 - aic1 ∧ aObs < 0
  denial := ∀ [Recorded], ¬ (10 ≤ aic0 - aic1 ∧ aObs < 0)

instance : Refutation cC2 := .ofDenial fun {h} => by
  rw [h.m0, h.m1, h.a]; norm_num [Coda.aicM0, Coda.aicM1, Coda.aRain]

def cC3 : Claim where
  id := "Geophysics.c3-memory"
  text := "Registered C3: the memory matters, rain with memory beats rain the same day by at least 10 in AIC, with a \
    memory of at least 2 days."
  statement := ∀ [Recorded], 10 ≤ aic2 - aic1 ∧ 2 ≤ tauObs
  denial := ∀ [Recorded], ¬ (10 ≤ aic2 - aic1 ∧ 2 ≤ tauObs)

instance : Refutation cC3 := .ofDenial fun {h} => by
  rw [h.m2, h.m1, h.tau]; norm_num [Coda.aicM2, Coda.aicM1, Coda.tau]

def cC4 : Claim where
  id := "Geophysics.c4-forecast"
  text := "Registered C4: fitted on 2021-2022, rain with memory predicts 2023's dv/v with a smaller RMS error than no \
    rain (it does, by 0.06%: no information)."
  statement := ∀ [Recorded], rms1 < rms0

instance : Witness cC4 := .of fun {h} => by
  rw [h.r1, h.r0]; norm_num [Coda.rmsM1, Coda.rmsM0]

def cBand : Claim where
  id := "Geophysics.c-band"
  text := "What holds: at 0.1-0.4 Hz one station's daily cross-component stacks do not measure dv/v: under a fifth of \
    the days pass the registered correlation, and dv/v scatters by more than 0.4%, about ten times a hydrological \
    signal; the C4 gain is under 0.1% of the error. The test says the band, not the crust."
  statement := ∀ [Recorded], 5 * keptObs < daysObs ∧ 4000 < spreadObs ∧ 1000 * (rms0 - rms1) < rms0

instance : Witness cBand := .of fun {h} => by
  rw [h.kept, h.days, h.spread, h.r0, h.r1]
  refine ⟨by norm_num [Coda.kept, Coda.days], by norm_num [Coda.spread], by norm_num [Coda.rmsM0, Coda.rmsM1]⟩

def claims : List Claim := [cC1, cC2, cC3, cC4, cBand]

end TTLib.Books.Geophysics.CJudge
