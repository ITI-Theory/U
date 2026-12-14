/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.PPE.Poverty

/-!
# PPE: poverty as a basin, judged (ISS-176, M1-M3)

Registered in commit 8e8dcf8d before the data were downloaded; the record `Poverty` is written by
books/T-Theory/ppe/poverty.py, blind. Spearman correlations on average ranks, decided in rationals:
rho > c iff cov > 0 and cov^2 > c^2 var var.
-/

namespace TTLib.Books.PPE.PovertyJudge

open TTLib

abbrev Row := String × Nat × Nat

opaque haObs : List Row
opaque hvObs : List Row
opaque hiObs : List Row

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  ha : haObs = Poverty.ha
  hv : hvObs = Poverty.hv
  hi : hiObs = Poverty.hi

def rank (xs : List Nat) (x : Nat) : ℚ :=
  ((xs.filter (· < x)).length : ℚ) + (((xs.filter (· == x)).length : ℚ) + 1) / 2

/-- (covariance, variance, variance) of the average ranks of a table's two columns. -/
def moments (d : List Row) : ℚ × ℚ × ℚ :=
  let a := d.map (·.2.1); let b := d.map (·.2.2)
  let ra := a.map (rank a); let rb := b.map (rank b)
  let ma := ra.sum / ra.length; let mb := rb.sum / rb.length
  (((ra.zip rb).map fun (x, y) => (x - ma) * (y - mb)).sum,
   (ra.map fun x => (x - ma) * (x - ma)).sum, (rb.map fun y => (y - mb) * (y - mb)).sum)

def above (m : ℚ × ℚ × ℚ) (c : ℚ) : Bool := let (cv, va, vb) := m; decide (0 < cv ∧ c * c * va * vb < cv * cv)
def sign (m : ℚ × ℚ × ℚ) : ℚ := m.1

def m1 (d : List Row) : Bool := above (moments d) (8 / 10)
def low (d : List Row) : List Row := d.filter (·.2.1 < 2000)
def high (d : List Row) : List Row := d.filter (5000 < ·.2.1)
def m2 (d : List Row) : Bool := decide (0 < sign (moments (low d)) ∧ sign (moments (high d)) < 0)
def m3 (d : List Row) : Bool := above (moments d) (7 / 10)

def cM1 : Claim where
  id := "PPE.m1-wider-deeper"
  text := "Registered M1 (a check): across the 109 countries of the 2025 global MPI, the headcount H and the \
    intensity A are rank-correlated above 0.8: where poverty's basin is wider it is deeper."
  statement := ∀ [Recorded], m1 haObs = true

instance : Witness cM1 := .of fun {h} => by rw [h.ha]; decide +kernel

def cM2 : Claim where
  id := "PPE.m2-rim-ridge"
  text := "Registered M2: the share vulnerable to poverty rises with H among countries with H below 20% and falls \
    with H among countries with H above 50%."
  statement := ∀ [Recorded], m2 hvObs = true

instance : Witness cM2 := .of fun {h} => by rw [h.hv]; decide +kernel

def cM3 : Claim where
  id := "PPE.m3-income-agrees"
  text := "Registered M3: the MPI headcount and the share below PPP $3.00 a day are rank-correlated above 0.7."
  statement := ∀ [Recorded], m3 hiObs = true

instance : Witness cM3 := .of fun {h} => by rw [h.hi]; decide +kernel

def claims : List Claim := [cM1, cM2, cM3]

end TTLib.Books.PPE.PovertyJudge
