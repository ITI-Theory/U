/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.Complex.ExponentialBounds
import TTLib.Core.Claims

/-!
# Physics: the zoom physics already has, the running of α (ISS-176)

The Zoom chapter found the programme's equal steps refuted by the dial and named the repair: a step that depends on
the level, a flow with a beta function. Physics' best-measured example is the fine-structure constant. Proved here:

* `cFlow`: the one-loop solution `α(L) = 1 / (1/α₀ - b L)`, `L = ln(μ/μ₀)`, solves `dα/dL = b α²`: the inverse
  coupling runs linearly in the logarithm of the scale, with a slope `b` set by the charged particles lighter than the
  scale (each charged lepton adds `2/(3π)`): the step depends on the level, through thresholds.
* `cLeptons`: the three charged leptons' leading-log share of the running from their masses to the Z,
  `(2/(3π)) ln(M_Z³/(m_e m_μ m_τ))`, lies between 4.7 and 4.9 (PDG masses, in MeV): about half of the measured fall
  of `1/α` from 137.036 to 127.951.
-/

namespace TTLib.Books.Physics.Running

open Real TTLib

/-- The one-loop coupling at log-scale `L`. -/
noncomputable def alpha (a0 b L : ℝ) : ℝ := (1 / a0 - b * L)⁻¹

theorem flow {a0 b L : ℝ} (h : 1 / a0 - b * L ≠ 0) :
    HasDerivAt (alpha a0 b) (b * alpha a0 b L ^ 2) L := by
  have hl : HasDerivAt (fun L => 1 / a0 - b * L) (-(b * 1)) L :=
    (HasDerivAt.const_mul b (hasDerivAt_id L)).const_sub (1 / a0)
  have := hl.inv h
  have e : b * alpha a0 b L ^ 2 = - -(b * 1) / (1 / a0 - b * L) ^ 2 := by
    unfold alpha; rw [inv_pow]; ring
  rw [e]
  exact this

/-- PDG masses (MeV): the Z, the electron, the muon, the tau. -/
def mZ : ℚ := 91187.6
def mE : ℚ := 0.51099895
def mMu : ℚ := 105.6583755
def mTau : ℚ := 1776.86

/-- The product whose logarithm is the leptons' summed `ln(M_Z/m)`. -/
def prodRatio : ℚ := mZ ^ 3 / (mE * mMu * mTau)

theorem exp_bounds_45 : exp 45 < ((prodRatio : ℚ) : ℝ) ^ 2 := by
  have h1 : exp 1 < 2.7182818286 := Real.exp_one_lt_d9
  have h : exp 45 = exp 1 ^ 45 := by rw [← Real.exp_nat_mul]; norm_num
  rw [h]
  calc exp 1 ^ 45 < (2.7182818286 : ℝ) ^ 45 := by
        exact pow_lt_pow_left₀ h1 (Real.exp_pos 1).le (by norm_num)
    _ < ((prodRatio : ℚ) : ℝ) ^ 2 := by norm_num [prodRatio, mZ, mE, mMu, mTau]

theorem exp_bounds_23 : ((prodRatio : ℚ) : ℝ) < exp 23 := by
  have h1 : 2.7182818283 < exp 1 := Real.exp_one_gt_d9
  have h : exp 23 = exp 1 ^ 23 := by rw [← Real.exp_nat_mul]; norm_num
  rw [h]
  calc ((prodRatio : ℚ) : ℝ) < (2.7182818283 : ℝ) ^ 23 := by norm_num [prodRatio, mZ, mE, mMu, mTau]
    _ < exp 1 ^ 23 := pow_lt_pow_left₀ h1 (by norm_num) (by norm_num)

theorem pos : (0 : ℝ) < ((prodRatio : ℚ) : ℝ) := by norm_num [prodRatio, mZ, mE, mMu, mTau]

theorem log_bounds : 22.5 < log ((prodRatio : ℚ) : ℝ) ∧ log ((prodRatio : ℚ) : ℝ) < 23 := by
  constructor
  · have h := (Real.lt_log_iff_exp_lt (pow_pos pos 2)).mpr exp_bounds_45
    rw [Real.log_pow] at h
    push_cast at h
    linarith
  · exact (Real.log_lt_iff_lt_exp pos).mpr exp_bounds_23

/-- The leptons' leading-log share of the fall of `1/α` to the Z. -/
noncomputable def leptonShift : ℝ := 2 / (3 * π) * log ((prodRatio : ℚ) : ℝ)

theorem lepton_shift : 4.7 < leptonShift ∧ leptonShift < 4.9 := by
  obtain ⟨l1, l2⟩ := log_bounds
  have p1 := Real.pi_gt_d2
  have p2 := Real.pi_lt_d2
  unfold leptonShift
  have hπ : 0 < 3 * π := by positivity
  have e : 2 / (3 * π) * log ((prodRatio : ℚ) : ℝ) = (2 * log ((prodRatio : ℚ) : ℝ)) / (3 * π) := by ring
  rw [e]
  constructor
  · rw [lt_div_iff₀ hπ]; linarith
  · rw [div_lt_iff₀ hπ]; linarith

def cFlow : Claim where
  id := "Physics.alpha-flow"
  text := "The one-loop running α(L) = 1/(1/α₀ - bL), L the logarithm of the scale, solves dα/dL = bα²: the inverse \
    coupling runs linearly in the log of the scale, its slope set by the charged particles lighter than the scale."
  statement := ∀ a0 b L : ℝ, 1 / a0 - b * L ≠ 0 → HasDerivAt (alpha a0 b) (b * alpha a0 b L ^ 2) L

instance : Witness cFlow := .of fun _ _ _ h => flow h

def cLeptons : Claim where
  id := "Physics.alpha-leptons"
  text := "With PDG masses, the three charged leptons' leading-log share of the running to the Z, \
    (2/(3π)) ln(M_Z³/(m_e m_μ m_τ)), lies between 4.7 and 4.9: about half of 1/α's fall from 137.036 to 127.951."
  statement := 4.7 < leptonShift ∧ leptonShift < 4.9

instance : Witness cLeptons := .of lepton_shift

def claims : List Claim := [cFlow, cLeptons]

end TTLib.Books.Physics.Running
