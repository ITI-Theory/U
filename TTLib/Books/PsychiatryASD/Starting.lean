/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Exp
import TTLib.Core.Claims

/-!
# The chemistry of starting: heat against tilt (Psychiatry and ASD)

The book's model (P13, `LimbicHopfield`) reads ADHD as a hotter field, `T ≈ 1.8 T₀`: a hot system leaves any state
easily. Starting an action is leaving a resting well, so heat alone predicts that starting gets easier. The author,
15 Dec: "people dont suddenly jump out of their chairs and do stuff ... it needs a chemical chain of reactions". The
repair is a second ingredient. Escapes from the well run at Arrhenius–Kramers rates `exp (-(barrier) / T)` (a common
prefactor dropped): one toward the chosen action, its barrier `B` lowered by a tilt `D` (dopamine's gain on the
chosen action, which methylphenidate raises), and one toward anything else, its barrier `E`.

* `goalRate_mono_tilt`: the tilt speeds the start of the chosen action.
* `goalRate_mono_heat`: heat speeds it too: heat alone predicts a shorter wait to start, not a longer one.
* `share_mono_tilt`: the tilt raises the chosen action's share of the escapes; heat does not direct.
* `share_falls_with_heat`: where the chosen action is the easier escape, heat lowers its share: a hotter system
  starts sooner but wanders more.

So a long, variable wait to start (the slow tail of the reaction times) is the mark of a missing tilt, not of heat.
-/

namespace TTLib.Books.PsychiatryASD.Starting

open TTLib Real

/-- The escape rate toward the chosen action: barrier `B` lowered by the tilt `D`, at temperature `T`. -/
noncomputable def goalRate (B D T : ℝ) : ℝ := exp (-(B - D) / T)

/-- The escape rate toward anything else: barrier `E`. -/
noncomputable def otherRate (E T : ℝ) : ℝ := exp (-E / T)

/-- The chosen action's share of the escapes. -/
noncomputable def share (B D E T : ℝ) : ℝ := goalRate B D T / (goalRate B D T + otherRate E T)

theorem goalRate_mono_tilt {B D D' T : ℝ} (hT : 0 < T) (h : D < D') : goalRate B D T < goalRate B D' T := by
  unfold goalRate
  apply exp_lt_exp.mpr
  rw [div_lt_div_iff_of_pos_right hT]
  linarith

theorem goalRate_mono_heat {B D T T' : ℝ} (hb : 0 < B - D) (hT : 0 < T) (h : T < T') :
    goalRate B D T < goalRate B D T' := by
  unfold goalRate
  apply exp_lt_exp.mpr
  have hT' : 0 < T' := lt_trans hT h
  rw [neg_div, neg_div, neg_lt_neg_iff]
  exact div_lt_div_of_pos_left hb hT h

/-- The share as one over one plus the ratio of rates. -/
theorem share_eq (B D E T : ℝ) : share B D E T = 1 / (1 + exp ((B - D - E) / T)) := by
  unfold share goalRate otherRate
  have hg : 0 < exp (-(B - D) / T) := exp_pos _
  rw [div_eq_div_iff (by positivity) (by positivity), one_mul, mul_add, mul_one, ← exp_add]
  congr 2
  ring

theorem share_mono_tilt {B D D' E T : ℝ} (hT : 0 < T) (h : D < D') : share B D E T < share B D' E T := by
  rw [share_eq, share_eq]
  apply one_div_lt_one_div_of_lt (by positivity)
  apply (add_lt_add_iff_left 1).mpr
  apply exp_lt_exp.mpr
  rw [div_lt_div_iff_of_pos_right hT]
  linarith

theorem share_falls_with_heat {B D E T T' : ℝ} (heasy : B - D < E) (hT : 0 < T) (h : T < T') :
    share B D E T' < share B D E T := by
  rw [share_eq, share_eq]
  apply one_div_lt_one_div_of_lt (by positivity)
  apply (add_lt_add_iff_left 1).mpr
  apply exp_lt_exp.mpr
  have hneg : B - D - E < 0 := by linarith
  have hneg' : 0 < -(B - D - E) := by linarith
  have := div_lt_div_of_pos_left hneg' hT h
  rw [neg_div, neg_div] at this
  linarith

def cHeatStarts : Claim where
  id := "PsychiatryASD.heat-speeds-starting"
  text := "In the escape model, heat speeds the start of the chosen action (and of everything else): heat alone \
    predicts a shorter wait to start, not a longer one."
  statement := ∀ B D T T' : ℝ, 0 < B - D → 0 < T → T < T' → goalRate B D T < goalRate B D T'

instance : Witness cHeatStarts := .of fun _ _ _ _ hb hT h => goalRate_mono_heat hb hT h

def cTilt : Claim where
  id := "PsychiatryASD.tilt-directs"
  text := "A tilt toward the chosen action (dopamine's gain) speeds its start and raises its share of the escapes; \
    where it is the easier escape, heat lowers that share: a hot system starts sooner but wanders more."
  statement := (∀ B D D' T : ℝ, 0 < T → D < D' → goalRate B D T < goalRate B D' T) ∧
    (∀ B D D' E T : ℝ, 0 < T → D < D' → share B D E T < share B D' E T) ∧
    (∀ B D E T T' : ℝ, B - D < E → 0 < T → T < T' → share B D E T' < share B D E T)

instance : Witness cTilt := .of ⟨fun _ _ _ _ hT h => goalRate_mono_tilt hT h,
  fun _ _ _ _ _ hT h => share_mono_tilt hT h, fun _ _ _ _ _ he hT h => share_falls_with_heat he hT h⟩

end TTLib.Books.PsychiatryASD.Starting
