/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Chapters.Method
import TTLib.Papers.P1
import Mathlib.LinearAlgebra.Matrix.ToLinearEquiv
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic

/-!
# P3's other registered rows: COID-PROP-1 and COID-RG-5

P3 §10.3 registers three rows; `COID-ENG-2` is in `TTLib.Papers.P3`, its worked external example `COID-BS-HEAT-1` beside
it. Here the other two, the author's decision of 1 Dec 2026 ("both"), each as a `TTLib.Chapters.Method.Row`: the source
theorem proved, its premises checked in a target of the companion's, its negative control proved. The targets are
the programme's readings (interpretive); what the kernel holds is the mathematics of each transfer.

* `COID-PROP-1`, percept := propagator pole (P1's CO-ID-1, `SomaField.lean`). The source: a propagator
  (λI − W)⁻¹ has a pole where λI − W is singular, and every normal mode (an eigenvector) makes it so at its
  eigenvalue. The target: the companion's modes of `W8`; a percept is a mode whose amplitude is above threshold
  (`perceptible`), so every percept sits on a pole. The control: a coupling with no real normal mode (a rotation) has
  no real pole, so the same resolvent form gives nothing to perceive.
* `COID-RG-5`, therapy progression := renormalisation-group flow. The source: decimating the one-dimensional Ising
  chain maps its coupling t = tanh K to t² (Kadanoff's block step, exactly); its fixed points are 0 and 1, and below
  1 every coupling flows down towards 0 under repeated coarse-graining. The target: a coupling between two of the
  companion's states read at coarser and coarser time scales (an illustrative value, ½: the paper gives none). The
  control: above the fixed point the same map runs away, no flow to a fixed point ("no scale-consistent coupling
  flow", the row's own disconfirmation).
-/

namespace TTLib.Papers.P3Rows

open TTLib TTLib.Chapters.Method Matrix

/-! ## COID-PROP-1: percept := propagator pole -/

/-- A normal mode makes the resolvent singular at its eigenvalue: `det (μI − W) = 0` (a pole of (λI − W)⁻¹). -/
theorem mode_is_pole {n : ℕ} (W : Matrix (Fin n) (Fin n) ℝ) (μ : ℝ) (v : Fin n → ℝ) (hv : v ≠ 0)
    (h : W *ᵥ v = μ • v) : (μ • (1 : Matrix (Fin n) (Fin n) ℝ) - W).det = 0 := by
  rw [← Matrix.exists_mulVec_eq_zero_iff]
  refine ⟨v, hv, ?_⟩
  rw [Matrix.sub_mulVec, Matrix.smul_mulVec, Matrix.one_mulVec, h, sub_self]

/-- The control: a rotation has no real normal mode, so its resolvent has no real pole. -/
def rot : Matrix (Fin 2) (Fin 2) ℝ := !![0, -1; 1, 0]

theorem rot_no_pole (s : ℝ) : (s • (1 : Matrix (Fin 2) (Fin 2) ℝ) - rot).det ≠ 0 := by
  rw [Matrix.det_fin_two]
  simp [rot]
  nlinarith [sq_nonneg s]

/-- The companion's couplings as a matrix. -/
noncomputable def W8m : Matrix (Fin N8) (Fin N8) ℝ := W8

/-- The row, on the companion's couplings `W8`: every percept (a mode above threshold, `perceptible`) is a mode,
    and every mode sits on a pole of the somatic propagator. -/
def rowProp : Row where
  id := "COID-PROP-1"
  source := "the poles of a propagator (λI − W)⁻¹"
  target := "the companion's percepts: its normal modes above threshold (W8)"
  prediction := "Measurable spectral pole structure in mode responses: each perceived mode at a pole."
  disconfirmation := "No stable pole decomposition under repeated measurement."
  premises := ∀ i j, W8 i j = W8 j i
  conclusion := ∀ (μ : ℝ) (v : Fin N8 → ℝ), v ≠ 0 → W8m *ᵥ v = μ • v → (μ • (1 : Matrix (Fin N8) (Fin N8) ℝ) - W8m).det = 0
  transfer := fun _ μ v hv h => mode_is_pole _ μ v hv h
  control := ∀ s : ℝ, (s • (1 : Matrix (Fin 2) (Fin 2) ℝ) - rot).det ≠ 0
  controlHolds := rot_no_pole

/-- The target check: the companion's couplings are symmetric (so its modes, and the poles, are real). -/
instance : Row.Holds rowProp := ⟨W8_symm⟩

/-! ## COID-RG-5: therapy progression := renormalisation-group flow -/

/-- Kadanoff's block step for the 1D Ising chain, on t = tanh K: t ↦ t². -/
def block (t : ℝ) : ℝ := t ^ 2

/-- Its fixed points are 0 and 1. -/
theorem block_fixed (t : ℝ) : block t = t ↔ t = 0 ∨ t = 1 := by
  unfold block
  constructor
  · intro h
    have : t * (t - 1) = 0 := by nlinarith
    rcases mul_eq_zero.mp this with h0 | h1
    · exact Or.inl h0
    · exact Or.inr (by linarith)
  · rintro (rfl | rfl) <;> norm_num

/-- Below the fixed point 1 a coupling flows down under coarse-graining, and stays in [0, 1). -/
theorem block_flows_down (t : ℝ) (h0 : 0 ≤ t) (h1 : t < 1) : block t ≤ t ∧ 0 ≤ block t ∧ block t < 1 := by
  unfold block
  refine ⟨by nlinarith, sq_nonneg t, by nlinarith⟩

/-- The control: above the fixed point the same step runs away. -/
theorem block_runs_away : block 2 > 2 := by norm_num [block]

/-- The illustrative coupling (the paper gives none): ½. -/
noncomputable def tTherapy : ℝ := 1 / 2

def rowRG : Row where
  id := "COID-RG-5"
  source := "the renormalisation-group flow of the 1D Ising chain (t ↦ t², fixed points 0 and 1)"
  target := "a coupling between two of the companion's states, read at coarser time scales (illustrative t = ½)"
  prediction := "Scale-dependent coupling evolution with fixed-point classes: the coupling flows down towards 0."
  disconfirmation := "No scale-consistent coupling flow under repeated coarse-graining."
  premises := 0 ≤ tTherapy ∧ tTherapy < 1
  conclusion := (∀ t : ℝ, block t = t ↔ t = 0 ∨ t = 1) ∧
    (block tTherapy ≤ tTherapy ∧ 0 ≤ block tTherapy ∧ block tTherapy < 1)
  transfer := fun h => ⟨block_fixed, block_flows_down _ h.1 h.2⟩
  control := block 2 > 2
  controlHolds := block_runs_away

instance : Row.Holds rowRG := ⟨by norm_num [tTherapy], by norm_num [tTherapy]⟩

def claims : List Claim := rowProp.claims ++ rowRG.claims

#status claims

end TTLib.Papers.P3Rows
