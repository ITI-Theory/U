/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Lean

/-!
# Affidavits as Lean: the `.aff` language (ISS-141; Me/chats 20261118_215825, "well, they are Affidavits")

An affidavit is Sherlock's evidence about one frozen version of a document: the commit, the git blob, and its
claims, each with the document's own words, the finding, the verdict and what proves it. It lives beside the
document (`paper/soma/the-tensor/the-tensor.aff` beside `the-tensor.md`), never inside it: an edit to the
document would change the version it freezes. The originals are git's: `git show commit:file`.

```
affidavit P8 "The Tensor"
  source "paper/soma/the-tensor/the-tensor.md" frozen "87a7a77f" blob "…"
  claim A4
    quote "THRESHOLD EVENTS: 2  (at t = 0.52 and t = 0.71)" lines [197, 222, 653]
    finding "the condition holds at 0.70 and 0.71 and fails on [0.72, 0.8]"
    confirmed by Affidavit.TheTensor.Score.threshold2_holds_at_071
    fixed "9 Dec (87a7a77f; it read 0.74)"
```

Elaborating it checks, in Lean: the frozen version is the named blob; every quote is in it; every theorem it
cites exists; every `check [...]` holds (`decide`). `make -C sherlock aff` checks every `.aff` in the
repository. `states [p]` is the contract proper: the cited theorem must prove exactly `p` (the finding, as a
proposition: for a contradicted claim, what contradicts the document), and nothing it rests on may use `sorry`; a claim may be written first, `open`, and its Lean
after. `predicts "..." falsified if "..." against obs` is a claim about the world: it must say what would break
it, and its observation must exist (TTLib/Observations). The verdicts are `confirmed`, `contradicted`, `consistent`, `notProvable` and `open`.
-/

namespace Affidavit.DSL

open Lean Elab Command

declare_syntax_cat affVerdict (behavior := symbol)
syntax &"confirmed" : affVerdict
syntax &"contradicted" : affVerdict
syntax &"consistent" : affVerdict
syntax &"notProvable" : affVerdict
syntax &"open" : affVerdict

syntax affClaim := &"claim" ident
  (&"quote" str)? (&"lines" "[" num,* "]")? (&"kind" ident)? (&"reading" ident)? (&"formal" str)?
  (&"states" "[" term "]")? (&"predicts" str)? (&"falsified" " if " str)? (&"against" ident,+)?
  (&"finding" str)? affVerdict (" by " ident)? (&"label" ident)? (&"check" "[" term,* "]")?
  (&"fixed" str)? (&"reported")?

syntax (name := affidavitCmd) "affidavit " ident str
  &"source" str &"frozen" str &"blob" str affClaim* : command

/-- Whitespace collapsed, as Markdown's line breaks fall anywhere in a quote. -/
def squash (s : String) : String := Id.run do
  let mut out := ""
  let mut gap := false
  for c in s.toList do
    if c.isWhitespace then gap := true
    else
      if gap && !out.isEmpty then out := out.push ' '
      gap := false
      out := out.push c
  return out

def git (args : Array String) : IO String := do
  let out ← IO.Process.output { cmd := "git", args }
  if out.exitCode != 0 then throw <| IO.userError s!"git {" ".intercalate args.toList}: {out.stderr.trim}"
  return out.stdout

/-- A claim's optional part by its keyword (`quote`, `by`, `check` ...), the part's own syntax. -/
partial def part (c : Syntax) (kw : String) : Option Syntax :=
  c.getArgs.findSome? fun a =>
    if a.getNumArgs > 0 && a[0].isAtom && a[0].getAtomVal.trimAscii.toString == kw then some a
    else if a.getNumArgs == 1 then part a kw
    else none

@[command_elab affidavitCmd] def elabAffidavit : CommandElab := fun stx => do
  let doc := stx[1].getId
  let file := stx[4].isStrLit?.getD ""
  let commit := stx[6].isStrLit?.getD ""
  let blob := stx[8].isStrLit?.getD ""
  let actual := (← git #["rev-parse", s!"{commit}:{file}"]).trimAscii.toString
  unless actual.startsWith blob && blob.length ≥ 7 do
    throwErrorAt stx[8] s!"{doc}: {file} at {commit} is blob {actual}, not {blob}"
  let text := squash (← git #["show", s!"{commit}:{file}"])
  let mut n := 0
  for c in stx[9].getArgs do
    n := n + 1
    let id := c[1].getId
    if let some q := part c "quote" then
      let quote := squash (q[1].isStrLit?.getD "")
      unless (text.splitOn quote).length > 1 do
        throwErrorAt q s!"{doc} {id}: the quote is not in {file} at {commit}"
    let verdict := (c.getArgs.find? (·.getKind.toString.startsWith "Affidavit.DSL.affVerdict")).map
      (·[0].getAtomVal) |>.getD ""
    let states := (part c "states").map fun s => (⟨s[2]⟩ : Term)
    if let some p := part c "predicts" then
      unless (part c "falsified").isSome do
        throwErrorAt p s!"{doc} {id}: a prediction needs `falsified if ...`: what would break it"
    if let some a := part c "against" then
      for o in a[1].getSepArgs do
        discard <| liftTermElabM <| realizeGlobalConstNoOverloadWithInfo o
    if let some b := part c "by" then
      let thm := b[1]
      let name ← liftTermElabM <| realizeGlobalConstNoOverloadWithInfo thm
      let axs ← liftCoreM <| collectAxioms name
      if axs.contains ``sorryAx then
        throwErrorAt thm s!"{doc} {id}: {name} uses sorry; a contract is fulfilled only by a proof"
      if let some s := states then
        let proof : Term := ⟨mkIdent name⟩
        elabCommand (← `(example : $s := $proof))
    else if states.isSome && verdict != "open" && verdict != "notProvable" then
      throwErrorAt c s!"{doc} {id}: it states a proposition and is {verdict}, but names no proof (`by ...`)"

    if let some k := part c "check" then
      for t in k[2].getSepArgs do
        let t : Term := ⟨t⟩
        elabCommand (← `(example : $t := by decide))
  let mut quotes := 0
  for c in stx[9].getArgs do
    if (part c "quote").isSome then quotes := quotes + 1
  logInfo m!"{doc}: {n} claims, {quotes} quotes found; {file} frozen at {commit}"

end Affidavit.DSL
