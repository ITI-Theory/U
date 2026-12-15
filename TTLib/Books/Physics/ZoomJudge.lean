/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import TTLib.Core.Claims
import TTLib.Concepts.Levels

/-!
# Physics: the zoom ladder against the dial's own lengths, judged (ISS-176)

Registered before the verdicts were computed (ISSUES.md, ISS-176, commit 86f8f543).

P21's Zoom Operator: `k(σ) = k_P / Λ_Z^σ` with `Λ_Z = 10^3.047` (60.93 decades in 20 steps), so the level at dial
step `σ` has length `ℓ_P Λ_Z^σ`, `log₁₀ L(σ) = -34.79 + 3.0465 σ`. The levels' own lengths are TTLib's
(`TTLib.Levels.extents`, in the dial's order). Z1: every level within 2 decades of the ladder (the distance to the
nearer end of its range; integers, in ten-thousandths of a decade); Z2: the least-squares slope of the levels' log lengths (a range's midpoint) against `σ`
within 10% of 3.0465; Z3: at least 14 of the 21 within the 2 decades. All three are decided by evaluation here, from
the model's own data: no record is needed.

Proved besides (`cForced`): a ladder of 20 equal steps between fixed ends has its step fixed by them, so with the
Planck length and the Hubble length given, the step carries nothing beyond `H₀` (as P21 itself says).
-/

namespace TTLib.Books.Physics.ZoomJudge

open TTLib TTLib.Levels

/-- The ladder's log length at step `σ`, `-34.79 + 3.0465 σ`, in ten-thousandths of a decade (integers, so the kernel
    decides every comparison) (`ℓ_P = 1/k_P`, `k_P = 6.19 × 10³⁴ m⁻¹`). -/
def ladder (σ : ℕ) : ℤ := -347900 + 30465 * σ

/-- How far a log length lies outside a range of powers `[lo, hi]` (0 inside it), in ten-thousandths of a decade. -/
def gap (x lo hi : ℤ) : ℤ := if x < 10000 * lo then 10000 * lo - x else if 10000 * hi < x then x - 10000 * hi else 0

/-- Each level with its step and its distance from the ladder. -/
def distances : List (String × ℕ × ℤ) :=
  extents.zipIdx.map fun ((id, e), σ) => (id, σ, gap (ladder σ) e.lengthLo e.lengthHi)

/-- The levels within 2 decades of the ladder. -/
def near : List (String × ℕ × ℤ) := distances.filter fun d => decide (d.2.2 ≤ 20000)

/-- The points: each level's step and twice its log length's midpoint, `lo + hi`. -/
def points : List (ℤ × ℤ) := extents.zipIdx.map fun ((_, e), σ) => ((σ : ℤ), e.lengthLo + e.lengthHi)

/-- The least-squares slope of log length against step, `(nΣxy - ΣxΣy) / (nΣx² - (Σx)²)`, as a numerator and a
    denominator (the `2` undoes the doubled midpoints). -/
def slopeNum : ℤ :=
  points.length * (points.map fun (x, y) => x * y).sum - (points.map (·.1)).sum * (points.map (·.2)).sum
def slopeDen : ℤ := 2 * (points.length * (points.map fun (x, _) => x * x).sum - (points.map (·.1)).sum ^ 2)

theorem near_ids : near.map (·.1) = ["quantum-foam", "string-boundary", "compact-object", "cosmic-web"] := by
  decide

theorem near_count : near.length = 4 := by decide

/-- The slope is 1038/385 ≈ 2.696 (2073/770 before the orbital and stellar extents were corrected, 15 Dec). -/
theorem slope_eq : slopeNum * 385 = 1038 * slopeDen ∧ 0 < slopeDen := by decide

theorem atomic_far : ("atomic", 3, (156505 : ℤ)) ∈ distances := by decide

/-! ## The verdicts -/

def cZ1 : Claim where
  id := "Physics.z1-ladder"
  text := "Registered Z1: every level of the dial lies within 2 decades of P21's zoom ladder, log₁₀ L(σ) = -34.79 + \
    3.0465 σ."
  statement := ∀ d ∈ distances, d.2.2 ≤ 20000

instance : Refutation cZ1 := .of fun h => absurd (h _ atomic_far) (by norm_num)

def cZ2 : Claim where
  id := "Physics.z2-slope"
  text := "Registered Z2: the least-squares slope of the levels' log lengths against σ lies within 10% of 3.0465."
  statement := |slopeNum * 100000 - 304650 * slopeDen| ≤ 30465 * slopeDen

instance : Refutation cZ2 := .of fun h =>
  absurd (show |slopeNum * 100000 - 304650 * slopeDen| ≤ 30465 * slopeDen from h) (by decide)

def cZ3 : Claim where
  id := "Physics.z3-majority"
  text := "Registered Z3: at least 14 of the dial's 21 levels lie within 2 decades of the ladder."
  statement := 14 ≤ near.length

instance : Refutation cZ3 := .of fun h => absurd (show 14 ≤ near.length from h) (by rw [near_count]; norm_num)

/-- A ladder of 20 equal steps between fixed ends: the ends fix the step. -/
theorem step_forced {a b s : ℚ} (h : a + 20 * s = b) : s = (b - a) / 20 := by linarith

def cForced : Claim where
  id := "Physics.z-forced"
  text := "A ladder of 20 equal steps between fixed ends has its step fixed by the ends: with the Planck length and \
    the Hubble length given, Λ_Z carries nothing beyond H₀ (as P21 says)."
  statement := ∀ a b s : ℚ, a + 20 * s = b → s = (b - a) / 20

instance : Witness cForced := .of fun _ _ _ h => step_forced h

def cZoom : Claim where
  id := "Physics.zoom"
  text := "What holds: only four levels lie within 2 decades of the zoom ladder, the two ends (fixed by construction), \
    the string boundary next to the first and the compact objects (whose range spans seven decades); the dial's \
    log lengths rise with slope 1038/385 ≈ 2.70 per step, 11.5% below the ladder's; the atomic level is 15.7 decades \
    from it."
  statement := near.map (·.1) = ["quantum-foam", "string-boundary", "compact-object", "cosmic-web"] ∧
    (slopeNum * 385 = 1038 * slopeDen ∧ 0 < slopeDen) ∧ ("atomic", 3, (156505 : ℤ)) ∈ distances

instance : Witness cZoom := .of ⟨near_ids, slope_eq, atomic_far⟩

/-- The Bohr radius from the constants (CODATA 2018): `ħc / (m_e c² α)`, in fm, with `ħc = 197.3269804 MeV fm`,
    `m_e c² = 0.51099895 MeV`, `1/α = 137.035999`. -/
def bohrFm : ℚ := 197.3269804 * 137.035999 / 0.51099895

theorem bohr_range : 52917 < bohrFm ∧ bohrFm < 52918 := by norm_num [bohrFm]

def cBohr : Claim where
  id := "Physics.z-bohr"
  text := "The atomic level's length is set by a coupling, not a step: the Bohr radius ħc/(m_e c² α) is 52,917 fm, \
    5.29 × 10⁻¹¹ m (CODATA 2018)."
  statement := 52917 < bohrFm ∧ bohrFm < 52918

instance : Witness cBohr := .of bohr_range

/-- The chapter's claims. -/
def claims : List Claim := [cZ1, cZ2, cZ3, cForced, cZoom, cBohr]

end TTLib.Books.Physics.ZoomJudge
