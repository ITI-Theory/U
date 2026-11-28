/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTheory.Books.Common
import TTheory.P3
import TTheory.P22

/-!
# The Gateway · *The Green Propagator*

The gateway book of the Fractal Programme, as Lean. Source:
`books/T-Theory/gateway/book-gateway.md`.

A book restates the papers, so its chapter proves little of its own: each claim is chained to the
paper chapter that carries it, and its state is that chapter's. A finding in a paper reaches the
book on the next build. The book ends with an Evidence Ledger, twenty claims each with the book's
own label; `#labels` holds the labels against the computed states. The book also includes P11, the
zoomable field, whole (its Technical Foundation): P11's claims are the book's, with P11's two
refutations.
-/

namespace TTheory.Books.Gateway

open TTheory TTheory.Label TTheory.Books

/-! ## Readings and hypotheses

What the book offers as a reading (`interpretive`) or a hypothesis to test (`open-hypothesis`) is a
proposition the model does not hold: open, as labelled. -/

opaque organisingQuestion : Prop
opaque physicalArchitecture : Prop
opaque traumaWells : Prop
opaque testimony : Prop
opaque correlatesOnly : Prop
opaque crossScaleKinds : Prop
opaque artExplores : Prop
opaque clinicalHypotheses : Prop
opaque centralClaim : Prop

def cQuestion : Claim where
  id := "Gateway.question"
  text := "The Gateway uses the Universal Propagator as its organising response question."
  statement := organisingQuestion

def cArchitecture : Claim where
  id := "Gateway.architecture"
  text := "The Universal Somatic Field is proposed as a physical field architecture for sensation, \
    emotion, and awareness."
  statement := physicalArchitecture

def cAttractors : Claim where
  id := "Gateway.attractors"
  text := "Emotional states can be modelled as attractors in a Hopfield-style energy landscape \
    (P1: the field never rises without noise; P3: Hopfield descent, imported)."
  statement := P1.cDownhill.statement ∧ P3.cDescent.statement

instance [h : Witness P1.cDownhill] [g : Witness P3.cDescent] : Witness cAttractors :=
  .of ⟨h.proof, g.proof⟩

def cTraumaWells : Claim where
  id := "Gateway.trauma-wells"
  text := "Trauma wells are a proposed way to model difficult-to-leave affective basins."
  statement := traumaWells

def cTestimony : Claim where
  id := "Gateway.testimony"
  text := "The author's early medical history is testimony and model provenance, not population \
    evidence."
  statement := testimony

def cLean : Claim where
  id := "Gateway.lean"
  text := "Lean checks formal statements against definitions and axioms, not their intended \
    worldly interpretation: the 'field equation at every scale' type-checks, and its reading, an \
    actual field equation, is refuted (P20)."
  statement := (∀ n, Nonempty (SomaField.Universal.FieldEquation n)) ∧
    P20.cFieldEverywhere.denial

instance [r : Refutation P20.cFieldEverywhere] : Witness cLean :=
  .of ⟨SomaField.Universal.scale_invariance_inhabited, r.disproof⟩

def cFractions : Claim where
  id := "Gateway.fractions"
  text := "The cosmological fractions 7/11 and 3/11 are model-derived comparisons under \
    assumptions; 3/11 matches a measured density within a few per cent (P21, P22)."
  statement := P21.cPartition.statement ∧ P22.cFractions.statement

instance [h : Witness P21.cPartition] [g : Witness P22.cFractions] : Witness cFractions :=
  .of ⟨h.proof, g.proof⟩

def cCorrelates : Claim where
  id := "Gateway.correlates"
  text := "Current instruments measure correlates and projections, not a directly established \
    USF field."
  statement := correlatesOnly

def cCoidentification : Claim where
  id := "Gateway.co-identification"
  text := "Mathematical co-identification imports structure only when strict matching criteria \
    hold (P3: dimensional compatibility is not sufficient)."
  statement := P3.cNotSufficient.statement

instance [h : Witness P3.cNotSufficient] : Witness cCoidentification := .of h.proof

def cCrossScale : Claim where
  id := "Gateway.cross-scale"
  text := "Cross-scale mappings may be analogy, co-identification, or claimed identity depending \
    on assumptions."
  statement := crossScaleKinds

def cArt : Claim where
  id := "Gateway.art"
  text := "Music and art function as experiential explorations of perturbation and response, not \
    proofs of the physics."
  statement := artExplores

def cClinical : Claim where
  id := "Gateway.clinical"
  text := "Clinical implications in this volume are hypotheses and interpretive tools, not \
    treatment advice."
  statement := clinicalHypotheses

def cCentral : Claim where
  id := "Gateway.central"
  text := "The Gateway's central public claim is that feeling can be approached as a field \
    problem."
  statement := centralClaim

/-! ## The Evidence Ledger, labels against states -/

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([interpretive], cQuestion), ([openHypothesis], cArchitecture),
   ([derivedUnderAssumptions], cAttractors), ([openHypothesis], cTraumaWells),
   ([interpretive], cTestimony), ([kernelVerified, derivedUnderAssumptions], cLean),
   ([derivedUnderAssumptions], cRegistry), ([empiricalResult], cNoSorry),
   ([kernelVerified, derivedUnderAssumptions], cIsomorphism), ([kernelVerified], cThreshold),
   ([openHypothesis], cCalibrated), ([simulated], cStatevector), ([simulated], cReachability),
   ([derivedUnderAssumptions], cFractions), ([openHypothesis], cCorrelates),
   ([derivedUnderAssumptions], cCoidentification), ([interpretive], cCrossScale),
   ([interpretive], cArt), ([openHypothesis], cClinical), ([interpretive], cCentral)]

#labels ledger

/-- The book's claims: its ledger, and P11's (included whole). -/
def claims : List Claim := ledger.map (·.2) ++ P11.claims

#status claims

end TTheory.Books.Gateway
