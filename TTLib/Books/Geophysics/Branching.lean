/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib

/-! Chapter G's record: the Swiss catalogue at M ≥ 1.6, each unit's events, clustered events and b, and the
    permutation p-values; written by books/T-Theory/geophysics/g_branching.py; do not edit. Judged in
    `GapJudge.lean`, which recomputes Spearman's rho from the units. -/

namespace TTLib.Books.Geophysics.Branching

/-- A unit (a cell or a year): its events, those clustered, its b, and its ranks among its kind by b and by the
    gap 1 - clustered / events (checked against the values in `GapJudge`). -/
structure Group where
  name : String
  events : ℕ
  clustered : ℕ
  b : ℚ
  rb : ℕ
  rg : ℕ
  deriving Inhabited

/-- The events at M ≥ 1.6, those clustered, and the threshold log₁₀ η₀ the mixture gave. -/
def events : ℕ := 2660
def clusteredEvents : ℕ := 1205
def threshold : ℚ := (-30706 / 10000 : ℚ)

def cells : List Group := [
  ⟨"c01", 316, 167, (10883 / 10000 : ℚ), 10, 5⟩,
  ⟨"c02", 174, 78, (9996 / 10000 : ℚ), 7, 6⟩,
  ⟨"c11", 160, 93, (10013 / 10000 : ℚ), 8, 4⟩,
  ⟨"c12", 329, 204, (9186 / 10000 : ℚ), 4, 3⟩,
  ⟨"c13", 101, 31, (10659 / 10000 : ℚ), 9, 10⟩,
  ⟨"c15", 125, 27, (11514 / 10000 : ℚ), 12, 12⟩,
  ⟨"c16", 108, 45, (11440 / 10000 : ℚ), 11, 7⟩,
  ⟨"c21", 125, 49, (9651 / 10000 : ℚ), 5, 9⟩,
  ⟨"c24", 234, 161, (9886 / 10000 : ℚ), 6, 1⟩,
  ⟨"c25", 111, 45, (8219 / 10000 : ℚ), 3, 8⟩,
  ⟨"c31", 88, 55, (7553 / 10000 : ℚ), 1, 2⟩,
  ⟨"c32", 95, 25, (7957 / 10000 : ℚ), 2, 11⟩]

/-- The one-sided permutation p for the cells (10,000 permutations, seed fixed). -/
def cellP : ℚ := (1869 / 10000 : ℚ)

def years : List Group := [
  ⟨"y2010", 98, 16, (8704 / 10000 : ℚ), 3, 15⟩,
  ⟨"y2011", 134, 43, (11043 / 10000 : ℚ), 15, 12⟩,
  ⟨"y2012", 100, 20, (8756 / 10000 : ℚ), 4, 14⟩,
  ⟨"y2013", 130, 33, (9751 / 10000 : ℚ), 11, 13⟩,
  ⟨"y2014", 143, 60, (9167 / 10000 : ℚ), 6, 8⟩,
  ⟨"y2015", 122, 42, (9616 / 10000 : ℚ), 10, 11⟩,
  ⟨"y2016", 164, 81, (8140 / 10000 : ℚ), 2, 5⟩,
  ⟨"y2017", 187, 107, (10637 / 10000 : ℚ), 13, 3⟩,
  ⟨"y2018", 158, 61, (9439 / 10000 : ℚ), 7, 10⟩,
  ⟨"y2019", 227, 137, (8117 / 10000 : ℚ), 1, 1⟩,
  ⟨"y2020", 229, 138, (9021 / 10000 : ℚ), 5, 2⟩,
  ⟨"y2021", 244, 112, (10661 / 10000 : ℚ), 14, 7⟩,
  ⟨"y2022", 182, 72, (9592 / 10000 : ℚ), 8, 9⟩,
  ⟨"y2023", 217, 106, (9832 / 10000 : ℚ), 12, 6⟩,
  ⟨"y2024", 325, 177, (9598 / 10000 : ℚ), 9, 4⟩]

/-- The one-sided permutation p for the years (10,000 permutations, seed fixed). -/
def yearP : ℚ := (3415 / 10000 : ℚ)

end TTLib.Books.Geophysics.Branching
