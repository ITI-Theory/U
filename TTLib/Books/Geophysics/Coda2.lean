/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Geophysics: chapter C2's record (ISS-176), written by books/T-Theory/geophysics/c2_cwi.py on 2026-12-12

dv/v at CH.WGT (HHZ/HHN/HHE, 1-5 Hz, nights 00:00-04:00 UTC, 5-day stacks, stretching of the 4-20 s coda) against
MeteoSwiss daily rain at Glarus, 2021-2023. Registered before the waveforms were fetched (ISSUES.md, ISS-176, commit
ed653d7d); judged in `C2Judge`. AIC with n/5 effective days; dv/v in parts per million. Generated: do not edit.
-/

namespace TTLib.Books.Geophysics.Coda2

def days : ℕ := 1095
def kept : ℕ := 1020
def aicM0 : ℚ := (-272226 / 100 : ℚ)
def aicM1 : ℚ := (-272513 / 100 : ℚ)
def aicM2 : ℚ := (-272119 / 100 : ℚ)
def tau : ℕ := 134
/-- M1's rain coefficient, dv/v per mm, parts per billion. -/
def aRain : ℚ := (-3144883 / 1000 : ℚ)
/-- Out of sample, 2023's 326 kept days: RMS errors, parts per million. -/
def rmsM0 : ℚ := (1113874 / 1000 : ℚ)
def rmsM1 : ℚ := (1136507 / 1000 : ℚ)
/-- The spread of dv/v over the kept days, parts per million. -/
def spread : ℚ := (1263239 / 1000 : ℚ)

end TTLib.Books.Geophysics.Coda2
