/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Lean
import Affidavits.Templates
import Tools.CycParse

/-!
# Affidavits as Lean: the `.aff` language (ISS-141; Me/chats 20261118_215825, "well, they are Affidavits")

An affidavit is Sherlock's evidence about one frozen version of a document: the commit, the git blob, and its
claims, each with the document's own words, the finding, the verdict and what proves it. It lives beside the
document (`paper/soma/the-tensor/the-tensor.aff` beside `the-tensor.md`), never inside it: an edit to the
document would change the version it freezes. The originals are git's: `git show commit:file`.

An affidavit is three things checked together (the author, 10 Dec: "an affidavit based on formal logic, no?
(actually...better...)"): a proof (each claim a judgement: `states [p]` the proposition, `by thm` its proof, Lean's
kernel checks `thm : p`; `notProvable` is "not derivable from these premises", never "false"); provenance (the
frozen blob and the quotes bind it to one exact text, which logic alone never does); and a falsifier (`predicts`
must say what would break it and be held `against` an observation). The labels say where the logic stops: `[K]` the
kernel's alone, `[D]` under stated premises (OpenCyc and a chosen mapping), `[I]` a reading, `[S]` sourced.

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

The same claim in symbols, which are sugar (the author, 10 Dec: "some folk hate symbols, some swear by it"): each
spelling parses to the same node, a file may mix them, and `sherlock/report/Affidavits.lean` writes every affidavit
this way (bld/sherlock/aff-symbolic/), each a `.aff` that checks to the same record.

```
affidavit "the-tensor" "The Tensor" document "P8"
  ⟸ "paper/soma/the-tensor/the-tensor.md" @ "8c042e1d" # "…"
  claim A4 ❝"THRESHOLD EVENTS: 2  (at t = 0.52 and t = 0.71)"❞ ¶ 197, 222, 653 ⟨arith⟩
    ⊨ [Affidavit.TheTensor.Score.L7 10 < 1000 ∧ Affidavit.TheTensor.Score.PV7 10 > 8500]
    ∵ "the condition holds at 0.70 and 0.71 and fails on [0.72, 0.8]"
    ✓ ⊢ Affidavit.TheTensor.Score.threshold2_holds_at_071 [K]
    template "lt" ["0.70", "0.72"]
    ≔ ["P8-ThresholdEvents" ↦ "2"]
    ↻ "9 Dec (87a7a77f; it read 0.74)"
```

| keyword | symbol | | keyword | symbol |
|---|---|---|---|---|
| `source` `frozen` `blob` | `⟸` `@` `#` | | `confirmed` `contradicted` `consistent` | `✓` `✗` `◇` |
| `quote "…"` | `❝"…"❞` | | `notProvable` `unclear` `open` | `⊬` `?` `○` |
| `lines [1, 2]` | `¶ 1, 2` | | `by` | `⊢` |
| `kind internalCount` … | `⟨count⟩` `⟨arith⟩` `⟨dup⟩` `⟨unit⟩` `⟨cross⟩` `⟨cyc⟩` `⟨slip⟩` `⟨ledger⟩` | | `label kernelVerified` … | `[K]` `[D]` `[I]` `[S]` |
| `reading Mt` | `⟦Mt⟧` | | `check [p]` | `⊩ [p]` |
| `formal "…"` | `⌜"…"⌝` | | `values [q ↦ v]` | `≔ [q ↦ v]` |
| `states [p]` | `⊨ [p]` | | `fixed "…"` | `↻ "…"` |
| `predicts` `falsified if` `against` | `⇝` `↯` `⟂` | | `reported` `disposition "…"` | `⚑` `⋯ "…"` |
| `finding "…"` | `∵ "…"` | | | |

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
  `registry/concepts`), claim ids are unique, an equation has its `twin`;
- `written "…"` says who wrote it and from what; `attested "Alistair Johnson" on "2026-12-…"` is the author's own
  signature, and the language accepts no other name;
- a formal sentence is one CycL form (read by `Tools/CycParse`, stored as its conjuncts), and every constant in it
  or in a mapping is OpenCyc's (NextKB's index, `bld/sherlock/kb-index-lean.json`, written by `lake exe kbindex`)
  or one the affidavit coins (`constants [...]`).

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
  /-- The formal sentence, read (`Tools/CycParse`): its conjuncts, each a predicate and its arguments. -/
  sentences : List (List String) := []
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
  /-- The constants the affidavit coins (the document's own: `TheRiverFilm-River`); every other constant in a formal
      sentence or a mapping is OpenCyc's. -/
  constants : List String := []
  /-- The Lean files the affidavit rests on. -/
  leanFiles : List String := []
  /-- Who wrote the affidavit, and from what (provenance). -/
  written : Option String := none
  /-- The author's attestation: his name and the date he read and signed it; a machine never attests. -/
  attested : Option (String × String) := none
  equations : List Equation := []
  claims : List Claim := []
  deriving ToJson, Inhabited

/-- Every affidavit elaborated in this environment or the modules it imports. -/
initialize records : SimplePersistentEnvExtension Record (Array Record) ←
  registerSimplePersistentEnvExtension {
    addEntryFn := Array.push
    addImportedFn := fun mods => mods.foldl (· ++ ·) #[] }

/-- The programme's author: the only one who attests an affidavit (H-AL's review, 9 Dec: "the human authorship
    attestation in each `.aff`"). -/
def author : String := "Alistair Johnson"

def kinds : List String := ["internal-count", "internal-arithmetic", "internal-duplicate-mismatch", "internal-unit",
  "cross-paper", "opencyc-typing", "opencyc-slip", "ledger"]
def labels : List String := ["kernel-verified", "derived-under-assumptions", "interpretive", "sourced"]

/-! ## The language -/

-- the symbols are sugar (the author, 10 Dec 00:37: "some folk hate symbols, some swear by it"): each spelling
-- parses to the same node, and a file may mix them. One rule, not a category: in a category declared with
-- `behavior := symbol` (which the words need), Lean adds no token for a symbol like `✓`.
syntax affVerdict := &"confirmed" <|> &"contradicted" <|> &"consistent" <|> &"notProvable" <|> &"unclear" <|>
  &"open" <|> "✓" <|> "✗" <|> "◇" <|> "⊬" <|> "?" <|> "○"

syntax affPair := str " ↦ " str
syntax affTemplate := &"template" str "[" str,* "]"
syntax affLevels := &"levels" "[" str,* "]"
syntax affConcepts := &"concepts" "[" str,* "]"
syntax affQuote := (&"quote" str) <|> ("❝" str "❞")
syntax affLines := (&"lines" "[" num,* "]") <|> ("¶" num,+)
syntax affKind := (&"kind" ident) <|> "⟨count⟩" <|> "⟨arith⟩" <|> "⟨dup⟩" <|> "⟨unit⟩" <|> "⟨cross⟩" <|> "⟨cyc⟩" <|>
  "⟨slip⟩" <|> "⟨ledger⟩"
syntax affReading := (&"reading" ident) <|> ("⟦" ident "⟧")
syntax affMapping := &"mapping" "[" affPair,* "]"
syntax affFormal := (&"formal" str) <|> ("⌜" str "⌝")
syntax affStates := (&"states" <|> "⊨") "[" term "]"
syntax affPredicts := (&"predicts" <|> "⇝") str
syntax affFalsified := (&"falsified" " if " str) <|> ("↯" str)
syntax affAgainst := (&"against" <|> "⟂") ident,+
syntax affFinding := (&"finding" <|> "∵") str
syntax affBy := (" by " <|> "⊢") ident
syntax affLabel := (&"label" ident) <|> "[K]" <|> "[D]" <|> "[I]" <|> "[S]"
syntax affLedger := &"ledger" (str)?
syntax affCheck := (&"check" <|> "⊩") "[" term,* "]"
syntax affValues := (&"values" <|> "≔") "[" affPair,* "]"
syntax affDisposition := (&"fixed" str) <|> ("↻" str) <|> &"reported" <|> "⚑" <|> (&"disposition" str) <|> ("⋯" str)
syntax affClaim := &"claim" ident (affLevels)? (affConcepts)? (affQuote)? (affLines)? (affKind)? (affReading)?
  (affMapping)? (affFormal)? (affStates)? (affPredicts)? (affFalsified)? (affAgainst)? (affFinding)? affVerdict
  (affBy)? (affLabel)? (affLedger)? (affCheck)? affTemplate* (affValues)? (affDisposition)?

syntax affEquation := &"equation" ident &"quote" str &"lines" "[" num,* "]" (&"cites" str)? (&"twin" str)?
  (&"given" "[" affPair,* "]")? (&"expect" str)? (&"tolerance" str)? (&"note" str)?
syntax affSource := (&"repo" str)? (&"source" <|> "⟸") str (&"frozen" <|> "@") str (&"blob" <|> "#") str

syntax (name := affidavitCmd) "affidavit " str str (&"document" str)? (affSource)?
  (&"exhibits" "[" affPair,* "]")? (&"microtheories" "[" affPair,* "]")? (&"symbols" "[" affPair,* "]")?
  (&"constants" "[" str,* "]")? (&"lean" "[" str,* "]")? (&"written" str)? (&"attested" str &"on" str)?
  affEquation* affClaim* : command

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

/-- The node of kind `k` under `c` (not entering a nested claim or equation). -/
partial def findKind (c : Syntax) (k : SyntaxNodeKind) : Option Syntax :=
  c.getArgs.findSome? fun a =>
    if a.isOfKind k then some a
    else if a.isOfKind ``affClaim || a.isOfKind ``affEquation then none
    else findKind a k

/-- Every node of kind `k` under `c` (not entering a nested claim or equation). -/
partial def allKind (c : Syntax) (k : SyntaxNodeKind) : Array Syntax :=
  c.getArgs.foldl (init := #[]) fun acc a =>
    if a.isOfKind k then acc.push a
    else if a.isOfKind ``affClaim || a.isOfKind ``affEquation then acc
    else acc ++ allKind a k

/-- The string literals under a node, in order. -/
partial def strsIn (s : Syntax) : List String :=
  match s.isStrLit? with
  | some v => [v]
  | none => s.getArgs.toList.flatMap strsIn

partial def numsIn (s : Syntax) : List Nat :=
  match s.isNatLit? with
  | some v => [v]
  | none => s.getArgs.toList.flatMap numsIn

partial def identsIn (s : Syntax) : List Syntax :=
  if s.isIdent then [s] else s.getArgs.toList.flatMap identsIn

/-- The first token under a node: its keyword or symbol. -/
partial def firstAtom (s : Syntax) : String :=
  if s.isAtom then s.getAtomVal.trimAscii.toString
  else match s.getArgs.toList.filter (fun a => !a.isMissing) with
    | a :: _ => firstAtom a
    | [] => ""

def pairsIn (s : Syntax) : List (String × String) :=
  (allKind s ``affPair).toList.map fun a => (strOf a[0], strOf a[2])

/-- The syntax after the `[` of a node (`states [p]`, `check [p, q]`). -/
def afterBracket (s : Syntax) : Syntax := Id.run do
  let args := s.getArgs
  for i in [0:args.size] do
    if args[i]!.isAtom && args[i]!.getAtomVal == "[" then return args[i + 1]!
  return Syntax.missing

def verdictName (a : String) : String := match a with
  | "✓" => "confirmed" | "✗" => "contradicted" | "◇" => "consistent" | "⊬" => "notProvable"
  | "?" => "unclear" | "○" => "open" | v => v

def kindName (s : Syntax) : String := match identsIn s with
  | i :: _ => kebab i.getId.toString
  | [] => match firstAtom s with
    | "⟨count⟩" => "internal-count" | "⟨arith⟩" => "internal-arithmetic"
    | "⟨dup⟩" => "internal-duplicate-mismatch" | "⟨unit⟩" => "internal-unit" | "⟨cross⟩" => "cross-paper"
    | "⟨cyc⟩" => "opencyc-typing" | "⟨slip⟩" => "opencyc-slip" | "⟨ledger⟩" => "ledger" | a => a

def labelName (s : Syntax) : String := match identsIn s with
  | i :: _ => kebab i.getId.toString
  | [] => match firstAtom s with
    | "[K]" => "kernel-verified" | "[D]" => "derived-under-assumptions" | "[I]" => "interpretive"
    | "[S]" => "sourced" | a => a

partial def sexprText : OpenCycGen.SExpr → String
  | .atom s => s
  | .str s => s!"\"{s}\""
  | .list xs => "(" ++ " ".intercalate (xs.toList.map sexprText) ++ ")"

/-- The constants of a CycL form (not its variables, numbers or strings). -/
partial def sexprConstants : OpenCycGen.SExpr → List String
  | .atom s => if s.startsWith "?" || (s.toList.headD ' ').isDigit || s.startsWith "-" then [] else [s]
  | .str _ => []
  | .list xs => xs.toList.flatMap sexprConstants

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
    | some f =>
      let dot := f.toList.reverse.findIdx? (· == '.')
      let slash := f.toList.reverse.findIdx? (· == '/')
      let stem := match dot, slash with
        | some d, some sl => if d < sl then String.ofList (f.toList.take (f.length - (d + 1))) else f
        | some d, none => String.ofList (f.toList.take (f.length - (d + 1)))
        | none, _ => f
      (r.repo.map (s!"../{·}/")).getD "" ++ stem ++ ".aff"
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
  r := { r with written := (part stx "written").map (strOf ·[1]) }
  if let some a := part stx "attested" then
    unless strOf a[1] == author do
      throwErrorAt a s!"{id}: only the author attests an affidavit ({author}), not {strOf a[1]}"
    r := { r with attested := some (strOf a[1], strOf a[3]) }
  let coined := strs (part stx "constants")
  r := { r with constants := coined }
  let mut kb : Option String := none
  -- the programme's own constants (TTheoryVocabularyMt: TTLib/Concepts/Vocabulary.lean, exported by `make ttlib`)
  let mut vocab : Option String := none
  for e in stx[12].getArgs do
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
  let claimStx := stx[13].getArgs
  let mut seen : List String := []
  let mut quotes := 0
  for c in claimStx do
    let cid := c[1].getId.toString
    if seen.contains cid then throwErrorAt c[1] s!"{id} {cid}: a second claim with this id"
    seen := cid :: seen
    let need (k : SyntaxNodeKind) (what : String) : CommandElabM Syntax := do
      let some p := findKind c k | throwErrorAt c s!"{id} {cid}: no `{what}`"
      pure p
    let qStx ← need ``affQuote "quote"
    let q := (strsIn qStx).headD ""
    unless found q do throwErrorAt qStx s!"{id} {cid}: the quote is not in the frozen source"
    quotes := quotes + 1
    let lsStx ← need ``affLines "lines"
    let ls := numsIn lsStx
    unless inRange ls do throwErrorAt lsStx s!"{id} {cid}: a line is outside the source ({nlines} lines)"
    let kStx ← need ``affKind "kind"
    let kind := kindName kStx
    unless kinds.contains kind do throwErrorAt kStx s!"{id} {cid}: the kind {kind} is not one of {kinds}"
    let lStx ← need ``affLabel "label"
    let label := labelName lStx
    unless labels.contains label do throwErrorAt lStx s!"{id} {cid}: the label {label} is not one of {labels}"
    let verdictStx := (findKind c ``affVerdict).getD c
    let verdict := verdictName (firstAtom verdictStx)
    let mapping := ((findKind c ``affMapping).map pairsIn).getD []
    let formalStx := findKind c ``affFormal
    let formal := formalStx.map fun f => (strsIn f).headD ""
    let mut sentences : List (List String) := []
    -- the formal sentence and the mapping in OpenCyc's vocabulary (ISS-141 (d)): read as CycL, every constant
    -- OpenCyc's (NextKB's index, written in Lean by `lake exe kbindex`) or one the affidavit coins
    let mut used : List (String × Syntax) := mapping.map fun (_, v) => (v, (findKind c ``affMapping).getD c)
    if let (some f, some fs) := (formal, formalStx) then
      let forms := OpenCycGen.parse f.toUTF8
      let some (OpenCycGen.SExpr.list xs) := (forms[0]? : Option OpenCycGen.SExpr) | throwErrorAt fs s!"{id} {cid}: the formal sentence is not a CycL form"
      unless forms.size == 1 do throwErrorAt fs s!"{id} {cid}: the formal sentence is more than one form"
      let conjuncts := match xs.toList with
        | OpenCycGen.SExpr.atom "and" :: rest => rest
        | _ => [OpenCycGen.SExpr.list xs]
      sentences := conjuncts.map fun
        | OpenCycGen.SExpr.list ys => ys.toList.map sexprText
        | e => [sexprText e]
      used := used ++ (sexprConstants (OpenCycGen.SExpr.list xs)).map (·, fs)
    for (k, pos) in used do
      unless coined.contains k do
        if kb.isNone then
          unless ← System.FilePath.pathExists "bld/sherlock/kb-index-lean.json" do
            throwErrorAt pos s!"{id} {cid}: OpenCyc's index is not built: make -C sherlock semtrans-check"
          kb := some (← IO.FS.readFile "bld/sherlock/kb-index-lean.json")
        unless ((kb.getD "").splitOn s!"\"{k}\"").length > 1 do
          if vocab.isNone then
            vocab := some ((← (IO.FS.readFile "TTLib/data/vocabulary.json").toBaseIO).toOption.getD "")
          unless ((vocab.getD "").splitOn s!"\"name\": \"{k}\"").length > 1 do
            throwErrorAt pos s!"{id} {cid}: {k} is not an OpenCyc constant, nor the programme's own (TTheoryVocabularyMt), \
              nor one this affidavit coins (`constants`)"
    for (k, field) in [(``affLevels, "levels"), (``affConcepts, "concepts")] do
      if let some n := findKind c k then
        for x in strsIn n do
          unless ← System.FilePath.pathExists s!"registry/{field}/{x}.yaml" do
            throwErrorAt n s!"{id} {cid}: no {field} {x} (registry/{field})"
    let p := findKind c ``affPredicts
    if let some p := p then
      unless (findKind c ``affFalsified).isSome do
        throwErrorAt p s!"{id} {cid}: a prediction needs `falsified if ...` (↯): what would break it"
    let mut against : List String := []
    if let some a := findKind c ``affAgainst then
      for o in identsIn a do
        let n ← liftTermElabM <| realizeGlobalConstNoOverloadWithInfo o
        against := against ++ [n.toString]
    let statesStx := (findKind c ``affStates).map fun s => (⟨afterBracket s⟩ : Term)
    let mut lean : Option String := none
    if let some b := findKind c ``affBy then
      let some thm := (identsIn b).head? | throwErrorAt b s!"{id} {cid}: `by` names no theorem"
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
    if let some k := findKind c ``affCheck then
      for t in (afterBracket k).getSepArgs do
        let t : Term := ⟨t⟩
        elabCommand (← `(example : $t := by decide))
        checks := checks ++ [toString t.raw.prettyPrint]
    let mut templates : List Check := []
    let docName := Name.mkStr `Sherlock.Check (id.replace "-" "_")
    for t in allKind c ``affTemplate do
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
    let valuesStx := findKind c ``affValues
    let values := ((valuesStx.map pairsIn).getD []).map fun (qn, v) => ({ quantity := qn, value := v } : Value)
    for v in values do
      if (parseQ v.value).isNone then
        throwErrorAt (valuesStx.getD c) s!"{id} {cid}: the value {v.value} of {v.quantity} is not a number"
    let ledger := (findKind c ``affLedger).map fun l => (strsIn l).headD ""
    if lean.isNone && checks.isEmpty && templates.isEmpty && ledger.isNone &&
        !["notProvable", "open", "unclear"].contains verdict then
      throwErrorAt verdictStx s!"{id} {cid}: a {verdict} finding with no proof: no `by`, `check`, `template` or `ledger`"
    let disposition := (findKind c ``affDisposition).map fun d =>
      match firstAtom d with
      | "fixed" | "↻" => ("fixed " ++ (strsIn d).headD "").trimAscii.toString
      | "reported" | "⚑" => "reported"
      | _ => (strsIn d).headD ""
    let fStx ← need ``affFinding "finding"
    r := { r with claims := r.claims ++ [{
      id := cid, levels := ((findKind c ``affLevels).map strsIn).getD [],
      concepts := ((findKind c ``affConcepts).map strsIn).getD [], quote := q, lines := ls, kind,
      reading := (findKind c ``affReading).bind fun n => (identsIn n).head?.map (·.getId.toString),
      mapping, formal, sentences, states := statesStx.map (toString ·.raw.prettyPrint),
      predicts := p.map fun n => (strsIn n).headD "",
      falsifiedIf := (findKind c ``affFalsified).map fun n => (strsIn n).headD "", against,
      finding := (strsIn fStx).headD "", verdict := kebab verdict, lean, label, ledger, checks, templates,
      values, disposition }] }
  modifyEnv (records.addEntry · r)
  let frozen := match r.file with | some f => s!"; {f} frozen at {r.commit.getD ""}" | none => ""
  logInfo m!"{id}: {r.claims.length} claims, {quotes} quotes found{frozen}"

end Affidavit.DSL
