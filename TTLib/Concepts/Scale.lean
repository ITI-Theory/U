/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Fin
import Lean.Data.Json

/-!
# The scale dial: levels and steps (TTLib concepts)

A level is a position on the dial, σ = 0 (the quantum foam) to σ = 20 (the cosmic web); a step is the interval
between two neighbouring levels, σ to σ + 1, a range of length. Their counts are cardinalities, proved, never
typed: twenty-one levels, twenty steps (the author, 9 Dec: "21 levels, 20 steps is correct"; until then seven
documents wrote "20 levels", the steps counted as levels). The documents cite the counts
(`{{Val levels | form=word}}`), from `TTLib/data/values.json`.
-/

namespace TTLib

/-- A level of the scale dial. -/
abbrev Level := Fin 21

/-- A step between two neighbouring levels. -/
abbrev Step := Fin 20

namespace Step

/-- The level a step starts from. -/
def lower (s : Step) : Level := s.castSucc

/-- The level a step ends at. -/
def upper (s : Step) : Level := s.succ

theorem upper_next (s : Step) : (upper s).val = (lower s).val + 1 := by simp [upper, lower]

end Step

theorem card_levels : Fintype.card Level = 21 := by simp

theorem card_steps : Fintype.card Step = 20 := by simp

/-- One step fewer than levels: the dial is a line, not a ring. -/
theorem steps_between : Fintype.card Step + 1 = Fintype.card Level := by simp

/-! ## Counts for prose -/

/-- English words for 0 to 99 (a count in prose). -/
def words (n : Nat) : String :=
  let ones := #["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten",
    "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
  let tens := #["", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"]
  if n < 20 then ones[n]!
  else if n < 100 then (if n % 10 == 0 then tens[n / 10]! else s!"{tens[n / 10]!}-{ones[n % 10]!}")
  else toString n

def capitalise (s : String) : String := s.capitalize

/-- Each hyphenated part capitalised, for a heading: "Twenty-One". -/
def title (s : String) : String := "-".intercalate ((s.splitOn "-").map String.capitalize)

#guard title "twenty-one" == "Twenty-One"

#guard words 21 == "twenty-one" ∧ words 20 == "twenty" ∧ words 7 == "seven"

/-- The span of the levels' own lengths, as powers of ten in metres: the quantum foam (level 0, the Planck length) at
`10^-35` and the cosmic web (level 20, the Hubble radius) at `10^26` (registry/levels, the universal-21 model). This is
the levels' span; the dial's uniform steps of three decades (`characteristicLength`) reach `10^25` at level 20, and
P21's `log₁₀(k_P c/H₀)` is 60.93, its own quantity. -/
def foamExponent : ℤ := -35
def cosmicWebExponent : ℤ := 26

/-- The documents' "61 orders of magnitude", a difference, never typed. -/
theorem span_decades : cosmicWebExponent - foamExponent = 61 := by decide

/-- A count the documents cite: its id, the number (proved where it is defined), and its meaning. -/
structure Value where
  id : String
  value : Nat
  meaning : String

def values : List Value := [
  ⟨"levels", Fintype.card Level, "the scale dial's levels, σ = 0 (quantum foam) to 20 (cosmic web)"⟩,
  ⟨"steps", Fintype.card Step, "the steps between neighbouring levels"⟩,
  ⟨"decades", (cosmicWebExponent - foamExponent).toNat,
    "the orders of magnitude the levels span, the quantum foam (10^-35 m) to the cosmic web (10^26 m)"⟩]

#guard values.map (·.value) == [21, 20, 61]

open Lean in
def Value.toJson (v : Value) : Json :=
  Json.mkObj [("id", v.id), ("value", v.value), ("word", words v.value),
    ("Word", capitalise (words v.value)), ("Title", title (words v.value)), ("meaning", v.meaning)]

end TTLib
