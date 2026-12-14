/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Tactic.Linarith
import TTLib.Core.Claims

/-!
# Mechanism design as a model: the second-price auction (ISS-176, the Economics volume; ISS-141)

Mechanism design asks how to set the rules of a game so that people acting in their own interest produce the outcome
the designer wants. Its first theorem is Vickrey's (1961): in a sealed-bid auction where the highest bidder wins and
pays the highest of the other bids, bidding one's true value is weakly dominant, whatever the others bid. Written here
as the programme's other theories are: the rules as a payoff, the theorem about the rules, the premise about people
(that they bid in their own interest) beside it.

One bidder's view: their value `v`, their bid `x`, and `p`, the highest of the other bids. They win if their bid
exceeds `p` (a tie is lost, the worst case for the bidder) and then pay `p`.
-/

namespace TTLib.Theories.Mechanism

/-- The bidder's payoff in the second-price auction: value minus price if they win, nothing if they lose. -/
def payoff (v x p : ℚ) : ℚ := if p < x then v - p else 0

/-- Vickrey's theorem: bidding the true value is weakly dominant, against every highest rival bid. -/
theorem truthful_dominant (v x p : ℚ) : payoff v x p ≤ payoff v v p := by
  unfold payoff
  by_cases hx : p < x <;> by_cases hv : p < v <;> simp only [hx, hv, if_true, if_false]
  · exact le_refl _
  · linarith [not_lt.mp hv]
  · linarith
  · exact le_refl _

/-- In the first-price auction (the winner pays their own bid), truth-telling is never better than shading: bidding
one's value wins nothing. -/
def payoffFirst (v x p : ℚ) : ℚ := if p < x then v - x else 0

theorem first_price_truth_zero (v p : ℚ) : payoffFirst v v p = 0 := by
  unfold payoffFirst; split_ifs <;> simp

def cVickrey : Claim where
  id := "Mechanism.vickrey-truthful"
  text := "Within the second-price auction's rules, bidding one's true value is weakly dominant: no other bid pays more, \\
    whatever the highest rival bid (Vickrey 1961). A theorem about the rules."
  statement := ∀ v x p : ℚ, payoff v x p ≤ payoff v v p

instance : Witness cVickrey := .of truthful_dominant

def cFirst : Claim where
  id := "Mechanism.first-price-truth-zero"
  text := "In the first-price auction, bidding one's true value always pays nothing: the rules reward shading."
  statement := ∀ v p : ℚ, payoffFirst v v p = 0

instance : Witness cFirst := .of first_price_truth_zero

/-- The premise about people: that bidders bid in their own interest, as the payoff says. -/
opaque biddersSelfInterested : Prop

def cPremise : Claim where
  id := "Mechanism.self-interest-premise"
  text := "Premise: bidders bid to maximise the payoff the rules define. Laboratory bidders in second-price auctions often \\
    overbid, so the premise is open."
  statement := biddersSelfInterested

def claims : List Claim := [cVickrey, cFirst, cPremise]

end TTLib.Theories.Mechanism
