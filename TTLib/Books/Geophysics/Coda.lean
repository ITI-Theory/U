/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Geophysics: chapter C's record (ISS-176), written by books/T-Theory/geophysics/c_cwi.py on 2026-12-12

dv/v at CH.WGT (LHZ/LHN/LHE, 0.1-0.4 Hz, single-station cross-components, stretching of the 10-60 s coda) against
MeteoSwiss daily rain at Glarus (GLA), 2021-2023. Registered before any waveform was fetched (ISSUES.md, ISS-176,
commit 4bd53660); judged in `CJudge`. AIC values and RMS errors scaled as stated; dv/v in parts per million. Not in the
registration, stated: month-long fetches cut into UTC days; the rain convolution begun on 2020-01-01 (0 of its
days had no rain value and count as dry). Generated: do not edit.
-/

namespace TTLib.Books.Geophysics.Coda

/-- Days in 2021-2023, and the days kept (best stretching correlation at least 0.5 in all three pairs). -/
def days : ℕ := 1095
def kept : ℕ := 172

/-- AIC of the three models on the kept days: M0 no rain, M1 rain with an exponential memory, M2 rain the same day. -/
def aicM0 : ℚ := (-187354 / 100 : ℚ)
def aicM1 : ℚ := (-187093 / 100 : ℚ)
def aicM2 : ℚ := (-187154 / 100 : ℚ)

/-- M1's memory time (days, the grid's best) and its rain coefficient, dv/v per mm in parts per billion. -/
def tau : ℕ := 4
def aRain : ℚ := (-21697390 / 1000 : ℚ)

/-- Out of sample (fitted 2021-2022, predicting 2023's 48 kept days): RMS errors, dv/v in parts per million. -/
def rmsM0 : ℚ := (3811958 / 1000 : ℚ)
def rmsM1 : ℚ := (3809590 / 1000 : ℚ)

/-- The spread of dv/v over the kept days, parts per million. -/
def spread : ℚ := (4404128 / 1000 : ℚ)

end TTLib.Books.Geophysics.Coda
