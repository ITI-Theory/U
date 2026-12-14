/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Order.Monotone.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import TTLib.Core.ShapesRules

/-!
# Shapes: what the theories have in common (ISS-141, SHAPES)

The books' theories were written one at a time, each its own module. Several share a shape, and a theorem proved once
on the shape holds in every discipline that has it. Three shapes, each with its shared theorems:

* `Tipping`: a share `q` of a population uses B; B's advantage `gap q` is negative below a threshold strictly inside
  (0, 1) and positive above it. Both ends are basins, the threshold is the only crossing, and a minority at or below it
  never makes switching pay (`Tipping.tolerates`: how a population rides out a minority of bad actors).
* `Deepening`: two pulls on the same quantity with a common centre; the deeper one pulls further from the centre on
  both sides (memory, group size, punishment). Deepenings chain.
* `MonotoneAlong`: a response that never falls as a measure rises (a ladder, a sentencing scale, a hierarchy of
  states, a barrier's price). Equal measure then gives equal response (`MonotoneAlong.eq_of_eq`: proportionality's
  parity, in any discipline), and re-scaling the response monotonically keeps the shape (`MonotoneAlong.comp`).
* `ExactPotential`: every unilateral change of a player's payoff is the same change of one potential (the Economics
  volume's `potential-game` equation). A profile is a Nash equilibrium exactly when no single player's move raises the
  potential (`ExactPotential.nash_iff`): equilibria are the potential's local maxima under single moves, the Hopfield
  energy's fixed points under single flips.

Which theories have which shape is `TTLib.Theories.Shapes`; the census is `TTLib/Tools/ShapesCensus.lean`.
-/

namespace TTLib.Shapes

/-! ## Tipping -/

/-- A tipping point: B's advantage `gap q` at share `q` is negative below `threshold` and positive above it, the
threshold strictly between 0 and 1. -/
structure Tipping (K : Type*) [Field K] [LinearOrder K] [IsStrictOrderedRing K] where
  gap : K → K
  threshold : K
  pos : 0 < threshold
  lt_one : threshold < 1
  gap_pos_iff : ∀ q, 0 < gap q ↔ threshold < q
  gap_neg_iff : ∀ q, gap q < 0 ↔ q < threshold

namespace Tipping

variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K] (t : Tipping K)

/-- Nobody using B: staying with A pays strictly. -/
theorem basin_zero : t.gap 0 < 0 := (t.gap_neg_iff 0).2 t.pos

/-- Everybody using B: B pays strictly. Two basins. -/
theorem basin_one : 0 < t.gap 1 := (t.gap_pos_iff 1).2 t.lt_one

/-- The threshold is the only share at which neither pays more. -/
theorem crossing_unique {q : K} (h : t.gap q = 0) : q = t.threshold := by
  rcases lt_trichotomy q t.threshold with hq | hq | hq
  · exact absurd ((t.gap_neg_iff q).2 hq) (by rw [h]; exact lt_irrefl 0)
  · exact hq
  · exact absurd ((t.gap_pos_iff q).2 hq) (by rw [h]; exact lt_irrefl 0)

/-- Tolerance: a minority at or below the threshold never makes switching pay. -/
theorem tolerates {q : K} (h : q ≤ t.threshold) : ¬ 0 < t.gap q :=
  fun hp => absurd ((t.gap_pos_iff q).1 hp) (not_lt.2 h)

end Tipping

/-! ## Deepening -/

/-- `deep` pulls further from `centre` than `shallow` does, on both sides, within `(lo, hi)`. -/
structure Deepening (K : Type*) [LinearOrder K] where
  shallow : K → K
  deep : K → K
  centre : K
  lo : K
  hi : K
  below : ∀ c, lo < c → c < centre → deep c < shallow c
  above : ∀ c, centre < c → c < hi → shallow c < deep c

/-- Deepenings chain: if `e` deepens what `d` deepened to, then `e` deepens `d`'s start. -/
def Deepening.trans {K : Type*} [LinearOrder K] (d e : Deepening K) (h : e.shallow = d.deep)
    (hc : e.centre = d.centre) (hl : e.lo = d.lo) (hh : e.hi = d.hi) : Deepening K where
  shallow := d.shallow
  deep := e.deep
  centre := d.centre
  lo := d.lo
  hi := d.hi
  below c h1 h2 := by
    have := e.below c (hl ▸ h1) (hc ▸ h2)
    rw [h] at this
    exact this.trans (d.below c h1 h2)
  above c h1 h2 := by
    have := e.above c (hc ▸ h1) (hh ▸ h2)
    rw [h] at this
    exact (d.above c h1 h2).trans this

/-! ## Monotone along a measure -/

/-- The response `f` never falls as the measure `μ` rises. -/
def MonotoneAlong {α β γ : Type*} [Preorder β] [Preorder γ] (μ : α → β) (f : α → γ) : Prop :=
  ∀ a b, μ a ≤ μ b → f a ≤ f b

/-- The response `f` never rises as the measure `μ` rises. -/
def AntitoneAlong {α β γ : Type*} [Preorder β] [Preorder γ] (μ : α → β) (f : α → γ) : Prop :=
  ∀ a b, μ a ≤ μ b → f b ≤ f a

namespace MonotoneAlong

variable {α β γ δ : Type*} [Preorder β]

/-- Parity: equal measure, equal response. -/
theorem eq_of_eq [PartialOrder γ] {μ : α → β} {f : α → γ} (h : MonotoneAlong μ f) {a b : α} (e : μ a = μ b) :
    f a = f b :=
  le_antisymm (h a b e.le) (h b a e.ge)

/-- Re-scaling the response by a monotone map keeps the shape. -/
theorem comp [Preorder γ] [Preorder δ] {μ : α → β} {f : α → γ} {g : γ → δ} (h : MonotoneAlong μ f)
    (hg : Monotone g) : MonotoneAlong μ (g ∘ f) :=
  fun a b e => hg (h a b e)

/-- Along the identity it is Mathlib's `Monotone`. -/
theorem iff_monotone [Preorder γ] {f : β → γ} : MonotoneAlong id f ↔ Monotone f :=
  ⟨fun h a b e => h a b e, fun h a b e => h e⟩

end MonotoneAlong

/-- Parity for the reversed shape: equal measure, equal response. -/
theorem AntitoneAlong.eq_of_eq {α β γ : Type*} [Preorder β] [PartialOrder γ] {μ : α → β} {f : α → γ}
    (h : AntitoneAlong μ f) {a b : α} (e : μ a = μ b) : f a = f b :=
  le_antisymm (h b a e.ge) (h a b e.le)

/-! ## Exact potential -/

/-- An exact potential game: every unilateral change of a player's payoff is the same change of one potential. -/
def ExactPotential {ι : Type*} [DecidableEq ι] {A : ι → Type*} {K : Type*} [AddCommGroup K]
    (u : ι → (∀ i, A i) → K) (Φ : (∀ i, A i) → K) : Prop :=
  ∀ i (s : ∀ i, A i) (a : A i), u i (Function.update s i a) - u i s = Φ (Function.update s i a) - Φ s

/-- No player gains by deviating alone. -/
def IsNash {ι : Type*} [DecidableEq ι] {A : ι → Type*} {K : Type*} [LE K] (u : ι → (∀ i, A i) → K)
    (s : ∀ i, A i) : Prop :=
  ∀ i (a : A i), u i (Function.update s i a) ≤ u i s

/-- In an exact potential game, a profile is a Nash equilibrium exactly when no single move raises the potential. -/
theorem ExactPotential.nash_iff {ι : Type*} [DecidableEq ι] {A : ι → Type*} {K : Type*} [AddCommGroup K]
    [PartialOrder K] [IsOrderedAddMonoid K] {u : ι → (∀ i, A i) → K} {Φ : (∀ i, A i) → K}
    (h : ExactPotential u Φ) (s : ∀ i, A i) :
    IsNash u s ↔ ∀ i (a : A i), Φ (Function.update s i a) ≤ Φ s := by
  constructor
  · intro hn i a
    have e := h i s a
    have := sub_nonpos.2 (hn i a)
    rw [e] at this
    exact sub_nonpos.1 this
  · intro hm i a
    have e := h i s a
    have := sub_nonpos.2 (hm i a)
    rw [← e] at this
    exact sub_nonpos.1 this

/-! ## Onset -/

/-- An onset: the margin is negative (stable) below `critical` and positive (unstable) above it. -/
structure Onset (P K : Type*) [LinearOrder P] [LinearOrder K] [Zero K] where
  margin : P → K
  critical : P
  neg_iff : ∀ p, margin p < 0 ↔ p < critical
  pos_iff : ∀ p, 0 < margin p ↔ critical < p

namespace Onset

variable {P K : Type*} [LinearOrder P] [LinearOrder K] [Zero K] (o : Onset P K)

/-- At the critical parameter the margin is exactly zero. -/
theorem margin_critical : o.margin o.critical = 0 :=
  le_antisymm (not_lt.1 fun h => lt_irrefl _ ((o.pos_iff _).1 h))
    (not_lt.1 fun h => lt_irrefl _ ((o.neg_iff _).1 h))

/-- The critical parameter is the only one at which the margin vanishes. -/
theorem crossing_unique {p : P} (h : o.margin p = 0) : p = o.critical := by
  rcases lt_trichotomy p o.critical with hp | hp | hp
  · exact absurd ((o.neg_iff p).2 hp) (by rw [h]; exact lt_irrefl 0)
  · exact hp
  · exact absurd ((o.pos_iff p).2 hp) (by rw [h]; exact lt_irrefl 0)

/-- Stable at and below the critical parameter. -/
theorem not_unstable {p : P} (h : p ≤ o.critical) : ¬ 0 < o.margin p :=
  fun hp => absurd ((o.pos_iff p).1 hp) (not_lt.2 h)

end Onset

/-- A tipping point is an onset in the share. -/
def Tipping.toOnset {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K] (t : Tipping K) : Onset K K where
  margin := t.gap
  critical := t.threshold
  neg_iff := t.gap_neg_iff
  pos_iff := t.gap_pos_iff

/-! ## Hysteresis -/

/-- Two outcomes: `low` stable below `upper`, `high` stable above `lower`, with `lower < upper`. -/
structure Hysteresis (P S : Type*) [LinearOrder P] where
  stable : P → S → Prop
  low : S
  high : S
  distinct : low ≠ high
  lower : P
  upper : P
  window : lower < upper
  low_iff : ∀ p, stable p low ↔ p < upper
  high_iff : ∀ p, stable p high ↔ lower < p

namespace Hysteresis

variable {P S : Type*} [LinearOrder P] (h : Hysteresis P S)

/-- Inside the window both outcomes are stable: which one holds is decided by history. -/
theorem bistable {p : P} (h1 : h.lower < p) (h2 : p < h.upper) : h.stable p h.low ∧ h.stable p h.high :=
  ⟨(h.low_iff p).2 h2, (h.high_iff p).2 h1⟩

/-- At or below the window's lower edge only `low` is stable. -/
theorem only_low {p : P} (hp : p ≤ h.lower) : h.stable p h.low ∧ ¬ h.stable p h.high :=
  ⟨(h.low_iff p).2 (lt_of_le_of_lt hp h.window), fun hs => absurd ((h.high_iff p).1 hs) (not_lt.2 hp)⟩

/-- At or above the upper edge only `high` is stable. -/
theorem only_high {p : P} (hp : h.upper ≤ p) : ¬ h.stable p h.low ∧ h.stable p h.high :=
  ⟨fun hs => absurd ((h.low_iff p).1 hs) (not_lt.2 hp), (h.high_iff p).2 (lt_of_lt_of_le h.window hp)⟩

end Hysteresis

/-! ## The shapes' Aesop rules (rule set `Shapes`, declared in `TTLib.Core.ShapesRules`) -/

/-- A quotient of a positive denominator is below one when the numerator is below the denominator. -/
theorem div_lt_one_of_lt' {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K] {a b : K} (hb : 0 < b)
    (h : a < b) : a / b < 1 :=
  (div_lt_one hb).2 h

/-- `Monotone` from its unfolding, as a rule a search can back out of. -/
theorem monotone_intro {α β : Type*} [Preorder α] [Preorder β] {f : α → β} (h : ∀ a b, a ≤ b → f a ≤ f b) :
    Monotone f :=
  fun a b => h a b

/-- `Antitone` from its unfolding. -/
theorem antitone_intro {α β : Type*} [Preorder α] [Preorder β] {f : α → β} (h : ∀ a b, a ≤ b → f b ≤ f a) :
    Antitone f :=
  fun a b => h a b

-- `Monotone` stays folded; every route to it can be backed out of (unsafe), the most specific tried first.
attribute [aesop unsafe 70% apply (rule_sets := [Shapes])] monotone_nat_of_le_succ
attribute [aesop unsafe 60% apply (rule_sets := [Shapes])] StrictMono.monotone
attribute [aesop unsafe 40% apply (rule_sets := [Shapes])] monotone_intro antitone_intro
attribute [aesop norm unfold (rule_sets := [Shapes])] MonotoneAlong AntitoneAlong
attribute [aesop norm simp (rule_sets := [Shapes])] sub_pos sub_neg
attribute [aesop safe apply (rule_sets := [Shapes])] div_pos add_pos lt_add_of_pos_right div_lt_one_of_lt'

open Lean Elab Tactic in
/-- Close a goal by linear arithmetic over the hypotheses. -/
@[aesop unsafe 40% tactic (rule_sets := [Shapes])]
def byLinarith : TacticM Unit := do evalTactic (← `(tactic| linarith))

open Lean Elab Tactic in
/-- Close a positivity goal. -/
@[aesop unsafe 40% tactic (rule_sets := [Shapes])]
def byPositivity : TacticM Unit := do evalTactic (← `(tactic| positivity))

end TTLib.Shapes
