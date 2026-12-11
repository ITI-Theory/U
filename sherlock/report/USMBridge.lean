/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Concepts

/-!
# The bridge: what the Soma Machine shows, checked against the model (ISS-168)

The author, 11 Dec: "USM is an extension of the Lean model ... the app can 'ask' Lean ... compile time only". Lean's
facts reach the app as JSON (TTLib/data, the claims, the help); this is the way back. `npm run bridge` opens the app as
a reader would and writes down what it shows (bld/usm/app.json); this report decides, against TTLib:

- **The elevator** (each USF MODEL's floors, bottom to top): every floor is a level TTLib knows (`Levels.atlas`); the
  dial's levels keep the dial's order; the universal model's elevator is the dial itself (`Levels.order`), and the
  Atlas's shows all the Atlas's levels. Length is not the rule: the dial puts the compact object (about 10⁴ m) after
  the stellar level (10⁹ m). Where a level off the dial sits below a larger one, that is a finding: TTLib has no order
  for the Atlas's 31 yet (registry/models/atlas-31.yaml has it).
- **The panels**: each has its help entry (registry/help.yaml), and each control its "?" boxes can be explained.

A failure stops the run (the app and the model disagree); a finding is printed for the next step. `make -C sherlock
usm-bridge`, from U's root `lake env lean sherlock/report/USMBridge.lean`.
-/

open Lean TTLib

namespace USMBridge

/-- A level's shortest length (a power of ten in metres), on the dial or among the Atlas's ten more. -/
def lengthLo (id : String) : Option Int :=
  match Levels.extent id with
  | some e => some e.lengthLo
  | none => (Levels.atlasOnly.find? (·.id == id)).map (·.extent.lengthLo)

/-- The adjacent pairs of floors, one of them off the dial, that go down in length (the dial's own order is checked
    by `dialOrdered`). -/
def inversions (floors : List String) : List (String × String) :=
  (floors.zip floors.tail).filter fun (a, b) =>
    (!Levels.order.contains a || !Levels.order.contains b) &&
    match lengthLo a, lengthLo b with
    | some x, some y => y < x
    | _, _ => false

/-- The dial's levels among the floors, in the order shown: they must be the dial's order. -/
def dialOrdered (floors : List String) : Bool :=
  let cs := floors.filterMap Levels.coordinate
  (cs.zip cs.tail).all fun (a, b) => a < b

structure Elevator where
  model : String
  label : String
  floors : List String
  deriving FromJson

structure Panel where
  id : String
  title : String
  entry : Bool
  boxes : Nat
  missing : List String
  docs : Nat
  deriving FromJson

structure App where
  elevator : List Elevator
  panels : List Panel
  deriving FromJson

/-- The judgement: failures (the app and the model disagree) and findings (what to do next). -/
def judge (app : App) : List String × List String := Id.run do
  let mut fails : List String := []
  let mut finds : List String := []
  for e in app.elevator do
    let unknown := e.floors.filter (!Levels.atlas.contains ·)
    unless unknown.isEmpty do
      fails := fails ++ [s!"elevator {e.model}: floors TTLib does not know: {unknown}"]
    unless dialOrdered e.floors do
      fails := fails ++ [s!"elevator {e.model}: the dial's levels out of the dial's order"]
    for (a, b) in inversions e.floors do
      finds := finds ++ [s!"elevator {e.model}: {b} shown above {a}, but it is smaller (off the dial: no TTLib order)"]
    if e.model == "universal-21" && e.floors != Levels.order then
      fails := fails ++ [s!"elevator universal-21: shows {e.floors.length} floors, not the dial's {Levels.order.length} in order"]
    if e.model == "atlas-31" then
      let absent := Levels.atlas.filter (!e.floors.contains ·)
      unless absent.isEmpty do
        finds := finds ++ [s!"elevator atlas-31: {e.floors.length} of the Atlas's {Levels.atlas.length} levels; not shown: {absent}"]
  for p in app.panels do
    unless p.entry do fails := fails ++ [s!"panel {p.id}: no entry in registry/help.yaml"]
    unless p.missing.isEmpty do
      fails := fails ++ [s!"panel {p.id}: {p.missing.length} of {p.boxes} controls the ? cannot explain: {p.missing}"]
    if p.boxes == 0 then finds := finds ++ [s!"panel {p.id}: no control showing when the bridge looked"]
  return (fails, finds)

end USMBridge

open USMBridge in
#eval show IO Unit from do
  let path : System.FilePath := "bld/usm/app.json"
  unless ← path.pathExists do
    throw <| IO.userError "bld/usm/app.json is missing: run `npm run bridge` in apps/instrument/visuals/soma-field-operator"
  let app ← IO.ofExcept ((Json.parse (← IO.FS.readFile path)).bind fromJson? : Except String App)
  let (fails, finds) := judge app
  for f in finds do IO.println s!"finding: {f}"
  let floors := app.elevator.map fun e => s!"{e.model} {e.floors.length}"
  IO.println s!"usm-bridge: {app.elevator.length} elevators ({", ".intercalate floors}), {app.panels.length} panels, {(app.panels.filter (·.entry)).length} with help; {fails.length} failures, {finds.length} findings"
  unless fails.isEmpty do
    throw <| IO.userError ("\n".intercalate fails)
