/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Series

/-!
# Dist's book entries, held to the series (ISS-141, box 9)

`make ttlib-check` reads Dist/PAPERS.yaml (as JSON in `TTLIB_PAPERS`, bld/ttlib/papers-dist.json: the Makefile
converts, nothing else) and fails where a C2-book entry says of its book what `TTLib.Books.Series` does not: its
number, title, spine, reader, G-ID, scale (the sheet's levels, in TTLib's words), equation or tagline, operator,
invariant, observable and status. A book TTLib has and Dist does not yet (Book 0) is named, not failed. The publishing
facts (DOI, status, files, Lulu) are Dist's alone.
-/

open Lean TTLib.Books.Series

/-- Every C2-book entry of the registry, wherever its list sits. -/
def distBooks (j : Json) : List Json :=
  match j with
  | .obj kvs => kvs.toList.flatMap fun (_, v) => match v with
    | .arr xs => xs.toList.filter fun e => ((e.getObjValAs? String "id").toOption.getD "").startsWith "C2-book"
    | _ => []
  | _ => []

#eval show IO Unit from do
  -- Only `make ttlib-check` gives it the converted registry (TTLIB_PAPERS=bld/ttlib); built as a module it says so
  let some dir ← IO.getEnv "TTLIB_PAPERS"
    | IO.println "books: Dist's book entries are checked by `make ttlib-check` (it converts them first)"
  let f := s!"{dir}/papers-dist.json"
  let entries := distBooks (← IO.ofExcept (Json.parse (← IO.FS.readFile f)))
  let mut errs : Array String := #[]
  let mut absent : Array String := #[]
  for b in books do
    let some e := entries.find? fun e => (e.getObjValAs? String "id").toOption == some b.id
      | absent := absent.push s!"{b.id} ({b.title})"
    let field := fun (k : String) => (e.getObjValAs? String k).toOption
    let num := (e.getObjValAs? Nat "book_number").toOption
    unless num == some b.number do errs := errs.push s!"{b.id}: book_number is {num}; TTLib says {b.number}"
    let mut want : List (String × Option String) := [("title", some b.title), ("spine_code", some b.spine)]
    if let some s := b.sheet then
      want := want ++ [("audience", some s.reader), ("green_id", some s.gid), ("hud_scale", some s.scale),
        ("hud_equation", s.equation.map fun q => "{{Eq " ++ q ++ "}}"), ("hud_line", s.line),
        ("hud_operator", some s.operator), ("hud_invariant", some s.invariant),
        ("hud_observable", some s.observable), ("hud_status", some s.status)]
    for (k, v) in want do
      unless field k == v do
        errs := errs.push s!"Dist/PAPERS.yaml {b.id}: {k} is {field k}; TTLib (TTLib/Books/Series.lean) says {v}"
  unless errs.isEmpty do throw <| IO.userError ("\n".intercalate errs.toList)
  IO.println s!"books: Dist/PAPERS.yaml's book entries agree with TTLib ({books.length - absent.size} books)\
    {if absent.isEmpty then "" else s!"; not in Dist yet: {", ".intercalate absent.toList}"}"
