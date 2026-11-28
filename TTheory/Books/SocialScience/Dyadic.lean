/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTheory.Labels
import DyadicField

/-!
# Social science · the ledger's DyadicField row

Row 5 of the social-science volume's ledger. Apart from `TTheory.Books.SocialScience` because
DyadicField declares `J` at the root, as SchwartzNuclear (through OSforGFF) does; `TTheory` does
not import this module (as `TTheory.Books.Philosophy.Dyadic`).
-/

namespace TTheory.Books.SocialScience

open TTheory TTheory.Label

def c5 : Claim where
  id := "SocialScience.ledger-5"
  text := "The dyadic propagator $G_{AB}(\\lambda)$ is defined from a block coupling matrix \
      $W_{AB}$."
  statement := ∀ ev i j, dyadicPropagatorMatrix ev i j = (if i == j then ev else 0) - W_AB i j

/-- `dyadicPropagatorMatrix` is defined as `λ·I₁₆ − W_AB`, the 16×16 block coupling matrix. -/
instance : Witness c5 := .of fun _ _ _ => rfl

/-- The row, with the book's label. -/
def ledger : List (List Label × Claim) := [([derivedUnderAssumptions], c5)]

#labels ledger

end TTheory.Books.SocialScience
