/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Sqrt

/-!
# Scale time: each floor's own clock

The author, 1 Dec 2026, in the changing room in a pulsar's costume: "at big scales, things take billions of years
to change ... is there a relativistic XYZ happening? ... it's fast for them ... maybe this should be in a proof in
papers". Two different things, kept apart here (ISS-141; P11's section to come, the author's to read):

* **Relativity, where it is real** (sourced, Schwarzschild): at a neutron star's surface a clock runs at
  `√(1 - r_s/R)` of a far one's, and light bent round the star shows more than half of it. For a typical neutron star
  (`r_s/R` between 0.34 and 0.35: 1.4 solar masses in 12 km) that is 0.80 to 0.82, and 75% to 77% of the surface
  (Beloborodov 2002's approximation, `cos α ≈ 1 - (1 - cos ψ)(1 - r_s/R)`, at the limb).
* **Scale time** (the programme's, not relativity): each floor measured in its own response time `τ`, the Soma
  Machine's NOW (one millisecond at a pulsar, minutes at a star). If a floor's response has a common shape `g`
  stretched by its own `τ`, `G_τ(t) = g(t / τ) / τ`, then in scale time `s = t / τ` (and amplitude in units of
  `1 / τ`) every such floor responds identically: "slow for us, fast for them" is the same response on another
  clock. Only for floors whose responses share the shape: two different shapes are not similar on any clocks.
* **The evidence from animals** (sourced, Lindstedt and Calder 1981): a heart's period and a lifespan both scale as
  mass to the quarter power, so the beats in a lifetime do not depend on the mass: on its own clock a mouse lives as
  long as an elephant. Stars and galaxies living so is interpretive.
-/

namespace TTLib.Chapters.ScaleTime

open TTLib Real

/-- A floor's response: the common shape `g` on the floor's own clock `τ`. -/
noncomputable def respond (g : ℝ → ℝ) (τ t : ℝ) : ℝ := g (t / τ) / τ

/-- Scale time: a time measured in the floor's own response time. -/
noncomputable def scaleTime (τ t : ℝ) : ℝ := t / τ

/-- In scale time, and in units of `1 / τ`, a floor's response is the shape itself. -/
theorem respond_in_scale_time (g : ℝ → ℝ) {τ : ℝ} (hτ : 0 < τ) (s : ℝ) : τ * respond g τ (τ * s) = g s := by
  unfold respond
  rw [mul_div_cancel_left₀ s hτ.ne', mul_div_cancel₀ _ hτ.ne']

/-- Two floors with the same shape respond identically in scale time, whatever their clocks. -/
theorem similar (g : ℝ → ℝ) {τ₁ τ₂ : ℝ} (h₁ : 0 < τ₁) (h₂ : 0 < τ₂) (s : ℝ) :
    τ₁ * respond g τ₁ (τ₁ * s) = τ₂ * respond g τ₂ (τ₂ * s) := by
  rw [respond_in_scale_time g h₁, respond_in_scale_time g h₂]

/-- The limit: a plain decay and a ringing decay are not similar on any clocks (half a period in, one is positive
    and the other negative). -/
theorem not_similar {τ₁ τ₂ : ℝ} (h₁ : 0 < τ₁) (h₂ : 0 < τ₂) :
    ∃ s, τ₁ * respond (fun s => exp (-s)) τ₁ (τ₁ * s) ≠ τ₂ * respond (fun s => exp (-s) * cos (π * s)) τ₂ (τ₂ * s) := by
  refine ⟨1, ?_⟩
  rw [respond_in_scale_time _ h₁, respond_in_scale_time _ h₂]
  simp only [mul_one, cos_pi, mul_neg]
  have := exp_pos (-1)
  linarith

/-- A neutron star's clock against a far one's: `√(1 - x)` with `x = r_s / R` between 0.34 and 0.35. -/
theorem pulsar_clock {x : ℝ} (h₁ : 0.34 < x) (h₂ : x < 0.35) : 0.80 < √(1 - x) ∧ √(1 - x) < 0.82 := by
  constructor
  · rw [show (0.80 : ℝ) = √(0.80 ^ 2) by rw [sqrt_sq (by norm_num)]]
    exact sqrt_lt_sqrt (by norm_num) (by nlinarith)
  · rw [sqrt_lt' (by norm_num)]; nlinarith

/-- How much of a neutron star is seen: `1 / (2 (1 - x))` of its surface (Beloborodov's approximation at the limb),
    with `x = r_s / R` between 0.34 and 0.35: three quarters, not a half. -/
theorem pulsar_seen {x : ℝ} (h₁ : 0.34 < x) (h₂ : x < 0.35) : 0.75 < 1 / (2 * (1 - x)) ∧ 1 / (2 * (1 - x)) < 0.77 := by
  have hp : 0 < 2 * (1 - x) := by linarith
  constructor
  · rw [lt_div_iff₀ hp]; nlinarith
  · rw [div_lt_iff₀ hp]; nlinarith

/-- Heartbeats in a lifetime: a period `a M^¼` and a lifespan `b M^¼` give `b / a` beats, whatever the mass `M`. -/
theorem beats_per_life {a b M : ℝ} (ha : 0 < a) (hM : 0 < M) :
    (b * M ^ (1 / 4 : ℝ)) / (a * M ^ (1 / 4 : ℝ)) = b / a := by
  have : 0 < M ^ (1 / 4 : ℝ) := rpow_pos_of_pos hM _
  field_simp

def cSimilar : Claim where
  id := "ScaleTime.similar"
  text := "Floors whose responses share a shape, each on its own clock τ, respond identically in scale time t / τ."
  statement := ∀ (g : ℝ → ℝ) (τ₁ τ₂ s : ℝ), 0 < τ₁ → 0 < τ₂ →
    τ₁ * respond g τ₁ (τ₁ * s) = τ₂ * respond g τ₂ (τ₂ * s)

instance : Witness cSimilar := .of fun g _ _ s h₁ h₂ => similar g h₁ h₂ s

def cNotSimilar : Claim where
  id := "ScaleTime.not-similar"
  text := "Only floors that share the shape: a plain decay and a ringing decay are not similar on any clocks."
  statement := ∀ τ₁ τ₂ : ℝ, 0 < τ₁ → 0 < τ₂ →
    ∃ s, τ₁ * respond (fun s => exp (-s)) τ₁ (τ₁ * s) ≠ τ₂ * respond (fun s => exp (-s) * cos (π * s)) τ₂ (τ₂ * s)

instance : Witness cNotSimilar := .of fun _ _ h₁ h₂ => not_similar h₁ h₂

def cPulsar : Claim where
  id := "ScaleTime.pulsar"
  text := "At a typical neutron star's surface (r_s/R between 0.34 and 0.35) a clock runs at 0.80 to 0.82 of a far \
    one's, and 75% to 77% of the surface is seen (Schwarzschild; Beloborodov 2002)."
  statement := ∀ x : ℝ, 0.34 < x → x < 0.35 →
    (0.80 < √(1 - x) ∧ √(1 - x) < 0.82) ∧ (0.75 < 1 / (2 * (1 - x)) ∧ 1 / (2 * (1 - x)) < 0.77)

instance : Witness cPulsar := .of fun _ h₁ h₂ => ⟨pulsar_clock h₁ h₂, pulsar_seen h₁ h₂⟩

def cBeats : Claim where
  id := "ScaleTime.beats"
  text := "With a heart's period and a lifespan both scaling as mass to the quarter power (Lindstedt and Calder \
    1981), the beats in a lifetime do not depend on the mass."
  statement := ∀ a b M : ℝ, 0 < a → 0 < M → (b * M ^ (1 / 4 : ℝ)) / (a * M ^ (1 / 4 : ℝ)) = b / a

instance : Witness cBeats := .of fun _ _ _ ha hM => beats_per_life ha hM

/-- Scale time's claims. -/
def claims : List Claim := [cSimilar, cNotSimilar, cPulsar, cBeats]

#status claims

end TTLib.Chapters.ScaleTime
