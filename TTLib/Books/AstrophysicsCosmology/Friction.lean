/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Data.Complex.Basic
import Mathlib.Tactic.LinearCombination
import TTLib.Core.Claims

/-!
# Hubble friction: the oscillator at the edge (Astrophysics and Cosmology)

A light scalar field in an expanding universe obeys the damped master equation `φ'' + 3H φ' + m² φ = 0`: the damping
is the expansion's, `γ = 3H`. The Physics volume proved the overdamped side (`Physics.Slowing`: for `m² ≤ γ²/4` the
slow rate lies between `m²/γ` and `2m²/γ`, so a light field barely moves: it acts as dark energy). Here, the
underdamped side:

* `underdamped_root`: for `m² > γ²/4`, `s = -γ/2 + iω` with `ω² = m² - γ²/4` is a root of `s² + γ s + m² = 0`, so
  `e^{-γt/2} cos ωt` is a solution: the field oscillates inside an envelope that decays at `γ/2 = 3H/2`.
* `matter_dilution`: with `γ = 3H` and the scale factor `a = e^{Ht}` (constant `H`), the envelope squared is
  `a^{-3}`: the oscillation's energy, which goes as its amplitude squared, dilutes as matter does.
-/

namespace TTLib.Books.AstrophysicsCosmology.Friction

open Complex

theorem underdamped_root (γ m ω : ℝ) (h : ω ^ 2 = m ^ 2 - γ ^ 2 / 4) :
    ((-(γ : ℂ) / 2 + ω * I) ^ 2 + γ * (-(γ : ℂ) / 2 + ω * I) + m ^ 2 = 0) := by
  have hc : (ω : ℂ) ^ 2 = (m : ℂ) ^ 2 - (γ : ℂ) ^ 2 / 4 := by exact_mod_cast h
  linear_combination (ω : ℂ) ^ 2 * I_sq - hc

theorem matter_dilution (H t : ℝ) :
    Real.exp (-(3 * H / 2) * t) ^ 2 = (Real.exp (H * t))⁻¹ ^ 3 := by
  rw [← Real.exp_neg, ← Real.exp_nat_mul, ← Real.exp_nat_mul]
  congr 1
  push_cast
  ring

def cOscillates : Claim where
  id := "AstrophysicsCosmology.friction-oscillates"
  text := "Underdamped (m² > γ²/4), the damped master equation's mode oscillates at ω = √(m² - γ²/4) inside an \
    envelope decaying at γ/2; with γ = 3H and a = e^(Ht), the envelope squared is a^(-3): an oscillating field's \
    energy dilutes as matter does."
  statement := (∀ γ m ω : ℝ, ω ^ 2 = m ^ 2 - γ ^ 2 / 4 →
      (-(γ : ℂ) / 2 + ω * I) ^ 2 + γ * (-(γ : ℂ) / 2 + ω * I) + m ^ 2 = 0) ∧
    (∀ H t : ℝ, Real.exp (-(3 * H / 2) * t) ^ 2 = (Real.exp (H * t))⁻¹ ^ 3)

instance : Witness cOscillates := .of ⟨underdamped_root, matter_dilution⟩

def claims : List TTLib.Claim := [cOscillates]

end TTLib.Books.AstrophysicsCosmology.Friction
