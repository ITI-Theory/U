/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Data.Rat.Defs
import Mathlib.Algebra.Order.Field.Basic
import TTLib.Core.Claims

/-!
# Multidimensional poverty as a basin (ISS-176, the PPE volume)

Alkire and Foster's method counts, for each person, the weighted share `c` of dimensions (health, schooling,
living standards) in which the person is deprived. A person is poor when `c ≥ k`, the poverty cutoff. Scores of the
non-poor are censored to zero. The measure `M0` is the mean censored score; `H` is the share who are poor and `A`
the mean score among them.

* `m0_eq`: `M0 = H × A`: how many are in the basin times how deep they are in it.
* `decompose`: `M0` of a population is the population-weighted mean of its groups' `M0`.
* `deepen`: a poor person deprived in more raises `M0` and leaves `H` unchanged (`H` cannot see depth).
* `focus`: a non-poor person's deprivations, below the cutoff, do not move `M0` at all: the cutoff is a rim.
-/

namespace TTLib.Theories.Poverty

/-- A person's censored deprivation score: their score if poor, zero otherwise. -/
def censor (k c : ℚ) : ℚ := if k ≤ c then c else 0

/-- How many are poor. -/
def poorCount (k : ℚ) (cs : List ℚ) : ℕ := (cs.filter fun c => decide (k ≤ c)).length

/-- The sum of censored scores. -/
def total (k : ℚ) (cs : List ℚ) : ℚ := (cs.map (censor k)).sum

/-- The adjusted headcount ratio. -/
def M0 (k : ℚ) (cs : List ℚ) : ℚ := total k cs / cs.length

/-- The headcount ratio. -/
def H (k : ℚ) (cs : List ℚ) : ℚ := (poorCount k cs : ℚ) / cs.length

/-- The intensity: mean score among the poor. -/
def A (k : ℚ) (cs : List ℚ) : ℚ := total k cs / poorCount k cs

theorem total_append (k : ℚ) (a b : List ℚ) : total k (a ++ b) = total k a + total k b := by
  simp [total, List.sum_append]

theorem m0_eq (k : ℚ) (cs : List ℚ) (h : poorCount k cs ≠ 0) : M0 k cs = H k cs * A k cs := by
  have hp : (poorCount k cs : ℚ) ≠ 0 := by exact_mod_cast h
  unfold M0 H A
  rw [div_mul_div_comm, mul_comm (poorCount k cs : ℚ), mul_div_mul_right _ _ hp]

theorem decompose (k : ℚ) (a b : List ℚ) (ha : a ≠ []) (hb : b ≠ []) :
    ((a ++ b).length : ℚ) * M0 k (a ++ b) = (a.length : ℚ) * M0 k a + (b.length : ℚ) * M0 k b := by
  have ha' : (a.length : ℚ) ≠ 0 := by simpa using ha
  have hb' : (b.length : ℚ) ≠ 0 := by simpa using hb
  have hab : ((a ++ b).length : ℚ) ≠ 0 := by
    have : 0 < a.length := List.length_pos_iff.mpr ha
    rw [List.length_append]; exact_mod_cast (by omega : a.length + b.length ≠ 0)
  unfold M0
  rw [mul_div_cancel₀ _ hab, mul_div_cancel₀ _ ha', mul_div_cancel₀ _ hb', total_append]

theorem deepen (k c c' : ℚ) (a b : List ℚ) (hk : k ≤ c) (hc : c < c') :
    total k (a ++ c :: b) < total k (a ++ c' :: b) ∧
      poorCount k (a ++ c :: b) = poorCount k (a ++ c' :: b) := by
  have hk' : k ≤ c' := le_trans hk hc.le
  constructor
  · simp [total, List.sum_append, censor, hk, hk']; linarith
  · simp [poorCount, List.filter_append, hk, hk']

theorem focus (k c c' : ℚ) (a b : List ℚ) (hc : c < k) (hc' : c' < k) :
    total k (a ++ c :: b) = total k (a ++ c' :: b) := by
  have h1 : ¬ k ≤ c := not_le.mpr hc
  have h2 : ¬ k ≤ c' := not_le.mpr hc'
  simp [total, List.sum_append, censor, h1, h2]

def cProduct : Claim where
  id := "Poverty.m0-product-decomposable"
  text := "Alkire and Foster's adjusted headcount M0 is the headcount H times the intensity A, and a population's M0 \
    is the population-weighted mean of its groups' M0."
  statement := (∀ (k : ℚ) (cs : List ℚ), poorCount k cs ≠ 0 → M0 k cs = H k cs * A k cs) ∧
    (∀ (k : ℚ) (a b : List ℚ), a ≠ [] → b ≠ [] →
      ((a ++ b).length : ℚ) * M0 k (a ++ b) = (a.length : ℚ) * M0 k a + (b.length : ℚ) * M0 k b)

instance : Witness cProduct := .of ⟨m0_eq, decompose⟩

def cDepth : Claim where
  id := "Poverty.depth-and-rim"
  text := "A poor person deprived in more raises M0 and leaves the headcount unchanged; a non-poor person's \
    deprivations below the cutoff do not move M0: the cutoff is a rim and M0 sees depth inside it."
  statement := (∀ (k c c' : ℚ) (a b : List ℚ), k ≤ c → c < c' →
      total k (a ++ c :: b) < total k (a ++ c' :: b) ∧ poorCount k (a ++ c :: b) = poorCount k (a ++ c' :: b)) ∧
    (∀ (k c c' : ℚ) (a b : List ℚ), c < k → c' < k → total k (a ++ c :: b) = total k (a ++ c' :: b))

instance : Witness cDepth := .of ⟨deepen, focus⟩

def claims : List Claim := [cProduct, cDepth]

end TTLib.Theories.Poverty
