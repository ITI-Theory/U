/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.Inv
import TTLib.Core.Claims
import TTLib.Observations.Cosmology

/-!
# Physics: the eleven's partition and w = -1 against the sky, judged (ISS-176)

Registered before the verdicts were computed (ISSUES.md, ISS-176, commit 31acb570). The data are published
numbers, read from the papers while choosing them; the registration fixed the datasets, the comparisons and the
criterion, `TTLib.Observations.Cosmology`'s 2σ (9 Dec), the dataset's σ alone.

**The check (C), proved here.** The master equation's static Green's function in three dimensions, `e^{-mr}/r`
(Yukawa's), solves the radial equation `G'' + (2/r) G' = m² G` off the origin, and its exponential falls by `e`
over `1/m`: its range. With the charged pion's mass the range is 1.41 fm, the nuclear force's. Yukawa built the
form so; it is a check, not a test.

**The data, decided here** (the numbers in `TTLib.Observations.Cosmology`):
P1, the budget's matter share `3/11 + 1/22 = 7/22` within 2σ of Ω_m in P-ACT and in DESI DR2 + CMB (P-ACT-LB2
reported beside them); P2, `Ω_Λ = 7/11` within 2σ of `1 - Ω_m` in both; P3, `Ω_DM = 3/11` and `Ω_b = 1/22` within
2σ of P-ACT-LB's `ω_c/h²` and `ω_b/h²`, σ to first order; P4a, no DESI DR2 combination prefers evolving dark
energy at 5σ (P21's falsifier); P4b, none at 3σ.
-/

namespace TTLib.Books.Physics.SkyJudge

open Real TTLib TTLib.Observations

/-! ## C: Yukawa's Green's function -/

/-- The static Green's function's radial form, `e^{-mr}/r`, and its first two derivatives. -/
noncomputable def G (m r : ℝ) : ℝ := exp (-m * r) / r
noncomputable def G' (m r : ℝ) : ℝ := -(m * r + 1) * exp (-m * r) / r ^ 2
noncomputable def G'' (m r : ℝ) : ℝ := (m ^ 2 * r ^ 2 + 2 * m * r + 2) * exp (-m * r) / r ^ 3

theorem hasDerivAt_expNeg (m r : ℝ) : HasDerivAt (fun r => exp (-m * r)) (-m * exp (-m * r)) r := by
  have hl : HasDerivAt (fun x => -m * x) (-m * 1) r := HasDerivAt.const_mul (-m) (hasDerivAt_id r)
  exact HasDerivAt.congr_deriv (HasDerivAt.comp r (Real.hasDerivAt_exp (-m * r)) hl) (by ring)

theorem hasDerivAt_G (m : ℝ) {r : ℝ} (hr : r ≠ 0) : HasDerivAt (G m) (G' m r) r := by
  have h := HasDerivAt.div (hasDerivAt_expNeg m r) (hasDerivAt_id r) hr
  have e : G' m r = (-m * exp (-m * r) * r - exp (-m * r) * 1) / r ^ 2 := by
    unfold G'; field_simp; ring
  rw [e]; exact h

theorem hasDerivAt_G' (m : ℝ) {r : ℝ} (hr : r ≠ 0) : HasDerivAt (G' m) (G'' m r) r := by
  have hn : HasDerivAt (fun r => -(m * r + 1) * exp (-m * r))
      (-(m * 1) * exp (-m * r) + -(m * r + 1) * (-m * exp (-m * r))) r := by
    have hl : HasDerivAt (fun r => -(m * r + 1)) (-(m * 1)) r :=
      HasDerivAt.neg (HasDerivAt.add_const 1 (HasDerivAt.const_mul m (hasDerivAt_id r)))
    exact HasDerivAt.mul hl (hasDerivAt_expNeg m r)
  have h := HasDerivAt.div hn (hasDerivAt_pow 2 r) (pow_ne_zero 2 hr)
  have e : G'' m r = ((-(m * 1) * exp (-m * r) + -(m * r + 1) * (-m * exp (-m * r))) * r ^ 2 -
      -(m * r + 1) * exp (-m * r) * (↑2 * r ^ (2 - 1))) / (r ^ 2) ^ 2 := by
    unfold G''; field_simp; ring
  rw [e]; exact h

/-- C: off the origin, `e^{-mr}/r` solves the radial equation `G'' + (2/r) G' = m² G`. -/
theorem radial (m : ℝ) {r : ℝ} (hr : r ≠ 0) : G'' m r + 2 / r * G' m r = m ^ 2 * G m r := by
  unfold G G' G''; field_simp; ring

/-- C: over `1/m` the exponential falls by `e`: the range. -/
theorem falls_by_e {m : ℝ} (hm : m ≠ 0) (r : ℝ) : exp (-m * (r + 1 / m)) = exp (-1) * exp (-m * r) := by
  rw [← Real.exp_add]; congr 1; field_simp; ring

/-- The charged pion's mass and `ħc` (PDG 2024; CODATA), in MeV and MeV fm. -/
def pionMass : ℚ := 139.57039
def hbarC : ℚ := 197.3269804

/-- C: the range `ħc / (m_π c²)` is 1.41 fm. -/
theorem pion_range : 1.41 < hbarC / pionMass ∧ hbarC / pionMass < 1.42 := by
  norm_num [hbarC, pionMass]

def cRadial : Claim where
  id := "Physics.c-yukawa"
  text := "Registered C (a check): off the origin the static Green's function e^(-mr)/r solves the radial equation \
    G'' + (2/r) G' = m² G (its derivatives computed, not assumed), and its exponential falls by e over 1/m."
  statement := ∀ m r : ℝ, r ≠ 0 → HasDerivAt (G m) (G' m r) r ∧ HasDerivAt (G' m) (G'' m r) r ∧
    G'' m r + 2 / r * G' m r = m ^ 2 * G m r ∧ (m ≠ 0 → exp (-m * (r + 1 / m)) = exp (-1) * exp (-m * r))

instance : Witness cRadial := .of fun m r hr =>
  ⟨hasDerivAt_G m hr, hasDerivAt_G' m hr, radial m hr, fun hm => falls_by_e hm r⟩

/-! ## The published record

The verdicts below are proved from the papers' numbers as recorded: `skyObs`, `desiObs` and `pionObs` are opaque, and
`Published` says they are what `TTLib.Observations.Cosmology` (and the pion's line above) record. -/

opaque skyObs : List Observation
opaque desiObs : List (String × ℚ)
opaque pionObs : ℚ × ℚ

/-- The record: the papers' numbers, as `TTLib.Observations.Cosmology` holds them. -/
class Published : Prop where
  sky : skyObs = observations
  desi : desiObs = desiPreferences
  pion : pionObs = (pionMass, hbarC)

/-- An observation by its id (a placeholder with σ 1 if it is not there). -/
def lookup (os : List Observation) (id : String) : Observation :=
  (os.find? (·.id == id)).getD ⟨id, "", 0, 1, "", ""⟩

/-- How many σ a prediction lies from an observation. -/
def dist (p : ℚ) (o : Observation) : ℚ := |p - o.value| / o.sigma

macro "published" : tactic => `(tactic| (
  simp (config := { decide := true }) [lookup, observations, omegaLambda, omegaM, omegaB, omegaDM, omegaK,
    pactOmegaM, pactLB2OmegaM, pactLBOmegaBh2, pactLBOmegaCh2, pactLBH0, pactLBOmegaM, desiOmegaM, pactOmegaLambda,
    desiOmegaLambda, flatLambda]))

theorem l_pactM [h : Published] : lookup skyObs "pact-omega-m" = pactOmegaM := by rw [h.sky]; published
theorem l_desiM [h : Published] : lookup skyObs "desi-dr2-cmb-omega-m" = desiOmegaM := by rw [h.sky]; published
theorem l_lb2M [h : Published] : lookup skyObs "pact-lb2-omega-m" = pactLB2OmegaM := by rw [h.sky]; published
theorem l_pactL [h : Published] : lookup skyObs "pact-omega-lambda" = pactOmegaLambda := by
  rw [h.sky]; published
theorem l_desiL [h : Published] : lookup skyObs "desi-dr2-cmb-omega-lambda" = desiOmegaLambda := by
  rw [h.sky]; published
theorem l_ch2 [h : Published] : lookup skyObs "pact-lb-omega-c-h2" = pactLBOmegaCh2 := by rw [h.sky]; published
theorem l_bh2 [h : Published] : lookup skyObs "pact-lb-omega-b-h2" = pactLBOmegaBh2 := by rw [h.sky]; published
theorem l_h0 [h : Published] : lookup skyObs "pact-lb-h0" = pactLBH0 := by rw [h.sky]; published

def cPion : Claim where
  id := "Physics.c-pion"
  text := "Registered C (a check): with the charged pion's mass (139.57039 MeV) the range ħc/(m_π c²) is 1.41 fm, \
    the nuclear force's."
  statement := ∀ [Published], 1.41 < pionObs.2 / pionObs.1 ∧ pionObs.2 / pionObs.1 < 1.42

instance : Witness cPion := .of fun {h} => by rw [h.pion]; exact pion_range

/-! ## P1, P2: the budget's shares -/

theorem m_pact : pMPact.sigmas < 0.9 := by
  norm_num [Prediction.sigmas, pMPact, pactOmegaM, abs_of_pos, abs_of_neg]

theorem m_desi : 4.2 < pMDesi.sigmas := by
  norm_num [Prediction.sigmas, pMDesi, desiOmegaM, abs_of_pos, abs_of_neg]

theorem m_lb2 : 5 < pMLB2.sigmas := by
  norm_num [Prediction.sigmas, pMLB2, pactLB2OmegaM, abs_of_pos, abs_of_neg]

theorem lambda_pact : 7 < pLambdaPact.sigmas := by
  norm_num [Prediction.sigmas, pLambdaPact, pactOmegaLambda, flatLambda, pactOmegaM, abs_of_pos, abs_of_neg]

theorem lambda_desi : 16 < pLambdaDesi.sigmas := by
  norm_num [Prediction.sigmas, pLambdaDesi, desiOmegaLambda, flatLambda, desiOmegaM, abs_of_pos, abs_of_neg]

def cP1Pact : Claim where
  id := "Physics.p1-pact"
  text := "Registered P1: the budget's matter share 3/11 + 1/22 = 7/22 lies within 2σ of P-ACT's Ω_m (0.312 ± 0.007)."
  statement := ∀ [Published], dist (7 / 22) (lookup skyObs "pact-omega-m") ≤ 2

instance : Witness cP1Pact := .of fun {_} => by
  rw [l_pactM]; exact le_of_lt (lt_trans m_pact (by norm_num))

def cP1Desi : Claim where
  id := "Physics.p1-desi"
  text := "Registered P1: the budget's matter share 7/22 lies within 2σ of DESI DR2 + CMB's Ω_m (0.3027 ± 0.0036)."
  statement := ∀ [Published], dist (7 / 22) (lookup skyObs "desi-dr2-cmb-omega-m") ≤ 2
  denial := ∀ [Published], ¬ dist (7 / 22) (lookup skyObs "desi-dr2-cmb-omega-m") ≤ 2

instance : Refutation cP1Desi := .ofDenial fun {_} => by
  rw [l_desiM]; exact not_le.mpr (lt_trans (by norm_num) m_desi)

def cP1LB2 : Claim where
  id := "Physics.p1-pact-lb2"
  text := "Reported beside P1 (shares DESI DR2's BAO): 7/22 lies within 2σ of P-ACT-LB2's Ω_m (0.3003 ± 0.0035)."
  statement := ∀ [Published], dist (7 / 22) (lookup skyObs "pact-lb2-omega-m") ≤ 2
  denial := ∀ [Published], ¬ dist (7 / 22) (lookup skyObs "pact-lb2-omega-m") ≤ 2

instance : Refutation cP1LB2 := .ofDenial fun {_} => by
  rw [l_lb2M]; exact not_le.mpr (lt_trans (by norm_num) m_lb2)

def cP2Pact : Claim where
  id := "Physics.p2-pact"
  text := "Registered P2: Ω_Λ = 7/11 lies within 2σ of P-ACT's 1 - Ω_m (0.688 ± 0.007)."
  statement := ∀ [Published], dist (7 / 11) (lookup skyObs "pact-omega-lambda") ≤ 2
  denial := ∀ [Published], ¬ dist (7 / 11) (lookup skyObs "pact-omega-lambda") ≤ 2

instance : Refutation cP2Pact := .ofDenial fun {_} => by
  rw [l_pactL]; exact not_le.mpr (lt_trans (by norm_num) lambda_pact)

def cP2Desi : Claim where
  id := "Physics.p2-desi"
  text := "Registered P2: Ω_Λ = 7/11 lies within 2σ of DESI DR2 + CMB's 1 - Ω_m (0.6973 ± 0.0036)."
  statement := ∀ [Published], dist (7 / 11) (lookup skyObs "desi-dr2-cmb-omega-lambda") ≤ 2
  denial := ∀ [Published], ¬ dist (7 / 11) (lookup skyObs "desi-dr2-cmb-omega-lambda") ≤ 2

instance : Refutation cP2Desi := .ofDenial fun {_} => by
  rw [l_desiL]; exact not_le.mpr (lt_trans (by norm_num) lambda_desi)

/-! ## P3: the dark sector's split, from P-ACT-LB's physical densities -/

/-- A density parameter from its physical density and `H₀`, `Ω = ω / h²`, `h = H₀/100`. -/
def density (ω H : Observation) : ℚ := ω.value / (H.value / 100) ^ 2

/-- Its variance to first order, the inputs independent: `(σ_ω / h²)² + (2 Ω σ_h / h)²`. -/
def variance (ω H : Observation) : ℚ :=
  (ω.sigma / (H.value / 100) ^ 2) ^ 2 + (2 * density ω H * (H.sigma / 100) / (H.value / 100)) ^ 2

/-- Within `k` σ, compared as squares (exact in ℚ). -/
def within (k p : ℚ) (ω H : Observation) : Prop := (p - density ω H) ^ 2 ≤ k ^ 2 * variance ω H

/-- Beyond 5.5σ each. -/
theorem dm_beyond : ¬ within 5.5 (3 / 11) pactLBOmegaCh2 pactLBH0 := by
  norm_num [within, density, variance, pactLBOmegaCh2, pactLBH0]

theorem b_beyond : ¬ within 5.5 (1 / 22) pactLBOmegaBh2 pactLBH0 := by
  norm_num [within, density, variance, pactLBOmegaBh2, pactLBH0]

theorem not_within_of {k k' p : ℚ} {ω H : Observation} (hk : 0 ≤ k) (hkk : k ≤ k') (h : ¬ within k' p ω H) :
    ¬ within k p ω H := fun hw => h (le_trans hw (mul_le_mul_of_nonneg_right (pow_le_pow_left₀ hk hkk 2)
      (by unfold variance; positivity)))

def cP3DM : Claim where
  id := "Physics.p3-dm"
  text := "Registered P3: Ω_DM = 3/11 lies within 2σ of P-ACT-LB's Ω_c = ω_c/h² (0.118/0.6822², σ to first order)."
  statement := ∀ [Published], within 2 (3 / 11) (lookup skyObs "pact-lb-omega-c-h2") (lookup skyObs "pact-lb-h0")
  denial := ∀ [Published], ¬ within 2 (3 / 11) (lookup skyObs "pact-lb-omega-c-h2") (lookup skyObs "pact-lb-h0")

instance : Refutation cP3DM := .ofDenial fun {_} => by
  rw [l_ch2, l_h0]; exact not_within_of (by norm_num) (by norm_num) dm_beyond

def cP3B : Claim where
  id := "Physics.p3-b"
  text := "Registered P3: Ω_b = 1/22 lies within 2σ of P-ACT-LB's Ω_b = ω_b/h² (0.0226/0.6822², σ to first order)."
  statement := ∀ [Published], within 2 (1 / 22) (lookup skyObs "pact-lb-omega-b-h2") (lookup skyObs "pact-lb-h0")
  denial := ∀ [Published], ¬ within 2 (1 / 22) (lookup skyObs "pact-lb-omega-b-h2") (lookup skyObs "pact-lb-h0")

instance : Refutation cP3B := .ofDenial fun {_} => by
  rw [l_bh2, l_h0]; exact not_within_of (by norm_num) (by norm_num) b_beyond

theorem l_lbM [h : Published] : lookup skyObs "pact-lb-omega-m" = pactLBOmegaM := by rw [h.sky]; published

/-- With Ω_m's error for the same combination (0.005) in place of the first-order one, 3/11 still misses Ω_c. -/
theorem dm_robust : 3.5 < |3 / 11 - density pactLBOmegaCh2 pactLBH0| / pactLBOmegaM.sigma := by
  norm_num [density, pactLBOmegaCh2, pactLBH0, pactLBOmegaM, abs_of_pos, abs_of_neg]

def cP3Robust : Claim where
  id := "Physics.p3-robust"
  text := "Not registered, a check on P3's error: with P-ACT-LB's own Ω_m error (0.005), half as large again as the \
    first-order error of Ω_c and a fair guide to it, Ω_DM = 3/11 still lies more than 3.5σ from Ω_c."
  statement := ∀ [Published], 3.5 < |3 / 11 - density (lookup skyObs "pact-lb-omega-c-h2") (lookup skyObs "pact-lb-h0")| /
    (lookup skyObs "pact-lb-omega-m").sigma

instance : Witness cP3Robust := .of fun {_} => by rw [l_ch2, l_h0, l_lbM]; exact dm_robust

/-! ## P4: w = -1 against DESI DR2 -/

theorem below_five : ∀ c ∈ desiPreferences, c.2 < 5 := by
  intro c hc
  simp only [desiPreferences, List.mem_cons, List.mem_nil_iff, or_false] at hc
  rcases hc with rfl | rfl | rfl | rfl <;> norm_num

theorem desy5_mem : (("+ DESY5", 4.2) : String × ℚ) ∈ desiPreferences := by
  simp only [desiPreferences, List.mem_cons]; right; right; right; left; trivial

/-- Three of the four combinations reach 3σ. -/
theorem three_reach : (desiPreferences.filter (fun c => decide (3 ≤ c.2))).length = 3 := by
  norm_num [desiPreferences, List.filter_cons]

def cP4a : Claim where
  id := "Physics.p4-falsifier"
  text := "Registered P4a, P21's own falsifier: no DESI DR2 combination prefers evolving dark energy at 5σ \
    (3.1, 2.8, 3.8, 4.2)."
  statement := ∀ [Published], ∀ c ∈ desiObs, c.2 < 5

instance : Witness cP4a := .of fun {h} => by rw [h.desi]; exact below_five

def cP4b : Claim where
  id := "Physics.p4-evidence"
  text := "Registered P4b, the conventional line of evidence: no DESI DR2 combination prefers evolving dark energy \
    at 3σ."
  statement := ∀ [Published], ∀ c ∈ desiObs, c.2 < 3
  denial := ∀ [Published], ¬ ∀ c ∈ desiObs, c.2 < 3

instance : Refutation cP4b := .ofDenial fun {h} => by
  rw [h.desi]; exact fun hall => absurd (hall _ desy5_mem) (by norm_num)

/-! ## What holds -/

def cSky : Claim where
  id := "Physics.sky"
  text := "What holds: the budget's matter share 7/22 agrees with ACT and Planck's CMB alone (0.9σ) and misses once \
    DESI's BAO is added (4.3σ, 5.1σ); 7/11 misses every dataset (7σ and more); with the physical densities' own \
    errors 3/11 and 1/22 each miss P-ACT-LB by more than 5.5σ; w = -1 survives P21's 5σ falsifier but not the 3σ \
    line in three of four combinations."
  statement := ∀ [Published], dist (7 / 22) (lookup skyObs "pact-omega-m") < 0.9 ∧
    4.2 < dist (7 / 22) (lookup skyObs "desi-dr2-cmb-omega-m") ∧ 5 < dist (7 / 22) (lookup skyObs "pact-lb2-omega-m") ∧
    7 < dist (7 / 11) (lookup skyObs "pact-omega-lambda") ∧
    16 < dist (7 / 11) (lookup skyObs "desi-dr2-cmb-omega-lambda") ∧
    ¬ within 5.5 (3 / 11) (lookup skyObs "pact-lb-omega-c-h2") (lookup skyObs "pact-lb-h0") ∧
    ¬ within 5.5 (1 / 22) (lookup skyObs "pact-lb-omega-b-h2") (lookup skyObs "pact-lb-h0") ∧
    (desiObs.filter (fun c => decide (3 ≤ c.2))).length = 3

instance : Witness cSky := .of fun {h} => by
  rw [l_pactM, l_desiM, l_lb2M, l_pactL, l_desiL, l_ch2, l_bh2, l_h0, h.desi]
  exact ⟨m_pact, m_desi, m_lb2, lambda_pact, lambda_desi, dm_beyond, b_beyond, three_reach⟩

/-- The chapter's claims. -/
def claims : List Claim := [cRadial, cPion, cP1Pact, cP1Desi, cP1LB2, cP2Pact, cP2Desi, cP3DM, cP3B, cP3Robust, cP4a,
  cP4b, cSky]

end TTLib.Books.Physics.SkyJudge
