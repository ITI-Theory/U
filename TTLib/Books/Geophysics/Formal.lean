/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib

/-!
# Geophysics, checked: the seismic identities the book rests on (ISS-176, the pilot)

The Geophysics book argues that seismology already reads the Earth as a Green's-function system. Two of the identities
that reading rests on, machine-checked here in their simplest exact form (one dimension):

1. **The representation.** A source of initial velocity `v₀ = V'` in a medium of speed `c` gives d'Alembert's
   displacement `u(x, t) = (V(x + ct) - V(x - ct)) / (2c)`: the source integrated against the 1D Green's function,
   `1/(2c)` inside the cone `|x - s| < ct` and zero outside. It starts at rest (`dalembert_at_rest`), takes the source's
   velocity (`dalembert_velocity`), and solves the wave equation `u_tt = c² u_xx` (`dalembert_wave`).
2. **Green's functions from noise** (Campillo and Paul 2003; Shapiro and Campillo 2004). Two stations at travel times
   `d₁`, `d₂` record white noise arriving from both sides; the average of their records' product, at lag `τ`, is one at
   `τ = d₂ - d₁` and at `τ = d₁ - d₂` and zero elsewhere (`retrieval`): the causal and anticausal Green's function
   between them. With noise from one side only, half of it (`one_sided`): the assumption of noise from everywhere is
   what the method rests on.

Evidence labels: all `kernel-verified`, as statements about these functions; that the Earth is such a medium is the
model (one dimension, no attenuation, no scattering).
-/

namespace TTLib.Books.Geophysics.Formal

open Real

/-! ## 1. The representation: a source through the Green's function -/

/-- d'Alembert's displacement for a source of initial velocity `V'`, at rest at `t = 0`. -/
noncomputable def dalembert (V : ℝ → ℝ) (c x t : ℝ) : ℝ := (V (x + c * t) - V (x - c * t)) / (2 * c)

/-- Its time derivative, and its space derivative. -/
noncomputable def dalembertT (v : ℝ → ℝ) (c x t : ℝ) : ℝ := (v (x + c * t) + v (x - c * t)) / 2
noncomputable def dalembertX (v : ℝ → ℝ) (c x t : ℝ) : ℝ := (v (x + c * t) - v (x - c * t)) / (2 * c)

theorem dalembert_at_rest (V : ℝ → ℝ) (c x : ℝ) : dalembert V c x 0 = 0 := by
  simp [dalembert]

private theorem hasDerivAt_plus (c x t : ℝ) : HasDerivAt (fun s => x + c * s) c t := by
  simpa using ((hasDerivAt_id t).const_mul c).const_add x

private theorem hasDerivAt_minus (c x t : ℝ) : HasDerivAt (fun s => x - c * s) (-c) t := by
  simpa using ((hasDerivAt_id t).const_mul c).const_sub x

/-- The displacement's rate of change in time. -/
theorem dalembert_dt {V v : ℝ → ℝ} (hV : ∀ y, HasDerivAt V (v y) y) {c : ℝ} (hc : c ≠ 0) (x t : ℝ) :
    HasDerivAt (fun s => dalembert V c x s) (dalembertT v c x t) t := by
  have h := (((hV _).comp t (hasDerivAt_plus c x t)).sub ((hV _).comp t (hasDerivAt_minus c x t))).div_const (2 * c)
  refine h.congr_deriv ?_
  simp only [dalembertT]
  field_simp
  try ring

/-- It takes the source's velocity: at `t = 0` the rate of change is `v₀(x)`. -/
theorem dalembert_velocity {V v : ℝ → ℝ} (hV : ∀ y, HasDerivAt V (v y) y) {c : ℝ} (hc : c ≠ 0) (x : ℝ) :
    HasDerivAt (fun s => dalembert V c x s) (v x) 0 := by
  refine (dalembert_dt hV hc x 0).congr_deriv ?_
  simp only [dalembertT, mul_zero, add_zero, sub_zero]
  ring

/-- The displacement's slope in space. -/
theorem dalembert_dx {V v : ℝ → ℝ} (hV : ∀ y, HasDerivAt V (v y) y) (c x t : ℝ) :
    HasDerivAt (fun y => dalembert V c y t) (dalembertX v c x t) x := by
  have hp : HasDerivAt (fun y => y + c * t) 1 x := by simpa using (hasDerivAt_id x).add_const (c * t)
  have hm : HasDerivAt (fun y => y - c * t) 1 x := by simpa using (hasDerivAt_id x).sub_const (c * t)
  have h := (((hV _).comp x hp).sub ((hV _).comp x hm)).div_const (2 * c)
  refine h.congr_deriv ?_
  simp only [dalembertX, mul_one]

/-- It solves the wave equation: the second time derivative is `c²` times the second space derivative. -/
theorem dalembert_wave {v a : ℝ → ℝ} (hv : ∀ y, HasDerivAt v (a y) y)
    {c : ℝ} (hc : c ≠ 0) (x t : ℝ) :
    HasDerivAt (fun s => dalembertT v c x s) (c * (a (x + c * t) - a (x - c * t)) / 2) t ∧
    HasDerivAt (fun y => dalembertX v c y t) ((a (x + c * t) - a (x - c * t)) / (2 * c)) x ∧
    c * (a (x + c * t) - a (x - c * t)) / 2 = c ^ 2 * ((a (x + c * t) - a (x - c * t)) / (2 * c)) := by
  refine ⟨?_, ?_, ?_⟩
  · have h := (((hv _).comp t (hasDerivAt_plus c x t)).add ((hv _).comp t (hasDerivAt_minus c x t))).div_const 2
    refine h.congr_deriv ?_
    ring
  · have hp : HasDerivAt (fun y => y + c * t) 1 x := by simpa using (hasDerivAt_id x).add_const (c * t)
    have hm : HasDerivAt (fun y => y - c * t) 1 x := by simpa using (hasDerivAt_id x).sub_const (c * t)
    have h := (((hv _).comp x hp).sub ((hv _).comp x hm)).div_const (2 * c)
    refine h.congr_deriv ?_
    simp only [mul_one]
  · field_simp
    try ring

/-! ## 2. Green's functions from noise -/

/-- Where the noise comes from: the left or the right. -/
inductive Side where
  | left | right
  deriving DecidableEq

/-- White noise: each side's samples uncorrelated in time and with the other side's, unit variance. -/
def cov (X Y : Side) (a b : ℤ) : ℤ := if X = Y ∧ a = b then 1 else 0

/-- A station at travel time `d` from the origin records, at time `t`, the noise from the left as it was `d` earlier
    and the noise from the right as it will be `d` later. -/
def record (d t : ℤ) : List (Side × ℤ) := [(.left, t - d), (.right, t + d)]

/-- One-sided noise: only from the left. -/
def recordLeft (d t : ℤ) : List (Side × ℤ) := [(.left, t - d)]

/-- The average of the two stations' records' product, at lag `τ`. -/
def corr (rec : ℤ → ℤ → List (Side × ℤ)) (d₁ d₂ t τ : ℤ) : ℤ :=
  ((rec d₁ t).map fun p => ((rec d₂ (t + τ)).map fun q => cov p.1 q.1 p.2 q.2).sum).sum

/-- Retrieval: with noise from both sides, the cross-correlation is the causal and the anticausal Green's function
    between the stations, a pulse at `±(d₂ - d₁)`, at every time `t`. -/
theorem retrieval (d₁ d₂ t τ : ℤ) :
    corr record d₁ d₂ t τ = (if τ = d₂ - d₁ then 1 else 0) + (if τ = d₁ - d₂ then 1 else 0) := by
  simp only [corr, record, cov, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
  split_ifs <;> simp_all <;> omega

/-- With noise from one side only, the causal half alone. -/
theorem one_sided (d₁ d₂ t τ : ℤ) : corr recordLeft d₁ d₂ t τ = if τ = d₂ - d₁ then 1 else 0 := by
  simp only [corr, recordLeft, cov, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
  split_ifs <;> simp_all <;> omega

/-! ## 3. A moment law's exponent and Gutenberg-Richter's b

Magnitude is logarithmic in seismic moment, log₁₀ M₀ = 1.5 M + c (Hanks and Kanamori 1979): a moment law N ∝ M₀^{-β}
is then a magnitude law with b = 3β/2 (the same as `Fishing.Seismic.b_from_moment`, kept here so TTLib stays closed). -/

theorem b_from_moment (logC β c M : ℝ) :
    (logC - β * (1.5 * (M + 1) + c)) - (logC - β * (1.5 * M + c)) = -(3 / 2 * β) := by ring

#print axioms dalembert_wave
#print axioms retrieval

end TTLib.Books.Geophysics.Formal
