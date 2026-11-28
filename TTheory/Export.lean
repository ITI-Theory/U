/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTheory

/-!
# The export: the model once, for every viewer

`#export path` writes the model as JSON (ISS-136): every claim under `TTheory` with its id, its
text, its computed state (as `#status`), where it is declared, the claims it rests on (the
witnesses and refutations its own are built from) and the programme's Lean it cites (the theorems
and definitions its witness names); and every ledger (a document's labelled rows) with each row's
labels and verdict (as `#labels`). Editors, the HTML, the pictures and the reports read this file;
none recomputes a state. Run with `lake env lean TTheory/Export.lean`.
-/

namespace TTheory.Export

open Lean Meta Elab Command TTheory

/-- The source file of a module, by the lakefile's roots. -/
def fileOf (m : Name) : Option String :=
  let path := "/".intercalate (m.components.map toString) ++ ".lean"
  match m.getRoot with
  | `TTheory => some path
  | `Fishing => some ("sherlock/" ++ path)
  | `Einstein1905 => some ("sherlock/backtests/" ++ path)
  | `OpenCycNative => some ("bld/opencyc/" ++ path)
  | `Mathlib | `Physlib | `OSforGFF | `Lean | `Init | `Std | `Aesop | `Batteries
  | `Qq | `ProofWidgets | `Plausible | `LeanSearchClient | `Mathport | `ImportGraph => none
  | _ => some ("paper/proofs/" ++ path)

def moduleOf (env : Environment) (n : Name) : Option Name :=
  (env.getModuleIdxFor? n).map fun i => env.header.moduleNames[i.toNat]!

def place (n : Name) : MetaM Json := do
  let env ← getEnv
  let m := moduleOf env n
  let line ← match ← findDeclarationRanges? n with
    | some r => pure (toJson r.range.pos.line)
    | none => pure Json.null
  return Json.mkObj [("module", toJson (m.map toString)),
    ("file", toJson ((m.bind fileOf))), ("line", line)]

/-- The claim a `Witness X` or `Refutation X` type is about. -/
def aboutClaim (t : Expr) : MetaM (Option Name) :=
  forallTelescopeReducing t fun _ b => do
    match b.getAppFnArgs with
    | (``TTheory.Witness, #[x]) | (``TTheory.Refutation, #[x]) => return x.getAppFn.constName?
    | _ => return none

/-- From a synthesized witness or refutation: the other claims it is built from, and the
    programme's Lean its own instance names (one level into the instance's value). -/
def depsOf (self : Name) (e : Expr) : MetaM (Array Name × Array Name) := do
  let env ← getEnv
  let mut claims : Array Name := #[]
  let mut lean : Array Name := #[]
  for k in e.getUsedConstants do
    let ci ← getConstInfo k
    match ← aboutClaim ci.type with
    | some x =>
      if x != self then
        unless claims.contains x do claims := claims.push x
      else if let some v := ci.value? (allowOpaque := true) then
        for u in v.getUsedConstants do
          let ext := match moduleOf env u with
            | some m => m.getRoot != `TTheory && (fileOf m).isSome
            | none => false
          if ext && !lean.contains u then lean := lean.push u
    | none => pure ()
  return (claims, lean)

def claimJson (n : Name) (c : Expr) : MetaM Json := do
  let id ← strField ``TTheory.Claim.id c
  let text ← strField ``TTheory.Claim.text c
  let (k, state) ← stateOf c
  let mut rests : Array Name := #[]
  let mut lean : Array Name := #[]
  for cls in [``TTheory.Witness, ``TTheory.Refutation] do
    if let some w ← synthInstance? (mkApp (mkConst cls) c) then
      let (a, b) ← depsOf n (← instantiateMVars w)
      for x in a do unless rests.contains x do rests := rests.push x
      for x in b do unless lean.contains x do lean := lean.push x
  let mut leanJ : Array Json := #[]
  for x in lean do
    leanJ := leanJ.push (Json.mkObj [("name", toJson x.toString), ("at", ← place x)])
  return Json.mkObj [("name", toJson n.toString), ("id", toJson id), ("text", toJson text),
    ("k", toJson k), ("state", toJson state),
    ("at", ← place (if (← getEnv).contains n then n else n.getPrefix)),
    ("rests_on", toJson (rests.map toString)), ("lean", Json.arr leanJ)]

def isLedgerTy (t : Expr) : Bool :=
  match t.getAppFnArgs with
  | (``List, #[p]) => match p.getAppFnArgs with
    | (``Prod, #[l, c]) => c.isConstOf ``TTheory.Claim &&
        (match l.getAppFnArgs with | (``List, #[x]) => x.isConstOf ``TTheory.Label | _ => false)
    | _ => false
  | _ => false

def ledgerJson (n : Name) : MetaM Json := do
  let mut rows : Array Json := #[]
  for p in ← listElems (mkConst n) do
    let args := (← whnf p).getAppArgs
    let c := args[3]!
    let mut labels : Array Name := #[]
    for l in ← listElems args[2]! do
      if let some x := (← whnf l).constName? then labels := labels.push x
    let (k, state) ← stateOf c
    let inCtx := (state.splitOn " in [").length > 1
    let v := (labels.map (verdict · k inCtx)).foldl min 4
    rows := rows.push (Json.mkObj [
      ("claim", toJson ((c.getAppFn.constName?).map toString)),
      ("id", toJson (← strField ``TTheory.Claim.id c)),
      ("labels", toJson (labels.map labelWords)), ("verdict", toJson (verdictWords v))])
  return Json.mkObj [("name", toJson n.toString), ("at", ← place n), ("rows", Json.arr rows)]

/-- A structure or class of the model: its fields and their types, for the class diagrams. -/
def structureJson (n : Name) : MetaM Json := do
  let env ← getEnv
  let some info := getStructureInfo? env n | return Json.null
  let mut fields : Array Json := #[]
  for f in info.fieldNames do
    let some proj := (getProjFnForField? env n f) | continue
    -- printed inside the projection's binders, so its variables are named
    let ty ← forallTelescopeReducing (← getConstInfo proj).type fun _ b => do
      return toString (← ppExpr b)
    fields := fields.push (Json.mkObj [("name", toJson f.toString), ("type", toJson ty)])
  return Json.mkObj [("name", toJson n.toString), ("class", toJson (isClass env n)),
    ("at", ← place n), ("fields", Json.arr fields)]

/-- `#export path`: the model as JSON. -/
elab "#export " p:str : command => liftTermElabM do
  let env ← getEnv
  let claimTy := mkConst ``TTheory.Claim
  let listTy := mkApp (mkConst ``List [Level.zero]) claimTy
  let mut claims : Array Name := #[]
  let mut lists : Array Name := #[]
  let mut ledgers : Array Name := #[]
  for (n, ci) in env.constants.toList do
    if n.getRoot != `TTheory || n.isInternal then continue
    unless ci matches .defnInfo _ do continue
    if ci.type == claimTy then claims := claims.push n
    else if ci.type == listTy then lists := lists.push n
    else if isLedgerTy ci.type then ledgers := ledgers.push n
  claims := claims.qsort (·.toString < ·.toString)
  -- A chapter's own lists before the documents that include it, so a claim's home is its chapter.
  let doc := fun (n : Name) =>
    [`TTheory.Books, `TTheory.Course, `TTheory.Atlas].any (·.isPrefixOf n)
  lists := lists.qsort fun a b =>
    if doc a != doc b then !doc a else a.toString < b.toString
  ledgers := ledgers.qsort (·.toString < ·.toString)
  -- The named claims, then the claims a list builds (a method row's, `row.claim`), named by the
  -- list and their place in it; each id once.
  let mut todo : Array (Name × Expr) := claims.map fun n => (n, mkConst n)
  for l in lists do
    let mut i := 0
    for e in ← listElems (mkConst l) do
      i := i + 1
      unless e.isConst do todo := todo.push (l ++ Name.mkSimple s!"{i}", e)
  let mut seen : Std.HashSet String := {}
  let mut cj : Array Json := #[]
  let mut counts : Array Nat := #[0, 0, 0, 0, 0, 0]
  for (n, c) in todo do
    let id ← strField ``TTheory.Claim.id c
    if seen.contains id then continue
    seen := seen.insert id
    let j ← claimJson n c
    if let some k := (j.getObjValAs? Nat "k").toOption then counts := counts.modify k (· + 1)
    cj := cj.push j
  let mut lj : Array Json := #[]
  for n in ledgers do lj := lj.push (← ledgerJson n)
  -- The model's own structures and classes (TTheory, and the USM and chat models it reads).
  let mut sj : Array Json := #[]
  let roots := [`TTheory, `Usm, `Chat, `Issue]
  let mut structs : Array Name := #[]
  for (n, _) in env.constants.toList do
    if roots.contains n.getRoot && !n.isInternal && isStructure env n then structs := structs.push n
  for n in structs.qsort (·.toString < ·.toString) do
    let j ← structureJson n
    unless j.isNull do sj := sj.push j
  let out := Json.mkObj [("claims", Json.arr cj), ("ledgers", Json.arr lj),
    ("structures", Json.arr sj),
    ("counts", Json.mkObj [("kernel_verified", toJson counts[0]!),
      ("derived", toJson counts[1]!), ("frontier", toJson counts[2]!), ("open", toJson counts[3]!),
      ("refuted", toJson counts[4]!), ("inconsistent", toJson counts[5]!)])]
  let path : System.FilePath := p.getString
  if let some d := path.parent then IO.FS.createDirAll d
  IO.FS.writeFile path out.pretty
  logInfo m!"{p.getString}: {cj.size} claims, {ledgers.size} ledgers; {counts[0]!} \
    kernel-verified, {counts[1]!} derived, {counts[2]!} frontier, {counts[3]!} open, \
    {counts[4]!} refuted, {counts[5]!} inconsistent"

end TTheory.Export

#export "bld/usc/model.json"

open Lean in
/-- The core's data for the Soma Machine (ISS-141: the app's data generated from the model): W8
    as exact rationals in the mechanisms' order; `make -C sherlock usm-data` copies it into the
    app. -/
def coreData : Json :=
  let w8 := (List.finRange 8).map fun i => (List.finRange 8).map fun j =>
    let q := TTheory.Core.W8q i j
    Json.arr #[toJson q.num, toJson q.den]
  Json.mkObj [
    ("generated", toJson "by `lake env lean TTheory/Export.lean` from TTheory.Core; do not edit"),
    ("mechanisms", toJson TTheory.Core.mechanisms), ("w8", toJson w8)]

open Lean in
#eval IO.FS.writeFile "bld/usc/core.json" (coreData.pretty ++ "\n")

open Lean in
/-- The hall of philosophers' doors for the Soma Machine (ISS-142, idea 7): each door's thinker, place and
    claim id; `sherlock/appaudit.py hall` adds each claim's state from model.json. -/
def hallData : Json :=
  Json.mkObj [
    ("generated", toJson "by `lake env lean TTheory/Export.lean` from TTheory.Hall; do not edit"),
    ("doors", Json.arr (TTheory.Hall.doors.map fun d => Json.mkObj [("id", toJson d.id), ("name", toJson d.name),
      ("order", toJson d.order), ("book", toJson d.book), ("claim", toJson d.claim.id),
      ("text", toJson d.claim.text)]).toArray)]

open Lean in
#eval IO.FS.writeFile "bld/usc/hall-doors.json" (hallData.pretty ++ "\n")