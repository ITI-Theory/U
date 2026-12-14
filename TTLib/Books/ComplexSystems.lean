/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P4
import TTLib.Papers.P12
import TTLib.Papers.P16
import TTLib.Papers.P17
import TTLib.Papers.P19
import TTLib.Books.ComplexSystems.EarlyWarningJudge
import TTLib.Books.ComplexSystems.FlockJudge
import TTLib.Books.ComplexSystems.LadderJudge
import TTLib.Books.ComplexSystems.PoleJudge
import TTLib.Books.ComplexSystems.SizeJudge
import TTLib.Books.ComplexSystems.RGJudge
import TTLib.Books.ComplexSystems.RGClockJudge
import TTLib.Books.ComplexSystems.TrafficJudge
import TTLib.Books.ComplexSystems.CrowdJudge
import TTLib.Books.ComplexSystems.CrowdFvdJudge
import TTLib.Books.ComplexSystems.CrowdCfsmJudge
import TTLib.Books.ComplexSystems.CrowdAnticipationJudge
import TTLib.Books.ComplexSystems.CrowdTwoGapJudge
import TTLib.Books.ComplexSystems.CrowdFoldJudge
import TTLib.Theories.RingStability
import TTLib.Books.ComplexSystems.PoleGnutellaJudge
import TTLib.Books.ComplexSystems.PoleSelectJudge
import TTLib.Books.ComplexSystems.PoleSelect3Judge
import TTLib.Books.ComplexSystems.PoleMPJudge
import TTLib.Books.ComplexSystems.BreakJudge
import TTLib.Books.ComplexSystems.RestoreJudge
import TTLib.Books.ComplexSystems.DriveJudge

/-!
# Complex systems · the Fractal Thesis's book

A book restates the papers: each ledger row is chained to the chapter that carries it, to the
programme's Lean as stated there (`type_of%`), or to the books' common claims; open rows are
readings, hypotheses and sourced results the model does not record.

Source: `books/T-Theory/complex-systems/book-complex-systems.md`. Includes: P11, P16, P19, P17, P1,
P4. Its own tests: `ComplexSystems.EarlyWarningJudge` (critical slowing before Greenland's abrupt warmings, NGRIP),
`ComplexSystems.FlockJudge` (a flock steered by a dictator, a one-step kernel or no centre, simulated),
`ComplexSystems.LadderJudge` (how few stubborn members hold a flock without a centre),
`ComplexSystems.PoleJudge` (the outbreak threshold against the network propagator's first pole, ca-GrQc),
`ComplexSystems.SizeJudge` (the stubborn line at three sizes),
`ComplexSystems.RGJudge` (the flock renormalised: block coarse-graining of the zero-centre flock),
`ComplexSystems.RGClockJudge` (the same blocks on their own clock, time rescaled with the block),
`ComplexSystems.TrafficJudge` (the phantom jam on a ring road as a pole crossing, Bando's optimal-velocity model),
`ComplexSystems.CrowdJudge` (stop-and-go in a single file of walkers against the measured even flow's linear stability),
`ComplexSystems.PoleGnutellaJudge` (the threshold as a pole on a network without cliques),
`ComplexSystems.PoleSelectJudge` (the selection rule: the first spanning pole),
`ComplexSystems.PoleSelect3Judge` (the rule's real test, a third network),
`ComplexSystems.PoleMPJudge` (the propagator, not the pole: message passing on the three),
`ComplexSystems.BreakJudge` (breaking and restoring order: the bad-apple asymmetry),
`ComplexSystems.RestoreJudge` (restoring order with committed members),
`ComplexSystems.DriveJudge` (the common drive and the coupling: the ballroom),
registered before they were judged (ISS-176).
-/

namespace TTLib.Books.ComplexSystems

open TTLib TTLib.Label TTLib.Books

opaque row1 : Prop

def c1 : Claim where
  id := "ComplexSystems.ledger-1"
  text := "The scale-invariant propagator is this book's guiding G-ID, but physical invariance \
      across all substrates is not established."
  statement := row1

opaque row2 : Prop

def c2 : Claim where
  id := "ComplexSystems.ledger-2"
  text := "The master equation $(\\nabla^2+k^2)G=\\delta$ is a reusable response grammar across \
      several model classes."
  statement := row2

def c3 : Claim where
  id := "ComplexSystems.ledger-3"
  text := "The twenty-scale catalogue is a pedagogical and formal scale architecture, not a \
      measured taxonomy with settled scale count."
  statement := ∀ [Papers.P11.CatalogueAsBranch], Papers.P11.cCatalogueRepaired.statement

/-- The catalogue as repaired (28 Nov, ISS-130): a ladder with compact objects as a branch, in the reading that takes
    it so (the paper's order is refuted, so the row holds under that choice: derived under assumptions). -/
instance [h : Witness Papers.P11.cCatalogueRepaired] : Witness c3 := .of h.proof

opaque row4 : Prop

def c4 : Claim where
  id := "ComplexSystems.ledger-4"
  text := "Scale-invariance derived from compactification is not established for empirical \
      complex systems."
  statement := row4

def c5 : Claim where
  id := "ComplexSystems.ledger-5"
  text := "Hopfield energy provides a finite attractor-landscape model for affective dynamics."
  statement := Papers.P2.cRecap.statement

instance [h : Witness Papers.P2.cRecap] : Witness c5 := .of h.proof
instance [r : Refutation Papers.P2.cRecap] : Refutation c5 := .of r.disproof

opaque row9 : Prop

def c9 : Claim where
  id := "ComplexSystems.ledger-9"
  text := "Consciousness or collective transition as a calibrated phase transition remains a \
      testable proposal."
  statement := row9

opaque row12 : Prop

def c12 : Claim where
  id := "ComplexSystems.ledger-12"
  text := "Geographic landscape as boundary condition is a productive modelling proposal."
  statement := row12

opaque row13 : Prop

def c13 : Claim where
  id := "ComplexSystems.ledger-13"
  text := "Dialect spread, parakeet dynamics, and lake acoustics are candidate \
      co-identifications, not demonstrated ontological identity."
  statement := row13

def c14 : Claim where
  id := "ComplexSystems.ledger-14"
  text := "The swarm propagator's $O(N^2)$ arithmetic comparison holds under its encoded cost \
      assumptions."
  statement := type_of% @SomaField.SwarmPropagator.propagator_beats_classical

instance : Witness c14 := .of @SomaField.SwarmPropagator.propagator_beats_classical

def c15 : Claim where
  id := "ComplexSystems.ledger-15"
  text := "Global optimality of the Green response in swarm coordination depends on assumptions \
      beyond the arithmetic comparison."
  statement := Papers.P12.cSwarmRepaired.statement

instance [h : Witness Papers.P12.cSwarmRepaired] : Witness c15 := .of h.proof
instance [r : Refutation Papers.P12.cSwarmRepaired] : Refutation c15 := .of r.disproof

opaque row16 : Prop

def c16 : Claim where
  id := "ComplexSystems.ledger-16"
  text := "Gestalt principles can be read as basin and coupling phenomena in a field model."
  statement := row16

def c17 : Claim where
  id := "ComplexSystems.ledger-17"
  text := "Topological-obstruction language requires an explicit state space and invariant before \
      it becomes more than analogy."
  statement := Papers.P17.cImpasse.statement

instance [h : Witness Papers.P17.cImpasse] : Witness c17 := .of h.proof
instance [r : Refutation Papers.P17.cImpasse] : Refutation c17 := .of r.disproof

opaque row18 : Prop

def c18 : Claim where
  id := "ComplexSystems.ledger-18"
  text := "Power-law observations alone do not establish criticality or USF scale invariance."
  statement := row18

opaque row19 : Prop

def c19 : Claim where
  id := "ComplexSystems.ledger-19"
  text := "A strong RG claim requires explicit variables, coarse-graining maps, beta functions or \
      learned transformations, and held-out prediction."
  statement := row19

opaque row20 : Prop

def c20 : Claim where
  id := "ComplexSystems.ledger-20"
  text := "Mathematical co-identification authorises theorem transfer only when type signature, \
      boundary conditions, symmetries, and assumptions match."
  statement := row20

opaque row21 : Prop

def c21 : Claim where
  id := "ComplexSystems.ledger-21"
  text := "The programme's strongest near-term tests are within-domain predictions before \
      cross-scale ontological claims."
  statement := row21

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([openHypothesis], c1),
   ([interpretive], c2),
   ([derivedUnderAssumptions], c3),
   ([openHypothesis], c4),
   ([kernelVerified], c5),
   ([kernelVerified], cLean),
   ([derivedUnderAssumptions], cRegistry),
   ([kernelVerified], cThreshold),
   ([openHypothesis], c9),
   ([simulated], cStatevector),
   ([simulated], cReachability),
   ([interpretive], c12),
   ([openHypothesis], c13),
   ([kernelVerified], c14),
   ([derivedUnderAssumptions], c15),
   ([interpretive], c16),
   ([openHypothesis], c17),
   ([interpretive], c18),
   ([openHypothesis], c19),
   ([interpretive], c20),
   ([openHypothesis], c21),
   ([empiricalResult], EarlyWarningJudge.cNone),
   ([simulated], FlockJudge.cTradeoff),
   ([simulated], FlockJudge.cMechanism),
   ([simulated], LadderJudge.cCommitment),
   ([empiricalResult], PoleJudge.cFirstPole),
   ([simulated], SizeJudge.cSharpens),
   ([simulated], RGJudge.cFades),
   ([simulated], RGClockJudge.cClockHelps),
   ([simulated], TrafficJudge.cP1),
   ([simulated], TrafficJudge.cP2),
   ([simulated], TrafficJudge.cExact),
   ([empiricalResult], CrowdJudge.cWhatHolds),
   ([empiricalResult], CrowdCfsmJudge.cCF1),
   ([empiricalResult], CrowdAnticipationJudge.cA1),
   ([empiricalResult], CrowdAnticipationJudge.cA2),
   ([empiricalResult], CrowdTwoGapJudge.cB1),
   ([empiricalResult], CrowdTwoGapJudge.cB2),
   ([simulated], CrowdFoldJudge.cC1),
   ([simulated], CrowdFoldJudge.cZ1),
   ([simulated], CrowdFoldJudge.cY1),
   ([kernelVerified], Theories.RingStability.cBoundary),
   ([kernelVerified], Theories.RingStability.cDelay),
   ([empiricalResult], PoleGnutellaJudge.cQ2),
   ([empiricalResult], PoleGnutellaJudge.cQ3),
   ([empiricalResult], PoleSelectJudge.cS1),
   ([empiricalResult], PoleSelectJudge.cS2),
   ([empiricalResult], PoleSelectJudge.cMargin),
   ([empiricalResult], PoleSelect3Judge.cFirstHere),
   ([empiricalResult], PoleMPJudge.cM2),
   ([empiricalResult], PoleMPJudge.cM3),
   ([empiricalResult], PoleMPJudge.cTreeLike),
   ([simulated], BreakJudge.cA0),
   ([simulated], BreakJudge.cA2),
   ([simulated], BreakJudge.cEverywhere),
   ([simulated], RestoreJudge.cR0),
   ([simulated], RestoreJudge.cR1),
   ([simulated], DriveJudge.cD0),
   ([simulated], DriveJudge.cD1),
   ([simulated], DriveJudge.cD2),
   ([simulated], DriveJudge.cD3)]

#labels ledger

/-- The book's claims: its ledger, the refuted registered predictions (their verdicts are the rows `cNone`, `cTradeoff`, `cMechanism`, `cCommitment`, `cFirstPole`, `cSharpens`, `cFades`, `cClockHelps` and `cWhatHolds`), and the
    included papers'. -/
def claims : List Claim :=
  ledger.map (·.2) ++ [EarlyWarningJudge.cE1, EarlyWarningJudge.cE2, EarlyWarningJudge.cE3,
    FlockJudge.cS1, FlockJudge.cS2, FlockJudge.cS3, FlockJudge.cS4,
    LadderJudge.cL1, LadderJudge.cL2, LadderJudge.cL3,
    PoleJudge.cP1, PoleJudge.cP2, SizeJudge.cG0, SizeJudge.cG1, SizeJudge.cG2,
    RGJudge.cR1, RGJudge.cR2, RGJudge.cR3, RGClockJudge.cT0, RGClockJudge.cT1, RGClockJudge.cT2,
    RGClockJudge.cT3, TrafficJudge.cP3, CrowdJudge.cW1, CrowdJudge.cW2, CrowdJudge.cW3, CrowdFvdJudge.cF1, CrowdFvdJudge.cF2,
    CrowdFvdJudge.cF3, CrowdCfsmJudge.cCF2, CrowdCfsmJudge.cCF3, CrowdFoldJudge.cC2, CrowdFoldJudge.cZ2, CrowdFoldJudge.cY2, PoleGnutellaJudge.cQ1,
    PoleSelect3Judge.cS3, PoleSelect3Judge.cS4, PoleMPJudge.cM1, BreakJudge.cA1, RestoreJudge.cR2] ++ Papers.P11.claims ++ Papers.P16.claims ++ Papers.P19.claims ++ Papers.P17.claims ++ Papers.P1.claims ++ Papers.P4.claims

#status claims

end TTLib.Books.ComplexSystems
