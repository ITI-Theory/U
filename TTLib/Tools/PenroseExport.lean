/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Penrose.InLean

/-!
# Penrose's equations in Lean: the export

`lake env lean TTLib/Tools/PenroseExport.lean` writes `TTLib/data/penrose-lean.json` (or into `$TTLIB_OUT`): each of
the baseline's equations with its grade (proved, held, ours, missing), the library and the Lean name. Apart from
`TTLib/Tools/DataExport.lean` because `TTLib.Penrose.InLean` imports Physlib, which cannot share an environment with
OSforGFF (`make ttlib` runs both).
-/

open Lean TTLib.PenroseInLean

#eval show IO Unit from do
  let dir : System.FilePath := (← IO.getEnv "TTLIB_OUT").getD "TTLib/data"
  IO.FS.createDirAll dir
  IO.FS.writeFile (dir / "penrose-lean.json") (toJson.pretty ++ "\n")
  IO.println s!"penrose-lean: {rows.length} equations: {count "proved"} proved, {count "held"} held, \
    {count "ours"} ours, {count "stated"} stated, {count "missing"} missing"
