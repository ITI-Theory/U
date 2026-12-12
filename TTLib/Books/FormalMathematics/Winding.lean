/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Logic.Relation
import Mathlib.Tactic
import TTLib.Core.Claims

/-!
# Formal Mathematics: a winding number that is a theorem (ISS-176)

`FieldAxioms.lean` asserts, as axioms over opaque types, that a state carries a winding number and that smooth
processes cannot change it (THERAPY-2, `WindingFunctorPreservesTopology`). This module proves the mathematics under
those axioms on the simplest carrier: a closed loop of `N` phases on a clock of `m` ticks, each phase an integer.
A step goes the short way round (`Int.bmod`); the turning is the sum of the steps.

* the turning is always a whole number of turns: `m` divides it (`turning_dvd`);
* a deformation is *smooth* when every site moves, and every step before and after is, less than a quarter turn;
  smooth deformations do not change the turning (`smooth_preserves`), nor do chains of them (`chain_preserves`);
* the loop that goes once round eight ticks cannot be smoothed into the constant loop by any chain
  (`no_smooth_unwinding`).
-/

namespace TTLib.Books.FormalMathematics.Winding

open TTLib

variable {N : ℕ} [NeZero N]

/-- The step from site `k` to `k + 1`, the short way round a clock of `m` ticks. -/
def step (m : ℕ) (a : Fin N → ℤ) (k : Fin N) : ℤ := (a (k + 1) - a k).bmod m

/-- The loop's total turning, in ticks. -/
def turning (m : ℕ) (a : Fin N → ℤ) : ℤ := ∑ k, step m a k

theorem telescope (a : Fin N → ℤ) : ∑ k : Fin N, (a (k + 1) - a k) = 0 := by
  rw [Finset.sum_sub_distrib, sub_eq_zero]
  exact Fintype.sum_equiv (Equiv.addRight 1) _ _ fun _ => rfl

theorem step_dvd (m : ℕ) (a : Fin N → ℤ) (k : Fin N) : (m : ℤ) ∣ step m a k - (a (k + 1) - a k) := by
  apply Int.dvd_of_emod_eq_zero
  rw [Int.sub_emod, step, Int.bmod_emod, sub_self, Int.zero_emod]

/-- The turning is a whole number of turns. -/
theorem turning_dvd (m : ℕ) (a : Fin N → ℤ) : (m : ℤ) ∣ turning m a := by
  have h := Finset.dvd_sum (s := Finset.univ) fun k _ => step_dvd m a k
  rwa [Finset.sum_sub_distrib, telescope, sub_zero] at h

/-- Every site moves, and every step before and after is, less than a quarter turn. -/
def Smooth (m : ℕ) (a b : Fin N → ℤ) : Prop :=
  ∀ k, 4 * |b k - a k| < m ∧ 4 * |step m a k| < m ∧ 4 * |step m b k| < m

theorem quarter {x : ℤ} {m : ℕ} (h : 4 * |x| < m) : -(m : ℤ) < 4 * x ∧ 4 * x < m := by
  have e : |(4 : ℤ) * x| = 4 * |x| := by rw [abs_mul]; norm_num
  exact abs_lt.mp (by rw [e]; exact h)

theorem smooth_preserves {m : ℕ} {a b : Fin N → ℤ} (h : Smooth m a b) : turning m b = turning m a := by
  have key : ∀ k, step m b k - step m a k = (b (k + 1) - a (k + 1)) - (b k - a k) := by
    intro k
    obtain ⟨h1, h2, h3⟩ := h k
    have h4 := (h (k + 1)).1
    have hd : (m : ℤ) ∣ (step m b k - step m a k) - ((b (k + 1) - a (k + 1)) - (b k - a k)) := by
      have e : (step m b k - step m a k) - ((b (k + 1) - a (k + 1)) - (b k - a k)) =
          (step m b k - (b (k + 1) - b k)) - (step m a k - (a (k + 1) - a k)) := by ring
      rw [e]
      exact dvd_sub (step_dvd m b k) (step_dvd m a k)
    have q1 := quarter h1
    have q2 := quarter h2
    have q3 := quarter h3
    have q4 := quarter h4
    have hl : |(step m b k - step m a k) - ((b (k + 1) - a (k + 1)) - (b k - a k))| < m := by
      rw [abs_lt]; constructor <;> omega
    exact sub_eq_zero.mp (Int.eq_zero_of_abs_lt_dvd hd hl)
  rw [← sub_eq_zero, turning, turning, ← Finset.sum_sub_distrib, Finset.sum_congr rfl fun k _ => key k]
  exact telescope fun k => b k - a k

/-- Chains of smooth deformations keep the turning. -/
theorem chain_preserves {m : ℕ} {a b : Fin N → ℤ} (h : Relation.ReflTransGen (Smooth m) a b) :
    turning m b = turning m a := by
  induction h with
  | refl => rfl
  | tail _ hs ih => rw [smooth_preserves hs, ih]

/-- Once round a clock of eight ticks, in eight sites. -/
def once : Fin 8 → ℤ := fun k => (k : ℤ)

theorem turning_once : turning 8 once = 8 := by decide

theorem turning_flat : turning 8 (fun _ : Fin 8 => (0 : ℤ)) = 0 := by decide

theorem no_smooth_unwinding : ¬ Relation.ReflTransGen (Smooth 8) once fun _ => 0 := fun h => by
  have := chain_preserves h
  rw [turning_once, turning_flat] at this
  exact absurd this (by norm_num)

def cWhole : Claim where
  id := "FormalMathematics.winding-whole"
  text := "A closed loop of phases on a clock of m ticks turns a whole number of times: m divides its total turning."
  statement := ∀ (N m : ℕ) (a : Fin (N + 1) → ℤ), (m : ℤ) ∣ turning m a

instance : Witness cWhole := .of fun _ m a => turning_dvd m a

def cProtected : Claim where
  id := "FormalMathematics.winding-protected"
  text := "Deformations that move every site, and keep every step, under a quarter turn never change a loop's winding, \\
    nor do chains of them: the loop once round eight ticks cannot be smoothed into the constant loop."
  statement := (∀ (N m : ℕ) (a b : Fin (N + 1) → ℤ),
      Relation.ReflTransGen (Smooth m) a b → turning m b = turning m a) ∧
    ¬ Relation.ReflTransGen (Smooth 8) once fun _ => 0

instance : Witness cProtected := .of ⟨fun _ _ _ _ h => chain_preserves h, no_smooth_unwinding⟩

/-- The chapter's claims. -/
def claims : List Claim := [cWhole, cProtected]

end TTLib.Books.FormalMathematics.Winding
