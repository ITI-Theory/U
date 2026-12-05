/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Tools.CycParse
import Std.Data.HashMap
import Std.Data.HashSet

/-!
# The KB index, read in Lean (ISS-155)

`lake exe kbindex [NEXTKB_DIR] [OUT]` (run from `sherlock/`; defaults `../bld/sherlock/raw/nextkb`,
`../bld/sherlock/kb-index-lean.json`). The port of `semtrans.py`'s `build_kb`: what the reading validator needs to
check a reading against OpenCyc. From every ground triple in NextKB's KRF files: the constants; `isa` and `genls`;
each predicate's `arity` and argument types (`arg1Isa` … `arg5Isa`); `genlPreds`; `disjointWith`, both ways, and as
written. Written in `build_kb`'s shape, so `kbindex_compare.py` can hold the two to each other.
-/

open OpenCycGen

namespace KbIndexTool

def jstr (s : String) : String :=
  "\"" ++ (s.replace "\\" "\\\\" |>.replace "\"" "\\\"" |>.replace "\n" "\\n" |>.replace "\r" "\\r"
    |>.replace "\t" "\\t") ++ "\""

def jarr (xs : List String) : String := "[" ++ ", ".intercalate xs ++ "]"

/-- An element of a triple as Python's reader has it: an atom as written, a string with its quotes. -/
def tok : SExpr → Option String
  | .atom s => some s
  | .str s => some ("\"" ++ s ++ "\"")
  | .list _ => none

/-- Python's `\w`, near enough for constant names: a letter or digit of any script, or `_`. -/
def wordChar (c : Char) : Bool := c.isAlphanum || c == '_' || (c.toNat > 127 && c != '\uFFFD' && c.toNat != 0xA0)

/-- `[A-Za-z][\w-]*`: a constant's name. -/
def isName (s : String) : Bool :=
  match s.toList with
  | c :: cs => (c.isUpper || c.isLower) && cs.all (fun d => wordChar d || d == '-')
  | [] => false

def sortedArr (xs : Std.HashSet String) : List String := xs.toList.toArray.qsort (· < ·) |>.toList

def mapJson (m : Std.HashMap String (Std.HashSet String)) : String :=
  "{" ++ ", ".intercalate ((m.toList.toArray.qsort (fun a b => a.1 < b.1)).toList.map fun (k, v) => jstr k ++ ": " ++ jarr ((sortedArr v).map jstr)) ++ "}"

/-- The order NextKB's zip holds its files in (nextkb_files_20190107.zip, SHA-256 pinned in the Makefile), which
    decides which of two conflicting `argNIsa` assertions a reader keeps (the last, as `build_kb` does; four
    predicates have two): its top folders as they were added, and inside each Windows' word sort (case aside,
    hyphens ignored). Checked against the zip's own list, 5 Dec. -/
def tops : List String := ["companions", "ea", "fire", "freecivai", "shape-library", "algebra-library", "cogsketch"]

def zipKey (root f : System.FilePath) : String :=
  let rel := ((f.toString.drop (root.toString.length + 1)).toString.replace "\\" "/")
  let top := (rel.splitOn "/").headD ""
  let i := (tops.idxOf? top).getD tops.length
  toString (100 + i) ++ "/" ++ (rel.toLower.replace "-" "")

def main (args : List String) : IO UInt32 := do
  let root : System.FilePath := args.headD "../bld/sherlock/raw/nextkb"
  let out : System.FilePath := (args.drop 1).headD "../bld/sherlock/kb-index-lean.json"
  let files := ((← root.walkDir).filter (·.extension == some "krf")).qsort
    (fun a b => zipKey root a < zipKey root b)
  let mut constants : Std.HashSet String := {}
  let mut isa : Std.HashMap String (Std.HashSet String) := {}
  let mut genls : Std.HashMap String (Std.HashSet String) := {}
  let mut genlPreds : Std.HashMap String (Std.HashSet String) := {}
  let mut disjoint : Std.HashMap String (Std.HashSet String) := {}
  let mut disjointOrig : Std.HashSet String := {}
  let mut arity : Std.HashMap String Nat := {}
  let mut argIsa : Std.HashMap String (Std.HashMap String String) := {}
  let add (m : Std.HashMap String (Std.HashSet String)) (a b : String) := m.insert a ((m.getD a {}).insert b)
  for f in files do
    for e in parse (← IO.FS.readBinFile f) do
      match e with
      | .list xs =>
        if xs.size != 3 then continue
        match tok xs[0]!, tok xs[1]!, tok xs[2]! with
        | some p, some a, some b =>
          if p == "isa" then isa := add isa a b; constants := (constants.insert a).insert b
          else if p == "genls" then genls := add genls a b; constants := (constants.insert a).insert b
          else if p == "arity" then
            if !b.isEmpty && b.all Char.isDigit then arity := arity.insert a b.toNat!; constants := constants.insert a
          else if p.length == 7 && p.startsWith "arg" && p.endsWith "Isa" && "12345".contains (p.get ⟨3⟩) then
            argIsa := argIsa.insert a ((argIsa.getD a {}).insert (String.singleton (p.get ⟨3⟩)) b); constants := (constants.insert a).insert b
          else if p == "genlPreds" then genlPreds := add genlPreds a b
          else if p == "disjointWith" then
            disjoint := add (add disjoint a b) b a; disjointOrig := disjointOrig.insert (a ++ "|" ++ b)
          else if p == "comment" || p == "prettyString-Canonical" then constants := constants.insert a
        | _, _, _ => pure ()
      | _ => pure ()
  let consts := (sortedArr constants).filter isName
  let arityJ := "{" ++ ", ".intercalate ((arity.toList.toArray.qsort (fun a b => a.1 < b.1)).toList.map fun (k, v) => jstr k ++ ": " ++ toString v) ++ "}"
  let argJ := "{" ++ ", ".intercalate ((argIsa.toList.toArray.qsort (fun a b => a.1 < b.1)).toList.map fun (k, v) =>
    jstr k ++ ": {" ++ ", ".intercalate ((v.toList.toArray.qsort (fun a b => a.1 < b.1)).toList.map fun (n, t) => jstr n ++ ": " ++ jstr t) ++ "}") ++ "}"
  IO.FS.writeFile out ("{\"constants\": " ++ jarr (consts.map jstr) ++ ", \"isa\": " ++ mapJson isa ++ ", \"genls\": " ++ mapJson genls
    ++ ", \"arity\": " ++ arityJ ++ ", \"argIsa\": " ++ argJ ++ ", \"genlPreds\": " ++ mapJson genlPreds
    ++ ", \"disjointWith\": " ++ mapJson disjoint ++ ", \"disjointOrig\": " ++ jarr ((sortedArr disjointOrig).map jstr) ++ "}\n")
  IO.println s!"wrote {out}: {consts.length} constants, {arity.size} predicates with an arity, {argIsa.size} with argument types, from {files.size} files"
  return 0

end KbIndexTool

def main := KbIndexTool.main
