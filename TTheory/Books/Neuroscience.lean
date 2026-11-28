/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTheory.Books.Common
import TTheory.P3
import TTheory.P5
import TTheory.P10
import TTheory.P13
import TTheory.P18

/-!
# Neuroscience · the fractal programme's volume

A book restates the papers: each ledger row is chained to the chapter that carries it or to the
books' common claims; open rows are readings, hypotheses and sourced facts the model does not
record.

Source: `books/T-Theory/neuroscience/book-neuroscience.md`. Includes: P5, P13, P18, P1, P10.
-/

namespace TTheory.Books.Neuroscience

open TTheory TTheory.Label TTheory.Books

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
  statement := P3.cDescent.statement

instance [h : Witness P3.cDescent] : Witness c5 := .of h.proof
instance [r : Refutation P3.cDescent] : Refutation c5 := .of r.disproof

def c6 : Claim where
  id := "Neuroscience.ledger-6"
  text := "Modern Hopfield networks connect high-capacity attractor retrieval to attention-like \
      operations."
  statement := P13.cColdLimit.statement

instance [h : Witness P13.cColdLimit] : Witness c6 := .of h.proof
instance [r : Refutation P13.cColdLimit] : Refutation c6 := .of r.disproof

def c7 : Claim where
  id := "Neuroscience.ledger-7"
  text := "FM-HN reduces to standard Hopfield dynamics under the encoded zero-field/calm limit."
  statement := P13.cCorrespondence.statement

instance [h : Witness P13.cCorrespondence] : Witness c7 := .of h.proof
instance [r : Refutation P13.cCorrespondence] : Refutation c7 := .of r.disproof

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
   ([derivedUnderAssumptions], c5),
   ([derivedUnderAssumptions], c6),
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
   ([interpretive], c20)]

#labels ledger

/-- The book's claims: its ledger, and the included papers'. -/
def claims : List Claim :=
  ledger.map (·.2) ++ P5.claims ++ P13.claims ++ P18.claims ++ P1.claims ++ P10.claims

#status claims

end TTheory.Books.Neuroscience
