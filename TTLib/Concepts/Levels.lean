/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Concepts.Scale
import TTLib.Concepts.Profiles

/-!
# The levels in the dial's order (TTLib concepts)

The universal model's order (registry/models/universal-21.yaml): level `σ` is the `σ`-th id. Each id has its profile
(`TTLib.Profiles`), so its name and code come from there, never typed. The documents cite a level's position as
`{{Level whole-brain-cemi}}` (6) and its name as `{{Level whole-brain-cemi | form=name}}`, and the whole map as
`{{Levels}}` (each level's extent, below), from
`TTLib/data/levels.json` (written by `TTLib/Tools/DataExport.lean`). Found when this was written (10 Dec): P20's scale
table typed six of its ten positions one or more off.
-/

namespace TTLib.Levels

/-- The ids in the dial's order: index `σ` is level `σ`. -/
def order : List String :=
  ["quantum-foam", "string-boundary", "nuclear", "atomic", "molecular", "cellular-synaptic", "whole-brain-cemi",
   "human-vertebrate", "animal-swarm", "society-city", "geological", "planetary", "orbital-system", "stellar",
   "compact-object", "galactic-disc", "galactic-halo", "galaxy-cluster", "cosmic-filaments", "observable-universe",
   "cosmic-web"]

/-- One id for each of the dial's levels. -/
theorem order_length : order.length = Fintype.card Level := by simp [order]

theorem order_nodup : order.Nodup := by decide

/-- Every level in the order has its profile (its name and code). -/
theorem order_profiled : order.all (fun id => (Profiles.all.find? (·.id == id)).isSome) = true := by decide

/-- A level's position on the dial. -/
def coordinate (id : String) : Option Nat := order.idxOf? id

#guard coordinate "whole-brain-cemi" == some 6
#guard coordinate "galactic-halo" == some 16

/-- A level's extent: its length (a power of ten in metres, or a range of them), its response time (a power of ten in
seconds), its substrate, and what the response time is the time of. -/
structure Extent where
  lengthLo : ℤ
  lengthHi : ℤ
  response : ℤ
  substrate : String
  basis : String
  deriving Repr

/-- Each level's extent, in the dial's order. Translated once from registry/levels (11 Dec); TTLib holds them now, and
`make ttlib-check` holds the registry's files to them (`TTLib/Tools/LevelsCheck.lean`). -/
def extents : List (String × Extent) := [
  ("quantum-foam", ⟨-35, -35, -44, "pre-geometric quantum fluctuations",
    "Planck time"⟩),
  ("string-boundary", ⟨-32, -32, -41, "worldsheet and compactification boundary",
    "light-crossing time of the string scale"⟩),
  ("nuclear", ⟨-15, -15, -23, "quark, gluon, and hadron system",
    "strong-interaction time scale"⟩),
  ("atomic", ⟨-10, -10, -16, "electron cloud and atomic orbital",
    "electron orbital period (attoseconds)"⟩),
  ("molecular", ⟨-9, -9, -13, "chemical bond and molecular conformation",
    "bond vibration period (tens of femtoseconds)"⟩),
  ("cellular-synaptic", ⟨-6, -6, -3, "membrane, ion channel, and synapse",
    "action potential and synaptic transmission"⟩),
  ("whole-brain-cemi", ⟨-1, -1, -1, "whole-brain neural and electromagnetic field",
    "large-scale cortical integration (hundreds of milliseconds)"⟩),
  ("human-vertebrate", ⟨0, 0, 1, "biotensegrity body, nervous system, and cortex",
    "bodily affective response (seconds to minutes)"⟩),
  ("animal-swarm", ⟨0, 2, 0, "agents, animal flock, or active-matter swarm",
    "turning wave crossing a flock or school"⟩),
  ("society-city", ⟨3, 3, 6, "urban infrastructure and social network",
    "spread of behaviour through a city (weeks)"⟩),
  ("geological", ⟨5, 5, 13, "tectonic plates and fault systems",
    "tectonic deformation (around a million years)"⟩),
  ("planetary", ⟨6, 6, 3, "planetary interior, atmosphere, and magnetic system",
    "Earth free-oscillation period (0S2, about 54 minutes)"⟩),
  ("orbital-system", ⟨9, 9, 7, "orbital-system graph",
    "orbital period (one year)"⟩),
  ("stellar", ⟨11, 11, 2, "stellar field",
    "solar p-mode oscillation (about five minutes)"⟩),
  ("compact-object", ⟨3, 10, -3, "compact object boundary",
    "neutron-star spin or black-hole ringdown (milliseconds)"⟩),
  ("galactic-disc", ⟨20, 20, 16, "galaxy, gas, stars, and halo",
    "galactic rotation period (about 230 million years)"⟩),
  ("galactic-halo", ⟨22, 22, 17, "galactic halo mass distribution",
    "halo dynamical time (billions of years)"⟩),
  ("galaxy-cluster", ⟨23, 23, 17, "galaxy cluster",
    "cluster crossing time (around a billion years)"⟩),
  ("cosmic-filaments", ⟨24, 24, 17, "cosmic filaments",
    "structure growth time (billions of years)"⟩),
  ("observable-universe", ⟨26, 26, 17, "cosmic web, clusters, voids, and metric",
    "Hubble time (1/H0, about 14.5 billion years)"⟩),
  ("cosmic-web", ⟨26, 26, 17, "full cosmological boundary",
    "Hubble time"⟩)
]

/-- The extents follow the order, one for each level. -/
theorem extents_order : extents.map (·.1) = order := by decide

/-- Every length range runs upward. -/
theorem extents_ranges : extents.all (fun (_, e) => decide (e.lengthLo ≤ e.lengthHi)) = true := by decide

/-- A level's extent. -/
def extent (id : String) : Option Extent := (extents.find? (·.1 == id)).map (·.2)

/-- The span's ends are the first and the last level's lengths (`TTLib.span_decades`, 61 decades). -/
theorem foam_length : (extent "quantum-foam").map (·.lengthLo) = some foamExponent := by decide

theorem cosmicWeb_length : (extent "cosmic-web").map (·.lengthHi) = some cosmicWebExponent := by decide

open Lean in
/-- What `levels.json` holds for each level: its id, position, code and name, and its extent (lengths and response
time as powers of ten, in metres and seconds). -/
def toJson : Json :=
  Json.arr (order.zipIdx.map fun (id, σ) =>
    let p := Profiles.all.find? (·.id == id)
    let e := extent id
    let int := fun (f : Extent → ℤ) => (e.map fun x => Json.num (JsonNumber.fromInt (f x))).getD Json.null
    let str := fun (f : Extent → String) => Json.str ((e.map f).getD "")
    Json.mkObj [("id", Json.str id), ("coordinate", Json.num σ), ("code", Json.str ((p.map (·.code)).getD "")),
      ("name", Json.str ((p.map (·.name)).getD "")), ("length_lo", int (·.lengthLo)), ("length_hi", int (·.lengthHi)),
      ("response", int (·.response)), ("substrate", str (·.substrate)), ("basis", str (·.basis))]).toArray

end TTLib.Levels
