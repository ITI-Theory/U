/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import TTLib.Core.Claims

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

end TTLib.Theories.DecidableStats
