/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.LimbicGain

/-!
# Learned fear, learned safety: the mirror and what breaks it (the Neuroscience volume)

In the repaired eight-mechanism model (`LimbicGain`) the safety valley is the mirror of fear's. Learned safety, in
the neuroscience of learning, is a separate association from learned fear and can fail on its own (impaired fear
inhibition in post-traumatic stress disorder). What the model can and cannot express of that:

* `tstep_neg`: the model's step commutes with reflection, `step (-e) = -(step e)`, for every gain and step size;
* `mirror_trajectory`: so the mirror of every trajectory is a trajectory, and every valley has a mirror valley of the
  same depth;
* `hebb_mirror`: a Hebbian change of the couplings, `η f fᵀ`, is the same for a pattern and its mirror: learning by
  couplings deepens fear and safety alike;
* `bias_breaks_mirror`: with a constant bias `b` in the step, the reflection property holds only if `b = 0`: a bias,
  a learned pull towards one profile, is what lets fear and safety differ.
-/

namespace TTLib.Theories.Learning

open Finset TTLib EightMechanisms LimbicGain

theorem tstep_neg (g dt : ℝ) (e : Fin 8 → ℝ) : tstep g dt (-e) = -(tstep g dt e) := by
  funext i
  simp only [tstep, Pi.neg_apply, mul_neg, Real.tanh_neg, sum_neg_distrib]
  ring

theorem mirror_trajectory (g dt : ℝ) (e : Fin 8 → ℝ) (n : ℕ) :
    (tstep g dt)^[n] (-e) = -((tstep g dt)^[n] e) := by
  induction n generalizing e with
  | zero => rfl
  | succ n ih => rw [Function.iterate_succ_apply, Function.iterate_succ_apply, tstep_neg, ih]

theorem hebb_mirror (η : ℝ) (f : Fin 8 → ℝ) :
    (fun i j => η * f i * f j) = (fun i j => η * (-f) i * (-f) j) := by
  funext i j
  simp only [Pi.neg_apply]
  ring

/-- The step with a constant bias `b`: `e ↦ e + dt (-e + W8 tanh(g e) + b)`. -/
noncomputable def bstep (g dt : ℝ) (b e : Fin 8 → ℝ) : Fin 8 → ℝ :=
  fun i => tstep g dt e i + dt * b i

theorem bias_breaks_mirror {g dt : ℝ} (hdt : dt ≠ 0) (b : Fin 8 → ℝ) :
    (∀ e, bstep g dt b (-e) = -(bstep g dt b e)) ↔ b = 0 := by
  constructor
  · intro h
    have h0 := congrFun (h 0) 
    funext i
    have := h0 i
    simp only [bstep, neg_zero, Pi.neg_apply, tstep, Pi.zero_apply, mul_zero, Real.tanh_zero, sum_const_zero,
      add_zero, neg_add_rev] at this
    have : dt * b i = 0 := by linarith
    simpa [hdt] using this
  · rintro rfl e
    funext i
    simp only [bstep, Pi.zero_apply, mul_zero, add_zero, tstep_neg, Pi.neg_apply]

def cMirror : Claim where
  id := "Learning.mirror"
  text := "In the repaired eight-mechanism model the mirror of every trajectory is a trajectory, for every gain and \
    step: every valley, fear's included, has a mirror valley of the same depth (safety)."
  statement := ∀ (g dt : ℝ) (e : Fin 8 → ℝ) (n : ℕ), (tstep g dt)^[n] (-e) = -((tstep g dt)^[n] e)

instance : Witness cMirror := .of mirror_trajectory

def cBias : Claim where
  id := "Learning.bias-breaks-mirror"
  text := "Hebbian learning of couplings is blind to the mirror (eta f f^T is the same for f and -f); a constant bias \
    in the step keeps the mirror only if it is zero: a learned pull towards one profile is what lets learned fear and \
    learned safety differ."
  statement := (∀ (η : ℝ) (f : Fin 8 → ℝ), (fun i j => η * f i * f j) = (fun i j => η * (-f) i * (-f) j)) ∧
    ∀ (g dt : ℝ), dt ≠ 0 → ∀ b : Fin 8 → ℝ, (∀ e, bstep g dt b (-e) = -(bstep g dt b e)) ↔ b = 0

instance : Witness cBias := .of ⟨hebb_mirror, fun _ _ hdt b => bias_breaks_mirror hdt b⟩

def claims : List Claim := [cMirror, cBias]

end TTLib.Theories.Learning
