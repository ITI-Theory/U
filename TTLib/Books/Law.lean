/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Concepts.Levels
import TTLib.Papers.P3
import TTLib.Papers.P4
import TTLib.Papers.P5
import TTLib.Books.Law.SentencingJudge
import TTLib.Theories.Proportionality
import TTLib.Books.Law.SentencingTheory
import TTLib.Books.Law.UkGuidelinesJudge
import TTLib.Books.Law.MinnesotaJudge
import TTLib.Books.Law.RecidivismJudge
import TTLib.Books.Law.CarePoliticsJudge
import TTLib.Theories.ProportionalityGrid
import TTLib.Books.Law.UkExchangeJudge
import TTLib.Theories.Fairness
import TTLib.Books.Law.CompasJudge
import TTLib.Theories.ProofStandard
import TTLib.Theories.ForwardLooking
import TTLib.Books.Law.ForwardJudge
import TTLib.Theories.Presumption
import TTLib.Books.Law.AfterCrisisJudge
import TTLib.Theories.PleaReduction
import TTLib.Books.Law.VeracityJudge
import TTLib.Books.Law.AgeRecordJudge
import TTLib.Books.Law.PrisonOrderJudge
import TTLib.Books.Law.RightsInvariantJudge

/-!
# Law · the Fractal Thesis's book

A book restates the papers: each ledger row is chained to the chapter that carries it, to the
programme's Lean as stated there (`type_of%`), or to the books' common claims; open rows are
readings, hypotheses and sourced results the model does not record.

Source: `books/T-Theory/law/book-law.md`. Includes: P4, P20, P3, P1, P5.
-/

namespace TTLib.Books.Law

open TTLib TTLib.Label TTLib.Books

opaque row1 : Prop

def c1 : Claim where
  id := "Law.ledger-1"
  text := s!"The law volume's G-ID is the Rights Invariant at level {(Levels.coordinate "society-city").getD 0} \
    ({((Profiles.all.find? (·.id == "society-city")).map (·.name)).getD ""})."
  statement := row1

opaque row2 : Prop

def c2 : Claim where
  id := "Law.ledger-2"
  text := "The book offers no legal advice and does not state current doctrine for any \
      jurisdiction."
  statement := row2

opaque row3 : Prop

def c3 : Claim where
  id := "Law.ledger-3"
  text := "Legal norms can be modelled as modifications of social attractor landscapes."
  statement := row3

opaque row4 : Prop

def c4 : Claim where
  id := "Law.ledger-4"
  text := "Rights-as-topological-invariants is an interpretive reading until operationalised."
  statement := row4

opaque row5 : Prop

def c5 : Claim where
  id := "Law.ledger-5"
  text := "Persistent homology of rights is a proposed empirical research programme."
  statement := row5

opaque row6 : Prop

def c6 : Claim where
  id := "Law.ledger-6"
  text := "Rule of law as ergodicity is an interpretive translation of equality before law."
  statement := row6

opaque row7 : Prop

def c7 : Claim where
  id := "Law.ledger-7"
  text := "Ergodicity defect across legal processes is testable only with careful controls."
  statement := row7

opaque row8 : Prop

def c8 : Claim where
  id := "Law.ledger-8"
  text := "Legal uncertainty can be modelled as attractor fragmentation or small spectral gap."
  statement := row8

opaque row9 : Prop

def c9 : Claim where
  id := "Law.ledger-9"
  text := "Regulation can be represented as a source term $J_{\\text{law}}(t)$."
  statement := row9

opaque row10 : Prop

def c10 : Claim where
  id := "Law.ledger-10"
  text := "Regulatory optimal-control claims require a specified state space and target function."
  statement := row10

opaque row11 : Prop

def c11 : Claim where
  id := "Law.ledger-11"
  text := "Constitutional law can be read as meta-constraint on permissible legal transformations."
  statement := row11

opaque row12 : Prop

def c12 : Claim where
  id := "Law.ledger-12"
  text := "Hart's rule of recognition maps only partially to meta-constraint language."
  statement := row12

opaque row13 : Prop

def c13 : Claim where
  id := "Law.ledger-13"
  text := "Fuller's legality principles can be read as guidance-stability conditions."
  statement := row13

opaque row14 : Prop

def c14 : Claim where
  id := "Law.ledger-14"
  text := "Dworkinian integrity can be read as continuity constraint in legal interpretation."
  statement := row14

opaque row15 : Prop

def c15 : Claim where
  id := "Law.ledger-15"
  text := "Razian authority can be read as legitimate path-shaping for reasons subjects already \
      have."
  statement := row15

opaque row16 : Prop

def c16 : Claim where
  id := "Law.ledger-16"
  text := "Law-and-economics transaction costs can be read as legal landscape geometry."
  statement := row16

opaque row17 : Prop

def c17 : Claim where
  id := "Law.ledger-17"
  text := "Stable landscapes can be unjust; topology does not supply normativity by itself."
  statement := row17

opaque row22 : Prop

def c22 : Claim where
  id := "Law.ledger-22"
  text := "The legal field programme needs negative controls and falsification criteria."
  statement := row22

opaque row23 : Prop

def c23 : Claim where
  id := "Law.ledger-23"
  text := "Institutional substrate matters: rights require carriers, procedures, funding, and \
      enforcement."
  statement := row23

opaque row24 : Prop

def c24 : Claim where
  id := "Law.ledger-24"
  text := "A legal propagator could be estimated as institutional impulse response."
  statement := row24

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([interpretive], c1),
   ([interpretive], c2),
   ([interpretive], c3),
   ([interpretive], c4),
   ([openHypothesis], c5),
   ([interpretive], c6),
   ([openHypothesis], c7),
   ([openHypothesis], c8),
   ([interpretive], c9),
   ([openHypothesis], c10),
   ([interpretive], c11),
   ([interpretive], c12),
   ([interpretive], c13),
   ([interpretive], c14),
   ([interpretive], c15),
   ([interpretive], c16),
   ([interpretive], c17),
   ([kernelVerified], cLean),
   ([empiricalResult], cRegistry),
   ([empiricalResult], cNoSorry),
   ([simulated], cStatevector),
   ([openHypothesis], c22),
   ([interpretive], c23),
   ([openHypothesis], c24),
   ([empiricalResult], SentencingJudge.cP1),
   ([empiricalResult], SentencingJudge.cP2),
   ([kernelVerified], Theories.Proportionality.cAnchoring),
   ([kernelVerified], Theories.Proportionality.cParity),
   ([kernelVerified], Theories.Proportionality.cPlateau),
   ([empiricalResult], SentencingTheory.cOrdinal),
   ([empiricalResult], UkGuidelinesJudge.cU1),
   ([empiricalResult], UkGuidelinesJudge.cU2),
   ([empiricalResult], MinnesotaJudge.cM1),
   ([empiricalResult], RecidivismJudge.cR1),
   ([empiricalResult], RecidivismJudge.cR2),
   ([empiricalResult], RecidivismJudge.cR3),
   ([empiricalResult], CarePoliticsJudge.cI1),
   ([empiricalResult], CarePoliticsJudge.cI2),
   ([kernelVerified], Theories.Proportionality.TwoAxis.cAxes),
   ([kernelVerified], Theories.Proportionality.TwoAxis.cTradeoff),
   ([kernelVerified], Theories.Proportionality.TwoAxis.cExchange),
   ([empiricalResult], UkExchangeJudge.cE1),
   ([empiricalResult], UkExchangeJudge.cE2),
   ([empiricalResult], UkExchangeJudge.cE3),
   ([empiricalResult], UkExchangeJudge.cE4),
   ([kernelVerified], Theories.Fairness.cIdentity),
   ([kernelVerified], Theories.Fairness.cImpossibility),
   ([empiricalResult], CompasJudge.cG1),
   ([empiricalResult], CompasJudge.cG2),
   ([empiricalResult], CompasJudge.cV1),
   ([empiricalResult], CompasJudge.cV3),
   ([empiricalResult], CompasJudge.cV4),
   ([kernelVerified], Theories.ProofStandard.cThreshold),
   ([kernelVerified], Theories.ProofStandard.cRatio),
   ([kernelVerified], Theories.ForwardLooking.cIndependent),
   ([empiricalResult], ForwardJudge.cF1),
   ([empiricalResult], ForwardJudge.cF2),
   ([empiricalResult], ForwardJudge.cF3),
   ([kernelVerified], Theories.Presumption.cBlinds),
   ([kernelVerified], Theories.Presumption.cNumbers),
   ([kernelVerified], Theories.PleaReduction.cMono),
   ([kernelVerified], Theories.PleaReduction.cFloor),
   ([empiricalResult], VeracityJudge.cT1),
   ([empiricalResult], VeracityJudge.cT2),
   ([empiricalResult], VeracityJudge.cT3),
   ([empiricalResult], AgeRecordJudge.cA1),
   ([empiricalResult], AgeRecordJudge.cA3),
   ([empiricalResult], PrisonOrderJudge.cW1),
   ([empiricalResult], PrisonOrderJudge.cW2),
   ([empiricalResult], PrisonOrderJudge.cW3),
   ([empiricalResult], RightsInvariantJudge.cK1),
   ([empiricalResult], RightsInvariantJudge.cK2),
   ([empiricalResult], RightsInvariantJudge.cK3)]

#labels ledger

/-- The book's claims: its ledger, and the included papers'. -/
def claims : List Claim :=
  ledger.map (·.2) ++ [AgeRecordJudge.cA2, VeracityJudge.cT4, AfterCrisisJudge.cH1, AfterCrisisJudge.cH2, AfterCrisisJudge.cH3, CompasJudge.cV2, MinnesotaJudge.cM3, MinnesotaJudge.cM4, RecidivismJudge.cR4, CarePoliticsJudge.cI3, CarePoliticsJudge.cI4, SentencingJudge.cP3, SentencingJudge.cP4, Theories.Proportionality.cConsensus] ++ Papers.P4.claims ++ Papers.P20.claims ++ Papers.P3.claims ++ Papers.P1.claims ++ Papers.P5.claims

#status claims

end TTLib.Books.Law
