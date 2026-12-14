/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.PPE.ColonialHistory

/-!
# PPE: history as a slow variable, judged (ISS-176, S1-S3)

Registered in commit 36e0e87f before the data were downloaded; the record `ColonialHistory` is written by
books/T-Theory/ppe/colonial_history.py, blind. Spearman correlations on average ranks, decided in rationals:
rho < -c iff cov < 0 and cov^2 > c^2 var var; for S3, |r| >= |a| - 1/10 with A = a^2, R = r^2 iff A <= R, or
L = A - R - 1/100 <= 0, or L^2 <= (4/100) R.
-/

namespace TTLib.Books.PPE.ColonialHistoryJudge

open TTLib ColonialHistory

abbrev Row := String × Nat × Nat × Nat

opaque coloniesObs : List Row

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  colonies : coloniesObs = ColonialHistory.colonies

def rank (xs : List Nat) (x : Nat) : ℚ :=
  ((xs.filter (· < x)).length : ℚ) + (((xs.filter (· == x)).length : ℚ) + 1) / 2

/-- (covariance, variance, variance) of the average ranks of two columns. -/
def moments (a b : List Nat) : ℚ × ℚ × ℚ :=
  let ra := a.map (rank a); let rb := b.map (rank b)
  let ma := ra.sum / ra.length; let mb := rb.sum / rb.length
  (((ra.zip rb).map fun (x, y) => (x - ma) * (y - mb)).sum,
   (ra.map fun x => (x - ma) * (x - ma)).sum, (rb.map fun y => (y - mb) * (y - mb)).sum)

def mort (d : List Row) : List Nat := d.map (·.2.1)
def expr (d : List Row) : List Nat := d.map (·.2.2.1)
def law (d : List Row) : List Nat := d.map (·.2.2.2)

def below (m : ℚ × ℚ × ℚ) (c : ℚ) : Bool := let (cv, va, vb) := m; decide (cv < 0 ∧ c * c * va * vb < cv * cv)
def rho2 (m : ℚ × ℚ × ℚ) : ℚ := let (cv, va, vb) := m; cv * cv / (va * vb)

def s1 (d : List Row) : Bool := below (moments (mort d) (expr d)) (4 / 10)
def s2 (d : List Row) : Bool := below (moments (mort d) (law d)) (4 / 10)
def s3 (d : List Row) : Bool :=
  let A := rho2 (moments (mort d) (expr d)); let R := rho2 (moments (mort d) (law d))
  let L := A - R - 1 / 100
  decide (A ≤ R ∨ L ≤ 0 ∨ L * L ≤ 4 / 100 * R)

def cS1 : Claim where
  id := "PPE.s1-mortality-institutions"
  text := "Registered S1 (a check, AJR's first stage): across 64 former colonies, log settler mortality and protection \
    against expropriation in 1985-95 are rank-correlated below -0.4 (about -0.46)."
  statement := ∀ [Recorded], s1 coloniesObs = true

instance : Witness cS1 := .of fun {h} => by rw [h.colonies]; decide +kernel

def cS2 : Claim where
  id := "PPE.s2-mortality-rule-of-law-today"
  text := "Registered S2: log settler mortality and the rule of law in the latest year (WGI 2026) are rank-correlated \
    below -0.4 (about -0.48), thirty years after AJR's measure."
  statement := ∀ [Recorded], s2 coloniesObs = true

instance : Witness cS2 := .of fun {h} => by rw [h.colonies]; decide +kernel

def cS3 : Claim where
  id := "PPE.s3-history-holds"
  text := "Registered S3: history's hold has not faded: the correlation with today's rule of law is no weaker than with \
    1985-95's institutions, less a tenth."
  statement := ∀ [Recorded], s3 coloniesObs = true

instance : Witness cS3 := .of fun {h} => by rw [h.colonies]; decide +kernel

def claims : List Claim := [cS1, cS2, cS3]

end TTLib.Books.PPE.ColonialHistoryJudge
