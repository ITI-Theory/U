/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import UsmModel

/-!
# `lake exe usm OUTDIR`: the USM's model for the app (ISS-160)

Writes `usm.json`: the levels (code, sector, scale, view, name, places), the places (code, name, level, world, views), the
doors, the vessel's rooms, the journeys, the coverage against the target, and what the rules found (UsmModel.lean).
The app reads it (the rebuild's stage B): never a hand-kept list of what exists.
-/

open UsmModelData UsmModel

def jstr (s : String) : String :=
  "\"" ++ (s.replace "\\" "\\\\" |>.replace "\"" "\\\"") ++ "\""

def jarr (xs : List String) : String := "[" ++ ", ".intercalate xs ++ "]"

def jviews (vs : List (String × String)) : String := jarr (vs.map fun (k, v) => jarr [jstr k, jstr v])

def levelJson (l : Level) : String :=
  "{" ++ s!"\"id\": {jstr l.id}, \"code\": {jstr l.code}, \"sector\": {jstr l.sector}, \"lo\": {l.lo}, \"hi\": {l.hi}, \"view\": {l.view}, \"name\": {jstr l.name}, \"places\": {count l.id}" ++ "}"

def placeJson (p : Place) : String :=
  "{" ++ s!"\"code\": {jstr p.code}, \"name\": {jstr p.name}, \"level\": {jstr p.level}, \"world\": {jstr p.world}, \"views\": {jviews p.views}, \"addresses\": {jarr (p.addresses.map jstr)}" ++ "}"

def main (args : List String) : IO UInt32 := do
  let out : System.FilePath := args.headD "../bld/sherlock"
  IO.FS.createDirAll out
  let json := "{\n" ++
    s!"  \"source\": \"registry/usm.yaml, registry/levels, registry/models; sherlock/UsmModel.lean (lake exe usm)\",\n" ++
    s!"  \"target\": {target},\n" ++
    s!"  \"levels\": {jarr (levels.map levelJson)},\n" ++
    s!"  \"places\": {jarr (places.map placeJson)},\n" ++
    s!"  \"later\": {jarr (later.map placeJson)},\n" ++
    s!"  \"doors\": {jarr (doors.map fun (a, b) => jarr [jstr a, jstr b])},\n" ++
    s!"  \"rooms\": {jarr (rooms.map fun (i, n, s, o, vs) => "{" ++ s!"\"id\": {jstr i}, \"name\": {jstr n}, \"say\": {jstr s}, \"opens\": {jstr o}, \"views\": {jviews vs}" ++ "}")},\n" ++
    s!"  \"journeys\": {jarr (journeys.map fun (i, n, st) => "{" ++ s!"\"id\": {jstr i}, \"name\": {jstr n}, \"stops\": {jarr (st.map jstr)}" ++ "}")},\n" ++
    s!"  \"findings\": \{\"noView\": {jarr (noView.map jstr)}, \"journeyFaults\": {jarr (journeyFaults.map fun (j, f) => jarr [jstr j, jstr f])}}\n" ++
    "}\n"
  IO.FS.writeFile (out / "usm.json") json
  IO.println s!"wrote {out / "usm.json"}: {levels.length} levels, {places.length} places, {rooms.length} rooms, {journeys.length} journeys"
  return 0
