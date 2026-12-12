/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Geophysics: chapter W's record (ISS-176), written by books/T-Theory/geophysics/w_hv.py on 2026-12-12

H/V spectral ratios from ambient noise (5-7 March 2024, 08:00-12:00 UTC) at three valley-floor stations of the Linth
and Seez valleys and one rock station: each station's peak in 0.5-10 Hz, its frequency f0 (Hz) and amplitude A0, and
the 60 s windows kept. Registered before any waveform was fetched (ISSUES.md, ISS-176, commit c2fab7a5); judged in
`WJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Geophysics.Basins

/-- A station's H/V peak. -/
structure Site where
  code : String
  place : String
  rock : Bool
  f0 : ℚ
  a0 : ℚ
  windows : ℕ
  deriving Repr

def sites : List Site := [
  ⟨"SLTM2", "Linthal", false, (9634 / 1000 : ℚ), (1525 / 1000 : ℚ), 650⟩,
  ⟨"SGLK", "Glarus", false, (2432 / 1000 : ℚ), (3005 / 1000 : ℚ), 718⟩,
  ⟨"SWAS", "Walenstadt", false, (557 / 1000 : ℚ), (4901 / 1000 : ℚ), 697⟩,
  ⟨"LLS", "Linth-Limmern", true, (7695 / 1000 : ℚ), (1139 / 1000 : ℚ), 699⟩]

end TTLib.Books.Geophysics.Basins
