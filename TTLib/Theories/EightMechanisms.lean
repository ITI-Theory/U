/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Fin.VecNotation
import Mathlib.Tactic.Linarith
import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import TTLib.Core.Claims
import TTLib.Core.Basic

/-!
# The eight-mechanism model has no basins (the Neuroscience and Computer Science volumes)

`paper/proofs/SomaField.lean` couples eight mechanisms of musical emotion (brainstem, rhythmic entrainment, evaluative
conditioning, contagion, imagery, episodic memory, musical expectancy, aesthetic judgement) by a symmetric matrix `W8`
(self-coupling `6/5`, eight couplings off the diagonal), takes the Hopfield energy `H(e) = -½ eᵀ W8 e`, and steps the
field by `e ↦ e + dt · W8 e`. The benchmark's fear and awe patterns are read as basins of that energy. They are not:

* `ldl`: `W8 - (3/10) I = L D Lᵀ` with `D > 0`, checked entry by entry by `decide` (an exact certificate);
* `quad_ge`: so `eᵀ W8 e ≥ (3/10) ‖e‖²`: the matrix is positive definite;
* `no_minimum`: the energy has no minimum: every state has another of strictly lower energy;
* `diverges`: the step multiplies `‖e‖²` by at least `1 + (3/5) dt`, so from every nonzero state the field grows
  without bound and never settles.

The quadratic energy is a dome with its top at zero, not a landscape of valleys.
-/

namespace TTLib.Theories.EightMechanisms

open Finset TTLib

/-- `W8`, as in `paper/proofs/SomaField.lean`. -/
def W : Fin 8 → Fin 8 → ℚ :=
  ![![6/5, 0, 3/10, 2/5, 0, 0, 0, -2/5],
    ![0, 6/5, 0, 1/2, 0, 0, 0, 0],
    ![3/10, 0, 6/5, 2/5, -3/10, 0, 0, 0],
    ![2/5, 1/2, 2/5, 6/5, 0, 0, 0, 0],
    ![0, 0, -3/10, 0, 6/5, 3/5, 0, 0],
    ![0, 0, 0, 0, 3/5, 6/5, 0, 0],
    ![0, 0, 0, 0, 0, 0, 6/5, 7/10],
    ![-2/5, 0, 0, 0, 0, 0, 7/10, 6/5]]

/-- `W8 - (3/10) I`. -/
def A (i j : Fin 8) : ℚ := W i j - if i = j then 3 / 10 else 0

/-- The unit lower-triangular factor. -/
def L : Fin 8 → Fin 8 → ℚ :=
  ![![1, 0, 0, 0, 0, 0, 0, 0],
    ![0, 1, 0, 0, 0, 0, 0, 0],
    ![1/3, 0, 1, 0, 0, 0, 0, 0],
    ![4/9, 5/9, 1/3, 1, 0, 0, 0, 0],
    ![0, 0, -3/8, 9/32, 1, 0, 0, 0],
    ![0, 0, 0, 0, 64/81, 1, 0, 0],
    ![0, 0, 0, 0, 0, 0, 1, 0],
    ![-4/9, 0, 1/6, 3/8, 4/243, -8/345, 7/9, 1]]

/-- The pivots, all positive. -/
def Dg : Fin 8 → ℚ := ![9/10, 9/10, 4/5, 16/45, 243/320, 23/54, 9/10, 544/5175]

theorem ldl : ∀ i j, A i j = ∑ k, L i k * Dg k * L j k := by decide +kernel

theorem Dg_pos : ∀ k, 0 < Dg k := by decide +kernel

theorem W_symm : ∀ i j, W i j = W j i := by decide +kernel

/-- The matrix here is the library's `W8`, entry by entry. -/
theorem W_eq_W8q : ∀ i j, W i j = TTLib.Core.W8q i j := by decide +kernel

theorem W_cast (i j : Fin 8) : (W i j : ℝ) = TTLib.Core.W8 i j := by
  rw [W_eq_W8q, TTLib.Core.w8q_eq]

theorem cast_sum {ι : Type*} (s : Finset ι) (f : ι → ℚ) : ((∑ i ∈ s, f i : ℚ) : ℝ) = ∑ i ∈ s, (f i : ℝ) :=
  map_sum (Rat.castHom ℝ) f s

/-- The quadratic form `eᵀ W8 e`. -/
noncomputable def quad (e : Fin 8 → ℝ) : ℝ := ∑ i, ∑ j, (W i j : ℝ) * e i * e j

/-- The Hopfield energy `-½ eᵀ W8 e`. -/
noncomputable def energy (e : Fin 8 → ℝ) : ℝ := -(1 / 2) * quad e

/-- `‖e‖²`. -/
noncomputable def normSq (e : Fin 8 → ℝ) : ℝ := ∑ i, e i ^ 2

theorem sos (e : Fin 8 → ℝ) :
    ∑ k, (Dg k : ℝ) * (∑ i, (L i k : ℝ) * e i) ^ 2 = ∑ i, ∑ j, (A i j : ℝ) * e i * e j := by
  simp_rw [sq, sum_mul_sum, mul_sum]
  rw [sum_comm]
  refine sum_congr rfl fun i _ => ?_
  rw [sum_comm]
  refine sum_congr rfl fun j _ => ?_
  rw [ldl i j, cast_sum, sum_mul, sum_mul]
  refine sum_congr rfl fun k _ => ?_
  push_cast
  ring

theorem quad_sub (e : Fin 8 → ℝ) : ∑ i, ∑ j, (A i j : ℝ) * e i * e j = quad e - 3 / 10 * normSq e := by
  unfold quad normSq A
  rw [mul_sum, ← sum_sub_distrib]
  refine sum_congr rfl fun i _ => ?_
  have hd : ∑ j, (if i = j then (3 / 10 : ℝ) else 0) * e i * e j = 3 / 10 * e i ^ 2 := by
    simp [ite_mul, sq]
    ring
  have h : ∀ j, ((W i j - if i = j then 3 / 10 else 0 : ℚ) : ℝ) * e i * e j =
      (W i j : ℝ) * e i * e j - (if i = j then (3 / 10 : ℝ) else 0) * e i * e j := by
    intro j
    split_ifs <;> push_cast <;> ring
  simp_rw [h]
  rw [sum_sub_distrib, hd]

/-- `eᵀ W8 e ≥ (3/10) ‖e‖²`. -/
theorem quad_ge (e : Fin 8 → ℝ) : 3 / 10 * normSq e ≤ quad e := by
  have h := sos e
  rw [quad_sub] at h
  have : 0 ≤ ∑ k, (Dg k : ℝ) * (∑ i, (L i k : ℝ) * e i) ^ 2 :=
    sum_nonneg fun k _ => mul_nonneg (by exact_mod_cast (Dg_pos k).le) (sq_nonneg _)
  linarith

theorem normSq_pos {e : Fin 8 → ℝ} (he : e ≠ 0) : 0 < normSq e := by
  obtain ⟨i, hi⟩ := Function.ne_iff.mp he
  have : e i ^ 2 ≤ normSq e := single_le_sum (f := fun j => e j ^ 2) (fun j _ => sq_nonneg _) (mem_univ i)
  have : 0 < e i ^ 2 := lt_of_le_of_ne (sq_nonneg _) (Ne.symm (pow_ne_zero 2 hi))
  linarith

theorem energy_le (e : Fin 8 → ℝ) : energy e ≤ -(3 / 20) * normSq e := by
  unfold energy
  linarith [quad_ge e]

/-- The energy has no minimum: every state has another of strictly lower energy. -/
theorem no_minimum (e : Fin 8 → ℝ) : ∃ e' : Fin 8 → ℝ, energy e' < energy e := by
  by_cases he : e = 0
  · refine ⟨fun i => if i = 0 then 1 else 0, ?_⟩
    have h1 : energy (fun i => if i = 0 then 1 else 0) ≤ -(3 / 20) * 1 := by
      refine (energy_le _).trans_eq ?_
      simp [normSq]
    have h0 : energy e = 0 := by subst he; simp [energy, quad]
    linarith
  · refine ⟨fun i => 2 * e i, ?_⟩
    have hq : quad (fun i => 2 * e i) = 4 * quad e := by
      unfold quad
      rw [mul_sum]
      refine sum_congr rfl fun i _ => ?_
      rw [mul_sum]
      refine sum_congr rfl fun j _ => ?_
      ring
    have hn := normSq_pos he
    have hl := energy_le e
    unfold energy at *
    rw [hq]
    linarith

/-- The energy is the library's: `-½ Σᵢⱼ W8ᵢⱼ eᵢ eⱼ` with `W8` from `TTLib.Core`. -/
theorem energy_eq_core (e : Fin 8 → ℝ) :
    energy e = -(1 / 2) * ∑ i, ∑ j, TTLib.Core.W8 i j * e i * e j := by
  simp only [energy, quad, W_cast]

/-- The field force `(W8 e)ᵢ`. -/
noncomputable def force (e : Fin 8 → ℝ) (i : Fin 8) : ℝ := ∑ j, (W i j : ℝ) * e j

/-- The programme's Langevin step without noise, `e ↦ e + dt · W8 e`. -/
noncomputable def langevin (dt : ℝ) (e : Fin 8 → ℝ) : Fin 8 → ℝ := fun i => e i + dt * force e i

theorem quad_eq (e : Fin 8 → ℝ) : ∑ i, e i * force e i = quad e := by
  unfold quad force
  refine sum_congr rfl fun i _ => ?_
  rw [mul_sum]
  refine sum_congr rfl fun j _ => ?_
  ring

/-- One step multiplies `‖e‖²` by at least `1 + (3/5) dt`. -/
theorem grows {dt : ℝ} (hdt : 0 ≤ dt) (e : Fin 8 → ℝ) : (1 + 3 / 5 * dt) * normSq e ≤ normSq (langevin dt e) := by
  have hx : normSq (langevin dt e) = normSq e + 2 * dt * ∑ i, e i * force e i + dt ^ 2 * ∑ i, force e i ^ 2 := by
    unfold normSq langevin
    rw [mul_sum, mul_sum, ← sum_add_distrib, ← sum_add_distrib]
    refine sum_congr rfl fun i _ => ?_
    ring
  have h2 : 0 ≤ dt ^ 2 * ∑ i, force e i ^ 2 := mul_nonneg (sq_nonneg _) (sum_nonneg fun i _ => sq_nonneg _)
  rw [hx, quad_eq]
  nlinarith [quad_ge e]

/-- From every state the field grows at least geometrically: it never settles. -/
theorem diverges {dt : ℝ} (hdt : 0 ≤ dt) (e : Fin 8 → ℝ) (n : ℕ) :
    (1 + 3 / 5 * dt) ^ n * normSq e ≤ normSq ((langevin dt)^[n] e) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Function.iterate_succ_apply', pow_succ]
    have hpos : 0 ≤ 1 + 3 / 5 * dt := by linarith
    calc (1 + 3 / 5 * dt) ^ n * (1 + 3 / 5 * dt) * normSq e
        = (1 + 3 / 5 * dt) * ((1 + 3 / 5 * dt) ^ n * normSq e) := by ring
      _ ≤ (1 + 3 / 5 * dt) * normSq ((langevin dt)^[n] e) := mul_le_mul_of_nonneg_left ih hpos
      _ ≤ normSq (langevin dt ((langevin dt)^[n] e)) := grows hdt _

def cNoMinimum : Claim where
  id := "EightMechanisms.no-minimum"
  text := "In the programme's eight-mechanism model of musical emotion (SomaField's W8), the Hopfield energy -1/2 e W8 e \
    has no minimum: W8 is positive definite (an exact LDL certificate), so every state has another of strictly lower \
    energy, and the fear and awe patterns are not basins of it."
  statement := ∀ e : Fin 8 → ℝ, ∃ e' : Fin 8 → ℝ,
    -(1 / 2) * ∑ i, ∑ j, TTLib.Core.W8 i j * e' i * e' j < -(1 / 2) * ∑ i, ∑ j, TTLib.Core.W8 i j * e i * e j

instance : Witness cNoMinimum := .of fun e => by
  obtain ⟨e', h⟩ := no_minimum e
  exact ⟨e', by rw [← energy_eq_core, ← energy_eq_core]; exact h⟩

def cDiverges : Claim where
  id := "EightMechanisms.diverges"
  text := "The model's noiseless Langevin step e + dt W8 e multiplies the squared norm by at least 1 + 3dt/5: from \
    every nonzero state the field grows without bound and never settles."
  statement := ∀ dt : ℝ, 0 ≤ dt → ∀ (e : Fin 8 → ℝ) (n : ℕ),
    (1 + 3 / 5 * dt) ^ n * normSq e ≤ normSq ((langevin dt)^[n] e)

instance : Witness cDiverges := .of fun _ hdt e n => diverges hdt e n

def claims : List Claim := [cNoMinimum, cDiverges]

end TTLib.Theories.EightMechanisms
