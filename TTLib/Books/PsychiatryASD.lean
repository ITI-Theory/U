/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P5
import TTLib.Papers.P7
import TTLib.Papers.P12
import TTLib.Papers.P13
import TTLib.Papers.P18
import TTLib.Books.PsychiatryASD.DoubleEmpathyJudge
import TTLib.Books.PsychiatryASD.EiSlopeJudge
import TTLib.Books.PsychiatryASD.LineGroupsJudge
import TTLib.Books.PsychiatryASD.Starting
import TTLib.Books.PsychiatryASD.StartingJudge

/-!
# Psychiatry and autism · the Fractal Thesis's book

A book restates the papers: each ledger row is chained to the chapter that carries it, to the
programme's Lean as stated there (`type_of%`), or to the books' common claims; open rows are
readings, hypotheses and sourced results the model does not record.

Source: `books/T-Theory/psychiatry-asd/book-psychiatry-asd.md`. Includes: P13, P18, P7, P12, P2, P5.
-/

namespace TTLib.Books.PsychiatryASD

open TTLib TTLib.Label TTLib.Books

opaque row1 : Prop

def c1 : Claim where
  id := "PsychiatryASD.ledger-1"
  text := "The clinical operator propagator is this book's field-specific reading of response \
      dynamics, not a diagnostic instrument."
  statement := row1

def c2 : Claim where
  id := "PsychiatryASD.ledger-2"
  text := "FM-HN reduces to baseline parameters at zero limbic modulation in \
      `LimbicHopfield.correspondence_principle`."
  statement := Papers.P13.cCorrespondence.statement

instance [h : Witness Papers.P13.cCorrespondence] : Witness c2 := .of h.proof
instance [r : Refutation Papers.P13.cCorrespondence] : Refutation c2 := .of r.disproof

def c3 : Claim where
  id := "PsychiatryASD.ledger-3"
  text := "Stress raises effective temperature within the definitions of `LimbicHopfield.lean`."
  statement := type_of% @LimbicHopfield.stress_raises_temp

instance : Witness c3 := .of @LimbicHopfield.stress_raises_temp

opaque row4 : Prop

def c4 : Claim where
  id := "PsychiatryASD.ledger-4"
  text := "ASC as high specificity / high beta / narrow Arnold tongue is a model of some autistic \
      dynamics, not a clinical ontology."
  statement := row4

opaque row5 : Prop

def c5 : Claim where
  id := "PsychiatryASD.ledger-5"
  text := "ADHD as higher effective temperature or exploration is a toy operator contrast \
      requiring empirical validation."
  statement := row5

def c6 : Claim where
  id := "PsychiatryASD.ledger-6"
  text := "`adhd_hotter_than_autism` checks an arithmetic relation between toy operators under \
      positive base temperature."
  statement := type_of% @LimbicHopfield.adhd_hotter_than_autism

instance : Witness c6 := .of @LimbicHopfield.adhd_hotter_than_autism

opaque row7 : Prop

def c7 : Claim where
  id := "PsychiatryASD.ledger-7"
  text := "CPTSD as non-ergodic attractor restriction and EC decoupling is a formal clinical \
      hypothesis."
  statement := row7

opaque row8 : Prop

def c8 : Claim where
  id := "PsychiatryASD.ledger-8"
  text := "Autism is not claimed here to be caused by trauma or to be a form of trauma."
  statement := row8

opaque row9 : Prop

def c9 : Claim where
  id := "PsychiatryASD.ledger-9"
  text := "Acquired or quasi-autistic phenotypes after severe deprivation or early adversity are \
      treated only as a research question, not as a claim that autism is trauma-caused."
  statement := row9

opaque row10 : Prop

def c10 : Claim where
  id := "PsychiatryASD.ledger-10"
  text := "The author's case is N=1 testimony and theory-generation, not general epidemiological \
      evidence."
  statement := row10

def c11 : Claim where
  id := "PsychiatryASD.ledger-11"
  text := "Subthreshold affect can be modelled by a field amplitude below report threshold."
  statement := Papers.P1.cSubPerceptual.statement

instance [h : Witness Papers.P1.cSubPerceptual] : Witness c11 := .of h.proof
instance [r : Refutation Papers.P1.cSubPerceptual] : Refutation c11 := .of r.disproof

opaque row12 : Prop

def c12 : Claim where
  id := "PsychiatryASD.ledger-12"
  text := "The claim that subthreshold field activity corresponds to lived emotion requires \
      empirical calibration."
  statement := row12

opaque row14 : Prop

def c14 : Claim where
  id := "PsychiatryASD.ledger-14"
  text := "QUANT-EXP-1 is not quantum hardware evidence, therapy evidence, or consciousness \
      evidence."
  statement := row14

def c15 : Claim where
  id := "PsychiatryASD.ledger-15"
  text := "`wkbGate_creates_awe` and `quant_exp_1_awe_reachable` prove positive reachability \
      properties for formal WKB-gate definitions."
  statement := (type_of% @SomaField.QuantumSim.wkbGate_creates_awe) ∧
    type_of% @SomaField.QuantumSim.quant_exp_1_awe_reachable

instance : Witness c15 :=
  .of ⟨@SomaField.QuantumSim.wkbGate_creates_awe, @SomaField.QuantumSim.quant_exp_1_awe_reachable⟩

opaque row16 : Prop

def c16 : Claim where
  id := "PsychiatryASD.ledger-16"
  text := "Benchmarks are executable model demonstrations, not clinical trials."
  statement := row16

opaque row17 : Prop

def c17 : Claim where
  id := "PsychiatryASD.ledger-17"
  text := "Fascia, biotensegrity, and biofield physiology are candidate substrate bridges, not \
      established Soma-Field substrates."
  statement := row17

opaque row18 : Prop

def c18 : Claim where
  id := "PsychiatryASD.ledger-18"
  text := "Service design can be analysed as environmental coupling and transition cost."
  statement := row18

opaque row19 : Prop

def c19 : Claim where
  id := "PsychiatryASD.ledger-19"
  text := "Participatory research is required because neurodivergent and trauma-affected \
      testimony supplies access to the phenomena under study."
  statement := row19

opaque row20 : Prop

def c20 : Claim where
  id := "PsychiatryASD.ledger-20"
  text := "Operator language should support consent, accommodation, and testability rather than \
      prescription or coercion."
  statement := row20

opaque row22 : Prop

def c22 : Claim where
  id := "PsychiatryASD.ledger-22"
  text := "The formal proof surface remains incomplete; claims of total verification would be \
      inaccurate."
  statement := row22

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([openHypothesis], c1),
   ([kernelVerified], c2),
   ([kernelVerified], c3),
   ([openHypothesis], c4),
   ([openHypothesis], c5),
   ([kernelVerified], c6),
   ([openHypothesis], c7),
   ([interpretive], c8),
   ([openHypothesis], c9),
   ([interpretive], c10),
   ([kernelVerified], c11),
   ([openHypothesis], c12),
   ([simulated], cStatevector),
   ([interpretive], c14),
   ([kernelVerified], c15),
   ([simulated], c16),
   ([openHypothesis], c17),
   ([interpretive], c18),
   ([interpretive], c19),
   ([interpretive], c20),
   ([derivedUnderAssumptions], cRegistry),
   ([interpretive], c22),
   ([empiricalResult], DoubleEmpathyJudge.cDE0),
   ([empiricalResult], DoubleEmpathyJudge.cOrder),
   ([empiricalResult], EiSlopeJudge.cX1),
   ([empiricalResult], EiSlopeJudge.cX3),
   ([kernelVerified], Starting.cHeatStarts),
   ([kernelVerified], Starting.cTilt)]

#labels ledger

/-- The book's claims: its ledger, and the included papers'. -/
def claims : List Claim :=
  ledger.map (·.2) ++ Papers.P13.claims ++ Papers.P18.claims ++ Papers.P7.claims ++ Papers.P12.claims ++ Papers.P2.claims ++ Papers.P5.claims
  ++ [DoubleEmpathyJudge.cDE1, DoubleEmpathyJudge.cDE2, EiSlopeJudge.cX2,
    LineGroupsJudge.cN1, LineGroupsJudge.cN2, LineGroupsJudge.cN3, LineGroupsJudge.cN4] ++ StartingJudge.claims

#status claims

end TTLib.Books.PsychiatryASD
