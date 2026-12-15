/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P3
import TTLib.Papers.P4
import TTLib.Papers.P7
import TTLib.Books.Economics
import TTLib.Books.PPE.LegitimacyJudge
import TTLib.Books.PPE.TwoTimescalesJudge
import TTLib.Books.PPE.ColonialHistoryJudge
import TTLib.Books.PPE.ConditionalCooperationJudge
import TTLib.Theories.Voting
import TTLib.Theories.Bargaining
import TTLib.Theories.Poverty
import TTLib.Theories.PublicGoodsMix
import TTLib.Books.PPE.PovertyJudge
import TTLib.Books.PPE.RegimesJudge
import TTLib.Books.PPE.WallsJudge
import TTLib.Books.PPE.StepsJudge
import TTLib.Books.PPE.ElectoratesJudge
import TTLib.Theories.SocialChoice
import TTLib.Theories.DecidableStats
import TTLib.Books.PPE.PublicGoodsJudge
import TTLib.Theories.Shapes

/-!
# Philosophy, politics and economics · the Fractal Thesis's book

A book restates the papers: each ledger row is chained to the chapter that carries it, to the
programme's Lean as stated there (`type_of%`), or to the books' common claims; open rows are
readings, hypotheses and sourced results the model does not record.

Source: `books/T-Theory/ppe/book-ppe.md`. Includes: P4, P7, P20, P3, P1.
-/

namespace TTLib.Books.PPE

open TTLib TTLib.Label TTLib.Books

opaque row1 : Prop

def c1 : Claim where
  id := "PPE.ledger-1"
  text := "The Mandate Consensus Propagator is a PPE response-kernel framing."
  statement := row1

opaque row2 : Prop

def c2 : Claim where
  id := "PPE.ledger-2"
  text := "The scale range for this volume runs from personal agency to markets and institutions."
  statement := row2

def c3 : Claim where
  id := "PPE.ledger-3"
  text := "Preference can be modelled as a gradient in an affective energy landscape."
  statement := Papers.P1.cForce.statement

instance [h : Witness Papers.P1.cForce] : Witness c3 := .of h.proof
instance [r : Refutation Papers.P1.cForce] : Refutation c3 := .of r.disproof

opaque row4 : Prop

def c4 : Claim where
  id := "PPE.ledger-4"
  text := "Rationality-as-landscape-navigation is a philosophical interpretation, not a Lean \
      theorem."
  statement := row4

opaque row5 : Prop

def c5 : Claim where
  id := "PPE.ledger-5"
  text := "Field health does not settle theories of well-being."
  statement := row5

opaque row6 : Prop

def c6 : Claim where
  id := "PPE.ledger-6"
  text := "Capabilities can be analogised to accessible valued basins plus feasible paths."
  statement := row6

opaque row7 : Prop

def c7 : Claim where
  id := "PPE.ledger-7"
  text := "Institutions can be modelled as constraints on social attractor space."
  statement := row7

opaque row8 : Prop

def c8 : Claim where
  id := "PPE.ledger-8"
  text := "Rights-as-topological-invariants is promising but not operationally proved."
  statement := row8

opaque row9 : Prop

def c9 : Claim where
  id := "PPE.ledger-9"
  text := "Rule-of-law-as-ergodicity is an interpretive political mapping."
  statement := row9

opaque row10 : Prop

def c10 : Claim where
  id := "PPE.ledger-10"
  text := "Democratic mandate as propagated collective signal is a PPE analogy."
  statement := row10

def c11 : Claim where
  id := "PPE.ledger-11"
  text := "Nash equilibria can be represented by Hopfield stationary-point or minimum structure \
      only for suitable game classes."
  statement := Economics.c1.statement

instance [h : Witness Economics.c1] : Witness c11 := .of h.proof
instance [r : Refutation Economics.c1] : Refutation c11 := .of r.disproof

opaque row12 : Prop

def c12 : Claim where
  id := "PPE.ledger-12"
  text := "Market crashes as phase transitions remain a testable economic hypothesis."
  statement := row12

opaque row13 : Prop

def c13 : Claim where
  id := "PPE.ledger-13"
  text := "Regulation as a source term is a modelling proposal constrained by legitimacy and \
      rights."
  statement := row13

opaque row14 : Prop

def c14 : Claim where
  id := "PPE.ledger-14"
  text := "Arrow's theorem blocks simple preference aggregation under its stated axioms."
  statement := row14

opaque row15 : Prop

def c15 : Claim where
  id := "PPE.ledger-15"
  text := "Sen's liberal paradox and capability approach constrain welfare readings."
  statement := row15

opaque row16 : Prop

def c16 : Claim where
  id := "PPE.ledger-16"
  text := "Lived-experience material is testimony and hypothesis, not clinical validation."
  statement := row16

opaque row20 : Prop

def c20 : Claim where
  id := "PPE.ledger-20"
  text := "No real `sorry` remains in the programme's own Lean (five were closed in October \
      2026); axioms remain, so no global \"everything is proved\" claim is made."
  statement := row20

opaque row21 : Prop

def c21 : Claim where
  id := "PPE.ledger-21"
  text := "Consciousness and Russellian metaphysics are intentionally deferred to the philosophy \
      volume."
  statement := row21

opaque row22 : Prop

def c22 : Claim where
  id := "PPE.ledger-22"
  text := "A PPE claim ledger is the recommended next research instrument."
  statement := row22

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([interpretive], c1),
   ([interpretive], c2),
   ([kernelVerified], c3),
   ([interpretive], c4),
   ([openHypothesis], c5),
   ([interpretive], c6),
   ([interpretive], c7),
   ([openHypothesis], c8),
   ([interpretive], c9),
   ([interpretive], c10),
   ([kernelVerified], c11),
   ([openHypothesis], c12),
   ([interpretive], c13),
   ([interpretive], c14),
   ([interpretive], c15),
   ([interpretive], c16),
   ([simulated], cStatevector),
   ([kernelVerified], cLean),
   ([derivedUnderAssumptions], cRegistry),
   ([empiricalResult], c20),
   ([interpretive], c21),
   ([openHypothesis], c22),
   ([kernelVerified], Theories.SocialChoice.cOrdering),
   ([kernelVerified], Theories.SocialChoice.cNoDictator),
   ([kernelVerified], Theories.SocialChoice.cDropsOrdinalIIA),
   ([kernelVerified], Theories.SocialChoice.cCUC),
   ([empiricalResult], LegitimacyJudge.cL2),
   ([empiricalResult], TwoTimescalesJudge.cD1),
   ([empiricalResult], TwoTimescalesJudge.cD2),
   ([empiricalResult], TwoTimescalesJudge.cD3),
   ([empiricalResult], ColonialHistoryJudge.cS1),
   ([empiricalResult], ColonialHistoryJudge.cS2),
   ([empiricalResult], ColonialHistoryJudge.cS3),
   ([kernelVerified], ConditionalCooperationJudge.cContraction),
   ([empiricalResult], ConditionalCooperationJudge.cC1),
   ([kernelVerified], Theories.Voting.cCycle),
   ([kernelVerified], Theories.Voting.cBorda),
   ([kernelVerified], Theories.Voting.cManipulable),
   ([empiricalResult], ElectoratesJudge.cV1),
   ([empiricalResult], ElectoratesJudge.cV2),
   ([empiricalResult], ElectoratesJudge.cV3),
   ([kernelVerified], Theories.Bargaining.cNash),
   ([kernelVerified], Theories.Bargaining.cUnits),
   ([kernelVerified], Theories.Bargaining.cRubinstein),
   ([kernelVerified], Theories.Bargaining.cUltimatum),
   ([kernelVerified], Theories.Poverty.cProduct),
   ([kernelVerified], Theories.Poverty.cDepth),
   ([kernelVerified], Theories.PublicGoodsMix.cSlide),
   ([kernelVerified], Theories.PublicGoodsMix.cTipping),
   ([kernelVerified], Theories.SocialChoice.cLevels),
   ([empiricalResult], PovertyJudge.cM1),
   ([empiricalResult], PovertyJudge.cM2),
   ([empiricalResult], PovertyJudge.cM3),
   ([empiricalResult], RegimesJudge.cR1),
   ([empiricalResult], RegimesJudge.cR2),
   ([empiricalResult], RegimesJudge.cR3),
   ([empiricalResult], WallsJudge.cW3),
   ([empiricalResult], StepsJudge.cK2),
   ([kernelVerified], Theories.DecidableStats.cCorr),
   ([empiricalResult], PublicGoodsJudge.cT1),
   ([empiricalResult], PublicGoodsJudge.cG1),
   ([empiricalResult], PublicGoodsJudge.cG3),
   ([empiricalResult], PublicGoodsJudge.cHG1),
   ([empiricalResult], PublicGoodsJudge.cHG2),
   ([empiricalResult], PublicGoodsJudge.cHG3),
   ([kernelVerified], Theories.Shapes.cTolerance),
   ([kernelVerified], Theories.Conventions.cRewardLowers),
   ([kernelVerified], Theories.Conventions.cAnyMinority)]

#labels ledger

/-- The book's claims: its ledger, and the included papers'. -/
def claims : List Claim :=
  ledger.map (·.2) ++ [ConditionalCooperationJudge.cC2, ConditionalCooperationJudge.cC3, PublicGoodsJudge.cT2, PublicGoodsJudge.cT3, PublicGoodsJudge.cG2, PublicGoodsJudge.cHR, PublicGoodsJudge.cA1, PublicGoodsJudge.cA2, PublicGoodsJudge.cA3, LegitimacyJudge.cL1, LegitimacyJudge.cL3, Theories.SocialChoice.cArrow,
    Theories.SocialChoice.cComparable, WallsJudge.cW1, WallsJudge.cW2, StepsJudge.cK1] ++ Papers.P4.claims ++ Papers.P7.claims ++ Papers.P20.claims ++ Papers.P3.claims ++ Papers.P1.claims

#status claims

end TTLib.Books.PPE
