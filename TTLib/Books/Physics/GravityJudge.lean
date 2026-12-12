/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import TTLib.Core.Claims
import TTLib.Books.Physics.ZoomJudge
import TTLib.Books.Physics.SkyJudge

/-!
# Physics: gravity in the grammar, judged (ISS-176)

Registered before the verdicts were computed (ISSUES.md, ISS-176, commit 6f2b82af).

**The check, proved here** (`cNewton`): with no mass the master equation's static response is Newton's `1/r`, which
solves the radial Laplace equation off the origin (`SkyJudge.radial` at `m = 0`).

**The test.** If gravity's mass at a level were the zoom's `k(σ)`, its Yukawa range there would be the ladder's length
(`ZoomJudge.ladder`, in ten-thousandths of a decade). G1: at the orbital-system level (`σ = 12`) the range reaches
1 AU, where Newton's inverse square is verified. G2: at every level where gravity is measured (`σ = 11..20`) the range
exceeds GWTC-3's graviton bound, `ħc/(m_g c²)` with `m_g ≤ 2.42 × 10⁻²³ eV/c²`. The bounds are recorded (`Published`).
-/

namespace TTLib.Books.Physics.GravityJudge

open Real TTLib TTLib.Books.Physics

theorem newton {r : ℝ} (hr : r ≠ 0) :
    SkyJudge.G'' 0 r + 2 / r * SkyJudge.G' 0 r = 0 ∧ SkyJudge.G 0 r = 1 / r := by
  refine ⟨by simpa using SkyJudge.radial 0 hr, by simp [SkyJudge.G]⟩

def cNewton : Claim where
  id := "Physics.gravity-newton"
  text := "With no mass the master equation's static response is Newton's 1/r, solving the radial Laplace equation off \
    the origin."
  statement := ∀ r : ℝ, r ≠ 0 → SkyJudge.G'' 0 r + 2 / r * SkyJudge.G' 0 r = 0 ∧ SkyJudge.G 0 r = 1 / r

instance : Witness cNewton := .of fun _ hr => newton hr

/-- The published bounds (metres): 1 AU (IAU 2012), and GWTC-3's graviton range `ħc/(m_g c²)`. -/
structure Bounds where
  au : ℚ
  gravitonRange : ℚ

def published : Bounds := ⟨149597870700, 1.97326980e-7 / 2.42e-23⟩

instance : Inhabited Bounds := ⟨published⟩

opaque boundsObs : Bounds

class Published : Prop where
  bounds : boundsObs = published

/-- The zoom's range at level `σ`, in metres: `10^(ladder σ / 10⁴)`. -/
noncomputable def range (σ : ℕ) : ℝ := (10 : ℝ) ^ ((ZoomJudge.ladder σ : ℝ) / 10000)

theorem range_lt {σ : ℕ} {n : ℕ} (h : ZoomJudge.ladder σ < 10000 * n) : range σ < (10 : ℝ) ^ n := by
  unfold range
  rw [← Real.rpow_natCast]
  apply Real.rpow_lt_rpow_of_exponent_lt (by norm_num)
  rw [div_lt_iff₀ (by norm_num)]
  exact_mod_cast (by linarith : ZoomJudge.ladder σ < (n : ℤ) * 10000)

theorem range_gt {σ : ℕ} {n : ℕ} (h : 10000 * (n : ℤ) < ZoomJudge.ladder σ) : (10 : ℝ) ^ n < range σ := by
  unfold range
  rw [← Real.rpow_natCast]
  apply Real.rpow_lt_rpow_of_exponent_lt (by norm_num)
  rw [lt_div_iff₀ (by norm_num)]
  exact_mod_cast (by linarith : (n : ℤ) * 10000 < ZoomJudge.ladder σ)

theorem orbital_short : range 12 < (10 : ℝ) ^ 11 := range_lt (by decide)
theorem halo_short : range 16 < (10 : ℝ) ^ 15 := range_lt (by decide)
theorem cluster_long : (10 : ℝ) ^ 16 < range 17 := range_gt (by decide)

def cG1 : Claim where
  id := "Physics.g1-orbits"
  text := "Registered G1: if gravity's mass at a level were the zoom's k(σ), its range at the orbital-system level would \
    reach 1 AU, where Newton's inverse square is verified."
  statement := ∀ [Published], (boundsObs.au : ℝ) ≤ range 12
  denial := ∀ [Published], ¬ (boundsObs.au : ℝ) ≤ range 12

instance : Refutation cG1 := .ofDenial fun {h} hle => by
  rw [h.bounds] at hle
  have : ((published.au : ℚ) : ℝ) > (10 : ℝ) ^ 11 := by norm_num [published]
  linarith [orbital_short]

def cG2 : Claim where
  id := "Physics.g2-graviton"
  text := "Registered G2: at every level where gravity is measured (planetary to cosmic web) the zoom's range exceeds \
    GWTC-3's graviton bound, ħc/(m_g c²) with m_g ≤ 2.42e-23 eV/c²."
  statement := ∀ [Published], ∀ σ ∈ List.range' 11 10, (boundsObs.gravitonRange : ℝ) ≤ range σ
  denial := ∀ [Published], ¬ ∀ σ ∈ List.range' 11 10, (boundsObs.gravitonRange : ℝ) ≤ range σ

instance : Refutation cG2 := .ofDenial fun {h} hall => by
  rw [h.bounds] at hall
  have h16 := hall 16 (by decide)
  have : ((published.gravitonRange : ℚ) : ℝ) > (10 : ℝ) ^ 15 := by norm_num [published]
  linarith [halo_short]

def cMassless : Claim where
  id := "Physics.gravity-massless"
  text := "What holds: with the zoom's k(σ) as its mass, gravity's range at the orbital-system level would be under \
    10^11 m (about 60 m), and below the graviton bound at every level up to the galactic halo; only from the \
    galaxy clusters up would it exceed the bound. Where gravity is measured it is the grammar's massless member: its k \
    does not follow the zoom."
  statement := ∀ [Published], range 12 < (10 : ℝ) ^ 11 ∧ range 16 < (boundsObs.gravitonRange : ℝ) ∧
    (boundsObs.gravitonRange : ℝ) < range 17

instance : Witness cMassless := .of fun {h} => by
  rw [h.bounds]
  have a : ((published.gravitonRange : ℚ) : ℝ) > (10 : ℝ) ^ 15 := by norm_num [published]
  have b : ((published.gravitonRange : ℚ) : ℝ) < (10 : ℝ) ^ 16 := by norm_num [published]
  exact ⟨orbital_short, by linarith [halo_short], by linarith [cluster_long]⟩

def claims : List Claim := [cNewton, cG1, cG2, cMassless]

end TTLib.Books.Physics.GravityJudge
