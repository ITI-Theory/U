/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P3
import TTLib.Papers.P5
import TTLib.Papers.P10
import TTLib.Papers.P13
import TTLib.Papers.P18
import TTLib.Books.Neuroscience.LinewidthJudge
import TTLib.Books.Neuroscience.ArousalJudge
import TTLib.Books.Neuroscience.AperiodicJudge
import TTLib.Books.Neuroscience.SlowLineJudge
import TTLib.Books.Neuroscience.LoopJudge
import TTLib.Books.Neuroscience.DfaJudge
import TTLib.Books.Neuroscience.WorkingModel
import TTLib.Books.Neuroscience.WorkingModelJudge
import TTLib.Books.Neuroscience.OpenFitJudge
import TTLib.Books.Neuroscience.MemoryJudge
import TTLib.Books.Neuroscience.MemoryUJudge
import TTLib.Books.Neuroscience.MemoryHJudge
import TTLib.Books.Neuroscience.MemoryMJudge
import TTLib.Books.Neuroscience.NonlinJudge
import TTLib.Books.Neuroscience.EIJudge
import TTLib.Books.Neuroscience.MemoryGJudge
import TTLib.Books.Neuroscience.MemoryFJudge
import TTLib.Books.Neuroscience.FoldJudge
import TTLib.Books.Neuroscience.FoldMniJudge
import TTLib.Books.Neuroscience.ModesJudge
import TTLib.Books.Neuroscience.BrowserJudge
import TTLib.Books.Neuroscience.MemoryFoldJudge
import TTLib.Books.Neuroscience.MemoryFoldBandJudge
import TTLib.Books.Neuroscience.LinewidthSheffieldJudge
import TTLib.Books.Neuroscience.SheffieldModelJudge
import TTLib.Books.Neuroscience.LoopLinewidthJudge
import TTLib.Theories.FreeEnergy
import TTLib.Theories.EightMechanisms
import TTLib.Theories.FairBenchmark
import TTLib.Theories.LearnedFear
import TTLib.Books.Neuroscience.ArousalDiffJudge
import TTLib.Theories.LimbicGain

/-!
# Neuroscience · the Fractal Thesis's book

A book restates the papers: each ledger row is chained to the chapter that carries it or to the
books' common claims; open rows are readings, hypotheses and sourced facts the model does not
record.

Source: `books/T-Theory/neuroscience/book-neuroscience.md`. Includes: P5, P13, P18, P1, P10. Its own tests:
`Neuroscience.LinewidthJudge` (the memory timescale from the EEG alpha linewidth, PhysioNet EEGMMIDB),
`Neuroscience.ArousalJudge` (the field's temperature with the eyes open: aperiodic slope and linewidth),
`Neuroscience.AperiodicJudge` (the same slope with the spectrum parameterised, specparam, eight channels),
`Neuroscience.SlowLineJudge` (the memory in heart rate's 0.1 Hz line, PhysioNet Fantasia),
`Neuroscience.LoopJudge` (the alpha line as the cortex-thalamus loop's pole, Robinson's model),
`Neuroscience.DfaJudge` (memory in time: the alpha amplitude and heart rate by DFA), registered
before it was judged (ISS-176).
-/

namespace TTLib.Books.Neuroscience

open TTLib TTLib.Label TTLib.Books

opaque row1 : Prop

def c1 : Claim where
  id := "Neuroscience.ledger-1"
  text := "Brains generate endogenous electromagnetic fields measurable by EEG, MEG, and local \
      field recordings."
  statement := row1

opaque row2 : Prop

def c2 : Claim where
  id := "Neuroscience.ledger-2"
  text := "CEMI proposes that the endogenous EM field integrates conscious information and \
      causally influences firing."
  statement := row2

opaque row3 : Prop

def c3 : Claim where
  id := "Neuroscience.ledger-3"
  text := "Ephaptic coupling gives a physical route by which extracellular fields can influence \
      neural excitability."
  statement := row3

opaque row4 : Prop

def c4 : Claim where
  id := "Neuroscience.ledger-4"
  text := "CEMI is treated here as a possible neural projection of the somatic field, not as a \
      completed USF reduction."
  statement := row4

def c5 : Claim where
  id := "Neuroscience.ledger-5"
  text := "Hopfield networks define attractor memory through an energy landscape."
  statement := Papers.P3.cDescent.statement

instance [h : Witness Papers.P3.cDescent] : Witness c5 := .of h.proof
instance [r : Refutation Papers.P3.cDescent] : Refutation c5 := .of r.disproof

def c6 : Claim where
  id := "Neuroscience.ledger-6"
  text := "Modern Hopfield networks connect high-capacity attractor retrieval to attention-like \
      operations."
  statement := Papers.P13.cColdLimit.statement

instance [h : Witness Papers.P13.cColdLimit] : Witness c6 := .of h.proof
instance [r : Refutation Papers.P13.cColdLimit] : Refutation c6 := .of r.disproof

def c7 : Claim where
  id := "Neuroscience.ledger-7"
  text := "FM-HN reduces to standard Hopfield dynamics under the encoded zero-field/calm limit."
  statement := Papers.P13.cCorrespondence.statement

instance [h : Witness Papers.P13.cCorrespondence] : Witness c7 := .of h.proof
instance [r : Refutation Papers.P13.cCorrespondence] : Refutation c7 := .of r.disproof

opaque row8 : Prop

def c8 : Claim where
  id := "Neuroscience.ledger-8"
  text := "The biological interpretation of $\\Phi(t)$ as limbic-somatic field state is \
      unvalidated."
  statement := row8

opaque row9 : Prop

def c9 : Claim where
  id := "Neuroscience.ledger-9"
  text := "Arnold tongue width is proposed as an operational analogue of attentional bandwidth."
  statement := row9

opaque row10 : Prop

def c10 : Claim where
  id := "Neuroscience.ledger-10"
  text := "EEG/MEG coherence must be controlled for volume conduction, reference effects, common \
      drive, and source leakage."
  statement := row10

opaque row11 : Prop

def c11 : Claim where
  id := "Neuroscience.ledger-11"
  text := "Affective states can be modelled as attractor basins in a coarse-grained landscape."
  statement := row11

opaque row13 : Prop

def c13 : Claim where
  id := "Neuroscience.ledger-13"
  text := "The pre-verbal manifold paper is N=1 testimony and theory generation, not population \
      evidence."
  statement := row13

opaque row14 : Prop

def c14 : Claim where
  id := "Neuroscience.ledger-14"
  text := "Early bodily and relational experience may configure later interoceptive-affective \
      coupling."
  statement := row14

opaque row15 : Prop

def c15 : Claim where
  id := "Neuroscience.ledger-15"
  text := "Fascia and bodily mechanics may contribute to interoceptive field dynamics, but \
      quantitative mapping to Hopfield barriers is unvalidated."
  statement := row15

opaque row16 : Prop

def c16 : Claim where
  id := "Neuroscience.ledger-16"
  text := "Biofield and biophotonic identity claims remain speculative and require independent \
      evidence."
  statement := row16

opaque row17 : Prop

def c17 : Claim where
  id := "Neuroscience.ledger-17"
  text := "Clinical constructs such as trauma wells and field temperature are not diagnostic or \
      treatment tools in this volume."
  statement := row17

opaque row19 : Prop

def c19 : Claim where
  id := "Neuroscience.ledger-19"
  text := "Field neuroscience should be tested by response functions, perturbation recovery, and \
      multimodal prediction."
  statement := row19

opaque row20 : Prop

def c20 : Claim where
  id := "Neuroscience.ledger-20"
  text := "The programme can fail if field variables add no predictive power beyond standard \
      models."
  statement := row20

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([empiricalResult], c1),
   ([openHypothesis], c2),
   ([empiricalResult], c3),
   ([interpretive], c4),
   ([kernelVerified], c5),
   ([kernelVerified], c6),
   ([kernelVerified], c7),
   ([openHypothesis], c8),
   ([openHypothesis], c9),
   ([empiricalResult], c10),
   ([interpretive], c11),
   ([simulated], cReachability),
   ([interpretive], c13),
   ([openHypothesis], c14),
   ([openHypothesis], c15),
   ([openHypothesis], c16),
   ([openHypothesis], c17),
   ([kernelVerified], cLean),
   ([openHypothesis], c19),
   ([interpretive], c20),
   ([empiricalResult], LinewidthJudge.cE1),
   ([empiricalResult], LinewidthJudge.cBelowSecond),
   ([empiricalResult], ArousalJudge.cSteeper),
   ([empiricalResult], AperiodicJudge.cNoDirection),
   ([empiricalResult], SlowLineJudge.cM1),
   ([empiricalResult], SlowLineJudge.cM2),
   ([empiricalResult], SlowLineJudge.cWhatHolds),
   ([empiricalResult], LoopJudge.cN1),
   ([empiricalResult], LoopJudge.cN3),
   ([empiricalResult], LoopJudge.cWhatHolds),
   ([empiricalResult], DfaJudge.cD2),
   ([empiricalResult], DfaJudge.cD3),
   ([empiricalResult], DfaJudge.cWhatHolds),
   ([simulated], WorkingModelJudge.cV1),
   ([simulated], WorkingModelJudge.cV2),
   ([simulated], WorkingModelJudge.cV3),
   ([simulated], WorkingModelJudge.cV5),
   ([simulated], WorkingModelJudge.cV8),
   ([empiricalResult], OpenFitJudge.cEO1),
   ([empiricalResult], OpenFitJudge.cEO2),
   ([simulated], OpenFitJudge.cW4'),
   ([empiricalResult], OpenFitJudge.cSetting),
   ([simulated], MemoryHJudge.cRecall),
   ([simulated], MemoryMJudge.cCoexist),
   ([simulated], NonlinJudge.cN4),
   ([simulated], NonlinJudge.cMemoryHolds),
   ([simulated], EIJudge.cRhythmsSurvive),
   ([simulated], MemoryGJudge.cG7),
   ([simulated], MemoryGJudge.cCoexistLocal),
   ([simulated], MemoryFJudge.cI2),
   ([simulated], MemoryFJudge.cF6),
   ([simulated], MemoryFJudge.cCoexistFine),
   ([simulated], MemoryFJudge.cOpenFine),
   ([simulated], FoldJudge.cG1),
   ([simulated], FoldJudge.cFoldRhythms),
   ([simulated], FoldJudge.cFoldOpen),
   ([simulated], FoldMniJudge.cG1),
   ([simulated], FoldMniJudge.cG2),
   ([simulated], FoldMniJudge.cFoldRhythms),
   ([simulated], FoldMniJudge.cFoldOpen),
   ([simulated], ModesJudge.cW9Modes),
   ([simulated], ModesJudge.cB2Modes),
   ([simulated], BrowserJudge.cB0),
   ([simulated], MemoryFoldJudge.cG6Fold),
   ([simulated], MemoryFoldBandJudge.cM1),
   ([simulated], MemoryFoldBandJudge.cE1),
   ([simulated], MemoryFoldBandJudge.cF1),
   ([empiricalResult], LinewidthSheffieldJudge.cR3),
   ([simulated], SheffieldModelJudge.cW1s),
   ([simulated], SheffieldModelJudge.cW2s),
   ([simulated], SheffieldModelJudge.cW3s),
   ([simulated], SheffieldModelJudge.cQ1),
   ([simulated], SheffieldModelJudge.cW5s),
   ([simulated], SheffieldModelJudge.cF4),
   ([empiricalResult], LoopLinewidthJudge.cL1),
   ([empiricalResult], LoopLinewidthJudge.cL2),
   ([empiricalResult], LoopLinewidthJudge.cL3),
   ([empiricalResult], LoopLinewidthJudge.cP1),
   ([simulated], LoopLinewidthJudge.cP4),
   ([simulated], LoopLinewidthJudge.cMD3),
   ([kernelVerified], Theories.FreeEnergy.cFreeEnergy),
   ([kernelVerified], Theories.EightMechanisms.cNoMinimum),
   ([kernelVerified], Theories.EightMechanisms.cDiverges),
   ([kernelVerified], Theories.LimbicGain.cOneValley),
   ([kernelVerified], Theories.LimbicGain.cFourValleys),
   ([kernelVerified], Theories.Learning.cMirror),
   ([kernelVerified], Theories.Learning.cBias),
   ([kernelVerified], Theories.LearnedFear.cSafetyLost),
   ([kernelVerified], Theories.LearnedFear.cFearPersists),
   ([kernelVerified], Theories.LearnedFear.cSafetyLearned),
   ([empiricalResult], ArousalDiffJudge.cV2),
   ([kernelVerified], Theories.FairBenchmark.cFB2),
   ([kernelVerified], Theories.FairBenchmark.cFB3)]

#labels ledger

/-- The book's claims: its ledger, and the included papers'. -/
def claims : List Claim :=
  ledger.map (·.2) ++ [ArousalDiffJudge.cV1, LinewidthJudge.cE2, LinewidthJudge.cE3, ArousalJudge.cA1, ArousalJudge.cA2, ArousalJudge.cA3, AperiodicJudge.cR1, AperiodicJudge.cR2, AperiodicJudge.cR3, SlowLineJudge.cM3, SlowLineJudge.cM4, LoopJudge.cN2, DfaJudge.cD1, DfaJudge.cD4, WorkingModelJudge.cV4,
    MemoryJudge.cM6, MemoryJudge.cM7, MemoryUJudge.cU6, MemoryUJudge.cU7,
    MemoryHJudge.cH6, MemoryHJudge.cH7, MemoryMJudge.cR6, MemoryMJudge.cR7, MemoryMJudge.cOpenWithMemory,
    EIJudge.cV1, EIJudge.cV2, MemoryGJudge.cG6, MemoryGJudge.cOpenLocal,
    MemoryFJudge.cI1, MemoryFJudge.cF7, FoldJudge.cG2, FoldJudge.cF1, FoldMniJudge.cF1, ModesJudge.cB1Modes,
    BrowserJudge.cW9Patches, BrowserJudge.cB1, BrowserJudge.cB2,
    MemoryFoldJudge.cG7Fold, MemoryFoldJudge.cCoexistFold, MemoryFoldJudge.cOpenFold, WorkingModel.cW9, MemoryFoldBandJudge.cM2, MemoryFoldBandJudge.cE2, MemoryFoldBandJudge.cF2, LinewidthSheffieldJudge.cR1,
    LinewidthSheffieldJudge.cR2, SheffieldModelJudge.cQ2, SheffieldModelJudge.cQ3, SheffieldModelJudge.cQ5,
    SheffieldModelJudge.cF1, SheffieldModelJudge.cF2, SheffieldModelJudge.cF3,
    LoopLinewidthJudge.cP2, LoopLinewidthJudge.cP3, LoopLinewidthJudge.cMD1, LoopLinewidthJudge.cMD2] ++ Papers.P5.claims ++ Papers.P13.claims ++ Papers.P18.claims ++ Papers.P1.claims ++ Papers.P10.claims

#status claims

end TTLib.Books.Neuroscience
