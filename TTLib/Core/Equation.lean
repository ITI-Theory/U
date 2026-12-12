/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Lean.Data.Json

/-!
# An equation, once (ISS-141, TTLib)

Every equation the programme writes is an `Equation` here, defined once: its canonical LaTeX, its
symbols with their meanings, its default prose, where it comes from, its special cases, and the
Lean that holds it. The papers, the books, the registry and the app cite it by id (`{{Eq id}}`,
`lib/format/ttlib.lua`); a document may write its own "where ..." text, which Sherlock reads against
the default. The export (`TTLib/Tools/DataExport.lean`) writes `TTLib/data/equations.json`, the library's published
data (committed; `make ttlib-check` fails when it is stale).

A baseline equation (standard physics, as indexed from Penrose's *The Road to Reality*) is written
in our own words; a [T] form names its baseline and how it differs (`Difference`).
-/

namespace TTLib

open Lean

/-- A symbol of an equation: its LaTeX, what it stands for, and the concept it names (an id in the
    registry's concepts or vocabulary, empty when none). -/
structure Symbol where
  tex : String
  meaning : String
  concept : String := ""
  deriving Repr, Inhabited

/-- Where an equation comes from: a programme document (`P11`, `B-physics`), a registry place (a
    level, an example, an era), or a baseline source outside the programme. -/
inductive EqSource where
  | document (id : String)
  | registry (kind id : String)
  | baseline (ref : String)
  deriving Repr, Inhabited

/-- How a [T] form differs from its baseline: the Penrose catalogue's classes. -/
inductive Difference where
  | none
  | newNumber          -- A
  | newBehaviour       -- B
  | crossScale         -- C
  | reinterpretation   -- D
  | identicalInLimit   -- E
  deriving Repr, Inhabited, DecidableEq

/-- A special case of an equation: its name, the condition, and the equation it becomes. -/
structure EqCase where
  id : String
  condition : String
  tex : String
  deriving Repr, Inhabited

/-- An equation of the programme. `lean` names the definitions and theorems that hold it; written
    with double backticks, a name that does not exist does not compile. -/
structure Equation where
  id : String
  name : String
  family : String
  tex : String
  symbols : List Symbol := []
  prose : String := ""
  sources : List EqSource := []
  cases : List EqCase := []
  lean : List Name := []
  levels : List String := []
  /-- The id of the standard equation this one departs from (a `TTLib.Penrose` row), or empty; `TTLib.catalogue`
      proves every one names an equation it holds. -/
  baseline : String := ""
  difference : Difference := .none
  deriving Repr, Inhabited

namespace Equation

/-- The default "where ..." sentence, from the symbols: one place writes it, so it cannot disagree
    with them. Empty when the equation has no symbols. -/
def whereText (e : Equation) : String :=
  let parts := e.symbols.map fun s => s!"${s.tex}$ is {s.meaning}"
  match parts with
  | [] => ""
  | [p] => s!"where {p}."
  | ps => s!"where {", ".intercalate ps.dropLast}, and {ps.getLast!}."

end Equation

def EqSource.toJson : EqSource → Json
  | .document id => Json.mkObj [("document", id)]
  | .registry k id => Json.mkObj [("registry", k), ("id", id)]
  | .baseline r => Json.mkObj [("baseline", r)]

def Difference.code : Difference → String
  | .none => "" | .newNumber => "A" | .newBehaviour => "B" | .crossScale => "C"
  | .reinterpretation => "D" | .identicalInLimit => "E"

def Equation.toJson (e : Equation) : Json :=
  Json.mkObj [
    ("id", e.id), ("name", e.name), ("family", e.family), ("tex", e.tex),
    ("symbols", Json.arr (e.symbols.map fun s =>
      Json.mkObj [("tex", s.tex), ("meaning", s.meaning), ("concept", s.concept)]).toArray),
    ("where", e.whereText), ("prose", e.prose),
    ("sources", Json.arr (e.sources.map EqSource.toJson).toArray),
    ("cases", Json.arr (e.cases.map fun c =>
      Json.mkObj [("id", c.id), ("condition", c.condition), ("tex", c.tex)]).toArray),
    ("lean", Json.arr (e.lean.map fun n => Json.str n.toString).toArray),
    ("levels", Json.arr (e.levels.map Json.str).toArray),
    ("baseline", e.baseline), ("difference", e.difference.code)]

end TTLib
