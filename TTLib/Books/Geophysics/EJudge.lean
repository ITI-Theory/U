/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import TTLib.Core.Claims
import TTLib.Books.Geophysics.Dispersion

/-!
# Geophysics: the Earth's operator by its dispersion, judged (ISS-176, chapter E)

Registered before it was computed (ISSUES.md, ISS-176, commit c9f06b24).

**The theory, proved here.** The programme's master equation in time is Klein-Gordon's (`master-klein-gordon`); a
plane wave solves it at `ω = v √(k² + m²)` (`Fishing.KleinGordon.dispersion`).

* **E0a** (`cNoMass`): without mass, every wavenumber travels at `v`: no dispersion.
* **E0b** (`cRises`): with mass, the group velocity is the derivative `dω/dk = v k / √(k² + m²)` (proved as a
  derivative), and it rises with `k`: higher frequencies travel faster.

A crust whose speed grows with depth disperses the other way: longer periods reach deeper, faster rock.

**The data, decided here** from the record `Dispersion` (written by books/T-Theory/geophysics/e_dispersion.py): E1,
at 10-20 s the stack between MUTEZ and PANIX has a causal arrival in the 2.0-4.0 km/s window with SNR above 5; E2,
it travels faster than at 5-10 s: normal dispersion, the reverse of the Klein-Gordon form's ordering.
-/

namespace TTLib.Books.Geophysics.EJudge

open Real TTLib

/-- The Klein-Gordon form's frequency at wavenumber `k`: `ω = v √(k² + m²)`. -/
noncomputable def omega (v m k : ℝ) : ℝ := v * sqrt (k ^ 2 + m ^ 2)

/-- E0a: without mass the phase velocity `ω / k` is `v` at every positive wavenumber. -/
theorem no_mass {v k : ℝ} (hk : 0 < k) : omega v 0 k / k = v := by
  unfold omega
  rw [show k ^ 2 + (0 : ℝ) ^ 2 = k ^ 2 by ring, sqrt_sq hk.le]
  field_simp

/-- E0b: the group velocity is the derivative `dω/dk = v k / √(k² + m²)`. -/
theorem group_velocity {v m : ℝ} (hm : m ≠ 0) (k : ℝ) :
    HasDerivAt (omega v m) (v * k / sqrt (k ^ 2 + m ^ 2)) k := by
  have hpos : 0 < k ^ 2 + m ^ 2 := by positivity
  have hinner : HasDerivAt (fun k : ℝ => k ^ 2 + m ^ 2) (2 * k) k := by
    simpa using HasDerivAt.add_const (m ^ 2) (hasDerivAt_pow 2 k)
  have hs := HasDerivAt.const_mul v (HasDerivAt.sqrt hinner hpos.ne')
  have e : v * k / sqrt (k ^ 2 + m ^ 2) = v * (2 * k / (2 * sqrt (k ^ 2 + m ^ 2))) := by
    rw [mul_div_mul_left k _ two_ne_zero, mul_div_assoc]
  rw [e]
  exact hs

/-- E0b: and it rises with the wavenumber: higher frequencies travel faster. -/
theorem group_rises {v m k₁ k₂ : ℝ} (hv : 0 < v) (hm : m ≠ 0) (h₁ : 0 < k₁) (h12 : k₁ < k₂) :
    v * k₁ / sqrt (k₁ ^ 2 + m ^ 2) < v * k₂ / sqrt (k₂ ^ 2 + m ^ 2) := by
  have hm2 : 0 < m ^ 2 := by positivity
  have hk₂ : 0 < k₂ := h₁.trans h12
  have s₁ : 0 < sqrt (k₁ ^ 2 + m ^ 2) := sqrt_pos.mpr (by positivity)
  have s₂ : 0 < sqrt (k₂ ^ 2 + m ^ 2) := sqrt_pos.mpr (by positivity)
  rw [div_lt_div_iff₀ s₁ s₂]
  -- v k₁ √(k₂² + m²) < v k₂ √(k₁² + m²): both sides positive, compare the squares
  have lhs : 0 ≤ v * k₁ * sqrt (k₂ ^ 2 + m ^ 2) := by positivity
  have rhs : 0 ≤ v * k₂ * sqrt (k₁ ^ 2 + m ^ 2) := by positivity
  rw [← abs_of_nonneg lhs, ← abs_of_nonneg rhs, ← sq_lt_sq]
  rw [mul_pow, mul_pow, mul_pow, mul_pow, sq_sqrt (by positivity), sq_sqrt (by positivity)]
  have : k₁ ^ 2 < k₂ ^ 2 := by nlinarith
  nlinarith [mul_lt_mul_of_pos_right this hm2, pow_pos hv 2]

def cNoMass : Claim where
  id := "Geophysics.e-no-mass"
  text := "Registered E0a: without mass the master equation in time does not disperse: every wavenumber travels at v."
  statement := ∀ v k : ℝ, 0 < k → omega v 0 k / k = v

instance : Witness cNoMass := .of fun _ _ hk => no_mass hk

def cRises : Claim where
  id := "Geophysics.e-rises"
  text := "Registered E0b: with mass, the master equation's group velocity dω/dk = v k / √(k² + m²) rises with the \
    wavenumber: in the Klein-Gordon form higher frequencies travel faster."
  statement := ∀ v m : ℝ, 0 < v → m ≠ 0 →
    (∀ k, HasDerivAt (omega v m) (v * k / sqrt (k ^ 2 + m ^ 2)) k) ∧
    ∀ k₁ k₂ : ℝ, 0 < k₁ → k₁ < k₂ → v * k₁ / sqrt (k₁ ^ 2 + m ^ 2) < v * k₂ / sqrt (k₂ ^ 2 + m ^ 2)

instance : Witness cRises := .of fun _ _ hv hm => ⟨group_velocity hm, fun _ _ h₁ h12 => group_rises hv hm h₁ h12⟩

/-! ## The record and the verdicts -/

opaque bandsObs : List Dispersion.Band

/-- Chapter E's record, as written by the script. -/
class Recorded : Prop where
  bands : bandsObs = Dispersion.bands

/-- A band's arrival lag and SNR in a record (0 if it is not there). -/
def lagOf (bs : List Dispersion.Band) (n : String) : ℚ := ((bs.find? (·.name == n)).map (·.lag)).getD 0
def snrOf (bs : List Dispersion.Band) (n : String) : ℚ := ((bs.find? (·.name == n)).map (·.snr)).getD 0

def cE1 : Claim where
  id := "Geophysics.e-long-arrival"
  text := "Registered E1: at 10-20 s the noise between MUTEZ and PANIX gives a causal arrival in the 2.0-4.0 km/s \
    window with SNR above 5."
  statement := ∀ [Recorded], 5 < snrOf bandsObs "long" ∧ Dispersion.distance / 4 ≤ lagOf bandsObs "long" ∧
    lagOf bandsObs "long" ≤ Dispersion.distance / 2

instance : Witness cE1 := .of fun {h} => by
  rw [h.bands]; simp (config := { decide := true }) [snrOf, lagOf, Dispersion.bands, Dispersion.distance]; norm_num

def cE2 : Claim where
  id := "Geophysics.e-normal"
  text := "Registered E2: the 10-20 s arrival travels faster than the 5-10 s one (2.85 against 2.73 km/s; two \
    one-second samples apart): normal dispersion, the reverse of the Klein-Gordon form's ordering."
  statement := ∀ [Recorded], Dispersion.distance / lagOf bandsObs "short" < Dispersion.distance / lagOf bandsObs "long"

instance : Witness cE2 := .of fun {h} => by
  rw [h.bands]; simp (config := { decide := true }) [lagOf, Dispersion.bands, Dispersion.distance]; norm_num

/-- The chapter's claims. -/
def claims : List Claim := [cNoMass, cRises, cE1, cE2]

end TTLib.Books.Geophysics.EJudge
