/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib

/-! The synthetic test, summarised: written by books/T-Theory/geophysics/ofc_kramers.py; do not edit.
    Judged in `Data.lean`. -/

namespace TTLib.Books.Geophysics.Synthetic

/-- A run: its noise T, its coupling α, its events, how many distinct event sizes, the largest, the events of size at
    least 10 and the maximum-likelihood exponent β of their sizes (0 where there is no tail). -/
structure Run where
  name : String
  noise : ℚ
  alpha : ℚ
  events : ℕ
  distinct : ℕ
  largest : ℕ
  beta : ℚ
  tail : ℕ
  deriving Inhabited

def d1_single_patch : Run := ⟨"d1-single-patch", (500 / 10000 : ℚ), (0 / 10000 : ℚ), 2000, 1, 1, (0 : ℚ), 0⟩

def d2_ofc : Run := ⟨"d2-ofc", (0 / 10000 : ℚ), (2000 / 10000 : ℚ), 40000, 191, 238, (11141 / 10000 : ℚ), 3870⟩

def d2_ofc_a015 : Run := ⟨"d2-ofc-a015", (0 / 10000 : ℚ), (1500 / 10000 : ℚ), 40000, 119, 178, (13735 / 10000 : ℚ), 1399⟩

def d2_ofc_a024 : Run := ⟨"d2-ofc-a024", (0 / 10000 : ℚ), (2400 / 10000 : ℚ), 40000, 267, 396, (8726 / 10000 : ℚ), 14615⟩

def d3_escape_low : Run := ⟨"d3-escape-low", (200 / 10000 : ℚ), (2000 / 10000 : ℚ), 40000, 209, 311, (11470 / 10000 : ℚ), 4522⟩

def d3_escape_high : Run := ⟨"d3-escape-high", (800 / 10000 : ℚ), (2000 / 10000 : ℚ), 40000, 184, 285, (11577 / 10000 : ℚ), 4537⟩

def runs : List Run := [d1_single_patch, d2_ofc, d2_ofc_a015, d2_ofc_a024, d3_escape_low, d3_escape_high]

end TTLib.Books.Geophysics.Synthetic
