/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Exp
import TTLib.Core.Claims

/-!
# Geophysics: the crust's memory, the kernel (ISS-176, chapter C)

The programme's memory kernel as a response: the crust's velocity change is rain convolved with `K(k) = e^{-k/τ}`,
`k` days after the rain (`response = G * source`, the master grammar). Proved here, before the data are judged:

* `cCausal`: the kernel's response to a rain pulse is zero before the pulse;
* `cDecay`: after it, the response falls by the same factor `e^{-1/τ}` each day: an exponential memory with time `τ`,
  the shape the registration tests against no memory (rain the same day) and no rain at all.
-/

namespace TTLib.Books.Geophysics.CKernel

open Real TTLib

/-- The response on day `t` to one unit of rain on day `t₀`: zero before, `e^{-(t - t₀)/τ}` after. -/
noncomputable def pulse (τ : ℝ) (t₀ t : ℤ) : ℝ := if t < t₀ then 0 else exp (-((t - t₀ : ℤ) : ℝ) / τ)

theorem causal (τ : ℝ) {t₀ t : ℤ} (h : t < t₀) : pulse τ t₀ t = 0 := by simp [pulse, h]

theorem decay (τ : ℝ) {t₀ t : ℤ} (h : t₀ ≤ t) : pulse τ t₀ (t + 1) = exp (-1 / τ) * pulse τ t₀ t := by
  have h1 : ¬ (t + 1 < t₀) := by omega
  have h2 : ¬ (t < t₀) := by omega
  simp only [pulse, h1, h2, if_false]
  rw [← Real.exp_add]; congr 1; push_cast; ring

def cCausal : Claim where
  id := "Geophysics.c-causal"
  text := "The memory kernel's response to a rain pulse is zero before the pulse: the response is retarded."
  statement := ∀ (τ : ℝ) (t₀ t : ℤ), t < t₀ → pulse τ t₀ t = 0

instance : Witness cCausal := .of fun τ _ _ h => causal τ h

def cDecay : Claim where
  id := "Geophysics.c-decay"
  text := "After the pulse the response falls by the same factor e^(-1/τ) each day: an exponential memory of time τ."
  statement := ∀ (τ : ℝ) (t₀ t : ℤ), t₀ ≤ t → pulse τ t₀ (t + 1) = exp (-1 / τ) * pulse τ t₀ t

instance : Witness cDecay := .of fun τ _ _ h => decay τ h

def claims : List Claim := [cCausal, cDecay]

end TTLib.Books.Geophysics.CKernel
