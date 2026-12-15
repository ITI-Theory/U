/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.AstrophysicsCosmology.RotationJudge
import TTLib.Books.AstrophysicsCosmology.PlugC

/-!
# Plug C, a cold dark matter halo, judged (Astrophysics and Cosmology, C1-C2)

Registered in commit 31a48fb1 before any halo was computed. The halo's accelerations are a computed model output
(`PlugC.halo`, plug_c.py); Lean checks that each pairs with the SPARC record's point (same radius and velocity) and
judges `g_pred = g_bar + g_halo` with the band of S1-S3.
-/

namespace TTLib.Books.AstrophysicsCosmology.PlugCJudge

open TTLib RotationJudge

opaque haloObs : List (Nat × Nat × Nat)

class Recorded : Prop where
  points : RotationJudge.pointsObs = Sparc.points
  halo : haloObs = PlugC.halo

def paired (d : List Point) (h : List (Nat × Nat × Nat)) : Bool :=
  d.length == h.length && (d.zip h).all fun (p, q) => p.1 == q.1 && p.2.1 == q.2.1

def withinC (p : Point) (gh : ℚ) : Bool :=
  let gp := gBar p + gh; let go := gObs p
  decide (0 < gp ∧ gp / k ≤ go ∧ go ≤ k * gp)

def countC (d : List Point) (h : List (Nat × Nat × Nat)) : Nat :=
  ((d.zip h).filter fun (p, q) => withinC p (q.2.2 : ℚ)).length

def c1 (d : List Point) (h : List (Nat × Nat × Nat)) : Bool :=
  paired d h && decide (2 * d.length ≤ 3 * countC d h)
def c2 (d : List Point) (h : List (Nat × Nat × Nat)) : Bool :=
  paired d h && decide (20 * count (accel gProgramme) d ≤ 20 * countC d h + d.length)

def cC1 : Claim where
  id := "AstrophysicsCosmology.c1-halo-describes"
  text := "Registered C1: a cold dark matter halo with no freedom per galaxy (abundance matching, the mass-concentration \
    relation, NFW) added to the visible matter puts at least two thirds of SPARC's points within 0.15 dex."
  statement := ∀ [Recorded], c1 RotationJudge.pointsObs haloObs = true

set_option maxHeartbeats 0 in
instance : Witness cC1 := .of fun {h} => by rw [h.points, h.halo]; decide +kernel

def cC2 : Claim where
  id := "AstrophysicsCosmology.c2-halo-matches-scale"
  text := "Registered C2: the halo plug's share within 0.15 dex is no more than five percentage points below the \
    acceleration-scale plug's (c H0 / 2pi)."
  statement := ∀ [Recorded], c2 RotationJudge.pointsObs haloObs = true

set_option maxHeartbeats 0 in
instance : Witness cC2 := .of fun {h} => by rw [h.points, h.halo]; decide +kernel

def claims : List Claim := [cC1, cC2]

end TTLib.Books.AstrophysicsCosmology.PlugCJudge
