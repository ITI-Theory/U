/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import AffDocs

/-!
# The affidavits' reports (ISS-141)

Every affidavit (`.aff`, built by `make -C sherlock aff` as the modules of `AffDocs`) is a typed record in this
environment (`Affidavit.DSL.records`). From them, decided here:
- `bld/sherlock/affidavits.md`: every claim, its verdict, label, proof and disposition;
- `bld/sherlock/values.md`: every quantity with each value quoted for it, `DIFFER` where two are not equal as
  exact rationals;
- `bld/sherlock/palace.json`: every claim where it lives (scale level, concept), the Soma Machine's mind palace;
- `bld/sherlock/affidavits-symbolic.md`: every affidavit in symbols (the author, 9 Dec: "Holy Philosophers,
  BatCode!!!"): ❝quote❞ ¶lines ⟨kind⟩, ⟦reading⟧, ∵ finding, the verdict ✓ ✗ ◇ ⊬ ? ○, ⊢ its proof, [K] [D] [I] [S]
  its label, ⊨ what it states, the templates as arithmetic, ↻ a fix;
- `bld/usc/affidavits.json`: the records themselves, for every viewer and Sherlock's readers;
- `bld/usc/hud.json`: each document's record in brief, counted here (its claims by verdict and label, the findings
  fixed and still open, its predictions with their falsifiers): the cheat sheets' Sherlock HUD prints it (ISS-169).

`lake env lean sherlock/report/Affidavits.lean`, from U's root (`sherlock/aff.py` runs it).
-/

open Lean Affidavit.DSL

/-- Two values agree when they are the same rational. -/
def sameValue (a b : String) : Bool :=
  match parseQ a, parseQ b with
  | some x, some y => Sherlock.Q.eq x y
  | _, _ => a == b

def palace (rs : Array Record) (field : Claim → List String) : Json := Id.run do
  let mut keys : Array String := #[]
  for r in rs do
    for c in r.claims do
      for k in field c do
        unless keys.contains k do keys := keys.push k
  return Json.mkObj <| keys.toList.map fun k => (k, Json.arr <| rs.foldl (init := #[]) fun acc r =>
    acc ++ (r.claims.filter fun c => (field c).contains k).toArray.map fun c => Json.mkObj [
      ("doc", Json.str r.id), ("document", toJson r.document), ("claim", Json.str c.id),
      ("verdict", Json.str c.verdict), ("label", Json.str c.label), ("finding", Json.str c.finding)])

/-- How many of each value, in first-seen order. -/
def tally (xs : List String) : Json :=
  Json.mkObj (xs.eraseDups.map fun k => (k, Json.num (xs.count k)))

/-- A document's record in brief, for the cheat sheets' HUD. -/
def hud (r : Record) : Json :=
  let cs := r.claims
  Json.mkObj [("id", Json.str r.id), ("file", toJson r.file), ("commit", toJson r.commit),
    ("claims", Json.num cs.length), ("verdicts", tally (cs.map (·.verdict))), ("labels", tally (cs.map (·.label))),
    ("fixed", Json.num (cs.filter fun c => (c.disposition.getD "").startsWith "fixed").length),
    ("open", Json.arr ((cs.filter fun c => (c.disposition.getD "").startsWith "open").map (Json.str ·.id)).toArray),
    ("predictions", Json.arr (cs.filterMap fun c => c.predicts.map fun p => Json.mkObj [("id", Json.str c.id),
      ("predicts", Json.str p), ("falsifiedIf", toJson c.falsifiedIf)]).toArray)]

def verdictSym : String → String
  | "confirmed" => "✓" | "contradicted" => "✗" | "consistent" => "◇" | "not-provable" => "⊬"
  | "unclear" => "?" | "open" => "○" | v => v

def labelSym : String → String
  | "kernel-verified" => "[K]" | "derived-under-assumptions" => "[D]" | "interpretive" => "[I]"
  | "sourced" => "[S]" | l => s!"[{l}]"

def kindSym : String → String
  | "internal-count" => "⟨count⟩" | "internal-arithmetic" => "⟨arith⟩" | "internal-duplicate-mismatch" => "⟨dup⟩"
  | "internal-unit" => "⟨unit⟩" | "cross-paper" => "⟨cross⟩" | "opencyc-typing" => "⟨cyc⟩"
  | "opencyc-slip" => "⟨slip⟩" | "ledger" => "⟨ledger⟩" | k => s!"⟨{k}⟩"

/-- A template as the arithmetic it checks. -/
def templateSym (t : Check) : String :=
  match t.template, t.args with
  | "eq", [a, b] => s!"{a} = {b}"
  | "ne", [a, b] => s!"{a} ≠ {b}"
  | "lt", [a, b] => s!"{a} < {b}"
  | "diff", [a, b, d] => s!"{a} − {b} = {d}"
  | "rel-between", [x, r, lo, hi] => s!"{lo} ≤ |{x} − {r}| / {r} < {hi}"
  | "sum", xs => match xs.reverse with
    | tot :: rest => s!"{" + ".intercalate rest.reverse} = {tot}"
    | [] => "Σ ∅"
  | "monotone", xs => " ≤ ".intercalate xs
  | "not-monotone", xs => s!"¬({" ≤ ".intercalate xs})"
  | n, xs => s!"{n} {xs}"

/-- A Lean string literal. -/
def esc (s : String) : String :=
  "\"" ++ ((s.replace "\\" "\\\\").replace "\"" "\\\"" |>.replace "\n" "\\n" |>.replace "\t" "\\t") ++ "\""

def strList (xs : List String) : String := "[" ++ ", ".intercalate (xs.map esc) ++ "]"

def pairList (ps : List (String × String)) : String :=
  "[" ++ ", ".intercalate (ps.map fun (a, b) => s!"{esc a} ↦ {esc b}") ++ "]"

/-- The affidavit written in symbols: a `.aff` itself (the symbols are sugar, `Affidavits/DSL.lean`), so it checks
    to the same record. -/
def symbolic (r : Record) : List String := Id.run do
  let mods := r.leanFiles.filterMap fun f =>
    if f.startsWith "sherlock/Affidavits/" && f.endsWith ".lean" then
      some (((f.drop 9).dropRight 5).toString.replace "/" ".")
    else none
  let mods := if mods.isEmpty && r.claims.any (·.lean.isSome) then ["Affidavits"] else mods
  let mods := if r.claims.any (!·.against.isEmpty) then mods ++ ["TTLib.Observations"] else mods
  let mut out := [s!"-- {r.aff}, in symbols (written by sherlock/report/Affidavits.lean from its record)"]
  unless mods.isEmpty do out := out ++ ["uses " ++ " ".intercalate mods]
  out := out ++ ["", s!"affidavit {esc r.id} {esc r.title}" ++ ((r.document.map (s!" document {esc ·}")).getD "")]
  if let some f := r.file then
    out := out ++ [s!"  {(r.repo.map (s!"repo {esc ·} ")).getD ""}⟸ {esc f} @ {esc (r.commit.getD "")} # {esc (r.blob.getD "")}"]
  unless r.exhibits.isEmpty do out := out ++ [s!"  exhibits {pairList r.exhibits}"]
  unless r.microtheories.isEmpty do out := out ++ [s!"  microtheories {pairList r.microtheories}"]
  unless r.symbols.isEmpty do out := out ++ [s!"  symbols {pairList r.symbols}"]
  unless r.constants.isEmpty do out := out ++ [s!"  constants {strList r.constants}"]
  unless r.leanFiles.isEmpty do out := out ++ [s!"  lean {strList r.leanFiles}"]
  if let some w := r.written then out := out ++ [s!"  written {esc w}"]
  if let some (who, day) := r.attested then out := out ++ [s!"  attested {esc who} on {esc day}"]
  for e in r.equations do
    out := out ++ ["", s!"  equation {e.id} quote {esc e.quote} lines {e.lines}" ++
      ((e.cites.map (s!" cites {esc ·}")).getD "") ++ s!" twin {esc e.twin}" ++
      (if e.given.isEmpty then "" else s!" given {pairList e.given}") ++
      ((e.expect.map (s!" expect {esc ·}")).getD "") ++ ((e.tolerance.map (s!" tolerance {esc ·}")).getD "") ++
      ((e.note.map (s!" note {esc ·}")).getD "")]
  for c in r.claims do
    let lv := (if c.levels.isEmpty then "" else s!" levels {strList c.levels}") ++
      (if c.concepts.isEmpty then "" else s!" concepts {strList c.concepts}")
    let ls := if c.lines.isEmpty then "lines []" else "¶ " ++ ", ".intercalate (c.lines.map toString)
    out := out ++ ["", s!"  claim {c.id}{lv} ❝{esc c.quote}❞ {ls} {kindSym c.kind}"]
    let rf := ((c.reading.map (s!"⟦{·}⟧ ")).getD "") ++
      (if c.mapping.isEmpty then "" else s!"mapping {pairList c.mapping} ") ++
      ((c.formal.map (s!"⌜{esc ·}⌝")).getD "")
    unless rf.isEmpty do out := out ++ [s!"    {rf.trimAscii}"]
    if let some st := c.states then out := out ++ [s!"    ⊨ [{st}]"]
    if let some pr := c.predicts then
      out := out ++ [s!"    ⇝ {esc pr} ↯ {esc (c.falsifiedIf.getD "")}" ++
        (if c.against.isEmpty then "" else s!" ⟂ {", ".intercalate c.against}")]
    out := out ++ [s!"    ∵ {esc c.finding}"]
    let ledger := match c.ledger with | some "" => " ledger" | some l => s!" ledger {esc l}" | none => ""
    out := out ++ [s!"    {verdictSym c.verdict}{(c.lean.map (s!" ⊢ {·}")).getD ""} {labelSym c.label}{ledger}"]
    unless c.checks.isEmpty do out := out ++ [s!"    ⊩ [{", ".intercalate c.checks}]"]
    for t in c.templates do
      out := out ++ [s!"    template {esc t.template} {strList t.args}  -- {templateSym t}"]
    unless c.values.isEmpty do
      out := out ++ [s!"    ≔ {pairList (c.values.map fun v => (v.quantity, v.value))}"]
    if let some d := c.disposition then
      out := out ++ [if d == "reported" then "    ⚑"
        else if d.startsWith "fixed" then s!"    ↻ {esc (d.drop 5).trimAscii.toString}"
        else s!"    ⋯ {esc d}"]
  return out ++ [""]

#eval show CoreM Unit from do
  let rs := (records.getState (← getEnv)).qsort (·.id < ·.id)
  let mut md : Array String := #["# Sherlock affidavits", ""]
  let mut quoted : Array (String × String × String × String) := #[]
  for r in rs do
    md := md.push (s!"## {r.title}" ++ (r.document.map (s!" ({·})")).getD "") |>.push ""
    md := md.push (match r.file with
      | some f => s!"Frozen: `{f}` at `{r.commit.getD ""}`."
      | none => "Example, no source.") |>.push ""
    for c in r.claims do
      md := md.push s!"- **{c.id}** {c.verdict} ({c.label}), lines {c.lines}: {c.finding}. \
        `{c.lean.getD "not provable"}`; disposition: {c.disposition.getD "open"}."
      for v in c.values do quoted := quoted.push (v.quantity, r.id, c.id, v.value)
    md := md.push ""
  let mut qs : Array String := #[]
  for (q, _) in quoted do
    unless qs.contains q do qs := qs.push q
  qs := qs.qsort (· < ·)
  let mut vals : Array String :=
    #["# Quoted values across documents", "", "Each quantity with every value quoted for it; DIFFER marks disagreement.", ""]
  let mut differ := 0
  for q in qs do
    let these := quoted.filter (·.1 == q)
    let first := (these[0]!).2.2.2
    let agree := these.all fun (_, _, _, v) => sameValue v first
    unless agree do differ := differ + 1
    vals := vals.push (s!"- `{q}` {if agree then "agree" else "DIFFER"}: " ++
      "; ".intercalate (these.toList.map fun (_, d, c, v) => s!"{v} ({d} {c})"))
  IO.FS.createDirAll "bld/sherlock"
  IO.FS.createDirAll "bld/usc"
  IO.FS.writeFile "bld/sherlock/affidavits.md" ("\n".intercalate md.toList ++ "\n")
  IO.FS.writeFile "bld/sherlock/values.md" ("\n".intercalate vals.toList ++ "\n")
  IO.FS.writeFile "bld/sherlock/palace.json" ((Json.mkObj [("levels", palace rs (·.levels)),
    ("concepts", palace rs (·.concepts))]).pretty ++ "\n")
  IO.FS.writeFile "bld/usc/affidavits.json" ((toJson rs).pretty ++ "\n")
  IO.FS.writeFile "bld/usc/hud.json" ((Json.arr (rs.map hud)).pretty ++ "\n")
  IO.FS.createDirAll "bld/sherlock/aff-symbolic"
  for r in rs do
    IO.FS.writeFile s!"bld/sherlock/aff-symbolic/{r.id}.aff" ("\n".intercalate (symbolic r))
  let sym := rs.toList.foldl (fun acc r => acc ++ ["```lean"] ++ symbolic r ++ ["```", ""])
    ["# The affidavits in symbols", "",
     "Written from the records by `sherlock/report/Affidavits.lean`; each is a `.aff` itself " ++
     "(bld/sherlock/aff-symbolic/<id>.aff), the symbols being sugar for the keywords " ++
     "(`sherlock/Affidavits/DSL.lean`). ❝quote❞ ¶ lines ⟨kind⟩; ⟦microtheory⟧ ⌜formal⌝; ⊨ [what the proof proves]; " ++
     "⇝ prediction ↯ falsified if ⟂ against; ∵ finding; ✓ confirmed, ✗ contradicted, ◇ consistent, ⊬ not provable, " ++
     "? unclear, ○ open; ⊢ proof; [K] kernel-verified, [D] derived under assumptions, [I] interpretive, [S] sourced; " ++
     "⊩ [decided]; ≔ values quoted; ↻ fixed, ⚑ reported, ⋯ disposition.", ""]
  IO.FS.writeFile "bld/sherlock/affidavits-symbolic.md" ("\n".intercalate sym ++ "\n")
  let claims := rs.foldl (· + ·.claims.length) 0
  -- the census of predictions (ISS-141): each names its falsifier (the language insists) and is held against an
  -- observation; met when confirmed or consistent, falsified when contradicted, else still open
  let preds := rs.toList.flatMap fun r => r.claims.filter (·.predicts.isSome)
  let held := preds.filter (!·.against.isEmpty)
  let met := preds.filter fun c => ["confirmed", "consistent"].contains c.verdict
  let broke := preds.filter (·.verdict == "contradicted")
  let attested := rs.toList.filter (·.attested.isSome)
  let written := rs.toList.filter (·.written.isSome)
  IO.println s!"provenance: {written.length} of {rs.size} say who wrote them; {attested.length} attested by the author"
  IO.println s!"predictions: {preds.length}, each with its falsifier; {held.length} held against an observation; \
    {met.length} met, {broke.length} falsified, {preds.length - met.length - broke.length} open"
  IO.println s!"affidavits: {rs.size} documents, {claims} claims; values: {qs.size} quantities, {differ} differ; \
    bld/sherlock/affidavits.md, affidavits-symbolic.md, values.md, palace.json, bld/usc/affidavits.json, hud.json"
