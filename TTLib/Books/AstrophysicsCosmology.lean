/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Books.Physics.GravityJudge
import TTLib.Books.AstrophysicsCosmology.Dial

/-!
# Astrophysics and Cosmology · the missing book (ISS-114)

The levels above the planet: each ledger row chained to the Lean that carries it, or open (a reading, a sourced
result the model does not record). Source: `books/T-Theory/astrophysics-cosmology/book-astrophysics-cosmology.md`.
-/

namespace TTLib.Books.AstrophysicsCosmology

open TTLib TTLib.Label TTLib.Books

opaque rowRingdown : Prop

def cRingdown : Claim where
  id := "AstrophysicsCosmology.ringdown-poles"
  text := "Ringdowns are sums of quasinormal modes, the poles of the perturbation equation's Green's function; the \
    grammar's description is general relativity's."
  statement := rowRingdown

opaque rowSpine : Prop

def cSpine : Claim where
  id := "AstrophysicsCosmology.spine"
  text := "At most levels above the planet the grammar is physics' own language or silent; its own claims there (the \
    zoom as mass, the budget's split) have failed so far."
  statement := rowSpine

def ledger : List (List Label × Claim) :=
  [([kernelVerified], Physics.GravityJudge.cNewton),
   ([empiricalResult], Physics.GravityJudge.cMassless),
   ([kernelVerified], Dial.cMismatch),
   ([kernelVerified], Dial.cAgree),
   ([sourced], cRingdown),
   ([interpretive], cSpine)]

def claims : List Claim := ledger.map (·.2)

end TTLib.Books.AstrophysicsCosmology
