/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTheory.Reading
import Mathlib.Data.Nat.Choose.Basic

/-!
# M-theory as a web, and the map from [T]-Theory

The author, 1 Dec 2026: "we say that t-t is isomorphic to m-theory, is that still true? and better, can we re-model
m-t using this approach for m-t as well ... then we might find it easier to build up our m-t model". The isomorphism
proved so far (`somaField_iso_mtheory`, P11.eq5-7) is a type-level round trip of the eleven dimensions,
M₁₁ = M₄ × P₃ × L₁ × C₃ ≅ M₄ × X₇; the books' ledger already says it is not by itself a physical equivalence. Here
M-theory is modelled as T-Theory now is: a family of theories joined by arrows (Witten 1995; Hořava and Witten 1996;
Polchinski, String Theory, vol. 2): M-theory in eleven dimensions; on a circle, type IIA; on an interval (the orbifold
S¹/ℤ₂), the heterotic E₈ × E₈; and the ten-dimensional ones joined by T- and S-duality. Proved: the dimensions along
the arrows; the Kaluza-Klein split of the fields on a circle (a metric into a metric, a vector and a scalar; a p-form
into a p-form and a (p-1)-form, Pascal's rule), for every dimension; the on-shell count, 44 + 84 = 128 bosons (matched
by the gravitino's 128 fermions: supersymmetry, sourced, not proved here). And the map from T-Theory, with what it
keeps and what it does not: the dimensions (4 + 3 + 1 + 3 = 11), the limbic axis as the interval (without it, 10, the
heterotic theory's), the metric (T-Theory's tensor floors, `Reading.floorRank`); not the 3-form, not the gravitino,
not supersymmetry. Those three are the gap, and the bait.
-/

namespace TTheory.MTheoryWeb

open TTheory

/-- The theories of the web. -/
inductive Theory where
  | m11 | iia | iib | typeI | heteroticE8 | heteroticSO32
  deriving DecidableEq, Repr

def dim : Theory → ℕ
  | .m11 => 11
  | _ => 10

/-- The web's arrows: the two from eleven dimensions, and the dualities among the ten. -/
inductive Arrow : Theory → Theory → Type where
  /-- M-theory on a circle is type IIA (Witten 1995). -/
  | circle : Arrow .m11 .iia
  /-- M-theory on an interval, S¹/ℤ₂, is the heterotic E₈ × E₈ (Hořava and Witten 1996). -/
  | interval : Arrow .m11 .heteroticE8
  /-- T-duality: IIA and IIB; the two heterotic theories. -/
  | tAB : Arrow .iia .iib
  | tHet : Arrow .heteroticE8 .heteroticSO32
  /-- S-duality: IIB with itself; type I and the heterotic SO(32). -/
  | sIIB : Arrow .iib .iib
  | sIHet : Arrow .typeI .heteroticSO32

/-- An arrow from eleven dimensions loses one; a duality keeps ten. -/
theorem arrow_dims : ∀ {a b : Theory}, Arrow a b → dim b = (if a = .m11 then dim a - 1 else dim a)
  | _, _, .circle | _, _, .interval | _, _, .tAB | _, _, .tHet | _, _, .sIIB | _, _, .sIHet => rfl

/-- A symmetric rank-2 tensor's components in `D` dimensions, doubled: `D(D+1)`. -/
def metric2 (D : ℕ) : ℕ := D * (D + 1)

/-- Kaluza-Klein on a circle: a metric in `D+1` dimensions is a metric, a vector and a scalar in `D` (doubled counts). -/
theorem kk_metric (D : ℕ) : metric2 (D + 1) = metric2 D + 2 * D + 2 := by
  unfold metric2; ring

/-- Kaluza-Klein on a circle: a p-form in `D+1` dimensions is a p-form and a (p-1)-form in `D` (Pascal's rule). -/
theorem kk_form (D p : ℕ) : (D + 1).choose (p + 1) = D.choose (p + 1) + D.choose p := by
  rw [Nat.choose_succ_succ, add_comm]

/-- From eleven to ten: the metric's 66 components are 55 + 10 + 1; the 3-form's 165 are 120 + 45. -/
theorem eleven_to_ten : metric2 11 / 2 = 66 ∧ metric2 10 / 2 = 55 ∧ (11 : ℕ).choose 3 = 165 ∧
    (10 : ℕ).choose 3 = 120 ∧ (10 : ℕ).choose 2 = 45 ∧ 66 = 55 + 10 + 1 ∧ 165 = 120 + 45 := by decide

/-- The on-shell count in eleven dimensions: the graviton's D(D-3)/2 = 44 and the 3-form's C(9, 3) = 84, 128 bosons. -/
theorem bosons : 11 * (11 - 3) / 2 = 44 ∧ (9 : ℕ).choose 3 = 84 ∧ 44 + 84 = 128 := by decide

/-- T-Theory's eleven: spacetime 4, the field 3, the limbic axis 1, the mind 3. -/
def tDims : List ℕ := [4, 3, 1, 3]

/-- M-theory's fields in eleven dimensions. -/
inductive MField where
  | metric | threeForm | gravitino
  deriving DecidableEq, Repr

/-- Which of M-theory's fields T-Theory's model carries: the metric, as its tensor floors (gravity's: the metric's
    perturbation); no 3-form, no gravitino (no floor has such a field). -/
def carried : MField → Bool
  | .metric => TTheory.Reading.floors.any (TTheory.Reading.floorRank · = .tensor)
  | .threeForm => false
  | .gravitino => false

/-- The map from T-Theory: the dimensions agree; without the limbic axis, ten, the heterotic theory's (the interval
    arrow); the metric is carried; the 3-form and the gravitino are not. -/
theorem t_to_m : tDims.sum = dim .m11 ∧ (tDims.sum - 1 = dim .heteroticE8) ∧ carried .metric = true ∧
    carried .threeForm = false ∧ carried .gravitino = false := by decide

def cArrows : Claim where
  id := "MTheoryWeb.arrows"
  text := "M-theory's web: on a circle IIA, on an interval the heterotic E8 x E8 (each one dimension fewer), the \
    ten-dimensional theories joined by T- and S-duality (each keeping ten)."
  statement := ∀ {a b : Theory}, Arrow a b → dim b = (if a = .m11 then dim a - 1 else dim a)

instance : Witness cArrows := .of arrow_dims

def cKK : Claim where
  id := "MTheoryWeb.kaluza-klein"
  text := "On a circle a metric in D+1 dimensions is a metric, a vector and a scalar in D, and a p-form a p-form and a \
    (p-1)-form; from eleven to ten, 66 = 55 + 10 + 1 and 165 = 120 + 45."
  statement := (∀ D, metric2 (D + 1) = metric2 D + 2 * D + 2) ∧ (∀ D p, (D + 1).choose (p + 1) = D.choose (p + 1) + D.choose p) ∧
    (metric2 11 / 2 = 66 ∧ metric2 10 / 2 = 55 ∧ (11 : ℕ).choose 3 = 165 ∧ (10 : ℕ).choose 3 = 120 ∧ (10 : ℕ).choose 2 = 45 ∧
      66 = 55 + 10 + 1 ∧ 165 = 120 + 45)

instance : Witness cKK := .of ⟨kk_metric, kk_form, eleven_to_ten⟩

def cBosons : Claim where
  id := "MTheoryWeb.bosons"
  text := "In eleven dimensions the graviton carries 44 states and the 3-form 84: 128 bosons (the gravitino's 128 \
    fermions match them: supersymmetry, sourced, not proved here)."
  statement := 11 * (11 - 3) / 2 = 44 ∧ (9 : ℕ).choose 3 = 84 ∧ 44 + 84 = 128

instance : Witness cBosons := .of bosons

def cMap : Claim where
  id := "MTheoryWeb.t-to-m"
  text := "From T-Theory to M-theory: the dimensions agree (4 + 3 + 1 + 3 = 11); without the limbic axis ten remain, \
    the heterotic theory's (the interval: L1 as Horava-Witten's); the metric is carried (the tensor floors); the 3-form \
    and the gravitino are not: an isomorphism of the dimensions, not of the fields."
  statement := tDims.sum = dim .m11 ∧ (tDims.sum - 1 = dim .heteroticE8) ∧ carried .metric = true ∧
    carried .threeForm = false ∧ carried .gravitino = false

instance : Witness cMap := .of t_to_m

/-- The full field isomorphism, open: T-Theory carrying M-theory's 3-form and gravitino (and so supersymmetry). The
    bait: which floor's field would they be? -/
opaque fieldsIsomorphic : Prop

def cFields : Claim where
  id := "MTheoryWeb.fields-isomorphic"
  text := "T-Theory and M-theory are isomorphic as theories of fields (the 3-form, the gravitino, supersymmetry \
    carried): open, the gap the map shows."
  statement := fieldsIsomorphic

/-- The web's claims. -/
def claims : List Claim := [cArrows, cKK, cBosons, cMap, cFields]

#status claims

end TTheory.MTheoryWeb
