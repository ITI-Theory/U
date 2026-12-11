/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Lean

/-!
# The programme's history, as dated facts (ISS-141, box 14)

The author, 10 Dec 2026, reading the philosophy book's "How It Was Made", dated in three places: "as this is the
history of T-T...should a lot go into TTLib as meta info?". The facts of the history live here, the telling in the
books: each event a date, the words a document may cite, and its evidence (a commit). The documents cite an event
(`{{When sherlock-built}}`: "October 2026") and never retype its date; lib/format/ttlib.lua reads
TTLib/data/history.json, which `make ttlib` writes.

Checked: the events are in order and their ids unique (theorems); and, as Lean reads this file, every commit
exists and carries the event's date (`git log`), so an event cannot be dated by hand.
-/

namespace TTLib.History

open Lean

/-- A calendar date. -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- `a` is on or before `b`. -/
def Date.le (a b : Date) : Bool :=
  a.year < b.year || (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))

/-- `2026-10-11`, as git writes it. -/
def Date.iso (d : Date) : String :=
  let pad := fun (n : Nat) => if n < 10 then s!"0{n}" else toString n
  s!"{d.year}-{pad d.month}-{pad d.day}"

/-- An event: its id, its date, the words a document may cite, and its evidence (`"U 456afa6c"`: a repository
    and a commit). -/
structure Event where
  id : String
  date : Date
  what : String
  evidence : String

/-- The events, in order. -/
def events : List Event := [
  { id := "books-rewritten", date := ⟨2026, 10, 1⟩, evidence := "U d4ed7f8d",
    what := "the domain books rewritten as source-owned volumes, no longer generated wrappers" },
  { id := "somafield-poles", date := ⟨2026, 10, 3⟩, evidence := "U 8d804647",
    what := "SomaField.lean's two sorries closed: a stored pattern near a propagator pole, a trajectory's first step" },
  { id := "sherlock-built", date := ⟨2026, 10, 11⟩, evidence := "U 456afa6c",
    what := "Sherlock built: OpenCyc in Lean 4 with Aesop, and its first affidavit (The Tensor)" },
  { id := "no-real-sorry", date := ⟨2026, 10, 12⟩, evidence := "U a37a1353",
    what := "the programme's Lean has no real sorry (the last of five closed)" },
  { id := "no-true-theorem", date := ⟨2026, 10, 13⟩, evidence := "U 641f3b44",
    what := "no theorem of the programme's Lean proves only True" },
  { id := "moriarty-built", date := ⟨2026, 10, 13⟩, evidence := "U d58b3b00",
    what := "Moriarty: mutation tests for Sherlock" },
  { id := "lean-model-begun", date := ⟨2026, 11, 27⟩, evidence := "U a3767373",
    what := "the theory as a Lean model: claims, witnesses and computed states (#status)" },
  { id := "ttlib-named", date := ⟨2026, 12, 9⟩, evidence := "U 327183b0",
    what := "TTLib, the library: Lean defines, the documents cite" },
  { id := "affidavits-lean", date := ⟨2026, 12, 10⟩, evidence := "U f8ee9cb4",
    what := "the affidavits are Lean: every one beside its document, checked as Lean reads it" }]

def chronological : List Event → Bool
  | a :: b :: rest => a.date.le b.date && chronological (b :: rest)
  | _ => true

theorem events_chronological : chronological events = true := by decide

theorem ids_unique : (events.map (·.id)).Nodup := by decide

def Event.toJson (e : Event) : Json :=
  Json.mkObj [("id", e.id), ("year", e.date.year), ("month", e.date.month), ("day", e.date.day),
    ("date", e.date.iso), ("what", e.what), ("evidence", e.evidence)]

-- Every event's evidence, read from git as Lean reads this file: the commit exists and carries the date.
#eval show IO Unit from do
  for e in events do
    let some (repo, commit) := (match e.evidence.splitOn " " with
        | [r, c] => some (r, c)
        | _ => none) | throw <| IO.userError s!"history: {e.id}: evidence is `repo commit`, not {e.evidence}"
    let dir := if repo == "U" then "." else s!"../{repo}"
    let out ← IO.Process.output
      { cmd := "git", args := #["-C", dir, "log", "-1", "--format=%ad", "--date=short", commit] }
    if out.exitCode != 0 then throw <| IO.userError s!"history: {e.id}: no commit {commit} in {repo}"
    let got := out.stdout.trimAscii.toString
    unless got == e.date.iso do
      throw <| IO.userError s!"history: {e.id}: {repo} {commit} is dated {got}, not {e.date.iso}"

end TTLib.History
