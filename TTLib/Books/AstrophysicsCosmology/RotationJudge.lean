/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.AstrophysicsCosmology.Sparc

/-!
# Rotation laws in one socket, judged (Astrophysics and Cosmology, S1-S3)

Registered in commit f5b6859d before any SPARC file was downloaded; the record `Sparc` is written by
books/T-Theory/astrophysics-cosmology/sparc.py, blind. A rotation law is a socket: it takes a radius's baryonic
acceleration to a predicted one, and any law can be plugged in and judged on the same points.

Units: velocities in hundredths of km/s, radii in hundredths of kpc; an acceleration `v²/r` in these units is the SI
value divided by `10⁴/kpc`, so a scale in SI enters as `g · kpc / 10⁴`. A point is within 0.15 dex when
`g_pred / k ≤ g_obs ≤ k g_pred` with `k = 1.4125`, just below `10^0.15` (a slightly tighter band). The acceleration
plug's prediction `g_pred = g_bar (1/2 + √(1/4 + g†/g_bar))` is the larger root of `x² - g_bar x - g_bar g† = 0`, so
each comparison is decided by the quadratic's sign, without roots. Points with `g_bar ≤ 0` (the gas term negative
near some centres) count as misses for every plug.
-/

namespace TTLib.Books.AstrophysicsCosmology.RotationJudge

open TTLib

abbrev Point := Nat × Nat × Int × Nat × Nat

opaque pointsObs : List Point

class Recorded : Prop where
  points : pointsObs = Sparc.points

/-- A rotation law: from the baryonic acceleration, the predicted one, as a test of a ratio band. -/
structure Law where
  /-- `within gbar gobs`: the law's prediction lies within the band of the observed acceleration. -/
  within : ℚ → ℚ → Bool

def k : ℚ := 14125 / 10000

def gObs (p : Point) : ℚ := ((p.2.1 : ℚ) ^ 2) / (p.1 : ℚ)
def gBar (p : Point) : ℚ :=
  let vg : ℚ := p.2.2.1; let vd : ℚ := p.2.2.2.1; let vb : ℚ := p.2.2.2.2
  ((if vg < 0 then -(vg * vg) else vg * vg) + vd ^ 2 / 2 + 7 * vb ^ 2 / 10) / (p.1 : ℚ)

/-- Plug N: Newton alone, no dark matter. -/
def newton : Law := ⟨fun gb go => decide (0 < gb ∧ gb / k ≤ go ∧ go ≤ k * gb)⟩

/-- Plug A: the simple interpolating function with scale `gd` (internal units). -/
def accel (gd : ℚ) : Law :=
  ⟨fun gb go =>
    let f : ℚ → ℚ := fun x => x ^ 2 - gb * x - gb * gd
    decide (0 < gb ∧ (go / k < gb / 2 ∨ f (go / k) ≤ 0) ∧ (gb / 2 ≤ k * go ∧ 0 ≤ f (k * go)))⟩

/-- One kiloparsec in metres, 3.0856775814913673 × 10¹⁹. -/
def kpc : ℚ := 30856775814913673 * 1000
/-- `c H₀ / 2π` in internal units, `H₀ = 67.4` km/s/Mpc, `π ≈ 355/113`; the megaparsec cancels against the kpc. -/
def gProgramme : ℚ := 299792458 * 67400 * 113 / (2 * 355 * 1000 * 10 ^ 4)
/-- The published fit, `1.2 × 10⁻¹⁰` m/s², in internal units. -/
def gFit : ℚ := 12 / 10 ^ 11 * kpc / 10 ^ 4

def count (L : Law) (d : List Point) : Nat := (d.filter fun p => L.within (gBar p) (gObs p)).length

def s1 (d : List Point) : Bool := decide (2 * count newton d < d.length)
def s2 (d : List Point) : Bool := decide (2 * d.length ≤ 3 * count (accel gProgramme) d)
def s3 (d : List Point) : Bool := decide (20 * count (accel gFit) d ≤ 20 * count (accel gProgramme) d + d.length)

def cS1 : Claim where
  id := "AstrophysicsCosmology.s1-newton-fails"
  text := "Registered S1 (a check): on SPARC's selected points, Newton alone (no dark matter) puts fewer than half \
    the points within 0.15 dex of the observed acceleration."
  statement := ∀ [Recorded], s1 pointsObs = true

set_option maxHeartbeats 0 in
instance : Witness cS1 := .of fun {h} => by rw [h.points]; decide +kernel

def cS2 : Claim where
  id := "AstrophysicsCosmology.s2-scale-describes"
  text := "Registered S2: an acceleration scale fixed at c H0 / 2pi, with the simple interpolating function and no \
    parameter per galaxy, puts at least two thirds of the points within 0.15 dex."
  statement := ∀ [Recorded], s2 pointsObs = true

set_option maxHeartbeats 0 in
instance : Witness cS2 := .of fun {h} => by rw [h.points]; decide +kernel

def cS3 : Claim where
  id := "AstrophysicsCosmology.s3-programme-scale"
  text := "Registered S3: the scale c H0 / 2pi does no worse than the published fit, 1.2e-10 m/s^2, by more than five \
    percentage points of the points within 0.15 dex."
  statement := ∀ [Recorded], s3 pointsObs = true

set_option maxHeartbeats 0 in
instance : Witness cS3 := .of fun {h} => by rw [h.points]; decide +kernel

def claims : List Claim := [cS1, cS2, cS3]

end TTLib.Books.AstrophysicsCosmology.RotationJudge
