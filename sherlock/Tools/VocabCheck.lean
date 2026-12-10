/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Tools.KbData
import Tools.SemtransData
import Lean.Data.Json

/-!
# The programme's vocabulary, checked against OpenCyc (ISS-155, ISS-089)

`lake exe vocabcheck [VOCAB_JSON] [NEXTKB_DIR]` (run from `sherlock/`; defaults `../TTLib/data/vocabulary.json`,
`../bld/sherlock/raw/nextkb`). TTLib/Concepts/Vocabulary.lean (TTheoryVocabularyMt, exported to TTLib/data/vocabulary.json)
gives the programme's own constants,
each placed under OpenCyc collections, its English words for constants OpenCyc has, and its verbs, each a copy of a
FrameNet sense's binding template typed with an OpenCyc event type. Before `semtrans.py build` merges it into the
indexes, this decides it is sound:

* a new constant's name is not already OpenCyc's, and each of its anchors (`genls`) is OpenCyc's or the vocabulary's;
* a word's constant is OpenCyc's;
* no new constant falls under two collections OpenCyc says are disjoint (its anchors followed up `genls`);
* a verb's template names a verb sense (`lemma/k`, the k-th of the lemma's senses, from zero) and its type is OpenCyc's.

Python translates the YAML into JSON (`semtrans.py`); the checks are these. The problems are worded as
`merge_vocabulary` words them, and `semtrans.py build` holds the two to each other.
-/

open Lean

namespace VocabCheckTool

def field (j : Json) (k : String) : String := (j.getObjValAs? String k).toOption.getD ""

def list (j : Json) (k : String) : List Json :=
  match j.getObjVal? k with
  | .ok (.arr xs) => xs.toList
  | _ => []

def names (j : Json) (k : String) : List String := (list j k).filterMap (·.getStr?.toOption)

/-- The problems (none: the vocabulary is sound), in `merge_vocabulary`'s words. -/
def problems (v : Json) (kb : KbIndexTool.Kb) (opencyc : Std.HashSet String)
    (senses : Std.HashMap String (Array SemtransTool.Sense)) : Array String := Id.run do
  let cs := list v "constants"
  let new : Std.HashSet String := cs.foldl (fun s c => s.insert (field c "name")) {}
  let mut errs : Array String := #[]
  for c in cs do
    let n := field c "name"
    if opencyc.contains n then errs := errs.push s!"{n}: OpenCyc already has this name"
    for g in names c "genls" do
      unless opencyc.contains g || new.contains g do errs := errs.push s!"{n}: anchor {g} is not in OpenCyc"
  for p in list v "predicates" do
    let n := field p "name"
    if opencyc.contains n then errs := errs.push s!"{n}: OpenCyc already has this name"
    for g in names p "genlPreds" do
      unless opencyc.contains g do errs := errs.push s!"{n}: its genlPreds {g} is not in OpenCyc"
  for w in list v "words" do
    unless opencyc.contains (field w "constant") do
      errs := errs.push s!"word {field w "word"}: {field w "constant"} is not in OpenCyc"
  unless errs.isEmpty do return errs
  -- up from a collection: OpenCyc's genls and the vocabulary's anchors
  let anchors : Std.HashMap String (List String) := cs.foldl (fun m c => m.insert (field c "name") (names c "genls")) {}
  let up (x : String) : List String := (kb.genls.getD x {}).toList ++ anchors.getD x []
  for c in cs do
    let n := field c "name"
    let mut seen : Std.HashSet String := ({} : Std.HashSet String).insert n
    let mut todo := [n]
    while !todo.isEmpty do
      let x := todo.headD ""
      todo := todo.drop 1
      for g in up x do
        unless seen.contains g do
          seen := seen.insert g
          todo := g :: todo
    for a in seen.toList do
      for d in (kb.disjoint.getD a {}).toList do
        if seen.contains d then errs := errs.push s!"{n}: falls under {a} and {d}, which OpenCyc says are disjoint"
  for vb in list v "verbs" do
    let w := field vb "word"
    let t := field vb "template"
    let isVerb := match t.splitOn "/" with
      | [lem, k] => match k.toNat? with
        | some i => ((senses.getD lem #[])[i]?).any (·.pos == "verb")
        | none => false
      | _ => false
    if !isVerb then errs := errs.push s!"verb {w}: template {t} is not a verb sense"
    else if !opencyc.contains (field vb "type") then errs := errs.push s!"verb {w}: {field vb "type"} is not in OpenCyc"
  return errs

def main (args : List String) : IO UInt32 := do
  let vpath : System.FilePath := args.headD "../TTLib/data/vocabulary.json"
  let root : System.FilePath := (args.drop 1).headD "../bld/sherlock/raw/nextkb"
  let v ← IO.ofExcept (Json.parse (← IO.FS.readFile vpath))
  let kb ← KbIndexTool.read root
  let opencyc : Std.HashSet String := kb.names.foldl (·.insert ·) {}
  let (senses, _, _, _) ← SemtransTool.read root
  let errs := problems v kb opencyc senses
  for e in errs do IO.println s!"FAIL  vocabulary: {e}"
  let mt := field v "microtheory"
  if errs.isEmpty then
    IO.println s!"vocabulary ({mt}): {(list v "constants").length} constants, {(list v "predicates").length} predicates, {(list v "words").length} words, {(list v "verbs").length} verbs: sound against {opencyc.size} OpenCyc constants"
    return 0
  return 1

end VocabCheckTool

def main := VocabCheckTool.main
