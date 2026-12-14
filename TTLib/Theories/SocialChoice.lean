/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Tactic.FinCases
import Mathlib.Data.Fin.VecNotation
import Mathlib.Algebra.BigOperators.Fin
import TTLib.Core.Claims

/-!
# Social choice over landscapes: which of Arrow's conditions the landscape view drops (ISS-176, the PPE volume)

Arrow's theorem [Arrow 1951]: with at least three alternatives, no rule taking every profile of individual orderings to
a social ordering satisfies unanimity (weak Pareto), independence of irrelevant alternatives (IIA) and
non-dictatorship. Its IIA is ordinal: the social ranking of `x` and `y` may depend only on how each person *ranks* `x`
and `y`. Machine-checked proofs exist outside the programme (Chih-Cheng Liang's `arrow`, Lean 4, Apache-2.0, Yu's
one-shot proof); TTLib does not yet import one (`cArrow` is open; the author's decision, ISS-176).

The programme reads a person's well-being as a landscape: an energy on the alternatives, lower better. A society that
adds its members' landscapes gets a social landscape, and so a social ordering. This module proves what that rule does
and what it costs. It is complete and transitive, satisfies Pareto, never lets one person dictate, and is independent
of irrelevant alternatives *in energies* (the comparison of `x` and `y` uses only everyone's energies at `x` and `y`).
It escapes Arrow by breaking Arrow's ordinal IIA: two profiles in which everyone ranks `x` and `y` the same way can be
ranked differently by society. The escape is Sen's [Sen 1970]: it uses cardinal, interpersonally comparable
well-being, information Arrow's framework forbids. So the landscape view does not refute Arrow; it moves the burden to
a premise about the world, that energies are comparable across people (`cComparable`, open).
-/

namespace TTLib.Theories.SocialChoice

open Finset

variable {n : ℕ} {α : Type}

/-- A profile: each of `n` people's energy on the alternatives (lower is better). -/
abbrev Profile (n : ℕ) (α : Type) := Fin n → α → ℤ

/-- The social landscape: the members' energies added. -/
def social (E : Profile n α) (x : α) : ℤ := ∑ i, E i x

/-- Society weakly prefers `x` to `y`. -/
def SociallyWeak (E : Profile n α) (x y : α) : Prop := social E x ≤ social E y

/-- The social ordering is total and transitive (a social welfare *ordering*, as Arrow requires). -/
theorem social_total (E : Profile n α) (x y : α) : SociallyWeak E x y ∨ SociallyWeak E y x :=
  le_total _ _

theorem social_trans (E : Profile n α) (x y z : α) :
    SociallyWeak E x y → SociallyWeak E y z → SociallyWeak E x z :=
  le_trans

/-- Weak Pareto: if everyone strictly prefers `x` to `y`, so does society. -/
theorem social_pareto (E : Profile n α) (x y : α) (hn : 0 < n) (h : ∀ i, E i x < E i y) :
    social E x < social E y :=
  Finset.sum_lt_sum_of_nonempty ⟨⟨0, hn⟩, Finset.mem_univ _⟩ fun i _ => h i

/-- Independence in energies: society's comparison of `x` and `y` uses only everyone's energies at `x` and `y`. -/
theorem social_iia_cardinal (E F : Profile n α) (x y : α) (hx : ∀ i, E i x = F i x) (hy : ∀ i, E i y = F i y) :
    (SociallyWeak E x y ↔ SociallyWeak F x y) := by
  unfold SociallyWeak social
  rw [Finset.sum_congr rfl fun i _ => hx i, Finset.sum_congr rfl fun i _ => hy i]

/-- The information the sum uses is cardinal unit comparability: the social ordering survives one common positive
rescaling and shift of everyone's energies. -/
theorem social_cuc (E : Profile n α) (a b : ℤ) (ha : 0 < a) (x y : α) :
    SociallyWeak (fun i z => a * E i z + b) x y ↔ SociallyWeak E x y := by
  unfold SociallyWeak social
  simp only [Finset.sum_add_distrib, ← Finset.mul_sum]
  constructor
  · intro h; exact le_of_mul_le_mul_left ((add_le_add_iff_right _).mp h) ha
  · intro h; exact (add_le_add_iff_right _).mpr (mul_le_mul_of_nonneg_left h ha.le)

/-- Levels need not be comparable: the social ordering survives shifting each person's energies by their own
constant. Only the size of each person's differences enters, so the comparison the sum needs is of units, not levels. -/
theorem social_shift (E : Profile n α) (b : Fin n → ℤ) (x y : α) :
    SociallyWeak (fun i z => E i z + b i) x y ↔ SociallyWeak E x y := by
  unfold SociallyWeak social
  simp only [Finset.sum_add_distrib]
  exact add_le_add_iff_right _

/-- Two people, alternatives `x = 0`, `y = 1`. Person 0 prefers `x` by a little in `P`, by a lot in `Q`; person 1
prefers `y` by the same amount in both. Everyone ranks `x` and `y` the same way in `P` and in `Q`. -/
def P : Profile 2 (Fin 2) := ![![(0 : ℤ), 1], ![3, 0]]
def Q : Profile 2 (Fin 2) := ![![(0 : ℤ), 5], ![3, 0]]

/-- Arrow's ordinal IIA fails: the same rankings, opposite social verdicts. -/
theorem social_not_ordinal_iia :
    (∀ i, (P i 0 < P i 1 ↔ Q i 0 < Q i 1) ∧ (P i 1 < P i 0 ↔ Q i 1 < Q i 0)) ∧
      social P 1 < social P 0 ∧ social Q 0 < social Q 1 := by
  refine ⟨?_, ?_, ?_⟩ <;> simp [social, P, Q, Fin.forall_fin_two, Fin.sum_univ_two]

/-- For three people, a profile in which person `k` strictly prefers `x = 0` and society strictly prefers `y = 1`. -/
def against (k : Fin 3) : Profile 3 (Fin 2) := fun i => if i = k then ![(0 : ℤ), 1] else ![2, 0]

/-- Non-dictatorship: no one's strict preference always decides. -/
theorem social_no_dictator :
    ∀ k : Fin 3, against k k 0 < against k k 1 ∧ social (against k) 1 < social (against k) 0 := by
  intro k
  fin_cases k <;> simp [against, social, Fin.sum_univ_three]

def cOrdering : Claim where
  id := "SocialChoice.landscape-sum-ordering"
  text := "Adding the members' energy landscapes gives a social ordering that is total and transitive, satisfies weak \
    Pareto, and is independent of irrelevant alternatives in energies."
  statement := ∀ (m : ℕ) (E F : Profile m (Fin 3)) (x y z : Fin 3),
    (SociallyWeak E x y ∨ SociallyWeak E y x) ∧
    (SociallyWeak E x y → SociallyWeak E y z → SociallyWeak E x z) ∧
    (0 < m → (∀ i, E i x < E i y) → social E x < social E y) ∧
    ((∀ i, E i x = F i x) → (∀ i, E i y = F i y) → (SociallyWeak E x y ↔ SociallyWeak F x y))

instance : Witness cOrdering := .of fun _ E F x y z =>
  ⟨social_total E x y, social_trans E x y z, fun hn h => social_pareto E x y hn h,
    fun hx hy => social_iia_cardinal E F x y hx hy⟩

def cNoDictator : Claim where
  id := "SocialChoice.landscape-sum-no-dictator"
  text := "Among three people, the summed landscape lets no one dictate: for each person, a profile where they prefer \
    x and society prefers y."
  statement := ∀ k : Fin 3, against k k 0 < against k k 1 ∧ social (against k) 1 < social (against k) 0

instance : Witness cNoDictator := .of social_no_dictator

def cDropsOrdinalIIA : Claim where
  id := "SocialChoice.landscape-sum-drops-ordinal-iia"
  text := "The summed landscape breaks Arrow's ordinal independence: two profiles where everyone ranks x and y alike, \
    ranked oppositely by society. The landscape view escapes Arrow only by using cardinal, comparable well-being."
  statement := (∀ i, (P i 0 < P i 1 ↔ Q i 0 < Q i 1) ∧ (P i 1 < P i 0 ↔ Q i 1 < Q i 0)) ∧
      social P 1 < social P 0 ∧ social Q 0 < social Q 1

instance : Witness cDropsOrdinalIIA := .of social_not_ordinal_iia

/-- Arrow's theorem, proved outside the programme (Lean 4, Apache-2.0); not imported into TTLib yet. -/
opaque arrowTheorem : Prop

def cArrow : Claim where
  id := "SocialChoice.arrow"
  text := "Arrow's theorem: with three or more alternatives, no social welfare function satisfies unanimity, ordinal \
    independence of irrelevant alternatives and non-dictatorship. Machine-checked outside TTLib (Liang, `arrow`); open \
    here until TTLib imports a proof."
  statement := arrowTheorem

/-- The premise the escape rests on: that people's well-being energies are comparable in one unit. -/
opaque energiesComparable : Prop

def cComparable : Claim where
  id := "SocialChoice.energies-comparable"
  text := "Premise: people's well-being landscapes can be measured in one unit and added. Open: the model records no \
    such measurement, and Arrow's framework forbids assuming it."
  statement := energiesComparable

def cCUC : Claim where
  id := "SocialChoice.landscape-sum-cuc"
  text := "The summed landscape's verdicts survive one common positive rescaling and shift of everyone's energies \
    (cardinal unit comparability), and, by the ordinal-independence counterexample, not one person's alone."
  statement := ∀ (m : ℕ) (E : Profile m (Fin 3)) (a b : ℤ), 0 < a → ∀ x y : Fin 3,
    (SociallyWeak (fun i z => a * E i z + b) x y ↔ SociallyWeak E x y)

instance : Witness cCUC := .of fun _ E a b ha x y => social_cuc E a b ha x y

def cLevels : Claim where
  id := "SocialChoice.landscape-sum-levels-free"
  text := "The summed landscape's verdicts survive shifting each person's energies by their own constant: it needs \
    people's differences in a common unit, not their levels."
  statement := ∀ (n : ℕ) (α : Type) (E : Profile n α) (b : Fin n → ℤ) (x y : α),
    SociallyWeak (fun i z => E i z + b i) x y ↔ SociallyWeak E x y

instance : Witness cLevels := .of fun _ _ E b x y => social_shift E b x y

def claims : List Claim := [cOrdering, cNoDictator, cDropsOrdinalIIA, cCUC, cLevels, cArrow, cComparable]

end TTLib.Theories.SocialChoice
