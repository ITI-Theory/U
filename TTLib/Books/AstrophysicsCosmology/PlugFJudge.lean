/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.AstrophysicsCosmology.PlugCJudge
import TTLib.Books.AstrophysicsCosmology.PlugF

/-!
# Plug F, the oscillating field's cored halo, judged (Astrophysics and Cosmology, F0-F3)

Registered in commit 182c360e before any core was computed. The cored halo's accelerations, one per mass of the
registered grid `m22 = 0.1, 0.3, 1, 3, 10, 30, 100, 300`, are a computed model output (`PlugF.halo`, plug_f.py);
Lean checks that each pairs with the SPARC record's point and with plug C's, selects the mass on the TRAIN galaxies
(even positions in the record; the most points within 0.15 dex, ties to the smaller mass) and judges on the TEST
galaxies (odd positions), with the band of S1-S3.
-/

namespace TTLib.Books.AstrophysicsCosmology.PlugFJudge

open TTLib RotationJudge PlugCJudge

abbrev Row := Nat × Nat × Nat × List Nat

opaque coreObs : List Row

class Recorded : Prop where
  points : RotationJudge.pointsObs = Sparc.points
  halo : PlugCJudge.haloObs = PlugC.halo
  core : coreObs = PlugF.halo

def pairedF (d : List Point) (h : List (Nat × Nat × Nat)) (f : List Row) : Bool :=
  PlugCJudge.paired d h && d.length == f.length &&
    (d.zip f).all fun (p, q) => p.1 == q.1 && p.2.1 == q.2.1 && q.2.2.2.length == 8

/-- The points of one half: TRAIN is parity 0, TEST parity 1. -/
def half (d : List Point) (h : List (Nat × Nat × Nat)) (f : List Row) (par : Nat) :
    List (Point × Nat × List Nat) :=
  ((d.zip (h.zip f)).filter fun (_, _, q) => q.2.2.1 % 2 == par).map fun (p, c, q) => (p, c.2.2, q.2.2.2)

def countF (s : List (Point × Nat × List Nat)) (i : Nat) : Nat :=
  (s.filter fun (p, _, gs) => withinC p ((gs.getD i 0 : Nat) : ℚ)).length

def countCHalf (s : List (Point × Nat × List Nat)) : Nat :=
  (s.filter fun (p, c, _) => withinC p (c : ℚ)).length

/-- The trained mass's position in the grid: the most TRAIN points within the band, ties to the smaller mass. -/
def trained (s : List (Point × Nat × List Nat)) : Nat :=
  (List.range 8).foldl (fun b i => if countF s b < countF s i then i else b) 0

def f0 (d : List Point) (h : List (Nat × Nat × Nat)) (f : List Row) : Bool :=
  pairedF d h f && trained (half d h f 0) != 7
def f1 (d : List Point) (h : List (Nat × Nat × Nat)) (f : List Row) : Bool :=
  let te := half d h f 1
  pairedF d h f && decide (2 * te.length ≤ 3 * countF te (trained (half d h f 0)))
def f2 (d : List Point) (h : List (Nat × Nat × Nat)) (f : List Row) : Bool :=
  let te := half d h f 1
  pairedF d h f && decide (20 * countCHalf te ≤ 20 * countF te (trained (half d h f 0)) + te.length)
def f3 (d : List Point) (h : List (Nat × Nat × Nat)) (f : List Row) : Bool :=
  pairedF d h f && decide (5 ≤ trained (half d h f 0))

/-- The trained mass, recorded: the grid's top value, `m22 = 300`. -/
def cTrained : Claim where
  id := "AstrophysicsCosmology.f-trained-mass"
  text := "On SPARC's TRAIN galaxies the cored halo does best at the registered grid's top mass, m22 = 300, where the \
    cores are a few parsecs across and the halo is plug C's."
  statement := ∀ [Recorded], (pairedF RotationJudge.pointsObs PlugCJudge.haloObs coreObs &&
    trained (half RotationJudge.pointsObs PlugCJudge.haloObs coreObs 0) == 7) = true

set_option maxHeartbeats 0 in
instance : Witness cTrained := .of fun {h} => by rw [h.points, h.halo, h.core]; decide +kernel

def cF0 : Claim where
  id := "AstrophysicsCosmology.f0-cores-fix-mass"
  text := "Registered F0: the oscillating field's cores on SPARC's galaxies fix its mass: the trained mass is not the \
    registered grid's top value."
  statement := ∀ [Recorded], f0 RotationJudge.pointsObs PlugCJudge.haloObs coreObs = true
  denial := ∀ [Recorded], ¬ f0 RotationJudge.pointsObs PlugCJudge.haloObs coreObs = true

set_option maxHeartbeats 0 in
instance : Refutation cF0 := .ofDenial fun {h} => by rw [h.points, h.halo, h.core]; decide +kernel

def cF1 : Claim where
  id := "AstrophysicsCosmology.f1-cored-describes"
  text := "Registered F1: the cored halo with the trained mass puts at least two thirds of the TEST galaxies' points \
    within 0.15 dex."
  statement := ∀ [Recorded], f1 RotationJudge.pointsObs PlugCJudge.haloObs coreObs = true

set_option maxHeartbeats 0 in
instance : Witness cF1 := .of fun {h} => by rw [h.points, h.halo, h.core]; decide +kernel

def cF2 : Claim where
  id := "AstrophysicsCosmology.f2-cored-matches-cdm"
  text := "Registered F2: on the TEST galaxies the cored halo's share within 0.15 dex is no more than five percentage \
    points below plug C's."
  statement := ∀ [Recorded], f2 RotationJudge.pointsObs PlugCJudge.haloObs coreObs = true

set_option maxHeartbeats 0 in
instance : Witness cF2 := .of fun {h} => by rw [h.points, h.halo, h.core]; decide +kernel

def cF3 : Claim where
  id := "AstrophysicsCosmology.f3-lyman-alpha"
  text := "Registered F3: the trained mass is at least m22 = 20, the Lyman-alpha forest's lower bound."
  statement := ∀ [Recorded], f3 RotationJudge.pointsObs PlugCJudge.haloObs coreObs = true

set_option maxHeartbeats 0 in
instance : Witness cF3 := .of fun {h} => by rw [h.points, h.halo, h.core]; decide +kernel

end TTLib.Books.AstrophysicsCosmology.PlugFJudge
