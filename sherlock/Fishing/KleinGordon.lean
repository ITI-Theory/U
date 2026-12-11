/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib
import Method
import Fishing.Gravity

/-!
# Fishing, second catch: the time side of the master equation (USC; ISS-126)

The gravity catch (`Fishing.Gravity`) read the master equation in space. This one reads it in time,
from the same cheatsheet page (books/T-Theory/booklet/booklet_body.md, I and III). The
time-dependent form (∂ₜ²/v² - ∇² + k²)Φ = -J is the Klein-Gordon operator with mass k.

1. `dispersion`: a plane wave cos(px - ωt) solves it exactly when ω² = v²(p² + k²). The modes are
   real: nothing in the equation decays in time.
2. `rest_mode`: at p = 0 the field rings at ω = kv, which is the cheatsheet's own "ω² = v²k²" (III),
   read as the rest frequency, not a massless wave.
3. `kernel_not_mode`: the Somatic Memory Kernel K(τ) = K₀ e^{-τ/τₘ}, τₘ = 1/(kv) (I), is not a
   solution. `kernel_tachyonic`: it solves the equation with the opposite sign of k² (an imaginary
   mass). `kernel_relaxes`: it solves the first-order relaxation K' = -kv K. Decay in time needs a
   damping term γ∂ₜ (the telegraph equation), which the master equation does not have.
   `kernel_euclidean`: in imaginary time it is a solution: the kernel is the field's Euclidean correlation,
   right in a Euclidean (Osterwalder-Schrader) setting, wrong as a real-time memory.
4. `swapped`: the equation as written decays in space (the Yukawa response, from the gravity catch)
   and oscillates in time. The cheatsheet states the opposite twice: it writes the stationary form
   as Helmholtz (oscillating in space) and the memory kernel as a decay in time.

Not formalised: the massive retarded propagator. The standard result (e.g. Morse and Feshbach) is
δ(τ - r/v)/(4πr) plus a J₁ Bessel tail inside the light cone, with no factor e^{-kvτ}. The row
records it as cited, open.

5. The extension (the author, 9 Dec, ISS-130: C, both): with a damping term γ∂ₜ the rest mode
   e^{-γt/2}cos(Ωt) solves the equation (`damped_solves`) and fades within e^{-t/τₘ}, τₘ = 2/γ (`damped_envelope`).
   `kernel_critical`: at critical damping γ = 2kv the memory kernel e^{-kvt} is itself a mode, so the cheatsheet's
   τₘ = 1/(kv) is the damped τₘ = 2/γ exactly then.
6. `slowMode_solves`, `slowRate_bounds`, `slowRate_zero` (the author, 11 Dec, ISS-130: γ free): overdamped, the slow
   mode's memory time lies between γ/(2(kv)²) and γ/(kv)², and at k = 0 it is permanent. τₘ = 1/(kv) is the
   shortest, at critical damping.

Evidence labels: 1-6 `kernel-verified` statements about these functions. Which equation the programme means: both, the
author decided (9 Dec): the Euclidean reading for the field theory, the damped one for the body's real-time memory.
-/

open Real

namespace Fishing.KleinGordon

theorem dt (p ω x t : ℝ) :
    HasDerivAt (fun t => Real.cos (p * x - ω * t)) (ω * Real.sin (p * x - ω * t)) t := by
  have h : HasDerivAt (fun t => p * x - ω * t) (-(ω * 1)) t :=
    ((hasDerivAt_id' t).const_mul ω).const_sub (p * x)
  refine h.cos.congr_deriv ?_
  ring

theorem dt2 (p ω x t : ℝ) :
    HasDerivAt (fun t => ω * Real.sin (p * x - ω * t)) (-(ω ^ 2) * Real.cos (p * x - ω * t)) t := by
  have h : HasDerivAt (fun t => p * x - ω * t) (-(ω * 1)) t :=
    ((hasDerivAt_id' t).const_mul ω).const_sub (p * x)
  refine (h.sin.const_mul ω).congr_deriv ?_
  ring

theorem dx (p ω x t : ℝ) :
    HasDerivAt (fun x => Real.cos (p * x - ω * t)) (-(p * Real.sin (p * x - ω * t))) x := by
  have h : HasDerivAt (fun x => p * x - ω * t) (p * 1) x :=
    ((hasDerivAt_id' x).const_mul p).sub_const (ω * t)
  refine h.cos.congr_deriv ?_
  ring

theorem dx2 (p ω x t : ℝ) :
    HasDerivAt (fun x => -(p * Real.sin (p * x - ω * t))) (-(p ^ 2) * Real.cos (p * x - ω * t)) x := by
  have h : HasDerivAt (fun x => p * x - ω * t) (p * 1) x :=
    ((hasDerivAt_id' x).const_mul p).sub_const (ω * t)
  refine (h.sin.const_mul p).neg.congr_deriv ?_
  ring

/-- The operator on the plane wave, from its derivatives (`dt`, `dt2`, `dx`, `dx2`):
    (∂ₜ²/v² - ∂ₓ² + k²) cos(px - ωt) = (p² + k² - ω²/v²) cos(px - ωt). -/
theorem residual (v k p ω x t : ℝ) :
    (-(ω ^ 2) * Real.cos (p * x - ω * t)) / v ^ 2 - (-(p ^ 2) * Real.cos (p * x - ω * t))
      + k ^ 2 * Real.cos (p * x - ω * t)
      = (p ^ 2 + k ^ 2 - ω ^ 2 / v ^ 2) * Real.cos (p * x - ω * t) := by
  ring

/-- 1. The dispersion relation: the plane wave solves the equation everywhere iff ω² = v²(p² + k²). -/
theorem dispersion {v : ℝ} (hv : v ≠ 0) (k p ω : ℝ) :
    (∀ x t, (p ^ 2 + k ^ 2 - ω ^ 2 / v ^ 2) * Real.cos (p * x - ω * t) = 0) ↔
      ω ^ 2 = v ^ 2 * (p ^ 2 + k ^ 2) := by
  have hv2 : v ^ 2 ≠ 0 := pow_ne_zero 2 hv
  constructor
  · intro h
    have h0 := h 0 0
    rw [show p * 0 - ω * 0 = 0 by ring, Real.cos_zero, mul_one] at h0
    have e : ω ^ 2 / v ^ 2 = p ^ 2 + k ^ 2 := by linarith
    rw [div_eq_iff hv2] at e
    linear_combination e
  · intro h x t
    rw [h, mul_div_cancel_left₀ _ hv2, sub_self, zero_mul]

/-- 2. At rest (p = 0) the field rings at ω = kv: the cheatsheet's ω² = v²k². -/
theorem rest_mode {v : ℝ} (hv : v ≠ 0) (k : ℝ) :
    ∀ x t, ((0 : ℝ) ^ 2 + k ^ 2 - (k * v) ^ 2 / v ^ 2) * Real.cos (0 * x - (k * v) * t) = 0 :=
  (dispersion hv k 0 (k * v)).mpr (by ring)

/-- The Somatic Memory Kernel, with K₀ = 1 and τₘ = 1/(kv). -/
noncomputable def kernel (k v t : ℝ) : ℝ := Real.exp (-(k * v * t))

/-- 3a. The kernel relaxes: K' = -kv K, a first-order equation. -/
theorem kernel_relaxes (k v t : ℝ) : HasDerivAt (kernel k v) (-(k * v) * kernel k v t) t := by
  have h := (((hasDerivAt_id' t).const_mul (k * v)).neg).exp
  refine h.congr_deriv ?_
  simp only [kernel, Pi.neg_apply]
  ring

theorem kernel_d2 (k v t : ℝ) :
    HasDerivAt (fun t => -(k * v) * kernel k v t) ((k * v) ^ 2 * kernel k v t) t := by
  refine ((kernel_relaxes k v t).const_mul (-(k * v))).congr_deriv ?_
  ring

/-- 3b. It solves the master equation only with the opposite sign of k²: K''/v² - k² K = 0. -/
theorem kernel_tachyonic {v : ℝ} (hv : v ≠ 0) (k t : ℝ) :
    (k * v) ^ 2 * kernel k v t / v ^ 2 - k ^ 2 * kernel k v t = 0 := by
  field_simp
  ring

/-- 3d. The kernel is the field's Euclidean correlation: in imaginary time (τ = i t, so ∂ₜ² = -∂τ²) the
    operator becomes -∂τ²/v² + k², and e^{-kvτ} solves it: `kernel_tachyonic` is exactly that equation (up to
    sign). So e^{-τ/τₘ} is right as a Euclidean correlation (P14, the Osterwalder-Schrader setting) and wrong as a
    real-time memory (the cheatsheet, P10), where the field rings at ω = kv. -/
theorem kernel_euclidean {v : ℝ} (hv : v ≠ 0) (k t : ℝ) :
    -((k * v) ^ 2 * kernel k v t / v ^ 2) + k ^ 2 * kernel k v t = 0 := by
  linear_combination -(kernel_tachyonic hv k t)

/-- 3c. It is not a mode of the master equation as written: K''/v² + k² K = 2k² K ≠ 0. -/
theorem kernel_not_mode {k v : ℝ} (hk : k ≠ 0) (hv : v ≠ 0) (t : ℝ) :
    (k * v) ^ 2 * kernel k v t / v ^ 2 + k ^ 2 * kernel k v t ≠ 0 := by
  have e : (k * v) ^ 2 * kernel k v t / v ^ 2 + k ^ 2 * kernel k v t = 2 * k ^ 2 * kernel k v t := by
    linear_combination kernel_tachyonic hv k t
  rw [e]
  exact mul_ne_zero (mul_ne_zero two_ne_zero (pow_ne_zero 2 hk)) (Real.exp_pos _).ne'

/-! ## 5. The extension: damping (the author's decision, 9 Dec, ISS-130: C)

With a damping term γ∂ₜ the rest mode (p = 0) obeys φ'' + γφ' + (kv)²φ = 0. Its underdamped solution
φ(t) = e^{-γt/2} cos(Ωt), Ω² = (kv)² - γ²/4, fades as it rings, within the envelope e^{-t/τₘ}, τₘ = 2/γ. So a
real-time memory needs the damping term; the Euclidean reading (3d) needs none. Both are kept: the Euclidean for the
field theory (P14), the damped for the body's memory (P10). -/

/-- The damped rest mode and its first two derivatives. -/
noncomputable def damped (γ Ω t : ℝ) : ℝ := Real.exp (-(γ / 2) * t) * Real.cos (Ω * t)
noncomputable def damped' (γ Ω t : ℝ) : ℝ :=
  Real.exp (-(γ / 2) * t) * (-(γ / 2) * Real.cos (Ω * t) - Ω * Real.sin (Ω * t))
noncomputable def damped'' (γ Ω t : ℝ) : ℝ :=
  Real.exp (-(γ / 2) * t) * ((γ ^ 2 / 4 - Ω ^ 2) * Real.cos (Ω * t) + γ * Ω * Real.sin (Ω * t))

theorem hasDerivAt_envelope (γ t : ℝ) :
    HasDerivAt (fun t => Real.exp (-(γ / 2) * t)) (-(γ / 2) * Real.exp (-(γ / 2) * t)) t := by
  have := ((hasDerivAt_id' t).const_mul (-(γ / 2))).exp
  refine this.congr_deriv ?_
  ring

theorem damped_d1 (γ Ω t : ℝ) : HasDerivAt (damped γ Ω) (damped' γ Ω t) t := by
  have hc : HasDerivAt (fun t => Real.cos (Ω * t)) (-(Real.sin (Ω * t)) * Ω) t := by
    have := ((hasDerivAt_id' t).const_mul Ω).cos
    refine this.congr_deriv ?_
    ring
  have h := (hasDerivAt_envelope γ t).mul hc
  unfold damped
  refine h.congr_deriv ?_
  simp only [damped']
  ring

theorem damped_d2 (γ Ω t : ℝ) : HasDerivAt (damped' γ Ω) (damped'' γ Ω t) t := by
  have hc : HasDerivAt (fun t => Real.cos (Ω * t)) (-(Real.sin (Ω * t)) * Ω) t := by
    have := ((hasDerivAt_id' t).const_mul Ω).cos
    refine this.congr_deriv ?_
    ring
  have hs : HasDerivAt (fun t => Real.sin (Ω * t)) (Real.cos (Ω * t) * Ω) t := by
    have := ((hasDerivAt_id' t).const_mul Ω).sin
    refine this.congr_deriv ?_
    ring
  have hg : HasDerivAt (fun t => -(γ / 2) * Real.cos (Ω * t) - Ω * Real.sin (Ω * t))
      (-(γ / 2) * (-(Real.sin (Ω * t)) * Ω) - Ω * (Real.cos (Ω * t) * Ω)) t :=
    (hc.const_mul (-(γ / 2))).sub (hs.const_mul Ω)
  have h := (hasDerivAt_envelope γ t).mul hg
  unfold damped'
  refine h.congr_deriv ?_
  simp only [damped'']
  ring

/-- 5a. The damped rest mode solves φ'' + γφ' + (kv)²φ = 0 when Ω² = (kv)² - γ²/4. -/
theorem damped_solves (γ Ω k v t : ℝ) (h : Ω ^ 2 = (k * v) ^ 2 - γ ^ 2 / 4) :
    damped'' γ Ω t + γ * damped' γ Ω t + (k * v) ^ 2 * damped γ Ω t = 0 := by
  have e : (k * v) ^ 2 = Ω ^ 2 + γ ^ 2 / 4 := by linarith
  simp only [damped, damped', damped'']
  rw [e]
  ring

/-- 5b. It fades within the envelope e^{-γt/2} = e^{-t/τₘ}, τₘ = 2/γ: the memory timescale is set by the damping. -/
theorem damped_envelope (γ Ω t : ℝ) : |damped γ Ω t| ≤ Real.exp (-(γ / 2) * t) := by
  unfold damped
  rw [abs_mul, abs_of_pos (Real.exp_pos _)]
  exact mul_le_of_le_one_right (Real.exp_pos _).le (Real.abs_cos_le_one _)

/-- 5c. At critical damping γ = 2kv the damped rest mode is the memory kernel e^{-kvt}, and it solves
    φ'' + γφ' + (kv)²φ = 0: τₘ = 1/(kv) and τₘ = 2/γ agree exactly when γ = 2kv. -/
theorem kernel_critical (k v t : ℝ) :
    damped (2 * (k * v)) 0 t = kernel k v t ∧
      damped'' (2 * (k * v)) 0 t + 2 * (k * v) * damped' (2 * (k * v)) 0 t +
        (k * v) ^ 2 * damped (2 * (k * v)) 0 t = 0 := by
  refine ⟨?_, damped_solves _ _ k v t (by ring)⟩
  unfold damped kernel
  rw [zero_mul, Real.cos_zero, mul_one]
  congr 1
  ring

/-! ## 6. The overdamped slow mode (the author's decision, 11 Dec, ISS-130: γ free, P10 corrected)

For γ ≥ 2kv the rest mode does not ring: φ = e^{-st} with s² - γs + (kv)² = 0. Its slow root
s = γ/2 - √(γ²/4 - (kv)²) lies between (kv)²/γ and 2(kv)²/γ, so the memory time 1/s lies between γ/(2(kv)²) and
γ/(kv)²: overdamped, a small k still remembers long, and at k = 0 forever. -/

/-- The slow decay rate of the overdamped rest mode. -/
noncomputable def slowRate (γ k v : ℝ) : ℝ := γ / 2 - Real.sqrt (γ ^ 2 / 4 - (k * v) ^ 2)

/-- The overdamped rest mode, e^{-st}. -/
noncomputable def slowMode (γ k v t : ℝ) : ℝ := Real.exp (-(slowRate γ k v) * t)

theorem slowMode_d1 (γ k v t : ℝ) :
    HasDerivAt (slowMode γ k v) (-(slowRate γ k v) * slowMode γ k v t) t := by
  have h := ((hasDerivAt_id t).const_mul (-(slowRate γ k v))).exp
  simp only [id_eq, mul_one] at h
  unfold slowMode
  convert h using 1
  ring

theorem slowMode_d2 (γ k v t : ℝ) :
    HasDerivAt (fun t => -(slowRate γ k v) * slowMode γ k v t)
      (-(slowRate γ k v) * (-(slowRate γ k v) * slowMode γ k v t)) t :=
  (slowMode_d1 γ k v t).const_mul _

/-- 6a. Overdamped (γ ≥ 2kv), e^{-st} solves φ'' + γφ' + (kv)²φ = 0. -/
theorem slowMode_solves {γ k v : ℝ} (h : (k * v) ^ 2 ≤ γ ^ 2 / 4) (t : ℝ) :
    -(slowRate γ k v) * (-(slowRate γ k v) * slowMode γ k v t) +
      γ * (-(slowRate γ k v) * slowMode γ k v t) + (k * v) ^ 2 * slowMode γ k v t = 0 := by
  have hs : Real.sqrt (γ ^ 2 / 4 - (k * v) ^ 2) ^ 2 = γ ^ 2 / 4 - (k * v) ^ 2 :=
    Real.sq_sqrt (by linarith)
  unfold slowRate
  linear_combination (slowMode γ k v t) * hs

/-- 6b. The slow rate lies between (kv)²/γ and 2(kv)²/γ: the memory time between γ/(2(kv)²) and γ/(kv)². -/
theorem slowRate_bounds {γ k v : ℝ} (hγ : 0 < γ) (h : (k * v) ^ 2 ≤ γ ^ 2 / 4) :
    (k * v) ^ 2 / γ ≤ slowRate γ k v ∧ slowRate γ k v ≤ 2 * (k * v) ^ 2 / γ := by
  unfold slowRate
  set S := Real.sqrt (γ ^ 2 / 4 - (k * v) ^ 2) with hS
  have hS0 : 0 ≤ S := Real.sqrt_nonneg _
  have hS2 : S ^ 2 = γ ^ 2 / 4 - (k * v) ^ 2 := Real.sq_sqrt (by linarith)
  have hSle : S ≤ γ / 2 := by nlinarith [sq_nonneg (k * v)]
  constructor
  · rw [div_le_iff₀ hγ]
    nlinarith [sq_nonneg (γ / 2 - S)]
  · rw [le_div_iff₀ hγ]
    nlinarith [mul_nonneg hS0 (sub_nonneg.2 hSle)]

/-- 6c. At k = 0 the slow rate is zero: the memory is permanent. -/
theorem slowRate_zero {γ : ℝ} (hγ : 0 ≤ γ) (v : ℝ) : slowRate γ 0 v = 0 := by
  unfold slowRate
  rw [show γ ^ 2 / 4 - (0 * v) ^ 2 = (γ / 2) ^ 2 by ring, Real.sqrt_sq (by linarith)]
  ring

/-- 4. Swapped: the equation decays in space (the gravity catch) and rings in time, while the
    memory kernel, a decay in time, is not one of its solutions. -/
theorem swapped {k v : ℝ} (hk : k ≠ 0) (hv : v ≠ 0) {r : ℝ} (hr : r ≠ 0) :
    Gravity.yukawa'' k r + 2 / r * Gravity.yukawa' k r - k ^ 2 * Gravity.yukawa k r = 0 ∧
    (∀ x t, ((0 : ℝ) ^ 2 + k ^ 2 - (k * v) ^ 2 / v ^ 2) * Real.cos (0 * x - (k * v) * t) = 0) ∧
    ∀ t, (k * v) ^ 2 * kernel k v t / v ^ 2 + k ^ 2 * kernel k v t ≠ 0 :=
  ⟨Gravity.yukawa_solves k hr, rest_mode hv k, kernel_not_mode hk hv⟩

/-- The catch as a row (P3 §10.1). It reuses the gravity catch's theorem as a witness. -/
def row : Method.Row where
  id := "COID-KG-1"
  source := "the Klein-Gordon equation (∂ₜ²/v² - ∇² + k²)φ = 0: mass k, dispersion ω² = v²(p² + k²)"
  target := "the cheatsheet's time-dependent master equation, its memory kernel and its propagator (I, III)"
  signature := [(.operatorForm, "the same operator, term by term"),
    (.poles, "propagator 1/(p² + k² - ω²/v²): poles at real ω = ±v√(p² + k²), undamped modes")]
  imported := "the dispersion relation, the rest oscillation at ω = kv, the screened static limit"
  assumptions := [
    ⟨"plane waves obey ω² = v²(p² + k²)", .lean ``Fishing.KleinGordon.dispersion⟩,
    ⟨"the static limit is screened in space", .lean ``Fishing.Gravity.yukawa_solves⟩,
    ⟨"III's ω² = v²k² is the rest frequency", .lean ``Fishing.KleinGordon.rest_mode⟩,
    ⟨"real-time memory decays, within e^{-t/τₘ}, τₘ = 2/γ", .lean ``Fishing.KleinGordon.damped_envelope⟩,
    ⟨"the damping term γ∂ₜ is part of the body's real-time equation",
      .assumed "the author's decision, 9 Dec (ISS-130): both readings, Euclidean for the field theory, damped for the body's memory"⟩,
    ⟨"τₘ follows from γ and k: 2/γ ringing, 1/(kv) at γ = 2kv, between γ/(2(kv)²) and γ/(kv)² overdamped",
      .lean ``Fishing.KleinGordon.slowRate_bounds⟩,
    ⟨"the damped retarded propagator is e^{-γτ/2} times the massive one, μ² = k² - γ²/(4v²) (P10)",
      .cited "Φ = e^{-γτ/2}ψ by substitution; the massive retarded propagator, δ(τ - r/v)/(4πr) and a J₁ tail: Morse and Feshbach 1953"⟩]
  prediction := "a poke rings at ω = kv and its static field is screened over ℓ = 1/k; nothing decays in time without damping"
  disconfirmation := "the programme means a damped equation; then the source is the telegraph equation, not Klein-Gordon (rule 4)"
  negativeControl := ⟨"the memory kernel: same k, same v, not a solution", .lean ``Fishing.KleinGordon.kernel_not_mode⟩

#guard row.wellFormed

#print axioms dispersion
#print axioms kernel_not_mode
#print axioms kernel_euclidean
#print axioms swapped
#print axioms kernel_critical
#print axioms slowMode_solves
#print axioms slowRate_bounds
#print axioms slowRate_zero

end Fishing.KleinGordon
