/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.Tactic
import TTLib.Core.Claims

/-!
# Formal Mathematics: the Rosetta Stone, taken at its word (ISS-176)

`FieldAxioms.lean` §9 proposes a Categorical Soma Field Theory after Abramsky and Coecke: state spaces, processes,
composition, a tensor read as the dyadic coupling block, and a dagger read as time reversal; its `SomaCategory`
states none of the laws and its instances are axioms. Mathlib has no dagger categories. This module checks the
proposal on the standard concrete model, finite real matrices (processes `Fin a → Fin b` as `b × a` matrices,
composition the product, the dagger the transpose, the tensor the Kronecker product), and proves:

* the dagger laws hold, and the dagger respects the tensor (`dagger_laws`); the yanking identity behind compact
  closure holds in components (`yank`);
* coarse-graining (block averaging) has a dagger but no inverse; its dagger, rescaled, is a right inverse and gives
  the projection onto block-constant fields (`avg_coisometry`, `proj_idem`, `avg_no_left_inverse`);
* the transpose of a stochastic process need not be stochastic (`transpose_not_stochastic`), but the reversal relative
  to a stationary state is stochastic and undoes itself (`reversal_stochastic`, `reversal_reversal`): the dagger a
  dissipative process can have is the reversal against its stationary state;
* the dyadic block matrix acts on a direct sum, not a tensor product: 16 + 16 = 32 dimensions, not 16 × 16 = 256.
-/

namespace TTLib.Books.FormalMathematics.Rosetta

open TTLib Matrix

/-! ## The dagger on matrices -/

theorem dagger_laws {a b c d e : ℕ} (f : Matrix (Fin b) (Fin a) ℝ) (g : Matrix (Fin c) (Fin b) ℝ)
    (h : Matrix (Fin e) (Fin d) ℝ) :
    (g * f)ᵀ = fᵀ * gᵀ ∧ (1 : Matrix (Fin a) (Fin a) ℝ)ᵀ = 1 ∧ fᵀᵀ = f ∧
      (kroneckerMap (· * ·) f h)ᵀ = kroneckerMap (· * ·) fᵀ hᵀ :=
  ⟨transpose_mul g f, transpose_one, transpose_transpose f, kroneckerMap_transpose _ f h⟩

/-- Cup then cap is the identity, in components: `Σ_b δ(a,b) δ(b,c) = δ(a,c)`. -/
theorem yank (n : ℕ) (a c : Fin n) :
    ∑ b, (if a = b then (1 : ℝ) else 0) * (if b = c then 1 else 0) = if a = c then 1 else 0 := by
  simp

/-! ## Coarse-graining: a dagger, no inverse -/

/-- Block averaging of `n` sites into one block. -/
noncomputable def avg (n : ℕ) : Matrix (Fin 1) (Fin n) ℝ := fun _ _ => 1 / n

theorem avg_mul_transpose (n : ℕ) (hn : 0 < n) : avg n * (avg n)ᵀ = (1 / n : ℝ) • 1 := by
  ext i j
  fin_cases i; fin_cases j
  have : (n : ℝ) ≠ 0 := by positivity
  simp [avg, Matrix.mul_apply]
  field_simp

/-- The dagger, rescaled, undoes the coarse-graining from the coarse side. -/
theorem avg_coisometry (n : ℕ) (hn : 0 < n) : avg n * ((n : ℝ) • (avg n)ᵀ) = 1 := by
  have : (n : ℝ) ≠ 0 := by positivity
  rw [Matrix.mul_smul, avg_mul_transpose n hn, smul_smul, mul_one_div_cancel this, one_smul]

/-- Coarse-grain, then refine by the dagger: the projection onto block-constant fields. -/
noncomputable def proj (n : ℕ) : Matrix (Fin n) (Fin n) ℝ := (n : ℝ) • ((avg n)ᵀ * avg n)

theorem proj_idem (n : ℕ) (hn : 0 < n) : proj n * proj n = proj n := by
  have h : (avg n)ᵀ * avg n * ((avg n)ᵀ * avg n) = (1 / n : ℝ) • ((avg n)ᵀ * avg n) := by
    rw [Matrix.mul_assoc, ← Matrix.mul_assoc (avg n), avg_mul_transpose n hn, Matrix.smul_mul, Matrix.one_mul,
      Matrix.mul_smul]
  have : (n : ℝ) ≠ 0 := by positivity
  simp only [proj, Matrix.smul_mul, Matrix.mul_smul, h, smul_smul]
  congr 1
  field_simp

/-- With two or more sites, nothing undoes the coarse-graining from the fine side. -/
theorem avg_no_left_inverse (n : ℕ) (hn : 2 ≤ n) : ¬ ∃ L : Matrix (Fin n) (Fin 1) ℝ, L * avg n = 1 := by
  rintro ⟨L, hL⟩
  have hcol : (L * avg n) ⟨0, by omega⟩ ⟨0, by omega⟩ = (L * avg n) ⟨0, by omega⟩ ⟨1, by omega⟩ := by
    simp only [Matrix.mul_apply, avg]
  rw [hL] at hcol
  simp at hcol

/-! ## Time reversal of a stochastic process -/

/-- Column-stochastic: entries non-negative, each column (the distribution after a state) sums to one. -/
def Stochastic {n : ℕ} (T : Matrix (Fin n) (Fin n) ℝ) : Prop := (∀ i j, 0 ≤ T i j) ∧ ∀ j, ∑ i, T i j = 1

theorem transpose_not_stochastic : ∃ T : Matrix (Fin 2) (Fin 2) ℝ, Stochastic T ∧ ¬ Stochastic Tᵀ := by
  refine ⟨!![1, 1 / 2; 0, 1 / 2], ⟨fun i j => ?_, fun j => ?_⟩, ?_⟩
  · fin_cases i <;> fin_cases j <;> norm_num
  · fin_cases j <;> simp [Fin.sum_univ_two] <;> norm_num
  · rintro ⟨_, h⟩
    have := h 0
    simp [Fin.sum_univ_two] at this

/-- The reversal of `T` against a state `π`: `R i j = π i T j i / π j`. -/
noncomputable def reversal {n : ℕ} (T : Matrix (Fin n) (Fin n) ℝ) (π : Fin n → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  fun i j => π i * T j i / π j

theorem reversal_stochastic {n : ℕ} {T : Matrix (Fin n) (Fin n) ℝ} {π : Fin n → ℝ} (hT : Stochastic T)
    (hπ : ∀ i, 0 < π i) (hs : ∀ i, ∑ j, T i j * π j = π i) : Stochastic (reversal T π) := by
  refine ⟨fun i j => div_nonneg (mul_nonneg (hπ i).le (hT.1 j i)) (hπ j).le, fun j => ?_⟩
  rw [show (∑ i, reversal T π i j) = (∑ i, T j i * π i) / π j by
    rw [Finset.sum_div]; exact Finset.sum_congr rfl fun i _ => by simp only [reversal]; ring]
  rw [hs j, div_self (hπ j).ne']

theorem reversal_reversal {n : ℕ} (T : Matrix (Fin n) (Fin n) ℝ) {π : Fin n → ℝ} (hπ : ∀ i, 0 < π i) :
    reversal (reversal T π) π = T := by
  ext i j
  simp only [reversal]
  have := (hπ i).ne'
  have := (hπ j).ne'
  field_simp

/-! ## Claims -/

def cDagger : Claim where
  id := "FormalMathematics.rosetta-dagger"
  text := "On finite real matrices (composition the product, the tensor the Kronecker product) the transpose is a \\
    dagger: (g f)† = f† g†, 1† = 1, f†† = f, and (f ⊗ h)† = f† ⊗ h†; cup then cap is the identity in components."
  statement := (∀ a b c d e : ℕ, ∀ (f : Matrix (Fin b) (Fin a) ℝ) (g : Matrix (Fin c) (Fin b) ℝ)
      (h : Matrix (Fin e) (Fin d) ℝ), (g * f)ᵀ = fᵀ * gᵀ ∧ (1 : Matrix (Fin a) (Fin a) ℝ)ᵀ = 1 ∧ fᵀᵀ = f ∧
        (kroneckerMap (· * ·) f h)ᵀ = kroneckerMap (· * ·) fᵀ hᵀ) ∧
    ∀ n : ℕ, ∀ a c : Fin n,
      ∑ b, (if a = b then (1 : ℝ) else 0) * (if b = c then 1 else 0) = if a = c then 1 else 0

instance : Witness cDagger := .of ⟨fun _ _ _ _ _ f g h => dagger_laws f g h, yank⟩

def cCoarse : Claim where
  id := "FormalMathematics.rosetta-coarse"
  text := "Coarse-graining n ≥ 2 sites into a block has a dagger but no inverse: nothing undoes it from the fine side; \\
    its dagger, rescaled, undoes it from the coarse side, and refining by the dagger projects onto block-constant fields."
  statement := ∀ n : ℕ, 2 ≤ n → (¬ ∃ L : Matrix (Fin n) (Fin 1) ℝ, L * avg n = 1) ∧
    avg n * ((n : ℝ) • (avg n)ᵀ) = 1 ∧ proj n * proj n = proj n

instance : Witness cCoarse := .of fun n hn =>
  ⟨avg_no_left_inverse n hn, avg_coisometry n (by omega), proj_idem n (by omega)⟩

def cReversal : Claim where
  id := "FormalMathematics.rosetta-reversal"
  text := "The transpose of a stochastic process need not be stochastic, so plain time reversal leaves the theory; \\
    the reversal against a positive stationary state is stochastic and undoes itself."
  statement := (∃ T : Matrix (Fin 2) (Fin 2) ℝ, Stochastic T ∧ ¬ Stochastic Tᵀ) ∧
    ∀ n : ℕ, ∀ (T : Matrix (Fin n) (Fin n) ℝ) (π : Fin n → ℝ), Stochastic T → (∀ i, 0 < π i) →
      (∀ i, ∑ j, T i j * π j = π i) → Stochastic (reversal T π) ∧ reversal (reversal T π) π = T

instance : Witness cReversal := .of ⟨transpose_not_stochastic, fun _ T _ hT hπ hs =>
  ⟨reversal_stochastic hT hπ hs, reversal_reversal T hπ⟩⟩

def cDyadic : Claim where
  id := "FormalMathematics.rosetta-dyadic"
  text := "Two coupled 16-dimensional systems with an off-diagonal coupling block live on a direct sum, 16 + 16 = 32 \\
    dimensions; a tensor product would have 16 × 16 = 256."
  statement := Fintype.card (Fin 16 ⊕ Fin 16) = 32 ∧ Fintype.card (Fin 16 × Fin 16) = 256

instance : Witness cDyadic := .of ⟨by simp, by simp⟩

/-- The chapter's claims. -/
def claims : List Claim := [cDagger, cCoarse, cReversal, cDyadic]

end TTLib.Books.FormalMathematics.Rosetta
