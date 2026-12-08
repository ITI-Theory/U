/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import AudioModel

/-!
# `lake exe audio OUTDIR`: the audio model for the app (ISS-164)

Writes `audio.json`: the tabs, the voices, the styles, and every leg of every USM journey with the direction it plays
to (and where that comes from: the leg, its movement, the journey, or none), its text, its tabs and its state, as
AudioModel.lean decides them. The Music Studio lists the legs from it and THE LEG (the EFB) shows a leg's line.
-/

open AudioModelData AudioModel

def jstr (s : String) : String :=
  "\"" ++ (s.replace "\\" "\\\\" |>.replace "\"" "\\\"") ++ "\""

def jarr (xs : List String) : String := "[" ++ ", ".intercalate xs ++ "]"

def tabJson (t : Tab) : String :=
  "{" ++ s!"\"n\": {t.n}, \"voice\": {jstr t.voice}, \"gate\": {jstr t.gate}, \"versions\": {t.versions}, \"picked\": {t.picked}" ++ "}"

def legJson (j a b : String) : String :=
  let l := legs.find? fun l => l.journey == j && l.src == a && l.dst == b
  "{" ++ s!"\"journey\": {jstr j}, \"from\": {jstr a}, \"to\": {jstr b}, \"movement\": {jstr (movementOf j a b)}, " ++
    s!"\"direction\": {jarr ((direction j a b).map jstr)}, \"directionFrom\": {jstr (directionFrom j a b)}, " ++
    s!"\"text\": {jstr ((l.map (·.text)).getD "")}, \"tabs\": {jarr (((l.map (·.tabs)).getD []).map tabJson)}, " ++
    s!"\"state\": {jstr (state j a b)}" ++ "}"

def main (args : List String) : IO UInt32 := do
  let out : System.FilePath := args.headD "../bld/sherlock"
  IO.FS.createDirAll out
  let json := "{\n" ++
    s!"  \"source\": \"registry/audio.yaml on registry/usm.yaml's journeys; sherlock/AudioModel.lean (lake exe audio)\",\n" ++
    s!"  \"voices\": {jarr (voices.map jstr)},\n" ++
    s!"  \"versions\": {maxVersions},\n" ++
    s!"  \"tabs\": {jarr (tabIds.map fun (n, i) => "{" ++ s!"\"n\": {n}, \"id\": {jstr i}, \"what\": {jstr (((tabWhat.find? (·.1 == n)).map (·.2)).getD "")}" ++ "}")},\n" ++
    s!"  \"styles\": {jarr (styleWhat.map fun (i, w) => "{" ++ s!"\"id\": {jstr i}, \"what\": {jstr w}" ++ "}")},\n" ++
    s!"  \"legs\": {jarr (usmLegs.map fun (j, a, b) => legJson j a b)}\n" ++
    "}\n"
  IO.FS.writeFile (out / "audio.json") json
  IO.println s!"wrote {out / "audio.json"}: {usmLegs.length} legs"
  return 0
