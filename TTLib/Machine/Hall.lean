/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Papers.P10
import TTLib.Core.Basic
import SomaPhilosophy

/-!
# The hall of philosophers (ISS-142, the philosophy ideas, (7))

A door for each thinker on the Soma Machine's philosophy band (`SomaPhilosophy.Thinker`, in the order of
`registry/eras.yaml`, in Russell's three books), and for the two the programme's philosophy file also models
(Gabriel's fields of sense, Cantor's diagonal). Each door's claim is what [T]-Theory reads in that thinker;
its state is computed, so the door glows as bright as its claim stands. A thinker the model does not yet read
has an open claim (in the book's words for that thinker): the dark doors are the list of what to model next. The app's hall and its quiet map read
these doors (`hallData` in `TTLib.Tools.Export`, merged with the states by `sherlock/appaudit.py hall`).
-/

namespace TTLib.Machine.Hall

open TTLib SomaPhilosophy

/-- A door: the thinker, where it stands on the band, Russell's book, and its claim. -/
structure Door where
  id : String
  name : String
  order : Nat
  book : String
  claim : Claim

def bookName : RussellBook → String
  | .ancient => "ancient" | .catholic => "catholic" | .modern => "modern"

/-- A thinker the model does not yet read: an open claim, named. -/
opaque notYetRead (thinker : String) : Prop

def unread (id name gist : String) : Claim where
  id := s!"Hall.{id}"
  text := s!"{name}: {gist} (not yet read by the model)."
  statement := notYetRead id

def cSpinoza : Claim where
  id := "Hall.spinoza"
  text := "Spinoza: one state, two descriptions. Equal states have equal body and mind descriptions \
    (parallelism), and the body description does not fix the mind's (monism without reduction)."
  statement := Nonempty (type_of% @parallelism) ∧ Nonempty (type_of% @body_does_not_fix_mind)

instance : Witness cSpinoza := .of ⟨⟨@parallelism⟩, ⟨@body_does_not_fix_mind⟩⟩

def cKant : Claim where
  id := "Hall.kant"
  text := "Kant: an appearance is the observer's categories applied to the thing in itself; the same \
    categories give the same appearance, and different things in themselves can look the same."
  statement := Nonempty (type_of% @same_categories_same_appearance) ∧ Nonempty (type_of% @noumenon_not_recoverable)

instance : Witness cKant := .of ⟨⟨@same_categories_same_appearance⟩, ⟨@noumenon_not_recoverable⟩⟩

def cGabriel : Claim where
  id := "Hall.gabriel"
  text := "Gabriel: a field of sense zoomed to another scale keeps its rules and its rationality, and \
    zooming twice is zooming once."
  statement := Nonempty (type_of% @zoom_preserves_rules) ∧ Nonempty (type_of% @zoom_preserves_rational) ∧
    Nonempty (type_of% @zoom_zoom)

instance : Witness cGabriel := .of ⟨⟨@zoom_preserves_rules⟩, ⟨@zoom_preserves_rational⟩, ⟨@zoom_zoom⟩⟩

def cCantor : Claim where
  id := "Hall.cantor"
  text := "Cantor (and Russell's rule): no level holds a complete model of itself, and the level above \
    represents every part of it: maps nest forever, the territory never does."
  statement := Nonempty (type_of% @nest_maps_not_territory.{0})

instance : Witness cCantor := .of ⟨@nest_maps_not_territory.{0}⟩

/-- Russell's History as the band's order: forward in time never goes back a book. -/
def cRussell : Claim where
  id := "Hall.russell"
  text := "Russell: the band's thinkers fall into his History's three books in time order."
  statement := ∀ a b : Thinker, a.order ≤ b.order → a.book.index ≤ b.book.index

instance : Witness cRussell := .of book_monotone

/-- Heraclitus, as the book reads him: "P10's kernels depend on elapsed time; the response is history-laden, not a
    timeless classification" (derived-under-assumptions): the memory kernel's causality. -/
def cHeraclitus : Claim where
  id := "Hall.heraclitus"
  text := "Heraclitus: flow, fire, and the law of change. The response is history-laden: the kernel depends on \
    elapsed time and nothing ripples ahead of now (P10's retarded kernel)."
  statement := Papers.P10.cRetarded.statement

instance [h : Witness Papers.P10.cRetarded] : Witness cHeraclitus := .of h.proof
instance [r : Refutation Papers.P10.cRetarded] : Refutation cHeraclitus := .of r.disproof

/-- Aristotle, as the book reads him: "E_body ⊗ E_neural is a model of coupled organisation": the body-neural
    tensor of the core, form and matter as one organised state. -/
def cAristotle : Claim where
  id := "Hall.aristotle"
  text := "Aristotle: hylomorphism and organised nature. Body and neural organisation coupled as one state, \
    E_body ⊗ E_neural (the core's body-neural tensor)."
  statement := Core.cAffect.statement

instance [h : Witness Core.cAffect] : Witness cAristotle := .of h.proof

abbrev door (t : Thinker) (id name : String) (c : Claim) : Door :=
  { id, name, order := t.order, book := bookName t.book, claim := c }

/-- The doors, in the band's order; Gabriel and Cantor after it, Russell at the entrance. -/
def doors : List Door :=
  [ { id := "russell", name := "Russell", order := 0, book := "entrance", claim := cRussell },
    door .heraclitus "heraclitus" "Heraclitus" cHeraclitus,
    door .parmenides "parmenides" "Parmenides" (unread "parmenides" "Parmenides" "the attractor of permanence"),
    door .socrates "socrates" "Socrates" (unread "socrates" "Socrates" "ethical perturbation and civic response"),
    door .plato "plato" "Plato" (unread "plato" "Plato" "forms, education, and the politics of order"),
    door .aristotle "aristotle" "Aristotle" cAristotle,
    door .augustine "augustine" "Augustine" (unread "augustine" "Augustine" "inwardness under authority"),
    door .aquinas "aquinas" "Aquinas" (unread "aquinas" "Aquinas" "the great integration"),
    door .ockham "ockham" "Ockham" (unread "ockham" "Ockham" "liberty, nominalism, and the loosening of the field"),
    door .descartes "descartes" "Descartes" (unread "descartes" "Descartes" "certainty by separation"),
    door .spinoza "spinoza" "Spinoza" cSpinoza,
    door .locke "locke" "Locke" (unread "locke" "Locke" "experience and moderate liberty"),
    door .leibniz "leibniz" "Leibniz" (unread "leibniz" "Leibniz" "monads and pre-established order"),
    door .hume "hume" "Hume" (unread "hume" "Hume" "bundle, habit, and the edge of dissolution"),
    door .kant "kant" "Kant" cKant,
    door .hegel "hegel" "Hegel" (unread "hegel" "Hegel" "history as structured response"),
    { id := "gabriel", name := "Gabriel", order := 15, book := "after", claim := cGabriel },
    { id := "cantor", name := "Cantor", order := 16, book := "after", claim := cCantor } ]

/-- Every thinker on the band has a door. -/
theorem every_thinker_a_door : doors.length = 18 := rfl

def claims : List Claim := doors.map (·.claim)

#status claims

end TTLib.Machine.Hall
