/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.NormNum
import Lean.Data.Json
import TTLib.Core.Claims

/-!
# Third-party data: cosmology (TTLib observations)

The observations the programme's cosmological numbers are held to, each once with its value, its published
1σ error, the data set and its bibliography key; and the programme's predictions against them, each a claim
whose verdict is proved here, not typed. Until 9 Dec these numbers sat as literals in `sherlock/impact.py`, in
the statements of `Fishing.Cosmology` and in the papers.

* Planck 2018, TT,TE,EE+lowE+lensing, base ΛCDM (`planck2018cosmology`); Ω_K with BAO. Planck quotes no error
  for Ω_DM alone, so it borrows Ω_m's, as the course and P3 do (ISS-130, Cosmo-DarkMatter-Sigma).
* DESI DR2 BAO with CMB and supernovae (DESI 2025, arXiv:2503.14738; arXiv:2507.09981): evolving dark energy
  preferred at 2.8σ to 4.2σ by the supernova sample used.

The predictions: P21's budget Ω_Λ = 7/11, Ω_DM = 3/11, Ω_b = 1/22 (`CosmologicalConstant.lean`); the flat fit
15/22, found after the fact by Sherlock's fishing (27 Nov, `Fishing.Cosmology.flat_fit`) and
recorded as a prediction to test against the next surveys, not as a result; P21's
falsifier, w ≠ -1 at 5σ.
-/

namespace TTLib.Observations

/-- An observation: a quantity's value and its published 1σ error. -/
structure Observation where
  id : String
  quantity : String
  value : ℚ
  sigma : ℚ
  dataset : String
  source : String

def planck2018 : String := "Planck 2018, TT,TE,EE+lowE+lensing, base ΛCDM"

def omegaLambda : Observation := ⟨"planck2018-omega-lambda", "Ω_Λ", 0.6847, 0.0073, planck2018,
  "planck2018cosmology"⟩
def omegaM : Observation := ⟨"planck2018-omega-m", "Ω_m", 0.3153, 0.0073, planck2018, "planck2018cosmology"⟩
def omegaB : Observation := ⟨"planck2018-omega-b", "Ω_b", 0.0493, 0.0006, planck2018, "planck2018cosmology"⟩
def omegaDM : Observation := ⟨"planck2018-omega-dm", "Ω_DM", 0.2645, 0.0073,
  planck2018 ++ " (the error Ω_m's, borrowed)", "planck2018cosmology"⟩
def omegaK : Observation := ⟨"planck2018-omega-k", "Ω_K", 0.0007, 0.0019, planck2018 ++ " with BAO",
  "planck2018cosmology"⟩

def observations : List Observation := [omegaLambda, omegaM, omegaB, omegaDM, omegaK]

/-- A prediction of the programme against an observation. -/
structure Prediction where
  id : String
  text : String
  predicted : ℚ
  observation : Observation
  source : String

/-- How many σ the prediction lies from the observation. -/
def Prediction.sigmas (p : Prediction) : ℚ := |p.predicted - p.observation.value| / p.observation.sigma

def pLambda : Prediction := ⟨"p21-omega-lambda", "Ω_Λ = 7/11", 7 / 11, omegaLambda, "P21"⟩
def pDM : Prediction := ⟨"p21-omega-dm", "Ω_DM = 3/11", 3 / 11, omegaDM, "P21"⟩
def pB : Prediction := ⟨"p21-omega-b", "Ω_b = 1/22", 1 / 22, omegaB, "P21"⟩
def pFlatLambda : Prediction := ⟨"flat-omega-lambda", "Ω_Λ = 15/22 (flat; recorded after the fact as a prediction)", 15 / 22,
  omegaLambda, "Fishing.Cosmology.flat_fit"⟩
def pFlatM : Prediction := ⟨"flat-omega-m", "Ω_m = 7/22 (flat; recorded after the fact as a prediction)", 7 / 22, omegaM,
  "Fishing.Cosmology.flat_fit"⟩

def predictions : List Prediction := [pLambda, pDM, pB, pFlatLambda, pFlatM]

/-! ## The verdicts -/

theorem lambda_misses : 6.5 < pLambda.sigmas := by
  norm_num [Prediction.sigmas, pLambda, omegaLambda, abs_of_pos, abs_of_neg]

theorem dm_within : pDM.sigmas < 1.2 := by
  norm_num [Prediction.sigmas, pDM, omegaDM, abs_of_pos, abs_of_neg]

theorem b_misses : 6.4 < pB.sigmas := by
  norm_num [Prediction.sigmas, pB, omegaB, abs_of_pos, abs_of_neg]

theorem flat_within : pFlatLambda.sigmas < 0.4 ∧ pFlatM.sigmas < 0.4 := by
  constructor <;> norm_num [Prediction.sigmas, pFlatLambda, pFlatM, omegaLambda, omegaM, abs_of_pos, abs_of_neg]

/-- DESI DR2's preference for evolving dark energy, as a range of significance. -/
structure Tension where
  id : String
  low : ℚ
  high : ℚ
  dataset : String
  source : String

def desiDR2 : Tension := ⟨"desi-dr2-evolving-de", 2.8, 4.2,
  "DESI DR2 BAO with CMB and supernovae", "arXiv:2503.14738; arXiv:2507.09981"⟩

/-- P21's own falsifier for w = -1 is a 5σ preference: DESI DR2's highest is below it. -/
theorem desi_below_falsifier : desiDR2.high < 5 := by norm_num [desiDR2]

/-! ## As claims (`#status` reads them) -/

def cLambda : Claim where
  id := "data.p21-omega-lambda"
  text := "Ω_Λ = 7/11 agrees with Planck 2018 within 2σ."
  statement := pLambda.sigmas ≤ 2

instance : Refutation cLambda := .of fun h => absurd h (not_le.mpr (lt_trans (by norm_num : (2 : ℚ) < 6.5) lambda_misses))

def cDM : Claim where
  id := "data.p21-omega-dm"
  text := "Ω_DM = 3/11 agrees with Planck 2018 within 2σ (with Ω_m's error, borrowed)."
  statement := pDM.sigmas ≤ 2

instance : Witness cDM := .of (le_of_lt (lt_trans dm_within (by norm_num)))

def cB : Claim where
  id := "data.p21-omega-b"
  text := "Ω_b = 1/22 agrees with Planck 2018 within 2σ."
  statement := pB.sigmas ≤ 2

instance : Refutation cB := .of fun h => absurd h (not_le.mpr (lt_trans (by norm_num : (2 : ℚ) < 6.4) b_misses))

def cFlat : Claim where
  id := "data.flat-fit"
  text := "Flat, with the shortfall as dark energy: Ω_Λ = 15/22 and Ω_m = 7/22 lie within 0.4σ of Planck 2018 \
    (found after the fact on 27 Nov and recorded as a prediction for the next surveys: not evidence; a
    grid of step 1/22 lands this close by chance about 13% of the time)."
  statement := pFlatLambda.sigmas < 0.4 ∧ pFlatM.sigmas < 0.4

instance : Witness cFlat := .of flat_within

def cDesi : Claim where
  id := "data.p21-w-falsifier"
  text := "P21's falsifier (evolving dark energy at 5σ) is not met by DESI DR2."
  statement := desiDR2.high < 5

instance : Witness cDesi := .of desi_below_falsifier

/-! ## The data, published -/

def toFloat (q : ℚ) : Float := Float.ofInt q.num / Float.ofNat q.den

open Lean in
def json : Json :=
  Json.mkObj [
    ("observations", Json.arr (observations.map fun o => Json.mkObj [("id", o.id), ("quantity", o.quantity),
      ("value", toJson (toFloat o.value)), ("sigma", toJson (toFloat o.sigma)), ("dataset", o.dataset),
      ("source", o.source)]).toArray),
    ("predictions", Json.arr (predictions.map fun p => Json.mkObj [("id", p.id), ("text", p.text),
      ("predicted", toJson (toFloat p.predicted)), ("observation", p.observation.id),
      ("sigmas", toJson (toFloat p.sigmas)), ("source", p.source)]).toArray),
    ("tensions", Json.arr #[Json.mkObj [("id", desiDR2.id), ("low", toJson (toFloat desiDR2.low)),
      ("high", toJson (toFloat desiDR2.high)), ("dataset", desiDR2.dataset), ("source", desiDR2.source)]])]

end TTLib.Observations
