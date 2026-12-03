/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import AnyMap.Scenes

/-!
# The Any map: the simulator's ingredients (ISS-155)

The author, 3 Dec: "we model planets, and mountain terrain; in my movie there are cliffs and rivers
(abstract); what about under water, a coral reef? an ice cave? ... be nice to have an abstract physical
simulator, which is what I seem to be building". Not a scene at a time: a few ingredients, each an
OpenCyc class, put together. A material (rock, water, ice, tissue ...), a shape (a tube, a cave, a
surface, a volume), a flow (none, laminar, turbulent, currents), a light (the sun, a lamp, a glow from
within). A recipe is ingredients and the classes it would show; `built` names the scene that already
does it. `lake exe anymap` checks every name against NextKB and counts what each recipe not yet built
would open: the next scene chosen by the map.
-/

namespace AnyMap

/-- The four parts of a recipe. -/
inductive Part where
  | material | shape | flow | light
  deriving Repr, BEq, DecidableEq

def Part.name : Part → String
  | .material => "material" | .shape => "shape" | .flow => "flow" | .light => "light"

/-- An ingredient: its name in the machine, its part, and the OpenCyc class it stands for (empty when
Cyc has none: the programme's own; NextKB has no class for ice, sand, turbulence or currents, 3 Dec). -/
structure Ingredient where
  id : String
  part : Part
  cls : String
  deriving Repr

open Part in
def ingredients : List Ingredient := [
  ⟨"rock", material, "StoneStuff"⟩, ⟨"water", material, "Water"⟩, ⟨"ice", material, ""⟩,
  ⟨"air", material, "Air"⟩, ⟨"plasma", material, "Plasma-StateOfMatter"⟩,
  ⟨"tissue", material, "BiologicalTissue"⟩, ⟨"blood", material, "Blood"⟩, ⟨"mud", material, "Mud"⟩,
  ⟨"mineral", material, "Mineral"⟩, ⟨"sand", material, ""⟩, ⟨"wood", material, "Wood"⟩,
  ⟨"tube", shape, "Tube"⟩, ⟨"cave", shape, "Cave"⟩, ⟨"surface", shape, "Surface"⟩,
  ⟨"tunnel", shape, "Tunnel"⟩, ⟨"valley", shape, "Valley"⟩, ⟨"volume", shape, ""⟩,
  ⟨"still", flow, ""⟩, ⟨"laminar", flow, "FluidFlowEvent"⟩, ⟨"turbulent", flow, ""⟩,
  ⟨"currents", flow, ""⟩, ⟨"wind", flow, "WindProcess"⟩,
  ⟨"sun", light, "Sunlight"⟩, ⟨"moon", light, "Moonlight"⟩, ⟨"lamp", light, ""⟩,
  ⟨"glow", light, "Fluorescence"⟩, ⟨"refracted", light, ""⟩
]

/-- A recipe: its ingredients, the classes it would show, and the scene that already does it. -/
structure Recipe where
  id : String
  parts : List String
  shows : List String
  built : Option String := none
  deriving Repr

def recipes : List Recipe := [
  -- built: the scenes the machine has, said as recipes
  ⟨"bloodstream", ["tissue", "blood", "tube", "laminar", "lamp"], ["Bloodstream", "Artery", "Capillary", "RedBloodCell"], some "voyage.html"⟩,
  ⟨"ventricles", ["tissue", "water", "cave", "still", "glow"], ["LateralVentricle", "ThirdVentricle", "FourthVentricle"], some "brain/cave"⟩,
  ⟨"mountains", ["rock", "ice", "surface", "valley", "wind", "sun"], ["Mountain", "Cliff", "Glacier", "Valley", "Lake"], some "terrain.html"⟩,
  ⟨"river", ["water", "surface", "laminar", "sun"], ["River", "Stream"], some "score"⟩,
  ⟨"planet", ["rock", "volume", "still", "sun"], ["Planet", "MoonOfAPlanet", "Asteroid", "Comet"], some "planet.html?world=t2"⟩,
  -- not built: the author's (3 Dec) and the map's (what next)
  ⟨"coral-reef", ["water", "mineral", "surface", "currents", "sun", "glow"], ["CoralReef", "Reef", "Cnidaria", "Fish", "Seaweed", "Algae", "Mollusk", "Jellyfish"], none⟩,
  ⟨"ice-cave", ["ice", "cave", "still", "refracted"], ["Cave", "Glacier", "Crevasse"], none⟩,
  ⟨"deep-ocean", ["water", "volume", "currents", "glow"], ["Ocean", "Sea", "Fish", "Jellyfish"], none⟩,
  ⟨"forest", ["wood", "volume", "wind", "sun"], ["Forest", "Fungus", "Insect", "Spider", "Butterfly"], none⟩,
  ⟨"desert", ["sand", "surface", "wind", "sun"], ["Desert", "Dune"], none⟩,
  ⟨"volcano", ["rock", "plasma", "surface", "turbulent", "glow"], ["Volcano"], none⟩,
  ⟨"crystal-cave", ["mineral", "cave", "still", "lamp"], ["Cave", "Mineral"], none⟩
]

end AnyMap
