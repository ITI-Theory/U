/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Equations
import TTLib.Concepts
import TTLib.History
import TTLib.Papers.Registry
import TTLib.Books.Series
import TTLib.Books.Works

/-!
# Where TTLib is cited (ISS-168)

The documents cite TTLib by id: `{{Eq id}}`, `{{Level id}}`, `{{Val id}}`, `{{When id}}`, `{{Book folder}}`
(lib/format/ttlib.lua). This report reads every document (the papers, the books and their cheat sheets, the Field
Atlas and the course, the levels' pages), finds each citation, and decides here:
- that every cited id is TTLib's (an unknown id fails the run, at its document and line);
- for each id, where it is cited: the document, the line, and its link target as ttlib.lua makes it: a displayed
  equation's, numbered (`eq-<id>`, then `eq-<id>-2` ...; a document's own build); a level's, `level-<id>`, once per
  document (on the `{{Levels}}` dial if it has one, else at the first citation); with the built HTML and PDF
  where the document has them (a paper's `bld/papers/<slug>`, a book's `bld/books/<pdf>`, a sheet's and its body's
  `bld/books/booklet-<folder>.pdf`, the shared body's the Gateway's sheet);
- which of TTLib's ids no document cites.

The app's "?" and the Library read `bld/usc/ttlib-index.json` (ISS-168): a control's equation, level or value
lists the documents that cite it. `make -C sherlock ttlib-index`, from U's root `lake env lean
sherlock/report/TTLibIndex.lean`.
-/

open Lean TTLib

namespace TTLibIndex

/-- A citation: the macro, the id, the document (U-relative), its line, and a displayed equation's link target. -/
structure Cite where
  kind : String
  id : String
  doc : String
  line : Nat
  anchor : Option String

/-- The macros that cite an id. `{{Levels}}` (the whole dial) cites none. -/
def kinds : List String := ["Eq", "Level", "Val", "When", "Book"]

def trimChars (cs : List Char) : List Char :=
  ((cs.dropWhile Char.isWhitespace).reverse.dropWhile Char.isWhitespace).reverse

/-- Each `{{Name id ...}}` in a line, as (Name, id). -/
def scanLine (s : String) : List (String × String) :=
  ((s.splitOn "{{").drop 1).filterMap fun part =>
    let body := ((part.splitOn "}}").headD "").toList
    let cs := body.dropWhile Char.isWhitespace
    let name := String.ofList (cs.takeWhile Char.isAlpha)
    let rest := (cs.dropWhile Char.isAlpha).dropWhile Char.isWhitespace
    let id := String.ofList (rest.takeWhile fun c => !(c.isWhitespace || c == '|' || c == '}'))
    if kinds.contains name && !id.isEmpty then some (name, id) else none

/-- A displayed equation: an `{{Eq ...}}` alone in its paragraph (the blank lines around it), as ttlib.lua's. -/
def displayed (lines : Array String) (i : Nat) : Bool :=
  let blank := fun (j : Nat) => j >= lines.size || (trimChars (lines[j]!).toList).isEmpty
  let t := trimChars (lines[i]!).toList
  let s := String.ofList t
  s.startsWith "{{" && s.endsWith "}}" && (s.splitOn "{{").length == 2 &&
    (i == 0 || blank (i - 1)) && blank (i + 1)

/-- The line of a `{{Levels}}` dial (alone in its paragraph), if the document has one. -/
def dialLine (lines : Array String) : Option Nat :=
  (List.range lines.size).find? fun i =>
    let s := String.ofList (trimChars (lines[i]!).toList)
    (s == "{{Levels}}" || (s.startsWith "{{Levels" && (s.splitOn "form=brief").length > 1)) && displayed lines i

/-- The citations of one document: its displayed equations numbered in order; each level's target once, on the
    dial (which cites every level) if there is one, else at its first citation. -/
def scanDoc (doc : String) (text : String) : List Cite := Id.run do
  let lines := (text.splitOn "\n").toArray
  let dial := dialLine lines
  let mut seen : List (String × Nat) := []
  let mut levelsSeen : List String := []
  let mut out : Array Cite := #[]
  if let some j := dial then
    for id in Levels.atlas do
      out := out.push { kind := "Level", id := id, doc := doc, line := j + 1, anchor := some s!"level-{id}" }
  for i in [0:lines.size] do
    for (k, id) in scanLine lines[i]! do
      let mut anchor := none
      if k == "Eq" && displayed lines i then
        let n := ((seen.find? (·.1 == id)).map (·.2)).getD 0 + 1
        seen := (id, n) :: seen.filter (·.1 != id)
        anchor := some (if n == 1 then s!"eq-{id}" else s!"eq-{id}-{n}")
      if k == "Level" && dial.isNone && !levelsSeen.contains id then
        levelsSeen := id :: levelsSeen
        anchor := some s!"level-{id}"
      out := out.push { kind := k, id := id, doc := doc, line := i + 1, anchor := anchor }
  return out.toList

/-- TTLib's ids, by macro. -/
def known (k : String) : List String :=
  match k with
  | "Eq" => catalogue.map (·.id)
  | "Level" => Levels.atlas
  | "Val" => (values ++ Papers.values ++ Mode.values ++ Books.Series.values ++ Books.Works.values).map (·.id)
  | "When" => History.events.map (·.id)
  | "Book" => Books.Series.books.map (·.folder)
  | _ => []

/-- A document's builds, decided from its place: a paper's, a book's (its `pdf` name in the series), a sheet's. -/
def builds (doc : String) : Option String × Option String :=
  match doc.splitOn "/" with
  | ["paper", "soma", slug, file] =>
      if file == slug ++ ".md" then (some s!"bld/papers/{slug}.html", some s!"bld/papers/{slug}.pdf") else (none, none)
  | ["books", "T-Theory", "booklet", "booklet_body.md"] => (none, some "bld/books/booklet-gateway.pdf")
  | ["books", "T-Theory", folder, file] =>
      match Books.Series.books.find? (·.folder == folder) with
      | some b =>
          if file == s!"book-{folder}.md" then (some s!"bld/books/{b.pdf}.html", some s!"bld/books/{b.pdf}.pdf")
          else if file == s!"booklet-{folder}.md" || file == s!"booklet-{folder}-body.md" then
            (none, some s!"bld/books/booklet-{folder}.pdf")
          else (none, none)
      | none => (none, none)
  | _ => (none, none)

/-- The documents: Markdown under these roots, without retired files, translations, READMEs or scratch folders. -/
def roots : List System.FilePath := ["paper/soma", "books/T-Theory", "Part2/book", "registry/levels"]

def wanted (p : System.FilePath) : Bool :=
  let s := p.toString.replace "\\" "/"
  let name := p.fileName.getD ""
  p.extension == some "md" && !(s.splitOn "OBSOLETE").length > 1 && !name.startsWith "README" &&
    !([".de.md", ".fr.md", ".it.md", ".es.md"].any fun e => name.endsWith e) &&
    !((s.splitOn "/").any (·.startsWith "."))

def citeJson (c : Cite) : Json :=
  let (html, pdf) := builds c.doc
  let opt := fun (o : Option String) => (o.map Json.str).getD Json.null
  Json.mkObj [("doc", c.doc), ("line", c.line), ("anchor", opt c.anchor), ("html", opt html), ("pdf", opt pdf)]

end TTLibIndex

open TTLibIndex in
#eval show IO Unit from do
  let mut docs : Array String := #[]
  for r in roots do
    if ← r.pathExists then
      for p in ← r.walkDir (fun d => pure !((d.fileName.getD "").startsWith ".")) do
        if wanted p then docs := docs.push (p.toString.replace "\\" "/")
  docs := docs.qsort (· < ·)
  let mut cites : Array Cite := #[]
  for d in docs do
    cites := cites ++ (scanDoc d (← IO.FS.readFile d)).toArray
  let unknown := cites.filter fun c => !(known c.kind).contains c.id
  unless unknown.isEmpty do
    throw <| IO.userError ("\n".intercalate (unknown.toList.map fun c =>
      s!"{c.doc}:{c.line}: {c.kind} `{c.id}` is not TTLib's"))
  let mut entries : Array Json := #[]
  let mut uncited : Array Json := #[]
  for k in kinds do
    let mut none_ : Array String := #[]
    for id in known k do
      let here := cites.filter fun c => c.kind == k && c.id == id
      if here.isEmpty then none_ := none_.push id
      else entries := entries.push (Json.mkObj [("kind", k), ("id", id),
        ("cited", Json.arr (here.map citeJson))])
    uncited := uncited.push (Json.mkObj [("kind", k), ("ids", Json.arr (none_.map Json.str))])
  IO.FS.createDirAll "bld/usc"
  IO.FS.writeFile "bld/usc/ttlib-index.json" ((Json.mkObj [
    ("source", "sherlock/report/TTLibIndex.lean: where each TTLib id is cited (ISS-168)"),
    ("ids", Json.arr entries), ("uncited", Json.arr uncited)]).pretty ++ "\n")
  let anchors := (cites.filter fun c => c.kind == "Eq" && c.anchor.isSome).size
  let levelAnchors := (cites.filter fun c => c.kind == "Level" && c.anchor.isSome).size
  let cited := ", ".intercalate (kinds.map fun k =>
    let n := ((cites.filter (·.kind == k)).map (·.id)).toList.eraseDups.length
    s!"{k} {n} of {(known k).length}")
  let ndocs := (cites.map (·.doc)).toList.eraseDups.length
  IO.println s!"ttlib-index: {cites.size} citations in {ndocs} of {docs.size} documents ({anchors} displayed equations and {levelAnchors} levels with link targets); TTLib's ids cited: {cited} -> bld/usc/ttlib-index.json"
