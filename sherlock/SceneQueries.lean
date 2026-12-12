/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import ScenesData

/-!
# The scenes the books ask of the Soma Machine (the {{Scene}} tag)

A `{{Scene id | where | what}}` tag in a book or paper is a requirement, stated where the science is; registry/
scenes-built.yaml says what is built against it. Run by `make -C sherlock scenes`: the build fails if a built scene answers
no tag (an orphan) or a tag's id is used twice for different scenes; the lists say what is wanted, partly built and
built, the UAT's walk through the machine.
-/

open ScenesData

/-- The ids the books and papers ask for, once each. -/
def wantedIds : List String := (tags.map (·.1)).eraseDups

/-- A tag's id asked for with two different texts (where or what): a clash, not a repeat. -/
def clashes : List String :=
  wantedIds.filter fun i => ((tags.filter (·.1 == i)).map fun t => (t.2.1, t.2.2.1)).eraseDups.length > 1

/-- The state of a wanted scene: built, partial, or wanted. -/
def state (i : String) : String :=
  match built.find? (·.1 == i) with
  | some b => b.2.1
  | none => "wanted"

/-- Built or partial scenes that no tag asks for. -/
def orphans : List String := (built.map (·.1)).filter fun i => !wantedIds.contains i

#guard orphans == []
#guard clashes == []

#eval s!"{wantedIds.length} scenes asked for: {(wantedIds.filter (state · == "built")).length} built, \
  {(wantedIds.filter (state · == "partial")).length} partial, {(wantedIds.filter (state · == "wanted")).length} wanted"

-- Each scene: its id, its state, where, and the file that asks for it.
#eval wantedIds.map fun i =>
  let t := (tags.find? (·.1 == i)).get!
  (i, state i, t.2.1, t.2.2.2.1)
