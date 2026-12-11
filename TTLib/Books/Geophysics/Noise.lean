/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib

/-! Ambient noise between CH.MUTEZ and CH.PANIX, January 2023, summarised: written by
    books/T-Theory/geophysics/noise_ncf.py from the records; do not edit. Judged in `NoiseJudge.lean`. -/

namespace TTLib.Books.Geophysics.Noise

/-- One side of a stacked cross-correlation: the lag (s) and size of its envelope's largest value over lags
    1-200 s, the lag and size of its largest value inside the signal window, and that value over the noise RMS. -/
structure Side where
  peakLag : ℕ
  peak : ℚ
  winLag : ℕ
  winPeak : ℚ
  snr : ℚ
  deriving Inhabited

/-- A stack: its days, the stations' distance (km), and its two sides (causal: MUTEZ to PANIX). -/
structure Stack where
  days : ℕ
  distance : ℚ
  causal : Side
  acausal : Side
  deriving Inhabited

def month : Stack := ⟨31, (1340 / 10 : ℚ), ⟨49, (3224257 / 1000000 : ℚ), 49, (3224257 / 1000000 : ℚ), (5488 / 100 : ℚ)⟩, ⟨32, (177933 / 1000000 : ℚ), 34, (168029 / 1000000 : ℚ), (286 / 100 : ℚ)⟩⟩

def firstFive : Stack := ⟨5, (1340 / 10 : ℚ), ⟨49, (528006 / 1000000 : ℚ), 49, (528006 / 1000000 : ℚ), (4487 / 100 : ℚ)⟩, ⟨63, (42596 / 1000000 : ℚ), 63, (42596 / 1000000 : ℚ), (362 / 100 : ℚ)⟩⟩

end TTLib.Books.Geophysics.Noise
