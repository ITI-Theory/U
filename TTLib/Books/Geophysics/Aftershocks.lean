/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Geophysics: chapter K's record (ISS-176), written by books/T-Theory/geophysics/k_aftershocks.py on 2026-12-12

The Swiss catalogue (SED, 2010-2024) at M ≥ 1.6: the mainshocks (ML ≥ 3.5, none within 10 km and
30 days after a larger event), their aftershocks (0.01 to 100 days, within 10 km), the stacked
Omori-Utsu fit and its bootstrap interval for p; the temporal ETAS fit and its branching ratio n. Registered before it
was computed (ISSUES.md, ISS-176, commit af07e746); judged in `KJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Geophysics.Aftershocks

/-- A mainshock: its date, magnitude and number of aftershocks. -/
structure Mainshock where
  date : String
  mag : ℚ
  aftershocks : ℕ
  deriving Repr

def events : ℕ := 2660

def mainshocks : List Mainshock := [
  ⟨"2010-05-11", (35 / 10 : ℚ), 1⟩,
  ⟨"2012-01-02", (35 / 10 : ℚ), 1⟩,
  ⟨"2012-02-11", (42 / 10 : ℚ), 1⟩,
  ⟨"2012-10-24", (36 / 10 : ℚ), 0⟩,
  ⟨"2013-12-11", (41 / 10 : ℚ), 12⟩,
  ⟨"2016-01-31", (35 / 10 : ℚ), 3⟩,
  ⟨"2016-10-07", (38 / 10 : ℚ), 2⟩,
  ⟨"2016-10-24", (41 / 10 : ℚ), 3⟩,
  ⟨"2017-03-06", (46 / 10 : ℚ), 8⟩,
  ⟨"2017-07-01", (43 / 10 : ℚ), 29⟩,
  ⟨"2018-01-17", (41 / 10 : ℚ), 4⟩,
  ⟨"2018-02-01", (41 / 10 : ℚ), 2⟩,
  ⟨"2019-05-28", (42 / 10 : ℚ), 8⟩,
  ⟨"2019-07-29", (37 / 10 : ℚ), 16⟩,
  ⟨"2020-06-23", (38 / 10 : ℚ), 2⟩,
  ⟨"2020-10-25", (43 / 10 : ℚ), 58⟩,
  ⟨"2020-11-08", (35 / 10 : ℚ), 6⟩,
  ⟨"2021-07-01", (40 / 10 : ℚ), 2⟩,
  ⟨"2021-10-05", (41 / 10 : ℚ), 9⟩,
  ⟨"2021-12-24", (41 / 10 : ℚ), 3⟩,
  ⟨"2022-09-01", (39 / 10 : ℚ), 7⟩,
  ⟨"2022-09-10", (47 / 10 : ℚ), 7⟩,
  ⟨"2022-09-25", (37 / 10 : ℚ), 6⟩,
  ⟨"2023-03-22", (43 / 10 : ℚ), 11⟩,
  ⟨"2023-05-29", (38 / 10 : ℚ), 5⟩,
  ⟨"2023-06-01", (36 / 10 : ℚ), 1⟩,
  ⟨"2024-04-21", (38 / 10 : ℚ), 1⟩,
  ⟨"2024-05-09", (37 / 10 : ℚ), 5⟩,
  ⟨"2024-06-03", (44 / 10 : ℚ), 3⟩,
  ⟨"2024-06-26", (42 / 10 : ℚ), 1⟩,
  ⟨"2024-09-26", (35 / 10 : ℚ), 1⟩]

/-- The stacked Omori-Utsu fit: p and its 95% bootstrap interval (1000 resamples). -/
def pHat : ℚ := (8534 / 10000 : ℚ)
def pLo : ℚ := (6887 / 10000 : ℚ)
def pHi : ℚ := (9899 / 10000 : ℚ)
def cHat : ℚ := (905 / 100000 : ℚ)

/-- The temporal ETAS fit and b (Aki-Utsu at 1.6). -/
def etasMu : ℚ := (14849 / 100000 : ℚ)
def etasK : ℚ := (20030 / 1000000 : ℚ)
def etasAlpha : ℚ := (12030 / 10000 : ℚ)
def etasC : ℚ := (902 / 1000000 : ℚ)
def etasP : ℚ := (8708 / 10000 : ℚ)
def bValue : ℚ := (9431 / 10000 : ℚ)

/-- Is the ETAS branching ratio finite (p > 1 and alpha < beta), and its value (the script's; c^(1-p) is irrational). -/
def nFinite : Bool := false
def nEtas : ℚ := (9990000 / 10000 : ℚ)

end TTLib.Books.Geophysics.Aftershocks
