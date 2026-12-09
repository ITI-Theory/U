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
- `bld/usc/affidavits.json`: the records themselves, for every viewer and Sherlock's readers.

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

def verdictSym : String → String
  | "confirmed" => "✓" | "contradicted" => "✗" | "consistent" => "◇" | "not-provable" => "⊬"
  | "unclear" => "?" | "open" => "○" | v => v

def labelSym : String → String
  | "kernel-verified" => "[K]" | "derived-under-assumptions" => "[D]" | "interpretive" => "[I]"
  | "sourced" => "[S]" | l => s!"[{l}]"

def kindSym : String → String
  | "internal-count" => "⟨count⟩" | "internal-arithmetic" => "⟨arith⟩" | "internal-duplicate-mismatch" => "⟨dup≠⟩"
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

def symbolic (r : Record) : List String := Id.run do
  let src := match r.file with
    | some f => s!"  ⟸  {(r.repo.map (s!"{·}:")).getD ""}{f} @ {r.commit.getD ""} # {(r.blob.getD "").take 7}"
    | none => ""
  let mut out := [s!"affidavit {r.id}{(r.document.map (s!" ({·})")).getD ""} \"{r.title}\"{src}", ""]
  for c in r.claims do
    let ls := ",".intercalate (c.lines.map toString)
    out := out ++ [s!"{c.id}  ❝{c.quote}❞  ¶{ls}   {kindSym c.kind}"]
    if let some m := c.reading then
      out := out ++ [s!"    ⟦{m}⟧  {c.formal.getD ""}"]
    out := out ++ [s!"    ∵ {c.finding}"]
    if let some st := c.states then out := out ++ [s!"    ⊨ {st}"]
    if let some p := c.predicts then
      out := out ++ [s!"    ⇝ {p};  falsified if {c.falsifiedIf.getD "?"}" ++
        (if c.against.isEmpty then "" else s!";  against {", ".intercalate c.against}")]
    let proof := match c.lean, c.ledger with
      | some n, _ => s!" ⊢ {n}"
      | none, some "" => " ⊢ ledger"
      | none, some l => s!" ⊢ ledger {l}"
      | none, none => ""
    let ar := (c.templates.map templateSym) ++ c.checks
    let arith := if ar.isEmpty then "" else s!"   ⊨ {"; ".intercalate ar}"
    out := out ++ [s!"    {verdictSym c.verdict}{proof}   {labelSym c.label}{arith}"]
    unless c.values.isEmpty do
      out := out ++ [s!"    ≔ {", ".intercalate (c.values.map fun v => s!"{v.quantity} = {v.value}")}"]
    if let some d := c.disposition then
      if d.startsWith "fixed" then out := out ++ [s!"    ↻ {(d.drop 5).trimAscii}"]
      else if d != "none" then out := out ++ [s!"    ⋯ {d}"]
    out := out ++ [""]
  return out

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
  let sym := rs.toList.foldl (fun acc r => acc ++ ["```"] ++ symbolic r ++ ["```", ""])
    ["# The affidavits in symbols", "",
     "From the records (`sherlock/report/Affidavits.lean`). ❝quote❞ ¶lines ⟨kind⟩; ⟦microtheory⟧ formal; ∵ finding; " ++
     "✓ confirmed, ✗ contradicted, ◇ consistent, ⊬ not provable, ? unclear, ○ open; ⊢ proof; [K] kernel-verified, " ++
     "[D] derived under assumptions, [I] interpretive, [S] sourced; ⊨ what is checked; ⇝ prediction; ≔ values quoted; " ++
     "↻ fixed; ⋯ disposition.", ""]
  IO.FS.writeFile "bld/sherlock/affidavits-symbolic.md" ("\n".intercalate sym ++ "\n")
  let claims := rs.foldl (· + ·.claims.length) 0
  -- the census of predictions (ISS-141): each names its falsifier (the language insists) and is held against an
  -- observation; met when confirmed or consistent, falsified when contradicted, else still open
  let preds := rs.toList.flatMap fun r => r.claims.filter (·.predicts.isSome)
  let held := preds.filter (!·.against.isEmpty)
  let met := preds.filter fun c => ["confirmed", "consistent"].contains c.verdict
  let broke := preds.filter (·.verdict == "contradicted")
  IO.println s!"predictions: {preds.length}, each with its falsifier; {held.length} held against an observation; \
    {met.length} met, {broke.length} falsified, {preds.length - met.length - broke.length} open"
  IO.println s!"affidavits: {rs.size} documents, {claims} claims; values: {qs.size} quantities, {differ} differ; \
    bld/sherlock/affidavits.md, affidavits-symbolic.md, values.md, palace.json, bld/usc/affidavits.json"
