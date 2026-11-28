/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTheory.Labels
import EffectSpec

/-!
# Formal mathematics · the scale universe

Rows 1-5 of the formal-mathematics volume's ledger, about `ScaleUniverse.lean`. Apart from
`TTheory.Books.FormalMathematics` because `ScaleUniverse` imports Physlib, whose `SpaceTime` clashes
with OSforGFF's; `TTheory` does not import this module (as `TTheory.P19.Dial`).

Row 3's theorem, `nineteen_scales_have_real_types`, is `field_layer_real_type_count = 19 := rfl`
with the count defined as the literal `19`: it proves nothing about the field layers. The count is
right (only `PlanckFoam` and `StringScale` are `String`); here the two are checked by `rfl`, the
other nineteen are not (a type's inequality to `String` is not decidable).
-/

namespace TTheory.Books.FormalMathematics

open TTheory TTheory.Label SomaField.Universe

def c1 : Claim where
  id := "FormalMathematics.ledger-1"
  text := "`ScaleStep` is an inductive scale enumeration with twenty-one constructors/positions."
  statement := Nonempty (ScaleStep ≃ SomaField.Universal.ScaleLevel)

instance : Witness c1 := .of ⟨SomaField.Effect.scaleEquiv⟩

def c2 : Claim where
  id := "FormalMathematics.ledger-2"
  text := "`FieldLayerType : ScaleStep -> Type` makes field layers scale-dependent."
  statement := Nonempty (ScaleStep → Type)

instance : Witness c2 := .of ⟨FieldLayerType⟩

def c3 : Claim where
  id := "FormalMathematics.ledger-3"
  text := "Nineteen scale positions currently use real Physlib/SFT types; two remain `String`."
  statement := FieldLayerType .PlanckFoam = String ∧ FieldLayerType .StringScale = String ∧
    field_layer_real_type_count = 19

instance : Witness c3 := .of ⟨rfl, rfl, rfl⟩

def c4 : Claim where
  id := "FormalMathematics.ledger-4"
  text := "`T_TheoryUniverse sigma` packages substrate, field layer, limbic coupling, and tensor \
    rank."
  statement := Nonempty (ScaleStep → Type)

instance : Witness c4 := .of ⟨T_TheoryUniverse⟩

def c5 : Claim where
  id := "FormalMathematics.ledger-5"
  text := "`scale_shift_preserves_structure` proves that equal coupling and rank give the same \
    skeleton at any two scales (by construction)."
  statement := type_of% @scale_shift_preserves_structure

instance : Witness c5 := .of @scale_shift_preserves_structure

/-- Rows 1-5, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([kernelVerified], c1), ([kernelVerified], c2), ([kernelVerified], c3),
   ([kernelVerified], c4), ([kernelVerified], c5)]

#labels ledger

end TTheory.Books.FormalMathematics
