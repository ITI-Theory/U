import Mathlib
import Method
import TTheory.Reading

/-!
# Fishing: M-theory's fields that T-Theory lacks (USC; ISS-126, ISS-141)

The map from T-Theory to M-theory (TTheory/MTheoryWeb.lean, 1 Dec 2026) keeps the dimensions and the metric, not the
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
      .open_ "the bait: P21 counts dimensions; a flux on X₇ would have to give the same share. AUTHOR"⟩,
    ⟨"one flux, not many (else the discretuum: the landscape)",
      .open_ "Bousso and Polchinski's many fluxes give ~10^500 vacua (the author's worry); T-Theory's single field would need one"⟩]
  prediction := "Λ is a constant set by a quantised flux; with one flux, Λ comes in steps of q²/2"
  disconfirmation := "a varying dark energy (w ≠ -1 measured), which a constant flux cannot give (rule 3)"
  negativeControl := ⟨"in eleven dimensions the 3-form propagates (84 states): there it is a field, not a constant",
    .lean ``Fishing.MTheory.propagates_in_eleven⟩

#guard row3form.wellFormed

/-- In eleven dimensions M-theory's bosons and fermions match: 44 + 84 = 8 × 16 (the gravitino's (D-3) × 16). -/
theorem susy_count : 11 * (11 - 3) / 2 + (11 - 2 : ℕ).choose 3 = (11 - 3) * 16 := by decide

/-- Every floor's field is bosonic: a scalar, a vector, a tensor, or an internal state. -/
theorem floors_bosonic : ∀ f ∈ TTheory.Reading.floors,
    TTheory.Reading.floorRank f = .scalar ∨ TTheory.Reading.floorRank f = .vector ∨
      TTheory.Reading.floorRank f = .tensor ∨ TTheory.Reading.floorRank f = .internal := by decide

/-- The fermions catch as a row. -/
def rowFermions : Method.Row where
  id := "COID-F-1"
  source := "bosonic fields with fermionic sources (QED: the electron's current sources the photon; Peskin and Schroeder)"
  target := "T-Theory's floors: their fields (TTheory/Reading.lean) and the source every floor obeys"
  signature := [(.operatorForm, "a bosonic field's operator with matter as its source, -δ"),
    (.symmetry, "no supersymmetry: nothing pairs a floor's field with a fermion")]
  imported := "fermions enter T-Theory as sources, not as fields; T-Theory is not supersymmetric"
  assumptions := [
    ⟨"every floor's field is bosonic", .lean ``Fishing.MTheory.floors_bosonic⟩,
    ⟨"every floor's source is -δ: where matter enters", .lean ``TTheory.Reading.source_is_minus_delta⟩,
    ⟨"matter's sources are fermionic currents", .cited "Peskin and Schroeder, An Introduction to Quantum Field Theory (QED)"⟩,
    ⟨"where the gravitino would be, if T-Theory were to match M-theory's fields",
      .open_ "the bait: a fermionic partner for the tensor floors (gravity's), and supersymmetry with it"⟩]
  prediction := "no superpartners: T-Theory needs none"
  disconfirmation := "a requirement, from T-Theory's own claims, of a fermionic field on some floor (rule 1); or superpartners observed, if T-Theory were then to claim M-theory's fields"
  negativeControl := ⟨"M-theory, where bosons and fermions match: 44 + 84 = 8 × 16", .lean ``Fishing.MTheory.susy_count⟩

end Fishing.MTheory

#guard Fishing.MTheory.rowFermions.wellFormed

#print axioms Fishing.MTheory.constant_flux
#print axioms Fishing.MTheory.susy_count
