/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Chapters.MTheoryWeb
import TTLib.Papers.P20
import TTLib.Papers.P10
import TTLib.Papers.P1
import TTLib.Papers.Registry
import TTLib.Books.Series
import TTLib.Books.Works
import TTLib.Media

/-!
# What [T]-Theory is (ISS-175)

The author, 11 Dec 2026: "makes sense to have a central 'what is t-t', and thats not necessarily an abstract for a
paper, but should live in ttlib". Once, here: the statement; the key claims, each an existing TTLib claim cited by
name (its words, its label and its witness are the claim's own, never retyped); and the works, counted from TTLib.
`make ttlib` writes TTLib/data/programme.json: the splash, the home page and the Gateway read it, and a document cites
a key claim with `{{Claim id}}` (its words) or `{{Claim id | form=label}}` (its state, computed).

Checked here: the ids are unique. Each key claim's state is the model's, computed by `make -C sherlock export` and read
from bld/usc/model.json by the documents' filter; nothing is set here.
-/

namespace TTLib.Programme

open Lean TTLib

/-- The headline, the statement in four words (the splash's title). -/
def headline : String := "One field, every scale"

/-- The statement (the home page's words, the author's, 11 Dec 2026). -/
def statement : String :=
  "[T]-Theory is a research programme that proposes one field, read at every scale from the cosmos to a single \
  thought. It is papers, books, a Field Atlas, Lean proofs and an app; every claim carries its label: proved in Lean, \
  derived under stated assumptions, interpretive, or speculative."

/-- The products (the author, 1 Dec 2026). -/
def products : List (String × String) := [
  ("USF", "the Universal Somatic Field: the theory (the papers and books, and the theory as a Lean library)"),
  ("USM", "the Universal Soma Machine: the theory made visible, from the whole person to the cosmos"),
  ("USC", "the Universal Semantic Compiler: Sherlock, what documents claim, checked in Lean")]

/-- A key claim: an id for documents to cite, a short title, the claim itself, and the reading the documents give it
    beyond what the claim proves (empty when there is none). -/
structure Key where
  id : String
  title : String
  claim : Claim
  reading : String

/-- The key claims, in the order the documents give them. The first is the author's (11 Dec 2026: "a bottom up imp is
    more imp ... and should be one of t-theories key claims"). -/
def keys : List Key := [
  { id := "implements", title := "M-theory, built bottom up",
    claim := Chapters.MTheoryWeb.cImplements, reading := "" },
  { id := "eleven", title := "Eleven dimensions, a type isomorphism", claim := Papers.P20.cEleven,
    reading := "not a compactification, and no physical equivalence" },
  { id := "oscillator", title := "The field's response is an oscillator's", claim := Papers.P20.cPhyslibSHO,
    reading := "string theory's vibrating string read as the field's impulse response: interpretive" },
  { id := "memory", title := "Memory is damping", claim := Papers.P10.cPhyslibDamped,
    reading := "the memory time set by the damping, 2/γ while the field rings" },
  { id := "threshold", title := "A threshold for what is felt", claim := Papers.P1.cThreshold,
    reading := "the model's definition of a felt mode, not a measurement" }]

theorem key_ids_unique : (keys.map (·.id)).Nodup := by decide

/-! ## The data -/

/-- The key claims and the works, for the documents (their states are computed by `make -C sherlock export`; this
    file gives the words and the ids, the export the states). -/
def toJson : Json :=
  Json.mkObj [
    ("headline", headline),
    ("statement", statement),
    ("products", Json.arr (products.map fun (n, w) => Json.mkObj [("name", n), ("what", w)]).toArray),
    ("keys", Json.arr (keys.map fun k => Json.mkObj [("id", k.id), ("title", k.title), ("claim", k.claim.id),
      ("text", k.claim.text), ("reading", k.reading)]).toArray),
    ("marks", Json.mkObj [("symbol", Media.Mark.symbol.text), ("wordmark", Media.Mark.wordmark.text)]),
    ("papers", Papers.registry.length),
    ("thesisBooks", Books.Series.books.length)]

/-- The counts the documents cite, never typed: the dimensions of the eleven, summed from their parts
    (`Chapters.MTheoryWeb.tDims`; `{{Val dimensions | form=word}}`), and M-theory's (`Chapters.MTheoryWeb.dim .m11`;
    `{{Val m-theory-dimensions | form=word}}`). The same number, two facts: a sentence about M-theory cites M-theory's,
    and `Chapters.MTheoryWeb.t_to_m` proves the two equal. -/
def values : List Value :=
  [⟨"dimensions", Chapters.MTheoryWeb.tDims.sum,
    "the dimensions of the eleven: spacetime 4, the field 3, the limbic axis 1, the mind 3"⟩,
   ⟨"m-theory-dimensions", Chapters.MTheoryWeb.dim .m11, "M-theory's dimensions"⟩]

#guard values.map (·.value) == [11, 11]

end TTLib.Programme
