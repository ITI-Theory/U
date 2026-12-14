/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring
import Mathlib.Data.Real.Basic
import Mathlib.Analysis.Complex.Trigonometric
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Complex.Log
import TTLib.Core.Claims

/-!
# Ring stability of car-following models: the full velocity difference criterion (ISS-176, Complex Systems)

The full velocity difference model (Jiang, Wu and Zhu 2001), dv_n/dt = a (V(h_n) - v_n) + l (v_{n+1} - v_n), on a ring
of N cars: a ring mode with phase step theta, c = 1 - cos theta and s = sin theta (so s^2 = c (2 - c)), has the
characteristic equation z^2 + z (a + l (1 - e^{i theta})) - a V' (e^{i theta} - 1) = 0. At the stability boundary z = i
omega its real and imaginary parts read -omega^2 + omega l s + a V' c = 0 and omega (a + l c) - a V' s = 0. Eliminating
omega gives the criterion used by `crowd_fvd.py` (derived by hand on 14 Dec): a V' (2 - c) = a^2 + a l (2 + c) +
2 l^2 c. Checked here, so the derivation's algebra rests on the kernel, not on the night it was done. Its two
specialisations are the chapter's optimal velocity criterion (l = 0: V' (2 - c) = a, that is 2 V' cos^2 (theta/2) = a)
and the model's known long-wave criterion (c = 0: V' = a/2 + l).
-/

namespace TTLib.Theories.RingStability

/-- The boundary of the full velocity difference model's ring stability, from the real and imaginary parts. -/
theorem fvd_boundary (a l V' c s ω : ℝ) (hs2 : s ^ 2 = c * (2 - c))
    (hre : -ω ^ 2 + ω * l * s + a * V' * c = 0) (him : ω * (a + l * c) - a * V' * s = 0)
    (haV : a * V' ≠ 0) (hc : c ≠ 0) :
    a * V' * (2 - c) = a ^ 2 + a * l * (2 + c) + 2 * l ^ 2 * c := by
  have hP : ω * (a + l * c) = a * V' * s := by linear_combination him
  have h1 : a * V' * (-(a * V') * s ^ 2 + l * s ^ 2 * (a + l * c) + c * (a + l * c) ^ 2) = 0 := by
    have h2 : (-ω ^ 2 + ω * l * s + a * V' * c) * (a + l * c) ^ 2 = 0 := by rw [hre]; ring
    linear_combination h2 + (ω * (a + l * c) + a * V' * s - l * s * (a + l * c)) * hP
  have hX : -(a * V') * s ^ 2 + l * s ^ 2 * (a + l * c) + c * (a + l * c) ^ 2 = 0 :=
    (mul_eq_zero.mp h1).resolve_left haV
  have hY : c * (-(a * V') * (2 - c) + l * (2 - c) * (a + l * c) + (a + l * c) ^ 2) = 0 := by
    linear_combination hX - (-(a * V') + l * (a + l * c)) * hs2
  have hZ := (mul_eq_zero.mp hY).resolve_left hc
  linear_combination -hZ

/-- At l = 0 the criterion is the optimal velocity model's: V' (2 - c) = a. -/
theorem fvd_boundary_ov (a V' c : ℝ) (ha : a ≠ 0)
    (h : a * V' * (2 - c) = a ^ 2 + a * 0 * (2 + c) + 2 * 0 ^ 2 * c) : V' * (2 - c) = a := by
  have : a * (V' * (2 - c) - a) = 0 := by linear_combination h
  linear_combination (mul_eq_zero.mp this).resolve_left ha

/-- On a long ring (c = 0) the criterion is the model's known V' = a/2 + l. -/
theorem fvd_boundary_long (a l V' : ℝ) (ha : a ≠ 0)
    (h : a * V' * (2 - 0) = a ^ 2 + a * l * (2 + 0) + 2 * l ^ 2 * 0) : V' = a / 2 + l := by
  have : a * (2 * V' - a - 2 * l) = 0 := by linear_combination h
  have h2 := (mul_eq_zero.mp this).resolve_left ha
  linear_combination h2 / 2

/-- The delayed first-order ring (a walker's speed set by the gap a reaction time tau earlier, slope V'): at the
stability boundary z = i omega of the characteristic equation i omega = V' (e^{i theta} - 1) e^{-i omega tau}, the
frequency is fixed by the modulus: omega = 2 V' sin (theta / 2). -/
theorem delay_boundary_modulus (V' θ ω τ : ℝ) (hV : 0 < V') (hω : 0 < ω) (hθ : 0 < θ) (hθ2 : θ < 2 * Real.pi)
    (h : Complex.I * ω = V' * (Complex.exp (Complex.I * θ) - 1) * Complex.exp (-(Complex.I * ω * τ))) :
    ω = 2 * V' * Real.sin (θ / 2) := by
  have hn := congrArg (‖·‖) h
  simp only [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs] at hn
  have he : ‖Complex.exp (-(Complex.I * ω * τ))‖ = 1 := by
    rw [Complex.norm_exp]; simp
  rw [he, mul_one, Complex.norm_exp_I_mul_ofReal_sub_one, Real.norm_eq_abs] at hn
  have hs : 0 < Real.sin (θ / 2) := Real.sin_pos_of_pos_of_lt_pi (by linarith) (by linarith)
  rw [abs_of_pos hω, abs_of_pos hV, abs_of_pos (by linarith)] at hn
  linarith

/-- With the phase condition omega tau = theta / 2, the modulus gives the criterion V' tau = theta / (4 sin (theta/2))
(one half on a long ring). -/
theorem delay_boundary (V' θ ω τ : ℝ) (hs : 0 < Real.sin (θ / 2)) (hmod : ω = 2 * V' * Real.sin (θ / 2))
    (hph : ω * τ = θ / 2) : V' * τ = θ / (4 * Real.sin (θ / 2)) := by
  rw [eq_div_iff (by positivity)]
  rw [hmod] at hph
  linarith

section
open Complex

/-- e^{i theta} - 1 = 2 i sin(theta/2) e^{i theta/2}. -/
theorem exp_sub_one_eq (θ : ℝ) :
    exp (I * θ) - 1 = 2 * I * (Real.sin (θ / 2) : ℂ) * exp (I * (θ / 2 : ℝ)) := by
  have hs : (Real.sin (θ / 2) : ℂ) = Complex.sin ((θ / 2 : ℝ) : ℂ) := by push_cast; rfl
  rw [hs, Complex.sin]
  have h2 : exp (I * θ) = exp (I * (θ / 2 : ℝ)) * exp (I * (θ / 2 : ℝ)) := by
    rw [← Complex.exp_add]; congr 1; push_cast; ring
  have h3 : exp (-((θ / 2 : ℝ) : ℂ) * I) * exp (I * (θ / 2 : ℝ)) = 1 := by
    rw [← Complex.exp_add]; ring_nf; simp
  rw [h2]
  have h4 : ((θ / 2 : ℝ) : ℂ) * I = I * (θ / 2 : ℝ) := by ring
  rw [h4]
  linear_combination h3 + (exp (I * (θ / 2 : ℝ)) ^ 2 - exp (-((θ / 2 : ℝ) : ℂ) * I) * exp (I * (θ / 2 : ℝ))) * I_sq

/-- The phase step: at the boundary, omega tau = theta/2 - 2 pi k for an integer k. -/
theorem delay_boundary_phase (V' θ ω τ : ℝ) (hω : ω = 2 * V' * Real.sin (θ / 2)) (hω0 : ω ≠ 0)
    (h : I * ω = V' * (exp (I * θ) - 1) * exp (-(I * ω * τ))) :
    ∃ k : ℤ, ω * τ = θ / 2 - 2 * Real.pi * k := by
  rw [exp_sub_one_eq] at h
  have hE : (V' : ℂ) * (2 * I * (Real.sin (θ / 2) : ℂ) * exp (I * (θ / 2 : ℝ))) * exp (-(I * ω * τ)) =
      I * ω * exp (I * ((θ / 2 - ω * τ : ℝ) : ℂ)) := by
    have : I * ((θ / 2 - ω * τ : ℝ) : ℂ) = I * (θ / 2 : ℝ) + -(I * ω * τ) := by push_cast; ring
    rw [this, Complex.exp_add, hω]; push_cast; ring
  have h1 : I * ω * exp (I * ((θ / 2 - ω * τ : ℝ) : ℂ)) = I * ω := by rw [← hE, ← h]
  have hI : I * (ω : ℂ) ≠ 0 := mul_ne_zero I_ne_zero (by exact_mod_cast hω0)
  have h2 : exp (I * ((θ / 2 - ω * τ : ℝ) : ℂ)) = 1 := (mul_eq_left₀ hI).mp h1
  obtain ⟨k, hk⟩ := Complex.exp_eq_one_iff.mp h2
  refine ⟨k, ?_⟩
  have := congrArg Complex.im hk
  simp at this
  linarith

end

/-- The whole boundary: every crossing has V' tau = (theta/2 + 2 pi m) / (2 sin(theta/2)) for a natural m, so the first
(m = 0) is the criterion V' tau = theta / (4 sin(theta/2)) and no crossing comes earlier. -/
theorem delay_boundary_full (V' θ ω τ : ℝ) (hV : 0 < V') (hω : 0 < ω) (hτ : 0 < τ) (hθ : 0 < θ)
    (hθ2 : θ < 2 * Real.pi)
    (h : Complex.I * ω = V' * (Complex.exp (Complex.I * θ) - 1) * Complex.exp (-(Complex.I * ω * τ))) :
    ∃ m : ℕ, V' * τ = (θ / 2 + 2 * Real.pi * m) / (2 * Real.sin (θ / 2)) := by
  have hmod := delay_boundary_modulus V' θ ω τ hV hω hθ hθ2 h
  have hs : 0 < Real.sin (θ / 2) := Real.sin_pos_of_pos_of_lt_pi (by linarith) (by linarith)
  obtain ⟨k, hk⟩ := delay_boundary_phase V' θ ω τ hmod hω.ne' h
  have hpos : 0 < ω * τ := mul_pos hω hτ
  have hk0 : k ≤ 0 := by
    by_contra hc
    have h1 : (1 : ℝ) ≤ k := by exact_mod_cast (show (1 : ℤ) ≤ k by omega)
    nlinarith [Real.pi_pos]
  refine ⟨(-k).toNat, ?_⟩
  have hm : (((-k).toNat : ℕ) : ℝ) = -(k : ℝ) := by
    rw [show (((-k).toNat : ℕ) : ℝ) = (((-k).toNat : ℤ) : ℝ) by norm_cast, Int.toNat_of_nonneg (by omega)]
    push_cast; ring
  rw [hm, eq_div_iff (by positivity)]
  rw [hmod] at hk
  linarith

def cDelay : Claim where
  id := "RingStability.delay-boundary"
  text := "The delayed first-order ring's stability boundary, from its characteristic equation alone: every crossing \
    has V' tau = (theta/2 + 2 pi m) / (2 sin(theta/2)) for a natural m, so the first is V' tau = theta / \
    (4 sin(theta/2)), the criterion used in the single-file reaction-time test."
  statement := ∀ (V' θ ω τ : ℝ), 0 < V' → 0 < ω → 0 < τ → 0 < θ → θ < 2 * Real.pi →
    Complex.I * ω = V' * (Complex.exp (Complex.I * θ) - 1) * Complex.exp (-(Complex.I * ω * τ)) →
    ∃ m : ℕ, V' * τ = (θ / 2 + 2 * Real.pi * m) / (2 * Real.sin (θ / 2))

instance : Witness cDelay := .of delay_boundary_full

def cBoundary : Claim where
  id := "RingStability.fvd-boundary"
  text := "The full velocity difference model's ring stability boundary, eliminated from the real and imaginary parts \
    of its characteristic equation: a V' (2 - c) = a^2 + a l (2 + c) + 2 l^2 c (the criterion used in the single-file \
    tests), with the optimal velocity criterion at l = 0 and V' = a/2 + l on a long ring."
  statement := ∀ (a l V' c s ω : ℝ), s ^ 2 = c * (2 - c) → -ω ^ 2 + ω * l * s + a * V' * c = 0 →
    ω * (a + l * c) - a * V' * s = 0 → a * V' ≠ 0 → c ≠ 0 →
    a * V' * (2 - c) = a ^ 2 + a * l * (2 + c) + 2 * l ^ 2 * c

instance : Witness cBoundary := .of fvd_boundary

end TTLib.Theories.RingStability
