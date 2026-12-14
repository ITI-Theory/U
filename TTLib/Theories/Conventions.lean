/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import TTLib.Core.Claims

/-!
# Conventions as a model (ISS-176, the Social Science volume; ISS-141, the DSL's outside user for language)

David Lewis's account of convention (Convention, 1969): a regularity in a recurring coordination problem that everyone
follows because everyone expects everyone else to, where another regularity would have served as well. The simplest
case is two conventions, A and B, a coordination game in which matching pays (a > 0 for both choosing A, b > 0 for both
choosing B) and mismatching pays nothing. A population in which a share q uses B.

Proved here, about the theory's logic: each convention, once universal, is a strict equilibrium (no one gains by
deviating), so there are two basins; and switching from A to B is a best response exactly when the share using B
exceeds a / (a + b), one half when the conventions pay alike. The Social Science volume's test on Centola et al.'s
experiments found people tipping at 25 to 31 per cent committed: below the best-response threshold, so plain best
response to the current shares is not what people did. The theory's empirical premise (that people best-respond to
shares) is open.

Memory (after the volume's naming-game test, ISS-176 C1-C3): an agent that says the majority of the last M names it
heard, each the new one with chance c, switches with chance `maj M c`. For odd M = 1, 3, 5 this falls as M rises when
c < 1/2 and rises when c > 1/2 (Condorcet's jury theorem, read for a minority): memory shields a convention from a
minority's pull and amplifies a majority's. Proved for M = 1, 3, 5 through the identity
maj (M + 2) - maj M = C(M, (M - 1)/2) (c (1 - c))^((M + 1)/2) (2c - 1); the general odd M is left open.
-/

namespace TTLib.Theories.Conventions

/-- The coordination game's payoffs: matching on A pays `a`, matching on B pays `b`, mismatching nothing. -/
structure Game where
  a : ℚ
  b : ℚ
  ha : 0 < a
  hb : 0 < b

/-- Expected payoff of choosing A, or B, when a share `q` of the others uses B. -/
def payA (g : Game) (q : ℚ) : ℚ := (1 - q) * g.a
def payB (g : Game) (q : ℚ) : ℚ := q * g.b

/-- Universal A is a strict equilibrium: against everyone using A, A pays strictly more than B. -/
theorem allA_strict (g : Game) : payB g 0 < payA g 0 := by
  unfold payA payB; simp [g.ha]

/-- Universal B is a strict equilibrium too: two basins. -/
theorem allB_strict (g : Game) : payA g 1 < payB g 1 := by
  unfold payA payB; simp [g.hb]

/-- Switching to B is a best response exactly when B's share exceeds a / (a + b). -/
theorem switch_iff (g : Game) (q : ℚ) : payA g q < payB g q ↔ g.a / (g.a + g.b) < q := by
  unfold payA payB
  have hs : 0 < g.a + g.b := by linarith [g.ha, g.hb]
  rw [div_lt_iff₀ hs]
  constructor <;> intro h <;> linarith

/-- When the two conventions pay alike, the threshold is one half. -/
theorem threshold_half (g : Game) (h : g.a = g.b) : g.a / (g.a + g.b) = 1 / 2 := by
  rw [h, div_eq_iff (by linarith [g.hb])]; ring

def cTwoBasins : Claim where
  id := "Conventions.two-basins"
  text := "Within Lewis's theory, in a two-convention coordination game each convention, once universal, is a strict \\
    equilibrium: two basins."
  statement := ∀ g : Game, payB g 0 < payA g 0 ∧ payA g 1 < payB g 1

instance : Witness cTwoBasins := .of fun g => ⟨allA_strict g, allB_strict g⟩

def cThreshold : Claim where
  id := "Conventions.best-response-threshold"
  text := "Within the theory, switching to the other convention is a best response exactly when its share exceeds \\
    a / (a + b): one half when the conventions pay alike."
  statement := ∀ (g : Game) (q : ℚ), (payA g q < payB g q ↔ g.a / (g.a + g.b) < q) ∧
    (g.a = g.b → g.a / (g.a + g.b) = 1 / 2)

instance : Witness cThreshold := .of fun g q => ⟨switch_iff g q, threshold_half g⟩

/-- The premise about people: that they best-respond to the shares they see. -/
opaque bestRespondToShares : Prop

def cPremise : Claim where
  id := "Conventions.best-response-premise"
  text := "Premise: people choose a convention as a best response to the shares they see. Against it: Centola et al.'s \\
    groups tipped at 25-31 per cent committed, below the symmetric threshold of one half."
  statement := bestRespondToShares

/-- The chance that the majority of the last 1, 3 or 5 names heard is the new one, each new with chance `c`. -/
def maj1 (c : ℚ) : ℚ := c
def maj3 (c : ℚ) : ℚ := c ^ 3 + 3 * c ^ 2 * (1 - c)
def maj5 (c : ℚ) : ℚ := c ^ 5 + 5 * c ^ 4 * (1 - c) + 10 * c ^ 3 * (1 - c) ^ 2

theorem maj3_sub (c : ℚ) : maj3 c - maj1 c = c * (1 - c) * (2 * c - 1) := by unfold maj3 maj1; ring
theorem maj5_sub (c : ℚ) : maj5 c - maj3 c = 3 * (c * (1 - c)) ^ 2 * (2 * c - 1) := by unfold maj5 maj3; ring

/-- A minority's pull weakens with memory: for 0 < c < 1/2, maj5 c < maj3 c < maj1 c. -/
theorem memory_shields {c : ℚ} (h0 : 0 < c) (h : c < 1 / 2) : maj5 c < maj3 c ∧ maj3 c < maj1 c := by
  have hc : 0 < c * (1 - c) := mul_pos h0 (by linarith)
  have hn : 2 * c - 1 < 0 := by linarith
  constructor
  · have := maj5_sub c
    have : 3 * (c * (1 - c)) ^ 2 * (2 * c - 1) < 0 := mul_neg_of_pos_of_neg (by positivity) hn
    linarith
  · have := maj3_sub c
    have : c * (1 - c) * (2 * c - 1) < 0 := mul_neg_of_pos_of_neg hc hn
    linarith

/-- And a majority's pull strengthens: for 1/2 < c < 1, maj1 c < maj3 c < maj5 c. -/
theorem memory_amplifies {c : ℚ} (h : 1 / 2 < c) (h1 : c < 1) : maj1 c < maj3 c ∧ maj3 c < maj5 c := by
  have hc : 0 < c * (1 - c) := mul_pos (by linarith) (by linarith)
  have hp : 0 < 2 * c - 1 := by linarith
  constructor
  · have := maj3_sub c
    have : 0 < c * (1 - c) * (2 * c - 1) := mul_pos hc hp
    linarith
  · have := maj5_sub c
    have : 0 < 3 * (c * (1 - c)) ^ 2 * (2 * c - 1) := mul_pos (by positivity) hp
    linarith

def cMemory : Claim where
  id := "Conventions.memory-shields"
  text := "Within the theory with memory: an agent who says the majority of the last 1, 3 or 5 names heard switches \
    less often under a minority's pull (c < 1/2) and more often under a majority's (c > 1/2) as memory lengthens."
  statement := ∀ c : ℚ, (0 < c → c < 1 / 2 → maj5 c < maj3 c ∧ maj3 c < maj1 c) ∧
    (1 / 2 < c → c < 1 → maj1 c < maj3 c ∧ maj3 c < maj5 c)

instance : Witness cMemory := .of fun _ => ⟨fun h0 h => memory_shields h0 h, fun h h1 => memory_amplifies h h1⟩

/-! ## Who sets the payoffs (the PPE volume, "Riding out bad actors") -/

/-- Rewarding B lowers the threshold: `a / (a + b)` falls as `b` rises. -/
theorem threshold_anti {a b b' : ℚ} (ha : 0 < a) (hb : 0 < b) (h : b < b') : a / (a + b') < a / (a + b) := by
  rw [div_lt_div_iff₀ (by linarith) (by linarith)]
  nlinarith

/-- No minority is safe from a change of payoffs: for any share `q > 0`, paying B `b = a / q` makes switching pay at
that share. -/
theorem any_minority_tips (a q : ℚ) (ha : 0 < a) (hq : 0 < q) :
    ∃ g : Game, g.a = a ∧ payA g q < payB g q := by
  refine ⟨⟨a, a / q, ha, div_pos ha hq⟩, rfl, ?_⟩
  unfold payA payB
  have e : q * (a / q) = a := by field_simp
  rw [e]
  nlinarith

def cRewardLowers : Claim where
  id := "Conventions.reward-lowers-threshold"
  text := "Within Lewis's game, paying more for the rival convention lowers the share needed to tip to it."
  statement := ∀ a b b' : ℚ, 0 < a → 0 < b → b < b' → a / (a + b') < a / (a + b)

instance : Witness cRewardLowers := .of fun _ _ _ ha hb h => threshold_anti ha hb h

def cAnyMinority : Claim where
  id := "Conventions.any-minority-tips"
  text := "Within Lewis's game, payoffs can always be changed so that any minority, however small, makes switching \
    pay: a convention's tolerance holds against the people's shares, not against whoever sets the payoffs."
  statement := ∀ a q : ℚ, 0 < a → 0 < q → ∃ g : Game, g.a = a ∧ payA g q < payB g q

instance : Witness cAnyMinority := .of any_minority_tips

def claims : List Claim := [cTwoBasins, cThreshold, cPremise, cMemory, cRewardLowers, cAnyMinority]

end TTLib.Theories.Conventions
