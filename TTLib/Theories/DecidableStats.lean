/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.List.Sort
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.BreakJudge
import TTLib.Books.MusicArts.DeamJudge

/-!
# Statistics the kernel can decide (ISS-176; Formal Mathematics, "Statistics the Kernel Can Decide")

A registered threshold on a correlation, rho >= r, involves a square root, which `decide` cannot evaluate. The judges
test an integer condition instead (PPE.LegitimacyJudge: `0 <= cov` and `16 vx vy <= 25 cov^2` for r = 4/5). This module
proves the two equivalent, so the integer test decides the registered statement and not a paraphrase of it.
-/

namespace TTLib.Theories.DecidableStats

/-- A correlation threshold without the square root: for variances vx, vy >= 0 and a threshold r = p/q >= 0,
cov >= r sqrt(vx vy) iff cov >= 0 and p^2 vx vy <= q^2 cov^2. -/
theorem corr_threshold_iff (cov vx vy p q : ℝ) (hx : 0 ≤ vx) (hy : 0 ≤ vy) (hp : 0 ≤ p) (hq : 0 < q) :
    p / q * Real.sqrt (vx * vy) ≤ cov ↔ 0 ≤ cov ∧ p ^ 2 * (vx * vy) ≤ q ^ 2 * cov ^ 2 := by
  have hv : 0 ≤ vx * vy := mul_nonneg hx hy
  have hs : 0 ≤ Real.sqrt (vx * vy) := Real.sqrt_nonneg _
  have hr : 0 ≤ p / q := div_nonneg hp hq.le
  have hsq : Real.sqrt (vx * vy) ^ 2 = vx * vy := Real.sq_sqrt hv
  constructor
  · intro h
    have h0 : 0 ≤ cov := le_trans (mul_nonneg hr hs) h
    refine ⟨h0, ?_⟩
    have h2 : (p / q * Real.sqrt (vx * vy)) ^ 2 ≤ cov ^ 2 := pow_le_pow_left₀ (mul_nonneg hr hs) h 2
    rw [mul_pow, hsq, div_pow] at h2
    rw [div_mul_eq_mul_div, div_le_iff₀ (by positivity)] at h2
    linarith
  · rintro ⟨h0, h2⟩
    have h3 : (p * Real.sqrt (vx * vy)) ^ 2 ≤ (q * cov) ^ 2 := by
      rw [mul_pow, mul_pow, hsq]; linarith
    have h4 : p * Real.sqrt (vx * vy) ≤ q * cov :=
      (pow_le_pow_iff_left₀ (mul_nonneg hp hs) (mul_nonneg hq.le h0) (by norm_num)).mp h3
    rw [div_mul_eq_mul_div, div_le_iff₀ hq]
    linarith

def cCorr : Claim where
  id := "DecidableStats.corr-threshold"
  text := "A correlation threshold rho >= p/q is equivalent to an integer-checkable condition without a square root: \
    cov >= 0 and p^2 vx vy <= q^2 cov^2. The kernel can decide the registered statement itself."
  statement := ∀ (cov vx vy p q : ℝ), 0 ≤ vx → 0 ≤ vy → 0 ≤ p → 0 < q →
    (p / q * Real.sqrt (vx * vy) ≤ cov ↔ 0 ≤ cov ∧ p ^ 2 * (vx * vy) ≤ q ^ 2 * cov ^ 2)

instance : Witness cCorr := .of corr_threshold_iff

open TTLib.Books.ComplexSystems in
/-- The judges' hand-written insertion is Mathlib's `orderedInsert`. -/
theorem ins_eq (x : ℕ) (l : List ℕ) : BreakJudge.ins x l = l.orderedInsert (· ≤ ·) x := by
  induction l with
  | nil => rfl
  | cons y ys ih => simp [BreakJudge.ins, List.orderedInsert, ih]

open TTLib.Books.ComplexSystems in
/-- The judges' hand-written structural sort is Mathlib's verified `List.insertionSort`. -/
theorem isort_eq (l : List ℕ) : BreakJudge.isort l = l.insertionSort (· ≤ ·) := by
  induction l with
  | nil => rfl
  | cons x xs ih => simp [BreakJudge.isort, List.insertionSort, ih, ins_eq]

open TTLib.Books.ComplexSystems in
/-- So the judges' sort is sorted and a permutation of its input, by Mathlib's lemmas. -/
theorem isort_sorted_perm (l : List ℕ) :
    (BreakJudge.isort l).Pairwise (· ≤ ·) ∧ (BreakJudge.isort l).Perm l := by
  rw [isort_eq]
  exact ⟨List.pairwise_insertionSort _ l, List.perm_insertionSort _ l⟩

def cSort : Claim where
  id := "DecidableStats.judges-sort-verified"
  text := "The judges' hand-written structural insertion sort (used in five judges' medians) is Mathlib's verified \
    List.insertionSort: its output is sorted and a permutation of its input."
  statement := ∀ l : List ℕ, (TTLib.Books.ComplexSystems.BreakJudge.isort l).Pairwise (· ≤ ·) ∧
    (TTLib.Books.ComplexSystems.BreakJudge.isort l).Perm l

instance : Witness cSort := .of isort_sorted_perm

/-- The k-th order statistic by counting, on a sorted list: more than k elements are at most v exactly when the
k-th is. -/
theorem countP_le_sorted : ∀ (s : List ℕ), s.Pairwise (· ≤ ·) → ∀ (v k : ℕ) (hk : k < s.length),
    (k < s.countP (fun x => decide (x ≤ v)) ↔ s[k] ≤ v)
  | [], _, v, k, hk => by simp at hk
  | a :: t, hs, v, k, hk => by
    have ht : t.Pairwise (· ≤ ·) := hs.of_cons
    have ha : ∀ x ∈ t, a ≤ x := (List.pairwise_cons.mp hs).1
    by_cases hav : a ≤ v
    · rw [List.countP_cons_of_pos (by simpa using hav)]
      cases k with
      | zero => simp [hav]
      | succ j =>
        simp only [List.getElem_cons_succ]
        have hj : j < t.length := by simpa using hk
        rw [← countP_le_sorted t ht v j hj]
        omega
    · have h0 : (a :: t).countP (fun x => decide (x ≤ v)) = 0 := by
        rw [List.countP_eq_zero]
        intro x hx
        rcases List.mem_cons.mp hx with rfl | hx
        · simpa using hav
        · have := ha x hx; simp; omega
      rw [h0]
      constructor
      · intro h; omega
      · intro h
        exfalso
        cases k with
        | zero => exact hav (by simpa using h)
        | succ j =>
          have hj : j < t.length := by simpa using hk
          have := ha t[j] (List.getElem_mem hj)
          simp only [List.getElem_cons_succ] at h
          omega

/-- The same for any list, through its insertion sort. -/
theorem countP_le_iff (l : List ℕ) (v k : ℕ) (hk : k < (l.insertionSort (· ≤ ·)).length) :
    (k < l.countP (fun x => decide (x ≤ v)) ↔ (l.insertionSort (· ≤ ·))[k] ≤ v) := by
  rw [← (List.perm_insertionSort (· ≤ ·) l).countP_eq]
  exact countP_le_sorted _ (List.pairwise_insertionSort _ l) v k hk

/-- The first v in 0..n-1 with x <= v is x. -/
theorem find_range_le : ∀ (n x : ℕ), x < n → (List.range n).find? (fun v => decide (x ≤ v)) = some x
  | 0, x, h => by omega
  | n + 1, x, h => by
    rw [List.range_succ, List.find?_append]
    by_cases hx : x < n
    · rw [find_range_le n x hx]; rfl
    · have hxn : x = n := by omega
      subst hxn
      have : (List.range x).find? (fun v => decide (x ≤ v)) = none := by
        rw [List.find?_eq_none]
        intro v hv
        simp at hv ⊢; omega
      rw [this]; simp

open TTLib.Books.MusicArts in
/-- The music judge's counting median (values 0..40) is the sorted list's k-th element. -/
theorem kth_eq (l : List ℕ) (k : ℕ) (hk : k < (l.insertionSort (· ≤ ·)).length)
    (hb : (l.insertionSort (· ≤ ·))[k] ≤ 40) : DeamJudge.kth l k = (l.insertionSort (· ≤ ·))[k] := by
  unfold DeamJudge.kth
  have hf : (fun v => decide (k < (l.filter (· ≤ v)).length)) =
      (fun v => decide ((l.insertionSort (· ≤ ·))[k] ≤ v)) := by
    funext v
    rw [← List.countP_eq_length_filter]
    exact decide_eq_decide.mpr (countP_le_iff l v k hk)
  rw [hf, find_range_le 41 _ (by omega)]
  rfl

def cKth : Claim where
  id := "DecidableStats.counting-median"
  text := "The music judge's median by counting (the least v in 0..40 with more than k values at most v) is the k-th \
    element of the sorted list, for every list whose k-th sorted value is at most 40."
  statement := ∀ (l : List ℕ) (k : ℕ) (hk : k < (l.insertionSort (· ≤ ·)).length),
    (l.insertionSort (· ≤ ·))[k] ≤ 40 → TTLib.Books.MusicArts.DeamJudge.kth l k = (l.insertionSort (· ≤ ·))[k]

instance : Witness cKth := .of fun l k hk hb => kth_eq l k hk hb

end TTLib.Theories.DecidableStats
