/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Matrix.Mul
import Mathlib.LinearAlgebra.Matrix.Symmetric
import Mathlib.Tactic.Ring
import TTLib.Equations.Hopfield
import TTLib.Core.Claims

/-!
# Free energy and the Hopfield energy (the Neuroscience volume; H-AL's advice, 14 Dec)

Predictive processing writes perception as the minimisation of a variational free energy; the programme writes
affective state as descent on a Hopfield energy. For a linear Gaussian generative model under the Laplace
approximation the two are the same function. Data `y` are generated from causes `μ` as `y = Wμ` plus noise of precision
`Π_y`, and the prior on `μ` has mean `m` and precision `Π_μ`. Up to terms that do not depend on `μ`, the free energy is

  `F(μ) = ½ (y - Wμ)ᵀ Π_y (y - Wμ) + ½ (μ - m)ᵀ Π_μ (μ - m)`.

Proved here: with symmetric precisions, `F(μ)` equals the Hopfield energy `H(μ) = -½ μᵀJμ - bᵀμ` with coupling
`J = -(WᵀΠ_yW + Π_μ)` and bias `b = WᵀΠ_y y + Π_μ m`, plus a constant. So descent on the free energy is descent on a
Hopfield energy whose couplings are (minus) the precisions and whose biases are precision-weighted predictions. What
this does not show is that a brain does either; it shows that the two theories, as mathematics, describe one
landscape in this case.
-/

namespace TTLib.Theories.FreeEnergy

open Matrix

variable {n k : Type*} [Fintype n] [Fintype k]

/-- The Laplace free energy of the linear Gaussian model, terms not depending on `μ` dropped. -/
noncomputable def freeEnergy (W : Matrix k n ℝ) (Py : Matrix k k ℝ) (Pm : Matrix n n ℝ) (y : k → ℝ) (m μ : n → ℝ) :
    ℝ :=
  (1 / 2) * ((y - W *ᵥ μ) ⬝ᵥ (Py *ᵥ (y - W *ᵥ μ))) + (1 / 2) * ((μ - m) ⬝ᵥ (Pm *ᵥ (μ - m)))

/-- Moving a matrix across a dot product. -/
theorem dot_mulVec_left (A : Matrix k n ℝ) (x : n → ℝ) (v : k → ℝ) : (A *ᵥ x) ⬝ᵥ v = x ⬝ᵥ (Aᵀ *ᵥ v) := by
  rw [dotProduct_comm, dotProduct_mulVec, ← mulVec_transpose, dotProduct_comm]

/-- A symmetric matrix's quadratic pairing is symmetric. -/
theorem dot_sym {P : Matrix k k ℝ} (hP : Pᵀ = P) (x z : k → ℝ) : x ⬝ᵥ (P *ᵥ z) = z ⬝ᵥ (P *ᵥ x) := by
  have h := dot_mulVec_left Pᵀ x z
  rw [transpose_transpose, hP] at h
  rw [← h, dotProduct_comm]

/-- The free energy is a Hopfield energy plus a constant. -/
theorem freeEnergy_eq_hopfield (W : Matrix k n ℝ) {Py : Matrix k k ℝ} {Pm : Matrix n n ℝ} (hy : Pyᵀ = Py)
    (hm : Pmᵀ = Pm) (y : k → ℝ) (m μ : n → ℝ) :
    freeEnergy W Py Pm y m μ =
      TTLib.Hopfield.energy (-(Wᵀ * Py * W + Pm)) (Wᵀ *ᵥ (Py *ᵥ y) + Pm *ᵥ m) μ +
        ((1 / 2) * (y ⬝ᵥ (Py *ᵥ y)) + (1 / 2) * (m ⬝ᵥ (Pm *ᵥ m))) := by
  have h1 : y ⬝ᵥ (Py *ᵥ (W *ᵥ μ)) = μ ⬝ᵥ (Wᵀ *ᵥ (Py *ᵥ y)) := by
    rw [dot_sym hy, dot_mulVec_left]
  have h2 : (W *ᵥ μ) ⬝ᵥ (Py *ᵥ y) = μ ⬝ᵥ (Wᵀ *ᵥ (Py *ᵥ y)) := dot_mulVec_left W μ _
  have h3 : (W *ᵥ μ) ⬝ᵥ (Py *ᵥ (W *ᵥ μ)) = μ ⬝ᵥ ((Wᵀ * Py * W) *ᵥ μ) := by
    rw [dot_mulVec_left, mulVec_mulVec, mulVec_mulVec, Matrix.mul_assoc]
  have h4 : m ⬝ᵥ (Pm *ᵥ μ) = μ ⬝ᵥ (Pm *ᵥ m) := dot_sym hm m μ
  unfold freeEnergy TTLib.Hopfield.energy
  simp only [mulVec_sub, dotProduct_sub, sub_dotProduct, h1, h2, h3, h4, neg_mulVec, add_mulVec, dotProduct_neg,
    dotProduct_add, add_dotProduct]
  rw [dotProduct_comm (Wᵀ *ᵥ (Py *ᵥ y)) μ, dotProduct_comm (Pm *ᵥ m) μ]
  ring

def cFreeEnergy : Claim where
  id := "FreeEnergy.hopfield"
  text := "For a linear Gaussian generative model under the Laplace approximation, the variational free energy is a \\
    Hopfield energy plus a constant: coupling minus the precisions (W^T Pi_y W + Pi_mu), bias the precision-weighted \\
    predictions (W^T Pi_y y + Pi_mu m)."
  statement := ∀ {n k : Type} [Fintype n] [Fintype k] (W : Matrix k n ℝ) (Py : Matrix k k ℝ) (Pm : Matrix n n ℝ),
    Pyᵀ = Py → Pmᵀ = Pm → ∀ (y : k → ℝ) (m μ : n → ℝ),
      freeEnergy W Py Pm y m μ =
        TTLib.Hopfield.energy (-(Wᵀ * Py * W + Pm)) (Wᵀ *ᵥ (Py *ᵥ y) + Pm *ᵥ m) μ +
          ((1 / 2) * (y ⬝ᵥ (Py *ᵥ y)) + (1 / 2) * (m ⬝ᵥ (Pm *ᵥ m)))

instance : Witness cFreeEnergy := .of fun W _ _ hy hm y m μ => freeEnergy_eq_hopfield W hy hm y m μ

def claims : List Claim := [cFreeEnergy]

end TTLib.Theories.FreeEnergy
