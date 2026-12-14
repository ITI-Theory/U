/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.Proportionality

/-!
# Proportionality on two axes: the partial-order socket (ISS-141; ISS-176, the Law volume)

`TTLib.Theories.Proportionality` takes seriousness as one number. The Sentencing Council's guidelines for England and
Wales judge it on two axes, harm and culpability, and so order offences only partly: a cell is no more serious than
another when it is no more serious on both axes. Here a guideline is a grid `f h c`, the starting point at harm step `h`
and culpability step `c`, both counted down from the most serious (0), inside an `m × n` rectangle.

Three results.

* `rank_of_axes`: rank-ordering on the partial order is decided by the steps along each axis, the check the Law volume
  ran on six grids. The axis-by-axis judge was faithful to the theory.
* `tradeoff_free`: rank-ordering leaves the exchange rate between harm and culpability free. Two grids, both strictly
  rank-ordered, rank the same pair of incomparable cells oppositely. Like the scale's anchoring, the trade-off is a
  choice the theory does not make.
* `sum_rank`: a grid obeying the exchange law (one step down in harm lowers the starting point exactly as one step down
  in culpability does) and stepping down along both axes is one-dimensional: it is rank-ordered by the sum of the two
  steps, a total order, and so plugs into the original socket.
-/

namespace TTLib.Theories.Proportionality.TwoAxis

/-- A guideline grid: `f h c` is the starting point's severity at harm step `h` and culpability step `c`, each counted
down from the most serious. -/
abbrev Grid := ℕ → ℕ → ℕ

/-- Rank-ordering on the two-axis order, read with `≤`: inside the `m × n` grid, a cell no more serious on both axes is
never punished more. -/
def RankOrdered (m n : ℕ) (f : Grid) : Prop :=
  ∀ h c h' c', h' < m → c' < n → h ≤ h' → c ≤ c' → f h' c' ≤ f h c

/-- The adjacent checks along each axis: one step down in harm, or in culpability, never raises the starting point. -/
def Axes (m n : ℕ) (f : Grid) : Prop :=
  (∀ h c, h + 1 < m → c < n → f (h + 1) c ≤ f h c) ∧ (∀ h c, h < m → c + 1 < n → f h (c + 1) ≤ f h c)

/-- The exchange law: one step down in harm lowers the starting point exactly as one step down in culpability does. -/
def Exchange (m n : ℕ) (f : Grid) : Prop :=
  ∀ h c, h + 1 < m → c + 1 < n → f (h + 1) c = f h (c + 1)

private theorem harm_chain {m n : ℕ} {f : Grid} (ha : Axes m n f) {c : ℕ} (hc : c < n) :
    ∀ k h, h + k < m → f (h + k) c ≤ f h c := by
  intro k
  induction k with
  | zero => intro h _; exact Nat.le_refl _
  | succ k ih =>
    intro h hk
    have h1 : f (h + k + 1) c ≤ f (h + k) c := ha.1 (h + k) c (by omega) hc
    exact Nat.le_trans (by simpa [Nat.add_assoc] using h1) (ih h (by omega))

private theorem culp_chain {m n : ℕ} {f : Grid} (ha : Axes m n f) {h : ℕ} (hh : h < m) :
    ∀ k c, c + k < n → f h (c + k) ≤ f h c := by
  intro k
  induction k with
  | zero => intro c _; exact Nat.le_refl _
  | succ k ih =>
    intro c hk
    have h1 : f h (c + k + 1) ≤ f h (c + k) := ha.2 h (c + k) hh (by omega)
    exact Nat.le_trans (by simpa [Nat.add_assoc] using h1) (ih c (by omega))

/-- The axis-by-axis checks decide rank-ordering on the two-axis order. -/
theorem rank_of_axes {m n : ℕ} {f : Grid} (ha : Axes m n f) : RankOrdered m n f := by
  intro h c h' c' hm hn hh hc
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hh
  obtain ⟨j, rfl⟩ := Nat.exists_eq_add_of_le hc
  exact Nat.le_trans (culp_chain ha (by omega) j c hn) (harm_chain ha (by omega) k h hm)

/-- Strict rank-ordering on a 2 × 2 grid: every step down on either axis strictly lowers the starting point. -/
def Strict22 (f : Grid) : Prop :=
  f 1 0 < f 0 0 ∧ f 0 1 < f 0 0 ∧ f 1 1 < f 1 0 ∧ f 1 1 < f 0 1

/-- Harm weighs more: one step down in culpability costs less than one step down in harm. -/
def harmHeavy : Grid := fun h c => [[4, 3], [2, 1]].getD h [] |>.getD c 0

/-- Culpability weighs more. -/
def culpHeavy : Grid := fun h c => [[4, 2], [3, 1]].getD h [] |>.getD c 0

/-- Rank-ordering, even read strictly, leaves the exchange rate between harm and culpability free: two strictly
rank-ordered grids rank the incomparable cells (one step down in harm; one step down in culpability) oppositely. -/
theorem tradeoff_free :
    Strict22 harmHeavy ∧ Strict22 culpHeavy ∧ harmHeavy 1 0 < harmHeavy 0 1 ∧ culpHeavy 0 1 < culpHeavy 1 0 := by
  unfold Strict22; decide +kernel

private theorem shift {m n : ℕ} {f : Grid} (he : Exchange m n f) :
    ∀ k h c, k ≤ h → h < m → c + k < n → f h c = f (h - k) (c + k) := by
  intro k
  induction k with
  | zero => intro h c _ _ _; rfl
  | succ k ih =>
    intro h c hk hm hn
    rw [ih h c (by omega) hm (by omega)]
    have e := he (h - (k + 1)) (c + k) (by omega) (by omega)
    have h1 : h - (k + 1) + 1 = h - k := by omega
    rw [h1] at e
    rw [e, Nat.add_assoc]

/-- The grid read along its spine: the first row as far as the last culpability step, then down the last column. -/
def spine (n : ℕ) (f : Grid) (s : ℕ) : ℕ := f (s - min s (n - 1)) (min s (n - 1))

private theorem on_spine {m n : ℕ} {f : Grid} (he : Exchange m n f) {h c : ℕ} (hm : h < m) (hn : c < n) :
    f h c = spine n f (h + c) := by
  unfold spine
  have k_le : min (h + c) (n - 1) - c ≤ h := by omega
  have := shift he (min (h + c) (n - 1) - c) h c k_le hm (by omega)
  rw [this]
  congr 1 <;> omega

private theorem spine_step {m n : ℕ} {f : Grid} (ha : Axes m n f) {s : ℕ} (hs : s + 1 ≤ (m - 1) + (n - 1))
    (hm : 0 < m) (hn : 0 < n) : spine n f (s + 1) ≤ spine n f s := by
  unfold spine
  by_cases h : s + 1 ≤ n - 1
  · have e1 : min (s + 1) (n - 1) = s + 1 := by omega
    have e2 : min s (n - 1) = s := by omega
    rw [e1, e2, Nat.sub_self, Nat.sub_self]
    exact ha.2 0 s hm (by omega)
  · have e1 : min (s + 1) (n - 1) = n - 1 := by omega
    have e2 : min s (n - 1) = n - 1 := by omega
    rw [e1, e2]
    have e3 : s + 1 - (n - 1) = s - (n - 1) + 1 := by omega
    rw [e3]
    exact ha.1 _ _ (by omega) (by omega)

private theorem spine_chain {m n : ℕ} {f : Grid} (ha : Axes m n f) (hm : 0 < m) (hn : 0 < n) :
    ∀ k s, s + k ≤ (m - 1) + (n - 1) → spine n f (s + k) ≤ spine n f s := by
  intro k
  induction k with
  | zero => intro s _; exact Nat.le_refl _
  | succ k ih =>
    intro s hk
    have := spine_step ha (s := s + k) (by omega) hm hn
    exact Nat.le_trans (by simpa [Nat.add_assoc] using this) (ih s (by omega))

/-- A grid that steps down along both axes and obeys the exchange law is one-dimensional: rank-ordered by the sum of
its two steps, a total order. It plugs into the original socket with seriousness `h + c`. -/
theorem sum_rank {m n : ℕ} {f : Grid} (ha : Axes m n f) (he : Exchange m n f) :
    ∀ h c h' c', h < m → c < n → h' < m → c' < n → h + c ≤ h' + c' → f h' c' ≤ f h c := by
  intro h c h' c' hm hn hm' hn' hs
  rw [on_spine he hm hn, on_spine he hm' hn']
  obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le hs
  rw [hk]
  exact spine_chain ha (by omega) (by omega) k (h + c) (by omega)

/-- The one-dimensional grid as a scale of the original socket: offences are cells, seriousness `(m - 1 - h) +
(n - 1 - c)` (larger is more serious), no record. -/
def asScale (m n : ℕ) (f : Grid) : Scale (Fin m × Fin n) Unit where
  seriousness x := (m - 1 - x.1.val) + (n - 1 - x.2.val)
  severity x _ := f x.1.val x.2.val

/-- So a grid obeying the exchange law is ordinally proportionate in von Hirsch's original, one-dimensional sense. -/
theorem exchange_ordinal {m n : ℕ} {f : Grid} (ha : Axes m n f) (he : Exchange m n f) :
    Ordinal (asScale m n f) := by
  intro a b _ hab
  simp only [asScale] at hab ⊢
  exact sum_rank ha he b.1.val b.2.val a.1.val a.2.val b.1.isLt b.2.isLt a.1.isLt a.2.isLt (by omega)

def cAxes : Claim where
  id := "Proportionality.axes-decide-grid"
  text := "On a two-axis seriousness (harm and culpability), rank-ordering is decided by the steps along each axis: the \
    axis-by-axis check of a guideline grid is faithful to the theory."
  statement := ∀ (m n : ℕ) (f : Grid), Axes m n f → RankOrdered m n f

instance : Witness cAxes := .of fun _ _ _ ha => rank_of_axes ha

def cTradeoff : Claim where
  id := "Proportionality.tradeoff-free"
  text := "Von Hirsch's rank-ordering, even read strictly, leaves the exchange rate between harm and culpability free: \
    two strictly rank-ordered grids can rank one step down in harm and one step down in culpability oppositely."
  statement := Strict22 harmHeavy ∧ Strict22 culpHeavy ∧ harmHeavy 1 0 < harmHeavy 0 1 ∧ culpHeavy 0 1 < culpHeavy 1 0

instance : Witness cTradeoff := .of tradeoff_free

def cExchange : Claim where
  id := "Proportionality.exchange-is-one-dimensional"
  text := "A guideline grid that steps down along both axes and obeys the exchange law (a step of harm worth exactly a \
    step of culpability) is ordinally proportionate in the one-dimensional sense, with seriousness the sum of the steps."
  statement := ∀ (m n : ℕ) (f : Grid), Axes m n f → Exchange m n f → Ordinal (asScale m n f)

instance : Witness cExchange := .of fun _ _ _ ha he => exchange_ordinal ha he

def claims : List Claim := [cAxes, cTradeoff, cExchange]

end TTLib.Theories.Proportionality.TwoAxis
