/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib
import Method
import TTLib.Chapters.Reading
import TTLib.Chapters.MTheoryWeb
import TTLib.Chapters.CompactSpace

/-!
# Fishing: M-theory's fields that T-Theory lacks (USC; ISS-126, ISS-141)

The map from T-Theory to M-theory (TTLib/Chapters/MTheoryWeb.lean, 1 Dec 2026) keeps the dimensions and the metric, not the
3-form and not the gravitino; the full isomorphism is open, and its two halves are the bait. Two catches:

**COID-C3-1, the 3-form.** Reduced to four dimensions, a 3-form gauge field has no propagating states (a p-form in D
dimensions carries C(D-2, p) on shell: C(2, 3) = 0) and its field strength has one component (C(4, 4) = 1); its field
equation makes that component constant, and its energy, non-negative, acts as a cosmological constant (Aurilia, Nicolai
and Townsend 1980; Brown and Teitelboim 1988). Reduced from M-theory, it is the flux Bousso and Polchinski (2000) used
for the vacuum energy. So the answer to "which floor's field would a 3-form be" is: no floor's field, but perhaps the
observable universe's vacuum energy (P21's Ω_Λ = 7/11, the vacuum amplitude). The cost, stated: many such fluxes give
Bousso and Polchinski's discretuum, the landscape (the author's 10^500 worry, the Rosetta notebook).

**COID-F-1, the fermions.** Every floor's field is bosonic (`Reading.floorRank`: scalar, vector, tensor, an internal
state); matter enters as the source, the -δ every floor obeys (`Reading.source_is_minus_delta`), as the electron's
current sources the photon in QED. M-theory pairs its 128 bosons with 128 fermions (44 + 84 = 8 × 16: supersymmetry);
T-Theory does not: it predicts no superpartners.
-/

namespace Fishing.MTheory

/-- A 3-form in four dimensions: 4 components, its field strength 1. -/
theorem form_components : (4 : ℕ).choose 3 = 4 ∧ (4 : ℕ).choose 4 = 1 := by decide

/-- On shell a p-form in D dimensions carries C(D-2, p): in four dimensions a 3-form carries none. -/
theorem no_propagating : (4 - 2 : ℕ).choose 3 = 0 := by decide

/-- The negative control: in eleven dimensions the 3-form carries 84. -/
theorem propagates_in_eleven : (11 - 2 : ℕ).choose 3 = 84 := by decide

/-- Its field equation leaves a component with zero derivative everywhere: a constant. -/
theorem constant_flux {f : ℝ → ℝ} (hf : Differentiable ℝ f) (h0 : ∀ x, deriv f x = 0) (x y : ℝ) : f x = f y :=
  is_const_of_deriv_eq_zero hf h0 x y

/-- Its energy density, c²/2, is never negative; quantised fluxes n q (Bousso and Polchinski) only raise it. -/
theorem flux_energy (Λ₀ q : ℝ) (n : ℤ) : 0 ≤ q ^ 2 / 2 ∧ Λ₀ ≤ Λ₀ + (n : ℝ) ^ 2 * q ^ 2 / 2 := by
  refine ⟨by positivity, ?_⟩
  have : 0 ≤ (n : ℝ) ^ 2 * q ^ 2 / 2 := by positivity
  linarith

/-- The 3-form catch as a row. -/
def row3form : Method.Row where
  id := "COID-C3-1"
  source := "M-theory's 3-form C₃ reduced to four dimensions (Aurilia, Nicolai and Townsend 1980; Brown and Teitelboim 1988; Bousso and Polchinski 2000)"
  target := "T-Theory's vacuum amplitude on the observable-universe floor (P21: Ω_Λ = 7/11)"
  signature := [(.operatorForm, "d⋆F₄ = 0 in four dimensions: the dual of F₄ is a constant"),
    (.poles, "no propagating states: no pole, a constant")]
  imported := "the 3-form, absent as a floor's field, as a constant vacuum energy: the observable universe's Λ"
  assumptions := [
    ⟨"in four dimensions a 3-form has 4 components and its field strength 1", .lean ``Fishing.MTheory.form_components⟩,
    ⟨"it carries no propagating states in four dimensions", .lean ``Fishing.MTheory.no_propagating⟩,
    ⟨"its field equation makes the field strength constant", .lean ``Fishing.MTheory.constant_flux⟩,
    ⟨"its energy is non-negative, and quantised fluxes raise it", .lean ``Fishing.MTheory.flux_energy⟩,
    ⟨"the constant flux's energy is a cosmological constant", .cited "Aurilia, Nicolai and Townsend 1980; Brown and Teitelboim 1988"⟩,
    ⟨"P21's 7/11 is the flux's share (the 7 compact dimensions carrying it)",
      .open_ "the bait: P21 counts dimensions; a flux on X₇ would have to give the same share. AUTHOR (answered: COID-C3-2, fr_share)"⟩,
    ⟨"one flux, not many (else the discretuum: the landscape)",
      .open_ "Bousso and Polchinski's many fluxes give ~10^500 vacua (the author's worry); T-Theory's single field would need one (answered: COID-C3-2, flux_integers)"⟩]
  prediction := "Λ is a constant set by a quantised flux; with one flux, Λ comes in steps of q²/2"
  disconfirmation := "a varying dark energy (w ≠ -1 measured), which a constant flux cannot give (rule 3)"
  negativeControl := ⟨"in eleven dimensions the 3-form propagates (84 states): there it is a field, not a constant",
    .lean ``Fishing.MTheory.propagates_in_eleven⟩

#guard row3form.wellFormed

/-- In eleven dimensions M-theory's bosons and fermions match: 44 + 84 = 8 × 16 (the gravitino's (D-3) × 16). -/
theorem susy_count : 11 * (11 - 3) / 2 + (11 - 2 : ℕ).choose 3 = (11 - 3) * 16 := by decide

/-- Every floor's field is bosonic: a scalar, a vector, a tensor, or an internal state. -/
theorem floors_bosonic : ∀ f ∈ TTLib.Chapters.Reading.floors,
    TTLib.Chapters.Reading.floorRank f = .scalar ∨ TTLib.Chapters.Reading.floorRank f = .vector ∨
      TTLib.Chapters.Reading.floorRank f = .tensor ∨ TTLib.Chapters.Reading.floorRank f = .internal := by decide

/-- The fermions catch as a row. -/
def rowFermions : Method.Row where
  id := "COID-F-1"
  source := "bosonic fields with fermionic sources (QED: the electron's current sources the photon; Peskin and Schroeder)"
  target := "T-Theory's floors: their fields (TTLib/Chapters/Reading.lean) and the source every floor obeys"
  signature := [(.operatorForm, "a bosonic field's operator with matter as its source, -δ"),
    (.symmetry, "no supersymmetry: nothing pairs a floor's field with a fermion")]
  imported := "fermions enter T-Theory as sources, not as fields; T-Theory is not supersymmetric"
  assumptions := [
    ⟨"every floor's field is bosonic", .lean ``Fishing.MTheory.floors_bosonic⟩,
    ⟨"every floor's source is -δ: where matter enters", .lean ``TTLib.Chapters.Reading.source_is_minus_delta⟩,
    ⟨"matter's sources are fermionic currents", .cited "Peskin and Schroeder, An Introduction to Quantum Field Theory (QED)"⟩,
    ⟨"where the gravitino would be, if T-Theory were to match M-theory's fields",
      .open_ "the bait: a fermionic partner for the tensor floors (gravity's), and supersymmetry with it (answered: COID-F-2, the gravitino truncated)"⟩]
  prediction := "no superpartners: T-Theory needs none"
  disconfirmation := "a requirement, from T-Theory's own claims, of a fermionic field on some floor (rule 1); or superpartners observed, if T-Theory were then to claim M-theory's fields"
  negativeControl := ⟨"M-theory, where bosons and fermions match: 44 + 84 = 8 × 16", .lean ``Fishing.MTheory.susy_count⟩

/-! ## The repair (1 Dec, after H-AL named COID-C3-1 the weakest point)

H-AL's three objections: P21's Λ is a condensate's trace, a flux's energy is quantised, how is one the other; what
selects one flux (the landscape); and the gravitino discarded. **COID-C3-2** answers the first two and states the
third objection that remains (de Sitter); **COID-F-2** answers the gravitino.

* **One constant, two readings.** In four dimensions the 3-form's field strength F₄ is a top form, Hodge dual to a
  0-form: one constant (C(4,4) = C(4,0) = 1). P21's condensate is that constant read as a scalar; the flux is the same
  constant read as a 4-form. The dictionary: P21's energy density k²Φ₀²/(8π) is the flux's c²/2 at c = kΦ₀/√(4π), and
  quantising the flux (c = nq: membranes, Brown and Teitelboim) quantises the condensate, Φ₀ = nq√(4π)/k.
* **The 7/11 from the flux.** In eleven dimensions F₄ along spacetime (Freund and Rubin 1980) stresses every axis with
  the same magnitude: T^M_M = F²/(2·4!) on spacetime's four, minus that on the other seven. So the seven compact axes
  carry 7/11 of the flux's stress: P21's count of dimensions is a count of the flux's stress (COID-COSMO-1's rule,
  "a dimension's share of 11 is its share of the energy density", for this field exactly). The spacetime entries are
  equal, so w = -1.
* **How many fluxes.** A flux needs a cycle to sit on: the Freund-Rubin flux one per top class of X₇ (b₇ = 1), internal
  fluxes one per 4-cycle (b₄). Bousso and Polchinski's landscape needs hundreds of fluxes; X₇ = S⁷ has b₄ = 0, one
  flux. Freund and Rubin need X₇ positively curved (Einstein; weak G₂, as S⁷ and the squashed S⁷), not Ricci-flat:
  the papers' compact G₂ holonomy (open in P11) is the other branch, with no flux along spacetime.
* **The interval (H-AL's correction, the same night).** The sources fix L₁ as Hořava and Witten's interval S¹/ℤ₂ (P11
  3.3, `LimbicTunnel`), not a circle: S³ × L₁ × S³ is then S³ × S³ up to homotopy (b₄ = 0, and no closed top class),
  and the flux along spacetime is odd under the interval's ℤ₂ (Hořava and Witten 1996): it cannot be one constant on
  L₁; its value is set by the walls' sources, which is where the de Sitter question points too. The sources give X₇
  three shapes (Lean's flat ℝ³ × ℝ × ℝ³, August; CY₃ × S¹/ℤ₂, the omnibus; compact G₂, open): the author chose
  CY₃ × S¹/ℤ₂ (1 Dec; TTLib/Chapters/CompactSpace.lean): h¹¹ flux integers, the 7/11 surviving the interval.
* **What fixes n.** Nothing yet: Brown and Teitelboim's membranes discharge the flux a step at a time; where the
  discharge stops is open.
* **What stays open, said plainly.** Freund and Rubin's solution of eleven-dimensional supergravity is anti-de Sitter
  (Λ₄ < 0); a positive Λ from a smooth compactification without sources is ruled out (Maldacena and Nuñez 2001).
  The flux's own energy is positive (`fr_vacuum`); the sign of the net Λ is the open question, and T-Theory's sources
  (-δ) are where to look.
-/

/-- Hodge duality counts: a p-form and an (n-p)-form in n dimensions have as many components. -/
theorem hodge_count {n p : ℕ} (h : p ≤ n) : n.choose (n - p) = n.choose p := Nat.choose_symm h

/-- In four dimensions F₄ is dual to a 0-form, one constant; in eleven, F₄ along spacetime is dual to a 7-form that
    fills X₇ once. -/
theorem dual_counts : (4 : ℕ).choose 4 = (4 : ℕ).choose 0 ∧ (11 : ℕ).choose 4 = (11 : ℕ).choose 7 ∧
    (11 : ℕ).choose 4 = 330 ∧ (7 : ℕ).choose 7 = 1 := by decide

/-- The dictionary: P21's vacuum energy k²Φ₀²/(8π) (ħ = c = 1, ρ = Λ/(8πG), Λ = k²Φ₀²G) is a flux's c²/2 at
    c = kΦ₀/√(4π). -/
theorem dictionary (k Φ₀ : ℝ) : (k * Φ₀ / Real.sqrt (4 * Real.pi)) ^ 2 / 2 = k ^ 2 * Φ₀ ^ 2 / (8 * Real.pi) := by
  have hπ : 0 < Real.pi := Real.pi_pos
  rw [div_pow, Real.sq_sqrt (by positivity)]
  field_simp
  ring

/-- Quantising the flux (c = nq) quantises the condensate: Φ₀ = nq√(4π)/k gives c = nq. -/
theorem quantised_amplitude (k q : ℝ) (n : ℤ) (hk : k ≠ 0) :
    k * ((n : ℝ) * q * Real.sqrt (4 * Real.pi) / k) / Real.sqrt (4 * Real.pi) = n * q := by
  have hs : Real.sqrt (4 * Real.pi) ≠ 0 := (Real.sqrt_pos.mpr (by positivity)).ne'
  field_simp

/-- Freund and Rubin's stress on one axis (mixed components, T^M_M = F_M···F^M···/(p-1)! - F²/(2 p!)): X = F²/p! on the
    axes the flux fills, 0 off them, less X/2 on every axis. -/
noncomputable def frStress (X : ℝ) (inFlux : Bool) : ℝ := (if inFlux then X else 0) - X / 2

/-- Every axis carries the same magnitude. -/
theorem fr_equal (X : ℝ) : |frStress X true| = |frStress X false| := by
  unfold frStress
  simp only [if_true, Bool.false_eq_true, if_false]
  rw [show X - X / 2 = -(0 - X / 2) by ring, abs_neg]

/-- On spacetime (X = -c²: one time axis among the four) the energy density is c²/2, never negative, and the pressure is
    its negative: w = -1. -/
theorem fr_vacuum (c : ℝ) : -frStress (-c ^ 2) true = c ^ 2 / 2 ∧ frStress (-c ^ 2) true = -(c ^ 2 / 2) ∧
    0 ≤ c ^ 2 / 2 := by
  unfold frStress
  simp only [if_true]
  exact ⟨by ring, by ring, by positivity⟩

/-- The seven compact axes carry 7/11 of the flux's stress: P21's share. -/
theorem fr_share (X : ℝ) (hX : X ≠ 0) :
    7 * |frStress X false| / (4 * |frStress X true| + 7 * |frStress X false|) = 7 / 11 := by
  rw [← fr_equal X]
  have h : frStress X true ≠ 0 := by
    unfold frStress
    simp only [if_true]
    intro h
    exact hX (by linarith)
  have ha : 0 < |frStress X true| := abs_pos.mpr h
  field_simp
  ring

/-- Betti numbers of a product: the Poincaré polynomials multiply (Künneth, over a field). -/
def kunneth (a b : List ℕ) : List ℕ :=
  (List.range (a.length + b.length - 1)).map fun k =>
    ((List.range (k + 1)).map fun i => a.getD i 0 * b.getD (k - i) 0).sum

def sphere3 : List ℕ := [1, 0, 0, 1]
def circle : List ℕ := [1, 1]
def sphere7 : List ℕ := [1, 0, 0, 0, 0, 0, 0, 1]
/-- The interval, contractible: as a point. -/
def interval : List ℕ := [1]

/-- S³ × S¹ × S³: Betti numbers 1, 1, 0, 2, 2, 0, 1, 1. -/
theorem x7_betti : kunneth (kunneth sphere3 circle) sphere3 = [1, 1, 0, 2, 2, 0, 1, 1] := by decide

/-- With L₁ the interval (the sources'), S³ × L₁ × S³ is S³ × S³ up to homotopy: b₄ = 0 and no closed top class. -/
theorem x7_interval_betti : kunneth (kunneth sphere3 interval) sphere3 = [1, 0, 0, 2, 0, 0, 1] ∧
    (kunneth (kunneth sphere3 interval) sphere3).getD 4 0 + (kunneth (kunneth sphere3 interval) sphere3).getD 7 0 = 0 := by
  decide

/-- The flux integers, b₄ + b₇: one on S⁷ (Freund and Rubin's), three on S³ × S¹ × S³ (a circle for L₁, against the
    sources); never the hundreds a landscape needs. -/
theorem flux_integers : sphere7.getD 4 0 + sphere7.getD 7 0 = 1 ∧
    (kunneth (kunneth sphere3 circle) sphere3).getD 4 0 + (kunneth (kunneth sphere3 circle) sphere3).getD 7 0 = 3 := by
  decide

/-- The repaired 3-form row. -/
def row3formRepair : Method.Row where
  id := "COID-C3-2"
  source := "the 4-form flux of eleven-dimensional supergravity along spacetime (Freund and Rubin 1980; Brown and Teitelboim 1988; Bousso and Polchinski 2000)"
  target := "P21's condensate on the observable-universe floor: Λ = k²Φ₀²/(M_Pl²c²), Ω_Λ = 7/11"
  signature := [(.operatorForm, "d⋆F₄ = 0: the dual of F₄ is one constant, the condensate's"),
    (.symmetry, "Hodge duality: a 4-form in four dimensions is a 0-form"),
    (.units, "c²/2 = k²Φ₀²/(8π): the flux's energy is P21's")]
  imported := "P21's condensate and the 3-form's flux are one constant read two ways; the flux's stress, equal on every axis, gives the seven compact axes 7/11; the number of fluxes is X₇'s Betti numbers, a few, not a landscape"
  assumptions := [
    ⟨"F₄ in four dimensions is dual to one constant", .lean ``Fishing.MTheory.dual_counts⟩,
    ⟨"P21's energy is the flux's at c = kΦ₀/√(4π)", .lean ``Fishing.MTheory.dictionary⟩,
    ⟨"a quantised flux quantises the condensate", .lean ``Fishing.MTheory.quantised_amplitude⟩,
    ⟨"the Freund-Rubin stress: F_M···F^M···/(p-1)! - F²/(2 p!) on each axis", .cited "Freund and Rubin 1980; Duff, Nilsson and Pope, Phys. Rep. 130 (1986)"⟩,
    ⟨"every axis carries the same magnitude", .lean ``Fishing.MTheory.fr_equal⟩,
    ⟨"its energy is positive and w = -1", .lean ``Fishing.MTheory.fr_vacuum⟩,
    ⟨"the seven compact axes carry 7/11", .lean ``Fishing.MTheory.fr_share⟩,
    ⟨"a flux per cycle: b₇ for Freund-Rubin's, b₄ for the internal ones", .cited "Bott and Tu (Poincaré duality, Künneth); Bousso and Polchinski 2000"⟩,
    ⟨"few flux integers on simple X₇", .lean ``Fishing.MTheory.flux_integers⟩,
    ⟨"with L₁ the interval, no closed top class and b₄ = 0 on S³ × L₁ × S³", .lean ``Fishing.MTheory.x7_interval_betti⟩,
    ⟨"the flux along spacetime is odd under the interval's ℤ₂", .cited "Hořava and Witten 1996 (C with no index along the interval is odd)"⟩,
    ⟨"Ω_Λ is the compact axes' share of the flux's stress",
      .open_ "interpretive: a share of the stress's magnitudes read as the share of the energy density (COID-COSMO-1's rule)"⟩,
    ⟨"X₇'s shape fits the flux",
      .assumed "the author's choice (1 Dec): X₇ = CY₃ × S¹/ℤ₂ (TTLib/Chapters/CompactSpace.lean): L₁ the interval, the flux along spacetime odd, set by the walls (CompactSpace.walls, open)"⟩,
    ⟨"on CY₃ the flux integers are h¹¹: one on the quintic, six on Tian and Yau's", .lean ``TTLib.Chapters.CompactSpace.counts⟩,
    ⟨"odd across the walls, the same stress: the 7/11 survives the interval", .lean ``TTLib.Chapters.CompactSpace.odd_flux_stress⟩,
    ⟨"what fixes the flux integer n",
      .open_ "Brown and Teitelboim's membranes discharge the flux a step at a time; where it stops is not derived"⟩,
    ⟨"the net four-dimensional Λ is positive",
      .open_ "Freund-Rubin alone is anti-de Sitter; Maldacena and Nuñez 2001 rule out de Sitter from smooth compactifications without sources; T-Theory's sources (-δ) are where to look"⟩]
  prediction := "Φ₀ comes in steps (nq√(4π)/k); w = -1 exactly; on the chosen CY₃, h¹¹ flux integers (one to six on the threefolds named), so no landscape"
  disconfirmation := "w ≠ -1 measured (rule 3); or X₇'s shape, once fixed, giving b₄ in the hundreds (rule 1)"
  negativeControl := ⟨"in eleven dimensions, on spacetime, the same flux's stress is equal on every axis whatever X is: no share favours the compact axes except their count",
    .lean ``Fishing.MTheory.fr_equal⟩

#guard row3formRepair.wellFormed

/-- Setting a field to zero solves an equation each of whose terms is at least linear in it: the shape of a consistent
    truncation. -/
theorem truncation_shape (g : ℝ → ℝ → ℝ) (b : ℝ) : (0 : ℝ) * g 0 b = 0 := zero_mul _

/-- The gravitino's place, as a row. -/
def rowGravitino : Method.Row where
  id := "COID-F-2"
  source := "eleven-dimensional supergravity's bosonic truncation (Cremmer, Julia and Scherk 1978)"
  target := "T-Theory's fields: the metric's floors and the vacuum's flux (TTLib/Chapters/MTheoryWeb.lean)"
  signature := [(.symmetry, "supersymmetry broken by truncation: the fermions set to zero"),
    (.operatorForm, "the fermions enter every fermion equation at least linearly, the boson equations at least quadratically")]
  imported := "the gravitino's place is zero: T-Theory is supergravity's bosonic sector, a consistent truncation"
  assumptions := [
    ⟨"T-Theory carries the metric (floors) and the 3-form (the vacuum); the gravitino is truncated", .lean ``TTLib.Chapters.MTheoryWeb.bosonic_sector⟩,
    ⟨"setting a field to zero solves an equation at least linear in it", .lean ``Fishing.MTheory.truncation_shape⟩,
    ⟨"the fermions appear so in eleven-dimensional supergravity, so the bosonic truncation is consistent", .cited "Cremmer, Julia and Scherk 1978; Duff, Nilsson and Pope 1986"⟩,
    ⟨"matter's fermions are sources, -δ", .lean ``TTLib.Chapters.Reading.source_is_minus_delta⟩]
  prediction := "no superpartners and no gravitino at any scale; the full field isomorphism with M-theory is not claimed"
  disconfirmation := "a T-Theory claim that needs the gravitino's states (rule 1); or a fermion condensate needed for the vacuum (rule 1)"
  negativeControl := ⟨"full supergravity, where the 128 fermions match the 128 bosons", .lean ``Fishing.MTheory.susy_count⟩

#guard rowGravitino.wellFormed

end Fishing.MTheory

#guard Fishing.MTheory.rowFermions.wellFormed

#print axioms Fishing.MTheory.constant_flux
#print axioms Fishing.MTheory.susy_count
