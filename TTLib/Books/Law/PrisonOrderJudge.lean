/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.Law.PrisonOrder

/-!
# Law: two ways to keep order, judged (ISS-176, W1-W3)

Registered in commit c24b4190 before the prison data were downloaded; the record `PrisonOrder` is written by
books/T-Theory/law/prison_order.py, blind. Rule of Law is stored in hundredths offset by 300 (so 1.0 is 400).
Spearman correlations on average ranks, decided without square roots.
-/

namespace TTLib.Books.Law.PrisonOrderJudge

open TTLib PrisonOrder

abbrev Row := String × Nat × Nat

opaque countriesObs : List Row

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  countries : countriesObs = PrisonOrder.countries

def high (d : List Row) : List Row := d.filter fun r => decide (400 ≤ r.2.1)

def rank (xs : List Nat) (x : Nat) : ℚ :=
  ((xs.filter (· < x)).length : ℚ) + (((xs.filter (· == x)).length : ℚ) + 1) / 2

/-- Covariance and variances of the average ranks of the two columns (sums, not means: the ratios are what matter). -/
def moments (d : List Row) : ℚ × ℚ × ℚ :=
  let a := d.map (·.2.1); let b := d.map (·.2.2)
  let ra := a.map (rank a); let rb := b.map (rank b)
  let ma := ra.sum / ra.length; let mb := rb.sum / rb.length
  (((ra.zip rb).map fun (x, y) => (x - ma) * (y - mb)).sum,
   (ra.map fun x => (x - ma) * (x - ma)).sum, (rb.map fun y => (y - mb) * (y - mb)).sum)

def w1 (d : List Row) : Bool :=
  let r := (high d).map (·.2.2)
  decide (4 * r.foldl min (r.headD 0) ≤ r.foldl max 0)

def w2 (d : List Row) : Bool := decide ((moments (high d)).1 < 0)

/-- |rho| < 3/10 iff 100 cov^2 < 9 var_a var_b. -/
def w3 (d : List Row) : Bool := let (c, va, vb) := moments d; decide (100 * c * c < 9 * va * vb)

def cW1 : Claim where
  id := "Law.w1-order-without-prisons"
  text := "Registered W1 (a check): among the 36 countries and territories with Rule of Law at least 1.0 (WGI 2026), the \
    highest prison rate is more than four times the lowest (World Prison Brief)."
  statement := ∀ [Recorded], w1 countriesObs = true

instance : Witness cW1 := .of fun {h} => by rw [h.countries]; decide +kernel

def cW2 : Claim where
  id := "Law.w2-more-law-less-prison"
  text := "Registered W2, the risky one: among them, more rule of law goes with less imprisonment (Spearman below zero; \
    about -0.64)."
  statement := ∀ [Recorded], w2 countriesObs = true

instance : Witness cW2 := .of fun {h} => by rw [h.countries]; decide +kernel

def cW3 : Claim where
  id := "Law.w3-weak-overall"
  text := "Registered W3: across all 198 matched countries and territories, rule of law and imprisonment are only weakly \
    related (|Spearman| below 0.3; about 0.13)."
  statement := ∀ [Recorded], w3 countriesObs = true

instance : Witness cW3 := .of fun {h} => by rw [h.countries]; decide +kernel

def claims : List Claim := [cW1, cW2, cW3]

end TTLib.Books.Law.PrisonOrderJudge
