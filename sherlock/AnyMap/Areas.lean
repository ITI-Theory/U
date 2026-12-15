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

The books of the fractal thesis (TTLib/Books/Series.lean; Astrophysics and Cosmology, Book 7 since 15 Dec, has no area yet), and LIFE, the living things the books stand on
(not a book: the author's question). An area whose subject is not a located thing (mathematics, philosophy) has no
roots here: said, not forced.
-/

namespace AnyMap

/-- An open authority: the book, its licence as printed in the local copy. -/
structure Authority where
  title : String
  licence : String
  deriving Repr

/-- A chapter of the authority: its title (an index fact), the OpenCyc classes it is about, and the scenes that show
it; covered when the machine shows one of its classes or has one of its scenes. -/
structure Chapter where
  title : String
  classes : List String
  /-- The machine's own scenes that show the chapter (AnyMap.scenes ids), for a chapter about no located thing
  (memory, therapy, orbits): covered when the scene exists. -/
  shownBy : List String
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
  ⟨"1 The Study of Life", ["BiologicalLivingObject"], []⟩, ⟨"2 The Chemical Foundation of Life", ["Atom", "Molecule"], []⟩,
  ⟨"3 Biological Macromolecules", ["Molecule"], []⟩, ⟨"4 Cell Structure", ["Cell"], []⟩,
  ⟨"5 Structure and Function of Plasma Membranes", ["CellMembrane"], []⟩, ⟨"6 Metabolism", [], []⟩,
  ⟨"7 Cellular Respiration", ["Mitochondrion"], []⟩, ⟨"8 Photosynthesis", ["Chloroplast"], []⟩,
  ⟨"9 Cell Communication", ["Synapse"], []⟩, ⟨"10 Cell Reproduction", ["Cell"], []⟩, ⟨"11 Meiosis and Sexual Reproduction", [], []⟩,
  ⟨"12 Mendel's Experiments and Heredity", [], []⟩, ⟨"13 Modern Understandings of Inheritance", [], []⟩,
  ⟨"14 DNA Structure and Function", ["DNAMolecule"], []⟩, ⟨"15 Genes and Proteins", ["InheritingGene"], []⟩, ⟨"16 Gene Expression", [], []⟩,
  ⟨"17 Biotechnology and Genomics", [], []⟩, ⟨"18 Evolution and the Origin of Species", [], []⟩, ⟨"19 The Evolution of Populations", [], []⟩,
  ⟨"20 Phylogenies and the History of Life", [], []⟩, ⟨"21 Viruses", ["Virus"], []⟩,
  ⟨"22 Prokaryotes: Bacteria and Archaea", ["ProkaryoticCell", "Bacterium"], []⟩, ⟨"23 Protists", ["UnicellularProtist", "MulticellularProtist"], []⟩,
  ⟨"24 Fungi", ["Fungus"], []⟩, ⟨"25 Seedless Plants", ["Fern"], []⟩, ⟨"26 Seed Plants", ["FloweringPlant"], []⟩,
  ⟨"27 Introduction to Animal Diversity", ["Animal"], []⟩, ⟨"28 Invertebrates", ["Invertebrate", "Jellyfish", "Mollusk", "Insect"], []⟩,
  ⟨"29 Vertebrates", ["Vertebrate", "Fish", "Bird"], []⟩, ⟨"30 Plant Form and Physiology", ["Plant"], []⟩,
  ⟨"31 Soil and Plant Nutrition", [], []⟩, ⟨"32 Plant Reproduction", ["Wildflower", "FlowerBud"], []⟩,
  ⟨"33 The Animal Body: Basic Form and Function", ["HumanBody"], []⟩, ⟨"34 Animal Nutrition and the Digestive System", ["Stomach"], []⟩,
  ⟨"35 The Nervous System", ["NervousSystem", "Neuron", "Brain", "SpinalCord"], []⟩, ⟨"36 Sensory Systems", ["Eye", "Ear"], []⟩,
  ⟨"37 The Endocrine System", [], []⟩, ⟨"38 The Musculoskeletal System", ["Muscle", "LegBone", "FlatBone"], []⟩, ⟨"39 The Respiratory System", ["Lung"], []⟩,
  ⟨"40 The Circulatory System", ["Heart", "Artery", "Capillary", "Bloodstream"], []⟩,
  ⟨"41 Osmotic Regulation and Excretion", ["Kidney", "Ureter"], []⟩, ⟨"42 The Immune System", [], []⟩,
  ⟨"43 Animal Reproduction and Development", [], []⟩, ⟨"44 Ecology and the Biosphere", ["Ecosystem"], []⟩,
  ⟨"45 Population and Community Ecology", [], []⟩, ⟨"46 Ecosystems", ["Ecosystem", "CoralReef", "Forest"], []⟩,
  ⟨"47 Conservation Biology and Biodiversity", [], []⟩
]

/-- Earle, Physical Geology 2e (BCcampus, the CC BY local copy): its 22 chapters. -/
def physicalGeology : List Chapter := [
  ⟨"1 Introduction to Geology", ["TopographicalFeature"], []⟩, ⟨"2 Minerals", ["Mineral"], []⟩, ⟨"3 Intrusive Igneous Rocks", ["IgneousRock"], []⟩,
  ⟨"4 Volcanism", ["Volcano"], []⟩, ⟨"5 Weathering and Soil", [], []⟩, ⟨"6 Sediments and Sedimentary Rocks", ["SedimentaryRock"], []⟩,
  ⟨"7 Metamorphism and Metamorphic Rocks", ["MetamorphicRock"], []⟩, ⟨"8 Measuring Geological Time", [], []⟩, ⟨"9 Earth's Interior", [], []⟩,
  ⟨"10 Plate Tectonics", [], []⟩, ⟨"11 Earthquakes", ["Earthquake"], []⟩, ⟨"12 Geological Structures", ["ThrustFault"], []⟩,
  ⟨"13 Streams and Floods", ["River", "Stream"], []⟩, ⟨"14 Groundwater", [], []⟩, ⟨"15 Mass Wasting", ["Landslide"], []⟩,
  ⟨"16 Glaciation", ["Glacier"], []⟩, ⟨"17 Shorelines", ["Beach"], []⟩, ⟨"18 Geology of the Oceans", ["Ocean"], []⟩,
  ⟨"19 Climate Change", [], []⟩, ⟨"20 Geological Resources", ["Mineral"], []⟩, ⟨"21 Geological History of Western Canada", ["Mountain"], []⟩,
  ⟨"22 The Origin of Earth and the Solar System", ["Planet", "PlanetInTheSolarSystem"], []⟩
]

/-- OpenStax Astronomy 2e (the CC BY local copy): its 30 chapters. -/
def astronomy2e : List Chapter := [
  ⟨"1 Science and the Universe: A Brief Tour", ["Galaxy", "Star", "Planet"], []⟩,
  ⟨"2 Observing the Sky: The Birth of Astronomy", ["PieceOfSky"], ["sky.html"]⟩,
  ⟨"3 Orbits and Gravity", [], ["system.html", "orbital-system"]⟩,
  ⟨"4 Earth, Moon, and Sky", ["MoonOfAPlanet", "PieceOfSky"], []⟩,
  ⟨"5 Radiation and Spectra", [], []⟩,
  ⟨"6 Astronomical Instruments", ["Telescope"], []⟩,
  ⟨"7 Other Worlds: An Introduction to the Solar System", ["PlanetInTheSolarSystem"], []⟩,
  ⟨"8 Earth as a Planet", ["Planet"], []⟩,
  ⟨"9 Cratered Worlds", ["MoonOfAPlanet"], ["moon.html?world=t1"]⟩,
  ⟨"10 Earthlike Planets: Venus and Mars", ["TerrestrialPlanet"], []⟩,
  ⟨"11 The Giant Planets", [], ["planet.html?world=t3"]⟩,
  ⟨"12 Rings, Moons, and Pluto", ["MoonOfAPlanet", "DwarfPlanet"], []⟩,
  ⟨"13 Comets and Asteroids: Debris of the Solar System", ["Comet", "Asteroid"], []⟩,
  ⟨"14 Cosmic Samples and the Origin of the Solar System", ["Meteorite"], []⟩,
  ⟨"15 The Sun: A Garden-Variety Star", ["Star"], []⟩,
  ⟨"16 The Sun: A Nuclear Powerhouse", ["AtomicNucleus"], []⟩,
  ⟨"17 Analyzing Starlight", [], []⟩,
  ⟨"18 The Stars: A Celestial Census", ["Star"], []⟩,
  ⟨"19 Celestial Distances", [], []⟩,
  ⟨"20 Between the Stars: Gas and Dust in Space", ["Nebula"], []⟩,
  ⟨"21 The Birth of Stars and the Discovery of Planets outside the Solar System", ["Nebula", "StarCluster"], []⟩,
  ⟨"22 Stars from Adolescence to Old Age", ["Star"], []⟩,
  ⟨"23 The Death of Stars", ["NeutronStar"], []⟩,
  ⟨"24 Black Holes and Curved Spacetime", ["BlackHole"], ["wormhole.html"]⟩,
  ⟨"25 The Milky Way Galaxy", ["Galaxy"], []⟩,
  ⟨"26 Galaxies", ["Galaxy"], []⟩,
  ⟨"27 Active Galaxies, Quasars, and Supermassive Black Holes", ["BlackHole"], []⟩,
  ⟨"28 The Evolution and Distribution of Galaxies", ["Galaxy"], ["cosmic-filaments"]⟩,
  ⟨"29 The Big Bang", [], ["observable-universe", "cosmic-web"]⟩,
  ⟨"30 Life in the Universe", [], []⟩
]

/-- OpenStax Psychology 2e (the CC BY local copy): its 16 chapters. -/
def psychology2e : List Chapter := [
  ⟨"1 Introduction to Psychology", [], []⟩,
  ⟨"2 Psychological Research", [], []⟩,
  ⟨"3 Biopsychology", ["Brain", "Neuron"], []⟩,
  ⟨"4 States of Consciousness", [], ["thought"]⟩,
  ⟨"5 Sensation and Perception", ["Eye", "Ear"], []⟩,
  ⟨"6 Learning", [], []⟩,
  ⟨"7 Thinking and Intelligence", [], ["thought"]⟩,
  ⟨"8 Memory", [], ["brain/palace", "network"]⟩,
  ⟨"9 Lifespan Development", [], []⟩,
  ⟨"10 Emotion and Motivation", [], ["limbic", "bodymap.html"]⟩,
  ⟨"11 Personality", [], []⟩,
  ⟨"12 Social Psychology", ["SmallGroupOfPeople"], ["dyad"]⟩,
  ⟨"13 Industrial-Organizational Psychology", [], []⟩,
  ⟨"14 Stress, Lifestyle, and Health", [], []⟩,
  ⟨"15 Psychological Disorders", [], ["score"]⟩,
  ⟨"16 Therapy and Treatment", [], ["score"]⟩
]

/-- OpenStax Introduction to Philosophy (the CC BY local copy): its 12 chapters; none about a located thing, none shown yet (the crossroads, ISS-151, would be the first). -/
def philosophy : List Chapter := [
  ⟨"1 Introduction to Philosophy", [], []⟩,
  ⟨"2 Critical Thinking, Research, Reading, and Writing", [], []⟩,
  ⟨"3 The Early History of Philosophy around the World", [], []⟩,
  ⟨"4 The Emergence of Classical Philosophy", [], []⟩,
  ⟨"5 Logic and Reasoning", [], []⟩,
  ⟨"6 Metaphysics", [], []⟩,
  ⟨"7 Epistemology", [], []⟩,
  ⟨"8 Value Theory", [], []⟩,
  ⟨"9 Normative Moral Theory", [], []⟩,
  ⟨"10 Applied Ethics", [], []⟩,
  ⟨"11 Political Philosophy", [], []⟩,
  ⟨"12 Contemporary Philosophies and Social Theories", [], []⟩
]

/-- Music visualisation (the author, 3 Dec: "Kandinsky etc ... it's another area"): no open textbook, so its grain is the
chats' own ideas, as H-AL listed them (Me/notebooklm/hal-answers/hal-music-reality-2026-12-03.md, checked against the
code); a chapter is covered by a scene that shows it. The filters (KANDINSKY, NEON ...) change how every view looks and
show nothing of their own: they cover no chapter. -/
def musicVisualisation : List Chapter := [
  ⟨"Kandinsky: colour and form as sound (Point and Line to Plane)", [], []⟩,
  ⟨"Klee: polyphony painted", [], []⟩,
  ⟨"Colour organs: light played as music", [], []⟩,
  ⟨"MilkDrop and projectM: the music's own visualiser", [], []⟩,
  ⟨"Cymatics: sound made visible in sand", [], ["cymatics.html"]⟩,
  ⟨"The score as a film: the emotions over time", [], ["score"]⟩,
  ⟨"The guitar: the instrument seen as it sounds", ["Guitar"], []⟩,
  ⟨"Live visuals: the field moving to the beat", [], ["score"]⟩,
  ⟨"The nightclub: the rooms the music lights", [], ["score", "cymatics.html", "wormhole.html", "brain/cave"]⟩
]

def openstax (t : String) : Option Authority := some ⟨s!"OpenStax, {t}", "CC BY 4.0 (the local copy)"⟩

/-- An open book not on this machine yet: the licence to be read on the copy fetched (OpenStax now lists some new
editions as CC BY-NC-SA). -/
def toFetch (t : String) : Option Authority := some ⟨t, "not on this machine: read the licence of the copy fetched"⟩

def areas : List Area := [
  ⟨"book-gateway", ["SpatialThing-Localized"], none, []⟩,
  ⟨"book-physics", ["AstronomicalObject", "Atom", "AtomicNucleus", "Electron"], openstax "College Physics; Astronomy 2e", astronomy2e⟩,
  ⟨"book-neuroscience", ["NervousSystem", "Neuron", "Brain"], openstax "Psychology 2e; Biology 2e (ch. 35-36)", psychology2e⟩,
  ⟨"book-philosophy", [], openstax "Introduction to Philosophy", philosophy⟩,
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
  ⟨"life", ["BiologicalLivingObject"], openstax "Biology 2e", biology2e⟩,
  ⟨"music-visualisation", [], some ⟨"the chats' ideas (H-AL's list, 3 Dec)", "the author's own"⟩, musicVisualisation⟩
]

end AnyMap
