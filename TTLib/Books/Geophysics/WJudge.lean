/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import TTLib.Core.Claims
import TTLib.Books.Geophysics.Basins

/-!
# Geophysics: basin response in the Linth and Seez valleys, judged (ISS-176, chapter W)

Registered before any waveform was fetched (ISSUES.md, ISS-176, commit c2fab7a5).

**The theory, proved here.** A soft layer of thickness `h` and shear velocity `v` over a rigid base passes a
vertically travelling shear wave with the transfer function `1 / cos(2π f h / v)` (the one-dimensional Green's
function of the book's "Checked" chapter, between two boundaries):

* **W0a** (`cQuarter`): its first resonance is at `f₀ = v / (4h)`, where the cosine vanishes, and below `f₀` the
  cosine is positive: there is no earlier one.
* **W0b** (`cThicker`): a thicker layer of the same material answers lower.

**The data, decided here** from the record `Basins` (written by books/T-Theory/geophysics/w_hv.py): W1, each
valley-floor station's H/V peak in 0.5-10 Hz is above 2; W2, the rock station's is not; W3, the peak frequency falls
downstream, Linthal above Glarus above Walenstadt.
-/

namespace TTLib.Books.Geophysics.WJudge

open Real TTLib

/-- The phase a shear wave of frequency `f` gathers crossing a layer of thickness `h` at velocity `v`, `2π f h / v`;
    the layer's transfer function is `1 / cos` of it. -/
noncomputable def phase (f h v : ℝ) : ℝ := 2 * π * f * h / v

/-- W0a: the quarter-wavelength frequency is a resonance: the transfer function's cosine vanishes there. -/
theorem quarter_wave {h v : ℝ} (hh : 0 < h) (hv : 0 < v) : cos (phase (v / (4 * h)) h v) = 0 := by
  have e : phase (v / (4 * h)) h v = π / 2 := by
    unfold phase; field_simp; ring
  rw [e, cos_pi_div_two]

/-- W0a: and the first: below it the cosine is positive. -/
theorem below_first {f h v : ℝ} (hh : 0 < h) (hv : 0 < v) (hf : 0 ≤ f) (hlt : f < v / (4 * h)) :
    0 < cos (phase f h v) := by
  have h4 : f * (4 * h) < v := by rwa [lt_div_iff₀ (by positivity)] at hlt
  apply cos_pos_of_mem_Ioo
  constructor
  · have : 0 ≤ phase f h v := by unfold phase; positivity
    linarith [pi_pos]
  · unfold phase
    rw [div_lt_iff₀ hv]
    nlinarith [pi_pos]

/-- W0b: a thicker layer of the same material answers lower. -/
theorem thicker_lower {v h₁ h₂ : ℝ} (hv : 0 < v) (h₁0 : 0 < h₁) (h12 : h₁ < h₂) : v / (4 * h₂) < v / (4 * h₁) :=
  div_lt_div_of_pos_left hv (by positivity) (by linarith)

def cQuarter : Claim where
  id := "Geophysics.w-quarter"
  text := "Registered W0a: a soft layer of thickness h and shear velocity v over a rigid base first resonates at \
    f₀ = v/(4h): its transfer function's cosine vanishes there and is positive below it."
  statement := ∀ h v : ℝ, 0 < h → 0 < v → cos (phase (v / (4 * h)) h v) = 0 ∧
    ∀ f : ℝ, 0 ≤ f → f < v / (4 * h) → 0 < cos (phase f h v)

instance : Witness cQuarter := .of fun _ _ hh hv =>
  ⟨quarter_wave hh hv, fun _ hf hlt => below_first hh hv hf hlt⟩

def cThicker : Claim where
  id := "Geophysics.w-thicker"
  text := "Registered W0b: a thicker layer of the same material resonates at a lower frequency."
  statement := ∀ v h₁ h₂ : ℝ, 0 < v → 0 < h₁ → h₁ < h₂ → v / (4 * h₂) < v / (4 * h₁)

instance : Witness cThicker := .of fun _ _ _ hv h₁0 h12 => thicker_lower hv h₁0 h12

/-! ## The record and the verdicts -/

opaque sitesObs : List Basins.Site

/-- Chapter W's record, as written by the script. -/
class Recorded : Prop where
  sites : sitesObs = Basins.sites

/-- A station's peak frequency and amplitude in a record (0 if it is not there). -/
def f0Of (ss : List Basins.Site) (c : String) : ℚ := ((ss.find? (·.code == c)).map (·.f0)).getD 0
def a0Of (ss : List Basins.Site) (c : String) : ℚ := ((ss.find? (·.code == c)).map (·.a0)).getD 0

def cW1 : Claim where
  id := "Geophysics.w-valleys"
  text := "Registered W1: each valley-floor station of the Linth and Seez valleys (Linthal, Glarus, Walenstadt) has an \
    H/V peak above 2 in 0.5-10 Hz."
  statement := ∀ [Recorded], 2 < a0Of sitesObs "SLTM2" ∧ 2 < a0Of sitesObs "SGLK" ∧ 2 < a0Of sitesObs "SWAS"
  denial := ∀ [Recorded], ¬ (2 < a0Of sitesObs "SLTM2" ∧ 2 < a0Of sitesObs "SGLK" ∧ 2 < a0Of sitesObs "SWAS")

instance : Refutation cW1 := .ofDenial fun {h} => by
  rw [h.sites]; simp (config := { decide := true }) [a0Of, Basins.sites]; norm_num

def cW2 : Claim where
  id := "Geophysics.w-rock"
  text := "Registered W2: the rock station (Linth-Limmern) has no H/V peak above 2 in 0.5-10 Hz."
  statement := ∀ [Recorded], a0Of sitesObs "LLS" ≤ 2

instance : Witness cW2 := .of fun {h} => by
  rw [h.sites]; simp (config := { decide := true }) [a0Of, Basins.sites]; norm_num

def cW3 : Claim where
  id := "Geophysics.w-downstream"
  text := "Registered W3: the H/V peak frequency falls downstream, Linthal above Glarus above Walenstadt (Linthal's \
    maximum is not a clear peak: its amplitude is 1.53)."
  statement := ∀ [Recorded], f0Of sitesObs "SGLK" < f0Of sitesObs "SLTM2" ∧ f0Of sitesObs "SWAS" < f0Of sitesObs "SGLK"

instance : Witness cW3 := .of fun {h} => by
  rw [h.sites]; simp (config := { decide := true }) [f0Of, Basins.sites]; norm_num

def cGlarus : Claim where
  id := "Geophysics.w-glarus"
  text := "What holds: Glarus and Walenstadt resonate clearly (H/V 3.0 at 2.43 Hz and 4.9 at 0.56 Hz), the rock does \
    not (1.1), and Walenstadt's frequency is more than four times lower: by the quarter-wavelength law, a soft fill \
    more than four times thicker for the same material."
  statement := ∀ [Recorded], 2 < a0Of sitesObs "SGLK" ∧ 2 < a0Of sitesObs "SWAS" ∧ a0Of sitesObs "LLS" ≤ 2 ∧
    4 * f0Of sitesObs "SWAS" < f0Of sitesObs "SGLK"

instance : Witness cGlarus := .of fun {h} => by
  rw [h.sites]; simp (config := { decide := true }) [a0Of, f0Of, Basins.sites]; norm_num

/-- The chapter's claims. -/
def claims : List Claim := [cQuarter, cThicker, cW1, cW2, cW3, cGlarus]

end TTLib.Books.Geophysics.WJudge
