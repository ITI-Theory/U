/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Tools.Export

/-!
# Big names, small proofs (ISS-177, audit 4)

Each kernel-verified claim of a paper: its proof's weight, against the size of the words its text uses. The weight is
the number of the programme's own declarations its witness reaches (followed through their proofs) plus the library
theorems those use directly; a witness that is arithmetic alone weighs little. A claim whose text uses a big word
(derives, isomorphic, equivalent, unifies, universal, M-theory, consciousness, proves that ...) and whose proof
weighs little is listed, lightest first, to be read: the text may promise more than the proof gives. Nothing fails;
the reading decides (recorded in ISS-177). `make -C sherlock bignames`; from U's root
`lake env lean sherlock/report/BigNames.lean`.
-/

open Lean Meta Elab Command TTLib TTLib.Tools.Export

namespace BigNames

def bigWords : List String :=
  ["deriv", "isomorph", "equivalen", "unif", "universal", "m-theory", "conscious", "proves that", "establish",
   "every scale", "all scales", "fundamental", "exact", "identical", "the same structure", "is the"]

/-- The programme's own declarations a term reaches, followed through their values, and the library theorems they
    use directly. -/
partial def weigh (roots : Array Name) : MetaM (Nat × Nat) := do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut lib : Std.HashSet Name := {}
  let mut todo := roots.toList
  while !todo.isEmpty do
    let n := todo.head!
    todo := todo.tail!
    if seen.contains n then continue
    let own := match moduleOf env n with
      | some m => (fileOf m).isSome
      | none => false
    unless own do
      if let some ci := env.find? n then
        if ci matches .thmInfo _ then lib := lib.insert n
      continue
    seen := seen.insert n
    if let some ci := env.find? n then
      if let some v := ci.value? (allowOpaque := true) then
        for u in v.getUsedConstants do
          unless seen.contains u do todo := u :: todo
  return (seen.size, lib.size)

elab "#bignames" : command => liftTermElabM do
  let env ← getEnv
  let claimTy := mkConst ``TTLib.Claim
  let mut rows : Array (Nat × String × String) := #[]
  for (n, ci) in env.constants.toList do
    unless n.getRoot == `TTLib && !n.isInternal && Name.isPrefixOf `TTLib.Papers n do continue
    unless ci matches .defnInfo _ do continue
    unless ci.type == claimTy do continue
    let c := mkConst n
    let (k, _) ← stateOf c
    unless k == 0 do continue
    let text ← strField ``TTLib.Claim.text c
    let low := text.toLower
    let words := bigWords.filter fun w => (low.splitOn w).length > 1
    if words.isEmpty then continue
    let some w ← synthInstance? (mkApp (mkConst ``TTLib.Witness) c) | continue
    let w ← instantiateMVars w
    let (own, lib) ← weigh w.getUsedConstants
    let id ← strField ``TTLib.Claim.id c
    rows := rows.push (own + lib, id, s!"[{", ".intercalate words}] {text.take 150}")
  rows := rows.qsort (fun a b => a.1 < b.1)
  logInfo m!"bignames: {rows.size} kernel-verified paper claims use a big word; lightest first:"
  for (wt, id, t) in rows.toList.take 40 do
    logInfo m!"  {wt}  {id}  {t}"

end BigNames

#bignames
