/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTheory.Claims
import SomaPhilosophy

/-!
# The hall of philosophers (ISS-142, the philosophy ideas, (7))

A door for each thinker on the Soma Machine's philosophy band (`SomaPhilosophy.Thinker`, in the order of
`registry/eras.yaml`, in Russell's three books), and for the two the programme's philosophy file also models
(Gabriel's fields of sense, Cantor's diagonal). Each door's claim is what [T]-Theory reads in that thinker;
its state is computed, so the door glows as bright as its claim stands. A thinker the model does not yet read
has an open claim: the dark doors are the list of what to model next. The app's hall and its quiet map read
these doors (`hallData` in `TTheory.Export`, merged with the states by `sherlock/appaudit.py hall`).
-/

namespace TTheory.Hall

open TTheory SomaPhilosophy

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

abbrev door (t : Thinker) (id name : String) (c : Claim) : Door :=
  { id, name, order := t.order, book := bookName t.book, claim := c }

/-- The doors, in the band's order; Gabriel and Cantor after it, Russell at the entrance. -/
def doors : List Door :=
  [ { id := "russell", name := "Russell", order := 0, book := "entrance", claim := cRussell },
    door .heraclitus "heraclitus" "Heraclitus" (unread "heraclitus" "Heraclitus" "everything flows: a field in time"),
    door .parmenides "parmenides" "Parmenides" (unread "parmenides" "Parmenides" "what is, is one"),
    door .socrates "socrates" "Socrates" (unread "socrates" "Socrates" "the examined life"),
    door .plato "plato" "Plato" (unread "plato" "Plato" "forms behind appearances"),
    door .aristotle "aristotle" "Aristotle" (unread "aristotle" "Aristotle" "form in matter; the soul as the form of a body"),
    door .augustine "augustine" "Augustine" (unread "augustine" "Augustine" "time as the mind's distension"),
    door .aquinas "aquinas" "Aquinas" (unread "aquinas" "Aquinas" "the soul as the form of the body"),
    door .ockham "ockham" "Ockham" (unread "ockham" "Ockham" "do not multiply entities"),
    door .descartes "descartes" "Descartes" (unread "descartes" "Descartes" "two substances, mind and body"),
    door .spinoza "spinoza" "Spinoza" cSpinoza,
    door .locke "locke" "Locke" (unread "locke" "Locke" "the mind's ideas from experience"),
    door .leibniz "leibniz" "Leibniz" (unread "leibniz" "Leibniz" "monads, each mirroring the whole"),
    door .hume "hume" "Hume" (unread "hume" "Hume" "the self as a bundle of perceptions"),
    door .kant "kant" "Kant" cKant,
    door .hegel "hegel" "Hegel" (unread "hegel" "Hegel" "the dialectic: a state, its opposite, their synthesis"),
    { id := "gabriel", name := "Gabriel", order := 15, book := "after", claim := cGabriel },
    { id := "cantor", name := "Cantor", order := 16, book := "after", claim := cCantor } ]

/-- Every thinker on the band has a door. -/
theorem every_thinker_a_door : doors.length = 18 := rfl

def claims : List Claim := doors.map (·.claim)

#status claims

end TTheory.Hall
