/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic
import TTLib.Concepts.Scale
import TTLib.Core.Claims

/-!
# Formal Mathematics: positions against transitions (ISS-176)

The dial has twenty-one levels (positions) and twenty steps (transitions) (`TTLib.card_levels`, `card_steps`).
`ZoomStep n m` carries a factor documented as `k(m)/k(n)`, a ratio of wavenumbers, for any pair of levels, but
nothing makes the factors of different zooms agree. This module asks what agreement would mean and proves the
answer. A family of zoom factors `f n m` *composes* when going `n → m → p` is going `n → p`
(`f n p = f n m * f m p`, a multiplicative cocycle). Proved, for positive factors:

* composing factors are exactly the ratios `k m / k n` of one wavenumber per level (`cocycle_iff_ratios`);
* they are fixed by their twenty step values, and every choice of step values occurs (`steps_determine`,
  `steps_free`): the transitions carry twenty free numbers;
* two wavenumber profiles give the same factors exactly when one is a constant multiple of the other
  (`ratios_eq_iff`): the positions carry one number more, an overall scale no zoom can see;
* composing factors form a groupoid: `f n n = 1` and `f n m * f m n = 1` (`groupoid`).
-/

namespace TTLib.Books.FormalMathematics.Positions

open TTLib

/-- Zoom factors compose: `n → m → p` is `n → p`. -/
def Cocycle (f : Level → Level → ℝ) : Prop := ∀ n m p, f n p = f n m * f m p

/-- Every zoom factor is positive. -/
def Positive (f : Level → Level → ℝ) : Prop := ∀ n m, 0 < f n m

/-- The factors a wavenumber profile gives: `k m / k n`. -/
noncomputable def ratios (k : Level → ℝ) : Level → Level → ℝ := fun n m => k m / k n

theorem ratios_cocycle {k : Level → ℝ} (hk : ∀ n, 0 < k n) : Cocycle (ratios k) := by
  intro n m p
  simp only [ratios]
  rw [div_mul_div_comm, mul_comm (k m) (k p), mul_div_mul_right _ _ (hk m).ne']

theorem ratios_positive {k : Level → ℝ} (hk : ∀ n, 0 < k n) : Positive (ratios k) :=
  fun n m => div_pos (hk m) (hk n)

theorem groupoid {f : Level → Level → ℝ} (hf : Cocycle f) (hp : Positive f) (n m : Level) :
    f n n = 1 ∧ f n m * f m n = 1 := by
  have hnn : f n n = 1 := by
    have h := hf n n n
    exact (mul_left_cancel₀ (hp n n).ne' (by rw [mul_one]; exact h)).symm
  exact ⟨hnn, by rw [← hf n m n, hnn]⟩

/-- A composing family is the ratios of its own factors from level 0. -/
theorem cocycle_eq_ratios {f : Level → Level → ℝ} (hf : Cocycle f) (hp : Positive f) : f = ratios (f 0) := by
  funext n m
  simp only [ratios]
  rw [hf 0 n m, mul_div_cancel_left₀ _ (hp 0 n).ne']

theorem cocycle_iff_ratios (f : Level → Level → ℝ) :
    (Cocycle f ∧ Positive f) ↔ ∃ k : Level → ℝ, (∀ n, 0 < k n) ∧ f = ratios k := by
  constructor
  · rintro ⟨hf, hp⟩
    exact ⟨f 0, fun n => hp 0 n, cocycle_eq_ratios hf hp⟩
  · rintro ⟨k, hk, rfl⟩
    exact ⟨ratios_cocycle hk, ratios_positive hk⟩

theorem ratios_eq_iff {k k' : Level → ℝ} (hk : ∀ n, 0 < k n) (hk' : ∀ n, 0 < k' n) :
    ratios k = ratios k' ↔ ∃ c, 0 < c ∧ ∀ n, k' n = c * k n := by
  constructor
  · intro h
    refine ⟨k' 0 / k 0, div_pos (hk' 0) (hk 0), fun n => ?_⟩
    have e := congrFun (congrFun h 0) n
    simp only [ratios] at e
    have h0 := (hk 0).ne'
    have h0' := (hk' 0).ne'
    field_simp at e ⊢
    linarith
  · rintro ⟨c, hc, h⟩
    funext n m
    simp only [ratios, h]
    rw [mul_div_mul_left _ _ hc.ne']

/-- Two composing families that agree on the twenty steps agree everywhere. -/
theorem steps_determine {f g : Level → Level → ℝ} (hf : Cocycle f) (hpf : Positive f) (hg : Cocycle g)
    (hpg : Positive g) (h : ∀ s : Step, f s.lower s.upper = g s.lower s.upper) : f = g := by
  have base : ∀ n : Level, f 0 n = g 0 n := by
    intro n
    induction n using Fin.induction with
    | zero => rw [(groupoid hf hpf 0 0).1, (groupoid hg hpg 0 0).1]
    | succ i ih =>
      rw [hf 0 i.castSucc i.succ, hg 0 i.castSucc i.succ, ih]
      have := h i
      simp only [Step.lower, Step.upper] at this
      rw [this]
  rw [cocycle_eq_ratios hf hpf, cocycle_eq_ratios hg hpg]
  funext n m
  simp only [ratios, base]

/-- The profile built from step values: level `j`'s wavenumber is the product of the first `j` steps' factors. -/
noncomputable def profileN (r : Step → ℝ) : ℕ → ℝ
  | 0 => 1
  | j + 1 => profileN r j * (if h : j < 20 then r ⟨j, h⟩ else 1)

theorem profileN_pos {r : Step → ℝ} (hr : ∀ s, 0 < r s) : ∀ j, 0 < profileN r j
  | 0 => by simp [profileN]
  | j + 1 => by
    simp only [profileN]
    apply mul_pos (profileN_pos hr j)
    split_ifs
    · exact hr _
    · exact one_pos

/-- Any twenty positive step factors are the steps of a composing family. -/
theorem steps_free {r : Step → ℝ} (hr : ∀ s, 0 < r s) :
    ∃ f, Cocycle f ∧ Positive f ∧ ∀ s : Step, f s.lower s.upper = r s := by
  have hk : ∀ n : Level, 0 < profileN r n.val := fun n => profileN_pos hr _
  refine ⟨ratios fun n => profileN r n.val, ratios_cocycle hk, ratios_positive hk, fun s => ?_⟩
  simp only [ratios, Step.lower, Step.upper, Fin.val_succ, Fin.val_castSucc, profileN, dif_pos s.isLt]
  rw [mul_div_cancel_left₀ _ (profileN_pos hr _).ne']

def cPositions : Claim where
  id := "FormalMathematics.zoom-positions"
  text := "Zoom factors on the dial's 21 levels that compose (n → m → p is n → p) and are positive are exactly \
    the ratios k(m)/k(n) of one wavenumber per level: the ZoomStep's documented k(m)/k(n) is what composing forces."
  statement := ∀ f : Level → Level → ℝ, (Cocycle f ∧ Positive f) ↔ ∃ k : Level → ℝ, (∀ n, 0 < k n) ∧ f = ratios k

instance : Witness cPositions := .of cocycle_iff_ratios

def cTransitions : Claim where
  id := "FormalMathematics.zoom-transitions"
  text := "A composing family of zoom factors is fixed by its 20 step factors, and every choice of 20 positive \
    step factors occurs: the transitions carry twenty free numbers."
  statement := (∀ r : Step → ℝ, (∀ s, 0 < r s) → ∃ f, Cocycle f ∧ Positive f ∧ ∀ s : Step, f s.lower s.upper = r s) ∧
    ∀ f g : Level → Level → ℝ, Cocycle f → Positive f → Cocycle g → Positive g →
      (∀ s : Step, f s.lower s.upper = g s.lower s.upper) → f = g

instance : Witness cTransitions := .of ⟨fun _ hr => steps_free hr, fun _ _ hf hpf hg hpg h => steps_determine hf hpf hg hpg h⟩

def cGauge : Claim where
  id := "FormalMathematics.zoom-gauge"
  text := "Two wavenumber profiles give the same zoom factors exactly when one is a positive multiple of the other: \
    the 21 positions carry one number more than the 20 transitions, an overall scale no zoom can see."
  statement := ∀ k k' : Level → ℝ, (∀ n, 0 < k n) → (∀ n, 0 < k' n) →
    (ratios k = ratios k' ↔ ∃ c, 0 < c ∧ ∀ n, k' n = c * k n)

instance : Witness cGauge := .of fun _ _ hk hk' => ratios_eq_iff hk hk'

def cGroupoid : Claim where
  id := "FormalMathematics.zoom-groupoid"
  text := "Composing positive zoom factors form a groupoid, not a poset: staying put is 1, and every zoom is undone by \
    the zoom back (f n m · f m n = 1)."
  statement := ∀ f : Level → Level → ℝ, Cocycle f → Positive f → ∀ n m, f n n = 1 ∧ f n m * f m n = 1

instance : Witness cGroupoid := .of fun _ hf hp n m => groupoid hf hp n m

/-- The chapter's claims. -/
def claims : List Claim := [cPositions, cTransitions, cGauge, cGroupoid]

end TTLib.Books.FormalMathematics.Positions
