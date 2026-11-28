/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTheory.Books.Common
import TTheory.P10
import TTheory.Core
import FieldAxioms
import BRECVEMAField
import BRECVEMAVariational
import CosmologicalConstant
import EmotionOntology
import FieldProofs
import Hopfield
import LimbicHopfield
import LimbicTunnel
import LocalGR
import MTheoryIsomorphism
import QuantumSim
import SwarmPropagator
import TemporalDynamics
import USF_OSAxioms
import UniversalSomaticField

/-!
# Philosophy · the fractal programme's volume, its evidence ledger

Source: `books/T-Theory/philosophy/book-philosophy.md`, Appendix A. Each row's Source names the
programme's Lean as `File.lean::Name`; every name cited is checked to exist with the type it has
(`Nonempty (type_of% @Name)`, witnessed by the name: for a theorem, its statement; for a
definition, that it is defined), so a row's state is its citations' state, and a theorem resting
on an axiom says so. Names in FieldAxioms.lean (a library since 28 Nov, ISS-130) are its axioms:
those rows are derived under them. Rows " + ", ".join(str(x[0]) for x in alone) + " (DyadicField) are in
`TTheory.Books.Philosophy.Dyadic`: DyadicField's root `J` clashes with SchwartzNuclear's
(through OSforGFF), so they cannot share an environment with this module.
-/

namespace TTheory.Books.Philosophy

open TTheory TTheory.Label TTheory.Books


def c1 : Claim where
  id := "Philosophy.ledger-1"
  text := "Affect can be modelled as a body-neural tensor field $E_{\\text{body}}\\otimes \
      E_{\\text{neural}}$."
  statement := Core.cAffect.statement

instance [h : Witness Core.cAffect] : Witness c1 := .of h.proof
instance [r : Refutation Core.cAffect] : Refutation c1 := .of r.disproof


def c2 : Claim where
  id := "Philosophy.ledger-2"
  text := "Felt emotion is modelled as thresholded field excitation."
  statement := Nonempty (type_of% @SomaField.Universal.isConscious)

instance : Witness c2 := .of ⟨@SomaField.Universal.isConscious⟩


def c3 : Claim where
  id := "Philosophy.ledger-3"
  text := "`consciousnessThreshold` is $\\sqrt2$ in the Lean formalism."
  statement := Nonempty (type_of% @SomaField.Universal.consciousnessThreshold)

instance : Witness c3 := .of ⟨@SomaField.Universal.consciousnessThreshold⟩


def c4 : Claim where
  id := "Philosophy.ledger-4"
  text := "`consciousness_dichotomy` proves $\\phi<\\sqrt2$ or $\\sqrt2\\le\\phi$."
  statement := Nonempty (type_of% @SomaField.Universal.consciousness_dichotomy)

instance : Witness c4 := .of ⟨@SomaField.Universal.consciousness_dichotomy⟩


def c5 : Claim where
  id := "Philosophy.ledger-5"
  text := "`consciousness_monotone` proves monotonicity of the formal predicate."
  statement := Nonempty (type_of% @SomaField.Universal.consciousness_monotone)

instance : Witness c5 := .of ⟨@SomaField.Universal.consciousness_monotone⟩


def c6 : Claim where
  id := "Philosophy.ledger-6"
  text := "The formal threshold is positive."
  statement := Nonempty (type_of% @SomaField.Universal.threshold_positive)

instance : Witness c6 := .of ⟨@SomaField.Universal.threshold_positive⟩


opaque row7 : Prop

def c7 : Claim where
  id := "Philosophy.ledger-7"
  text := "Consciousness as biological phase transition is an empirical hypothesis."
  statement := row7


def c8 : Claim where
  id := "Philosophy.ledger-8"
  text := "Hopfield energy is a finite affect-state modelling core."
  statement := Nonempty (type_of% @HopfieldDemo.energy)

instance : Witness c8 := .of ⟨@HopfieldDemo.energy⟩


def c9 : Claim where
  id := "Philosophy.ledger-9"
  text := "Hopfield fixed-point equality is formalised locally."
  statement := Nonempty (type_of% @HopfieldDemo.fixed_point_iff) ∧
    Nonempty (type_of% @HopfieldDemo.energy_at_fixed_point)

instance : Witness c9 := .of ⟨⟨@HopfieldDemo.fixed_point_iff⟩,
    ⟨@HopfieldDemo.energy_at_fixed_point⟩⟩


def c10 : Claim where
  id := "Philosophy.ledger-10"
  text := "The calm limbic limit recovers baseline Hopfield structure."
  statement := Nonempty (type_of% @LimbicHopfield.correspondence_principle)

instance : Witness c10 := .of ⟨@LimbicHopfield.correspondence_principle⟩


def c11 : Claim where
  id := "Philosophy.ledger-11"
  text := "Stress raises effective temperature in the FM-HN model."
  statement := Nonempty (type_of% @LimbicHopfield.stress_raises_temp)

instance : Witness c11 := .of ⟨@LimbicHopfield.stress_raises_temp⟩


def c12 : Claim where
  id := "Philosophy.ledger-12"
  text := "ADHD/autism operator temperature ordering is encoded."
  statement := Nonempty (type_of% @LimbicHopfield.adhd_hotter_than_autism)

instance : Witness c12 := .of ⟨@LimbicHopfield.adhd_hotter_than_autism⟩


def c13 : Claim where
  id := "Philosophy.ledger-13"
  text := "Trauma as attractor deformation is a model."
  statement := Nonempty (type_of% @AttractorIsHopfieldMinimum)

instance : Witness c13 := .of ⟨@AttractorIsHopfieldMinimum⟩


def c14 : Claim where
  id := "Philosophy.ledger-14"
  text := "Temporal kernels are causal/retarded in the Lean temporal formalism."
  statement := Nonempty (type_of% @SomaField.Temporal.retardedDecayFactor_isCausal) ∧
    Nonempty (type_of% @SomaField.Temporal.somaticMemoryKernel_isCausal) ∧
    Nonempty (type_of% @SomaField.Temporal.somaticRetardedPropagator_isRetarded)

instance : Witness c14 := .of ⟨⟨@SomaField.Temporal.retardedDecayFactor_isCausal⟩,
    ⟨@SomaField.Temporal.somaticMemoryKernel_isCausal⟩,
    ⟨@SomaField.Temporal.somaticRetardedPropagator_isRetarded⟩⟩


def c15 : Claim where
  id := "Philosophy.ledger-15"
  text := "Present response can be read as convolution with past impulse."
  statement := P10.cRetarded.statement

instance [h : Witness P10.cRetarded] : Witness c15 := .of h.proof
instance [r : Refutation P10.cRetarded] : Refutation c15 := .of r.disproof


def c16 : Claim where
  id := "Philosophy.ledger-16"
  text := "Percepts as propagator poles are admitted as an axiom."
  statement := Nonempty (type_of% @PerceptIsPropagatorPole)

instance : Witness c16 := .of ⟨@PerceptIsPropagatorPole⟩


def c17 : Claim where
  id := "Philosophy.ledger-17"
  text := "Attractors as Hopfield minima are admitted as an axiom."
  statement := Nonempty (type_of% @AttractorIsHopfieldMinimum)

instance : Witness c17 := .of ⟨@AttractorIsHopfieldMinimum⟩


def c18 : Claim where
  id := "Philosophy.ledger-18"
  text := "Therapy as RG flow is admitted as an axiom."
  statement := Nonempty (type_of% @TherapyIsRGFlow)

instance : Witness c18 := .of ⟨@TherapyIsRGFlow⟩


def c19 : Claim where
  id := "Philosophy.ledger-19"
  text := "Topological trauma requiring topological intervention is an axiom."
  statement := Nonempty (type_of% @TopologicalTraumaRequiresTopologicalIntervention)

instance : Witness c19 := .of ⟨@TopologicalTraumaRequiresTopologicalIntervention⟩


opaque row20 : Prop

def c20 : Claim where
  id := "Philosophy.ledger-20"
  text := "Co-identification is a methodological protocol."
  statement := row20


def c21 : Claim where
  id := "Philosophy.ledger-21"
  text := "Co-identification as abduction is formalised axiomatically."
  statement := Nonempty (type_of% @CoIdentificationIsAbduction)

instance : Witness c21 := .of ⟨@CoIdentificationIsAbduction⟩


def c22 : Claim where
  id := "Philosophy.ledger-22"
  text := "Aesop/co-identification is only weakly encoded."
  statement := Nonempty (type_of% @AesopImplementsCoIdentification)

instance : Witness c22 := .of ⟨@AesopImplementsCoIdentification⟩




def c25 : Claim where
  id := "Philosophy.ledger-25"
  text := "WKB amplitude positivity is proved formally."
  statement := Nonempty (type_of% @SomaField.LimbicTunnel.wkbAmplitude_pos)

instance : Witness c25 := .of ⟨@SomaField.LimbicTunnel.wkbAmplitude_pos⟩


def c26 : Claim where
  id := "Philosophy.ledger-26"
  text := "Quantum gate creates nonzero Awe reachability in the toy system."
  statement := Nonempty (type_of% @SomaField.QuantumSim.wkbGate_creates_awe) ∧
    Nonempty (type_of% @SomaField.QuantumSim.quant_exp_1_awe_reachable)

instance : Witness c26 := .of ⟨⟨@SomaField.QuantumSim.wkbGate_creates_awe⟩,
    ⟨@SomaField.QuantumSim.quant_exp_1_awe_reachable⟩⟩


def c27 : Claim where
  id := "Philosophy.ledger-27"
  text := "`quant_exp_1` as an axiom does not encode the full benchmark."
  statement := Nonempty (type_of% @SomaField.LimbicTunnel.quant_exp_1)

instance : Witness c27 := .of ⟨@SomaField.LimbicTunnel.quant_exp_1⟩


def c28 : Claim where
  id := "Philosophy.ledger-28"
  text := "SFT is type-isomorphic to an 11D product decomposition."
  statement := Nonempty (type_of% @SomaField.MTheory.somaField_iso_mtheory)

instance : Witness c28 := .of ⟨@SomaField.MTheory.somaField_iso_mtheory⟩


def c29 : Claim where
  id := "Philosophy.ledger-29"
  text := "The 4D/8D/11D hierarchy is formally represented."
  statement := Nonempty (type_of% @SomaField.MTheory.organism_hierarchy) ∧
    Nonempty (type_of% @SomaField.Universal.hierarchy_4_lt_8) ∧
    Nonempty (type_of% @SomaField.Universal.hierarchy_8_lt_11) ∧
    Nonempty (type_of% @SomaField.Universal.hierarchy_4_lt_11)

instance : Witness c29 := .of ⟨⟨@SomaField.MTheory.organism_hierarchy⟩,
    ⟨@SomaField.Universal.hierarchy_4_lt_8⟩,
    ⟨@SomaField.Universal.hierarchy_8_lt_11⟩,
    ⟨@SomaField.Universal.hierarchy_4_lt_11⟩⟩


opaque row30 : Prop

def c30 : Claim where
  id := "Philosophy.ledger-30"
  text := "Full physical M-theory compactification is not proved."
  statement := row30


def c31 : Claim where
  id := "Philosophy.ledger-31"
  text := "OS axioms are applied to the Gaussian free field."
  statement := Nonempty (type_of% @SomaField.OSAxioms.freefield_USF_satisfies_OS_axioms)

instance : Witness c31 := .of ⟨@SomaField.OSAxioms.freefield_USF_satisfies_OS_axioms⟩


/-- Cited, not checked: SomaField.Universe.scale_shift_preserves_structure. -/
def c32 : Claim where
  id := "Philosophy.ledger-32"
  text := "Scale levels are represented as formal types."
  statement := Nonempty (type_of% @SomaField.Universal.field_at_every_scale)

instance : Witness c32 := .of ⟨@SomaField.Universal.field_at_every_scale⟩


opaque row33 : Prop

def c33 : Claim where
  id := "Philosophy.ledger-33"
  text := "Full cross-scale empirical sameness is untested."
  statement := row33


def c34 : Claim where
  id := "Philosophy.ledger-34"
  text := "Swarm propagator cost beats classical messaging when $K>N$."
  statement := Nonempty (type_of% @SomaField.SwarmPropagator.propagator_beats_classical)

instance : Witness c34 := .of ⟨@SomaField.SwarmPropagator.propagator_beats_classical⟩


def c35 : Claim where
  id := "Philosophy.ledger-35"
  text := "Global Green's-function optimality for swarms is axiomatic."
  statement := Nonempty (type_of% @SomaField.SwarmPropagator.greens_achieves_minimum_energy)

instance : Witness c35 := .of ⟨@SomaField.SwarmPropagator.greens_achieves_minimum_energy⟩


def c38 : Claim where
  id := "Philosophy.ledger-38"
  text := "BRECVEMA maps to a 7D compact sector plus gauge mode."
  statement := Nonempty (type_of% @SomaField.BRECVEMA.gauge_round_trip) ∧
    Nonempty (type_of% @SomaField.BRECVEMA.brecvema_compact_iso)

instance : Witness c38 := .of ⟨⟨@SomaField.BRECVEMA.gauge_round_trip⟩,
    ⟨@SomaField.BRECVEMA.brecvema_compact_iso⟩⟩


-- Cited as SomaField.Variational.brecvema_G2_decomposition; the name is at the root.
-- Cited as SomaField.Variational.delta_W_dof; the name is at the root.
def c39 : Claim where
  id := "Philosophy.ledger-39"
  text := "P24 trace decomposition is arithmetically proved."
  statement := Nonempty (type_of% @brecvema_G2_decomposition) ∧
    Nonempty (type_of% @delta_W_dof)

instance : Witness c39 := .of ⟨⟨@brecvema_G2_decomposition⟩,
    ⟨@delta_W_dof⟩⟩


def c40 : Claim where
  id := "Philosophy.ledger-40"
  text := "Euler-Lagrange is solved under invertible mass; G₂ homotopy is a labelled axiom."
  statement := Nonempty (type_of% @SomaField.Variational.euler_lagrange_BRECVEMA) ∧
    Nonempty (type_of% @SomaField.Variational.moduli_space_is_G2_homotopy)

instance : Witness c40 := .of ⟨⟨@SomaField.Variational.euler_lagrange_BRECVEMA⟩,
    ⟨@SomaField.Variational.moduli_space_is_G2_homotopy⟩⟩


def c41 : Claim where
  id := "Philosophy.ledger-41"
  text := "Cosmological $\\Omega_\\Lambda=7/11$ is arithmetic plus model comparison."
  statement := Nonempty (type_of% @SomaField.Cosmological.omega_lambda_fraction)

instance : Witness c41 := .of ⟨@SomaField.Cosmological.omega_lambda_fraction⟩


def c42 : Claim where
  id := "Philosophy.ledger-42"
  text := "Dark matter $\\Omega_{DM}=3/11$ is arithmetic plus model comparison."
  statement := Nonempty (type_of% @SomaField.DarkMatter.omega_dm_fraction)

instance : Witness c42 := .of ⟨@SomaField.DarkMatter.omega_dm_fraction⟩


def c43 : Claim where
  id := "Philosophy.ledger-43"
  text := "Baryon fraction $1/22$ is formal arithmetic."
  statement := Nonempty (type_of% @SomaField.DarkMatter.omega_baryon_fraction)

instance : Witness c43 := .of ⟨@SomaField.DarkMatter.omega_baryon_fraction⟩


def c44 : Claim where
  id := "Philosophy.ledger-44"
  text := "Local GR/static-Lambda chain uses axioms."
  statement := Nonempty (type_of% @SomaField.LocalGR.g2_implies_omega_lambda_static)

instance : Witness c44 := .of ⟨@SomaField.LocalGR.g2_implies_omega_lambda_static⟩


def c45 : Claim where
  id := "Philosophy.ledger-45"
  text := "The Fixed Point formal seed is small."
  statement := Nonempty (type_of% @SomaField.EnergyBudget.usf_is_fixed_point)

instance : Witness c45 := .of ⟨@SomaField.EnergyBudget.usf_is_fixed_point⟩


opaque row46 : Prop

def c46 : Claim where
  id := "Philosophy.ledger-46"
  text := "[T]-Theory as cultural self-propagation is a reading."
  statement := row46


opaque row47 : Prop

def c47 : Claim where
  id := "Philosophy.ledger-47"
  text := "The Soma Machine full history axis is intended, not complete."
  statement := row47


opaque row48 : Prop

def c48 : Claim where
  id := "Philosophy.ledger-48"
  text := "The instrument's maxim is that the human is the sensor."
  statement := row48


-- Cited as Emotion.emotionLang_is_universal; the name is at the root.
def c49 : Claim where
  id := "Philosophy.ledger-49"
  text := "Sherlock has built ontology/proof substrates."
  statement := Nonempty (type_of% @emotionLang_is_universal) ∧
    Nonempty (type_of% @awe_is_universal)

instance : Witness c49 := .of ⟨⟨@emotionLang_is_universal⟩,
    ⟨@awe_is_universal⟩⟩


opaque row50 : Prop

def c50 : Claim where
  id := "Philosophy.ledger-50"
  text := "Sherlock as a claim checker for the programme's papers is built (October 2026); as a \
      Markdown-macro framework it is proposed."
  statement := row50


-- Cited as Emotion.awe_involves_fear; the name is at the root.
-- Cited as Emotion.nostalgia_is_mixed; the name is at the root.
def c51 : Claim where
  id := "Philosophy.ledger-51"
  text := "Emotion ontology list and valence facts are locally checked."
  statement := Nonempty (type_of% @awe_involves_fear) ∧
    Nonempty (type_of% @nostalgia_is_mixed) ∧
    Nonempty (type_of% @fear_in_awe) ∧
    Nonempty (type_of% @nostalgia_requires_longing)

instance : Witness c51 := .of ⟨⟨@awe_involves_fear⟩,
    ⟨@nostalgia_is_mixed⟩,
    ⟨@fear_in_awe⟩,
    ⟨@nostalgia_requires_longing⟩⟩



opaque row53 : Prop

def c53 : Claim where
  id := "Philosophy.ledger-53"
  text := "The evidence-label method is a philosophical contribution."
  statement := row53


opaque row54 : Prop

def c54 : Claim where
  id := "Philosophy.ledger-54"
  text := "Russellian neutral-monist reading is a philosophical bridge."
  statement := row54


opaque row55 : Prop

def c55 : Claim where
  id := "Philosophy.ledger-55"
  text := "The programme needs threshold calibration, replication, hardware or empirical runs, \
      and Sherlock V0."
  statement := row55

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([derivedUnderAssumptions], c1),
   ([derivedUnderAssumptions], c2),
   ([kernelVerified], c3),
   ([kernelVerified], c4),
   ([kernelVerified], c5),
   ([kernelVerified], c6),
   ([openHypothesis], c7),
   ([derivedUnderAssumptions], c8),
   ([kernelVerified], c9),
   ([kernelVerified], c10),
   ([kernelVerified], c11),
   ([kernelVerified], c12),
   ([derivedUnderAssumptions], c13),
   ([kernelVerified], c14),
   ([derivedUnderAssumptions], c15),
   ([derivedUnderAssumptions], c16),
   ([derivedUnderAssumptions], c17),
   ([derivedUnderAssumptions], c18),
   ([derivedUnderAssumptions], c19),
   ([interpretive], c20),
   ([derivedUnderAssumptions], c21),
   ([derivedUnderAssumptions], c22),
   ([simulated], Books.cStatevector),
   ([simulated], Books.cReachability),
   ([kernelVerified], c25),
   ([kernelVerified], c26),
   ([derivedUnderAssumptions], c27),
   ([kernelVerified], c28),
   ([kernelVerified], c29),
   ([openHypothesis], c30),
   ([kernelVerified], c31),
   ([kernelVerified], c32),
   ([openHypothesis], c33),
   ([kernelVerified], c34),
   ([derivedUnderAssumptions], c35),
   ([kernelVerified], c38),
   ([kernelVerified], c39),
   ([openHypothesis], c40),
   ([derivedUnderAssumptions], c41),
   ([derivedUnderAssumptions], c42),
   ([kernelVerified], c43),
   ([derivedUnderAssumptions], c44),
   ([kernelVerified], c45),
   ([interpretive], c46),
   ([openHypothesis], c47),
   ([interpretive], c48),
   ([derivedUnderAssumptions], c49),
   ([kernelVerified, openHypothesis], c50),
   ([kernelVerified], c51),
   ([empiricalResult], Books.cNoSorry),
   ([interpretive], c53),
   ([interpretive], c54),
   ([openHypothesis], c55)]

#labels ledger

/-- The volume's claims: its ledger. -/
def claims : List Claim := ledger.map (·.2)

#status claims

end TTheory.Books.Philosophy
