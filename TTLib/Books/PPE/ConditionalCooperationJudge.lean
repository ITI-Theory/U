/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import TTLib.Core.Claims
import TTLib.Books.PPE.ConditionalCooperation

/-!
# PPE: conditional cooperation as a contraction, judged (ISS-176, C1-C3)

Registered in commit 2a5588b7 before any response slope was computed; the record `ConditionalCooperation` is written
by books/T-Theory/ppe/conditional_cooperation.py, blind. Each subject's least-squares slope of own contribution on the
others' total in the round before, times 3 (the slope on the others' mean), computed here.

`contraction`: a linear response s' = a + b s with b < 1 has the fixed point a / (1 - b), and each round multiplies
the distance to it by b: with 0 <= b < 1, one basin, which is FGF's account of decay without punishment.
-/

namespace TTLib.Books.PPE.ConditionalCooperationJudge

open TTLib ConditionalCooperation

/-- Each round's response multiplies the distance to the fixed point by `b`. -/
theorem contraction (a b s : ℚ) (hb : b ≠ 1) :
    (a + b * s) - a / (1 - b) = b * (s - a / (1 - b)) := by
  have h : (1 : ℚ) - b ≠ 0 := sub_ne_zero.mpr (Ne.symm hb)
  field_simp
  ring

abbrev Subj := Nat × Nat × Nat × Nat × Nat × Nat × Nat

opaque subjectsObs : List Subj
opaque groupsObs : List (Nat × Nat)

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  subjects : subjectsObs = ConditionalCooperation.subjects
  groups : groupsObs = ConditionalCooperation.groups

def pool (s : Subj) : Nat := s.1
def den (s : Subj) : ℚ := let (_, n, sx, _, _, sxx, _) := s; (n : ℚ) * sxx - (sx : ℚ) * sx
def num (s : Subj) : ℚ := let (_, n, sx, sy, sxy, _, _) := s; (n : ℚ) * sxy - (sx : ℚ) * sy
def zeros (s : Subj) : Nat := s.2.2.2.2.2.2

def valid (d : List Subj) : List Subj := d.filter fun s => decide (den s ≠ 0)
/-- The slope on the others' mean. -/
def slope (s : Subj) : ℚ := 3 * num s / den s

def c1 (d : List Subj) : Bool :=
  let v := valid d; let n := v.length
  decide (2 * (v.filter fun s => decide (slope s ≤ 0)).length < n ∧ 2 * (v.filter fun s => decide (1 ≤ slope s)).length < n)

def c2 (d : List Subj) : Bool :=
  let v := valid d
  decide (v.length ≤ 3 * (v.filter fun s => decide (1 / 2 ≤ slope s)).length ∧
          d.length ≤ 10 * (d.filter fun s => decide (7 ≤ zeros s)).length)

/-- Insertion sort, structurally recursive so that the kernel can evaluate it (`List.mergeSort` uses well-founded
recursion, which it cannot). -/
def ins (x : ℚ) : List ℚ → List ℚ
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: ins x ys

def isort : List ℚ → List ℚ
  | [] => []
  | x :: xs => ins x (isort xs)

def median (xs : List ℚ) : ℚ :=
  let s := isort xs; let n := s.length
  if n % 2 = 1 then s.getD (n / 2) 0 else (s.getD (n / 2 - 1) 0 + s.getD (n / 2) 0) / 2

def poolMedian (d : List Subj) (p : Nat) : ℚ := median ((valid d).filter (pool · == p) |>.map slope)
def poolEnd (g : List (Nat × Nat)) (p : Nat) : ℚ :=
  let xs := g.filter (·.1 == p); ((xs.map (·.2)).sum : ℚ) / (30 * xs.length)

def rankQ (xs : List ℚ) (x : ℚ) : ℚ :=
  ((xs.filter (· < x)).length : ℚ) + (((xs.filter (· == x)).length : ℚ) + 1) / 2

def spearmanAbove (a b : List ℚ) (c : ℚ) : Bool :=
  let ra := a.map (rankQ a); let rb := b.map (rankQ b)
  let ma := ra.sum / ra.length; let mb := rb.sum / rb.length
  let cv := ((ra.zip rb).map fun (x, y) => (x - ma) * (y - mb)).sum
  let va := (ra.map fun x => (x - ma) * (x - ma)).sum
  let vb := (rb.map fun y => (y - mb) * (y - mb)).sum
  decide (0 < cv ∧ c * c * va * vb < cv * cv)

def pools : List Nat := (List.range 16).map (· + 1)

def c3 (d : List Subj) (g : List (Nat × Nat)) : Bool :=
  spearmanAbove (pools.map (poolMedian d)) (pools.map (poolEnd g)) (3 / 10)

def cContraction : Claim where
  id := "PPE.linear-response-contracts"
  text := "A linear response s' = a + b s (b not 1) has the fixed point a/(1-b), and each round multiplies the distance \
    to it by b: with 0 <= b < 1, one basin."
  statement := ∀ a b s : ℚ, b ≠ 1 → (a + b * s) - a / (1 - b) = b * (s - a / (1 - b))

instance : Witness cContraction := .of contraction

def cC1 : Claim where
  id := "PPE.c1-imperfect-conditional"
  text := "Registered C1: in Herrmann et al.'s games without punishment, the median subject's response to the others' \
    previous contributions has a slope strictly between 0 and 1 (about 0.52): imperfect conditional cooperation."
  statement := ∀ [Recorded], c1 subjectsObs = true

instance : Witness cC1 := .of fun {h} => by rw [h.subjects]; decide +kernel

def cC2 : Claim where
  id := "PPE.c2-types"
  text := "Registered C2: at least a third of subjects respond with slope at least 0.5 and at least a tenth contribute \
    nothing in 7 of the 9 later rounds. Refuted on the second: 51 per cent respond so, but only 7 per cent free-ride."
  statement := ∀ [Recorded], c2 subjectsObs = true
  denial := ∀ [Recorded], ¬ c2 subjectsObs = true

instance : Refutation cC2 := .ofDenial fun {h} => by rw [h.subjects]; decide +kernel

def cC3 : Claim where
  id := "PPE.c3-responsive-pools-cooperate"
  text := "Registered C3: across the 16 subject pools, a pool's median response slope and its groups' final \
    contribution are rank-correlated above 0.3. Refuted: the more responsive pools end lower."
  statement := ∀ [Recorded], c3 subjectsObs groupsObs = true
  denial := ∀ [Recorded], ¬ c3 subjectsObs groupsObs = true

instance : Refutation cC3 := .ofDenial fun {h} => by rw [h.subjects, h.groups]; decide +kernel

def claims : List Claim := [cContraction, cC1, cC2, cC3]

end TTLib.Books.PPE.ConditionalCooperationJudge
