/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import AnyMap.Basic

/-!
# The Any map: the areas (ISS-155)

The author, 3 Dec: "non-human, dogs, cats ... flowers, trees ... OpenStax bio ... geology, three types of rocks,
geological times ... just covering the key 15 subjects in the fractal thesis? am I blowing up the spec, or adding a bit
in order to STOP an explosion later?" The rule that stops it: an area enters only with its OpenCyc roots (what "all of
it" means), one open textbook as its authority (the licence read on the local copy's copyright page,
docs/agent/BASELINE-SOURCES.md), and its grain, the textbook's chapters. Coverage is counted on the roots now and on
the chapters next; anything finer is out of scope by rule.

The fifteen books of the fractal thesis (books/T-Theory/books.yaml), and LIFE, the living things the books stand on
(not a book: the author's question). An area whose subject is not a located thing (mathematics, philosophy) has no
roots here: said, not forced.
-/

namespace AnyMap

/-- An open authority: the book, its licence as printed in the local copy. -/
structure Authority where
  title : String
  licence : String
  deriving Repr

/-- A chapter of the authority: its title (an index fact) and the OpenCyc classes it is about; covered when the
machine shows one of them. A chapter about no located thing (heredity, metabolism) has none: never covered by a scene. -/
structure Chapter where
  title : String
  classes : List String
  deriving Repr

/-- An area: its id (the book's), its OpenCyc roots, its authority, the chapters the grain is counted on. -/
structure Area where
  id : String
  roots : List String
  authority : Option Authority
  chapters : List Chapter := []
  deriving Repr

/-- OpenStax Biology 2e (the CC BY local copy): its 47 chapters. -/
def biology2e : List Chapter := [
  ⟨"1 The Study of Life", ["BiologicalLivingObject"]⟩, ⟨"2 The Chemical Foundation of Life", ["Atom", "Molecule"]⟩,
  ⟨"3 Biological Macromolecules", ["Molecule"]⟩, ⟨"4 Cell Structure", ["Cell"]⟩,
  ⟨"5 Structure and Function of Plasma Membranes", ["CellMembrane"]⟩, ⟨"6 Metabolism", []⟩,
  ⟨"7 Cellular Respiration", ["Mitochondrion"]⟩, ⟨"8 Photosynthesis", ["Chloroplast"]⟩,
  ⟨"9 Cell Communication", ["Synapse"]⟩, ⟨"10 Cell Reproduction", ["Cell"]⟩, ⟨"11 Meiosis and Sexual Reproduction", []⟩,
  ⟨"12 Mendel's Experiments and Heredity", []⟩, ⟨"13 Modern Understandings of Inheritance", []⟩,
  ⟨"14 DNA Structure and Function", ["DNAMolecule"]⟩, ⟨"15 Genes and Proteins", ["InheritingGene"]⟩, ⟨"16 Gene Expression", []⟩,
  ⟨"17 Biotechnology and Genomics", []⟩, ⟨"18 Evolution and the Origin of Species", []⟩, ⟨"19 The Evolution of Populations", []⟩,
  ⟨"20 Phylogenies and the History of Life", []⟩, ⟨"21 Viruses", ["Virus"]⟩,
  ⟨"22 Prokaryotes: Bacteria and Archaea", ["ProkaryoticCell", "Bacterium"]⟩, ⟨"23 Protists", ["UnicellularProtist", "MulticellularProtist"]⟩,
  ⟨"24 Fungi", ["Fungus"]⟩, ⟨"25 Seedless Plants", ["Fern"]⟩, ⟨"26 Seed Plants", ["FloweringPlant"]⟩,
  ⟨"27 Introduction to Animal Diversity", ["Animal"]⟩, ⟨"28 Invertebrates", ["Invertebrate", "Jellyfish", "Mollusk", "Insect"]⟩,
  ⟨"29 Vertebrates", ["Vertebrate", "Fish", "Bird"]⟩, ⟨"30 Plant Form and Physiology", ["Plant"]⟩,
  ⟨"31 Soil and Plant Nutrition", []⟩, ⟨"32 Plant Reproduction", ["Wildflower", "FlowerBud"]⟩,
  ⟨"33 The Animal Body: Basic Form and Function", ["HumanBody"]⟩, ⟨"34 Animal Nutrition and the Digestive System", ["Stomach"]⟩,
  ⟨"35 The Nervous System", ["NervousSystem", "Neuron", "Brain", "SpinalCord"]⟩, ⟨"36 Sensory Systems", ["Eye", "Ear"]⟩,
  ⟨"37 The Endocrine System", []⟩, ⟨"38 The Musculoskeletal System", ["Muscle", "LegBone", "FlatBone"]⟩, ⟨"39 The Respiratory System", ["Lung"]⟩,
  ⟨"40 The Circulatory System", ["Heart", "Artery", "Capillary", "Bloodstream"]⟩,
  ⟨"41 Osmotic Regulation and Excretion", ["Kidney", "Ureter"]⟩, ⟨"42 The Immune System", []⟩,
  ⟨"43 Animal Reproduction and Development", []⟩, ⟨"44 Ecology and the Biosphere", ["Ecosystem"]⟩,
  ⟨"45 Population and Community Ecology", []⟩, ⟨"46 Ecosystems", ["Ecosystem", "CoralReef", "Forest"]⟩,
  ⟨"47 Conservation Biology and Biodiversity", []⟩
]

/-- Earle, Physical Geology 2e (BCcampus, the CC BY local copy): its 22 chapters. -/
def physicalGeology : List Chapter := [
  ⟨"1 Introduction to Geology", ["TopographicalFeature"]⟩, ⟨"2 Minerals", ["Mineral"]⟩, ⟨"3 Intrusive Igneous Rocks", ["IgneousRock"]⟩,
  ⟨"4 Volcanism", ["Volcano"]⟩, ⟨"5 Weathering and Soil", []⟩, ⟨"6 Sediments and Sedimentary Rocks", ["SedimentaryRock"]⟩,
  ⟨"7 Metamorphism and Metamorphic Rocks", ["MetamorphicRock"]⟩, ⟨"8 Measuring Geological Time", []⟩, ⟨"9 Earth's Interior", []⟩,
  ⟨"10 Plate Tectonics", []⟩, ⟨"11 Earthquakes", ["Earthquake"]⟩, ⟨"12 Geological Structures", ["ThrustFault"]⟩,
  ⟨"13 Streams and Floods", ["River", "Stream"]⟩, ⟨"14 Groundwater", []⟩, ⟨"15 Mass Wasting", ["Landslide"]⟩,
  ⟨"16 Glaciation", ["Glacier"]⟩, ⟨"17 Shorelines", ["Beach"]⟩, ⟨"18 Geology of the Oceans", ["Ocean"]⟩,
  ⟨"19 Climate Change", []⟩, ⟨"20 Geological Resources", ["Mineral"]⟩, ⟨"21 Geological History of Western Canada", ["Mountain"]⟩,
  ⟨"22 The Origin of Earth and the Solar System", ["Planet", "PlanetInTheSolarSystem"]⟩
]

def openstax (t : String) : Option Authority := some ⟨s!"OpenStax, {t}", "CC BY 4.0 (the local copy)"⟩

/-- An open book not on this machine yet: the licence to be read on the copy fetched (OpenStax now lists some new
editions as CC BY-NC-SA). -/
def toFetch (t : String) : Option Authority := some ⟨t, "not on this machine: read the licence of the copy fetched"⟩

def areas : List Area := [
  ⟨"book-gateway", ["SpatialThing-Localized"], none, []⟩,
  ⟨"book-physics", ["AstronomicalObject", "Atom", "AtomicNucleus", "Electron"], openstax "College Physics; Astronomy 2e", []⟩,
  ⟨"book-neuroscience", ["NervousSystem", "Neuron", "Brain"], openstax "Psychology 2e; Biology 2e (ch. 35-36)", []⟩,
  ⟨"book-philosophy", [], openstax "Introduction to Philosophy", []⟩,
  ⟨"book-complex-systems", ["Ecosystem", "Group"], none, []⟩,
  ⟨"book-computing", ["Computer-Generic", "InformationBearingThing"], none, []⟩,
  ⟨"book-mathematics", [], openstax "Precalculus; Calculus (reference only)", []⟩,
  ⟨"book-music", ["MusicalInstrument"], none, []⟩,
  ⟨"book-trauma", ["PhysiologicalCondition"], openstax "Psychology 2e", []⟩,
  ⟨"book-geology", ["StoneStuff", "Mineral", "TopographicalFeature"], some ⟨"Earle, Physical Geology 2e (BCcampus)", "CC BY 4.0 (the local copy)"⟩, physicalGeology⟩,
  ⟨"book-society", ["City", "SmallGroupOfPeople", "CrowdOfPeople"], toFetch "OpenStax, Introduction to Sociology", []⟩,
  ⟨"book-economics", ["Organization"], toFetch "OpenStax, Principles of Economics", []⟩,
  ⟨"book-law", ["GeopoliticalEntity"], none, []⟩,
  ⟨"book-ppe", ["GeopoliticalEntity", "Organization"], none, []⟩,
  ⟨"book-rewiring", ["Brain", "PhysiologicalCondition"], openstax "Psychology 2e (development)", []⟩,
  ⟨"life", ["BiologicalLivingObject"], openstax "Biology 2e", biology2e⟩
]

end AnyMap
