/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Lean

/-!
# Low-level claims against the Lean (ISS-177, audits 1 and 2)

The author, 11 Dec 2026: "better bad news now than later ... these are low level claims". Reads what the papers name
(bld/sherlock/leancites.json, `sherlock/leancites.py`: every backticked paper/proofs declaration, its paragraph's
labels, its sentence's strong verbs), the axioms Lean computed for each declaration (bld/sherlock/towers.json, `make
-C sherlock towers`) and the model's claims and their states (bld/usc/model.json), and decides:

1. **Axioms against labels.** A declaration resting on one of the programme's own axioms or on a sorry, under every
   reading of its name, named in a paragraph labelled `kernel-verified` (and not also `derived-under-assumptions`), or
   in a sentence that calls it proved or verified in a paragraph that never says axiom, assumption, placeholder or
   open: a
   contradiction (the run fails). Where some reading of an ambiguous name is clean, a finding.
2. **Refuted or open claims called proved.** A sentence with a strong verb (proves, derives, shows, establishes,
   isomorphic, equivalent), not negated, naming a declaration the model ties to a refuted or open claim: a finding to
   read (a sentence may honestly report the refutation in other words).

`make -C sherlock lowlevel`; from U's root `lake env lean sherlock/report/LowLevel.lean`.
-/

open Lean

namespace LowLevel

structure Decl where
  name : String
  ownAxioms : List String
  sorry_ : Bool

structure Cite where
  doc : String
  line : Nat
  token : String
  names : List String
  labels : List String
  verbs : List String
  negated : Bool
  proved : Bool
  assumed : Bool
  sentence : String

def strs (j : Json) (k : String) : List String :=
  match j.getObjValAs? (Array Json) k with
  | .ok a => a.toList.filterMap fun x => (x.getStr?).toOption
  | .error _ => []

/-- Audit 2's findings already read, and why each is honest (11 Dec 2026): a finding read here is printed as read, not
    asked again; a new one is. Keyed by document, line and the name. -/
def reviewed : List (String × String) := [
  ("books/T-Theory/formal-mathematics/book-formal-mathematics.md:73 `W8ℝ`",
    "the matrix is defined and its Hermitian property proved; P24.holonomy is another statement that uses it"),
  ("books/T-Theory/formal-mathematics/book-formal-mathematics.md:183 `W8ℝ`",
    "as at line 73: `W8ℝ_isHermitian` is proved"),
  ("books/T-Theory/formal-mathematics/book-formal-mathematics.md:462 `W8ℝ`", "a plan (\"prove the residual bounds\"), not a claim")]

def readJson (path : String) : IO Json := do
  IO.ofExcept (Json.parse (← IO.FS.readFile path))

#eval show IO Unit from do
  let towers ← readJson "bld/sherlock/towers.json"
  let mut decls : Std.HashMap String Decl := {}
  for t in (← IO.ofExcept (towers.getObjValAs? (Array Json) "towers")) do
    for d in (← IO.ofExcept (t.getObjValAs? (Array Json) "declarations")) do
      let n ← IO.ofExcept (d.getObjValAs? String "name")
      decls := decls.insert n ⟨n, strs d "own_axioms", (d.getObjValAs? Bool "sorry").toOption.getD false⟩
  -- the model's claims: each declaration they rest on, with the claim's id and state
  let model ← readJson "bld/usc/model.json"
  let mut tied : Std.HashMap String (List (String × String)) := {}
  for c in (← IO.ofExcept (model.getObjValAs? (Array Json) "claims")) do
    let id := (c.getObjValAs? String "id").toOption.getD "?"
    let st := (c.getObjValAs? String "state").toOption.getD ""
    if st.startsWith "refuted" || st == "open" then
      for l in ((c.getObjValAs? (Array Json) "lean").toOption.getD #[]) do
        if let .ok n := l.getObjValAs? String "name" then
          tied := tied.insert n ((id, (st.splitOn " ").headD st) :: (tied.getD n []))
  let cites ← readJson "bld/sherlock/leancites.json"
  let mut fails : Array String := #[]
  let mut finds1 : Array String := #[]
  let mut finds2 : Array String := #[]
  let mut read2 : Array String := #[]
  let mut n := 0
  for j in (← IO.ofExcept cites.getArr?) do
    n := n + 1
    let c : Cite := ⟨(j.getObjValAs? String "doc").toOption.getD "", (j.getObjValAs? Nat "line").toOption.getD 0,
      (j.getObjValAs? String "token").toOption.getD "", strs j "names", strs j "labels", strs j "verbs",
      (j.getObjValAs? Bool "negated").toOption.getD false, (j.getObjValAs? Bool "proved").toOption.getD false,
      (j.getObjValAs? Bool "assumed").toOption.getD false, (j.getObjValAs? String "sentence").toOption.getD ""⟩
    let at_ := s!"{c.doc}:{c.line} `{c.token}`"
    let ds := c.names.filterMap decls.get?
    let assumed := ds.filter fun d => d.sorry_ || !d.ownAxioms.isEmpty
    let labelled := c.labels.contains "kernel-verified" && !c.labels.contains "derived-under-assumptions"
    let worded := c.proved && !c.assumed
    if (labelled || worded) && !assumed.isEmpty then
      let why := assumed.map fun d => s!"{d.name} rests on {if d.sorry_ then "a sorry" else ", ".intercalate d.ownAxioms}"
      let how := if labelled then "labelled kernel-verified" else "called proved, no axiom named"
      if assumed.length == ds.length then fails := fails.push s!"{at_}: {how}; {"; ".intercalate why}"
      else finds1 := finds1.push s!"{at_}: kernel-verified, an ambiguous name; {"; ".intercalate why}"
    if !c.verbs.isEmpty && !c.negated then
      let ts := c.names.foldl (fun acc nm => acc ++ (tied.getD nm [])) []
      unless ts.isEmpty do
        let claims := ", ".intercalate (ts.eraseDups.map fun (i, s) => s!"{i} ({s})")
        match reviewed.find? (·.1 == at_) with
        | some (_, why) => read2 := read2.push s!"{at_}: {why}"
        | none => finds2 := finds2.push s!"{at_}: \"{", ".intercalate c.verbs}\" names a declaration of {claims}: {c.sentence.take 160}"
  IO.println s!"lowlevel: {n} citations of paper/proofs declarations in the papers and books"
  IO.println s!"audit 1, axioms against labels: {fails.size} contradictions, {finds1.size} findings"
  for x in fails do IO.println s!"  FAIL {x}"
  for x in finds1 do IO.println s!"  find {x}"
  IO.println s!"audit 2, refuted or open claims called proved: {finds2.size} findings to read, {read2.size} read"
  for x in finds2 do IO.println s!"  read this: {x}"
  for x in read2 do IO.println s!"  read, honest: {x}"
  unless fails.isEmpty do throw <| IO.userError s!"lowlevel: {fails.size} kernel-verified labels on assumed declarations"

end LowLevel
