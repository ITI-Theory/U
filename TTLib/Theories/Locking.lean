/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import TTLib.Core.Claims

/-!
# Locking: Adler's equation (ISS-141, SHAPES)

An oscillator pulled by a drive, its phase difference `φ` obeying Adler's equation `φ' = Δ - K sin φ` [@adler1946locking]
(`Δ` the detuning, `K > 0` the coupling): it locks, the phase difference standing still, exactly when the detuning is
within the coupling, `|Δ| ≤ K`. That is the Arnold tongue the Psychiatry and ASD and the Music and Arts volumes use: the
range of detunings a given coupling can hold. Proved here: a fixed point exists if and only if `|Δ| ≤ K`.
-/

namespace TTLib.Theories.Locking

open TTLib

/-- Adler's equation has a fixed point (the oscillator locks) exactly when the detuning is within the coupling. -/
theorem adler_locks (Δ K : ℝ) (hK : 0 < K) : (∃ φ, Δ - K * Real.sin φ = 0) ↔ |Δ| ≤ K := by
  constructor
  · rintro ⟨φ, h⟩
    have e : Δ = K * Real.sin φ := by linarith
    rw [e, abs_mul, abs_of_pos hK]
    exact mul_le_of_le_one_right hK.le (Real.abs_sin_le_one φ)
  · intro h
    have hb := abs_le.1 h
    have h1 : -1 ≤ Δ / K := by rw [le_div_iff₀ hK]; linarith
    have h2 : Δ / K ≤ 1 := by rw [div_le_iff₀ hK]; linarith
    refine ⟨Real.arcsin (Δ / K), ?_⟩
    rw [Real.sin_arcsin h1 h2]
    field_simp
    ring

def cAdler : Claim where
  id := "Locking.adler"
  text := "Adler's equation: an oscillator pulled by a drive locks exactly when the detuning is within the coupling, \\
    |Δ| ≤ K (the Arnold tongue)."
  statement := ∀ Δ K : ℝ, 0 < K → ((∃ φ, Δ - K * Real.sin φ = 0) ↔ |Δ| ≤ K)

instance : Witness cAdler := .of adler_locks

def claims : List Claim := [cAdler]

end TTLib.Theories.Locking
