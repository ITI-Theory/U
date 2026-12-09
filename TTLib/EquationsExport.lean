/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Equations

/-!
# The equations' export

`lake env lean TTLib/EquationsExport.lean` writes `TTLib/data/equations.json` (or `$TTLIB_OUT`): every equation of
`TTLib.catalogue` with its LaTeX, symbols, default "where" text, prose, sources, cases and Lean.
`lib/format/ttlib.lua` and `sherlock/equations.py` read it.
-/

open Lean TTLib

#eval show IO Unit from do
  let out := (← IO.getEnv "TTLIB_OUT").getD "TTLib/data/equations.json"
  if let some dir := (System.FilePath.mk out).parent then IO.FS.createDirAll dir
  let j := Json.arr (catalogue.map Equation.toJson).toArray
  IO.FS.writeFile out (j.pretty ++ "\n")
  IO.println s!"{out}: {catalogue.length} equations"
