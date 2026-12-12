/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.NormNum
import TTLib.Core.Claims
import TTLib.Books.Physics.Scaling

/-!
# Physics: QUANT-EXP-1 at scale, judged (ISS-176)

Registered before anything was run (ISSUES.md, ISS-176, commit c5869f58); the record `Scaling` is written by
books/T-Theory/physics/q_scale.py. On random Hopfield landscapes of 6, 8 and 10 modes (six each), `P_Q` is the anneal's
final ground-space probability and `P_C` the fraction of cold classical Langevin runs from random bitstrings that end
in the ground space. F1: the mean of `P_Q - P_C` is positive at every size and grows from 6 to 10 modes. F2: at 10
modes the anneal wins on at least half the landscapes.
-/

namespace TTLib.Books.Physics.ScalingJudge

open TTLib

opaque rowsObs : List Scaling.Row

class Recorded : Prop where
  rows : rowsObs = Scaling.rows

/-- The summed advantage `Σ (P_Q - P_C)` over the landscapes of size `n` (six each, so the sum is six times the mean). -/
def advantage (rs : List Scaling.Row) (n : ℕ) : ℚ := ((rs.filter (·.n == n)).map fun r => r.pQ - r.pC).sum

/-- The landscapes of size `n` on which the anneal wins. -/
def wins (rs : List Scaling.Row) (n : ℕ) : ℕ := (rs.filter fun r => r.n == n && decide (r.pC < r.pQ)).length

theorem adv6 : advantage Scaling.rows 6 < 0 := by
  simp only [advantage, Scaling.rows]; norm_num

theorem adv8 : advantage Scaling.rows 8 < 0 := by
  simp only [advantage, Scaling.rows]; norm_num

theorem adv10 : advantage Scaling.rows 10 < 0 := by
  simp only [advantage, Scaling.rows]; norm_num

theorem wins10 : wins Scaling.rows 10 = 0 := by
  simp only [wins, Scaling.rows]; norm_num

theorem all_classical : ∀ r ∈ Scaling.rows, r.pQ < r.pC := by
  simp only [Scaling.rows, List.mem_cons, List.mem_nil_iff, or_false]
  rintro r (rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl) <;>
    norm_num

def cF1 : Claim where
  id := "Physics.f1-scaling"
  text := "Registered F1: on random landscapes the anneal's advantage over cold classical runs from random starts \
    (the mean of P_Q - P_C) is positive at 6, 8 and 10 modes and grows from 6 to 10."
  statement := ∀ [Recorded], (0 < advantage rowsObs 6 ∧ 0 < advantage rowsObs 8 ∧ 0 < advantage rowsObs 10) ∧
    advantage rowsObs 6 < advantage rowsObs 10
  denial := ∀ [Recorded], ¬ ((0 < advantage rowsObs 6 ∧ 0 < advantage rowsObs 8 ∧ 0 < advantage rowsObs 10) ∧
    advantage rowsObs 6 < advantage rowsObs 10)

instance : Refutation cF1 := .ofDenial fun {h} hf => by
  rw [h.rows] at hf; exact absurd hf.1.1 (not_lt.mpr adv6.le)

def cF2 : Claim where
  id := "Physics.f2-ten"
  text := "Registered F2: at 10 modes the anneal ends in the ground space more often than the classical runs on at \
    least half of the six landscapes."
  statement := ∀ [Recorded], 3 ≤ wins rowsObs 10
  denial := ∀ [Recorded], ¬ 3 ≤ wins rowsObs 10

instance : Refutation cF2 := .ofDenial fun {h} hw => by
  rw [h.rows, wins10] at hw; norm_num at hw

def cClassical : Claim where
  id := "Physics.f-classical"
  text := "What holds: on every one of the 18 landscapes, at 6, 8 and 10 modes, the cold classical runs from random \
    starts end in the ground space more often than the anneal; its advantage is negative at every size."
  statement := ∀ [Recorded], (∀ r ∈ rowsObs, r.pQ < r.pC) ∧ advantage rowsObs 6 < 0 ∧ advantage rowsObs 8 < 0 ∧
    advantage rowsObs 10 < 0

instance : Witness cClassical := .of fun {h} => by
  rw [h.rows]; exact ⟨all_classical, adv6, adv8, adv10⟩

def claims : List Claim := [cF1, cF2, cClassical]

end TTLib.Books.Physics.ScalingJudge
