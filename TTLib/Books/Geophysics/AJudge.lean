/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import TTLib.Core.Claims
import TTLib.Books.Geophysics.Spatial

/-!
# Geophysics: aftershocks in space, judged (ISS-176, chapter A)

Registered before any distance was computed (ISSUES.md, ISS-176, commit 4ea6c83d); the record `Spatial` is written by
books/T-Theory/geophysics/a_spatial.py.

**The theory, proved here** (`cRing`): in map view a Yukawa areal density `e^{-r/λ}/r` puts `2π e^{-r/λ}` of it in
the ring at distance `r` (the ring's `2πr` cancels the `1/r`), so the distances are exponentially distributed: that is
the shape the registration tests against a power law.

**The data, decided here:** A1, the Yukawa form fits at least as well as the power law, AIC included.
-/

namespace TTLib.Books.Geophysics.AJudge

open Real TTLib

/-- The ring at distance `r` holds `2π e^{-r/λ}` of a Yukawa areal density. -/
theorem ring (ℓ : ℝ) {r : ℝ} (hr : r ≠ 0) : 2 * Real.pi * r * (exp (-r / ℓ) / r) = 2 * Real.pi * exp (-r / ℓ) := by
  field_simp

def cRing : Claim where
  id := "Geophysics.a-ring"
  text := "In map view a Yukawa areal density e^(-r/λ)/r puts 2π e^(-r/λ) in the ring at distance r: the epicentral \
    distances of Yukawa-distributed aftershocks are exponentially distributed."
  statement := ∀ ℓ r : ℝ, r ≠ 0 → 2 * Real.pi * r * (exp (-r / ℓ) / r) = 2 * Real.pi * exp (-r / ℓ)

instance : Witness cRing := .of fun ℓ _ hr => ring ℓ hr

opaque aicYObs : ℚ
opaque aicPObs : ℚ
opaque lambdaObs : ℚ
opaque countObs : ℕ

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  y : aicYObs = Spatial.aicY
  p : aicPObs = Spatial.aicP
  lam : lambdaObs = Spatial.lambda
  count : countObs = Spatial.aftershocks

def cA1 : Claim where
  id := "Geophysics.a1-yukawa"
  text := "Registered A1 (soma-geophysics' prediction 3): the stacked Swiss aftershock distances fit the Yukawa form at \
    least as well as a power law, AIC included."
  statement := ∀ [Recorded], aicYObs ≤ aicPObs
  denial := ∀ [Recorded], ¬ aicYObs ≤ aicPObs

instance : Refutation cA1 := .ofDenial fun {h} => by
  rw [h.y, h.p]; norm_num [Spatial.aicY, Spatial.aicP]

def cUndecided : Claim where
  id := "Geophysics.a-undecided"
  text := "What holds: the two fits differ by less than 2 in AIC, no evidence either way, on 88 aftershocks; the \
    Yukawa range is under a kilometre, the scale of the catalogue's location errors."
  statement := ∀ [Recorded], |aicYObs - aicPObs| < 2 ∧ lambdaObs < 1 ∧ countObs = 88

instance : Witness cUndecided := .of fun {h} => by
  rw [h.y, h.p, h.lam, h.count]
  refine ⟨?_, ?_, rfl⟩ <;> norm_num [Spatial.aicY, Spatial.aicP, Spatial.lambda, abs_lt]

def claims : List Claim := [cRing, cA1, cUndecided]

end TTLib.Books.Geophysics.AJudge
