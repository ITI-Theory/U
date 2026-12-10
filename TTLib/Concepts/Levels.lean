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
`{{Level whole-brain-cemi}}` (6) and its name as `{{Level whole-brain-cemi | form=name}}`, from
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

open Lean in
/-- What `levels.json` holds for each level: its id, position, code and name. -/
def toJson : Json :=
  Json.arr (order.zipIdx.map fun (id, σ) =>
    let p := Profiles.all.find? (·.id == id)
    Json.mkObj [("id", Json.str id), ("coordinate", Json.num σ), ("code", Json.str ((p.map (·.code)).getD "")),
      ("name", Json.str ((p.map (·.name)).getD ""))]).toArray

end TTLib.Levels
