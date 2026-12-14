/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Tactic.NormNum
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Algebra.BigOperators.Ring.Finset
import TTLib.Core.Claims

/-!
# Computable exponentials with a certified error (the Computer Science volume; H-AL's advice, 14 Dec)

The programme's Lean states its field updates over the reals, where `Real.exp` is not computable: the benchmark that
compares the models cannot be run in Lean (`#eval` is commented out in `paper/proofs/Benchmark.lean`). The repair
is to compute over the rationals and prove how far the rational answer is from the real one. Here, for the
exponential:

* `ratExp q n`, the first `n` terms of the Taylor series at a rational `q`, and `ratExpErr q n`, an error bound, both
  rational and computable (`#eval` runs them);
* `ratExp_bound`: for `|q| ≤ 1`, the real exponential lies within `ratExpErr q n` of `ratExp q n` (from Mathlib's
  `Real.exp_bound`);
* `exp_reduce`: `exp q = exp (q / 2^j) ^ (2^j)`, so any rational can be brought into `[-1, 1]` first;
* `e_enclosed`: `2.7182818 < e < 2.7182819`, decided by rational arithmetic on the certified bound.
-/

namespace TTLib.Theories.ComputableExp

open Finset TTLib

/-- The exponential's Taylor sum at a rational, to `n` terms: computable. -/
def ratExp (q : ℚ) (n : ℕ) : ℚ := ∑ m ∈ range n, q ^ m / m.factorial

/-- Its error bound, `|q|^n (n+1)/(n! n)`: computable. -/
def ratExpErr (q : ℚ) (n : ℕ) : ℚ := |q| ^ n * (n.succ / (n.factorial * n))

theorem ratExp_cast (q : ℚ) (n : ℕ) : ((ratExp q n : ℚ) : ℝ) = ∑ m ∈ range n, (q : ℝ) ^ m / m.factorial := by
  unfold ratExp
  have h := map_sum (Rat.castHom ℝ) (fun m => q ^ m / (m.factorial : ℚ)) (range n)
  simp only [Rat.coe_castHom] at h
  rw [h]
  refine Finset.sum_congr rfl fun m _ => ?_
  push_cast
  rfl

/-- The certificate: for `|q| ≤ 1` the real exponential lies within `ratExpErr q n` of `ratExp q n`. -/
theorem ratExp_bound {q : ℚ} (hq : |q| ≤ 1) {n : ℕ} (hn : 0 < n) :
    |Real.exp q - (ratExp q n : ℝ)| ≤ (ratExpErr q n : ℝ) := by
  rw [ratExp_cast]
  have hq' : |(q : ℝ)| ≤ 1 := by exact_mod_cast hq
  have := Real.exp_bound hq' hn
  have e : ((ratExpErr q n : ℚ) : ℝ) = |(q : ℝ)| ^ n * (n.succ / (n.factorial * n)) := by
    simp [ratExpErr]
  rw [e]
  exact this

/-- The enclosure the certificate gives. -/
theorem exp_mem {q : ℚ} (hq : |q| ≤ 1) {n : ℕ} (hn : 0 < n) :
    ((ratExp q n - ratExpErr q n : ℚ) : ℝ) ≤ Real.exp q ∧ Real.exp q ≤ ((ratExp q n + ratExpErr q n : ℚ) : ℝ) := by
  have h := abs_sub_le_iff.1 (ratExp_bound hq hn)
  push_cast
  constructor <;> linarith [h.1, h.2]

/-- Argument reduction: `exp q = exp (q / 2^j) ^ (2^j)`. -/
theorem exp_reduce (x : ℝ) (j : ℕ) : Real.exp x = Real.exp (x / 2 ^ j) ^ (2 ^ j) := by
  rw [← Real.exp_nat_mul]
  congr 1
  push_cast
  field_simp

/-- `e` to seven decimals, from twelve terms of the series and their certified error. -/
theorem e_enclosed : (27182818 / 10000000 : ℝ) < Real.exp 1 ∧ Real.exp 1 < 27182819 / 10000000 := by
  have h := exp_mem (q := 1) (by norm_num) (n := 13) (by norm_num)
  have lo : (27182818 / 10000000 : ℚ) < ratExp 1 13 - ratExpErr 1 13 := by
    norm_num [ratExp, ratExpErr, Finset.sum_range_succ, Nat.factorial]
  have hi : ratExp 1 13 + ratExpErr 1 13 < (27182819 / 10000000 : ℚ) := by
    norm_num [ratExp, ratExpErr, Finset.sum_range_succ, Nat.factorial]
  have lo' : ((27182818 / 10000000 : ℚ) : ℝ) < ((ratExp 1 13 - ratExpErr 1 13 : ℚ) : ℝ) := by exact_mod_cast lo
  have hi' : ((ratExp 1 13 + ratExpErr 1 13 : ℚ) : ℝ) < ((27182819 / 10000000 : ℚ) : ℝ) := by exact_mod_cast hi
  push_cast at lo' hi' h
  constructor <;> linarith [h.1, h.2]

#eval ratExp 1 13
#eval ratExpErr 1 13

def cCertified : Claim where
  id := "ComputableExp.certified"
  text := "A computable rational exponential with a certified error: for |q| <= 1 the real exponential lies within \\
    |q|^n (n+1)/(n! n) of the n-term Taylor sum, both computed over the rationals."
  statement := ∀ q : ℚ, |q| ≤ 1 → ∀ n : ℕ, 0 < n → |Real.exp q - (ratExp q n : ℝ)| ≤ (ratExpErr q n : ℝ)

instance : Witness cCertified := .of fun _ hq _ hn => ratExp_bound hq hn

def cE : Claim where
  id := "ComputableExp.e"
  text := "e lies between 2.7182818 and 2.7182819, decided by rational arithmetic on the certified bound."
  statement := (27182818 / 10000000 : ℝ) < Real.exp 1 ∧ Real.exp 1 < 27182819 / 10000000

instance : Witness cE := .of e_enclosed

def claims : List Claim := [cCertified, cE]

end TTLib.Theories.ComputableExp
