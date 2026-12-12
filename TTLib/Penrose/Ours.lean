/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.Complex.RealDeriv
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Matrix.Normed
import Mathlib.Analysis.InnerProductSpace.Laplacian
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Physlib.Relativity.CliffordAlgebra

/-!
# Penrose's equations: the rows we prove or state ourselves (TTLib)

The author, 12 Dec 2026: "we know we cant do all the penrose proofs, but can still implement most of it". Two kinds:

* **Proved here** (`TTLib.PenroseInLean`'s grade `ours`, or `proved` when a library theorem does the work): Boltzmann's
  entropy from Gibbs's, Born's density normalised, a Bell state normalised and entangled, a pure state a density
  matrix of unit trace, Bekenstein-Hawking's entropy as a quarter of the area in Planck units, the Cauchy-Riemann
  equations from a complex derivative.
* **Stated here** (grade `stated`): typed definitions of the equation, checked for well-formedness by Lean, with no
  theorem about them yet: the gauge covariant derivative and curvature, the Yang-Mills Lagrangian, the Dirac operator
  on Physlib's γ matrices, the Schrödinger-Newton system, the slow-roll Friedmann equation, Penrose's
  objective-reduction time (a conjecture), the tensor transformation law, the Poincaré disc's line element, twistor
  incidence and the twistor norm.

General relativity is left to Physlib (its gravity branch, being merged: ISSUES.md ISS-178).
-/

namespace TTLib.PenroseOurs

open Real Complex MeasureTheory Matrix
open scoped ComplexOrder

-- Matrix-valued fields are differentiated in the entrywise sup norm (any norm gives the same derivative).
attribute [local instance] Matrix.normedAddCommGroup Matrix.normedSpace

/-! ## Proved -/

/-- The Gibbs entropy of a distribution on `n` states, in units of Boltzmann's constant. -/
noncomputable def gibbs {n : ℕ} (p : Fin n → ℝ) : ℝ := -∑ i, p i * Real.log (p i)

/-- 27.3: Boltzmann's `S = k log Ω`: the Gibbs entropy of `Ω` equally likely states is `log Ω`. -/
theorem boltzmann {n : ℕ} (hn : 0 < n) : gibbs (fun _ : Fin n => (1 : ℝ) / n) = Real.log n := by
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  simp only [gibbs, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, one_div, Real.log_inv]
  field_simp

/-- 21.9: Born's density `|ψ|² / ∫|ψ|²` integrates to one (whenever the normalising integral is not zero). -/
theorem born_normalised {α : Type*} [MeasurableSpace α] (μ : Measure α) (ψ : α → ℂ)
    (h : ∫ x, ‖ψ x‖ ^ 2 ∂μ ≠ 0) : ∫ x, ‖ψ x‖ ^ 2 / (∫ y, ‖ψ y‖ ^ 2 ∂μ) ∂μ = 1 := by
  rw [integral_div]; exact div_self h

/-- The Bell state `|Φ⁺⟩ = (|00⟩ + |11⟩)/√2`, as amplitudes on two qubits' basis states. -/
noncomputable def bell : Fin 2 × Fin 2 → ℂ := fun ij => if ij.1 = ij.2 then ((Real.sqrt 2)⁻¹ : ℝ) else 0

/-- 23.4: the Bell state is normalised. -/
theorem bell_normalised : ∑ ij, ‖bell ij‖ ^ 2 = 1 := by
  simp only [Fintype.sum_prod_type, Fin.sum_univ_two, bell]
  simp only [Fin.isValue, ↓reduceIte, zero_ne_one, one_ne_zero, norm_zero,
    ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, add_zero, zero_add, Complex.norm_real, norm_inv,
    Real.norm_eq_abs, inv_pow, sq_abs, Real.sq_sqrt (show (0 : ℝ) ≤ 2 by norm_num)]
  norm_num

/-- 23.4: and entangled: it is not a product of one qubit's state and the other's. -/
theorem bell_entangled : ¬ ∃ a b : Fin 2 → ℂ, ∀ i j, bell (i, j) = a i * b j := by
  rintro ⟨a, b, h⟩
  have hs : ((Real.sqrt 2)⁻¹ : ℝ) ≠ 0 := inv_ne_zero (Real.sqrt_ne_zero'.mpr (by norm_num))
  have h00 := h 0 0
  have h11 := h 1 1
  have h01 := h 0 1
  simp only [bell, ↓reduceIte, Fin.isValue, zero_ne_one] at h00 h11 h01
  have hc : ((((Real.sqrt 2)⁻¹ : ℝ) : ℂ)) ≠ 0 := by exact_mod_cast hs
  rcases mul_eq_zero.mp h01.symm with ha | hb
  · rw [ha, zero_mul] at h00; exact hc h00
  · rw [hb, mul_zero] at h11; exact hc h11

/-- A density matrix: positive semi-definite, trace one. -/
def IsDensity {n : Type*} [Fintype n] (ρ : Matrix n n ℂ) : Prop := ρ.PosSemidef ∧ ρ.trace = 1

/-- 29.3: a normalised pure state `|ψ⟩⟨ψ|` is a density matrix: positive, with unit trace. -/
theorem pure_density {n : Type*} [Fintype n] (ψ : n → ℂ) (h : ∑ i, ‖ψ i‖ ^ 2 = 1) :
    IsDensity (vecMulVec ψ (star ψ)) := by
  refine ⟨posSemidef_vecMulVec_self_star ψ, ?_⟩
  simp only [trace, diag, vecMulVec_apply, Pi.star_apply]
  have : ∀ i, ψ i * star (ψ i) = ((‖ψ i‖ ^ 2 : ℝ) : ℂ) := fun i => by
    rw [RCLike.star_def, Complex.mul_conj, Complex.normSq_eq_norm_sq]
  simp only [this]
  exact_mod_cast h

/-- 27.10: Bekenstein-Hawking's entropy `S = k c³ A / (4 G ħ)` is a quarter of the area in Planck areas `ħG/c³`. -/
theorem bh_quarter_area {k c A G ħ : ℝ} (hc : c ≠ 0) (hG : G ≠ 0) (hħ : ħ ≠ 0) :
    k * c ^ 3 * A / (4 * G * ħ) = k * (A / (ħ * G / c ^ 3)) / 4 := by
  field_simp

/-- 10.5: the Cauchy-Riemann equations, in complex form: a complex derivative `f'` is the derivative along the real
    axis, and `f' · i` along the imaginary axis, so `∂f/∂y = i ∂f/∂x`. -/
theorem cauchy_riemann {f : ℂ → ℂ} {f' z : ℂ} (hf : HasDerivAt f f' z) :
    HasDerivAt (fun t : ℝ => f (z + t)) f' 0 ∧ HasDerivAt (fun t : ℝ => f (z + t * I)) (f' * I) 0 := by
  constructor
  · have hlin : HasDerivAt (fun w : ℂ => z + w) 1 0 := by
      simpa using HasDerivAt.const_add z (hasDerivAt_id (0 : ℂ))
    have he : HasDerivAt (fun w : ℂ => f (z + w)) f' ((0 : ℝ) : ℂ) := by
      rw [Complex.ofReal_zero]
      have h := HasDerivAt.comp (0 : ℂ) (by simpa using hf : HasDerivAt f f' (z + 0)) hlin
      rw [mul_one] at h
      exact h
    exact HasDerivAt.comp_ofReal he
  · have hlin : HasDerivAt (fun w : ℂ => z + w * I) I 0 := by
      simpa using HasDerivAt.const_add z (HasDerivAt.mul_const (hasDerivAt_id (0 : ℂ)) I)
    have he : HasDerivAt (fun w : ℂ => f (z + w * I)) (f' * I) ((0 : ℝ) : ℂ) := by
      rw [Complex.ofReal_zero]
      exact HasDerivAt.comp (0 : ℂ) (by simpa using hf : HasDerivAt f f' (z + 0 * I)) hlin
    exact HasDerivAt.comp_ofReal he

/-! ## Stated -/

/-- Spacetime coordinates. -/
abbrev X := Fin 4 → ℝ

/-- The partial derivative along coordinate `μ`. -/
noncomputable def partialAt {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] (f : X → E) (μ : Fin 4) (x : X) : E :=
  fderiv ℝ f x (Pi.single μ 1)

/-- 15.8: the gauge covariant derivative `D_μ ψ = ∂_μ ψ + A_μ ψ`, for a matrix-valued gauge potential. -/
noncomputable def covDeriv {n : ℕ} (A : X → Fin 4 → Matrix (Fin n) (Fin n) ℂ) (ψ : X → Fin n → ℂ) (μ : Fin 4) (x : X) :
    Fin n → ℂ :=
  partialAt ψ μ x + A x μ *ᵥ ψ x

/-- 15.8: the gauge curvature `F_μν = ∂_μ A_ν - ∂_ν A_μ + [A_μ, A_ν]`. -/
noncomputable def gaugeCurvature {n : ℕ} (A : X → Fin 4 → Matrix (Fin n) (Fin n) ℂ) (μ ν : Fin 4) (x : X) :
    Matrix (Fin n) (Fin n) ℂ :=
  partialAt (fun y => A y ν) μ x - partialAt (fun y => A y μ) ν x + (A x μ * A x ν - A x ν * A x μ)

/-- The Minkowski metric's diagonal, signature (+, -, -, -). -/
def eta (μ : Fin 4) : ℝ := if μ = 0 then 1 else -1

/-- 25.7: the Yang-Mills Lagrangian density `-¼ tr F_μν F^μν`. -/
noncomputable def yangMills {n : ℕ} (A : X → Fin 4 → Matrix (Fin n) (Fin n) ℂ) (x : X) : ℂ :=
  -(1 / 4) * ∑ μ, ∑ ν, ((eta μ * eta ν : ℝ) : ℂ) * (gaugeCurvature A μ ν x * gaugeCurvature A μ ν x).trace

/-- 24.7: the Dirac equation `(iħ γ^μ ∂_μ - mc) ψ = 0`, on Physlib's γ matrices. -/
def DiracEq (ħ m c : ℝ) (ψ : X → Fin 4 → ℂ) : Prop :=
  ∀ x, (∑ μ, (I * ħ) • (spaceTime.γ μ *ᵥ partialAt ψ μ x)) - ((m * c : ℝ) : ℂ) • ψ x = 0

/-- 30.11: the Schrödinger-Newton system: `iħ ∂_t ψ = (-ħ²/2m ∇² + m Φ) ψ` with `∇² Φ = 4πGm|ψ|²`. -/
def SchrodingerNewton (ħ m G : ℝ) (ψ : ℝ → EuclideanSpace ℝ (Fin 3) → ℂ) (Φ : ℝ → EuclideanSpace ℝ (Fin 3) → ℝ) :
    Prop :=
  (∀ t r, I * ħ * deriv (fun s => ψ s r) t =
    -((ħ ^ 2 / (2 * m) : ℝ) : ℂ) * InnerProductSpace.laplacianWithin (ψ t) Set.univ r + ((m * Φ t r : ℝ) : ℂ) * ψ t r) ∧
  ∀ t r, InnerProductSpace.laplacianWithin (Φ t) Set.univ r = 4 * π * G * m * ‖ψ t r‖ ^ 2

/-- 28.4: the slow-roll Friedmann equation `H² ≃ (8πG/3) V(φ)`: the expansion rate driven by the inflaton's potential. -/
def SlowRoll (G : ℝ) (H : ℝ → ℝ) (V : ℝ → ℝ) (φ : ℝ → ℝ) : Prop := ∀ t, H t ^ 2 = 8 * π * G / 3 * V (φ t)

/-- 30.11: Penrose's objective-reduction time `τ ≈ ħ / E_G` (a conjecture, stated as a definition). -/
noncomputable def reductionTime (ħ EG : ℝ) : ℝ := ħ / EG

/-- 12.8: the tensor transformation law for a (1,1) tensor, `T'^a_b = (∂x'^a/∂x^c)(∂x^d/∂x'^b) T^c_d`, with `J` the
    coordinate change's Jacobian. -/
noncomputable def transform {n : ℕ} (J : Matrix (Fin n) (Fin n) ℝ) (T : Matrix (Fin n) (Fin n) ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  J * T * J⁻¹

/-- 2.4: the Poincaré disc's line element `ds² = 4|dz|² / (1 - |z|²)²` at a point `z` of the disc, on a tangent `dz`. -/
noncomputable def poincare (z dz : ℂ) : ℝ := 4 * ‖dz‖ ^ 2 / (1 - ‖z‖ ^ 2) ^ 2

/-- 33.2: twistor incidence `ω^A = i x^{AA'} π_{A'}`, a spacetime point as a 2×2 matrix. -/
def incident (x : Matrix (Fin 2) (Fin 2) ℂ) (ω p : Fin 2 → ℂ) : Prop := ω = I • (x *ᵥ p)

/-- 33.5: the twistor norm `Z^α Z̄_α = ω^A π̄_A + π_{A'} ω̄^{A'}`. -/
noncomputable def twistorNorm (ω p : Fin 2 → ℂ) : ℂ := ∑ i, (ω i * star (p i) + p i * star (ω i))

end TTLib.PenroseOurs
