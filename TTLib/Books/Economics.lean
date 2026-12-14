/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P3
import TTLib.Papers.P4
import TTLib.Papers.P12
import TTLib.Papers.P19
import TTLib.Books.Economics.EdsBarrierJudge
import TTLib.Books.Economics.CriticalityJudge
import TTLib.Books.Economics.PrecursorsJudge
import TTLib.Theories.Mechanism
import TTLib.Theories.EquityDefaultSwap

/-!
# Economics · the Fractal Thesis's book

A book restates the papers: each ledger row is chained to the chapter that carries it, to the
programme's Lean as stated there (`type_of%`), or to the books' common claims; open rows are
readings, hypotheses and sourced results the model does not record.

Source: `books/T-Theory/economics/book-economics.md`. Includes: P19, P12, P4, P3, P1.
-/

namespace TTLib.Books.Economics

open TTLib TTLib.Label TTLib.Books

def c1 : Claim where
  id := "Economics.ledger-1"
  text := "The Nash--Hopfield mapping is exact for exact potential games when $H=-\\Phi$ and \
      neighbourhoods match."
  statement := ∀ {n : ℕ} {S : Fin n → Type} (u : Fin n → (∀ i, S i) → ℝ) (Φ : (∀ i, S i) → ℝ),
    (∀ i x y, u i (Function.update x i y) - u i x = Φ (Function.update x i y) - Φ x) →
    ∀ x, (∀ i y, u i (Function.update x i y) ≤ u i x) ↔
      ∀ i y, -Φ x ≤ -Φ (Function.update x i y)

/-- An exact potential game: a profile is a Nash equilibrium iff no unilateral deviation lowers
    `H = -Φ`. -/
instance : Witness c1 := .of fun u Φ hΦ x => by
  constructor
  · intro h i y; have := h i y; have := hΦ i x y; linarith
  · intro h i y; have := h i y; have := hΦ i x y; linarith

opaque row2 : Prop

def c2 : Claim where
  id := "Economics.ledger-2"
  text := "General Nash games need not admit a Hopfield energy."
  statement := row2

def c3 : Claim where
  id := "Economics.ledger-3"
  text := "Symmetric pairwise binary interaction games are natural Hopfield-style economic models."
  statement := Papers.P3.cDescent.statement

instance [h : Witness Papers.P3.cDescent] : Witness c3 := .of h.proof
instance [r : Refutation Papers.P3.cDescent] : Refutation c3 := .of r.disproof

def c4 : Claim where
  id := "Economics.ledger-4"
  text := "One-shot Prisoner's Dilemma cooperation is not a Nash equilibrium before institutional \
      payoff transformation."
  statement := ∀ T R : ℝ, R < T → ¬ ∀ defect : Bool, (if defect then T else R) ≤ R

/-- With the temptation `T` above the reward `R`, defecting from mutual cooperation pays. -/
instance : Witness c4 := .of fun T R h hne => by
  have := hne true; simp at this; linarith

opaque row5 : Prop

def c5 : Claim where
  id := "Economics.ledger-5"
  text := "Mechanism design can be read as landscape engineering without reducing welfare to \
      stability."
  statement := row5

opaque row6 : Prop

def c6 : Claim where
  id := "Economics.ledger-6"
  text := "Market crashes as phase transitions remain an empirical research hypothesis."
  statement := row6

opaque row7 : Prop

def c7 : Claim where
  id := "Economics.ledger-7"
  text := "Financial criticality requires order parameters, control parameters, observables, and \
      out-of-sample tests."
  statement := row7

opaque row8 : Prop

def c8 : Claim where
  id := "Economics.ledger-8"
  text := "Effective market temperature is model-dependent and not identical to volatility."
  statement := row8

opaque row9 : Prop

def c9 : Claim where
  id := "Economics.ledger-9"
  text := "WKB regulatory thresholds require a stochastic dynamics and action model before policy \
      use."
  statement := row9

def c10 : Claim where
  id := "Economics.ledger-10"
  text := "The swarm propagator proves O($N^2$) beats O($NK$) only when $0<N<K$."
  statement := type_of% @SomaField.SwarmPropagator.propagator_beats_classical

instance : Witness c10 := .of @SomaField.SwarmPropagator.propagator_beats_classical

def c11 : Claim where
  id := "Economics.ledger-11"
  text := "The global optimality of Green's-function coordination depends on assumptions beyond \
      the arithmetic inequality."
  statement := Papers.P12.cSwarmRepaired.statement

instance [h : Witness Papers.P12.cSwarmRepaired] : Witness c11 := .of h.proof
instance [r : Refutation Papers.P12.cSwarmRepaired] : Refutation c11 := .of r.disproof

opaque row13 : Prop

def c13 : Claim where
  id := "Economics.ledger-13"
  text := "Behavioural-economics phenomena can be modelled as landscape features only as testable \
      translations."
  statement := row13

opaque row14 : Prop

def c14 : Claim where
  id := "Economics.ledger-14"
  text := "Black--Scholes is a valid precedent for disciplined mathematical co-identification \
      across domains."
  statement := row14

opaque row17 : Prop

def c17 : Claim where
  id := "Economics.ledger-17"
  text := "The economics translation is a domain model, not an ontological claim that markets feel."
  statement := row17

opaque row18 : Prop

def c18 : Claim where
  id := "Economics.ledger-18"
  text := "No investment, legal, or regulatory advice is provided."
  statement := row18

opaque row19 : Prop

def c19 : Claim where
  id := "Economics.ledger-19"
  text := "Empirical validation should use controlled games, agent-based tests, and \
      market/institutional datasets with negative controls."
  statement := row19

opaque row20 : Prop

def c20 : Claim where
  id := "Economics.ledger-20"
  text := "Stability, efficiency, justice, and legitimacy remain distinct evaluative criteria."
  statement := row20

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([kernelVerified], c1),
   ([interpretive], c2),
   ([kernelVerified], c3),
   ([kernelVerified], c4),
   ([interpretive], c5),
   ([openHypothesis], c6),
   ([openHypothesis], c7),
   ([openHypothesis], c8),
   ([openHypothesis], c9),
   ([kernelVerified], c10),
   ([derivedUnderAssumptions], c11),
   ([simulated], cReachability),
   ([openHypothesis], c13),
   ([interpretive], c14),
   ([kernelVerified], cLean),
   ([derivedUnderAssumptions], cRegistry),
   ([interpretive], c17),
   ([interpretive], c18),
   ([openHypothesis], c19),
   ([interpretive], c20),
   ([kernelVerified], Theories.EquityDefaultSwap.cContains),
   ([empiricalResult], CriticalityJudge.cC1),
   ([empiricalResult], CriticalityJudge.cC2),
   ([empiricalResult], CriticalityJudge.cC3),
   ([empiricalResult], PrecursorsJudge.cP1),
   ([empiricalResult], PrecursorsJudge.cK1),
   ([empiricalResult], PrecursorsJudge.cK2),
   ([kernelVerified], Theories.Mechanism.cVickrey),
   ([kernelVerified], Theories.Mechanism.cFirst)]

#labels ledger

/-- The book's claims: its ledger, and the included papers'. -/
def claims : List Claim :=
  ledger.map (·.2) ++ [Theories.Mechanism.cPremise, PrecursorsJudge.cP2, EdsBarrierJudge.cE1, EdsBarrierJudge.cE2, EdsBarrierJudge.cE3,
    Theories.EquityDefaultSwap.cStructural] ++ Papers.P19.claims ++ Papers.P12.claims ++ Papers.P4.claims ++ Papers.P3.claims ++ Papers.P1.claims

#status claims

end TTLib.Books.Economics
