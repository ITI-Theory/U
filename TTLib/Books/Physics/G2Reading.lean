/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Papers.P24

/-!
# Physics: what G₂ says about the BRECVEMA coupling (ISS-176)

P24 splits `W₈` into `(6/5) I₈` and a traceless `δW` and calls `δW` the `G₂`-breaking part, `48.4%` of the norm. By
Schur's lemma (P24's own statement, `P24.schur`, open as Lie theory) a `G₂`-invariant matrix on `ℝ⁸ = ℝ¹ ⊕ ℝ⁷` is
`λ₀P₀ + λ₁P₁`, where `P₀` projects onto the octonions' real unit `e` and `P₁ = I - P₀`; the closest such matrix to
`W₈` (in the Frobenius norm) has `λ₀ = eᵀW₈e` and `λ₁ = (tr W₈ - eᵀW₈e)/7`. Proved here:

* `cSplit`: whichever mechanism is taken as the real unit, both coefficients are `6/5`, because every diagonal entry
  of `W₈` is `6/5`: the paper's `(6/5) I₈` is the `G₂`-invariant part, and its split is right;
* `cOffDiagonal`: for the same reason `δW` is exactly `W₈`'s off-diagonal part, so "48.4% symmetry broken" says that
  the couplings between mechanisms carry 48.4% of the norm: the mechanisms are coupled, nothing more.
-/

namespace TTLib.Books.Physics.G2Reading

open TTLib TTLib.Papers.P24

theorem diag (k : Fin 8) : W8ℝ k k = 6 / 5 := by
  rw [w8_is_table]; fin_cases k <;> simp [table]

theorem coefficient₁ (k : Fin 8) : (Matrix.trace W8ℝ - W8ℝ k k) / 7 = 6 / 5 := by
  rw [trace_w8, diag]; norm_num

theorem dW_diag (k : Fin 8) : δW k k = 0 := by
  simp [δW, diag]

theorem dW_off {i j : Fin 8} (h : i ≠ j) : δW i j = W8ℝ i j := by
  simp [δW, Matrix.one_apply_ne h]

def cSplit : Claim where
  id := "Physics.g2-split"
  text := "Whichever BRECVEMA mechanism is taken as the octonions' real unit, the closest G₂-invariant matrix \
    λ₀P₀ + λ₁P₁ to W₈ has λ₀ = λ₁ = 6/5: every diagonal entry is 6/5, so P24's (6/5)I₈ is the G₂-invariant part."
  statement := ∀ k : Fin 8, W8ℝ k k = 6 / 5 ∧ (Matrix.trace W8ℝ - W8ℝ k k) / 7 = 6 / 5

instance : Witness cSplit := .of fun k => ⟨diag k, coefficient₁ k⟩

def cOffDiagonal : Claim where
  id := "Physics.g2-off-diagonal"
  text := "P24's symmetry-breaking part δW is exactly W₈'s off-diagonal part: zero on the diagonal, W₈ off it. Its \
    48.4% is the share of the norm carried by the couplings between mechanisms."
  statement := (∀ k : Fin 8, δW k k = 0) ∧ ∀ i j : Fin 8, i ≠ j → δW i j = W8ℝ i j

instance : Witness cOffDiagonal := .of ⟨dW_diag, fun _ _ h => dW_off h⟩

def claims : List Claim := [cSplit, cOffDiagonal]

end TTLib.Books.Physics.G2Reading
