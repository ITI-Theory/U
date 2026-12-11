/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Fishing.KleinGordon
import Physlib.ClassicalMechanics.DampedHarmonicOscillator.Solution
import Physlib.ClassicalMechanics.HarmonicOscillator.Solution
import UniversalSomaticField

/-!
# Our definitions against Physlib's (ISS-177, audit 3)

The author, 11 Dec 2026: "lean ... vs physlib etc? just checking". Where the programme defines an object Physlib
already has, the two are shown to be one object, not two that look alike: our function is Physlib's solution, so
Physlib's theorems hold of it. Here the damped rest mode of P10's corrected propagator
(`Fishing.KleinGordon.damped`, e^{-γt/2} cos Ωt, solving φ'' + γφ' + (kv)²φ = 0 when Ω² = (kv)² - γ²/4):

* `osc`: Physlib's `DampedHarmonicOscillator` with unit mass, spring constant (kv)² and damping γ;
* `osc_frequency`: Physlib's angular frequency squares to (kv)² - γ²/4, the hypothesis of `damped_solves`;
* `osc_decayRate`: Physlib's decay rate is γ/2, the envelope of `damped_envelope`;
* `damped_is_trajectory`: started at unit displacement with velocity -γ/2, Physlib's trajectory is exactly
  `damped γ Ω t` times the unit, Ω Physlib's frequency; so Physlib's `trajectory_equationOfMotion` holds of ours
  (`damped_equationOfMotion`).

And the undamped branch of P20's Green's function (`SomaField.Universal.shoBranch`, sin(kx)/(2k), the branch of
`greens_fn_is_SHO`): Physlib's `HarmonicOscillator` with unit mass and spring constant k² has frequency k
(`sho_ω`), and started at the source with velocity 1/2 its trajectory is exactly the branch (`branch_is_trajectory`);
so Physlib's equation of motion holds of it (`branch_equationOfMotion`). The branch is a classical oscillator in the
library's own sense, not one that merely looks like it.
-/

namespace Fishing.PhyslibTies

open ClassicalMechanics Real

/-- Physlib's damped oscillator with unit mass, spring constant (kv)² and damping γ. -/
noncomputable def osc (k v γ : ℝ) (hkv : 0 < k * v) (hγ : 0 ≤ γ) : DampedHarmonicOscillator where
  m := 1
  k := (k * v) ^ 2
  m_pos := one_pos
  k_pos := by positivity
  γ := γ
  γ_nonneg := hγ

/-- The unit displacement. -/
noncomputable def e₁ : EuclideanSpace ℝ (Fin 1) := EuclideanSpace.single 0 1

/-- The rest mode's initial conditions: unit displacement, velocity -γ/2 (so the sine term vanishes). -/
noncomputable def ic (γ : ℝ) : DampedHarmonicOscillator.InitialConditions := ⟨e₁, (-(γ / 2)) • e₁⟩

theorem osc_underdamped {k v γ : ℝ} (hkv : 0 < k * v) (hγ : 0 ≤ γ) (h : γ ^ 2 < 4 * (k * v) ^ 2) :
    (osc k v γ hkv hγ).IsUnderdamped := by
  simp only [DampedHarmonicOscillator.IsUnderdamped, DampedHarmonicOscillator.discriminant, osc]
  linarith

theorem osc_decayRate {k v γ : ℝ} (hkv : 0 < k * v) (hγ : 0 ≤ γ) :
    (osc k v γ hkv hγ).decayRate = γ / 2 := by
  simp [DampedHarmonicOscillator.decayRate, osc]

/-- Physlib's frequency is ours: Ω² = (kv)² - γ²/4. -/
theorem osc_frequency {k v γ : ℝ} (hkv : 0 < k * v) (hγ : 0 ≤ γ) (h : γ ^ 2 < 4 * (k * v) ^ 2) :
    (osc k v γ hkv hγ).angularFrequency ^ 2 = (k * v) ^ 2 - γ ^ 2 / 4 := by
  rw [DampedHarmonicOscillator.angularFrequency_sq_of_underdamped _ (osc_underdamped hkv hγ h),
    osc_decayRate hkv hγ, HarmonicOscillator.ω_sq]
  simp [osc]
  ring

/-- Our damped rest mode is Physlib's trajectory. -/
theorem damped_is_trajectory {k v γ : ℝ} (hkv : 0 < k * v) (hγ : 0 ≤ γ) (h : γ ^ 2 < 4 * (k * v) ^ 2)
    (t : Time) :
    (osc k v γ hkv hγ).trajectory (ic γ) t =
      KleinGordon.damped γ (osc k v γ hkv hγ).angularFrequency t • e₁ := by
  rw [DampedHarmonicOscillator.trajectory_eq_of_underdamped _ _ (osc_underdamped hkv hγ h)]
  simp only [DampedHarmonicOscillator.underdampedBase, ic, osc_decayRate hkv hγ, KleinGordon.damped]
  rw [show -(γ / 2) • e₁ + (γ / 2) • e₁ = (0 : EuclideanSpace ℝ (Fin 1)) by rw [neg_smul, neg_add_cancel]]
  rw [smul_zero, add_zero, smul_smul]

/-- So Physlib's equation of motion, m ẍ + γ ẋ + k x = 0, holds of our rest mode. -/
theorem damped_equationOfMotion {k v γ : ℝ} (hkv : 0 < k * v) (hγ : 0 ≤ γ) (h : γ ^ 2 < 4 * (k * v) ^ 2) :
    (osc k v γ hkv hγ).EquationOfMotion
      (fun t : Time => KleinGordon.damped γ (osc k v γ hkv hγ).angularFrequency t • e₁) := by
  have e : (fun t : Time => KleinGordon.damped γ (osc k v γ hkv hγ).angularFrequency t • e₁) =
      (osc k v γ hkv hγ).trajectory (ic γ) := funext fun t => (damped_is_trajectory hkv hγ h t).symm
  rw [e]
  exact (osc k v γ hkv hγ).trajectory_equationOfMotion (ic γ)

/-- Physlib's harmonic oscillator with unit mass and spring constant k². -/
noncomputable def sho (k : ℝ) (hk : 0 < k) : HarmonicOscillator where
  m := 1
  k := k ^ 2
  m_pos := one_pos
  k_pos := by positivity

/-- Its frequency is k. -/
theorem sho_ω {k : ℝ} (hk : 0 < k) : (sho k hk).ω = k := by
  have h : (sho k hk).ω ^ 2 = k ^ 2 := by rw [HarmonicOscillator.ω_sq]; simp [sho]
  exact (pow_left_inj₀ (sho k hk).ω_pos.le hk.le two_ne_zero).mp h

/-- The branch's initial conditions: at the source, with velocity 1/2 (the unit impulse shared by the two sides). -/
noncomputable def shoIC : HarmonicOscillator.InitialConditions := { x₀ := 0, v₀ := (1 / 2 : ℝ) • e₁ }

/-- P20's Green's-function branch is Physlib's trajectory. -/
theorem branch_is_trajectory {k : ℝ} (hk : 0 < k) (t : Time) :
    shoIC.trajectory (sho k hk) t = SomaField.Universal.shoBranch k t • e₁ := by
  rw [HarmonicOscillator.InitialConditions.trajectory_eq]
  simp only [shoIC, sho_ω hk, smul_zero, zero_add, smul_smul, SomaField.Universal.shoBranch]
  congr 1
  field_simp

/-- So Physlib's equation of motion, m ẍ = -k x, holds of the branch. -/
theorem branch_equationOfMotion {k : ℝ} (hk : 0 < k) :
    HarmonicOscillator.EquationOfMotion (sho k hk) (fun t : Time => SomaField.Universal.shoBranch k t • e₁) := by
  have e : (fun t : Time => SomaField.Universal.shoBranch k t • e₁) = shoIC.trajectory (sho k hk) :=
    funext fun t => (branch_is_trajectory hk t).symm
  rw [e]
  exact HarmonicOscillator.InitialConditions.trajectory_equationOfMotion (sho k hk) shoIC

end Fishing.PhyslibTies
