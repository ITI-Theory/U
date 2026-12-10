/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Lean.Data.Json

/-!
# The programme's own vocabulary (TTheoryVocabularyMt; TTLib concepts)

OpenCyc and NextKB's FrameNet do not have the programme's technical words, or have them in another sense (OpenCyc's
Threshold is part of a building, Landscape a topographical feature, NeuralNetwork an AI program; FrameNet's "dampen" is
to make wet). Each constant here is the programme's own definition, named `-TTLib`, placed under existing OpenCyc
collections by `genls`; a predicate under existing OpenCyc predicates by `genlPreds`; a word, the English for a
constant OpenCyc already has; a verb, an existing FrameNet sense typed with an OpenCyc event type. Anchors are
deliberately neutral: a model quantity is a ScalarQuantity, not a physical claim.

Checked against OpenCyc by `lake exe vocabcheck` (sherlock/Tools/VocabCheck.lean: every anchor OpenCyc's, no name
already OpenCyc's, no constant under two disjoint collections); exported as `TTLib/data/vocabulary.json`, which
`sherlock/semtrans.py` merges into the indexes (marked the programme's, never OpenCyc's facts) and the affidavit
language accepts. Was registry/vocabulary.yaml (ISS-089, ISS-155) until 10 Dec (NextKB box (5)).
-/

namespace TTLib.Vocabulary

def microtheory : String := "TTheoryVocabularyMt"

structure Constant where
  name : String
  genls : List String
  words : List String
  comment : String

structure Predicate where
  name : String
  genlPreds : List String
  arity : Nat
  comment : String

structure Word where
  word : String
  constant : String

structure Verb where
  word : String
  type : String
  template : String
  comment : String

def constants : List Constant := [
  ⟨"Propagator-TTLib", ["MathematicalObject"], ["propagator"],
    "A Green's function G(x, x') of the field equation (nabla^2 + k^2) G = delta, the response at x to a source at x'."⟩,
  ⟨"PropagatorPole-TTLib", ["MathematicalObject"], ["pole"],
    "A pole of a propagator, a complex frequency where the response diverges (a resonance); not OpenCyc's Pole-Rod, AxialPoleOfPlanet or Poles (ISS-063)."⟩,
  ⟨"RGFlow-TTLib", ["MathematicalObject"], ["flow"],
    "A renormalisation-group flow, couplings carried from one scale of resolution to another (RenormalisationGroup.lean); a mathematical object, not an event (ISS-063)."⟩,
  ⟨"SpectralDensity-TTLib", ["MathematicalObject"], ["spectrum"],
    "A power spectral density, the power of a signal per frequency (as in HRV's spectrum)."⟩,
  ⟨"HeartRateVariability-TTLib", ["PhysiologicalQuantity"], ["hrv", "variability"],
    "Heart rate variability, the beat-to-beat variation of the heart rate (RMSSD, its spectrum)."⟩,
  ⟨"HopfieldMinimum-TTLib", ["MathematicalObject"], ["minimum"],
    "A local minimum of a Hopfield network's energy, where recall settles."⟩,
  ⟨"QUBO-TTLib", ["MathematicalObject"], ["qubo"],
    "A quadratic unconstrained binary optimisation problem (the Ising/Hopfield energy as an annealer takes it)."⟩,
  ⟨"CoIdentification-TTLib", ["Reasoning"], ["co-identification"],
    "Mathematical co-identification (P3): identifying one system's structure with another's and transferring results."⟩,
  ⟨"Abduction-TTLib", ["Reasoning"], ["abduction"],
    "Abductive inference, to the best explanation (not OpenCyc's abducting, a kidnapping)."⟩,
  ⟨"Attractor-TTLib", ["MathematicalObject"], ["attractor"],
    "A state or set of states of a dynamical model that nearby trajectories approach (an emotional basin in the programme's models)."⟩,
  ⟨"EnergyLandscape-TTLib", ["MathematicalObject"], ["landscape"],
    "The energy function of a model over its state space, pictured as terrain (not OpenCyc's Landscape, a topographical feature)."⟩,
  ⟨"EnergyBarrier-TTLib", ["MathematicalObject"], ["barrier"],
    "A ridge of the energy landscape separating two basins; its height sets how hard a transition is."⟩,
  ⟨"LimbicGate-TTLib", ["MathematicalObject"], ["gate"],
    "A barrier on a path through the model's state space that opens when the limbic field is above its height (LimbicTunnel.lean)."⟩,
  ⟨"Threshold-TTLib", ["ScalarQuantity"], ["threshold"],
    "A value of a model quantity at which its behaviour changes (not OpenCyc's Threshold, part of a building)."⟩,
  ⟨"MemoryKernel-TTLib", ["MathematicalObject"], ["kernel"],
    "The memory kernel K(tau) of the programme's temporal dynamics, weighting the past in the present response."⟩,
  ⟨"CouplingMatrix-TTLib", ["MathematicalObject"], ["matrix"],
    "The coupling matrix W between emotion modes (W_ij > 0, mode j amplifies mode i)."⟩,
  ⟨"Coupling-TTLib", ["ScalarQuantity"], ["coupling"],
    "The strength of an interaction between two modes or two people in a model."⟩,
  ⟨"HopfieldNetwork-TTLib", ["MathematicalObject"], ["hopfield"],
    "A Hopfield network as a mathematical model of associative memory (not OpenCyc's NeuralNetwork, an AI program)."⟩,
  ⟨"LimbicField-TTLib", ["ScalarQuantity"], ["phi"],
    "The order parameter Phi of the programme's models (the limbic field, the FX slider); a model quantity, interpretive."⟩,
  ⟨"SomaField-TTLib", ["Field-LogicalOrPhysical"], ["soma-field"],
    "The programme's field of emotional states; whether it is physical is an open hypothesis, so it is placed under Field-LogicalOrPhysical."⟩,
  ⟨"UniversalSomaticField-TTLib", ["Field-LogicalOrPhysical"], ["usf"],
    "The Universal Somatic Field, the soma-field at every scale; its physical reading is an open hypothesis."⟩,
  ⟨"CosmologicalConstant-TTLib", ["PhysicalQuantity"], ["lambda"],
    "The cosmological constant Lambda of general relativity, which the programme compares with its derived value."⟩,
  ⟨"FeltSafety-TTLib", ["FeelingAttribute"], ["safety"],
    "The feeling of being safe, a mode of the programme's models (OpenCyc has only SafetyFn)."⟩,
  ⟨"HeartRate-TTLib", ["Rate", "PhysiologicalQuantity"], ["heart rate"],
    "The number of heartbeats per unit time."⟩,
  ⟨"Tempo-TTLib", ["Frequency"], ["tempo"],
    "The pace of music, beats per unit time."⟩,
  ⟨"NeuralSynchrony-TTLib", ["ScalarQuantity"], ["synchrony"],
    "The degree to which neural oscillations are in phase (Kuramoto's order parameter r in the programme's models)."⟩,
  ⟨"Dyad-TTLib", ["SocialGroup"], ["dyad", "dyadic"],
    "Two people treated as one coupled system."⟩,
  ⟨"GeologicalMap-TTLib", ["Map"], ["geological map", "geological cross-section"],
    "A map or cross-section of rock units and structures (soma-field-book SFB15-18; the author, 10 Dec)."⟩,
  ⟨"FourDimensionalGeologicalModel-TTLib", ["Map"], ["four-dimensional", "4D model"],
    "Structural geology's 4D: a structure's three-dimensional geometry through time, time the fourth axis (restoration, kinematic models); a map, not a four-dimensional object."⟩,
  ⟨"CognitiveMap-TTLib", ["ConceptualWork"], ["cognitive map", "the nervous system's model"],
    "The nervous system's model of the body and the world (soma-field-book), not only psychology's sense of the term."⟩]

def predicates : List Predicate := [
  ⟨"coupledWith-TTLib", ["correlatedWith"], 2,
    "Two quantities coupled in the field equation (a nonzero entry of the coupling matrix): each drives the other. \
    Coupling implies correlation (its genlPreds), not the reverse (soma-field-book SFB15-18; the author, 10 Dec)."⟩]

def words : List Word := [⟨"simulation", "ComputerSimulation"⟩,
  ⟨"axiom", "Axiom"⟩,
  ⟨"definition", "Definition"⟩,
  ⟨"dimension", "Dimension"⟩,
  ⟨"limbic", "LimbicSystem"⟩,
  ⟨"hysteresis", "Hysteresis"⟩,
  ⟨"tunnelling", "QuantumTunneling"⟩,
  ⟨"tunneling", "QuantumTunneling"⟩,
  ⟨"percept", "Perceiving"⟩]

def verbs : List Verb := [
  ⟨"amplify", "IncreaseAction", "increase/2",
    "to raise the value of a mode or quantity (FrameNet has no amplify)"⟩,
  ⟨"deepen", "IncreaseAction", "increase/2",
    "to raise a depth: a barrier, a basin"⟩,
  ⟨"activate", "IncreaseAction", "increase/2",
    "to raise a mode's activation (NextKB's activate is a device's change of state)"⟩,
  ⟨"soften", "DecreaseAction", "lower/0",
    "to lower a barrier's height (FrameNet's soften is a change of consistency)"⟩,
  ⟨"dampen", "DecreaseAction", "lower/0",
    "to lower an amplitude (FrameNet's dampen is to make wet)"⟩,
  ⟨"reduce", "DecreaseAction", "lower/0",
    "to lower a value (NextKB types its scale sense of reduce IncreaseAction, an error)"⟩,
  ⟨"trigger", "CausationEvent", "cause/1",
    "to cause (NextKB's trigger is a mechanism's trigger)"⟩]


theorem names_unique : ((constants.map (·.name)) ++ (predicates.map (·.name))).Nodup := by decide

#guard (constants ++ []).all fun c => c.name.endsWith "-TTLib"
#guard predicates.all fun p => p.name.endsWith "-TTLib"

open Lean in
/-- `TTLib/data/vocabulary.json`, in the shape the checks read. -/
def toJson : Json :=
  let strs (xs : List String) := Json.arr (xs.map Json.str).toArray
  Json.mkObj [("microtheory", Json.str microtheory),
    ("constants", Json.arr (constants.map fun c => Json.mkObj [("name", Json.str c.name), ("genls", strs c.genls),
      ("words", strs c.words), ("comment", Json.str c.comment)]).toArray),
    ("predicates", Json.arr (predicates.map fun p => Json.mkObj [("name", Json.str p.name),
      ("genlPreds", strs p.genlPreds), ("arity", Json.num p.arity), ("comment", Json.str p.comment)]).toArray),
    ("words", Json.arr (words.map fun w => Json.mkObj [("word", Json.str w.word),
      ("constant", Json.str w.constant)]).toArray),
    ("verbs", Json.arr (verbs.map fun v => Json.mkObj [("word", Json.str v.word), ("type", Json.str v.type),
      ("template", Json.str v.template), ("comment", Json.str v.comment)]).toArray)]

end TTLib.Vocabulary
