/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Series

/-!
# [T]-Theory's works: the Fractal Thesis and the other books (TTLib)

The author, 11 Dec 2026: "the fractal thesis (FT), the 0-15 ... they are all part of t-theory, but not the FT"; and on
the names: "i started with 3 papers, thought, write a thesis ... then it grew ... it became clear the thesis itself was
fractal ... then ... an entire research programme ... the programme itself is not fractal". So: [T]-Theory is the
research programme; its papers (`TTLib.Papers.registry`); the Fractal Thesis, Books 0 to 15 (`TTLib.Books.Series`); and
the other books, here, which belong to [T]-Theory but not to the thesis. Their counts are computed here, never typed:
`{{Val thesis-books}}`, `{{Val other-books}}`, `{{Val all-books}}`.
-/

namespace TTLib.Books.Works

open Lean

/-- What kind of book it is. -/
inductive Kind where
  | atlas | course | companion | gallery | art
  deriving DecidableEq, Repr

def Kind.name : Kind → String
  | .atlas => "atlas" | .course => "course" | .companion => "companion" | .gallery => "gallery" | .art => "art"

/-- A book of [T]-Theory outside the Fractal Thesis: its id, title and subtitle (its source's), its source folder, and
    where it is built (the PDF and HTML editions, `none` when it has no build). -/
structure Work where
  id : String
  title : String
  subtitle : String
  kind : Kind
  folder : String
  pdf : Option String
  html : Option String := none
  deriving Repr

/-- The other books, as their sources name them (11 Dec). -/
def others : List Work := [
  ⟨"atlas", "[T]-Theory: Field Atlas", "The Wave That Is Always There", .atlas, "Part2/book/field-atlas",
    some "bld/atlas/field-atlas-a3.pdf", none⟩,
  ⟨"course", "[T]-Theory: A Course", "Fields, response and scale, from the atom to the cosmos", .course,
    "Part2/book/field-atlas-textbook", some "bld/textbook/ttheory-course.pdf", none⟩,
  ⟨"background", "[T]-Theory: Background", "The course's companion: what to know first", .companion,
    "books/T-Theory/background", some "bld/books/book-background.pdf", none⟩,
  ⟨"gallery", "A Gallery of Thoughts", "The theory as pictures, room by room", .gallery,
    "Part2/book/gallery-of-thoughts", some "bld/gallery/gallery-of-thoughts-a3.pdf", none⟩,
  ⟨"cultural", "[T]-Theory: A Cultural Field Phenomenon", "From Tensor to Trance: The Art Programme of Soma-Field Research",
    .art, "Part2/book/t-theory", none, none⟩]

/-- No other book shares an id with another, or a folder with the Fractal Thesis's books. -/
theorem others_distinct : (others.map (·.id)).Nodup := by decide

#guard others.all fun w => !(Series.books.map (·.folder)).contains w.folder

/-- The counts the documents cite. -/
def values : List Value := [
  ⟨"thesis-books", Series.books.length, "the Fractal Thesis's books, Book 0 to Book 15"⟩,
  ⟨"other-books", others.length, "[T]-Theory's books outside the Fractal Thesis (the Atlas, the course, Background, the Gallery, the art programme)"⟩,
  ⟨"all-books", Series.books.length + others.length, "all of [T]-Theory's books"⟩]

#guard values.map (·.value) == [16, 5, 21]

def Work.toJson (w : Work) : Json :=
  let opt := fun (o : Option String) => (o.map Json.str).getD Json.null
  Json.mkObj [("id", w.id), ("title", w.title), ("subtitle", w.subtitle), ("kind", w.kind.name), ("folder", w.folder),
    ("pdf", opt w.pdf), ("html", opt w.html)]

/-- What `works.json` holds: the other books. -/
def toJson : Json := Json.arr (others.map Work.toJson).toArray

end TTLib.Books.Works
