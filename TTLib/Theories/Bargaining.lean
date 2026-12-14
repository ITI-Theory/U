/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims

/-!
# Bargaining as a landscape (ISS-176, the PPE volume)

Two parties divide a surplus of size one. If they fail to agree, they get their disagreement payoffs `d₁` and `d₂`,
with `d₁ + d₂ < 1`. An agreement gives the first party `x` and the second `1 - x`: the frontier is a line.

* `nash_split`: Nash's product `(x - d₁)(1 - x - d₂)` is greatest at `x⋆ = (1 + d₁ - d₂)/2`, where each party gets
  its disagreement payoff plus half the surplus; its shortfall anywhere else is the square `(x - x⋆)²`. As an energy,
  minus the product, the bargain is a single well with its floor at the equal split of the gains.
* `ks_eq_nash`: Kalai and Smorodinsky's rule, gains proportional to each party's best possible gain, picks the same
  point on a line.
* `nash_units`: rescaling the second party's utility by any `k > 0` multiplies the product by `k` and leaves its
  maximum where it was; the summed landscape is not so lucky (`sum_units`): with `d₁ = d₂ = 0` the sum
  `x + k(1 - x)` favours giving all to the second party when `k = 2` and all to the first when `k = 1/2`. The
  product needs no common unit of well-being; the sum does (compare `TTLib.Theories.SocialChoice`).
* `rubinstein`: in Rubinstein's alternating offers with discount factors `δ₁, δ₂`, the stationary shares satisfy
  `x = 1 - δ₂ y` and `y = 1 - δ₁ x`, so the first proposer gets `(1 - δ₂)/(1 - δ₁ δ₂)`;
  `rubinstein_patient`: with equal discounts the first proposer gets `1/(1 + δ)`, at least half; and
  `rubinstein_to_nash`: its distance from Nash's half is at most `(1 - δ)/2`, so patient bargainers converge on
  Nash's split.
* `fs_threshold`: in the one-round ultimatum game the theory says the proposer keeps almost everything; real
  responders reject low offers. With Fehr and Schmidt's inequity aversion, a responder offered `s ≤ 1/2` of the pie
  values it at `s - α((1 - s) - s)`, so accepts exactly when `s ≥ α/(1 + 2α)`, a threshold below half for every
  `α ≥ 0` (`fs_below_half`). Envy is a term in the responder's energy, not an exit from the landscape.
-/

namespace TTLib.Theories.Bargaining

/-- Nash's product on the linear frontier: the gains over disagreement, multiplied. -/
def nash (d₁ d₂ x : ℚ) : ℚ := (x - d₁) * (1 - x - d₂)

/-- The equal split of the gains. -/
def xStar (d₁ d₂ : ℚ) : ℚ := (1 + d₁ - d₂) / 2

/-- The product's shortfall from its maximum is a square, so the equal split of the gains is its unique maximum. -/
theorem nash_split (d₁ d₂ x : ℚ) : nash d₁ d₂ (xStar d₁ d₂) - nash d₁ d₂ x = (x - xStar d₁ d₂) ^ 2 := by
  unfold nash xStar; ring

theorem nash_max (d₁ d₂ x : ℚ) : nash d₁ d₂ x ≤ nash d₁ d₂ (xStar d₁ d₂) := by
  have := nash_split d₁ d₂ x; nlinarith [sq_nonneg (x - xStar d₁ d₂)]

theorem nash_unique (d₁ d₂ x : ℚ) (h : nash d₁ d₂ x = nash d₁ d₂ (xStar d₁ d₂)) : x = xStar d₁ d₂ := by
  have := nash_split d₁ d₂ x
  have h2 : (x - xStar d₁ d₂) ^ 2 = 0 := by linarith
  have := pow_eq_zero_iff (n := 2) (by norm_num) |>.mp h2
  linarith

/-- Kalai–Smorodinsky: each party's gain in proportion to its best possible gain (`1 - d₂ - d₁` for both on a
line); with a positive surplus this is the equal split of the gains. -/
theorem ks_eq_nash (d₁ d₂ x : ℚ) (hs : 0 < 1 - d₁ - d₂) :
    (x - d₁) * ((1 - d₁) - d₂) = (1 - x - d₂) * ((1 - d₂) - d₁) ↔ x = xStar d₁ d₂ := by
  unfold xStar
  constructor
  · intro h
    have h' : (x - d₁ - (1 - x - d₂)) * (1 - d₁ - d₂) = 0 := by linarith
    rcases mul_eq_zero.mp h' with h0 | h0
    · linarith
    · linarith
  · intro h; subst h; ring

/-- Rescaling the second party's utility by `k > 0` scales the product and leaves its maximum in place. -/
theorem nash_units (d₁ d₂ k x : ℚ) (hk : 0 < k) :
    (x - d₁) * (k * (1 - x) - k * d₂) ≤
      (xStar d₁ d₂ - d₁) * (k * (1 - xStar d₁ d₂) - k * d₂) := by
  have := nash_max d₁ d₂ x
  unfold nash at this
  have e1 : (x - d₁) * (k * (1 - x) - k * d₂) = k * ((x - d₁) * (1 - x - d₂)) := by ring
  have e2 : (xStar d₁ d₂ - d₁) * (k * (1 - xStar d₁ d₂) - k * d₂) =
      k * ((xStar d₁ d₂ - d₁) * (1 - xStar d₁ d₂ - d₂)) := by ring
  rw [e1, e2]; exact mul_le_mul_of_nonneg_left this hk.le

/-- The summed landscape depends on the units: with no disagreement payoffs, doubling the second party's unit makes
the sum prefer giving it everything, halving it makes the sum prefer giving it nothing. -/
theorem sum_units :
    ((0 : ℚ) + 2 * (1 - 0) > 1 + 2 * (1 - 1)) ∧ ((1 : ℚ) + 1 / 2 * (1 - 1) > 0 + 1 / 2 * (1 - 0)) := by
  norm_num

/-- Rubinstein's stationary shares: the first proposer gets `(1 - δ₂)/(1 - δ₁ δ₂)`. -/
theorem rubinstein (δ₁ δ₂ x y : ℚ) (hd : δ₁ * δ₂ < 1) (hx : x = 1 - δ₂ * y) (hy : y = 1 - δ₁ * x) :
    x = (1 - δ₂) / (1 - δ₁ * δ₂) := by
  have hne : 1 - δ₁ * δ₂ ≠ 0 := by linarith
  rw [eq_div_iff hne]
  subst hy
  linarith [hx]

/-- With equal patience the first proposer gets `1/(1 + δ)`, never less than half. -/
theorem rubinstein_patient (δ x : ℚ) (h0 : 0 ≤ δ) (h1 : δ < 1) (hx : x = 1 - δ * (1 - δ * x)) :
    x = 1 / (1 + δ) ∧ 1 / 2 ≤ x := by
  have hp : 0 < 1 + δ := by linarith
  have hq : 0 < 1 - δ := by linarith
  have key : x * ((1 + δ) * (1 - δ)) = 1 - δ := by linarith [hx]
  have hx' : x = 1 / (1 + δ) := by
    have : x * (1 + δ) = 1 := by
      have := mul_right_cancel₀ (ne_of_gt hq) (show x * (1 + δ) * (1 - δ) = 1 * (1 - δ) by linarith [key])
      linarith
    field_simp; linarith
  refine ⟨hx', ?_⟩
  rw [hx', div_le_div_iff₀ (by norm_num) hp]; linarith

/-- Patient bargainers converge on Nash's equal split: the first proposer's advantage is at most `(1 - δ)/2`. -/
theorem rubinstein_to_nash (δ : ℚ) (h0 : 0 ≤ δ) (h1 : δ ≤ 1) :
    0 ≤ 1 / (1 + δ) - 1 / 2 ∧ 1 / (1 + δ) - 1 / 2 ≤ (1 - δ) / 2 := by
  have hp : 0 < 1 + δ := by linarith
  have e : 1 / (1 + δ) - 1 / 2 = (1 - δ) / (2 * (1 + δ)) := by field_simp; ring
  rw [e]
  constructor
  · apply div_nonneg <;> linarith
  · rw [div_le_div_iff₀ (by positivity) (by norm_num)]; nlinarith

/-- Fehr–Schmidt: an inequity-averse responder (envy weight `α ≥ 0`) accepts a share `s` exactly when
`s ≥ α/(1 + 2α)`. -/
theorem fs_threshold (α s : ℚ) (ha : 0 ≤ α) : 0 ≤ s - α * ((1 - s) - s) ↔ α / (1 + 2 * α) ≤ s := by
  have hp : 0 < 1 + 2 * α := by linarith
  rw [div_le_iff₀ hp]
  constructor <;> intro h <;> nlinarith

/-- The rejection threshold is always below an equal split. -/
theorem fs_below_half (α : ℚ) (ha : 0 ≤ α) : α / (1 + 2 * α) < 1 / 2 := by
  have hp : 0 < 1 + 2 * α := by linarith
  rw [div_lt_div_iff₀ hp (by norm_num)]; linarith

def cNash : Claim where
  id := "Bargaining.nash-landscape"
  text := "On a linear frontier Nash's product is a single well: its shortfall from the maximum is a square, so its \
    unique maximum gives each party its disagreement payoff plus half the surplus, and Kalai and Smorodinsky's rule \
    picks the same point."
  statement := (∀ d₁ d₂ x : ℚ, nash d₁ d₂ (xStar d₁ d₂) - nash d₁ d₂ x = (x - xStar d₁ d₂) ^ 2) ∧
    (∀ d₁ d₂ x : ℚ, 0 < 1 - d₁ - d₂ →
      ((x - d₁) * ((1 - d₁) - d₂) = (1 - x - d₂) * ((1 - d₂) - d₁) ↔ x = xStar d₁ d₂))

instance : Witness cNash := .of ⟨nash_split, ks_eq_nash⟩

def cUnits : Claim where
  id := "Bargaining.units"
  text := "Nash's product needs no common unit of well-being: rescaling one party's utility leaves its maximum in \
    place. The summed landscape does: halving or doubling one party's unit moves its maximum from one corner to the \
    other."
  statement := (∀ d₁ d₂ k x : ℚ, 0 < k → (x - d₁) * (k * (1 - x) - k * d₂) ≤
      (xStar d₁ d₂ - d₁) * (k * (1 - xStar d₁ d₂) - k * d₂)) ∧
    (((0 : ℚ) + 2 * (1 - 0) > 1 + 2 * (1 - 1)) ∧ ((1 : ℚ) + 1 / 2 * (1 - 1) > 0 + 1 / 2 * (1 - 0)))

instance : Witness cUnits := .of ⟨nash_units, sum_units⟩

def cRubinstein : Claim where
  id := "Bargaining.rubinstein"
  text := "In Rubinstein's alternating offers the first proposer gets (1 - δ₂)/(1 - δ₁δ₂); with equal patience \
    1/(1 + δ), at least half, and within (1 - δ)/2 of Nash's half, so patient bargainers converge on Nash's split."
  statement := (∀ δ₁ δ₂ x y : ℚ, δ₁ * δ₂ < 1 → x = 1 - δ₂ * y → y = 1 - δ₁ * x → x = (1 - δ₂) / (1 - δ₁ * δ₂)) ∧
    (∀ δ : ℚ, 0 ≤ δ → δ ≤ 1 → 0 ≤ 1 / (1 + δ) - 1 / 2 ∧ 1 / (1 + δ) - 1 / 2 ≤ (1 - δ) / 2)

instance : Witness cRubinstein := .of ⟨rubinstein, rubinstein_to_nash⟩

def cUltimatum : Claim where
  id := "Bargaining.ultimatum-envy"
  text := "With Fehr and Schmidt's inequity aversion (envy weight α ≥ 0), an ultimatum responder accepts a share s \
    exactly when s ≥ α/(1 + 2α), a threshold below half: envy is a term in the responder's energy."
  statement := ∀ α : ℚ, 0 ≤ α → (∀ s : ℚ, 0 ≤ s - α * ((1 - s) - s) ↔ α / (1 + 2 * α) ≤ s) ∧ α / (1 + 2 * α) < 1 / 2

instance : Witness cUltimatum := .of fun α ha => ⟨fun s => fs_threshold α s ha, fs_below_half α ha⟩

def claims : List Claim := [cNash, cUnits, cRubinstein, cUltimatum]

end TTLib.Theories.Bargaining
