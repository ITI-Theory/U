/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P4
import TTLib.Papers.P7
import TTLib.Papers.P10
import TTLib.Papers.P12
import TTLib.Papers.P13
import TTLib.Papers.P18
import TTLib.Papers.P25
import TTLib.Books.ClinicalPsychology.EmdrJudge
import TTLib.Books.ClinicalPsychology.EmdrWindowJudge
import TTLib.Books.ClinicalPsychology.FearReturnJudge
import TTLib.Books.ClinicalPsychology.EsmCaptureJudge
import TTLib.Theories.Polyvagal

/-!
# Clinical psychology · the Fractal Thesis's book

A book restates the papers: each ledger row is chained to the chapter that carries it, to the
programme's Lean as stated there (`type_of%`), or to the books' common claims; open rows are
readings, hypotheses and sourced results the model does not record.
The volume also includes the SFT demonstration case, which has no chapter.

Source: `books/T-Theory/clinical-psychology/book-clinical-psychology.md`. Includes: P7,
?SFT-DEMO-CASE, P13, P18, P4, P12, P1, P25.
-/

namespace TTLib.Books.ClinicalPsychology

open TTLib TTLib.Label TTLib.Books

opaque row1 : Prop

def c1 : Claim where
  id := "ClinicalPsychology.ledger-1"
  text := "This volume is a research and educational model, not a clinical treatment manual."
  statement := row1

opaque row2 : Prop

def c2 : Claim where
  id := "ClinicalPsychology.ledger-2"
  text := "Trauma wells model recurrent state capture as attractor basins rather than failures of \
      will."
  statement := row2

def c3 : Claim where
  id := "ClinicalPsychology.ledger-3"
  text := "$H(e)=-\\tfrac12 e^\\top W e-b^\\top e$ is the finite Hopfield-style energy form used \
      by SFT."
  statement := Papers.P2.cRecap.statement

instance [h : Witness Papers.P2.cRecap] : Witness c3 := .of h.proof
instance [r : Refutation Papers.P2.cRecap] : Refutation c3 := .of r.disproof

opaque row4 : Prop

def c4 : Claim where
  id := "ClinicalPsychology.ledger-4"
  text := "Effective temperature is a formal analogue for flexibility, rigidity, and volatility, \
      not a validated clinical biomarker."
  statement := row4

opaque row5 : Prop

def c5 : Claim where
  id := "ClinicalPsychology.ledger-5"
  text := "Somatic injection is a proposed mechanism class for bodily perturbation, not evidence \
      for any specific intervention."
  statement := row5

opaque row6 : Prop

def c6 : Claim where
  id := "ClinicalPsychology.ledger-6"
  text := "Polyvagal categories may be used as clinical state-language only with caveats about \
      scientific debate."
  statement := row6

opaque row7 : Prop

def c7 : Claim where
  id := "ClinicalPsychology.ledger-7"
  text := "The window of tolerance is clinically useful but requires operationalisation before \
      being equated with model temperature."
  statement := row7

def c8 : Claim where
  id := "ClinicalPsychology.ledger-8"
  text := "Memory kernels model the continuing influence of past perturbations on present state."
  statement := Papers.P10.cRetarded.statement

instance [h : Witness Papers.P10.cRetarded] : Witness c8 := .of h.proof
instance [r : Refutation Papers.P10.cRetarded] : Refutation c8 := .of r.disproof

opaque row9 : Prop

def c9 : Claim where
  id := "ClinicalPsychology.ledger-9"
  text := "Memory reconsolidation is relevant but not proven by the SFT kernel model."
  statement := row9

opaque row10 : Prop

def c10 : Claim where
  id := "ClinicalPsychology.ledger-10"
  text := "EMDR is an evidence-based PTSD treatment in major guidelines, but it is not evidence \
      for SFT topology or a settled SFT mechanism."
  statement := row10

opaque row11 : Prop

def c11 : Claim where
  id := "ClinicalPsychology.ledger-11"
  text := "ICD-11 C-PTSD can be read as a coupled-dynamics research target, not as an SFT-defined \
      diagnosis."
  statement := row11

opaque row12 : Prop

def c12 : Claim where
  id := "ClinicalPsychology.ledger-12"
  text := "Johnson's case material is testimony and provenance, not generalisable clinical \
      evidence."
  statement := row12

opaque row13 : Prop

def c13 : Claim where
  id := "ClinicalPsychology.ledger-13"
  text := "The AI-generated self-case analysis is commentary, not independent clinical assessment."
  statement := row13

opaque row14 : Prop

def c14 : Claim where
  id := "ClinicalPsychology.ledger-14"
  text := "The pre-verbal manifold is a proposed developmental coupling object."
  statement := row14

opaque row15 : Prop

def c15 : Claim where
  id := "ClinicalPsychology.ledger-15"
  text := "Autism and ADHD should not be recast as trauma diagnoses in this volume."
  statement := row15

def c16 : Claim where
  id := "ClinicalPsychology.ledger-16"
  text := "The THERAPY-2 topological-intervention claim is an axiom in the programme's formal \
      registry, not clinical evidence."
  statement := Papers.P2.cTopology.statement

instance [h : Witness Papers.P2.cTopology] : Witness c16 := .of h.proof
instance [r : Refutation Papers.P2.cTopology] : Refutation c16 := .of r.disproof

def c20 : Claim where
  id := "ClinicalPsychology.ledger-20"
  text := "The God-Knob hysteresis idea is a falsifiability target for state-transition research."
  statement := Papers.P12.cHysteresis.statement

instance [h : Witness Papers.P12.cHysteresis] : Witness c20 := .of h.proof
instance [r : Refutation Papers.P12.cHysteresis] : Refutation c20 := .of r.disproof

opaque row21 : Prop

def c21 : Claim where
  id := "ClinicalPsychology.ledger-21"
  text := "Clinical translation requires measurement reliability, preregistration, adverse-event \
      monitoring, and incremental validity."
  statement := row21

opaque row22 : Prop

def c22 : Claim where
  id := "ClinicalPsychology.ledger-22"
  text := "A field model is useful only if it remains falsifiable and does not override testimony."
  statement := row22

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([interpretive], c1),
   ([openHypothesis], c2),
   ([kernelVerified], c3),
   ([openHypothesis], c4),
   ([openHypothesis], c5),
   ([interpretive], c6),
   ([openHypothesis], c7),
   ([kernelVerified], c8),
   ([openHypothesis], c9),
   ([interpretive], c10),
   ([openHypothesis], c11),
   ([interpretive], c12),
   ([interpretive], c13),
   ([openHypothesis], c14),
   ([interpretive], c15),
   ([derivedUnderAssumptions], c16),
   ([derivedUnderAssumptions], cRegistry),
   ([kernelVerified, interpretive], cLean),
   ([simulated], cStatevector),
   ([openHypothesis], c20),
   ([interpretive], c21),
   ([interpretive], c22),
   ([simulated], EmdrJudge.cE3),
   ([simulated], EmdrJudge.cP1),
   ([simulated], EmdrJudge.cC1),
   ([simulated], EmdrWindowJudge.cW1),
   ([simulated], EmdrWindowJudge.cW2),
   ([simulated], FearReturnJudge.cR1),
   ([simulated], FearReturnJudge.cR2),
   ([simulated], FearReturnJudge.cR3),
   ([simulated], FearReturnJudge.cR4),
   ([simulated], FearReturnJudge.cR7),
   ([kernelVerified], Theories.Polyvagal.cDissolution)]

#labels ledger

/-- The book's claims: its ledger, and the included papers'. -/
def claims : List Claim :=
  ledger.map (·.2) ++ [FearReturnJudge.cR5, FearReturnJudge.cR8, EsmCaptureJudge.cWC1, EsmCaptureJudge.cWC2, EsmCaptureJudge.cWC3, EsmCaptureJudge.cWC4] ++ Papers.P7.claims ++ Papers.P13.claims ++ Papers.P18.claims ++ Papers.P4.claims ++ Papers.P12.claims ++ Papers.P1.claims
  ++ Papers.P25.claims ++ [EmdrJudge.cE1, EmdrJudge.cE2, EmdrJudge.cD1, EmdrWindowJudge.cW3]
  ++ (Theories.Polyvagal.contested.flatMap fun p => [p.1, p.2])

#status claims

end TTLib.Books.ClinicalPsychology
