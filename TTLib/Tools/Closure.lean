/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib

/-!
# TTLib is closed (ISS-141)

A library is closed: what it needs and what it gives out are in its own tree, so a paper, Sherlock or the Soma
Machine can require it as they require Mathlib, and none of it reaches back into this repository. A TTLib
module may import TTLib, the standard libraries, Physlib, CSLib (the Lean Computer Science Library, added
13 Dec 2026, ISS-179) and Tau Ceti (the Lean FRO's and Mathlib Initiative's library downstream of Mathlib, allowed
14 Dec 2026, ISS-141, when Mathlib lacks what is needed); OpenCyc becomes `TTLib.Cyc`. Run with
`lake env lean TTLib/Tools/Closure.lean`: every import from outside, module by module, is the to-do list of the moves
(the papers' proofs and Sherlock's fishing maths into TTLib; generated data into the library, committed). When
the list is empty the `#guard` below is switched on and keeps it so.
-/

open Lean

namespace TTLib.Tools.Closure

/-- The roots a TTLib module may import. -/
def allowed : List Name :=
  [`TTLib, `Mathlib, `Physlib, `Cslib, `TauCeti, `Init, `Lean, `Std, `Batteries, `Aesop, `Qq, `ProofWidgets, `Plausible,
   `LeanSearchClient, `ImportGraph, `Lake]

/-- Each TTLib module's imports from outside the allowed roots. -/
def outside (env : Environment) : Array (Name × Name) := Id.run do
  let mut out := #[]
  for (m, d) in env.header.moduleNames.zip env.header.moduleData do
    if m.getRoot == `TTLib then
      for i in d.imports do
        unless allowed.contains i.module.getRoot do out := out.push (m, i.module)
  return out

#eval show CoreM Unit from do
  let o := outside (← getEnv)
  let roots := (o.map (·.2.getRoot)).toList.eraseDups
  IO.println s!"TTLib's imports from outside: {o.size}, from {roots.length} libraries: {roots}"
  for (m, i) in o do IO.println s!"  {m} imports {i}"

-- When the list is empty, this check becomes a failure on any new outside import.

end TTLib.Tools.Closure
