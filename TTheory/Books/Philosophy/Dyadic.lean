/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTheory.Labels
import DyadicField

/-!
# Philosophy · the ledger's DyadicField rows

Rows 36, 37 of the philosophy volume's Appendix A ledger, about `DyadicField.lean`.
Apart from `TTheory.Books.Philosophy` because DyadicField declares `J` at the root, as
SchwartzNuclear (through OSforGFF) does; `TTheory` does not import this module.
-/

namespace TTheory.Books.Philosophy

open TTheory TTheory.Label


def c36 : Claim where
  id := "Philosophy.ledger-36"
  text := "Dyadic propagator existence has a formal witness."
  statement := Nonempty (type_of% @dyadicPropagatorExists)

instance : Witness c36 := .of ⟨@dyadicPropagatorExists⟩


def c37 : Claim where
  id := "Philosophy.ledger-37"
  text := "Dyadic energy-lowering theorem is proved for non-negative fields and coupling."
  statement := Nonempty (type_of% @dyadic_energy_coupling_lowers) ∧
    Nonempty (type_of% @dyadic_energy_coupling_lowers_ℝ)

instance : Witness c37 := .of ⟨⟨@dyadic_energy_coupling_lowers⟩,
    ⟨@dyadic_energy_coupling_lowers_ℝ⟩⟩

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([kernelVerified], c36),
   ([kernelVerified], c37)]

#labels ledger

/-- The volume's claims: its ledger. -/
def claims : List Claim := ledger.map (·.2)

#status claims

end TTheory.Books.Philosophy
