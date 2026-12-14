/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.Law.Veracity

/-!
# Law: trust in the professions, judged (ISS-176, T1-T4)

Registered in commit f4af973b before the data were read; the record `Veracity` is written by
books/T-Theory/law/veracity.py, blind. T2's Spearman correlation is decided without square roots:
rho >= 4/5 iff cov >= 0 and cov^2 >= (16/25) var_x var_y, on average ranks.
-/

namespace TTLib.Books.Law.VeracityJudge

open TTLib Veracity

abbrev Series := List (Nat × Nat)

opaque trustObs : List (String × Series)

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  trust : trustObs = Veracity.trust

def get (d : List (String × Series)) (c : String) : Series := ((d.find? (·.1 == c)).map (·.2)).getD []

def at? (s : Series) (y : Nat) : Option Nat := (s.find? (·.1 == y)).map (·.2)

def t1 (d : List (String × Series)) : Bool :=
  (get d "Doc").all (fun (_, v) => decide (70 ≤ v)) && (get d "Plt").all (fun (_, v) => decide (v ≤ 30))

/-- Average rank of `x` among `xs` (1-based). -/
def rank (xs : List Nat) (x : Nat) : ℚ :=
  ((xs.filter (· < x)).length : ℚ) + (((xs.filter (· == x)).length : ℚ) + 1) / 2

def mean (xs : List ℚ) : ℚ := xs.sum / xs.length

def spearmanAtLeast (a b : List Nat) (num den : ℚ) : Bool :=
  let ra := a.map (rank a); let rb := b.map (rank b)
  let ma := mean ra; let mb := mean rb
  let cov := ((ra.zip rb).map fun (x, y) => (x - ma) * (y - mb)).sum
  let va := (ra.map fun x => (x - ma) * (x - ma)).sum
  let vb := (rb.map fun y => (y - mb) * (y - mb)).sum
  decide (0 ≤ cov ∧ den * den * cov * cov ≥ num * num * va * vb)

/-- The professions measured in both `y0` and `y1`, with both values. -/
def both (d : List (String × Series)) (y0 y1 : Nat) : List (Nat × Nat) :=
  d.filterMap fun (_, s) => match at? s y0, at? s y1 with
    | some a, some b => some (a, b)
    | _, _ => none

def t2 (d : List (String × Series)) : Bool :=
  let p := both d 1983 2017
  spearmanAtLeast (p.map (·.1)) (p.map (·.2)) 4 5

def t3 (d : List (String × Series)) : Bool :=
  let j := get d "Jud"; let l := get d "Law"
  l.all fun (y, v) => match at? j y with | some w => decide (v < w) | none => true

/-- A profession's largest fall between consecutive surveys: (fall, year of the lower value, lower value). -/
def largestFall (s : Series) : Nat × Nat × Nat :=
  (s.zip s.tail).foldl (fun best ((_, a), (y, b)) => if a > b ∧ a - b > best.1 then (a - b, y, b) else best) (0, 0, 0)

/-- Regained half within five years. -/
def regained (s : Series) (f : Nat × Nat × Nat) : Bool :=
  let (fall, y, low) := f
  s.any fun (y', v) => decide (y < y' ∧ y' ≤ y + 5 ∧ fall ≤ 2 * (v - low) ∧ low ≤ v)

def bigFalls (d : List (String × Series)) : List (Series × (Nat × Nat × Nat)) :=
  (d.map fun (_, s) => (s, largestFall s)).filter fun (_, f) => decide (5 ≤ f.1)

def t4 (d : List (String × Series)) : Bool :=
  let fs := bigFalls d
  decide (2 * (fs.filter fun (s, f) => regained s f).length < fs.length)

def cT1 : Claim where
  id := "Law.t1-doctors-politicians"
  text := "Registered T1 (a check): in every Ipsos survey 1983-2017 at least 70 per cent of Britons trusted doctors to \
    tell the truth, and at most 30 per cent politicians."
  statement := ∀ [Recorded], t1 trustObs = true

instance : Witness cT1 := .of fun {h} => by rw [h.trust]; decide +kernel

def cT2 : Claim where
  id := "Law.t2-order-persists"
  text := "Registered T2: over the 13 professions measured in both 1983 and 2017, the rank order of trust persists \
    (Spearman at least 0.8)."
  statement := ∀ [Recorded], t2 trustObs = true

instance : Witness cT2 := .of fun {h} => by rw [h.trust]; decide +kernel

def cT3 : Claim where
  id := "Law.t3-judges-over-lawyers"
  text := "Registered T3: in every year both were measured (2015-2017) judges were trusted more than lawyers (about 81 \
    against 52 per cent)."
  statement := ∀ [Recorded], t3 trustObs = true

instance : Witness cT3 := .of fun {h} => by rw [h.trust]; decide +kernel

def cT4 : Claim where
  id := "Law.t4-falls-persist"
  text := "Registered T4: of the professions' largest falls between surveys (at least 5 points), fewer than half are \
    half regained within five years. Refuted: 10 of 16 are."
  statement := ∀ [Recorded], t4 trustObs = true
  denial := ∀ [Recorded], ¬ t4 trustObs = true

instance : Refutation cT4 := .ofDenial fun {h} => by rw [h.trust]; decide +kernel

def claims : List Claim := [cT1, cT2, cT3, cT4]

end TTLib.Books.Law.VeracityJudge
