/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import AnyMap.Basic

/-!
# The Any map: what the Soma Machine shows, in Cyc's classes (ISS-155)

Written by hand, like an affidavit: every floor of the elevator (registry/levels), every place and room
of THE MAP and every page (apps/.../pages.js), with the OpenCyc classes it shows (NextKB names).
`lake exe anymap` checks every name against NextKB and says which it does not know, with the nearest it
does. `extra` names what a scene shows that Cyc has no class for: the programme's own (a memory palace,
an energy landscape) or a gap in Cyc (the cosmic web); counted apart, never as covered.
-/

namespace AnyMap

open Kind

def scenes : List Scene := [
  -- the floors of the elevator (registry/levels)
  ⟨"quantum-foam", floor, [], ["QuantumFoam"]⟩,
  ⟨"string-boundary", floor, [], ["PlanckScale"]⟩,
  ⟨"nuclear", floor, ["AtomicNucleus"], []⟩,
  ⟨"atomic", floor, ["Atom"], []⟩,
  ⟨"molecular", floor, ["Molecule"], []⟩,
  ⟨"cellular-synaptic", floor, ["Cell", "Synapse"], []⟩,
  ⟨"local-circuit", floor, ["NeuralNetwork"], []⟩,
  ⟨"whole-brain-cemi", floor, ["Brain"], []⟩,
  ⟨"human-vertebrate", floor, ["HumanBody"], []⟩,
  ⟨"bird", floor, ["Bird"], []⟩,
  ⟨"flock", floor, ["Bird"], ["Flock"]⟩,
  ⟨"animal-swarm", floor, [], ["Swarm"]⟩,
  ⟨"colony-roost", floor, ["AlbatrossColony"], ["AnimalColony"]⟩,
  ⟨"dyad", floor, [], ["Dyad"]⟩,
  ⟨"human-group", floor, ["SmallGroupOfPeople", "CrowdOfPeople"], []⟩,
  ⟨"society-city", floor, ["City"], []⟩,
  ⟨"regional-institutional", floor, ["GeopoliticalEntity"], []⟩,
  ⟨"geological", floor, ["TopographicalFeature"], []⟩,
  ⟨"planetary", floor, ["Planet"], []⟩,
  ⟨"civilisational-solar", floor, [], ["CivilisationalScale"]⟩,
  ⟨"orbital-system", floor, ["PlanetInTheSolarSystem"], ["PlanetarySystem"]⟩,
  ⟨"species-stellar", floor, [], ["SpeciesScale"]⟩,
  ⟨"stellar", floor, ["Star"], []⟩,
  ⟨"compact-object", floor, ["NeutronStar", "BlackHole"], []⟩,
  ⟨"stellar-cluster", floor, ["StarCluster"], []⟩,
  ⟨"galactic-disc", floor, ["Galaxy"], []⟩,
  ⟨"galactic-halo", floor, [], ["GalacticHalo"]⟩,
  ⟨"galaxy-cluster", floor, ["Galaxy"], ["GalaxyCluster"]⟩,
  ⟨"cosmic-filaments", floor, [], ["CosmicFilament"]⟩,
  ⟨"cosmic-web", floor, [], ["CosmicWeb"]⟩,
  ⟨"observable-universe", floor, [], ["Universe"]⟩,
  -- the places and their rooms (THE MAP)
  ⟨"human", place, ["HumanBody"], []⟩,
  ⟨"body", place, ["Heart", "HumanBody"], []⟩,
  ⟨"body/hall", place, ["Heart"], []⟩,
  ⟨"wayin", place, ["Artery", "Aorta"], []⟩,
  ⟨"tunnel", place, ["SpinalCord"], []⟩,
  ⟨"ureter", place, ["Ureter", "KidneyStone"], []⟩,
  ⟨"brain", place, ["Brain", "Amygdala", "Hippocampus", "Thalamus"], []⟩,
  ⟨"brain/hall", place, ["LateralVentricle"], []⟩,
  ⟨"brain/palace", place, [], ["MemoryPalace"]⟩,
  ⟨"brain/cave", place, ["LateralVentricle", "ThirdVentricle", "FourthVentricle"], []⟩,
  ⟨"limbic", place, ["LimbicSystem", "Amygdala", "Hippocampus"], []⟩,
  ⟨"neuron", place, ["Neuron", "Axon"], []⟩,
  ⟨"neuron/hall", place, ["Neuron"], []⟩,
  ⟨"network", place, ["NeuralNetwork"], []⟩,
  ⟨"thought", place, [], ["Thought"]⟩,
  ⟨"landscape", place, [], ["EnergyLandscape"]⟩,
  ⟨"landscape/golf", place, ["GolfCourse"], []⟩,
  ⟨"dyad", place, [], ["Dyad"]⟩,
  ⟨"worlds", place, [], ["ScaleLadder"]⟩,
  ⟨"flight", place, [], ["Mandelbulb"]⟩,
  ⟨"score", place, ["River", "Cave"], []⟩,
  -- the pages (THE MAP)
  ⟨"bodymap.html", page, ["HumanBody"], []⟩,
  ⟨"voyage.html", page, ["Bloodstream", "Artery", "Capillary", "RedBloodCell"], []⟩,
  ⟨"aura.html", page, [], ["Aura"]⟩,
  ⟨"changing.html", page, [], ["ChangingRoom"]⟩,
  ⟨"cymatics.html", page, ["Membrane"], []⟩,
  ⟨"terrain.html", page, ["Mountain", "Cliff", "Glacier", "Valley", "Lake", "ThrustFault"], []⟩,
  ⟨"sky.html", page, ["CloudInSky", "PieceOfSky", "Star"], []⟩,
  ⟨"moon.html?world=t1", page, ["MoonOfAPlanet"], []⟩,
  ⟨"planet.html?world=t2", page, ["Planet"], []⟩,
  ⟨"planet.html?world=t3", page, ["Planet"], ["GasGiant"]⟩,
  ⟨"small.html?world=t4", page, ["Asteroid"], []⟩,
  ⟨"small.html?world=t5", page, ["Comet"], []⟩,
  ⟨"system.html", page, ["Planet", "MoonOfAPlanet"], ["PlanetarySystem"]⟩,
  ⟨"deep.html", page, ["Galaxy", "Nebula", "StarCluster", "BlackHole"], []⟩,
  ⟨"wormhole.html", page, [], ["Wormhole"]⟩,
  ⟨"ship.html", page, ["Submarine"], []⟩,
  -- the simulator (sim.html): the classes its actors draw, the recipes not built as scenes of their own
  ⟨"sim.html", page, ["CoralReef", "Reef", "Cnidaria", "Fish", "Seaweed", "Algae", "Mollusk", "Jellyfish", "Ocean", "Sea",
    "Cave", "Glacier", "Crevasse", "Mineral", "Forest", "Fungus", "Insect", "Spider", "Butterfly", "Desert", "Dune", "Volcano"], []⟩
]

end AnyMap
