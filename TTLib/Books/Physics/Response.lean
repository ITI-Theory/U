/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic
import TTLib.Core.Claims

/-!
# Physics: the response physics already has, causality's half (ISS-176)

The damped master equation for a driven mode, `x'' + γ x' + m² x = F` (`Physics.Slowing`'s, with a source), answers a
drive `F e^{-iωt}` with `χ(ω) F e^{-iωt}`, `χ(ω) = 1/(m² - ω² - iγω)`. Its poles solve `ω² + iγω - m² = 0`. Proved here:
with damping (`γ > 0`) and a mass (`m ≠ 0`), every pole lies below the real axis, `Im ω < 0`. That is causality in
the frequency plane: the response is analytic in the upper half-plane, the premise of the Kramers-Kronig relations,
and a pole's imaginary part is its decay rate (the soma-field paper's `m = 1/τ_decay` for a percept's pole).
-/

namespace TTLib.Books.Physics.Response

open TTLib

/-- Every pole of the damped mode's response lies below the real axis. -/
theorem poles_below {γ m : ℝ} (hγ : 0 < γ) (hm : m ≠ 0) {ω : ℂ}
    (h : ω ^ 2 + Complex.I * γ * ω - (m : ℂ) ^ 2 = 0) : ω.im < 0 := by
  have hre := congrArg Complex.re h
  have him := congrArg Complex.im h
  simp [pow_two, Complex.mul_re, Complex.mul_im] at hre him
  by_contra hb
  have hb' : 0 ≤ ω.im := not_lt.mp hb
  have hm2 : 0 < m ^ 2 := by positivity
  have hr0 : ω.re = 0 := by
    have : ω.re * (2 * ω.im + γ) = 0 := by nlinarith
    rcases mul_eq_zero.mp this with h1 | h1
    · exact h1
    · linarith
  rw [hr0] at hre
  nlinarith [sq_nonneg ω.im]

def cCausal : Claim where
  id := "Physics.response-causal"
  text := "Causality in the frequency plane: with damping and a mass, every pole of the damped mode's response \
    1/(m² - ω² - iγω) lies below the real axis (Im ω < 0), the premise of Kramers-Kronig; a pole's imaginary part is \
    its decay rate."
  statement := ∀ γ m : ℝ, 0 < γ → m ≠ 0 → ∀ ω : ℂ, ω ^ 2 + Complex.I * γ * ω - (m : ℂ) ^ 2 = 0 → ω.im < 0

instance : Witness cCausal := .of fun _ _ hγ hm _ h => poles_below hγ hm h

/-- The chapter's claims. -/
def claims : List Claim := [cCausal]

end TTLib.Books.Physics.Response
