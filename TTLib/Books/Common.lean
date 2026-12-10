/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Labels
import TTLib.Papers.P2
import TTLib.Papers.P11
import TTLib.Papers.P20
import FieldAxioms

/-!
# The books' common claims

The books' Evidence Ledgers repeat a handful of rows (the axiom registry, the proof surface,
QUANT-EXP-1, the M-theory isomorphism, the consciousness threshold). Each is written once here and
every book's ledger points to it, so a row has one state everywhere.
-/

namespace TTLib.Books

open TTLib

opaque noSorry : Prop
opaque consciousnessCalibrated : Prop

/-- The registry's axioms (paper/FieldAxioms.lean, a library since 28 Nov, ISS-130), each named: the
    statement is that each is available, and its witness uses each, so the claim's receipt lists them all
    (derived under assumptions, as the books label it). -/
def registryAxioms : Prop :=
  Nonempty (type_of% @PerceptIsPropagatorPole) ∧ Nonempty (type_of% @AttractorIsHopfieldMinimum) ∧
  Nonempty (type_of% @TherapyIsRGFlow) ∧ Nonempty (type_of% @TopologicalTraumaRequiresTopologicalIntervention) ∧
  Nonempty (type_of% @GoldstoneAfterimagePersists) ∧ Nonempty (type_of% @EmotionLangIsUniversal) ∧
  Nonempty (type_of% @AesopImplementsCoIdentification) ∧
  Nonempty (type_of% @HypnopompicStateOptimisesCoIdentification) ∧
  Nonempty (type_of% @HRVIsSomaFieldSpectralDensity) ∧ Nonempty (type_of% @CoIdentificationIsAbduction) ∧
  Nonempty (type_of% @DyadicPropagatorExists) ∧ Nonempty (type_of% @CTheoremHoldsForSomaField) ∧
  Nonempty (type_of% @SomaFieldIsQUBO) ∧ Nonempty (type_of% @QuantumTunnelingChangesWindingNumber) ∧
  Nonempty (type_of% @TopologyIsPhysicsLevelInvariant) ∧ Nonempty (type_of% @WindingFunctorPreservesTopology)

def cRegistry : Claim where
  id := "Books.registry"
  text := "FieldAxioms.lean is an axiom registry; results depending on it are assumption-bound."
  statement := registryAxioms

instance : Witness cRegistry := .of
  ⟨⟨@PerceptIsPropagatorPole⟩, ⟨@AttractorIsHopfieldMinimum⟩, ⟨@TherapyIsRGFlow⟩,
   ⟨@TopologicalTraumaRequiresTopologicalIntervention⟩, ⟨@GoldstoneAfterimagePersists⟩, ⟨@EmotionLangIsUniversal⟩,
   ⟨@AesopImplementsCoIdentification⟩, ⟨@HypnopompicStateOptimisesCoIdentification⟩,
   ⟨@HRVIsSomaFieldSpectralDensity⟩, ⟨@CoIdentificationIsAbduction⟩, ⟨@DyadicPropagatorExists⟩,
   ⟨@CTheoremHoldsForSomaField⟩, ⟨@SomaFieldIsQUBO⟩, ⟨@QuantumTunnelingChangesWindingNumber⟩,
   ⟨@TopologyIsPhysicsLevelInvariant⟩, ⟨@WindingFunctorPreservesTopology⟩⟩

def cNoSorry : Claim where
  id := "Books.no-sorry"
  text := "No real sorry remains in the programme's own Lean (five were closed in October 2026); \
    axioms remain."
  statement := noSorry

def cIsomorphism : Claim where
  id := "Books.isomorphism"
  text := "somaField_iso_mtheory: a type/product isomorphism (a Lean round-trip), not by itself a \
    physical compactification proof (P11)."
  statement := Papers.P11.cEleven.statement

instance [h : Witness Papers.P11.cEleven] : Witness cIsomorphism := .of h.proof

def cThreshold : Claim where
  id := "Books.threshold"
  text := "consciousness_dichotomy: the consciousness threshold theorem is formal arithmetic over \
      a \
    defined predicate, an order split around √2 (P20)."
  statement := Papers.P20.cConsciousness.statement

instance [h : Witness Papers.P20.cConsciousness] : Witness cThreshold := .of h.proof

def cCalibrated : Claim where
  id := "Books.calibrated"
  text := "Consciousness as a threshold crossing (a calibrated limbic phase transition) remains to \
    be measured."
  statement := consciousnessCalibrated

def cStatevector : Claim where
  id := "Books.statevector"
  text := "QUANT-EXP-1 is an exact eight-qubit statevector simulation: 2⁸ = 256 basis states, 64 \
    of them Awe-dominant (P2), the anneal shifting occupancy towards them."
  statement := (2 : ℕ) ^ 8 = 256 ∧ Papers.P2.cShift.statement

instance [h : Witness Papers.P2.cShift] : Witness cStatevector := .of ⟨by norm_num, h.proof⟩

def cReachability : Claim where
  id := "Books.reachability"
  text := "QUANT-EXP-1 supports model-class reachability, not hardware, therapy or runtime \
    advantage: cold classical escape zero in the tested runs, Awe occupancy 0.25 → 0.41 (P2)."
  statement := Papers.P2.cColdRun.statement ∧ Papers.P2.cShift.statement

instance [h : Witness Papers.P2.cColdRun] [g : Witness Papers.P2.cShift] : Witness cReachability :=
  .of ⟨h.proof, g.proof⟩

def cLean : Claim where
  id := "Books.lean"
  text := "Lean checks formal statements against definitions and axioms, not their intended \
    worldly interpretation: the 1D oscillator's Green's function is proved (greens_fn_is_SHO), and \
    its reading for the 3D field, 'the 3D G is an oscillator', is refuted (P20; only u = rG is)."
  statement := Papers.P20.cSHO.statement ∧ Papers.P20.cIdentification.denial

instance [w : Witness Papers.P20.cSHO] [r : Refutation Papers.P20.cIdentification] : Witness cLean :=
  .of ⟨w.proof, r.disproof⟩

end TTLib.Books
