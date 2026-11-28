/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTheory.Labels
import DyadicField

/-!
# The course · its DyadicField claim

Row 43 of the course (chapter 8, two people). Apart from `TTheory.Course` because DyadicField
declares `J` at the root, as SchwartzNuclear (through OSforGFF) does; `TTheory` does not import
this module (as `TTheory.Books.Philosophy.Dyadic`).
-/

namespace TTheory.Course

open TTheory TTheory.Label

def c43 : Claim where
  id := "Course.two-people-43"
  text := "Coupling lowers the energy of matching states in two coupled landscapes"
  statement := Nonempty (type_of% @dyadic_energy_coupling_lowers) ∧
    Nonempty (type_of% @dyadic_energy_coupling_lowers_ℝ)

instance : Witness c43 := .of ⟨⟨@dyadic_energy_coupling_lowers⟩, ⟨@dyadic_energy_coupling_lowers_ℝ⟩⟩

/-- The row, with the course's label. -/
def ledger : List (List Label × Claim) := [([derivedUnderAssumptions], c43)]

#labels ledger

end TTheory.Course
