/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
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

def claims : List Claim := [cTwoBasins, cThreshold, cPremise]

end TTLib.Theories.Conventions
