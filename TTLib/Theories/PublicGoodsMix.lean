/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Data.Rat.Defs
import Mathlib.Algebra.Order.Field.Basic
import TTLib.Core.Claims

/-!
# Mixed populations in a public goods game (ISS-176, the PPE volume)

A share `f` of free riders gives nothing; the rest are conditional cooperators. Contributions are shares of the
endowment, between 0 and 1, and `x` is the group's mean contribution last round.

* Linear cooperators (Fischbacher, Gaechter and Fehr): each gives `a + b x` with `0 ≤ b < 1`. The group's next mean is
  `(1 - f)(a + b x)`. `mix_contraction`: the distance to the fixed point `x⋆ = (1 - f) a / (1 - (1 - f) b)` shrinks
  by the factor `(1 - f) b < 1` every round: one basin, the slide's floor. `floor_falls`: more free riders, a lower
  floor.
* Threshold cooperators: each gives everything if last round's mean reached `θ`, else nothing. Then `0` is always a
  rest point (`zero_rests`), and full cooperation among the cooperators, `1 - f`, is one exactly when `θ ≤ 1 - f`
  (`tipping`): a second basin exists iff the cooperators' share reaches the threshold.
-/

namespace TTLib.Theories.PublicGoodsMix

/-- The group's next mean with linear conditional cooperators. -/
def step (f a b x : ℚ) : ℚ := (1 - f) * (a + b * x)

/-- The linear mixture's fixed point. -/
def fixedPt (f a b : ℚ) : ℚ := (1 - f) * a / (1 - (1 - f) * b)

theorem fixedPt_rests (f a b : ℚ) (h : (1 - f) * b < 1) : step f a b (fixedPt f a b) = fixedPt f a b := by
  have hne : 1 - (1 - f) * b ≠ 0 := by linarith
  unfold step fixedPt
  field_simp
  ring

theorem mix_contraction (f a b x : ℚ) (h : (1 - f) * b < 1) :
    step f a b x - fixedPt f a b = (1 - f) * b * (x - fixedPt f a b) := by
  have hne : 1 - (1 - f) * b ≠ 0 := by linarith
  unfold step fixedPt
  field_simp
  ring

/-- More free riders, a lower floor (cooperators' intercept positive, slope in [0, 1)). -/
theorem floor_falls (f g a b : ℚ) (ha : 0 < a) (hb0 : 0 ≤ b) (hb1 : b < 1) (hf : 0 ≤ f) (hfg : f < g) :
    fixedPt g a b < fixedPt f a b := by
  unfold fixedPt
  have h1 : 0 < 1 - (1 - f) * b := by nlinarith
  have h2 : 0 < 1 - (1 - g) * b := by nlinarith
  rw [div_lt_div_iff₀ h2 h1]
  nlinarith

/-- The group's next mean with threshold cooperators. -/
def stepθ (f θ x : ℚ) : ℚ := if θ ≤ x then 1 - f else 0

theorem zero_rests (f θ : ℚ) (hθ : 0 < θ) : stepθ f θ 0 = 0 := by
  unfold stepθ; simp [not_le.mpr hθ]

theorem tipping (f θ : ℚ) (hf : f < 1) : stepθ f θ (1 - f) = 1 - f ↔ θ ≤ 1 - f := by
  unfold stepθ
  constructor
  · intro h; by_contra hc; simp [hc] at h; linarith
  · intro h; simp [h]

def cSlide : Claim where
  id := "PublicGoodsMix.linear-floor"
  text := "With free riders (share f) and linear conditional cooperators (a + b x, 0 ≤ b < 1), a group's mean \
    contribution contracts to one floor, (1 - f)a/(1 - (1 - f)b), by the factor (1 - f)b each round, and more free \
    riders lower the floor."
  statement := (∀ f a b x : ℚ, (1 - f) * b < 1 → step f a b x - fixedPt f a b = (1 - f) * b * (x - fixedPt f a b)) ∧
    (∀ f g a b : ℚ, 0 < a → 0 ≤ b → b < 1 → 0 ≤ f → f < g → fixedPt g a b < fixedPt f a b)

instance : Witness cSlide := .of ⟨mix_contraction, floor_falls⟩

def cTipping : Claim where
  id := "PublicGoodsMix.tipping"
  text := "With threshold cooperators (all if last round's mean reached θ, else nothing), nobody giving is always a \
    rest point, and full cooperation among the cooperators is one exactly when their share 1 - f reaches θ."
  statement := (∀ f θ : ℚ, 0 < θ → stepθ f θ 0 = 0) ∧ (∀ f θ : ℚ, f < 1 → (stepθ f θ (1 - f) = 1 - f ↔ θ ≤ 1 - f))

instance : Witness cTipping := .of ⟨zero_rests, tipping⟩

def claims : List Claim := [cSlide, cTipping]

end TTLib.Theories.PublicGoodsMix
