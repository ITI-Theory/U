/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic.LinearCombination
import TTLib.Core.Claims

/-!
# Where the grammar is physics' own language (Astrophysics and Cosmology, the spine's native rows)

* `half_power_iff`, `half_power_points`: a mode `x'' + γ x' + ω₀² x = f`, driven by noise and seen in velocity (as
  Doppler instruments see stars and seismometers the Earth), has the power spectrum
  `P(ω) = γ² ω² / ((ω₀² - ω²)² + γ² ω²)`, normalised to one at `ω₀`. It is half its peak exactly where
  `(ω₀² - ω²)² = γ² ω²`, at `S ± γ/2` with `S = √(ω₀² + γ²/4)`: the peak's full width at half power is the damping
  rate `γ`, exactly. A star's or a planet's mode linewidth is its damping; the Lorentzian of asteroseismology is the
  damped oscillator's response.
* `growth_modes`: in the matter era (`H = 2/(3t)`, `4πGρ = 3H²/2`) the linear growth equation
  `δ'' + 2H δ' - 4πGρ δ = 0` is a second-order response with Hubble friction `2H`; a power `δ = tᵖ` solves it exactly
  when `p² + p/3 - 2/3 = 0`, whose roots are `2/3` (the growing mode) and `-1` (the decaying one).
-/

namespace TTLib.Books.AstrophysicsCosmology.Native

open TTLib

/-- The velocity power spectrum of a noise-driven damped mode, one at resonance. -/
noncomputable def power (ω₀ γ ω : ℝ) : ℝ := γ ^ 2 * ω ^ 2 / ((ω₀ ^ 2 - ω ^ 2) ^ 2 + γ ^ 2 * ω ^ 2)

theorem power_peak (ω₀ γ : ℝ) (hγ : 0 < γ) (hω : 0 < ω₀) : power ω₀ γ ω₀ = 1 := by
  unfold power
  have : 0 < γ ^ 2 * ω₀ ^ 2 := by positivity
  rw [sub_self, zero_pow two_ne_zero, zero_add, div_self this.ne']

theorem half_power_iff (ω₀ γ ω : ℝ) (hγ : 0 < γ) (hω : 0 < ω) :
    power ω₀ γ ω = 1 / 2 ↔ (ω₀ ^ 2 - ω ^ 2) ^ 2 = γ ^ 2 * ω ^ 2 := by
  unfold power
  have hd : 0 < (ω₀ ^ 2 - ω ^ 2) ^ 2 + γ ^ 2 * ω ^ 2 := by positivity
  rw [div_eq_iff hd.ne']
  constructor <;> intro h <;> linarith

theorem half_power_points (ω₀ γ : ℝ) (hγ : 0 < γ) :
    let S := Real.sqrt (ω₀ ^ 2 + γ ^ 2 / 4)
    (ω₀ ^ 2 - (S + γ / 2) ^ 2) ^ 2 = γ ^ 2 * (S + γ / 2) ^ 2 ∧
    (ω₀ ^ 2 - (S - γ / 2) ^ 2) ^ 2 = γ ^ 2 * (S - γ / 2) ^ 2 ∧
    (S + γ / 2) - (S - γ / 2) = γ := by
  intro S
  have hS : S ^ 2 = ω₀ ^ 2 + γ ^ 2 / 4 := Real.sq_sqrt (by positivity)
  have h1 : ω₀ ^ 2 - (S + γ / 2) ^ 2 = -(γ * (S + γ / 2)) := by linear_combination -hS
  have h2 : ω₀ ^ 2 - (S - γ / 2) ^ 2 = γ * (S - γ / 2) := by linear_combination -hS
  refine ⟨?_, ?_, by ring⟩
  · rw [h1]; ring
  · rw [h2]; ring

def cLinewidth : Claim where
  id := "AstrophysicsCosmology.linewidth-is-damping"
  text := "A noise-driven damped mode seen in velocity has a spectral peak whose full width at half power is its \
    damping rate, exactly: the half-power points are sqrt(w0^2 + g^2/4) +- g/2. A star's or planet's mode linewidth \
    is its damping."
  statement := ∀ ω₀ γ : ℝ, 0 < γ →
    let S := Real.sqrt (ω₀ ^ 2 + γ ^ 2 / 4)
    (ω₀ ^ 2 - (S + γ / 2) ^ 2) ^ 2 = γ ^ 2 * (S + γ / 2) ^ 2 ∧
    (ω₀ ^ 2 - (S - γ / 2) ^ 2) ^ 2 = γ ^ 2 * (S - γ / 2) ^ 2 ∧
    (S + γ / 2) - (S - γ / 2) = γ

instance : Witness cLinewidth := .of fun ω₀ γ hγ => half_power_points ω₀ γ hγ

/-- The indicial polynomial of `δ'' + (4/(3t)) δ' - (2/(3t²)) δ = 0` at `δ = tᵖ`: `p(p-1) + 4p/3 - 2/3`. -/
def indicial (p : ℚ) : ℚ := p * (p - 1) + 4 / 3 * p - 2 / 3

theorem growth_modes :
    (2 * (2 / 3 : ℚ) = 4 / 3 ∧ 3 / 2 * (2 / 3 : ℚ) ^ 2 = 2 / 3) ∧
    indicial (2 / 3) = 0 ∧ indicial (-1) = 0 ∧ ∀ p : ℚ, indicial p = (p - 2 / 3) * (p + 1) := by
  refine ⟨by norm_num, by norm_num [indicial], by norm_num [indicial], fun p => by unfold indicial; ring⟩

def cGrowth : Claim where
  id := "AstrophysicsCosmology.growth-modes"
  text := "In the matter era the linear growth equation is a second-order response with Hubble friction 2H \
    (H = 2/(3t), 4 pi G rho = 3H^2/2); its power-law modes are t^(2/3), growing, and t^(-1), decaying, and no others."
  statement := (2 * (2 / 3 : ℚ) = 4 / 3 ∧ 3 / 2 * (2 / 3 : ℚ) ^ 2 = 2 / 3) ∧
    indicial (2 / 3) = 0 ∧ indicial (-1) = 0 ∧ ∀ p : ℚ, indicial p = (p - 2 / 3) * (p + 1)

instance : Witness cGrowth := .of growth_modes

end TTLib.Books.AstrophysicsCosmology.Native
