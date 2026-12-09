/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Equations
import TTLib.Concepts
import TTLib.Observations

/-!
# The library's published data

`lake env lean TTLib/DataExport.lean` writes TTLib's data into `TTLib/data/` (or the folder `$TTLIB_OUT`), the
files the papers, the books, the registry, the app and Sherlock read (never this repository's `bld/`):
`equations.json`, every equation of `TTLib.catalogue`; `modes.json`, the emotional modes;
`values.json`, the counts the prose cites (with their words); `observations.json`, the third-party data and the predictions against them (their σ distances computed here). Committed;
`make ttlib-check` fails when they are stale.
-/

open Lean TTLib

#eval show IO Unit from do
  let dir : System.FilePath := (← IO.getEnv "TTLIB_OUT").getD "TTLib/data"
  IO.FS.createDirAll dir
  IO.FS.writeFile (dir / "equations.json")
    ((Json.arr (catalogue.map Equation.toJson).toArray).pretty ++ "\n")
  IO.FS.writeFile (dir / "modes.json") ((Json.arr (Mode.all.map Mode.toJson).toArray).pretty ++ "\n")
  IO.FS.writeFile (dir / "values.json") ((Json.arr (values.map Value.toJson).toArray).pretty ++ "\n")
  IO.FS.writeFile (dir / "observations.json") (Observations.json.pretty ++ "\n")
  IO.println s!"{dir}: {catalogue.length} equations, {Mode.all.length} modes, \
    {Observations.observations.length} observations"
