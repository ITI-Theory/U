/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.EightMechanisms
import TTLib.Theories.CertifiedSoftmax
import Mathlib.Analysis.SpecialFunctions.Artanh
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Analysis.Calculus.MeanValue

/-!
# The limbic gain makes the valleys (the Neuroscience volume; the author's repair (c), 14 Dec)

The eight-mechanism model as stated has no basins (`EightMechanisms`). The repair the author chose is the continuous
Hopfield network: each mechanism passes through a saturating activation before it couples,
`e ↦ e + dt (-e + W8 tanh(g e))`, with the programme's step `dt = 1/20` and the gain `g` as the limbic dial. Then:

* `one_valley`: for `g < 2/5` every state flows to rest, at least geometrically (each row of `W8` sums to at most
  `5/2` in absolute value, and `|tanh x| ≤ |x|`): one valley;
* `four_valleys`: at `g = 1` four disjoint boxes (radius `1/2` around the fixed points the patterns of fear,
  nostalgia, awe and entrainment run to) are each mapped into themselves by a certified step, with `tanh` enclosed
  through the certified exponential: every state in one stays in it forever. Four valleys.

Which pattern runs to which valley, and the counts at other gains (2 at `g = 1/2`, 3 at `4/5`, 4 at `1` and `3/2`, 3
at `2`), are computed numerically, not proved here.
-/

namespace TTLib.Theories.LimbicGain

open Finset TTLib EightMechanisms CertifiedSoftmax

/-! ## Three facts about `tanh` -/

theorem tanh_mono {x y : ℝ} (h : x ≤ y) : Real.tanh x ≤ Real.tanh y := by
  by_contra hc
  have := Real.artanh_lt_artanh (Real.neg_one_lt_tanh y) (Real.tanh_lt_one x) (not_le.mp hc)
  rw [Real.artanh_tanh, Real.artanh_tanh] at this
  linarith

theorem tanh_exp (y : ℝ) : Real.tanh y = 1 - 2 / (Real.exp (2 * y) + 1) := by
  rw [Real.tanh_eq, show 2 * y = y + y by ring, Real.exp_add, Real.exp_neg]
  have hp := Real.exp_pos y
  field_simp
  ring

theorem sinh_le_mul_cosh {x : ℝ} (hx : 0 ≤ x) : Real.sinh x ≤ x * Real.cosh x := by
  let f : ℝ → ℝ := fun t => t * Real.cosh t - Real.sinh t
  have hd : ∀ t, HasDerivAt f (t * Real.sinh t) t := by
    intro t
    have h := ((hasDerivAt_id t).mul (Real.hasDerivAt_cosh t)).sub (Real.hasDerivAt_sinh t)
    have e : 1 * Real.cosh t + id t * Real.sinh t - Real.cosh t = t * Real.sinh t := by
      simp only [id_eq]
      ring
    rw [e] at h
    exact h
  have hm : MonotoneOn f (Set.Ici 0) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ici 0)
    · exact fun t _ => (hd t).continuousAt.continuousWithinAt
    · exact fun t _ => (hd t).differentiableAt.differentiableWithinAt
    · intro t ht
      rw [interior_Ici] at ht
      rw [(hd t).deriv]
      exact mul_nonneg (le_of_lt ht) (Real.sinh_nonneg_iff.mpr (le_of_lt ht))
  have := hm (Set.mem_Ici.mpr le_rfl) hx hx
  simp only [f, zero_mul, Real.sinh_zero, sub_zero] at this
  linarith

theorem abs_tanh_le (x : ℝ) : |Real.tanh x| ≤ |x| := by
  have key : ∀ y : ℝ, 0 ≤ y → 0 ≤ Real.tanh y ∧ Real.tanh y ≤ y := by
    intro y hy
    have hc := Real.cosh_pos y
    rw [Real.tanh_eq_sinh_div_cosh]
    exact ⟨div_nonneg (Real.sinh_nonneg_iff.mpr hy) hc.le, (div_le_iff₀ hc).mpr (sinh_le_mul_cosh hy)⟩
  rcases le_total 0 x with hx | hx
  · have := key x hx
    rw [abs_of_nonneg this.1, abs_of_nonneg hx]
    exact this.2
  · have := key (-x) (by linarith)
    rw [Real.tanh_neg] at this
    rw [abs_of_nonpos (by linarith), abs_of_nonpos hx]
    linarith

/-! ## The repaired model -/

/-- One step of the continuous network: `e ↦ e + dt (-e + W8 tanh(g e))`. -/
noncomputable def tstep (g dt : ℝ) (e : Fin 8 → ℝ) : Fin 8 → ℝ :=
  fun i => e i + dt * (-e i + ∑ j, (W i j : ℝ) * Real.tanh (g * e j))

/-- Each row of `W8` sums to at most `5/2` in absolute value. -/
theorem rowsum : ∀ i, ∑ j, |W i j| ≤ 5 / 2 := by decide +kernel

theorem contract {g dt M : ℝ} (hg : 0 ≤ g) (hdt0 : 0 ≤ dt) (hdt1 : dt ≤ 1) {e : Fin 8 → ℝ}
    (he : ∀ i, |e i| ≤ M) (i : Fin 8) : |tstep g dt e i| ≤ (1 - dt * (1 - 5 / 2 * g)) * M := by
  have hM : 0 ≤ M := (abs_nonneg _).trans (he i)
  have hrow : ∑ j, |(W i j : ℝ)| ≤ 5 / 2 := by
    have := rowsum i
    have h' : ((∑ j, |W i j| : ℚ) : ℝ) ≤ ((5 / 2 : ℚ) : ℝ) := by exact_mod_cast this
    rw [EightMechanisms.cast_sum] at h'
    push_cast at h'
    exact h'
  have hs : |∑ j, (W i j : ℝ) * Real.tanh (g * e j)| ≤ 5 / 2 * g * M := by
    refine (abs_sum_le_sum_abs _ _).trans ?_
    have : ∀ j ∈ univ, |(W i j : ℝ) * Real.tanh (g * e j)| ≤ |(W i j : ℝ)| * (g * M) := by
      intro j _
      rw [abs_mul]
      refine mul_le_mul_of_nonneg_left ?_ (abs_nonneg _)
      refine (abs_tanh_le _).trans ?_
      rw [abs_mul, abs_of_nonneg hg]
      exact mul_le_mul_of_nonneg_left (he j) hg
    refine (sum_le_sum this).trans ?_
    rw [← sum_mul]
    nlinarith [mul_nonneg hg hM]
  have hx : tstep g dt e i = (1 - dt) * e i + dt * ∑ j, (W i j : ℝ) * Real.tanh (g * e j) := by
    unfold tstep; ring
  rw [hx]
  refine (abs_add_le _ _).trans ?_
  rw [abs_mul, abs_mul, abs_of_nonneg (by linarith : (0 : ℝ) ≤ 1 - dt), abs_of_nonneg hdt0]
  have h1 := mul_le_mul_of_nonneg_left (he i) (by linarith : (0 : ℝ) ≤ 1 - dt)
  have h2 := mul_le_mul_of_nonneg_left hs hdt0
  nlinarith

/-- Below the gain `2/5` every state flows to rest, at least geometrically: one valley. -/
theorem one_valley {g dt M : ℝ} (hg : 0 ≤ g) (hdt0 : 0 ≤ dt) (hdt1 : dt ≤ 1) :
    ∀ (n : ℕ) {e : Fin 8 → ℝ}, (∀ i, |e i| ≤ M) →
      ∀ i, |(tstep g dt)^[n] e i| ≤ (1 - dt * (1 - 5 / 2 * g)) ^ n * M := by
  intro n
  induction n with
  | zero => intro e he i; simpa using he i
  | succ n ih =>
    intro e he i
    rw [Function.iterate_succ_apply', pow_succ]
    have := contract (M := (1 - dt * (1 - 5 / 2 * g)) ^ n * M) hg hdt0 hdt1 (ih he) i
    calc |tstep g dt ((tstep g dt)^[n] e) i|
        ≤ (1 - dt * (1 - 5 / 2 * g)) * ((1 - dt * (1 - 5 / 2 * g)) ^ n * M) := this
      _ = (1 - dt * (1 - 5 / 2 * g)) ^ n * (1 - dt * (1 - 5 / 2 * g)) * M := by ring

/-! ## Four valleys at gain 1 -/

/-- A rational lower bound for `tanh a`. -/
def thLo (a : ℚ) : ℚ := down (1 - 2 / (expLo (2 * a) + 1))

/-- A rational upper bound for `tanh a`, certified for `|2a| ≤ 16`. -/
def thHi (a : ℚ) : ℚ := up (1 - 2 / (expHi (2 * a) + 1))

theorem thLo_le (a : ℚ) : ((thLo a : ℚ) : ℝ) ≤ Real.tanh a := by
  refine (cast_down_le _).trans ?_
  rw [tanh_exp]
  have hL := expLo_le (2 * a)
  have h0 : (0 : ℝ) ≤ (expLo (2 * a) : ℝ) := by exact_mod_cast expLo_nonneg _
  push_cast at hL ⊢
  have : 2 / (Real.exp (2 * a) + 1) ≤ 2 / ((expLo (2 * a) : ℝ) + 1) :=
    div_le_div_of_nonneg_left (by norm_num) (by linarith) (by linarith)
  linarith

theorem le_thHi {a : ℚ} (ha : |2 * a| ≤ 16) : Real.tanh a ≤ ((thHi a : ℚ) : ℝ) := by
  refine le_trans ?_ (cast_le_up _)
  rw [tanh_exp]
  have hH := le_expHi ha
  have hp := Real.exp_pos (((2 * a : ℚ) : ℝ))
  push_cast at hH hp ⊢
  have : 2 / ((expHi (2 * a) : ℝ) + 1) ≤ 2 / (Real.exp (2 * a) + 1) :=
    div_le_div_of_nonneg_left (by norm_num) (by linarith) (by linarith)
  linarith

/-- One certified step on boxes, at gain 1 and `dt = 1/20`. -/
def tBox (b : Box 8) : Box 8 where
  lo i := down (19 / 20 * b.lo i + 1 / 20 * ∑ j, mulLo (W i j) (thLo (b.lo j)) (thHi (b.hi j)))
  hi i := up (19 / 20 * b.hi i + 1 / 20 * ∑ j, mulHi (W i j) (thLo (b.lo j)) (thHi (b.hi j)))

theorem tBox_mem {b : Box 8} (hb : ∀ j, |2 * b.hi j| ≤ 16) {e : Fin 8 → ℝ} (he : b.Holds e) :
    (tBox b).Holds (tstep 1 (1 / 20) e) := by
  intro i
  have ht : ∀ j, ((thLo (b.lo j) : ℚ) : ℝ) ≤ Real.tanh (e j) ∧ Real.tanh (e j) ≤ ((thHi (b.hi j) : ℚ) : ℝ) :=
    fun j => ⟨(thLo_le _).trans (tanh_mono (he j).1), (tanh_mono (he j).2).trans (le_thHi (hb j))⟩
  have hd := dot_mem (fun j => W i j) (fun j => thLo (b.lo j)) (fun j => thHi (b.hi j))
    (fun j => Real.tanh (e j)) (fun j => (ht j).1) (fun j => (ht j).2)
  have hx : tstep 1 (1 / 20) e i = 19 / 20 * e i + 1 / 20 * ∑ j, (W i j : ℝ) * Real.tanh (e j) := by
    unfold tstep; simp only [one_mul]; ring
  rw [hx]
  have hi1 := (he i).1
  have hi2 := (he i).2
  have hd1 := hd.1
  have hd2 := hd.2
  rw [CertifiedSoftmax.cast_sum] at hd1 hd2
  constructor
  · refine (cast_down_le _).trans ?_
    push_cast
    linarith
  · refine le_trans ?_ (cast_le_up _)
    push_cast
    linarith

/-- A box mapped into itself by the certified step. -/
def TInvariant (b : Box 8) : Prop :=
  (∀ j, |2 * b.hi j| ≤ 16) ∧ ∀ i, b.lo i ≤ (tBox b).lo i ∧ (tBox b).hi i ≤ b.hi i

instance (b : Box 8) : Decidable (TInvariant b) := by unfold TInvariant; infer_instance

theorem stays {b : Box 8} (hb : TInvariant b) :
    ∀ (n : ℕ) {e : Fin 8 → ℝ}, b.Holds e → b.Holds ((tstep 1 (1 / 20))^[n] e)
  | 0, _, he => he
  | n + 1, e, he => by
    rw [Function.iterate_succ_apply]
    refine stays hb n ?_
    intro i
    have h := tBox_mem hb.1 he i
    have lo : ((b.lo i : ℚ) : ℝ) ≤ ((tBox b).lo i : ℝ) := by exact_mod_cast (hb.2 i).1
    have hi : (((tBox b).hi i : ℚ) : ℝ) ≤ (b.hi i : ℝ) := by exact_mod_cast (hb.2 i).2
    exact ⟨lo.trans h.1, h.2.trans hi⟩

/-- The box of radius `1/2` about a centre. -/
def ball (c : Fin 8 → ℚ) : Box 8 := ⟨fun i => c i - 1 / 2, fun i => c i + 1 / 2⟩

/-- The fixed points the four patterns run to at gain 1 (computed numerically, to two decimals). -/
def centres : Fin 4 → Fin 8 → ℚ :=
  ![![9/4, 8/5, 107/50, 121/50, -201/100, -17/10, -91/50, -223/100],
    ![223/100, 8/5, 38/25, 239/100, 133/100, 163/100, -91/50, -223/100],
    ![-9/4, -8/5, -107/50, -121/50, 201/100, 17/10, 91/50, 223/100],
    ![7/5, 8/5, 211/100, 119/50, -201/100, -17/10, 87/50, 27/20]]

/-- Two boxes are apart: in some coordinate one lies wholly below the other. -/
def Apart (a b : Box 8) : Prop := ∃ i, a.hi i < b.lo i ∨ b.hi i < a.lo i

instance (a b : Box 8) : Decidable (Apart a b) := by unfold Apart; infer_instance

theorem invariant_all : ∀ k, TInvariant (ball (centres k)) := by decide +kernel

theorem apart_all : ∀ k l, k ≠ l → Apart (ball (centres k)) (ball (centres l)) := by decide +kernel

/-- At gain 1 the repaired model has (at least) four valleys: four disjoint boxes, each holding every state that
starts in it for ever. -/
theorem four_valleys : ∀ k : Fin 4, ∀ (n : ℕ) {e : Fin 8 → ℝ}, (ball (centres k)).Holds e →
    (ball (centres k)).Holds ((tstep 1 (1 / 20))^[n] e) :=
  fun k => stays (invariant_all k)

def cOneValley : Claim where
  id := "LimbicGain.one-valley"
  text := "In the repaired eight-mechanism model (e + dt(-e + W8 tanh(g e))), below gain 2/5 every state flows to rest \
    at least geometrically: one valley."
  statement := ∀ g dt M : ℝ, 0 ≤ g → 0 ≤ dt → dt ≤ 1 → ∀ (n : ℕ) (e : Fin 8 → ℝ), (∀ i, |e i| ≤ M) →
    ∀ i, |(tstep g dt)^[n] e i| ≤ (1 - dt * (1 - 5 / 2 * g)) ^ n * M

instance : Witness cOneValley := .of fun _ _ _ hg h0 h1 n _ he => one_valley hg h0 h1 n he

def cFourValleys : Claim where
  id := "LimbicGain.four-valleys"
  text := "At gain 1 (dt = 1/20) the repaired model has four disjoint trapping boxes, one about each fixed point the \
    patterns of fear, nostalgia, awe and entrainment run to: four valleys, certified by the kernel."
  statement := (∀ k l : Fin 4, k ≠ l → Apart (ball (centres k)) (ball (centres l))) ∧
    ∀ k : Fin 4, ∀ (n : ℕ) (e : Fin 8 → ℝ), (ball (centres k)).Holds e →
      (ball (centres k)).Holds ((tstep 1 (1 / 20))^[n] e)

instance : Witness cFourValleys := .of ⟨apart_all, fun k n _ he => four_valleys k n he⟩

def claims : List Claim := [cOneValley, cFourValleys]

end TTLib.Theories.LimbicGain
