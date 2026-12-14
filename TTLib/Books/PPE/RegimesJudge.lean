/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.PPE.Regimes

/-!
# PPE: regimes as basins, judged (ISS-176, R1-R3)

Registered in commit b6875f9c before the data were downloaded; the record `Regimes` is written by
books/T-Theory/ppe/regimes.py, blind. Index x1000; thirds: low 3v < 1000, middle, high 3v >= 2000; moved |Δ| >= 150.
Shares compared by cross-multiplication; Spearman on average ranks, rho > c iff cov > 0 and cov^2 > c^2 var var.
-/

namespace TTLib.Books.PPE.RegimesJudge

open TTLib

abbrev Row := String × Nat × Nat

opaque countriesObs : List Row

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  countries : countriesObs = Regimes.countries

def third (v : Nat) : Nat := if 3 * v < 1000 then 0 else if 3 * v < 2000 then 1 else 2
def moved (r : Row) : Bool := decide (r.2.1 + 150 ≤ r.2.2 ∨ r.2.2 + 150 ≤ r.2.1)

/-- Countries in a third in 2024. -/
def in2024 (d : List Row) (t : Nat) : Nat := (d.filter fun r => third r.2.2 == t).length
/-- (moved, all) among countries in a third in 2004. -/
def movers (d : List Row) (t : Nat) : Nat × Nat :=
  let g := d.filter fun r => third r.2.1 == t
  ((g.filter moved).length, g.length)

def r1 (d : List Row) : Bool := decide (in2024 d 1 < in2024 d 0 ∧ in2024 d 1 < in2024 d 2)
def r2 (d : List Row) : Bool :=
  let (mm, mn) := movers d 1; let (lm, ln) := movers d 0; let (hm, hn) := movers d 2
  decide (lm * mn < mm * ln ∧ hm * mn < mm * hn)

def rank (xs : List Nat) (x : Nat) : ℚ :=
  ((xs.filter (· < x)).length : ℚ) + (((xs.filter (· == x)).length : ℚ) + 1) / 2

def moments (d : List Row) : ℚ × ℚ × ℚ :=
  let a := d.map (·.2.1); let b := d.map (·.2.2)
  let ra := a.map (rank a); let rb := b.map (rank b)
  let ma := ra.sum / ra.length; let mb := rb.sum / rb.length
  (((ra.zip rb).map fun (x, y) => (x - ma) * (y - mb)).sum,
   (ra.map fun x => (x - ma) * (x - ma)).sum, (rb.map fun y => (y - mb) * (y - mb)).sum)

def r3 (d : List Row) : Bool := let (cv, va, vb) := moments d; decide (0 < cv ∧ 64 / 100 * va * vb < cv * cv)

def cR1 : Claim where
  id := "PPE.r1-two-basins"
  text := "Registered R1: in 2024 the middle third of V-Dem's electoral democracy index holds fewer countries than \
    the low third and fewer than the high third."
  statement := ∀ [Recorded], r1 countriesObs = true

instance : Witness cR1 := .of fun {h} => by rw [h.countries]; decide +kernel

def cR2 : Claim where
  id := "PPE.r2-ridge-unstable"
  text := "Registered R2: countries in the middle third in 2004 moved by 0.15 or more by 2024 more often than \
    countries in the low third, and than countries in the high third."
  statement := ∀ [Recorded], r2 countriesObs = true

instance : Witness cR2 := .of fun {h} => by rw [h.countries]; decide +kernel

def cR3 : Claim where
  id := "PPE.r3-persistence"
  text := "Registered R3 (a check): the index in 2004 and in 2024 are rank-correlated above 0.8."
  statement := ∀ [Recorded], r3 countriesObs = true

instance : Witness cR3 := .of fun {h} => by rw [h.countries]; decide +kernel

def claims : List Claim := [cR1, cR2, cR3]

end TTLib.Books.PPE.RegimesJudge
