/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Generators

/-!
# `lake exe generators OUTDIR`: the generators' table for the app (ISS-159)

Writes `generators.json`: each generator, its presets and their floors and scales, and the BRANCHING generator's
parameters as the kernel checked them (Generators.lean); a preset on the page only says `outside: false`. The app
reads it (branches.js and the cockpit).
-/

open Generators

def jstr (s : String) : String :=
  "\"" ++ (s.replace "\\" "\\\\" |>.replace "\"" "\\\"") ++ "\""

def jarr (xs : List String) : String := "[" ++ ", ".intercalate xs ++ "]"

def presetJson (p : Preset) : String :=
  "{" ++ s!"\"name\": {jstr p.name}, \"floor\": {jstr p.floor}, \"exp\": {((floorExp p.floor).getD 0)}, \"shows\": {jstr p.shows}, \"outside\": {!pageOnly.contains p.name}" ++ "}"

def genJson (g : Generator) : String :=
  "{" ++ s!"\"id\": {jstr g.id}, \"file\": {jstr g.file}, \"what\": {jstr g.what}, \"span\": {span g}, \"presets\": {jarr (g.presets.map presetJson)}" ++ "}"

def main (args : List String) : IO UInt32 := do
  let out : System.FilePath := args.headD "../bld/sherlock"
  IO.FS.createDirAll out
  let json := "{\n" ++
    s!"  \"source\": \"sherlock/Generators.lean (lake exe generators); checks: presets_on_floors, zoomable, wide_but_branching, human_in_turn, one_world_elsewhere, df_in_neuron_range, fisher_within_rounding, rall_three_halves, murray_symmetric\",\n" ++
    s!"  \"generators\": {jarr (generators.map genJson)},\n" ++
    s!"  \"branching\": \{\"tau\": {segmentTau.toFloat / 100}, \"gammaNu\": {gammaNu.toFloat / 100}, \"eta\": {eta.toFloat / 100}, \"df\": {targetDf.toFloat / 100}, \"childRadius\": {childRadius.toFloat / 1000}, \"source\": \"Ansell and Kovacs, Communications Physics 7, 184 (2024), doi:10.1038/s42005-024-01665-y; Rall 1959\"}\n" ++
    "}\n"
  IO.FS.writeFile (out / "generators.json") json
  IO.println s!"wrote {out / "generators.json"}: {generators.length} generators, {(generators.map (·.presets.length)).foldl (· + ·) 0} presets"
  return 0
