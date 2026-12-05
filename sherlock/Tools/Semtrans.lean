/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Tools.CycParse
import Std.Data.HashMap
import Std.Data.HashSet

/-!
# The senses of words, with their binding templates, read in Lean (ISS-155)

`lake exe semtrans [NEXTKB_DIR] [OUT]` (run from `sherlock/`; defaults `../bld/sherlock/raw/nextkb`,
`../bld/sherlock/semtrans-lean.json`). The port of `semtrans.py build`'s first half (the tool rule: the end tool is
Lean). Each FrameNet semantic translation in NextKB (`FNVerbSemtrans`, `FNNounSemtrans`, `FNAdjSemtrans`) says what a
word means in OpenCyc: the type of the thing it names (`(isa :ACTION IncreaseAction)`), its FrameNet frame, and its
BINDING TEMPLATE: which grammatical slot (`:SUBJECT`, `:OBJECT`, `:OBLIQUE-OBJECT` with its preposition ...) is bound
by which OpenCyc predicate. Those are the only readings a word may have.

Written in the shape `semtrans.py` writes (a word's senses numbered in the order NextKB gives them, its files read in
the zip's order: alphabetical, case aside), so the two can be compared entry for entry (`semtrans_compare.py`). The
programme's own vocabulary is merged after, in Python still (`semtrans.py build`), until this replaces it.
-/

open OpenCycGen

namespace SemtransTool

def jstr (s : String) : String :=
  "\"" ++ (s.replace "\\" "\\\\" |>.replace "\"" "\\\"" |>.replace "\n" "\\n" |>.replace "\r" "\\r"
    |>.replace "\t" "\\t") ++ "\""

def jarr (xs : List String) : String := "[" ++ ", ".intercalate xs ++ "]"

/-- A form as CycL text, as `semtrans.py`'s `show`. -/
partial def render : SExpr → String
  | .atom s => s
  | .str s => "\"" ++ s ++ "\""
  | .list xs => "(" ++ " ".intercalate (xs.toList.map render) ++ ")"

/-- `Increase-TheWord` → `increase`; `Give_up-TheWord` → `give up`. -/
def lemma (w : String) : String :=
  let base := if w.endsWith "-TheWord" then (w.dropEnd "-TheWord".length).toString else w
  (base.replace "_" " ").toLower

def heads : List (String × String) := [("FNVerbSemtrans", "verb"), ("FNNounSemtrans", "noun"), ("FNAdjSemtrans", "adj")]

def strOf : SExpr → String
  | .atom s => s
  | .str s => "\"" ++ s ++ "\""
  | e => render e

/-- `(and (isa :ACTION IncreaseAction) …)` → the typed roles, and the other conjuncts as text. -/
def denotation (form : SExpr) : List (String × String) × List String :=
  let conj : List SExpr := match form with
    | .list xs => if ((xs[0]? : Option SExpr) matches some (.atom "and")) then (xs.toList.drop 1) else [form]
    | _ => [form]
  conj.foldl (fun (ts, os) c =>
    match c with
    | .list xs =>
      if xs.size == 3 && (xs[0]! matches .atom "isa") && !(xs[2]! matches .list _) then (ts ++ [(strOf xs[1]!, strOf xs[2]!)], os)
      else (ts, os ++ [render c])
    | _ => (ts, os ++ [render c])) ([], [])

/-- One slot's alternatives: each a phrase and the predicates it binds. -/
abbrev Slot := List (String × List String)

/-- `(bindingTemplate (TheList (:SUBJECT (NP doneBy …)) …))` → the slots, a later one of the same name replacing
    an earlier (as a Python dict). -/
def slots (t : SExpr) : List (String × Slot) :=
  match t with
  | .list xs =>
    if xs.size != 2 then [] else
    match xs[1]! with
    | .list ys => (ys.toList.drop 1).foldl (fun acc s =>
        match s with
        | .list zs =>
          match (zs[0]? : Option SExpr) with
          | some (.atom name) | some (.str name) =>
            let alts : Slot := (zs.toList.drop 1).filterMap (fun a => match a with
              | .list ws => if ws.size == 0 then none else some (render ws[0]!, (ws.toList.drop 1).map render)
              | _ => none)
            let name := match zs[0]! with | .str n => "\"" ++ n ++ "\"" | _ => name
            if acc.any (·.1 == name) then acc.map (fun (k, v) => if k == name then (k, alts) else (k, v)) else acc ++ [(name, alts)]
          | _ => acc
        | _ => acc) []
    | _ => []
  | _ => []

structure Sense where
  pos : String
  word : String
  particles : List String
  types : List (String × String)
  other : List String
  frame : Option String
  slots : List (String × Slot)

def Sense.json (s : Sense) (k : Nat) : String :=
  let slot (a : Slot) := jarr (a.map fun (ph, ps) => "{\"phrase\": " ++ jstr ph ++ ", \"preds\": " ++ jarr (ps.map jstr) ++ "}")
  "{\"pos\": " ++ jstr s.pos ++ ", \"word\": " ++ jstr s.word ++ ", \"particles\": " ++ jarr (s.particles.map jstr)
    ++ ", \"types\": " ++ jarr (s.types.map fun (a, b) => jarr [jstr a, jstr b]) ++ ", \"other\": " ++ jarr (s.other.map jstr)
    ++ ", \"frame\": " ++ (s.frame.map jstr |>.getD "null")
    ++ ", \"slots\": {" ++ ", ".intercalate (s.slots.map fun (n, a) => jstr n ++ ": " ++ slot a) ++ "}"
    ++ ", \"sense\": " ++ toString k ++ "}"

/-- A semantic translation, read: `(FNVerbSemtrans (TheList particles…) Word-TheWord denotation (frame …) …)`. -/
def sense? (e : SExpr) : Option Sense :=
  match e with
  | .list xs =>
    match (xs[0]? : Option SExpr) with
    | some (.atom h) =>
      match heads.lookup h with
      | some pos =>
        if xs.size < 4 then none else
        let particles := match xs[1]! with
          | .list ps => (ps.toList.drop 1).map (lemma ∘ strOf)
          | _ => []
        let (types, other) := denotation xs[3]!
        let (frame, sl) := (xs.toList.drop 4).foldl (fun (f, s) part => match part with
          | .list ps => match (ps[0]? : Option SExpr) with
            | some (.atom "frame") => ((ps[1]? : Option SExpr).map strOf, s)
            | some (.atom "bindingTemplate") => (f, slots part)
            | _ => (f, s)
          | _ => (f, s)) ((none : Option String), ([] : List (String × Slot)))
        some { pos, word := strOf xs[2]!, particles, types, other, frame, slots := sl }
      | none => none
    | _ => none
  | _ => none

def main (args : List String) : IO UInt32 := do
  let root : System.FilePath := args.headD "../bld/sherlock/raw/nextkb"
  let out : System.FilePath := (args.drop 1).headD "../bld/sherlock/semtrans-lean.json"
  -- the zip's order: alphabetical, case aside (ADJ, ADV, Handmade, INTERJ, Noun, NUM, PREP, Tech-Noun, Verb)
  let files := ((← root.walkDir).filter (fun f => f.toString.endsWith "Semtranses.krf")).qsort
    (fun a b => (a.fileName.getD "").toLower < (b.fileName.getD "").toLower)
  let mut words : Std.HashMap String (Array Sense) := {}
  let mut frames : Std.HashSet String := {}
  let mut n := 0
  for f in files do
    for e in parse (← IO.FS.readBinFile f) do
      if let some s := sense? e then
        words := words.insert (lemma s.word) ((words.getD (lemma s.word) #[]).push s)
        frames := frames.insert (s.frame.getD "-")
        n := n + 1
  let keys := words.toList.map (·.1) |>.toArray.qsort (· < ·)
  let body := keys.toList.map fun k => jstr k ++ ": " ++ jarr (((words.getD k #[]).toList.zipIdx).map fun (s, i) => s.json i)
  IO.FS.writeFile out ("{\"source\": \"nextkb_files_20190107.zip\", \"senses\": " ++ toString n ++ ", \"frames\": "
    ++ toString frames.size ++ ", \"words\": {" ++ ", ".intercalate body ++ "}}\n")
  IO.println s!"wrote {out}: {n} senses, {frames.size} frames, {keys.size} words, from {files.size} files"
  return 0

end SemtransTool

def main := SemtransTool.main
