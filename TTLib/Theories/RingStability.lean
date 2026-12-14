/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring
import Mathlib.Data.Real.Basic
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
