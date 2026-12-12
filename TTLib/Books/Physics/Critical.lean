/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Continuity
import TTLib.Core.Claims

/-!
# Physics: the interacting field at its critical coupling (ISS-176)

P15 (`TTLib.Papers.P15`) reduces the single-component interacting field below its critical coupling to a free field of
mass `k_eff = √(k² - κW)`, which vanishes at `κ_c = k²/W`; above it the quadratic action has no minimum (P15's
"trauma phase" refuted). Joined with the damped slow mode (`TTLib.Books.Physics.Slowing`), the approach to `κ_c` has
exponents. Proved here, with the squared mass `q = (k² - κW) v²`:

* `cGap`: `k² - κW = W (κ_c - κ)`: the squared mass closes linearly in the distance to the critical coupling, so the
  correlation length `1/k_eff` grows as `(κ_c - κ)^{-1/2}` (ν = 1/2);
* `cMemory`: the slow rate `γ/2 - √(γ²/4 - q)` over `q` tends to `1/γ` as `q → 0⁺`, and the memory time times
  `κ_c - κ` tends to `γ/(W v²)` as `κ → κ_c⁻`: the memory time diverges as `(κ_c - κ)^{-1}` (zν = 1).
-/

namespace TTLib.Books.Physics.Critical

open Real Filter Topology TTLib

/-- The overdamped slow rate as a function of the squared mass `q`. -/
noncomputable def rateSq (γ q : ℝ) : ℝ := γ / 2 - √(γ ^ 2 / 4 - q)

theorem rateSq_eq {γ q : ℝ} (hγ : 0 < γ) (h : q ≤ γ ^ 2 / 4) : rateSq γ q = q / (γ / 2 + √(γ ^ 2 / 4 - q)) := by
  have hs : √(γ ^ 2 / 4 - q) ^ 2 = γ ^ 2 / 4 - q := Real.sq_sqrt (by linarith)
  have hd : 0 < γ / 2 + √(γ ^ 2 / 4 - q) := by positivity
  rw [eq_div_iff hd.ne']; unfold rateSq; linear_combination (-1 : ℝ) * hs

/-- The reciprocal denominator, `1/γ` at `q = 0`. -/
noncomputable def g (γ q : ℝ) : ℝ := (γ / 2 + √(γ ^ 2 / 4 - q))⁻¹

theorem g_tendsto {γ : ℝ} (hγ : 0 < γ) : Tendsto (g γ) (𝓝 0) (𝓝 (1 / γ)) := by
  have h0 : g γ 0 = 1 / γ := by
    unfold g
    rw [show γ ^ 2 / 4 - (0 : ℝ) = (γ / 2) ^ 2 by ring, Real.sqrt_sq (by linarith)]
    field_simp; ring
  rw [← h0]
  have hc : Continuous fun q : ℝ => γ / 2 + √(γ ^ 2 / 4 - q) :=
    continuous_const.add ((continuous_const.sub continuous_id).sqrt)
  exact (hc.continuousAt.inv₀ (by positivity)).tendsto

/-- As the squared mass vanishes, `rate / q → 1/γ`. -/
theorem rate_over_q {γ : ℝ} (hγ : 0 < γ) : Tendsto (fun q => rateSq γ q / q) (𝓝[>] 0) (𝓝 (1 / γ)) := by
  have hsmall : ∀ᶠ q in 𝓝 (0 : ℝ), q < γ ^ 2 / 4 :=
    (continuous_id.tendsto (0 : ℝ)).eventually (gt_mem_nhds (by positivity))
  refine (tendsto_nhdsWithin_of_tendsto_nhds (g_tendsto hγ)).congr' ?_
  filter_upwards [nhdsWithin_le_nhds hsmall, self_mem_nhdsWithin] with q hq hpos
  have hq0 : q ≠ 0 := ne_of_gt hpos
  rw [rateSq_eq hγ hq.le, g]
  field_simp

/-- The squared mass closes linearly: `k² - κW = W (κ_c - κ)`, `κ_c = k²/W`. -/
theorem gap_linear {k κ W : ℝ} (hW : W ≠ 0) : k ^ 2 - κ * W = W * (k ^ 2 / W - κ) := by
  field_simp

/-- The memory time times the distance to the critical coupling tends to `γ/(W v²)`. -/
theorem memory_diverges {γ k W v : ℝ} (hγ : 0 < γ) (hW : 0 < W) (hv : v ≠ 0) :
    Tendsto (fun κ => (k ^ 2 / W - κ) / rateSq γ ((k ^ 2 - κ * W) * v ^ 2)) (𝓝[<] (k ^ 2 / W))
      (𝓝 (γ / (W * v ^ 2))) := by
  set c := W * v ^ 2 with hc
  have hc0 : 0 < c := by positivity
  -- the squared mass as a function of κ, `c (κ_c - κ)`
  have hq : ∀ κ, (k ^ 2 - κ * W) * v ^ 2 = c * (k ^ 2 / W - κ) := fun κ => by
    rw [gap_linear hW.ne', hc]; ring
  have hlin : Tendsto (fun κ => c * (k ^ 2 / W - κ)) (𝓝[<] (k ^ 2 / W)) (𝓝[>] 0) := by
    apply tendsto_nhdsWithin_of_tendsto_nhds_of_eventually_within
    · have : Tendsto (fun κ => c * (k ^ 2 / W - κ)) (𝓝 (k ^ 2 / W)) (𝓝 (c * (k ^ 2 / W - k ^ 2 / W))) :=
        (continuous_const.mul (continuous_const.sub continuous_id)).tendsto _
      simpa using tendsto_nhdsWithin_of_tendsto_nhds this
    · filter_upwards [self_mem_nhdsWithin] with κ hκ
      exact mul_pos hc0 (sub_pos.mpr hκ)
  have hr : Tendsto (fun κ => rateSq γ (c * (k ^ 2 / W - κ)) / (c * (k ^ 2 / W - κ))) (𝓝[<] (k ^ 2 / W))
      (𝓝 (1 / γ)) := (rate_over_q hγ).comp hlin
  have hinv := (hr.const_mul c).inv₀ (by positivity : c * (1 / γ) ≠ 0)
  have e : (c * (1 / γ))⁻¹ = γ / c := by field_simp
  rw [e] at hinv
  refine hinv.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with κ hκ
  have hd : 0 < k ^ 2 / W - κ := sub_pos.mpr hκ
  have hr0 : 0 < rateSq γ (c * (k ^ 2 / W - κ)) := by
    unfold rateSq
    have hs : √(γ ^ 2 / 4 - c * (k ^ 2 / W - κ)) < γ / 2 := by
      rw [Real.sqrt_lt' (by positivity)]; nlinarith [mul_pos hc0 hd]
    linarith
  simp only [hq κ]
  field_simp

def cGap : Claim where
  id := "Physics.critical-gap"
  text := "Below the critical coupling κ_c = k²/W the squared mass closes linearly, k² - κW = W(κ_c - κ): the \
    correlation length 1/k_eff grows as (κ_c - κ)^(-1/2) (ν = 1/2)."
  statement := ∀ k κ W : ℝ, W ≠ 0 → k ^ 2 - κ * W = W * (k ^ 2 / W - κ)

instance : Witness cGap := .of fun _ _ _ hW => gap_linear hW

def cMemory : Claim where
  id := "Physics.critical-memory"
  text := "With damping γ, as κ → κ_c from below the memory time times (κ_c - κ) tends to γ/(Wv²): the memory time \
    diverges as (κ_c - κ)^(-1) (zν = 1, mean field)."
  statement := ∀ γ k W v : ℝ, 0 < γ → 0 < W → v ≠ 0 →
    Tendsto (fun κ => (k ^ 2 / W - κ) / rateSq γ ((k ^ 2 - κ * W) * v ^ 2)) (𝓝[<] (k ^ 2 / W))
      (𝓝 (γ / (W * v ^ 2)))

instance : Witness cMemory := .of fun _ _ _ _ hγ hW hv => memory_diverges hγ hW hv

/-- The chapter's claims. -/
def claims : List Claim := [cGap, cMemory]

end TTLib.Books.Physics.Critical
