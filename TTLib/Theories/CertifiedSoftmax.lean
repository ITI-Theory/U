/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.ComputableExp
import TTLib.Core.Claims
import Mathlib.Algebra.Order.Floor.Ring
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Fin.VecNotation

/-!
# The benchmark, run with a certificate (the Computer Science volume)

`paper/proofs/Benchmark.lean` races four associative memories from the fear pattern towards the awe pattern, but over
the reals, so its `#eval` is commented out. Here the 2020 model (Ramsauer et al.'s modern Hopfield network: softmax
retrieval, `e' = Ξ softmax(β Ξᵀ e)`) is run over the rationals with interval arithmetic, and a theorem says the real
model's state lies inside the computed intervals at every step:

* `expLo_le`, `le_expHi32`: the exponential on `[-32, 32]`, enclosed by rationals (argument halved into `[-1, 1]`, the certified
  Taylor bound of `ComputableExp`, then squared back), with outward rounding to multiples of `2⁻⁴⁰`;
* `div_sum_lower`, `div_sum_upper`: a softmax weight enclosed from enclosures of the exponentials;
* `mul_mem`, `dot_mem`: a weighted sum enclosed from enclosures of its terms;
* `step_mem`, `run_mem`: one step, and any number of steps, of the real model inside the rational boxes;
* `fear_stays`: started in fear, after ten steps the real model is within `1/1000` of the fear pattern in every
  coordinate: the benchmark's "cannot escape" for the 2020 model, decided rather than printed.
-/

namespace TTLib.Theories.CertifiedSoftmax

open Finset ComputableExp TTLib

/-! ## Outward rounding -/

/-- The rounding grid, `2⁴⁰`. -/
def D : ℚ := 2 ^ 40

theorem D_pos : (0 : ℚ) < D := by norm_num [D]

/-- Round down to the grid. -/
def down (x : ℚ) : ℚ := (⌊x * D⌋ : ℚ) / D

/-- Round up to the grid. -/
def up (x : ℚ) : ℚ := (⌈x * D⌉ : ℚ) / D

theorem down_le (x : ℚ) : down x ≤ x := by
  unfold down
  rw [div_le_iff₀ D_pos]
  exact Int.floor_le _

theorem le_up (x : ℚ) : x ≤ up x := by
  unfold up
  rw [le_div_iff₀ D_pos]
  exact Int.le_ceil _

theorem down_nonneg {x : ℚ} (hx : 0 ≤ x) : 0 ≤ down x := by
  unfold down
  have : (0 : ℤ) ≤ ⌊x * D⌋ := Int.floor_nonneg.mpr (mul_nonneg hx D_pos.le)
  exact div_nonneg (by exact_mod_cast this) D_pos.le

theorem cast_down_le (x : ℚ) : ((down x : ℚ) : ℝ) ≤ (x : ℝ) := by exact_mod_cast down_le x

theorem cast_le_up (x : ℚ) : (x : ℝ) ≤ ((up x : ℚ) : ℝ) := by exact_mod_cast le_up x

theorem cast_sum {ι : Type*} (s : Finset ι) (f : ι → ℚ) : ((∑ i ∈ s, f i : ℚ) : ℝ) = ∑ i ∈ s, (f i : ℝ) :=
  map_sum (Rat.castHom ℝ) f s

/-! ## The exponential on `[-16, 16]` -/

/-- Terms of the Taylor series used. -/
def terms : ℕ := 14

/-- A rational lower bound for `exp q`: on `[-16, 16]`, the argument halved four times into `[-1, 1]`, the certified
Taylor bound, and the result squared back four times; on `[-32, 32]` the same with five halvings (added 14 Dec, so
that awe's own score at inverse temperature 8, 16.42, is covered); elsewhere `0`. -/
def expLo (q : ℚ) : ℚ :=
  if |q| ≤ 16 then
    down (down (max 0 (ratExp (q / 2 ^ 4) terms - ratExpErr (q / 2 ^ 4) terms)) ^ 2 ^ 4)
  else if |q| ≤ 32 then
    down (down (max 0 (ratExp (q / 2 ^ 5) terms - ratExpErr (q / 2 ^ 5) terms)) ^ 2 ^ 5)
  else 0

/-- A rational upper bound for `exp q` on `[-32, 32]` (four halvings on `[-16, 16]`, five beyond). -/
def expHi (q : ℚ) : ℚ :=
  if |q| ≤ 16 then up (up (ratExp (q / 2 ^ 4) terms + ratExpErr (q / 2 ^ 4) terms) ^ 2 ^ 4)
  else if |q| ≤ 32 then up (up (ratExp (q / 2 ^ 5) terms + ratExpErr (q / 2 ^ 5) terms) ^ 2 ^ 5)
  else 0

theorem enclosed_at {q : ℚ} {j : ℕ} (hr : |q / 2 ^ j| ≤ 1) :
    ((down (max 0 (ratExp (q / 2 ^ j) terms - ratExpErr (q / 2 ^ j) terms)) ^ 2 ^ j : ℚ) : ℝ) ≤ Real.exp q ∧
    Real.exp q ≤ ((up (ratExp (q / 2 ^ j) terms + ratExpErr (q / 2 ^ j) terms) ^ 2 ^ j : ℚ) : ℝ) := by
  have hm := exp_mem hr (n := terms) (by norm_num [terms])
  have hx : Real.exp q = Real.exp ((q / 2 ^ j : ℚ) : ℝ) ^ 2 ^ j := by
    rw [exp_reduce (q : ℝ) j, Rat.cast_div, Rat.cast_pow, Rat.cast_ofNat]
  rw [hx]
  have h0 : 0 ≤ down (max 0 (ratExp (q / 2 ^ j) terms - ratExpErr (q / 2 ^ j) terms)) :=
    down_nonneg (le_max_left _ _)
  constructor
  · rw [Rat.cast_pow]
    refine pow_le_pow_left₀ (by exact_mod_cast h0) ?_ _
    refine (cast_down_le _).trans ?_
    rw [Rat.cast_max, Rat.cast_zero]
    exact max_le (Real.exp_pos _).le hm.1
  · rw [Rat.cast_pow]
    exact pow_le_pow_left₀ (Real.exp_pos _).le (hm.2.trans (cast_le_up _)) _

theorem quarter_le {q : ℚ} (hq : |q| ≤ 16) : |q / 2 ^ 4| ≤ 1 := by
  rw [abs_div, abs_of_pos (by norm_num : (0 : ℚ) < 2 ^ 4), div_le_one (by norm_num)]
  norm_num
  linarith

theorem fifth_le {q : ℚ} (hq : |q| ≤ 32) : |q / 2 ^ 5| ≤ 1 := by
  rw [abs_div, abs_of_pos (by norm_num : (0 : ℚ) < 2 ^ 5), div_le_one (by norm_num)]
  norm_num
  linarith

theorem expLo_le (q : ℚ) : ((expLo q : ℚ) : ℝ) ≤ Real.exp q := by
  unfold expLo
  split_ifs with hq h32
  · exact (cast_down_le _).trans (enclosed_at (quarter_le hq)).1
  · exact (cast_down_le _).trans (enclosed_at (fifth_le h32)).1
  · simpa using (Real.exp_pos _).le

theorem le_expHi {q : ℚ} (hq : |q| ≤ 16) : Real.exp q ≤ ((expHi q : ℚ) : ℝ) := by
  unfold expHi
  rw [if_pos hq]
  exact (enclosed_at (quarter_le hq)).2.trans (cast_le_up _)

theorem le_expHi32 {q : ℚ} (hq : |q| ≤ 32) : Real.exp q ≤ ((expHi q : ℚ) : ℝ) := by
  unfold expHi
  split_ifs with h16
  · exact (enclosed_at (quarter_le h16)).2.trans (cast_le_up _)
  · exact (enclosed_at (fifth_le hq)).2.trans (cast_le_up _)

theorem expLo_nonneg (q : ℚ) : 0 ≤ expLo q := by
  unfold expLo
  split_ifs
  · exact down_nonneg (pow_nonneg (down_nonneg (le_max_left _ _)) _)
  · exact down_nonneg (pow_nonneg (down_nonneg (le_max_left _ _)) _)
  · exact le_rfl

/-! ## A softmax weight, enclosed -/

theorem div_sum_lower {m : ℕ} (x l u : Fin m → ℝ) (k : Fin m) (hl0 : ∀ i, 0 ≤ l i) (hl : ∀ i, l i ≤ x i)
    (hu : ∀ i, x i ≤ u i) (hx : ∀ i, 0 < x i) :
    l k / (l k + ∑ i ∈ univ.erase k, u i) ≤ x k / ∑ i, x i := by
  rw [← add_sum_erase univ x (mem_univ k)]
  have hS : 0 ≤ ∑ i ∈ univ.erase k, x i := sum_nonneg fun i _ => (hx i).le
  have hSU : ∑ i ∈ univ.erase k, x i ≤ ∑ i ∈ univ.erase k, u i := sum_le_sum fun i _ => hu i
  have hxk := hx k
  rcases (add_nonneg (hl0 k) (hS.trans hSU)).eq_or_lt with h | h
  · rw [← h, div_zero]
    exact div_nonneg hxk.le (by linarith)
  · rw [div_le_div_iff₀ h (by linarith)]
    nlinarith [mul_le_mul_of_nonneg_left hSU hxk.le, mul_le_mul_of_nonneg_right (hl k) hS]

theorem div_sum_upper {m : ℕ} (x l u : Fin m → ℝ) (k : Fin m) (hl0 : ∀ i, 0 ≤ l i) (hl : ∀ i, l i ≤ x i)
    (hu : ∀ i, x i ≤ u i) (hx : ∀ i, 0 < x i) :
    x k / ∑ i, x i ≤ u k / (u k + ∑ i ∈ univ.erase k, l i) := by
  rw [← add_sum_erase univ x (mem_univ k)]
  have hL : 0 ≤ ∑ i ∈ univ.erase k, l i := sum_nonneg fun i _ => hl0 i
  have hLS : ∑ i ∈ univ.erase k, l i ≤ ∑ i ∈ univ.erase k, x i := sum_le_sum fun i _ => hl i
  have hxk := hx k
  have huk : 0 < u k := hxk.trans_le (hu k)
  rw [div_le_div_iff₀ (by linarith) (by linarith)]
  nlinarith [mul_le_mul_of_nonneg_right (hu k) hL, mul_le_mul_of_nonneg_left hLS huk.le]

/-! ## Weighted sums, enclosed -/

/-- The lower end of `c * x` for `x ∈ [lo, hi]`. -/
def mulLo (c lo hi : ℚ) : ℚ := if 0 ≤ c then c * lo else c * hi

/-- The upper end of `c * x` for `x ∈ [lo, hi]`. -/
def mulHi (c lo hi : ℚ) : ℚ := if 0 ≤ c then c * hi else c * lo

theorem mul_mem {c lo hi : ℚ} {x : ℝ} (h1 : (lo : ℝ) ≤ x) (h2 : x ≤ hi) :
    ((mulLo c lo hi : ℚ) : ℝ) ≤ c * x ∧ c * x ≤ ((mulHi c lo hi : ℚ) : ℝ) := by
  unfold mulLo mulHi
  split_ifs with hc
  · have : (0 : ℝ) ≤ c := by exact_mod_cast hc
    push_cast
    exact ⟨mul_le_mul_of_nonneg_left h1 this, mul_le_mul_of_nonneg_left h2 this⟩
  · have : (c : ℝ) ≤ 0 := by exact_mod_cast (not_le.mp hc).le
    push_cast
    exact ⟨mul_le_mul_of_nonpos_left h2 this, mul_le_mul_of_nonpos_left h1 this⟩

theorem dot_mem {n : ℕ} (c lo hi : Fin n → ℚ) (x : Fin n → ℝ) (h1 : ∀ i, (lo i : ℝ) ≤ x i)
    (h2 : ∀ i, x i ≤ hi i) :
    ((∑ i, mulLo (c i) (lo i) (hi i) : ℚ) : ℝ) ≤ ∑ i, (c i : ℝ) * x i ∧
    ∑ i, (c i : ℝ) * x i ≤ ((∑ i, mulHi (c i) (lo i) (hi i) : ℚ) : ℝ) := by
  rw [cast_sum, cast_sum]
  exact ⟨sum_le_sum fun i _ => (mul_mem (h1 i) (h2 i)).1, sum_le_sum fun i _ => (mul_mem (h1 i) (h2 i)).2⟩

/-! ## The 2020 model, over the reals and over boxes -/

variable {P N : ℕ}

/-- The scores `β ξₖ · e`. -/
noncomputable def scores (β : ℚ) (ξ : Fin P → Fin N → ℚ) (e : Fin N → ℝ) (k : Fin P) : ℝ :=
  ∑ i, ((β * ξ k i : ℚ) : ℝ) * e i

/-- The softmax weights. -/
noncomputable def weights (β : ℚ) (ξ : Fin P → Fin N → ℚ) (e : Fin N → ℝ) (k : Fin P) : ℝ :=
  Real.exp (scores β ξ e k) / ∑ j, Real.exp (scores β ξ e j)

/-- One step of the 2020 model: `e' = Ξ softmax(β Ξᵀ e)`. -/
noncomputable def step (β : ℚ) (ξ : Fin P → Fin N → ℚ) (e : Fin N → ℝ) (i : Fin N) : ℝ :=
  ∑ k, (ξ k i : ℝ) * weights β ξ e k

/-- A box of states: a rational interval per coordinate. -/
structure Box (N : ℕ) where
  lo : Fin N → ℚ
  hi : Fin N → ℚ

/-- The state lies in the box. -/
def Box.Holds (b : Box N) (e : Fin N → ℝ) : Prop := ∀ i, (b.lo i : ℝ) ≤ e i ∧ e i ≤ (b.hi i : ℝ)

def scoreLo (β : ℚ) (ξ : Fin P → Fin N → ℚ) (b : Box N) (k : Fin P) : ℚ :=
  ∑ i, mulLo (β * ξ k i) (b.lo i) (b.hi i)

def scoreHi (β : ℚ) (ξ : Fin P → Fin N → ℚ) (b : Box N) (k : Fin P) : ℚ :=
  ∑ i, mulHi (β * ξ k i) (b.lo i) (b.hi i)

def wLo (β : ℚ) (ξ : Fin P → Fin N → ℚ) (b : Box N) (k : Fin P) : ℚ :=
  down (expLo (scoreLo β ξ b k) / (expLo (scoreLo β ξ b k) + ∑ j ∈ univ.erase k, expHi (scoreHi β ξ b j)))

def wHi (β : ℚ) (ξ : Fin P → Fin N → ℚ) (b : Box N) (k : Fin P) : ℚ :=
  up (expHi (scoreHi β ξ b k) / (expHi (scoreHi β ξ b k) + ∑ j ∈ univ.erase k, expLo (scoreLo β ξ b j)))

/-- One step of the model on boxes. -/
def stepBox (β : ℚ) (ξ : Fin P → Fin N → ℚ) (b : Box N) : Box N where
  lo i := down (∑ k, mulLo (ξ k i) (wLo β ξ b k) (wHi β ξ b k))
  hi i := up (∑ k, mulHi (ξ k i) (wLo β ξ b k) (wHi β ξ b k))

/-- Every upper score bound lies in `[-32, 32]`, where `expHi` is certified (16 until 14 Dec). -/
def Box.Bounded (β : ℚ) (ξ : Fin P → Fin N → ℚ) (b : Box N) : Prop := ∀ j, |scoreHi β ξ b j| ≤ 32

theorem weights_mem (β : ℚ) (ξ : Fin P → Fin N → ℚ) {b : Box N} (hb : b.Bounded β ξ) {e : Fin N → ℝ}
    (he : b.Holds e) (k : Fin P) :
    ((wLo β ξ b k : ℚ) : ℝ) ≤ weights β ξ e k ∧ weights β ξ e k ≤ ((wHi β ξ b k : ℚ) : ℝ) := by
  have hs : ∀ j, ((scoreLo β ξ b j : ℚ) : ℝ) ≤ scores β ξ e j ∧ scores β ξ e j ≤ ((scoreHi β ξ b j : ℚ) : ℝ) :=
    fun j => dot_mem (fun i => β * ξ j i) b.lo b.hi e (fun i => (he i).1) (fun i => (he i).2)
  set x : Fin P → ℝ := fun j => Real.exp (scores β ξ e j)
  set l : Fin P → ℝ := fun j => ((expLo (scoreLo β ξ b j) : ℚ) : ℝ)
  set u : Fin P → ℝ := fun j => ((expHi (scoreHi β ξ b j) : ℚ) : ℝ)
  have hl0 : ∀ j, 0 ≤ l j := fun j => by simp only [l]; exact_mod_cast expLo_nonneg _
  have hl : ∀ j, l j ≤ x j := fun j =>
    (expLo_le _).trans (Real.exp_le_exp.mpr (hs j).1)
  have hu : ∀ j, x j ≤ u j := fun j =>
    (Real.exp_le_exp.mpr (hs j).2).trans (le_expHi32 (hb j))
  have hx : ∀ j, 0 < x j := fun j => Real.exp_pos _
  have hw : weights β ξ e k = x k / ∑ j, x j := rfl
  rw [hw]
  constructor
  · refine (cast_down_le _).trans ?_
    have := div_sum_lower x l u k hl0 hl hu hx
    push_cast [cast_sum]
    exact this
  · refine le_trans ?_ (cast_le_up _)
    have := div_sum_upper x l u k hl0 hl hu hx
    push_cast [cast_sum]
    exact this

theorem step_mem (β : ℚ) (ξ : Fin P → Fin N → ℚ) {b : Box N} (hb : b.Bounded β ξ) {e : Fin N → ℝ}
    (he : b.Holds e) : (stepBox β ξ b).Holds (step β ξ e) := by
  intro i
  have h := dot_mem (fun k => ξ k i) (wLo β ξ b) (wHi β ξ b) (weights β ξ e)
    (fun k => (weights_mem β ξ hb he k).1) (fun k => (weights_mem β ξ hb he k).2)
  exact ⟨(cast_down_le _).trans h.1, h.2.trans (cast_le_up _)⟩

/-- `n` steps of the real model. -/
noncomputable def run (β : ℚ) (ξ : Fin P → Fin N → ℚ) : ℕ → (Fin N → ℝ) → (Fin N → ℝ)
  | 0, e => e
  | n + 1, e => run β ξ n (step β ξ e)

/-- A box mapped into itself by one certified step. -/
def Box.Invariant (β : ℚ) (ξ : Fin P → Fin N → ℚ) (b : Box N) : Prop :=
  b.Bounded β ξ ∧ ∀ i, b.lo i ≤ (stepBox β ξ b).lo i ∧ (stepBox β ξ b).hi i ≤ b.hi i

/-- An invariant box holds the real model for every number of steps. -/
theorem run_stays (β : ℚ) (ξ : Fin P → Fin N → ℚ) {b : Box N} (hb : b.Invariant β ξ) :
    ∀ (n : ℕ) {e : Fin N → ℝ}, b.Holds e → b.Holds (run β ξ n e)
  | 0, _, he => he
  | n + 1, e, he => by
    refine run_stays β ξ hb n ?_
    intro i
    have h := step_mem β ξ hb.1 he i
    have lo : ((b.lo i : ℚ) : ℝ) ≤ ((stepBox β ξ b).lo i : ℝ) := by exact_mod_cast (hb.2 i).1
    have hi : (((stepBox β ξ b).hi i : ℚ) : ℝ) ≤ (b.hi i : ℝ) := by exact_mod_cast (hb.2 i).2
    exact ⟨lo.trans h.1, h.2.trans hi⟩

/-! ## The benchmark's four patterns (`paper/proofs/SomaField.lean`), and the 2020 model run from fear -/

/-- Fear (startle), nostalgia, awe, entrainment, in the benchmark's order. -/
def patterns : Fin 4 → Fin 8 → ℚ :=
  ![![1, 0, 2/5, 3/10, 0, 0, 0, -3/5],
    ![0, 0, 0, 0, 3/5, 1, -2/5, -2/5],
    ![-1/2, 0, 0, 2/5, 0, 0, 1, 4/5],
    ![-3/10, 1, 0, 1/2, 0, 0, 0, 0]]

/-- The benchmark's inverse temperature. -/
def beta : ℚ := 8

/-- Everything within `1/1000` of the fear pattern. -/
def fearBall : Box 8 := ⟨fun i => patterns 0 i - 1 / 1000, fun i => patterns 0 i + 1 / 1000⟩

instance : Decidable (fearBall.Invariant beta patterns) := by
  unfold Box.Invariant Box.Bounded; infer_instance

#eval (List.finRange 8).map fun i =>
  ((stepBox beta patterns fearBall).lo i - patterns 0 i, (stepBox beta patterns fearBall).hi i - patterns 0 i)

theorem fear_invariant : fearBall.Invariant beta patterns := by decide +kernel

/-- Started in fear, the real 2020 model stays within `1/1000` of fear in every coordinate, at every step. -/
theorem fear_stays (n : ℕ) (i : Fin 8) :
    |run beta patterns n (fun j => (patterns 0 j : ℝ)) i - (patterns 0 i : ℝ)| ≤ 1 / 1000 := by
  have h := run_stays beta patterns fear_invariant n (e := fun j => (patterns 0 j : ℝ)) (fun j => by
    simp only [fearBall]; push_cast; constructor <;> linarith) i
  simp only [fearBall] at h
  push_cast at h
  rw [abs_sub_le_iff]
  constructor <;> linarith [h.1, h.2]

def cEnclosed : Claim where
  id := "CertifiedSoftmax.step-enclosed"
  text := "One step of the 2020 model (softmax retrieval over stored patterns), computed over the rationals with \
    certified exponentials and outward rounding, encloses the real model's step: if the real state lies in a box whose \
    scores stay in [-16, 16], its next state lies in the computed box."
  statement := ∀ (β : ℚ) (ξ : Fin 4 → Fin 8 → ℚ) (b : Box 8), b.Bounded β ξ → ∀ e, b.Holds e →
    (stepBox β ξ b).Holds (step β ξ e)

instance : Witness cEnclosed := .of fun β ξ _ hb _ he => step_mem β ξ hb he

def cFearStays : Claim where
  id := "CertifiedSoftmax.fear-stays"
  text := "The benchmark's 2020 model (inverse temperature 8, the four stored patterns), started in fear, stays \
    within 1/1000 of fear in every coordinate at every step: it cannot reach awe, decided by the kernel."
  statement := ∀ (n : ℕ) (i : Fin 8),
    |run beta patterns n (fun j => (patterns 0 j : ℝ)) i - (patterns 0 i : ℝ)| ≤ 1 / 1000

instance : Witness cFearStays := .of fear_stays

def claims : List Claim := [cEnclosed, cFearStays]


end TTLib.Theories.CertifiedSoftmax
