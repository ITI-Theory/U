/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.AstrophysicsCosmology.RotationJudge
import TTLib.Books.AstrophysicsCosmology.Clusters

/-!
# The socket on clusters of galaxies, judged (Astrophysics and Cosmology, X1-X3)

Registered in commit 10837434 before the table was downloaded; the record `Clusters` is written by
books/T-Theory/astrophysics-cosmology/clusters.py from Vikhlinin et al. 2006. At each cluster's `r500`,
`g_obs = G M500 / r500²` and `g_bar = G (1 + 0.15) f_gas M500 / r500²` (stars at 0.15 of the gas), in the rotation
judge's internal units (`g · kpc / 10⁴`), with the same band. Plug A is the rotation judge's acceleration plug with
`g† = c H₀ / 2π`; plug B multiplies the baryons by the cosmic ratio `Ω_m / Ω_b = 6.39`.
-/

namespace TTLib.Books.AstrophysicsCosmology.ClusterJudge

open TTLib RotationJudge

abbrev Cluster := String × Nat × Nat × Nat

opaque clustersObs : List Cluster

class Recorded : Prop where
  clusters : clustersObs = Clusters.clusters

def bigG : ℚ := 6674 / 10 ^ 14
def mSun : ℚ := 1989 * 10 ^ 27

/-- `G M500 / r500²` in internal units; `M500` in `10¹²` solar masses, `r500` in kpc. -/
def gObsC (c : Cluster) : ℚ :=
  bigG * mSun * ((c.2.2.1 : ℚ) * 10 ^ 12) / ((c.2.1 : ℚ) ^ 2 * kpc * 10 ^ 4)

/-- The baryons' pull, gas plus stars at `s` times the gas. -/
def gBarC (s : ℚ) (c : Cluster) : ℚ := (1 + s) * ((c.2.2.2 : ℚ) / 1000) * gObsC c

def plugA (s : ℚ) (c : Cluster) : Bool := (accel gProgramme).within (gBarC s c) (gObsC c)

def plugB (s : ℚ) (c : Cluster) : Bool :=
  let gp := 639 / 100 * gBarC s c; let go := gObsC c
  decide (0 < gp ∧ gp / k ≤ go ∧ go ≤ k * gp)

def countA (s : ℚ) (d : List Cluster) : Nat := (d.filter (plugA s)).length
def countB (s : ℚ) (d : List Cluster) : Nat := (d.filter (plugB s)).length

def stars : ℚ := 15 / 100

def x1 (d : List Cluster) : Bool := decide (2 * d.length ≤ 3 * countA stars d)
def x2 (d : List Cluster) : Bool := decide (2 * d.length ≤ 3 * countB stars d)
def x3 (d : List Cluster) : Bool := decide (countA stars d < countB stars d)

def cX1 : Claim where
  id := "AstrophysicsCosmology.x1-scale-clusters"
  text := "Registered X1: on Vikhlinin et al.'s relaxed clusters, the acceleration scale c H0 / 2pi with the simple \
    interpolating function puts at least two thirds of the clusters within 0.15 dex at r500."
  statement := ∀ [Recorded], x1 clustersObs = true
  denial := ∀ [Recorded], ¬ x1 clustersObs = true

instance : Refutation cX1 := .ofDenial fun {h} => by rw [h.clusters]; decide +kernel

def cX2 : Claim where
  id := "AstrophysicsCosmology.x2-baryon-fraction"
  text := "Registered X2: the cosmic baryon fraction (Omega_m / Omega_b = 6.39 times the gas and stars) puts at least \
    two thirds of the clusters within 0.15 dex at r500."
  statement := ∀ [Recorded], x2 clustersObs = true

instance : Witness cX2 := .of fun {h} => by rw [h.clusters]; decide +kernel

def cX3 : Claim where
  id := "AstrophysicsCosmology.x3-plugs-part"
  text := "Registered X3: on clusters the plugs part company: the cosmic baryon fraction describes more clusters than \
    the acceleration scale."
  statement := ∀ [Recorded], x3 clustersObs = true

instance : Witness cX3 := .of fun {h} => by rw [h.clusters]; decide +kernel

end TTLib.Books.AstrophysicsCosmology.ClusterJudge
