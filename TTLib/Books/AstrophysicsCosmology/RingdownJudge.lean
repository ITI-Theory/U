/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.AstrophysicsCosmology.Ringdown

/-!
# Shape and rate in a black hole's ringing, judged (Astrophysics and Cosmology, R1-R2)

Registered in commit 47f2cc9f before the table was downloaded; the record `Ringdown` is written by
books/T-Theory/astrophysics-cosmology/ringdown.py from the LVK GWTC-3 tests of general relativity. The quality
factor `Q = π f τ` (`π ≈ 355/113`); its 90% bounds are the products of the frequency's and the damping time's.

Kerr's `Q` at spin `a` is `0.7 + 1.4187 (1 - a)^(-0.4990)` (Berti, Cardoso and Will's fit). The power is not
rational, so it is bracketed: with `s = (1 - a)^(-1/2)`, `(1 - a)^(-0.4990) = s (1 - a)^(0.001)` lies between
`0.998 s` and `s` whenever `1 - a ≥ 0.13` (`0.13^0.001 > 0.998`). An event is judged inside when the whole bracket
lies within its bounds and outside when the whole bracket lies beyond them; `decided` checks every event is one or
the other. `s` is compared through its square, `1 / (1 - a)`, so no root is taken.
-/

namespace TTLib.Books.AstrophysicsCosmology.RingdownJudge

open TTLib

abbrev Event := String × Nat × Nat × Nat × Nat × Nat × Nat × Nat

opaque eventsObs : List Event

class Recorded : Prop where
  events : eventsObs = Ringdown.events

def piQ : ℚ := 355 / 113

def fMed (e : Event) : ℚ := e.2.1
def fLo (e : Event) : ℚ := (e.2.1 : ℚ) - e.2.2.2.1
def fHi (e : Event) : ℚ := (e.2.1 : ℚ) + e.2.2.1
/-- Damping times in seconds (recorded in tenths of a millisecond). -/
def tMed (e : Event) : ℚ := (e.2.2.2.2.1 : ℚ) / 10 ^ 4
def tLo (e : Event) : ℚ := ((e.2.2.2.2.1 : ℚ) - e.2.2.2.2.2.2.1) / 10 ^ 4
def tHi (e : Event) : ℚ := ((e.2.2.2.2.1 : ℚ) + e.2.2.2.2.2.1) / 10 ^ 4

def qMed (e : Event) : ℚ := piQ * fMed e * tMed e
def qLo (e : Event) : ℚ := piQ * fLo e * tLo e
def qHi (e : Event) : ℚ := piQ * fHi e * tHi e

/-- `s² = 1 / (1 - a)`, the spin recorded in hundredths. -/
def sSq (e : Event) : ℚ := 1 / (1 - (e.2.2.2.2.2.2.2 : ℚ) / 100)

/-- `x ≤ s`, by squares. -/
def leS (e : Event) (x : ℚ) : Bool := decide (x ≤ 0 ∨ x ^ 2 ≤ sSq e)
/-- `s ≤ x`, by squares. -/
def sLe (e : Event) (x : ℚ) : Bool := decide (0 ≤ x ∧ sSq e ≤ x ^ 2)

def cK : ℚ := 7 / 10
def bK : ℚ := 14187 / 10000
def lowK : ℚ := 998 / 1000

/-- The whole Kerr bracket `[0.7 + 1.4187·0.998 s, 0.7 + 1.4187 s]` lies within the measured bounds. -/
def inside (e : Event) : Bool := leS e ((qLo e - cK) / (bK * lowK)) && sLe e ((qHi e - cK) / bK)
/-- The whole bracket lies beyond the measured bounds. -/
def outside (e : Event) : Bool :=
  !leS e ((qLo e - cK) / bK) || !sLe e ((qHi e - cK) / (bK * lowK))

def spinOk (e : Event) : Bool := decide (e.2.2.2.2.2.2.2 ≤ 87)
def decided (d : List Event) : Bool := d.all fun e => spinOk e && (inside e || outside e) && !(inside e && outside e)

def r1 (d : List Event) : Bool := decided d && decide (9 * d.length ≤ 10 * (d.filter inside).length)
def r2 (d : List Event) : Bool :=
  let fs := d.map fMed
  decide (∃ x ∈ fs, ∃ y ∈ fs, 2 * y < x) && d.all fun e => decide (2 ≤ qMed e ∧ qMed e ≤ 5)

def four (d : List Event) : Bool :=
  decided d && (d.filter inside).length == 4 && (d.filter outside).map (·.1) == ["GW191109_010717"]

def cR1 : Claim where
  id := "AstrophysicsCosmology.r1-kerr-shape"
  text := "Registered R1: in at least nine of ten of GWTC-3's ringdowns fitted with a free damped sinusoid, Kerr's \
    quality factor at the remnant's spin lies within the measured quality factor's 90% bounds."
  statement := ∀ [Recorded], r1 eventsObs = true
  denial := ∀ [Recorded], ¬ r1 eventsObs = true

instance : Refutation cR1 := .ofDenial fun {h} => by rw [h.events]; decide +kernel

def cR2 : Claim where
  id := "AstrophysicsCosmology.r2-shape-and-rate"
  text := "Registered R2: across the ringdowns the largest median frequency is more than twice the smallest, while \
    every median quality factor lies between 2 and 5."
  statement := ∀ [Recorded], r2 eventsObs = true
  denial := ∀ [Recorded], ¬ r2 eventsObs = true

instance : Refutation cR2 := .ofDenial fun {h} => by rw [h.events]; decide +kernel

def cFour : Claim where
  id := "AstrophysicsCosmology.ringdown-four-of-five"
  text := "Four of the five ringdowns hold Kerr's quality factor within their bounds; the one that excludes it is \
    GW191109_010717."
  statement := ∀ [Recorded], four eventsObs = true

instance : Witness cFour := .of fun {h} => by rw [h.events]; decide +kernel

end TTLib.Books.AstrophysicsCosmology.RingdownJudge
