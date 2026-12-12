/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.LinearAlgebra.Matrix.Gershgorin
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Tactic
import TTLib.Core.Claims

/-!
# Formal Mathematics: a Green function that carries its equation (ISS-176)

The book's first chapter separates two readings of *propagator*: the analytic Green function, `L G = δ`, and the
type-theoretic `ZoomStep`, a map between indexed field spaces that carries no equation. This module builds the
first reading on the discrete side, where it can be proved outright: the massive lattice Laplacian `L = -Δ + k²`
on a ring of `n ≥ 2` sites is strictly diagonally dominant, so (Gershgorin) its determinant is non-zero and its
Green matrix `G = L⁻¹` satisfies `L G = 1 = G L`: the discrete `L G = δ`, with the Kronecker delta for `δ`.
A `GreenPair` packages the operator, the kernel and the two equations, so the kernel cannot be separated from
the equation it solves.
-/

namespace TTLib.Books.FormalMathematics.Green

open TTLib Matrix Finset

/-- The discrete operator `-Δ + k²` on a ring of `n` sites, unit spacing (`k2` is `k²`). -/
noncomputable def ringOp (n : ℕ) [NeZero n] (k2 : ℝ) : Matrix (Fin n) (Fin n) ℝ := fun i j =>
  (if i = j then 2 + k2 else 0) - (if j = i + 1 then 1 else 0) - (if i = j + 1 then 1 else 0)

/-- Strict diagonal dominance (`2 + k² > 1 + 1`) and Gershgorin: the operator is invertible. -/
theorem ringOp_det_ne_zero (n : ℕ) [NeZero n] (hn : 2 ≤ n) {k2 : ℝ} (hk : 0 < k2) :
    (ringOp n k2).det ≠ 0 := by
  apply det_ne_zero_of_sum_row_lt_diag
  intro i
  have h1 : i + 1 ≠ i := by
    intro h
    have h' : (1 : Fin n) = 0 := by simpa using congrArg (· - i) h
    have : (1 : Fin n).val = 0 := by rw [h']; rfl
    rw [Fin.val_one'] at this
    rw [Nat.mod_eq_of_lt (by omega)] at this
    omega
  have hdiag : ringOp n k2 i i = 2 + k2 := by
    simp [ringOp, Ne.symm h1]
  have hoff : ∀ j ∈ univ.erase i, ‖ringOp n k2 i j‖ =
      (if j = i + 1 then (1 : ℝ) else 0) + (if i = j + 1 then 1 else 0) := by
    intro j hj
    have hji : i ≠ j := fun h => (Finset.mem_erase.mp hj).1 h.symm
    simp only [ringOp, if_neg hji, zero_sub]
    split_ifs <;> norm_num
  have hshift : ∀ j : Fin n, (i = j + 1) ↔ (j = i - 1) := fun j => by
    constructor
    · intro h; rw [h]; simp
    · intro h; rw [h]; simp
  rw [Finset.sum_congr rfl hoff, hdiag]
  calc ∑ j ∈ univ.erase i, ((if j = i + 1 then (1 : ℝ) else 0) + (if i = j + 1 then 1 else 0))
      ≤ ∑ j, ((if j = i + 1 then (1 : ℝ) else 0) + (if i = j + 1 then 1 else 0)) := by
        apply Finset.sum_le_sum_of_subset_of_nonneg (Finset.erase_subset _ _)
        intro j _ _
        positivity
    _ = 2 := by
        simp_rw [hshift]
        rw [Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.sum_ite_eq']
        simp
        norm_num
    _ < ‖2 + k2‖ := by
        rw [Real.norm_eq_abs, abs_of_pos (by linarith)]
        linarith

/-- An operator with its Green kernel and the equations that make it one. -/
structure GreenPair (n : ℕ) where
  op : Matrix (Fin n) (Fin n) ℝ
  green : Matrix (Fin n) (Fin n) ℝ
  left : op * green = 1
  right : green * op = 1

/-- The ring's Green pair, for any mass `k² > 0`. -/
noncomputable def ringGreen (n : ℕ) (k2 : ℝ) (hk : 0 < k2) : GreenPair (n + 2) where
  op := ringOp (n + 2) k2
  green := (ringOp (n + 2) k2)⁻¹
  left := mul_nonsing_inv _ (isUnit_iff_ne_zero.mpr (ringOp_det_ne_zero _ (by omega) hk))
  right := nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr (ringOp_det_ne_zero _ (by omega) hk))

def cRingGreen : Claim where
  id := "FormalMathematics.green-ring"
  text := "On a ring of n ≥ 2 sites the massive lattice operator -Δ + k² (k² > 0) is strictly diagonally \
    dominant, hence invertible, and its Green matrix G satisfies L G = 1 = G L: a Green function carrying its \
    equation, unlike the ZoomStep, which carries none."
  statement := ∀ n : ℕ, ∀ k2 : ℝ, 0 < k2 →
    ∃ G : Matrix (Fin (n + 2)) (Fin (n + 2)) ℝ, ringOp (n + 2) k2 * G = 1 ∧ G * ringOp (n + 2) k2 = 1

instance : Witness cRingGreen := .of fun n k2 hk => ⟨(ringGreen n k2 hk).green, (ringGreen n k2 hk).left,
  (ringGreen n k2 hk).right⟩

/-- The chapter's claims. -/
def claims : List Claim := [cRingGreen]

end TTLib.Books.FormalMathematics.Green
