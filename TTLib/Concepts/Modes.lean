/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Lean.Data.Json
import TTLib.Concepts.Scale

/-!
# The emotional modes (TTLib concepts)

The axes of the emotional state vector `𝐞`, one component each: eight modes, the order fixed (a mode's `dim` is
its index in every array that holds a state). The River Film's score (P8) uses the first seven; P2's quantum
recap all eight. Defined once here; `paper/proofs/Movie.lean`, P2's experiment scripts, the score's readers and
the Soma Machine read them (`TTLib/data/modes.json`, written by `TTLib/Tools/DataExport.lean`).
-/

namespace TTLib

/-- An emotional mode. -/
inductive Mode where
  | safety | fear | curiosity | awe | grief | language | preverbal | shame
  deriving DecidableEq, Repr, Inhabited

namespace Mode

/-- Every mode, in order. -/
def all : List Mode := [safety, fear, curiosity, awe, grief, language, preverbal, shame]

/-- The mode's index in a state vector. -/
def dim : Mode → Nat
  | safety => 0 | fear => 1 | curiosity => 2 | awe => 3 | grief => 4 | language => 5 | preverbal => 6
  | shame => 7

/-- The short code the scores write (`S`, `F`, ... `PV`; Shame `Sh`). -/
def code : Mode → String
  | safety => "S" | fear => "F" | curiosity => "C" | awe => "A" | grief => "G" | language => "L"
  | preverbal => "PV" | shame => "Sh"

def name : Mode → String
  | safety => "Safety" | fear => "Fear" | curiosity => "Curiosity" | awe => "Awe" | grief => "Grief"
  | language => "Language" | preverbal => "Preverbal" | shame => "Shame"

/-- What the mode is. -/
def meaning : Mode → String
  | safety => "regulated and grounded (ventral vagal tone)"
  | fear => "threat activation and mobilisation"
  | curiosity => "approach, exploration and openness"
  | awe => "threshold-adjacent wonder, where the self's boundary dissolves"
  | grief => "loss and withdrawal (parasympathetic collapse)"
  | language => "symbolic, conceptual and narrative organisation"
  | preverbal => "the oldest, most diffuse and somatic: the deepest attractor"
  | shame => "social evaluation and self-concealment"

/-- The River Film's score (P8) uses the first seven; Shame stays at 0. -/
def riverFilm : List Mode := all.take 7

/-- The order is the dimension: `all` lists the modes by `dim`, each once. -/
theorem dims : all.map dim = List.range 8 := by decide

theorem riverFilm_no_shame : shame ∉ riverFilm := by decide

def toJson (m : Mode) : Lean.Json :=
  Lean.Json.mkObj [("dim", m.dim), ("code", m.code), ("name", m.name), ("meaning", m.meaning),
    ("river_film", riverFilm.contains m)]

/-- The counts the documents cite (`{{Val modes}}`, `{{Val river-film-modes}}`), never typed. -/
def values : List Value :=
  [⟨"modes", all.length, "the emotional modes, safety to shame"⟩,
   ⟨"river-film-modes", riverFilm.length, "the River Film's modes (all but shame)"⟩]

#guard values.map (·.value) == [8, 7]

end Mode

end TTLib
