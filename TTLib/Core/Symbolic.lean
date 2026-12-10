/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Core.Labels

/-!
# The claims in symbols (ISS-141)

A ledger written as the affidavits are (`sherlock/Affidavits/DSL.lean`), the author's request of 10 Dec ("what
would the symbolic form of that lean file look like"). Each row: its number, ❝the document's words❞, its labels,
what it states and its verdict:

* `⊨ □`: the statement is opaque, a row the model states in words only: the contract written first, its Lean to
  come;
* `⊨ ≡ P2.cRecap ⇐`: the same proposition as another claim, whose proof and refutation pass through;
* `⊨ [p]`: a proposition written here, `⊢ name` the theorem that proves it when the witness names one;
* the verdict computed from the witness, never written: `✓` kernel-verified or derived under assumptions, `◐`
  frontier (sorry), `○` open, `✗` refuted, `‼` inconsistent;
* the labels `[K]` kernel-verified, `[D]` derived under assumptions, `[≈]` simulated, `[E]` empirical result, `[S]`
  sourced, `[H]` open hypothesis, `[I]` interpretive.

`#symbolic ledger` shows a ledger (`#symbolic "file" ledger` writes it); `#holes claims` counts each document's
rows by shape: the census of open contracts, how much of the theory is still words only.
-/

namespace TTLib

open Lean Meta Elab Command

def labelSymbol (n : Name) : String :=
  match n.componentsRev.head?.map (·.toString) with
  | some "kernelVerified" => "[K]" | some "derivedUnderAssumptions" => "[D]" | some "simulated" => "[≈]"
  | some "empiricalResult" => "[E]" | some "sourced" => "[S]" | some "openHypothesis" => "[H]"
  | some "interpretive" => "[I]" | some s => s!"[{s}]" | none => "[?]"

def stateSymbol : Nat → String
  | 0 => "✓" | 1 => "✓" | 2 => "◐" | 3 => "○" | 4 => "✗" | _ => "‼"

/-- What a claim states, as its definition writes it. -/
inductive Shape where
  /-- an opaque proposition: the row is stated in words only -/
  | hole
  /-- another claim's statement -/
  | same (claim : Name)
  /-- a proposition written here -/
  | own (statement : Expr)

def shapeOf (c : Expr) : MetaM Shape := do
  let some v ← unfoldDefinition? c
    | return .own (← whnfR (mkApp (mkConst ``Claim.statement) c))
  let args := (← whnfCore v).getAppArgs
  let some stmt := args[2]? | return .own (← whnfR (mkApp (mkConst ``Claim.statement) c))
  if let .const n _ := stmt then
    if let some (.opaqueInfo _) := (← getEnv).find? n then return .hole
  match stmt.getAppFnArgs with
  | (``Claim.statement, #[x]) =>
    match x.constName? with
    | some n => return .same n
    | none => return .own stmt
  | _ => return .own stmt

/-- The theorem a claim's witness names, when it is `Witness.of thm`. -/
def proofName? (c : Expr) : MetaM (Option Name) := do
  let some w ← synthInstance? (mkApp (mkConst ``Witness) c) | return none
  let w ← instantiateMVars w
  -- an instance of a Prop class is a theorem: its value, not an unfolding
  let body ← match w.getAppFn.constName? with
    | some n => pure (match (← getEnv).find? n with
        | some (.thmInfo t) => t.value
        | some (.defnInfo d) => d.value
        | _ => w)
    | none => pure w
  let some n := match body.getAppFnArgs with
      | (``Witness.of, #[_, h]) => h.getAppFn.constName?
      | _ => none
    | return none
  -- a named result, not Lean's own glue (`And.intro`, `rfl`)
  let env ← getEnv
  match env.getModuleIdxFor? n with
  | some i =>
    let m := env.header.moduleNames[i.toNat]!
    if [`Init, `Std, `Lean].contains m.getRoot then return none else return some n
  | none => return some n

def shortName (n : Name) : String :=
  let s := n.toString
  let s := if s.startsWith "TTLib." then (s.drop 6).toString else s
  -- a paper's claim reads as the paper's (`P2.cRecap`), as the documents cite it
  ["Papers.", "Chapters.", "Machine."].foldl (fun s p => if s.startsWith p then (s.drop p.length).toString else s) s

/-- A row's place in its ledger, and the id of a row the books share (`Books.registry`). -/
def rowLabel (n : Nat) (id : String) : String :=
  match id.splitOn "ledger-" with
  | [_, _] => toString n
  | _ => s!"{n} ({id})"

/-- One claim in symbols, and its shape's index (0 hole, 1 same, 2 own). -/
def symbolicRow (n : Nat) (labels : List String) (c : Expr) : MetaM (String × Nat) := do
  let id ← strField ``Claim.id c
  let text ← strField ``Claim.text c
  let (k, _) ← stateOf c
  let (stated, shape) ← match ← shapeOf c with
    | .hole => pure ("⊨ □", 0)
    | .same n => pure (s!"⊨ ≡ {shortName n} ⇐", 1)
    | .own e =>
      let p := toString (← ppExpr e)
      let p := if p.length > 90 then (p.take 89).toString ++ "…" else p
      pure (s!"⊨ [{p.replace "\n" " "}]", 2)
  let proof := match ← proofName? c with
    | some n => s!" ⊢ {shortName n}"
    | none => ""
  let words := " ".intercalate ((text.split (·.isWhitespace)).toList.map toString |>.filter (· != ""))
  return (s!"{rowLabel n id} ❝{words}❞  {" ".intercalate labels}\n     {stated}  {stateSymbol k}{proof}", shape)

/-- `#symbolic ledger` (a book's `List (List Label × Claim)`): the ledger in symbols, with its counts;
    `#symbolic "file" ledger` writes it to the file. -/
elab "#symbolic " path:(str)? t:term : command => liftTermElabM do
  let labelTy := mkConst ``Label
  let listOf := fun (x : Expr) => mkApp (mkConst ``List [Level.zero]) x
  let rowTy := mkApp2 (mkConst ``Prod [Level.zero, Level.zero]) (listOf labelTy) (mkConst ``Claim)
  let e ← instantiateMVars (← Term.elabTermEnsuringType t (listOf rowTy))
  let mut lines : Array String := #[]
  let mut shapes : Array Nat := #[0, 0, 0]
  let mut states : Array Nat := #[0, 0, 0, 0, 0, 0]
  for p in ← listElems e do
    let args := (← whnf p).getAppArgs
    let labels ← (← listElems args[2]!).mapM fun l => do
      pure (labelSymbol ((← whnf l).constName?.getD `unknown))
    let c := args[3]!
    let (row, shape) ← symbolicRow (lines.size + 1) labels c
    shapes := shapes.modify shape (· + 1)
    states := states.modify (← stateOf c).1 (· + 1)
    lines := lines.push row
  let summary := s!"{lines.size} rows: □ {shapes[0]!} in words only, ≡ {shapes[1]!} a paper's claim, " ++
    s!"⊨ {shapes[2]!} stated here; ✓ {states[0]! + states[1]!}, ◐ {states[2]!}, ○ {states[3]!}, " ++
    s!"✗ {states[4]!}, ‼ {states[5]!}"
  let head := s!"-- {t.raw.prettyPrint}, in symbols (`#symbolic`, TTLib/Core/Symbolic.lean): ❝the document's words❞ " ++
    "[labels]; ⊨ □ in words only, ⊨ ≡ a paper's claim ⇐ its proof passes through, ⊨ [p] stated here ⊢ its proof; " ++
    "✓ proved, ◐ sorry, ○ open, ✗ refuted (computed, never written)"
  let out := head ++ "\n\n" ++ "\n\n".intercalate lines.toList ++ "\n\n-- " ++ summary
  match path with
  | some f =>
    -- `SYMBOLIC_OUT=dir` writes into that folder instead (`make examples-check`)
    let file := match ← IO.getEnv "SYMBOLIC_OUT" with
      | some d => (System.FilePath.mk d / ((System.FilePath.mk f.getString).fileName.getD "out")).toString
      | none => f.getString
    IO.FS.writeFile file (out ++ "\n")
    logInfo m!"{file}: {summary}"
  | none => logInfo m!"{out}"

/-- `#holes claims`: each document's claims by shape (the id's prefix names the document; a claim listed twice is
    counted once): □ in words only, ≡ another claim's, ⊨ stated here; and how many are still open. -/
elab "#holes " t:term : command => liftTermElabM do
  let ty := mkApp (mkConst ``List [Level.zero]) (mkConst ``Claim)
  let e ← instantiateMVars (← Term.elabTermEnsuringType t ty)
  let mut docs : Array String := #[]
  let mut counts : Std.HashMap String (Array Nat) := {}
  let mut seen : Std.HashSet String := {}
  for c in ← listElems e do
    let id ← strField ``Claim.id c
    if seen.contains id then continue
    seen := seen.insert id
    let doc := (id.splitOn ".").headD id
    unless docs.contains doc do docs := docs.push doc
    let shape := match ← shapeOf c with | .hole => 0 | .same _ => 1 | .own _ => 2
    let openNow := if (← stateOf c).1 == 3 then 1 else 0
    let cur := counts.getD doc #[0, 0, 0, 0]
    counts := counts.insert doc ((cur.modify shape (· + 1)).modify 3 (· + openNow))
  let mut lines : Array String := #[]
  let mut tot := #[0, 0, 0, 0]
  for d in docs do
    let x := counts.getD d #[0, 0, 0, 0]
    tot := #[tot[0]! + x[0]!, tot[1]! + x[1]!, tot[2]! + x[2]!, tot[3]! + x[3]!]
    lines := lines.push s!"{d}: {x[0]! + x[1]! + x[2]!} rows, □ {x[0]!}, ≡ {x[1]!}, ⊨ {x[2]!}; ○ {x[3]!} open"
  logInfo m!"{"\n".intercalate lines.toList}\nall: {tot[0]! + tot[1]! + tot[2]!} rows, □ {tot[0]!} in words only, \
    ≡ {tot[1]!} another claim's, ⊨ {tot[2]!} stated here; ○ {tot[3]!} open"

end TTLib
