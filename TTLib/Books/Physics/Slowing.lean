/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Continuity
import TTLib.Core.Claims

/-!
# Physics: memory near a transition, the damped master equation's slow mode (ISS-176)

The master equation in time with damping (the author's decision of 9 Dec, ISS-130: the damped reading for real-time
memory) is, for a mode at rest, `x'' + γ x' + m² x = 0` with `m = kv`. Overdamped (`m² ≤ γ²/4`) its slow mode is
`e^{-r t}` with `r = γ/2 - √(γ²/4 - m²)` (Sherlock's `Fishing.KleinGordon.slowMode_solves` proves it solves the
equation; here, that `r` is a root of the characteristic polynomial). Proved here:

* `cRoot`: `r² - γ r + m² = 0`;
* `cBounds`: `m²/γ ≤ r ≤ 2m²/γ`, so the memory time `1/r` lies between `γ/(2m²)` and `γ/m²`;
* `cCritical`: at critical damping, `m = γ/2`, `r = m`: the memory time is `1/(kv)`, the cheatsheet's and P14's
  `τ_m`, there and only there among the overdamped;
* `cSlowing`: as the mass vanishes, `r/m² → 1/γ`: the memory time grows as `γ/m² = γ ξ²/v²` with the correlation
  length `ξ = 1/k`. This is critical slowing down with dynamic exponent `z = 2`, van Hove's, the mean-field value for
  a non-conserved order parameter (Hohenberg and Halperin 1977, model A).
-/

namespace TTLib.Books.Physics.Slowing

open Real Filter Topology TTLib

/-- The overdamped slow mode's decay rate. -/
noncomputable def rate (γ m : ℝ) : ℝ := γ / 2 - √(γ ^ 2 / 4 - m ^ 2)

theorem sq_root {γ m : ℝ} (h : m ^ 2 ≤ γ ^ 2 / 4) : √(γ ^ 2 / 4 - m ^ 2) ^ 2 = γ ^ 2 / 4 - m ^ 2 :=
  Real.sq_sqrt (by linarith)

/-- The rate is a root of the characteristic polynomial `r² - γ r + m²`. -/
theorem rate_root {γ m : ℝ} (h : m ^ 2 ≤ γ ^ 2 / 4) : rate γ m ^ 2 - γ * rate γ m + m ^ 2 = 0 := by
  unfold rate; linear_combination sq_root h

theorem root_le {γ m : ℝ} (hγ : 0 < γ) : √(γ ^ 2 / 4 - m ^ 2) ≤ γ / 2 := by
  rw [Real.sqrt_le_left (by linarith)]; nlinarith

/-- The rate rationalised: `m² / (γ/2 + √(γ²/4 - m²))`. -/
theorem rate_eq {γ m : ℝ} (hγ : 0 < γ) (h : m ^ 2 ≤ γ ^ 2 / 4) :
    rate γ m = m ^ 2 / (γ / 2 + √(γ ^ 2 / 4 - m ^ 2)) := by
  have hd : 0 < γ / 2 + √(γ ^ 2 / 4 - m ^ 2) := by positivity
  rw [eq_div_iff hd.ne']; unfold rate; linear_combination (-1 : ℝ) * sq_root h

theorem rate_bounds {γ m : ℝ} (hγ : 0 < γ) (h : m ^ 2 ≤ γ ^ 2 / 4) :
    m ^ 2 / γ ≤ rate γ m ∧ rate γ m ≤ 2 * m ^ 2 / γ := by
  rw [rate_eq hγ h]
  have hs := root_le (m := m) hγ
  have h0 : 0 ≤ √(γ ^ 2 / 4 - m ^ 2) := Real.sqrt_nonneg _
  constructor
  · exact div_le_div_of_nonneg_left (sq_nonneg m) (by positivity) (by linarith)
  · rw [show 2 * m ^ 2 / γ = m ^ 2 / (γ / 2) by field_simp]
    exact div_le_div_of_nonneg_left (sq_nonneg m) (by positivity) (by linarith)

theorem rate_critical {γ : ℝ} : rate γ (γ / 2) = γ / 2 := by
  unfold rate; norm_num [div_pow]

/-- The reciprocal denominator, continuous, `1/γ` at `m = 0`. -/
noncomputable def g (γ m : ℝ) : ℝ := (γ / 2 + √(γ ^ 2 / 4 - m ^ 2))⁻¹

theorem g_zero {γ : ℝ} (hγ : 0 < γ) : g γ 0 = 1 / γ := by
  unfold g
  rw [show γ ^ 2 / 4 - (0 : ℝ) ^ 2 = (γ / 2) ^ 2 by ring, Real.sqrt_sq (by linarith)]
  field_simp; ring

theorem g_tendsto {γ : ℝ} (hγ : 0 < γ) : Tendsto (g γ) (𝓝 0) (𝓝 (1 / γ)) := by
  rw [← g_zero hγ]
  have hc : Continuous fun m : ℝ => γ / 2 + √(γ ^ 2 / 4 - m ^ 2) :=
    continuous_const.add ((continuous_const.sub (continuous_pow 2)).sqrt)
  exact (hc.continuousAt.inv₀ (by positivity)).tendsto

/-- Critical slowing down: as the mass vanishes, `rate / m² → 1/γ` (dynamic exponent 2). -/
theorem slowing {γ : ℝ} (hγ : 0 < γ) : Tendsto (fun m => rate γ m / m ^ 2) (𝓝[≠] 0) (𝓝 (1 / γ)) := by
  have hsmall : ∀ᶠ m in 𝓝 (0 : ℝ), m ^ 2 < γ ^ 2 / 4 := by
    have ht : Tendsto (fun m : ℝ => m ^ 2) (𝓝 0) (𝓝 0) := by
      simpa using (continuous_pow 2).tendsto (0 : ℝ)
    exact ht.eventually (gt_mem_nhds (by positivity))
  refine (tendsto_nhdsWithin_of_tendsto_nhds (g_tendsto hγ)).congr' ?_
  filter_upwards [nhdsWithin_le_nhds hsmall, self_mem_nhdsWithin] with m hm hne
  have hm0 : m ^ 2 ≠ 0 := pow_ne_zero 2 hne
  have hne' : m ≠ 0 := hne
  rw [rate_eq hγ hm.le, g]
  field_simp

def cRoot : Claim where
  id := "Physics.slow-root"
  text := "Overdamped (m² ≤ γ²/4), the slow rate r = γ/2 - √(γ²/4 - m²) is a root of r² - γr + m²: e^(-rt) is the \
    damped master equation's slow mode at rest."
  statement := ∀ γ m : ℝ, m ^ 2 ≤ γ ^ 2 / 4 → rate γ m ^ 2 - γ * rate γ m + m ^ 2 = 0

instance : Witness cRoot := .of fun _ _ h => rate_root h

def cBounds : Claim where
  id := "Physics.slow-bounds"
  text := "Overdamped, m²/γ ≤ r ≤ 2m²/γ: the memory time 1/r lies between γ/(2m²) and γ/m²."
  statement := ∀ γ m : ℝ, 0 < γ → m ^ 2 ≤ γ ^ 2 / 4 → m ^ 2 / γ ≤ rate γ m ∧ rate γ m ≤ 2 * m ^ 2 / γ

instance : Witness cBounds := .of fun _ _ hγ h => rate_bounds hγ h

def cCritical : Claim where
  id := "Physics.slow-critical"
  text := "At critical damping, m = γ/2, the slow rate is m itself: the memory time is 1/(kv), the cheatsheet's and \
    P14's τ_m."
  statement := ∀ γ : ℝ, rate γ (γ / 2) = γ / 2

instance : Witness cCritical := .of fun _ => rate_critical

def cSlowing : Claim where
  id := "Physics.slow-z2"
  text := "As the mass vanishes, r/m² → 1/γ: the memory time grows as γ/m² = γξ²/v², critical slowing down with \
    dynamic exponent z = 2 (van Hove's; Hohenberg-Halperin model A, mean field)."
  statement := ∀ γ : ℝ, 0 < γ → Tendsto (fun m => rate γ m / m ^ 2) (𝓝[≠] 0) (𝓝 (1 / γ))

instance : Witness cSlowing := .of fun _ hγ => slowing hγ

/-- The chapter's claims. -/
def claims : List Claim := [cRoot, cBounds, cCritical, cSlowing]

end TTLib.Books.Physics.Slowing
