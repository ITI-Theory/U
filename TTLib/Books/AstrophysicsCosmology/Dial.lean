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

* Orbital system: Kepler, `T² GM⊙ = 4π² a³`, within a decade of the recorded year (`orbital_kepler_agrees`).
* Stellar: the peak oscillation period scales as `R²` at fixed mass and temperature (`νmax ∝ g`); within a decade of
  the recorded five minutes (`stellar_numax_agrees`).
* The correction's record: at the old extents (`10^9` m, `10^11` m) both missed by more than a hundredfold
  (`old_extents_failed`), found by this check on 15 Dec and corrected in `TTLib.Levels`.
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
/-- The top of the level's ranges (15 Dec: a response range per level). -/
def lenHi (id : String) : ℚ := ((Levels.extent id).map fun e => pow10 e.lengthHi).getD 0
def respHi (id : String) : ℚ := ((Levels.extent id).map fun e => pow10 e.responseHi).getD 0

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

/-- Kepler at the recorded orbital length: a solar-mass orbit there takes within a decade of the recorded response
(a year), `T_rec² GM⊙ / 100 ≤ 4π² a³` and `4π² a³ ≤ 100 T_rec² GM⊙` (4π² bounded either side). -/
theorem orbital_kepler_agrees :
    resp "orbital-system" ^ 2 * gmSun ≤ 100 * fourPiSqLo * len "orbital-system" ^ 3 ∧
      fourPiSqHi * len "orbital-system" ^ 3 ≤ 100 * resp "orbital-system" ^ 2 * gmSun := by
  decide +kernel

/-- The orbital range's top: Kepler at the level's largest length lies within a decade of its longest recorded
response. -/
theorem orbital_kepler_range :
    respHi "orbital-system" ^ 2 * gmSun ≤ 100 * fourPiSqLo * lenHi "orbital-system" ^ 3 ∧
      fourPiSqHi * lenHi "orbital-system" ^ 3 ≤ 100 * respHi "orbital-system" ^ 2 * gmSun := by
  decide +kernel

/-- The compact range's top: a black hole whose horizon spans the level's largest length rings down for between 5
and 14 light-crossing times of its horizon (Kerr's fundamental mode from no spin to near-maximal spin; Berti, Cardoso
and Will 2006), which lies within a decade of the level's longest recorded response. -/
theorem compact_ringdown_range :
    withinDecade (5 * lenHi "compact-object" / c) (respHi "compact-object") ∧
      withinDecade (14 * lenHi "compact-object" / c) (respHi "compact-object") := by
  decide +kernel

/-- The Sun's p-modes peak at `νmax⊙ = 3090 μHz`; at the same mass and temperature `νmax ∝ R⁻²`, so at radius `R` the
peak period is `(R/R⊙)² / νmax⊙`, with `R⊙ = 6.957 × 10⁸ m` (IAU 2015 nominal). -/
def rSun : ℚ := 6957 * 10 ^ 5
def numaxSun : ℚ := 3090 / 10 ^ 6

/-- At the recorded stellar length a solar-mass, solar-temperature star's peak oscillation period lies within a decade
of the recorded response (five minutes). -/
theorem stellar_numax_agrees :
    resp "stellar" / 10 ≤ (len "stellar" / rSun) ^ 2 / numaxSun ∧
      (len "stellar" / rSun) ^ 2 / numaxSun ≤ 10 * resp "stellar" := by
  decide +kernel

/-- The record of the correction (15 Dec): the dial held `10^9` m for the orbital system and `10^11` m for the stellar
level. At `10^9` m Kepler's period is more than a hundred times shorter than a year; at `10^11` m the peak period is
more than ten thousand times the recorded response. Both were corrected in `TTLib.Levels.extents`. -/
theorem old_extents_failed :
    10 ^ 4 * fourPiSqHi * (10 : ℚ) ^ 27 < (10 : ℚ) ^ 14 * gmSun ∧
      10000 * resp "stellar" < ((10 : ℚ) ^ 11 / rSun) ^ 2 / numaxSun := by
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

def cRanges : Claim where
  id := "AstrophysicsCosmology.dial-ranges"
  text := "The response ranges recorded on 15 Dec fit their levels' laws at the top of their lengths: Kepler's period at \
    10^13 m lies within a decade of 10^10 s, and a black hole whose horizon spans 10^10 m rings for between 5 and 14 \
    light-crossing times, within a decade of 10^2 s."
  statement := (respHi "orbital-system" ^ 2 * gmSun ≤ 100 * fourPiSqLo * lenHi "orbital-system" ^ 3 ∧
      fourPiSqHi * lenHi "orbital-system" ^ 3 ≤ 100 * respHi "orbital-system" ^ 2 * gmSun) ∧
    (withinDecade (5 * lenHi "compact-object" / c) (respHi "compact-object") ∧
      withinDecade (14 * lenHi "compact-object" / c) (respHi "compact-object"))

instance : Witness cRanges := .of ⟨orbital_kepler_range, compact_ringdown_range⟩

def cCorrected : Claim where
  id := "AstrophysicsCosmology.dial-corrected"
  text := "The orbital system's and the stellar level's extents, corrected on 15 Dec, fit their own physics: Kepler's \
    period at 10^11 m and a Sun-like star's peak period at 10^9 m lie within a decade of their recorded responses; at \
    the old values (10^9 m and 10^11 m) they missed by more than a hundredfold."
  statement := (resp "orbital-system" ^ 2 * gmSun ≤ 100 * fourPiSqLo * len "orbital-system" ^ 3 ∧
      fourPiSqHi * len "orbital-system" ^ 3 ≤ 100 * resp "orbital-system" ^ 2 * gmSun) ∧
    (resp "stellar" / 10 ≤ (len "stellar" / rSun) ^ 2 / numaxSun ∧
      (len "stellar" / rSun) ^ 2 / numaxSun ≤ 10 * resp "stellar") ∧
    (10 ^ 4 * fourPiSqHi * (10 : ℚ) ^ 27 < (10 : ℚ) ^ 14 * gmSun ∧
      10000 * resp "stellar" < ((10 : ℚ) ^ 11 / rSun) ^ 2 / numaxSun)

instance : Witness cCorrected := .of ⟨orbital_kepler_agrees, stellar_numax_agrees, old_extents_failed⟩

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

def claims : List Claim := [cCorrected, cAgree, cAcoustic]

end TTLib.Books.AstrophysicsCosmology.Dial
