/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.PPE.Steps

/-!
# PPE: steps against lines, judged (ISS-176, K1-K2)

Registered in commit 1cf2c43e before any fit; the record `Steps` is written by books/T-Theory/ppe/steps.py, blind.
Line: least squares, residual sum of squares `Syy - Sxy²/Sxx` (centred sums). Step: for each cut `c`, a distinct x
above the least, the points with `x < c` and `x ≥ c`, each side's RSS `Σy² - (Σy)²/m`. Step-like: some cut's RSS is
below the line's (the least step RSS is below it iff some cut's is). Shares compared by cross-multiplication.
-/

namespace TTLib.Books.PPE.StepsJudge

open TTLib

abbrev Pts := List (Nat × Nat)

opaque subjectsObs : List (Nat × Pts)

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  subjects : subjectsObs = Steps.subjects

def sumQ (xs : List ℚ) : ℚ := xs.foldl (· + ·) 0

/-- Residual sum of squares about the mean. -/
def rssMean (ys : List ℚ) : ℚ :=
  if ys.isEmpty then 0 else sumQ (ys.map (fun y => y * y)) - sumQ ys * sumQ ys / (ys.length : ℚ)

def lineRss (p : Pts) : ℚ :=
  let xs : List ℚ := p.map (fun q => (q.1 : ℚ)); let ys : List ℚ := p.map (fun q => (q.2 : ℚ))
  let n : ℚ := (p.length : ℚ)
  let sxx := sumQ (xs.map (fun x => x * x)) - sumQ xs * sumQ xs / n
  let sxy := sumQ ((xs.zip ys).map fun (a, b) => a * b) - sumQ xs * sumQ ys / n
  rssMean ys - sxy * sxy / sxx

def varies (p : Pts) : Bool := match p with | [] => false | q :: t => t.any (·.1 != q.1)

def cuts (p : Pts) : List Nat :=
  let lo := (p.map (·.1)).foldl min (p.head!.1)
  (p.map (·.1)).filter (lo < ·)

def stepRss (p : Pts) (c : Nat) : ℚ :=
  rssMean ((p.filter (·.1 < c)).map fun q => (q.2 : ℚ)) + rssMean ((p.filter (c ≤ ·.1)).map fun q => (q.2 : ℚ))

def stepLike (p : Pts) : Bool := let l := lineRss p; (cuts p).any fun c => decide (stepRss p c < l)

/-- (step-like, counted) in experiment `e`. -/
def tally (d : List (Nat × Pts)) (e : Nat) : Nat × Nat :=
  let g := d.filter fun r => r.1 == e && varies r.2
  ((g.filter fun r => stepLike r.2).length, g.length)

def k1 (d : List (Nat × Pts)) : Bool :=
  let (kn, nn) := tally d 0; let (kp, np) := tally d 1; decide (kn * np < kp * nn)
def k2 (d : List (Nat × Pts)) : Bool := let (kp, np) := tally d 1; decide (np < 2 * kp)

def cK1 : Claim where
  id := "PPE.k1-punishment-steps"
  text := "Registered K1: on Herrmann's data, the share of subjects whose responses fit a step better than a line is \
    larger with punishment than without."
  statement := ∀ [Recorded], k1 subjectsObs = true
  denial := ∀ [Recorded], ¬ k1 subjectsObs = true

set_option maxHeartbeats 0 in
instance : Refutation cK1 := .ofDenial fun {h} => by rw [h.subjects]; decide +kernel

def cK2 : Claim where
  id := "PPE.k2-mostly-steps"
  text := "Registered K2: with punishment, more than half of subjects' responses fit a step better than a line."
  statement := ∀ [Recorded], k2 subjectsObs = true

set_option maxHeartbeats 0 in
instance : Witness cK2 := .of fun {h} => by rw [h.subjects]; decide +kernel

def claims : List Claim := [cK1, cK2]

end TTLib.Books.PPE.StepsJudge
