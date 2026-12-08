/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Std.Data.HashMap
import Std.Data.HashSet

/-!
# `lake exe cycids [DIR]`: OpenCyc by ID, the two files one structure (ISS-161, CYC BY ID)

OpenCyc's 2012-05-10 release comes as two OWL files: one names each concept by an opaque, language-neutral ID
(`Mx4rvVjaoJwpEbGdrcN5Y29ycA` is Dog), the other by an English-derived name (`Dog`, `Men_s_clothing`), saying which
ID each name is (`owl:sameAs`). `sherlock/cycids.py` copies both (classes and subClassOf links) into DIR/cycids/*.tsv;
this decides, and writes DIR/cycids.md:

* the names are a renaming: every name is exactly one ID, no ID has two names, every ID has a name;
* under that renaming the two files' subClassOf links are the same set (none lost, none added); a link to OWL's or
  XML Schema's own terms (owl:Thing, xsd:date: 8,319 of them) is the same URI in both and stays as it is;
* how many readable names are the CycL name, how many CycL names are held by two IDs, how many concepts carry
  English word strings at all.

If all hold, what the hierarchy says does not depend on the words: renaming every concept (in another language) changes
no link. The data is too large to compile as Lean terms (116,822 classes, 193,309 links), so it is read and checked
here, at run time; the thought concepts' share is pinned as theorems in CycIdsQueries.lean. Exit 1 if the files are
not one structure.
-/

open Std

def tsv (p : System.FilePath) : IO (List (List String)) := do
  let s ← IO.FS.readFile p
  return (s.splitOn "\n").filter (fun l => !l.isEmpty && !l.startsWith "#") |>.map (·.splitOn "\t")

def main (args : List String) : IO UInt32 := do
  let dir : System.FilePath := args.headD "../bld/sherlock"
  -- THE PERMANENT FILE: ID -> CycL name; the links, ID to ID
  let mut cycName : HashMap String String := {}
  let mut withWords := 0
  let mut pEdges : HashSet String := {}
  for row in ← tsv (dir / "cycids" / "permanent.tsv") do
    match row with
    | ["C", id, nm, w] =>
      cycName := cycName.insert id nm
      if w == "1" then withWords := withWords + 1
    | ["E", a, b] => pEdges := pEdges.insert (a ++ "\t" ++ b)
    | _ => pure ()
  -- THE READABLE FILE: name -> the ID it says it is; the links, name to name
  let mut idOf : HashMap String String := {}
  let mut notOne : Array String := #[]
  let mut rEdges : Array (String × String) := #[]
  for row in ← tsv (dir / "cycids" / "readable.tsv") do
    match row with
    | ["C", nm, ids] =>
      match (ids.splitOn " ").filter (· != "") with
      | [i] => idOf := idOf.insert nm i
      | _ => notOne := notOne.push nm
    | ["C", nm] => notOne := notOne.push nm
    | ["E", a, b] => rEdges := rEdges.push (a, b)
    | _ => pure ()
  -- the renaming
  let mut hit : HashSet String := {}
  let mut twice := 0
  let mut noClass := 0
  let mut verbatim := 0
  for (nm, i) in idOf.toList do
    if hit.contains i then twice := twice + 1 else hit := hit.insert i
    match cycName.get? i with
    | none => noClass := noClass + 1
    | some cn => if cn == nm then verbatim := verbatim + 1
  let unnamed := (cycName.toList.filter (fun (i, _) => !hit.contains i)).length
  -- the links, renamed
  let mut mapped : HashSet String := {}
  let mut unmapped := 0
  -- a link to OWL's or XML Schema's own terms (owl:Thing, xsd:date) is the same full URI in both files: kept as it is
  let ren := fun (n : String) => if n.startsWith "http://" then some n else idOf.get? n
  for (a, b) in rEdges do
    match ren a, ren b with
    | some x, some y => mapped := mapped.insert (x ++ "\t" ++ y)
    | _, _ => unmapped := unmapped + 1
  let added := (mapped.toList.filter (fun e => !pEdges.contains e)).length
  let lost := (pEdges.toList.filter (fun e => !mapped.contains e)).length
  -- CycL names held by more than one ID (atomic names only)
  let mut seenName : HashMap String Nat := {}
  for (_, nm) in cycName.toList do
    if !nm.isEmpty && !nm.startsWith "(" then seenName := seenName.insert nm (seenName.getD nm 0 + 1)
  let shared := (seenName.toList.filter (·.2 > 1)).map (·.1)
  let oneStructure := notOne.isEmpty && twice == 0 && noClass == 0 && unnamed == 0 && unmapped == 0 && added == 0 && lost == 0
  let lines := [
    s!"# OpenCyc by ID: the two files of the 2012-05-10 release (lake exe cycids)",
    "",
    s!"{if oneStructure then "ONE STRUCTURE" else "NOT ONE STRUCTURE"}: the readable names are a renaming of the permanent IDs, and under it the subClassOf links are the same set.",
    "",
    s!"- permanent: {cycName.size} classes, {pEdges.size} subClassOf links; {withWords} with English word strings, {cycName.size - withWords} with none",
    s!"- readable: {idOf.size + notOne.size} classes, {rEdges.size} subClassOf links",
    s!"- the renaming: {notOne.size} names not exactly one ID, {twice} IDs named twice, {noClass} names to no permanent class, {unnamed} IDs with no name",
    s!"- the links under it: {unmapped} not renamed, {added} added, {lost} lost",
    s!"- readable names that are the CycL name: {verbatim} of {idOf.size} (the rest are made from the English label)",
    s!"- CycL names held by more than one ID: {shared.length} {shared.take 5}",
    "",
    "Source: OpenCyc 2012-05-10 (Cycorp), CC BY 3.0. Copied by sherlock/cycids.py; decided by sherlock/Tools/CycIds.lean."]
  let report := "\n".intercalate lines ++ "\n"
  IO.FS.writeFile (dir / "cycids.md") report
  IO.print report
  return if oneStructure then 0 else 1
