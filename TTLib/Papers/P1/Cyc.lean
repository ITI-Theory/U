/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import OpenCycNative.Mt.UniversalVocabularyMt
import TTLib.Papers.P1

/-!
# P1 against OpenCyc: what is not an equation, checked as the file compiles

P1's words for feelings, brain regions and nervous systems, each anchored to an OpenCyc constant of
native OpenCyc (`bld/opencyc`, ISS-141): a constant is a set of things, a microtheory a class, and
a fact a field of it, found by instance search. An anchor carries its fact as a proof under
`[UniversalVocabularyMt]`, so every claim here is kernel-verified *in* OpenCyc's universal
vocabulary: it holds under OpenCyc's facts, not of the world. A wrong name is an unknown constant
and does not compile; where OpenCyc has nothing, the word is marked unanchored, visibly, and never
given an invented name.

This replaces the first form (the `EmotionCyc` interpreter of 11 Oct: constants as strings, facts
as `Holds` sentences, each anchor an Aesop search). Its finding stands: of the 28 names in
`EmotionOntology`'s Interpreter 4, 25 are not OpenCyc's (`Fear-Emotion`, `NegativeEmotion`, ...).

Apart from the chapter `TTLib.Papers.P1` because it imports all of `UniversalVocabularyMt`.
-/

namespace TTLib.Papers.P1.Cyc

open OpenCyc OpenCycMt

/-- A word of the paper: an OpenCyc constant that `UniversalVocabularyMt` says is in `t`, or
    unanchored (OpenCyc has no such constant). -/
inductive Word (t : _root_.Set Thing)
  | anchored (c : _root_.Set Thing) (h : ∀ [UniversalVocabularyMt], toThing c ∈ t) : Word t
  | unanchored : String → Word t

/-! ## The feelings the paper names

Fear, shame, calm (regulated calm), awe and nostalgia are OpenCyc emotion types. Anxiety, the face
of flight in Table 2, is not: OpenCyc has no constant `Anxiety`, so it stays unanchored. -/

abbrev Emotion := Word EmotionalQuantityType

def fear : Emotion :=
  .anchored Fear (by intro; exact UniversalVocabularyMt.P70.«Fear ∈ EmotionalQuantityType»)
def shame : Emotion :=
  .anchored Shame (by intro; exact UniversalVocabularyMt.P71.«Shame ∈ EmotionalQuantityType»)
def calm : Emotion :=
  .anchored Calmness (by intro; exact UniversalVocabularyMt.P69.«Calmness ∈ EmotionalQuantityType»)
def awe : Emotion :=
  .anchored Awe (by intro; exact UniversalVocabularyMt.P71.«Awe ∈ EmotionalQuantityType»)
def nostalgia : Emotion :=
  .anchored Nostalgia
    (by intro; exact UniversalVocabularyMt.P71.«Nostalgia ∈ EmotionalQuantityType»)
def anxiety : Emotion := .unanchored "Anxiety"

-- OpenCyc has no constant `Anxiety`: the name does not compile.
#check_failure Anxiety

/-! ## The three layers' anatomy

Layer 1 is the brainstem, Layer 2 the limbic system: both OpenCyc anatomical parts. Layer 3, the
prefrontal cortex, has no OpenCyc constant. -/

abbrev Anatomy := Word UniqueAnatomicalPartType

def layer1 : Anatomy :=
  .anchored BrainStem
    (by intro; exact UniversalVocabularyMt.P2.«BrainStem ∈ UniqueAnatomicalPartType»)
def layer2 : Anatomy :=
  .anchored LimbicSystem
    (by intro; exact UniversalVocabularyMt.P2.«LimbicSystem ∈ UniqueAnatomicalPartType»)
def layer3 : Anatomy := .unanchored "PrefrontalCortex"

#check_failure PrefrontalCortex

/-! ## Table 2's nervous systems

Polyvagal theory's states rest on two systems OpenCyc knows as internal body regions: the
sympathetic nervous system (fight and flight) and the vagus nerve (ventral and dorsal vagal; OpenCyc
has the nerve, not its two branches). -/

abbrev BodyRegion := Word InternalAnimalBodyRegionType

def sympathetic : BodyRegion :=
  .anchored SympatheticNervousSystem (by
    intro
    exact UniversalVocabularyMt.P12.«SympatheticNervousSystem ∈ InternalAnimalBodyRegionType»)
def vagus : BodyRegion :=
  .anchored VagusNerve
    (by intro; exact UniversalVocabularyMt.P48.«VagusNerve ∈ InternalAnimalBodyRegionType»)

/-- Each polyvagal state's nervous system, as OpenCyc has it. -/
def _root_.TTLib.Papers.P1.Polyvagal.system : Polyvagal → BodyRegion
  | .ventralVagal => vagus
  | .sympathetic => sympathetic
  | .dorsalVagal => vagus

/-! ## The claims, in OpenCyc's universal vocabulary -/

open TTLib

def cFeelings : Claim where
  id := "P1.feelings"
  text := "Fear, shame, calm, awe and nostalgia are emotions."
  statement := ∀ [UniversalVocabularyMt], ∀ c ∈ [Fear, Shame, Calmness, Awe, Nostalgia],
    toThing c ∈ EmotionalQuantityType

instance : Witness cFeelings := .of (by
  intro _ c hc
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hc
  rcases hc with rfl | rfl | rfl | rfl | rfl
  · exact UniversalVocabularyMt.P70.«Fear ∈ EmotionalQuantityType»
  · exact UniversalVocabularyMt.P71.«Shame ∈ EmotionalQuantityType»
  · exact UniversalVocabularyMt.P69.«Calmness ∈ EmotionalQuantityType»
  · exact UniversalVocabularyMt.P71.«Awe ∈ EmotionalQuantityType»
  · exact UniversalVocabularyMt.P71.«Nostalgia ∈ EmotionalQuantityType»)

/-- OpenCyc has no constant for anxiety: the paper's word has nothing to be checked against. -/
opaque anxietyIsAnEmotion : Prop

def cAnxiety : Claim where
  id := "P1.anxiety"
  text := "Anxiety (flight, Table 2) is an emotion."
  statement := anxietyIsAnEmotion

def cLayers : Claim where
  id := "P1.layers"
  text := "The brainstem and the limbic system, Layers 1 and 2, are parts of the body; the \
    brainstem is a brain region."
  statement := ∀ [UniversalVocabularyMt],
    toThing BrainStem ∈ BrainRegionType ∧ toThing LimbicSystem ∈ UniqueAnatomicalPartType

instance : Witness cLayers := .of (by
  intro
  exact ⟨UniversalVocabularyMt.P24.«BrainStem ∈ BrainRegionType»,
    UniversalVocabularyMt.P2.«LimbicSystem ∈ UniqueAnatomicalPartType»⟩)

def cPolyvagal : Claim where
  id := "P1.table2"
  text := "Fight and flight share one nervous system, the sympathetic; calm and freeze share \
    the vagus."
  statement := Attractor.fight.polyvagal.system = Attractor.flight.polyvagal.system ∧
    Attractor.regulatedCalm.polyvagal.system = Attractor.freeze.polyvagal.system

instance : Witness cPolyvagal := .of ⟨rfl, rfl⟩

def claims : List Claim := [cFeelings, cAnxiety, cLayers, cPolyvagal]

#status claims

end TTLib.Papers.P1.Cyc
