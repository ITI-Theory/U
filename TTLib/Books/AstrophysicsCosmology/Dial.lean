/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Concepts.Levels

/-!
# The dial at the cosmic end, checked against each level's own physics (Astrophysics and Cosmology)

Each level's extent (`TTLib.Levels.extents`) gives a length `10^L` metres and a response time `10^r` seconds. At the
cosmic end each level has a law tying the two, so the pair can be checked against it. The lengths and times are read
from `Levels.extent`, never typed; the constants are standard and cited in the book.

* Orbital system: Kepler, `T² GM⊙ = 4π² a³`. At the recorded length (`10^9` m) a solar-mass orbit takes less than
  a hundredth of the recorded response (a year): `orbital_kepler_fails`.
* Stellar: the dynamical time `t² = R³ / GM⊙` (a star's p-modes are a few times shorter). At the recorded length
  (`10^11` m) it exceeds the recorded response (five minutes, `10^2` s) more than a thousandfold:
  `stellar_dynamical_fails`.
* Galactic disc: one rotation `T = 2πR / v` at `v = 230` km/s lies within a decade of the recorded response.
* Galaxy cluster: the crossing time `R / σ` at `σ = 1000` km/s lies within a decade of the recorded response.
* Observable universe: the Hubble length `c/H₀` and time `1/H₀` (`H₀ = 67.4` km/s/Mpc) lie within a decade of the
  recorded length and response.

π enters only through `3.14 < π < 3.15`; every comparison is between rationals and decided by the kernel.
-/

namespace TTLib.Books.AstrophysicsCosmology.Dial

open TTLib

/-- `10^n` for an integer `n`, as a rational. -/
def pow10 (n : ℤ) : ℚ := if 0 ≤ n then (10 : ℚ) ^ n.toNat else 1 / (10 : ℚ) ^ (-n).toNat

/-- The level's recorded length and response, as rationals (`0` if the level were missing). -/
def len (id : String) : ℚ := ((Levels.extent id).map fun e => pow10 e.lengthLo).getD 0
def resp (id : String) : ℚ := ((Levels.extent id).map fun e => pow10 e.response).getD 0

/-- The Sun's gravitational parameter, m³/s² (IAU 2015 nominal, 1.3271244 × 10^20). -/
def gmSun : ℚ := 13271244 * 10 ^ 13
/-- Bounds on 4π². -/
def fourPiSqLo : ℚ := 4 * (314 / 100) ^ 2
def fourPiSqHi : ℚ := 4 * (315 / 100) ^ 2
/-- The Milky Way's circular speed near the Sun, 230 km/s; a rich cluster's velocity dispersion, 1000 km/s. -/
def vDisc : ℚ := 230000
def sigmaCluster : ℚ := 1000000
/-- The speed of light, m/s; one megaparsec, m (H₀ = 67.4 km/s/Mpc = 67400 m/s per Mpc). -/
def c : ℚ := 299792458
def mpc : ℚ := 30856775814913673 * 10 ^ 6

/-- Within a decade either way. -/
def withinDecade (x y : ℚ) : Prop := y / 10 ≤ x ∧ x ≤ 10 * y

instance (x y : ℚ) : Decidable (withinDecade x y) := by unfold withinDecade; infer_instance

/-- Kepler at the recorded orbital length: the period is less than a hundredth of the recorded response,
`(100 T_kepler)² < T_rec²`, i.e. `10^4 · 4π² a³ < T_rec² · GM⊙` (with 4π² bounded above). -/
theorem orbital_kepler_fails :
    10 ^ 4 * fourPiSqHi * len "orbital-system" ^ 3 < resp "orbital-system" ^ 2 * gmSun := by
  decide +kernel

/-- The length a one-year orbit about one solar mass implies, `a³ = GM⊙ T² / 4π²`, is more than fifty times the
recorded `10^9` m: `(50 · 10^9)³ · 4π² < GM⊙ · T²`. -/
theorem orbital_length_implied :
    50 ^ 3 * len "orbital-system" ^ 3 * fourPiSqHi < gmSun * resp "orbital-system" ^ 2 := by
  decide +kernel

/-- The dynamical time of a solar mass at the recorded stellar length exceeds the recorded response a thousandfold:
`(1000 · t_rec)² < R³ / GM⊙`. -/
theorem stellar_dynamical_fails :
    (1000 * resp "stellar") ^ 2 < len "stellar" ^ 3 / gmSun := by
  decide +kernel

/-- One rotation at the recorded disc length and 230 km/s lies within a decade of the recorded response. -/
theorem disc_agrees :
    withinDecade (2 * (314 / 100) * len "galactic-disc" / vDisc) (resp "galactic-disc") ∧
      withinDecade (2 * (315 / 100) * len "galactic-disc" / vDisc) (resp "galactic-disc") := by
  decide +kernel

/-- The crossing time at the recorded cluster length and 1000 km/s lies within a decade of the recorded response. -/
theorem cluster_agrees : withinDecade (len "galaxy-cluster" / sigmaCluster) (resp "galaxy-cluster") := by
  decide +kernel

/-- The Hubble length `c · Mpc / 67400` and time `Mpc / 67400` lie within a decade of the observable universe's
recorded length and response (cross-multiplied, no division). -/
theorem universe_agrees :
    (67400 * len "observable-universe" ≤ 10 * c * mpc ∧ c * mpc ≤ 10 * 67400 * len "observable-universe") ∧
      (67400 * resp "observable-universe" ≤ 10 * mpc ∧ mpc ≤ 10 * 67400 * resp "observable-universe") := by
  decide +kernel

/-- Planck 2018's sound horizon at the drag epoch, the acoustic scale, 147.09 Mpc, lies within a decade of the cosmic
filaments' recorded length (cross-multiplied: `rDrag = 14709/100 · Mpc`). -/
theorem acoustic_at_filaments :
    100 * len "cosmic-filaments" ≤ 10 * 14709 * mpc ∧ 14709 * mpc ≤ 10 * 100 * len "cosmic-filaments" := by
  decide +kernel

def cAcoustic : Claim where
  id := "AstrophysicsCosmology.acoustic-at-filaments"
  text := "The acoustic scale, the ring a single early overdensity's sound wave froze at (147.09 Mpc, Planck 2018), \
    lies within a decade of the dial's cosmic-filament length."
  statement := 100 * len "cosmic-filaments" ≤ 10 * 14709 * mpc ∧ 14709 * mpc ≤ 10 * 100 * len "cosmic-filaments"

instance : Witness cAcoustic := .of acoustic_at_filaments

def cMismatch : Claim where
  id := "AstrophysicsCosmology.dial-mismatch"
  text := "Two cosmic levels' recorded lengths do not fit their recorded response times by their own physics: at the \
    orbital system's 10^9 m a solar-mass orbit is more than a hundred times shorter than a year, and at the stellar \
    level's 10^11 m a solar mass's dynamical time exceeds five minutes a thousandfold."
  statement := 10 ^ 4 * fourPiSqHi * len "orbital-system" ^ 3 < resp "orbital-system" ^ 2 * gmSun ∧
    (1000 * resp "stellar") ^ 2 < len "stellar" ^ 3 / gmSun

instance : Witness cMismatch := .of ⟨orbital_kepler_fails, stellar_dynamical_fails⟩

def cAgree : Claim where
  id := "AstrophysicsCosmology.dial-agrees"
  text := "The galactic disc, galaxy cluster and observable universe fit: one rotation at 230 km/s, the crossing \
    time at 1000 km/s and the Hubble length and time lie within a decade of their recorded responses and lengths."
  statement := (withinDecade (2 * (314 / 100) * len "galactic-disc" / vDisc) (resp "galactic-disc") ∧
      withinDecade (2 * (315 / 100) * len "galactic-disc" / vDisc) (resp "galactic-disc")) ∧
    withinDecade (len "galaxy-cluster" / sigmaCluster) (resp "galaxy-cluster") ∧
    ((67400 * len "observable-universe" ≤ 10 * c * mpc ∧ c * mpc ≤ 10 * 67400 * len "observable-universe") ∧
      (67400 * resp "observable-universe" ≤ 10 * mpc ∧ mpc ≤ 10 * 67400 * resp "observable-universe"))

instance : Witness cAgree := .of ⟨disc_agrees, cluster_agrees, universe_agrees⟩

def claims : List Claim := [cMismatch, cAgree, cAcoustic]

end TTLib.Books.AstrophysicsCosmology.Dial
