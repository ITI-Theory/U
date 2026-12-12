/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Lean

/-!
# The media: the marks, the assets, their story (one place)

The author, 11 Dec 2026: "have the 'media' strategy, the history, etc, sorted ... in one place ... in ttlib as assets,
and the text too". Everything [T]-Theory puts into the world as a sign lives here: the two marks and where each is
used; every sticker, label and QR code, with the address it must carry and whether it is already out in the world;
the story of the mark, dated, each fact with its evidence; and the short texts that are printed about it. The long
text, the Field Realism manifesto of 28 May 2026, is retired: kept as written in the author's archive
(`Me/archive/ITI-Theory-U/cultural-field-phenomenon-V1`), its lasting parts carried here. `make ttlib` writes
TTLib/data/media.json; the drawings are made from it by `make -C lib/images/sticker`,
and Sherlock checks every code against it (`make -C sherlock media`), drawing them all on one sheet.

Checked here (theorems): the ids are unique; the story is in order; every asset still in use carries the web's
address; every code already printed has its address on the list that must never break. As Lean reads this file, each
commit given as evidence exists and carries its date, and each chat given as evidence exists (where `Me` is checked
out beside the ITI-Theory repositories).
-/

namespace TTLib.Media

open Lean

/-! ## The marks -/

/-- The two marks (the author, 11 Dec 2026: "in the papers just [T], in the books [T]-Theory ... on stickers id like to
    have both"). The symbol is the man in the square in the circle (10 Aug 2026); the wordmark is the name. -/
inductive Mark where
  | symbol
  | wordmark
  | none
  deriving DecidableEq, Repr

def Mark.text : Mark → String
  | .symbol => "[T]"
  | .wordmark => "[T]-Theory"
  | .none => ""

def Mark.name : Mark → String
  | .symbol => "symbol"
  | .wordmark => "wordmark"
  | .none => "none"

/-- Where a kind of document or object puts the mark. -/
inductive Use where
  | paper
  | book
  | roundSticker
  | label
  | web
  deriving DecidableEq, Repr

/-- The rule: a paper carries the symbol (a small sign is enough on an academic object); a book, the web and a label
    carry the name, where someone has to read what it is; the round sticker carries the symbol alone, since a word
    beside it would sit outside the square. The set of stickers carries both. -/
def Use.mark : Use → Mark
  | .paper => .symbol
  | .book => .wordmark
  | .roundSticker => .symbol
  | .label => .wordmark
  | .web => .wordmark

/-! ## The places a code can point to -/

/-- A place and its address. -/
structure Place where
  id : String
  address : String
  deriving DecidableEq, Repr

def web : Place := ⟨"web", "https://www.t-theory.org/"⟩
def githubOrg : Place := ⟨"github-org", "https://github.com/ITI-Theory"⟩

/-! ## The assets -/

/-- What an asset is for: in use, already out in the world (its address must keep working for good), or kept only as
    provenance. -/
inductive Status where
  | current
  | printed
  | provenance
  deriving DecidableEq, Repr

def Status.name : Status → String
  | .current => "current"
  | .printed => "printed"
  | .provenance => "provenance"

/-- An asset: its id, its file (from U's root), its form and size, the mark it carries, the place its code points to
    (if it has one), its status, the drawing it is made from, and a note. -/
structure Asset where
  id : String
  file : String
  form : String
  mark : Mark
  place : Option Place
  status : Status
  source : String
  note : String

/-- Every asset. The drawings are the author's: the round sticker of 28 May 2026 (the JPG: a black square, the circle
    defined in it by a white line, the thin [T], the QR) and the label of 16 May 2026; a new asset keeps the drawing
    and changes only its code. -/
def assets : List Asset := [
  { id := "sticker", file := "lib/images/sticker/tt-sticker-t-theory-org.png", form := "round sticker, 800 x 800 px",
    mark := .symbol, place := some web, status := .current, source := "lib/images/sticker/tt-qr-github-t-theory.jpg",
    note := "the author's sticker, only its code changed (11 Dec 2026); on title pages, cheat sheets, Dist" },
  { id := "label-symbol", file := "lib/images/sticker/tt-label-symbol.png",
    form := "label A, 36 mm tape (TZe-S261), 32 x 55 mm at 360 dpi", mark := .symbol, place := some web,
    status := .current, source := "paper/figures/t-theory-label-pt900.png",
    note := "the author's label, only its code changed" },
  { id := "label-wordmark", file := "lib/images/sticker/tt-label-wordmark.png",
    form := "label B, 36 mm tape (TZe-S261), 32 mm wide at 360 dpi", mark := .wordmark, place := some web,
    status := .current, source := "the label's style (Courier, black on white)",
    note := "the name, the code and the address in plain text, for those who do not scan" },
  { id := "label-strip", file := "lib/images/sticker/tt-label-strip.png",
    form := "label C, 24 mm tape (TZe-251), 18 mm high at 360 dpi", mark := .wordmark, place := none,
    status := .current, source := "the label's style (Courier, black on white)",
    note := "one line, no code: for spines, cables and small gear, where a code is too small to scan" },
  { id := "qr", file := "lib/images/sticker/tt-qr-t-theory-org.png", form := "QR code, 800 x 800 px",
    mark := .none, place := some web, status := .current, source := "lib/images/sticker/tt-qr-t-theory-org.svg",
    note := "the canonical code: every drawing's code is taken from its SVG" },
  { id := "qr-print", file := "lib/images/sticker/tt-qr-t-theory-org-print.png", form := "QR code, 800 x 800 px",
    mark := .none, place := some web, status := .current, source := "lib/images/sticker/tt-qr-t-theory-org.svg",
    note := "the canonical code, opaque, for print" },
  { id := "sticker-github", file := "lib/images/sticker/tt-qr-github-t-theory.jpg", form := "round sticker, 800 x 800 px",
    mark := .symbol, place := some githubOrg, status := .printed, source := "the author, 28 May 2026",
    note := "the original drawing; printed and out in the world" },
  { id := "sticker-github-png", file := "lib/images/sticker/tt-qr-github-t-theory.png", form := "round sticker",
    mark := .symbol, place := some githubOrg, status := .printed, source := "the JPG, later; lost the square",
    note := "provenance of the drawing; printed" },
  { id := "sticker-github-print", file := "lib/images/sticker/tt-qr-github-t-theory-print.png", form := "round sticker",
    mark := .symbol, place := some githubOrg, status := .printed, source := "the JPG, later; lost the square",
    note := "provenance of the drawing; printed" },
  { id := "label-github", file := "paper/figures/t-theory-label-pt900.png", form := "label, 32 x 55 mm",
    mark := .symbol, place := some githubOrg, status := .printed, source := "the author, 16 May 2026",
    note := "the original label" },
  { id := "dist-sticker", file := "../Dist/stuff/t-theory-sticker.png", form := "round sticker, the download",
    mark := .symbol, place := some web, status := .current, source := "lib/images/sticker/tt-sticker-t-theory-org.png",
    note := "Dist's copy of the sticker (`make stuff`); until 11 Dec 2026 the GitHub one, which stays printed" },
  { id := "dist-label-symbol", file := "../Dist/stuff/t-theory-label-symbol.png", form := "label A, the download",
    mark := .symbol, place := some web, status := .current, source := "lib/images/sticker/tt-label-symbol.png",
    note := "Dist's copy (`make stuff`)" },
  { id := "dist-label-wordmark", file := "../Dist/stuff/t-theory-label-wordmark.png", form := "label B, the download",
    mark := .wordmark, place := some web, status := .current, source := "lib/images/sticker/tt-label-wordmark.png",
    note := "Dist's copy (`make stuff`)" },
  { id := "dist-label-strip", file := "../Dist/stuff/t-theory-label-strip.png", form := "label C, the download",
    mark := .wordmark, place := none, status := .current, source := "lib/images/sticker/tt-label-strip.png",
    note := "Dist's copy (`make stuff`)" }]

/-- The addresses that must never break: every place a printed code points to. -/
def mustKeep : List String := ["https://github.com/ITI-Theory", "https://www.t-theory.org/"]

theorem ids_unique : (assets.map (·.id)).Nodup := by decide

/-- Every asset in use that carries a code carries the web's address. -/
theorem current_point_to_web :
    (assets.filter (·.status == .current)).all (fun a => a.place.all (· == web)) = true := by decide

/-- Every printed code's address is one that must never break. -/
theorem printed_kept :
    (assets.filter (·.status == .printed)).all (fun a => a.place.all (mustKeep.contains ·.address)) = true := by decide

/-! ## The texts -/

/-- A short text printed about the mark, with where it is printed and its state. -/
structure Text where
  id : String
  text : String
  where_ : String
  state : String

def texts : List Text := [
  { id := "vitruvian", where_ := "the colophon (the last page of a book)", state := "draft, 10 Aug 2026; the author's",
    text := "The symbol on the cover is a man. [T], two brackets and a letter, is the Vitruvian figure for an age \
      that measures not geometry but dynamics. Da Vinci inscribed the body in a circle and a square to show that \
      proportion is universal. The brackets contain a tensor field to show that feeling is." },
  { id := "tensor-trance", where_ := "the colophon, after the Vitruvian text", state := "draft, 10 Aug 2026",
    text := "The T stands for Tensor. It also stands for Trance. The pun only works if the mathematics is real." },
  { id := "manifesto", where_ := "the art's label (docs/PRINT.md); first declared in the manifesto of 28 May 2026",
    state := "the label stands; the manifesto retired, 12 Dec 2026",
    text := "Field Realism: the Field Realists say the field is real." }]

/-! ## The story -/

/-- A dated fact of the mark's story and its evidence: `"U 60110e2b"` (a repository and a commit) or `"chat FILE"` (a
    chat in Me/chats). -/
structure Moment where
  id : String
  date : Nat × Nat × Nat
  what : String
  evidence : String

def story : List Moment := [
  { id := "mark", date := (2026, 5, 6), evidence := "chat Tau cross.md",
    what := "the mark chosen: [T], always in brackets, a tau cross; typefaces weighed (Lean, Russell, Knuth: IBM \
      Plex Serif, Concrete Roman); the microdot, a hidden point to zoom into, from the spies' microdots" },
  { id := "label", date := (2026, 5, 16), evidence := "chat Inbox/20260516_230924_vscode_Quantum_acoustic_architecture_design.md",
    what := "the label for the Brother PT-P900Wc: the [T] above the code, black on white, 32 x 55 mm on 36 mm tape" },
  { id := "sticker", date := (2026, 5, 28), evidence := "U 60110e2b",
    what := "the sticker committed: a black square, the circle defined by a white line, the thin [T], the code to \
      GitHub; with it the label" },
  { id := "field-realism", date := (2026, 5, 28), evidence := "U 60110e2b",
    what := "Field Realism declared: the manifesto [T]-Theory: A Cultural Field Phenomenon, the mark read through Da \
      Vinci's Vitruvian Man (the brackets as the circle and the square), Tensor and Trance" },
  { id := "print-spec", date := (2026, 6, 2), evidence := "U a1011f70",
    what := "the print specification locked: covers, foil, the sticker as dust jacket (since archived; docs/PRINT.md \
      keeps its decisions)" },
  { id := "vitruvian", date := (2026, 8, 10), evidence := "chat Inbox/20260612_184004_vscode_HAL_usage_update_needed.md",
    what := "the mark read as the Vitruvian figure: the T the man, the brackets the square, the circle the circle" },
  { id := "t-theory-org", date := (2026, 8, 26), evidence := "U d48e3734",
    what := "the code to t-theory.org made; the GitHub stickers kept, printed" },
  { id := "sticker-new-code", date := (2026, 12, 11), evidence := "U 2160a975",
    what := "the sticker's code changed to t-theory.org, the drawing kept; the two marks and the labels set out; \
      the media given one place, here" },
  { id := "manifesto-retired", date := (2026, 12, 12), evidence := "chat Inbox/20261127_033130_usc_chat_model.md",
    what := "the manifesto retired, kept as written in the author's archive: overtaken (the Vitruvian reading of \
      10 Aug, one field at every scale) and wrong for the release; Field Realism stays the art's label" }]

def Moment.iso (m : Moment) : String :=
  let pad := fun (n : Nat) => if n < 10 then s!"0{n}" else toString n
  s!"{m.date.1}-{pad m.date.2.1}-{pad m.date.2.2}"

def ordered : List Moment → Bool
  | a :: b :: rest => decide (a.date.1 < b.date.1 ∨ (a.date.1 = b.date.1 ∧ (a.date.2.1 < b.date.2.1 ∨
      (a.date.2.1 = b.date.2.1 ∧ a.date.2.2 ≤ b.date.2.2)))) && ordered (b :: rest)
  | _ => true

theorem story_ordered : ordered story = true := by decide

theorem story_ids_unique : (story.map (·.id)).Nodup := by decide

-- Each commit given as evidence exists and carries its date; each chat exists (where Me is checked out).
#eval show IO Unit from do
  for m in story do
    match m.evidence.splitOn " " with
    | ["U", commit] =>
      let out ← IO.Process.output
        { cmd := "git", args := #["log", "-1", "--format=%ad", "--date=short", commit] }
      if out.exitCode != 0 then throw <| IO.userError s!"media: {m.id}: no commit {commit}"
      unless out.stdout.trimAscii.toString == m.iso do
        throw <| IO.userError s!"media: {m.id}: {commit} is dated {out.stdout.trimAscii}, not {m.iso}"
    | _ =>
      let chats : System.FilePath := "../../Me/chats"
      if ← chats.isDir then
        let f := chats / String.mk (m.evidence.toList.drop 5)
        unless ← f.pathExists do throw <| IO.userError s!"media: {m.id}: no chat {f}"

/-! ## The data -/

def Asset.toJson (a : Asset) : Json :=
  Json.mkObj [("id", a.id), ("file", a.file), ("form", a.form), ("mark", a.mark.name), ("markText", a.mark.text),
    ("place", match a.place with | some p => Json.str p.id | none => Json.null),
    ("address", match a.place with | some p => Json.str p.address | none => Json.null),
    ("status", a.status.name), ("source", a.source), ("note", a.note)]

def toJson : Json :=
  Json.mkObj [
    ("marks", Json.mkObj [("symbol", Mark.symbol.text), ("wordmark", Mark.wordmark.text)]),
    ("uses", Json.mkObj [("paper", Use.paper.mark.name), ("book", Use.book.mark.name),
      ("roundSticker", Use.roundSticker.mark.name), ("label", Use.label.mark.name), ("web", Use.web.mark.name)]),
    ("places", Json.mkObj [(web.id, web.address), (githubOrg.id, githubOrg.address)]),
    ("assets", Json.arr (assets.map Asset.toJson).toArray),
    ("mustKeep", Json.arr (mustKeep.map Json.str).toArray),
    ("texts", Json.arr (texts.map fun t => Json.mkObj [("id", t.id), ("text", t.text), ("where", t.where_),
      ("state", t.state)]).toArray),
    ("story", Json.arr (story.map fun m => Json.mkObj [("id", m.id), ("date", m.iso), ("what", m.what),
      ("evidence", m.evidence)]).toArray)]

end TTLib.Media
