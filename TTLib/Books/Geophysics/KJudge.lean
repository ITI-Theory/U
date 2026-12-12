/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Exp
import TTLib.Core.Claims
import TTLib.Books.Geophysics.Aftershocks
import TTLib.Books.Geophysics.Branching

/-!
# Geophysics: nucleation and aftershocks, judged (ISS-176, chapter K)

Registered before any of it was computed (ISSUES.md, ISS-176, commit af07e746).

**The theory, proved here.** Dieterich's (1994) rate-and-state seismicity rate after a stress step `dτ`,
`R(t) = r / (1 - (1 - e^(-dτ/Aσ)) e^(-t/tₐ))`, against Kramers' escape rate over a barrier lowered by `dτ`,
`r e^(dτ/D)` (the programme's `kramers-escape-time`):

* **K0a** (`cJump`): the two jumps at `t = 0` agree, and agree exactly when the noise `D` is `Aσ`.
* **K0b** (`cRecovery`): Kramers with the barrier held low is a constant rate; Dieterich's falls. The decay of an
  aftershock sequence is not Kramers' escape but the barrier's recovery (rate-and-state's state variable).
* **K0c** (`cOmori`): Dieterich's rate obeys `R(t) ≤ r (1 + tₐ/t)`: Omori's law with `p = 1`, as a bound.

**The data, decided here** from the record `Aftershocks` (written by books/T-Theory/geophysics/k_aftershocks.py):
**K1** (`cK1`), the stacked Omori-Utsu `p` has a 95% interval containing 1; **K2** (`cK2`), the temporal ETAS
branching ratio is finite, below 1, and within 0.15 of the clustered fraction chapter G found
(`Branching.clusteredEvents / Branching.events`). K1 is refuted (p 0.85, its interval 0.69 to 0.99) and K2 is refuted
(the ETAS p, 0.87, is below 1, so its branching ratio is infinite); what holds (`cSlow`): the Swiss sequences decay
more slowly than 1/t.
-/

namespace TTLib.Books.Geophysics.KJudge

open Real TTLib

/-- Dieterich's (1994) seismicity rate at time `t` after a stress step `dτ`: background `r`, `Aσ` the direct effect
    times the normal stress, `tₐ` the aftershock duration. -/
noncomputable def dieterich (r dτ aσ ta t : ℝ) : ℝ := r / (1 - (1 - exp (-(dτ / aσ))) * exp (-(t / ta)))

/-- Kramers' escape rate over a barrier lowered by `dτ`, with noise `D`: the background rate times `e^(dτ/D)`. -/
noncomputable def kramers (r dτ D : ℝ) : ℝ := r * exp (dτ / D)

/-- K0a: at `t = 0` Dieterich's rate is Kramers' with `D = Aσ`. -/
theorem jump (r dτ aσ ta : ℝ) : dieterich r dτ aσ ta 0 = kramers r dτ aσ := by
  simp only [dieterich, kramers, zero_div, neg_zero, exp_zero, mul_one, sub_sub_cancel, exp_neg, div_inv_eq_mul]

/-- K0a: and only then: the jumps agree exactly when the noise is `Aσ`. -/
theorem jump_iff {r dτ D aσ : ℝ} (ta : ℝ) (hr : r ≠ 0) (hdτ : dτ ≠ 0) (hD : D ≠ 0) (haσ : aσ ≠ 0) :
    kramers r dτ D = dieterich r dτ aσ ta 0 ↔ D = aσ := by
  rw [jump]
  constructor
  · intro h
    have h1 : exp (dτ / D) = exp (dτ / aσ) := mul_left_cancel₀ hr h
    have h2 : dτ / D = dτ / aσ := exp_injective h1
    rw [div_eq_div_iff hD haσ] at h2
    exact mul_left_cancel₀ hdτ h2.symm
  · rintro rfl; rfl

/-- K0b: Dieterich's rate falls after the step (for a positive step), where Kramers' with the barrier held low is
    the same at every time. -/
theorem recovery {r dτ aσ ta t : ℝ} (hr : 0 < r) (hdτ : 0 < dτ) (haσ : 0 < aσ) (hta : 0 < ta) (ht : 0 < t) :
    dieterich r dτ aσ ta t < dieterich r dτ aσ ta 0 := by
  have hc0 : 0 < exp (-(dτ / aσ)) := exp_pos _
  have hc1 : exp (-(dτ / aσ)) < 1 := by
    rw [exp_lt_one_iff]; exact neg_lt_zero.mpr (div_pos hdτ haσ)
  have he1 : exp (-(t / ta)) < 1 := by
    rw [exp_lt_one_iff]; exact neg_lt_zero.mpr (div_pos ht hta)
  have hden0 : 1 - (1 - exp (-(dτ / aσ))) * exp (-((0 : ℝ) / ta)) = exp (-(dτ / aσ)) := by
    simp
  have hlt : exp (-(dτ / aσ)) < 1 - (1 - exp (-(dτ / aσ))) * exp (-(t / ta)) := by
    nlinarith [exp_pos (-(t / ta))]
  unfold dieterich
  rw [hden0]
  exact div_lt_div_of_pos_left hr hc0 hlt

/-- K0c: Omori's law with `p = 1` as a bound: `R(t) ≤ r (1 + tₐ / t)` for `t > 0` (and a step `dτ ≥ 0`). -/
theorem omori_bound {r dτ aσ ta t : ℝ} (hr : 0 ≤ r) (hdτ : 0 ≤ dτ) (haσ : 0 < aσ) (hta : 0 < ta) (ht : 0 < t) :
    dieterich r dτ aσ ta t ≤ r * (1 + ta / t) := by
  set x := t / ta with hx
  have hx0 : 0 < x := div_pos ht hta
  have hc0 : 0 ≤ exp (-(dτ / aσ)) := (exp_pos _).le
  have hc1 : exp (-(dτ / aσ)) ≤ 1 := by
    rw [exp_le_one_iff]; exact neg_nonpos.mpr (div_nonneg hdτ haσ.le)
  have he0 : 0 < exp (-x) := exp_pos _
  -- e^(-x) ≤ 1 / (1 + x), from 1 + x ≤ e^x
  have hex : exp (-x) * (1 + x) ≤ 1 := by
    have h := add_one_le_exp x
    have : exp (-x) * exp x = 1 := by rw [← exp_add]; simp
    nlinarith [exp_pos x]
  -- the denominator is at least x / (1 + x) > 0
  have hden : x / (1 + x) ≤ 1 - (1 - exp (-(dτ / aσ))) * exp (-x) := by
    rw [div_le_iff₀ (by linarith)]
    nlinarith
  have hpos : 0 < x / (1 + x) := div_pos hx0 (by linarith)
  unfold dieterich
  rw [← hx]
  calc r / (1 - (1 - exp (-(dτ / aσ))) * exp (-x)) ≤ r / (x / (1 + x)) :=
        div_le_div_of_nonneg_left hr hpos hden
    _ = r * (1 + ta / t) := by
        rw [hx]; field_simp; ring

/-! ## The claims: the theory -/

def cJump : Claim where
  id := "Geophysics.k-jump"
  text := "Registered K0a: at the moment of a stress step, Dieterich's rate-and-state seismicity rate and Kramers' \
    escape rate over the lowered barrier jump by the same factor, e^(dτ/Aσ), and agree exactly when Kramers' noise is \
    Aσ."
  statement := (∀ r dτ aσ ta : ℝ, dieterich r dτ aσ ta 0 = kramers r dτ aσ) ∧
    ∀ r dτ D aσ ta : ℝ, r ≠ 0 → dτ ≠ 0 → D ≠ 0 → aσ ≠ 0 → (kramers r dτ D = dieterich r dτ aσ ta 0 ↔ D = aσ)

instance : Witness cJump := .of ⟨jump, fun _ _ _ _ ta hr hdτ hD haσ => jump_iff ta hr hdτ hD haσ⟩

def cRecovery : Claim where
  id := "Geophysics.k-recovery"
  text := "Registered K0b: Kramers' rate with the barrier held low is constant, while Dieterich's falls after a \
    positive step: an aftershock sequence's decay is the barrier's recovery, not Kramers' escape."
  statement := ∀ r dτ aσ ta t : ℝ, 0 < r → 0 < dτ → 0 < aσ → 0 < ta → 0 < t →
    dieterich r dτ aσ ta t < dieterich r dτ aσ ta 0

instance : Witness cRecovery := .of fun _ _ _ _ _ hr hdτ haσ hta ht => recovery hr hdτ haσ hta ht

def cOmori : Claim where
  id := "Geophysics.k-omori"
  text := "Registered K0c: Dieterich's rate obeys R(t) ≤ r (1 + tₐ/t) for t > 0: Omori's law with p = 1, as a bound."
  statement := ∀ r dτ aσ ta t : ℝ, 0 ≤ r → 0 ≤ dτ → 0 < aσ → 0 < ta → 0 < t →
    dieterich r dτ aσ ta t ≤ r * (1 + ta / t)

instance : Witness cOmori := .of fun _ _ _ _ _ hr hdτ haσ hta ht => omori_bound hr hdτ haσ hta ht

/-! ## The record and the verdicts -/

opaque pLoObs : ℚ
opaque pHiObs : ℚ
opaque etasPObs : ℚ
opaque nEtasObs : ℚ

/-- Chapter K's record, as written by the script (seed fixed; it reproduces). -/
class Recorded : Prop where
  pLo : pLoObs = Aftershocks.pLo
  pHi : pHiObs = Aftershocks.pHi
  etasP : etasPObs = Aftershocks.etasP
  nEtas : nEtasObs = Aftershocks.nEtas

/-- The record adds up: 31 mainshocks, 218 aftershocks stacked. -/
theorem stacked : Aftershocks.mainshocks.length = 31 ∧ (Aftershocks.mainshocks.map (·.aftershocks)).sum = 218 := by
  decide

/-- Chapter G's clustered fraction of the whole catalogue (Zaliapin and Ben-Zion). -/
def clusteredFraction : ℚ := (Branching.clusteredEvents : ℚ) / Branching.events

def cK1 : Claim where
  id := "Geophysics.k-omori-p"
  text := "Registered K1: the Swiss aftershock sequences stacked (31 mainshocks of ML 3.5 or more, 2010-2024, 218 \
    aftershocks) give an Omori-Utsu p whose 95% bootstrap interval contains 1, rate-and-state's p."
  statement := ∀ [Recorded], pLoObs ≤ 1 ∧ 1 ≤ pHiObs
  denial := ∀ [Recorded], ¬ (pLoObs ≤ 1 ∧ 1 ≤ pHiObs)

instance : Refutation cK1 := .ofDenial fun {h} => by
  rw [h.pLo, h.pHi]; norm_num [Aftershocks.pLo, Aftershocks.pHi]

def cK2 : Claim where
  id := "Geophysics.k-etas-n"
  text := "Registered K2: a temporal ETAS model of the Swiss catalogue at M 1.6 or more has a finite branching ratio \
    (its p above 1), below 1, and within 0.15 of chapter G's clustered fraction."
  statement := ∀ [Recorded], 1 < etasPObs ∧ nEtasObs < 1 ∧ |nEtasObs - clusteredFraction| ≤ 15 / 100
  denial := ∀ [Recorded], ¬ (1 < etasPObs ∧ nEtasObs < 1 ∧ |nEtasObs - clusteredFraction| ≤ 15 / 100)

instance : Refutation cK2 := .ofDenial fun {h} => by
  rw [h.etasP]; norm_num [Aftershocks.etasP]

def cSlow : Claim where
  id := "Geophysics.k-slow"
  text := "What holds: the Swiss sequences decay more slowly than 1/t. The stacked Omori-Utsu p's whole 95% interval \
    lies below 1 (0.69 to 0.99), and the ETAS fit's p is below 1 too (0.87): slower than rate-and-state's bound."
  statement := ∀ [Recorded], pHiObs < 1 ∧ etasPObs < 1

instance : Witness cSlow := .of fun {h} => by
  rw [h.pHi, h.etasP]; norm_num [Aftershocks.pHi, Aftershocks.etasP]

/-- The chapter's claims. -/
def claims : List Claim := [cJump, cRecovery, cOmori, cK1, cK2, cSlow]

end TTLib.Books.Geophysics.KJudge
