/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Lean
import Affidavits.Templates

/-!
# Affidavits as Lean: the `.aff` language (ISS-141; Me/chats 20261118_215825, "well, they are Affidavits")

An affidavit is Sherlock's evidence about one frozen version of a document: the commit, the git blob, and its
claims, each with the document's own words, the finding, the verdict and what proves it. It lives beside the
document (`paper/soma/the-tensor/the-tensor.aff` beside `the-tensor.md`), never inside it: an edit to the
document would change the version it freezes. The originals are git's: `git show commit:file`.

```
affidavit "the-tensor" "The Tensor" document "P8"
  source "paper/soma/the-tensor/the-tensor.md" frozen "8c042e1d" blob "…"
  claim A4
    quote "THRESHOLD EVENTS: 2  (at t = 0.52 and t = 0.71)" lines [197, 222, 653] kind internalArithmetic
    states [Affidavit.TheTensor.Score.L7 10 < 1000 ∧ Affidavit.TheTensor.Score.PV7 10 > 8500]
    finding "the condition holds at 0.70 and 0.71 and fails on [0.72, 0.8]"
    confirmed by Affidavit.TheTensor.Score.threshold2_holds_at_071 label kernelVerified
    template "lt" ["0.70", "0.72"]
    values ["P8-ThresholdEvents" ↦ "2"]
    fixed "9 Dec (87a7a77f; it read 0.74)"
```

Elaborating it checks, in Lean:
- the frozen version is the named git blob (`repo "Dist"` for a sibling repository's file); every quote is in
  it, and every line number inside it;
- every theorem cited (`by`) exists and rests on no `sorry`; `states [p]` is exactly what that theorem proves (the
  contract: a claim may be written first, `open`, and its Lean after); a confirmed, consistent or contradicted
  finding names its proof: a theorem, a `check`, a `template` or a `ledger`;
- every `check [...]` holds by `decide`; every `template` (`Affidavits/Templates.lean`) holds on its numbers, added
  as a kernel-checked theorem `Sherlock.Check.<id>.<claim>_<k>`;
- a `predicts` says what would break it (`falsified if`), and every observation it is held `against` exists (TTLib);
- kinds and labels are Sherlock's, values are numbers, levels and concepts exist (`registry/levels`,
  `registry/concepts`), claim ids are unique, a formal form's brackets balance, an equation has its `twin`.

Each affidavit is then a typed `Record` in the environment (`records`): `make -C sherlock aff` builds every `.aff`
(U's and Dist's) as a module of `AffDocs`, and `sherlock/report/Affidavits.lean` reads them all (the reports,
the values across documents, the mind palace, `bld/usc/affidavits.json` for the viewers).
-/

namespace Affidavit.DSL

open Lean Elab Command Meta

/-! ## The records -/

structure Check where
  template : String
  args : List String
  deriving ToJson, Inhabited

structure Value where
  quantity : String
  value : String
  deriving ToJson, Inhabited

structure Claim where
  id : String
  levels : List String := []
  concepts : List String := []
  quote : String
  lines : List Nat
  kind : String
  reading : Option String := none
  mapping : List (String × String) := []
  formal : Option String := none
  states : Option String := none
  predicts : Option String := none
  falsifiedIf : Option String := none
  against : List String := []
  finding : String
  verdict : String
  lean : Option String := none
  label : String
  /-- The ledger the claim is decided by; `some ""` when the claim is the ledger's own (no file). -/
  ledger : Option String := none
  checks : List String := []
  templates : List Check := []
  values : List Value := []
  disposition : Option String := none
  deriving ToJson, Inhabited

structure Equation where
  id : String
  quote : String
  lines : List Nat
  cites : Option String := none
  twin : String
  given : List (String × String) := []
  expect : Option String := none
  tolerance : Option String := none
  note : Option String := none
  deriving ToJson, Inhabited

structure Record where
  id : String
  /-- The .aff itself, from U's root: beside its source (`x.md` to `x.aff`), or `sherlock/Affidavits/<id>.aff`. -/
  aff : String := ""
  document : Option String := none
  title : String
  repo : Option String := none
  file : Option String := none
  commit : Option String := none
  blob : Option String := none
  exhibits : List (String × String) := []
  microtheories : List (String × String) := []
  symbols : List (String × String) := []
  /-- The Lean files the affidavit rests on. -/
  leanFiles : List String := []
  equations : List Equation := []
  claims : List Claim := []
  deriving ToJson, Inhabited

/-- Every affidavit elaborated in this environment or the modules it imports. -/
initialize records : SimplePersistentEnvExtension Record (Array Record) ←
  registerSimplePersistentEnvExtension {
    addEntryFn := Array.push
    addImportedFn := fun mods => mods.foldl (· ++ ·) #[] }

def kinds : List String := ["internal-count", "internal-arithmetic", "internal-duplicate-mismatch", "internal-unit",
  "cross-paper", "opencyc-typing", "opencyc-slip", "ledger"]
def labels : List String := ["kernel-verified", "derived-under-assumptions", "interpretive", "sourced"]

/-! ## The language -/

declare_syntax_cat affVerdict (behavior := symbol)
syntax &"confirmed" : affVerdict
syntax &"contradicted" : affVerdict
syntax &"consistent" : affVerdict
syntax &"notProvable" : affVerdict
syntax &"unclear" : affVerdict
syntax &"open" : affVerdict

syntax affPair := str " ↦ " str
syntax affTemplate := &"template" str "[" str,* "]"
syntax affClaim := &"claim" ident
  (&"levels" "[" str,* "]")? (&"concepts" "[" str,* "]")?
  (&"quote" str)? (&"lines" "[" num,* "]")? (&"kind" ident)? (&"reading" ident)? (&"mapping" "[" affPair,* "]")?
  (&"formal" str)?
  (&"states" "[" term "]")? (&"predicts" str)? (&"falsified" " if " str)? (&"against" ident,+)?
  (&"finding" str)? affVerdict (" by " ident)? (&"label" ident)? (&"ledger" (str)?)?
  (&"check" "[" term,* "]")? affTemplate* (&"values" "[" affPair,* "]")?
  (&"fixed" str)? (&"reported")? (&"disposition" str)?

syntax affEquation := &"equation" ident &"quote" str &"lines" "[" num,* "]" (&"cites" str)? (&"twin" str)?
  (&"given" "[" affPair,* "]")? (&"expect" str)? (&"tolerance" str)? (&"note" str)?
syntax affSource := (&"repo" str)? &"source" str &"frozen" str &"blob" str

syntax (name := affidavitCmd) "affidavit " str str (&"document" str)? (affSource)?
  (&"exhibits" "[" affPair,* "]")? (&"microtheories" "[" affPair,* "]")? (&"symbols" "[" affPair,* "]")?
  (&"lean" "[" str,* "]")? affEquation* affClaim* : command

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

def git (dir : Option String) (args : Array String) : IO String := do
  let args := match dir with | some d => #["-C", d] ++ args | none => args
  let out ← IO.Process.output { cmd := "git", args }
  if out.exitCode != 0 then throw <| IO.userError s!"git {" ".intercalate args.toList}: {out.stderr.trimAscii.toString}"
  return out.stdout

/-- Every node under `c` (not entering a nested claim or equation) whose first token is the keyword `kw`. -/
partial def parts (c : Syntax) (kw : String) : Array Syntax :=
  c.getArgs.foldl (init := #[]) fun acc a =>
    if a.getNumArgs > 0 && a[0].isAtom && a[0].getAtomVal.trimAscii.toString == kw then acc.push a
    else if a.isOfKind ``affClaim || a.isOfKind ``affEquation then acc
    else acc ++ parts a kw

def part (c : Syntax) (kw : String) : Option Syntax := (parts c kw)[0]?

def strOf (s : Syntax) : String := s.isStrLit?.getD ""

def strs (p : Option Syntax) : List String := match p with
  | some l => (l[2].getSepArgs.map strOf).toList
  | none => []

def nums (p : Option Syntax) : List Nat := match p with
  | some l => (l[2].getSepArgs.map (·.isNatLit?.getD 0)).toList
  | none => []

def pairs (p : Option Syntax) : List (String × String) := match p with
  | some l => (l[2].getSepArgs.map fun a => (strOf a[0], strOf a[2])).toList
  | none => []

/-- camelCase to kebab-case (`internalCount` to `internal-count`), as Sherlock writes kinds, labels, verdicts. -/
def kebab (s : String) : String :=
  s.foldl (fun acc c => if c.isUpper then acc ++ "-" ++ c.toLower.toString else acc.push c) ""

/-- A number as written ("-0.226", "7/11", "1e5", "6.19e34", "1.4e-5") as an exact rational. -/
def parseQ (s : String) : Option Sherlock.Q := do
  let s := s.trimAscii.toString
  if let [n, d] := s.splitOn "/" then
    return (← n.trimAscii.toString.toInt?, ← d.trimAscii.toString.toInt?)
  let (mant, ex) ← match s.splitOn "e" with
    | [m] => some (m, (0 : Int))
    | [m, e] => do pure (m, ← (if e.startsWith "+" then String.ofList (e.toList.drop 1) else e).toInt?)
    | _ => none
  let neg := mant.startsWith "-"
  let mant := if neg then String.ofList (mant.toList.drop 1) else mant
  let (ip, fp) ← match mant.splitOn "." with
    | [i] => some (i, "")
    | [i, f] => some (i, f)
    | _ => none
  let digits ← (ip ++ fp).toNat?
  let scale : Int := ex - fp.length
  let num : Int := if neg then -(digits : Int) else digits
  if scale ≥ 0 then return (num * 10 ^ scale.toNat, 1) else return (num, 10 ^ (-scale).toNat)

/-- Add `holds template args = true` as a kernel-checked theorem. -/
def addTemplate (name : Name) (tmpl : String) (args : List Sherlock.Q) : CommandElabM Unit := do
  let lhs := mkApp2 (mkConst ``Sherlock.holds) (toExpr tmpl) (toExpr args)
  let prop := mkApp3 (mkConst ``Eq [Level.one]) (mkConst ``Bool) lhs (mkConst ``Bool.true)
  let proof ← liftTermElabM <| mkDecideProof prop
  liftCoreM <| addDecl <| .thmDecl { name, levelParams := [], type := prop, value := proof }

@[command_elab affidavitCmd] def elabAffidavit : CommandElab := fun stx => do
  let id := strOf stx[1]
  let mut r : Record := { id, title := strOf stx[2], document := (part stx "document").map (strOf ·[1]) }
  let mut text : Option String := none
  let mut nlines := 0
  if let some src := stx[4].getOptional? then
    let repo := if src[0].getNumArgs > 1 then some (strOf src[0][1]) else none
    let file := strOf src[2]
    let commit := strOf src[4]
    let blob := strOf src[6]
    let dir := repo.map (s!"../{·}")
    let actual := (← git dir #["rev-parse", s!"{commit}:{file}"]).trimAscii.toString
    unless actual.startsWith blob && blob.length ≥ 7 do
      throwErrorAt src[6] s!"{id}: {file} at {commit} is blob {actual}, not {blob}"
    let raw ← git dir #["show", s!"{commit}:{file}"]
    nlines := (raw.splitOn "\n").length
    text := some (squash raw)
    r := { r with repo, file, commit, blob }
  let found (q : String) : Bool := match text with
    | some t => (t.splitOn (squash q)).length > 1
    | none => true
  let inRange (ls : List Nat) : Bool := text.isNone || ls.all (fun n => 1 ≤ n && n ≤ nlines)
  let affPath : String := match r.file with
    | some f => (r.repo.map (s!"../{·}/")).getD "" ++ ((System.FilePath.mk f).withExtension "aff").toString
    | none => s!"sherlock/Affidavits/{id}.aff"
  unless ← System.FilePath.pathExists affPath do
    throwErrorAt stx s!"{id}: an affidavit lives beside its source, as {affPath}"
  unless ((← IO.FS.readFile affPath).splitOn s!"affidavit \"{id}\"").length > 1 do
    throwErrorAt stx s!"{id}: {affPath} is another affidavit"
  r := { r with aff := affPath }
  r := { r with exhibits := pairs (part stx "exhibits"), microtheories := pairs (part stx "microtheories"),
                symbols := pairs (part stx "symbols") }
  for f in strs (part stx "lean") do
    unless ← System.FilePath.pathExists f do throwErrorAt stx s!"{id}: no Lean file {f}"
  r := { r with leanFiles := strs (part stx "lean") }
  for e in stx[9].getArgs do
    let eid := e[1].getId.toString
    let q := strOf e[3]
    unless found q do throwErrorAt e[3] s!"{id} equation {eid}: the quote is not in the frozen source"
    let ls := (e[6].getSepArgs.map (·.isNatLit?.getD 0)).toList
    unless inRange ls do throwErrorAt e[6] s!"{id} equation {eid}: a line is outside the source ({nlines} lines)"
    let some tw := (part e "twin").map (strOf ·[1])
      | throwErrorAt e s!"{id} equation {eid}: no twin (the equation as the units check reads it)"
    r := { r with equations := r.equations ++ [{
      id := eid, quote := q, lines := ls, twin := tw, cites := (part e "cites").map (strOf ·[1]),
      given := pairs (part e "given"), expect := (part e "expect").map (strOf ·[1]),
      tolerance := (part e "tolerance").map (strOf ·[1]), note := (part e "note").map (strOf ·[1]) }] }
  let claimStx := stx[10].getArgs
  let mut seen : List String := []
  let mut quotes := 0
  for c in claimStx do
    let cid := c[1].getId.toString
    if seen.contains cid then throwErrorAt c[1] s!"{id} {cid}: a second claim with this id"
    seen := cid :: seen
    let need (kw : String) : CommandElabM Syntax := do
      let some p := part c kw | throwErrorAt c s!"{id} {cid}: no `{kw}`"
      pure p
    let q := strOf (← need "quote")[1]
    unless found q do throwErrorAt (← need "quote") s!"{id} {cid}: the quote is not in the frozen source"
    quotes := quotes + 1
    let ls := nums (part c "lines")
    unless inRange ls do throwErrorAt (← need "lines") s!"{id} {cid}: a line is outside the source ({nlines} lines)"
    let kind := kebab (← need "kind")[1].getId.toString
    unless kinds.contains kind do throwErrorAt (← need "kind") s!"{id} {cid}: the kind {kind} is not one of {kinds}"
    let label := kebab (← need "label")[1].getId.toString
    unless labels.contains label do
      throwErrorAt (← need "label") s!"{id} {cid}: the label {label} is not one of {labels}"
    let verdictStx := (c.getArgs.find? (·.getKind.toString.startsWith "Affidavit.DSL.affVerdict")).getD c
    let verdict := verdictStx[0].getAtomVal
    let formal := (part c "formal").map (strOf ·[1])
    if let some f := formal then
      unless (f.toList.filter (· == '(')).length == (f.toList.filter (· == ')')).length do
        throwErrorAt (← need "formal") s!"{id} {cid}: the formal form's brackets do not balance"
    for (field, folder) in [("levels", "levels"), ("concepts", "concepts")] do
      for x in strs (part c field) do
        unless ← System.FilePath.pathExists s!"registry/{folder}/{x}.yaml" do
          throwErrorAt (← need field) s!"{id} {cid}: no {field} {x} (registry/{folder})"
    let p := part c "predicts"
    if let some p := p then
      unless (part c "falsified").isSome do
        throwErrorAt p s!"{id} {cid}: a prediction needs `falsified if ...`: what would break it"
    let mut against : List String := []
    if let some a := part c "against" then
      for o in a[1].getSepArgs do
        let n ← liftTermElabM <| realizeGlobalConstNoOverloadWithInfo o
        against := against ++ [n.toString]
    let statesStx := (part c "states").map fun s => (⟨s[2]⟩ : Term)
    let mut lean : Option String := none
    if let some b := part c "by" then
      let thm := b[1]
      let name ← liftTermElabM <| realizeGlobalConstNoOverloadWithInfo thm
      let axs ← liftCoreM <| collectAxioms name
      if axs.contains ``sorryAx then
        throwErrorAt thm s!"{id} {cid}: {name} uses sorry; a contract is fulfilled only by a proof"
      if let some s := statesStx then
        let proof : Term := ⟨mkIdent name⟩
        elabCommand (← `(example : $s := $proof))
      lean := some name.toString
    else if statesStx.isSome && verdict != "open" && verdict != "notProvable" then
      throwErrorAt c s!"{id} {cid}: it states a proposition and is {verdict}, but names no proof (`by ...`)"
    let mut checks : List String := []
    if let some k := part c "check" then
      for t in k[2].getSepArgs do
        let t : Term := ⟨t⟩
        elabCommand (← `(example : $t := by decide))
        checks := checks ++ [toString t.raw.prettyPrint]
    let mut templates : List Check := []
    let docName := Name.mkStr `Sherlock.Check (id.replace "-" "_")
    for t in parts c "template" do
      let name := strOf t[1]
      let raw := (t[3].getSepArgs.map strOf).toList
      let mut args : List Sherlock.Q := []
      for x in raw do
        match parseQ x with
        | some v => args := args ++ [v]
        | none => throwErrorAt t s!"{id} {cid}: cannot read the number {x}"
      unless Sherlock.holds name args do
        throwErrorAt t s!"{id} {cid}: the template {name} {raw} does not hold"
      addTemplate (Name.mkStr docName s!"{cid}_{templates.length}") name args
      templates := templates ++ [{ template := name, args := raw }]
    let values := (pairs (part c "values")).map fun (qn, v) => ({ quantity := qn, value := v } : Value)
    for v in values do
      if (parseQ v.value).isNone then
        throwErrorAt (← need "values") s!"{id} {cid}: the value {v.value} of {v.quantity} is not a number"
    let ledger := (part c "ledger").map fun l => (l[1].getOptional?.map strOf).getD ""
    if lean.isNone && checks.isEmpty && templates.isEmpty && ledger.isNone &&
        !["notProvable", "open", "unclear"].contains verdict then
      throwErrorAt verdictStx s!"{id} {cid}: a {verdict} finding with no proof: no `by`, `check`, `template` or `ledger`"
    let disposition :=
      if let some f := part c "fixed" then some (("fixed " ++ strOf f[1]).trimAscii.toString)
      else if (part c "reported").isSome then some "reported"
      else (part c "disposition").map (strOf ·[1])
    r := { r with claims := r.claims ++ [{
      id := cid, levels := strs (part c "levels"), concepts := strs (part c "concepts"), quote := q, lines := ls,
      kind, reading := (part c "reading").map (·[1].getId.toString), mapping := pairs (part c "mapping"), formal,
      states := statesStx.map (toString ·.raw.prettyPrint), predicts := p.map (strOf ·[1]),
      falsifiedIf := (part c "falsified").map (strOf ·[2]), against,
      finding := strOf (← need "finding")[1], verdict := kebab verdict, lean, label, ledger, checks, templates,
      values, disposition }] }
  modifyEnv (records.addEntry · r)
  let frozen := match r.file with | some f => s!"; {f} frozen at {r.commit.getD ""}" | none => ""
  logInfo m!"{id}: {r.claims.length} claims, {quotes} quotes found{frozen}"

end Affidavit.DSL
