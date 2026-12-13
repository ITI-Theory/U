/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib
import Lean

/-!
# What the kernel trusts (ISS-176, Formal Mathematics)

Registered before any axiom was collected (ISSUES.md, ISS-176, commit 08e8e826). For every declaration in a TTLib module
(TTLib's root as imported; the dial modules are not in it, as in the census), the axioms it depends on, through every
constant its type and its proof or value use (theorems, definitions, opaques), down through Mathlib and Lean's core: the generated appendix the Formal Mathematics
book asked for ("which named theorems depend on local axioms"). Run with `lake env lean TTLib/Tools/Axioms.lean`.

K1: no TTLib declaration depends on `sorryAx`. K2: outside TTLib.Experiments, none depends on an axiom beyond
`propext`, `Classical.choice` and `Quot.sound`. The walk is memoised (each constant's axioms computed once).

It is also the axiom registry's source for `paper/FieldAxioms.lean` (ISS-141: Lean decides, Python lays out): every
axiom declared there, as Lean has it (its statement, its doc comment, its line), and the TTLib declarations that rest
on it, written to `bld/sherlock/field-axioms.json` for `sherlock/axioms.py` and docs/AXIOMS.md (`make -C sherlock
axioms`). Until 13 Dec a regular expression found them, and missed the two `@[instance]` ones.
-/

namespace TTLib.Tools.Axioms

open Lean Elab Command

/-- Lean's three standard axioms. -/
def standard : List Name := [``propext, ``Classical.choice, ``Quot.sound]

/-- The axioms a constant depends on, memoised in `cache`. -/
partial def axiomsOf (env : Environment) (c : Name) : StateM (Std.HashMap Name (Array Name)) (Array Name) := do
  if let some r := (← get).get? c then return r
  modify (·.insert c #[])
  let r ← match env.find? c with
    | some (.axiomInfo _) => pure #[c]
    | some info =>
      let value : Option Expr := match info with
        | .thmInfo t => some t.value
        | .defnInfo d => some d.value
        | .opaqueInfo o => some o.value
        | _ => none
      let deps := info.type.getUsedConstants ++ (value.map (·.getUsedConstants)).getD #[]
      let mut acc : Array Name := #[]
      for d in deps do
        for a in (← axiomsOf env d) do
          unless acc.contains a do acc := acc.push a
      pure acc
    | none => pure #[]
  modify (·.insert c r)
  return r

/-- The module a constant comes from. -/
def moduleOf (env : Environment) (c : Name) : Option Name :=
  (env.getModuleIdxFor? c).map fun i => env.header.moduleNames[i.toNat]!

def isTTLib (m : Name) : Bool := (`TTLib).isPrefixOf m && !(`TTLib.Tools).isPrefixOf m

#eval show CommandElabM Unit from do
  let env ← getEnv
  let decls := env.constants.map₁.toList.filterMap fun (c, _) =>
    match moduleOf env c with
    | some m => if isTTLib m then some (c, m) else none
    | none => none
  let walk : StateM (Std.HashMap Name (Array Name)) (List (Name × Name × Array Name)) :=
    decls.mapM fun (c, m) => do return (c, m, ← axiomsOf env c)
  let rows : List (Name × Name × Array Name) := (walk.run {}).1
  let sorried := rows.filter fun (_, _, ax) => ax.contains ``sorryAx
  let experiments := fun (m : Name) => (`TTLib.Experiments).isPrefixOf m
  let beyond := rows.filter fun (_, m, ax) => !experiments m && ax.any (!standard.contains ·)
  let uses := fun (a : Name) => (rows.filter fun (_, _, ax) => ax.contains a).length
  let none := (rows.filter fun (_, _, ax) => ax.isEmpty).length
  let modules := (rows.map fun (_, m, _) => m).eraseDups.length
  logInfo m!"{rows.length} declarations in {modules} TTLib modules; {none} use no axiom; propext {uses ``propext}, \
    Classical.choice {uses ``Classical.choice}, Quot.sound {uses ``Quot.sound}"
  logInfo m!"K1 (no sorryAx): {if sorried.isEmpty then "holds" else s!"FAILS, {sorried.length}"}; \
    K2 (nothing beyond the three outside Experiments): {if beyond.isEmpty then "holds" else s!"FAILS, {beyond.length}"}"
  let others := (rows.foldl (fun acc (_, _, ax) => acc ++ ax.toList.filter (!standard.contains ·)) []).eraseDups
  logInfo m!"axioms beyond the three: {others}"
  for (c, m, ax) in (sorried ++ beyond).take 40 do
    logInfo m!"{c} ({m}): {ax.toList.filter (!standard.contains ·)}"
  let fieldAx := (env.constants.map₁.toList.filterMap fun (c, info) =>
    match info with
    | .axiomInfo _ => if moduleOf env c == some `FieldAxioms then some (c, info.type) else Option.none
    | _ => Option.none).toArray.qsort fun a b => a.1.toString < b.1.toString
  let mut entries : Array Json := #[]
  for (c, ty) in fieldAx do
    let stmt ← liftTermElabM do return toString (← Meta.ppExpr ty)
    let doc ← findDocString? env c
    let line := match ← findDeclarationRanges? c with
      | some r => r.range.pos.line
      | Option.none => 0
    let users := rows.filterMap fun (d, _, ax) => if ax.contains c then some (toJson d.toString) else Option.none
    entries := entries.push <| Json.mkObj [("name", toJson c.toString), ("line", toJson line),
      ("statement", toJson stmt), ("doc", toJson (doc.getD "")), ("lean", Json.arr users.toArray)]
  IO.FS.createDirAll "bld/sherlock"
  IO.FS.writeFile "bld/sherlock/field-axioms.json" ((Json.mkObj [("axioms", Json.arr entries)]).pretty ++ "\n")
  logInfo m!"FieldAxioms: {entries.size} axioms, as Lean has them -> bld/sherlock/field-axioms.json"

end TTLib.Tools.Axioms
