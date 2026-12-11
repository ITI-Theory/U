/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib

/-! The Swiss Seismological Service's catalogue, summarised (2010 to 2024, local magnitude): written by
books/T-Theory/geophysics/sed_bvalues.py from the data; do not edit. Judged in `Data.lean`. -/

namespace TTLib.Books.Geophysics.Catalogue

/-- A region's summary: its events, its completeness magnitude, the events at or above it and their mean
    magnitude, the maximum-likelihood b and its 95% bootstrap interval (each to four places). -/
structure Region where
  name : String
  events : ℕ
  mc : ℚ
  n : ℕ
  mean : ℚ
  b : ℚ
  lo : ℚ
  hi : ℚ
  deriving Inhabited

def switzerland : Region := ⟨"switzerland", 15444, (10000 / 10000 : ℚ), 7480, (14945 / 10000 : ℚ), (7977 / 10000 : ℚ), (7806 / 10000 : ℚ), (8136 / 10000 : ℚ)⟩

def valais : Region := ⟨"valais", 6019, (10000 / 10000 : ℚ), 2372, (14399 / 10000 : ℚ), (8865 / 10000 : ℚ), (8564 / 10000 : ℚ), (9225 / 10000 : ℚ)⟩

def foreland : Region := ⟨"foreland", 1670, (11000 / 10000 : ℚ), 872, (16205 / 10000 : ℚ), (7612 / 10000 : ℚ), (7141 / 10000 : ℚ), (8052 / 10000 : ℚ)⟩

def glarus : Region := ⟨"glarus", 866, (10000 / 10000 : ℚ), 463, (15194 / 10000 : ℚ), (7627 / 10000 : ℚ), (7081 / 10000 : ℚ), (8249 / 10000 : ℚ)⟩

def regions : List Region := [switzerland, valais, foreland, glarus]

end TTLib.Books.Geophysics.Catalogue
