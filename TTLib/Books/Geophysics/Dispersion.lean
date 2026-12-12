/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Geophysics: chapter E's record (ISS-176), written by books/T-Theory/geophysics/e_dispersion.py on 2026-12-12

Chapter N's noise correlation between CH.MUTEZ and CH.PANIX (January 2023) in two bands: N's, 0.1-0.2 Hz (5-10 s),
and E's, 0.05-0.1 Hz (10-20 s): each band's causal arrival (lag in seconds, inside the 2.0-4.0 km/s window) and its
SNR. The distance is N's. Registered before it was computed (ISSUES.md, ISS-176, commit c9f06b24); judged in `EJudge`.
Generated: do not edit.
-/

namespace TTLib.Books.Geophysics.Dispersion

/-- A band's causal arrival. -/
structure Band where
  name : String
  fmin : ℚ
  fmax : ℚ
  days : ℕ
  lag : ℕ
  snr : ℚ
  deriving Repr

/-- The station distance, km (chapter N's). -/
def distance : ℚ := (134011 / 1000 : ℚ)

def bands : List Band := [
  ⟨"short", (10 / 100 : ℚ), (20 / 100 : ℚ), 31, 49, (5488 / 100 : ℚ)⟩,
  ⟨"long", (5 / 100 : ℚ), (10 / 100 : ℚ), 31, 47, (10457 / 100 : ℚ)⟩]

end TTLib.Books.Geophysics.Dispersion
