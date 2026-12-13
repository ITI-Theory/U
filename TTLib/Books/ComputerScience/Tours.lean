/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Cslib.Foundations.Semantics.LTS.Basic
import TTLib.Core.Labels

/-!
# Computer Science: the tour language in Lean, on CSLib (ISS-176)

The soma-tour language (docs/TOUR-LANGUAGE.md) moves the Soma Machine through a list of views, one sentence each.
Until now its checks lived in Python (the app's generator). Here it has a grammar and a validator in Lean, and the
machine is a labelled transition system in the sense of the Lean Computer Science Library (CSLib's `LTS`, after
Sangiorgi and Montesi): from any view, a step labelled `s` goes to `s.view`. Proved: every tour is an execution of
the machine, a multistep transition (`LTS.MTr`) from its start to its last view (`tour_runs`); the guide's own
example passes the validator (`example_valid`).
-/

namespace TTLib.Books.ComputerScience.Tours

open TTLib

/-- One step of a tour: a view (as after `#` in a link), its sentence, its label, its dwell in seconds. -/
structure Step where
  view : String
  say : String
  label : Option Label := none
  dwell : Option Nat := none

structure Tour where
  title : String
  steps : List Step

/-- A step is well formed: a view and a sentence, and a dwell, if given, of 2 to 60 seconds. -/
def Step.ok (s : Step) : Bool :=
  !s.view.isEmpty && !s.say.isEmpty && (match s.dwell with | some d => 2 ≤ d && d ≤ 60 | none => true)

/-- An answer's tour: two to five well-formed steps (the guide's rule). -/
def Tour.valid (t : Tour) : Bool := 2 ≤ t.steps.length && t.steps.length ≤ 5 && t.steps.all Step.ok

/-- The Soma Machine as a labelled transition system: from any view, a step goes to its own view. -/
def machine : Cslib.LTS String Step where
  Tr := fun _ s v => v = s.view

/-- Where a tour ends, from a start view. -/
def final (start : String) (steps : List Step) : String := steps.foldl (fun _ s => s.view) start

/-- Every tour is an execution of the machine: a multistep transition from its start to its last view. -/
theorem tour_runs (start : String) (steps : List Step) : machine.MTr start steps (final start steps) := by
  induction steps generalizing start with
  | nil => exact Cslib.LTS.MTr.refl
  | cons s rest ih => exact Cslib.LTS.MTr.stepL rfl (ih s.view)

/-- The guide's worked example (docs/TOUR-LANGUAGE.md, "The block"). -/
def guideExample : Tour where
  title := "Weighing the dark"
  steps := [
    { view := "level=galactic-halo&lens=on&compare=1&contours=1",
      say := "Rotation curves stay flat far beyond the visible disc.", label := some .empiricalResult },
    { view := "q=dark-matter-spatial-vacuum",
      say := "The programme proposes that dark matter is three elevenths of the budget.",
      label := some .openHypothesis }]

theorem example_valid : guideExample.valid = true := by decide

def cTours : Claim where
  id := "ComputerScience.tours-are-executions"
  text := "The soma-tour language has a grammar and a validator in Lean, and the Soma Machine is a labelled \\
    transition system in CSLib's sense; every tour is an execution of it, a multistep transition from its start to \\
    its last view, and the guide's own example passes the validator."
  statement := (∀ (start : String) (steps : List Step), machine.MTr start steps (final start steps)) ∧
    guideExample.valid = true

instance : Witness cTours := .of ⟨tour_runs, example_valid⟩

/-- The chapter's claims. -/
def claims : List Claim := [cTours]

end TTLib.Books.ComputerScience.Tours
