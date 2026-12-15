/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Books.Physics.GravityJudge
import TTLib.Books.AstrophysicsCosmology.Dial
import TTLib.Books.AstrophysicsCosmology.Bathtubs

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

opaque rowAcoustic : Prop

def cAcousticRing : Claim where
  id := "AstrophysicsCosmology.acoustic-green"
  text := "The baryon acoustic peak is the Green's function of the early plasma: a point-like perturbation's expanding \
    shell, frozen at decoupling."
  statement := rowAcoustic

opaque rowEquivalence : Prop

def cEquivalence : Claim where
  id := "AstrophysicsCosmology.equivalence"
  text := "Gravity is removable by a change of frame only locally; what no frame removes, the tidal part, is curvature."
  statement := rowEquivalence

opaque rowInside : Prop

def cInside : Claim where
  id := "AstrophysicsCosmology.observer-inside"
  text := "At the largest and the most personal scales the observer is inside the system observed: a structural \
    parallel, no causal link."
  statement := rowInside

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
   ([kernelVerified], Dial.cAcoustic),
   ([kernelVerified], Bathtubs.cBathtubs),
   ([sourced], cRingdown),
   ([sourced], cAcousticRing),
   ([sourced], cEquivalence),
   ([interpretive], cInside),
   ([interpretive], cSpine)]

def claims : List Claim := ledger.map (·.2)

end TTLib.Books.AstrophysicsCosmology
