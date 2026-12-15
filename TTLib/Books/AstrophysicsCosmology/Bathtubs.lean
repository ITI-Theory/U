/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.Series
import TTLib.Books.AstrophysicsCosmology.Penrose
import TTLib.Books.AstrophysicsCosmology.LedgerSizes

/-!
# The two bathtubs (Astrophysics and Cosmology)

Where physics' equations lie on the dial, and where the programme's claims lie. For each of the Atlas's levels, ordered
by size (`Series.lengthOf`):

* Penrose's density: each chapter of the Penrose catalogue (`Penrose.chapters`, the catalogue's level assignment)
  shares its key equations equally over its Atlas levels (ids not in the Atlas are left out and counted:
  `offAtlas`).
* The books' density: each domain book (`Series.books` with a sheet) shares its ledger's rows equally over its
  sheet's levels. The row counts are read from the model's export (`LedgerSizes`, recorded): counting the ledgers
  themselves would make this claim rest on every axiom their claims mention.

The Atlas is split into thirds by size (ten, eleven, ten levels). `cBathtubs`: Penrose's mean density over the two
outer thirds exceeds its mean over the middle third, and the books' mean density over the middle third exceeds theirs
over the outer two. Computed from the catalogue and the ledgers, not typed.
-/

namespace TTLib.Books.AstrophysicsCosmology.Bathtubs

open TTLib

/-- Insert a level into a list ordered by size (structural, so the kernel can run it; ties keep their order). -/
def insertBySize (x : String) : List String → List String
  | [] => [x]
  | y :: ys => if Series.lengthOf x ≤ Series.lengthOf y then x :: y :: ys else y :: insertBySize x ys

/-- The Atlas's levels from the smallest to the largest. -/
def bySize : List String := Levels.atlas.foldr insertBySize []

/-- A chapter's levels that are the Atlas's. -/
def onAtlas (ids : List String) : List String := ids.filter (Levels.atlas.contains ·)

/-- Level ids in the catalogue that are not the Atlas's. -/
def offAtlas : List String :=
  ((Penrose.chapters.flatMap fun (_, _, ids) => ids).filter (!Levels.atlas.contains ·)).eraseDups

def penroseAt (id : String) : ℚ :=
  (Penrose.chapters.map fun (_, n, ids) =>
    let on := onAtlas ids
    if on.contains id then (n : ℚ) / (on.length : ℚ) else 0).sum

opaque sizesObs : List (String × Nat)

/-- The ledger sizes, as the export recorded them. -/
class Recorded : Prop where
  sizes : sizesObs = LedgerSizes.sizes

/-- Each domain book and its ledger's name in the export. -/
def ledgerNames : List (Series.Book × String) :=
  [(Series.gateway, "TTLib.Books.Gateway.ledger"),
   (Series.physics, "TTLib.Books.Physics.ledger"),
   (Series.complexSystems, "TTLib.Books.ComplexSystems.ledger"),
   (Series.formalMathematics, "TTLib.Books.FormalMathematics.ledger"),
   (Series.neuroscience, "TTLib.Books.Neuroscience.ledger"),
   (Series.consciousness, "TTLib.Books.Philosophy.ledger"),
   (Series.computerScience, "TTLib.Books.ComputerScience.ledger"),
   (Series.musicArts, "TTLib.Books.MusicArts.ledger"),
   (Series.clinicalPsychology, "TTLib.Books.ClinicalPsychology.ledger"),
   (Series.psychiatryASD, "TTLib.Books.PsychiatryASD.ledger"),
   (Series.socialScience, "TTLib.Books.SocialScience.ledger"),
   (Series.geophysics, "TTLib.Books.Geophysics.ledger"),
   (Series.law, "TTLib.Books.Law.ledger"),
   (Series.ppe, "TTLib.Books.PPE.ledger"),
   (Series.economics, "TTLib.Books.Economics.ledger")]

def sizeOf (d : List (String × Nat)) (name : String) : Nat := ((d.find? (·.1 == name)).map (·.2)).getD 0

def booksAt (d : List (String × Nat)) (id : String) : ℚ :=
  (ledgerNames.map fun (b, name) =>
    match b.sheet with
    | some s => if s.levels.contains id then (sizeOf d name : ℚ) / (s.levels.length : ℚ) else 0
    | none => 0).sum

def lower : List String := bySize.take 10
def middle : List String := (bySize.drop 10).take 11
def upper : List String := bySize.drop 21

def mean (f : String → ℚ) (ids : List String) : ℚ := (ids.map f).sum / (ids.length : ℚ)

def outer (f : String → ℚ) : ℚ := (mean f lower + mean f upper) / 2

def penroseBathtub : Bool := decide (mean penroseAt middle < outer penroseAt)
def booksDome (d : List (String × Nat)) : Bool := decide (outer (booksAt d) < mean (booksAt d) middle)

/-- The books' density over the largest third is less than a third of their density over the smallest third and less
than a quarter of their density over the middle third. -/
def cosmicGap (d : List (String × Nat)) : Bool :=
  decide (3 * mean (booksAt d) upper < mean (booksAt d) lower ∧ 4 * mean (booksAt d) upper < mean (booksAt d) middle)

def cBathtubs : Claim where
  id := "AstrophysicsCosmology.two-bathtubs"
  text := "Penrose's key equations, shared over the Atlas's levels, are denser in the outer thirds than in the middle \
    third (a bathtub); the books' ledger rows are denser in the middle third than in the outer two, and in the largest \
    third less than a third as dense as in the smallest and less than a quarter as dense as in the middle."
  statement := ∀ [Recorded], penroseBathtub = true ∧ booksDome sizesObs = true ∧ cosmicGap sizesObs = true

set_option maxHeartbeats 0 in
instance : Witness cBathtubs :=
  .of fun {h} => by rw [h.sizes]; decide +kernel

def claims : List Claim := [cBathtubs]

end TTLib.Books.AstrophysicsCosmology.Bathtubs
