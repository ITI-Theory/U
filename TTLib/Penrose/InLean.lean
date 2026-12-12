/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Algebra.Quaternion
import Mathlib.Algebra.Star.CHSH
import Mathlib.Algebra.Star.Unitary
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Calculus.DifferentialForm.Basic
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.Complex.Conformal
import Mathlib.Analysis.Fourier.Inversion
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.LinearAlgebra.CliffordAlgebra.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.ModelTheory.Semantics
import Mathlib.SetTheory.Cardinal.Order
import Mathlib.Topology.Compactification.OnePoint.Basic
import Physlib.ClassicalMechanics.EulerLagrange
import Physlib.ClassicalMechanics.FreeParticle.Basic
import Physlib.ClassicalMechanics.HamiltonsEquations
import Physlib.Cosmology.FLRW.Basic
import Physlib.Electromagnetism.ThreeDimension.MaxwellEquations
import Physlib.Particles.StandardModel.Basic
import Physlib.QuantumMechanics.FiniteTarget
import Physlib.QuantumMechanics.HarmonicOscillator.OneDimension.Basic
import Physlib.Relativity.MinkowskiMatrix
import Physlib.Relativity.PauliMatrices.Basic
import Physlib.Relativity.Tensors.RealTensor.Vector.Causality.LightLike
import Fishing.KleinGordon
import TTLib.Equations.Penrose

/-!
# Penrose's *The Road to Reality* in Lean: which equations the libraries hold (TTLib)

The author, 12 Dec 2026, on a search that answered "virtually all of the core physics equations ... are currently
missing from Mathlib and Physlib": a computed answer instead. Each of the baseline's equations (`TTLib.Penrose.all`,
the catalogue's, in our own words) is, row by row, one of:

* **proved**: stated here in our own words and proved by the library's theorem, which the proof uses (checked);
* **held**: the library has the equation as a declaration (a definition, or a theorem in its own form), named here
  with what it states;
* **ours**: proved in the programme's own Lean (`Fishing`), in no library yet: what could be offered upstream;
* **missing**: in neither library, nor ours.

Checked here when Lean reads the file: the rows are the catalogue's, in its order; every name exists (written with
double backticks, a name that does not exist does not compile); a proved row's proof uses the library theorem it
names; and nothing named rests on `sorryAx` (only `propext`, `Classical.choice`, `Quot.sound`). Physlib's
`Cosmology.FLRW` is `sorry` upstream, so a row resting on it could not pass. The module imports Physlib, whose
`SpaceTime` clashes with OSforGFF's, so `TTLib` does not import it (as `TTLib.Papers.P19.Dial`);
`TTLib/Tools/PenroseExport.lean` writes `TTLib/data/penrose-lean.json` (`make ttlib`).
-/

namespace TTLib.PenroseInLean

open Lean

/-! ## The equations proved here by the libraries' theorems -/

/-- 2.1: the Pythagorean relation, for orthogonal vectors in any real inner product space. -/
theorem pythagoras {F : Type*} [NormedAddCommGroup F] [InnerProductSpace ℝ F] {x y : F}
    (h : inner ℝ x y = 0) : ‖x + y‖ * ‖x + y‖ = ‖x‖ * ‖x‖ + ‖y‖ * ‖y‖ :=
  norm_add_sq_eq_norm_sq_add_norm_sq_real h

/-- 3.2: the number tower, each a faithful copy inside the next. -/
theorem number_tower : Function.Injective (Nat.cast : ℕ → ℤ) ∧ Function.Injective (Int.cast : ℤ → ℚ) ∧
    Function.Injective (Rat.cast : ℚ → ℝ) ∧ Function.Injective Complex.ofReal :=
  ⟨Nat.cast_injective, Int.cast_injective, Rat.cast_injective, Complex.ofReal_injective⟩

/-- 4.1: the imaginary unit. -/
theorem imaginary_unit : Complex.I ^ 2 = -1 := Complex.I_sq

/-- 4.4: every complex number is its real part plus `i` times its imaginary part. -/
theorem complex_coordinate (z : ℂ) : (z.re : ℂ) + z.im * Complex.I = z := Complex.re_add_im z

/-- 5.1: Euler's formula. -/
theorem euler_formula (θ : ℝ) :
    Complex.exp (θ * Complex.I) = Complex.cos θ + Complex.sin θ * Complex.I :=
  Complex.exp_mul_I _

/-- 5.3: the complex logarithm: the logarithm of the modulus, and the argument. -/
theorem complex_logarithm (z : ℂ) : (Complex.log z).re = Real.log ‖z‖ ∧ (Complex.log z).im = Complex.arg z :=
  ⟨Complex.log_re z, Complex.log_im z⟩

/-- 6.1: the derivative is the limit of the difference quotient. -/
theorem derivative (f : ℝ → ℝ) (f' x : ℝ) :
    HasDerivAt f f' x ↔ Filter.Tendsto (slope f x) (nhdsWithin x {x}ᶜ) (nhds f') :=
  hasDerivAt_iff_tendsto_slope

/-- 6.5: the fundamental theorem of calculus. -/
theorem fundamental_theorem (f f' : ℝ → ℝ) (a b : ℝ) (hd : ∀ x ∈ Set.uIcc a b, HasDerivAt f (f' x) x)
    (hi : IntervalIntegrable f' MeasureTheory.volume a b) : ∫ x in a..b, f' x = f b - f a :=
  intervalIntegral.integral_eq_sub_of_hasDerivAt hd hi

/-- 11.3: the quaternion units. -/
theorem quaternion_units :
    (⟨0, 1, 0, 0⟩ : Quaternion ℝ) * ⟨0, 1, 0, 0⟩ = -1 ∧ (⟨0, 0, 1, 0⟩ : Quaternion ℝ) * ⟨0, 0, 1, 0⟩ = -1 ∧
      (⟨0, 0, 0, 1⟩ : Quaternion ℝ) * ⟨0, 0, 0, 1⟩ = -1 ∧
      (⟨0, 1, 0, 0⟩ : Quaternion ℝ) * ⟨0, 0, 1, 0⟩ * ⟨0, 0, 0, 1⟩ = -1 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> ext <;> simp

/-- 11.5: the Clifford relation, `ab + ba = 2⟨a, b⟩`, for any quadratic form. -/
theorem clifford_relation {R M : Type*} [CommRing R] [AddCommGroup M] [Module R M] (Q : QuadraticForm R M)
    (a b : M) : CliffordAlgebra.ι Q a * CliffordAlgebra.ι Q b + CliffordAlgebra.ι Q b * CliffordAlgebra.ι Q a =
      algebraMap R _ (QuadraticMap.polar Q a b) :=
  CliffordAlgebra.ι_mul_ι_add_swap a b

/-- 13.6: the Lie bracket of an associative algebra is the commutator. -/
theorem lie_bracket {A : Type*} [Ring A] (x y : A) : ⁅x, y⁆ = x * y - y * x := Ring.lie_def x y

/-- 13.9: a unitary undoes itself with its adjoint. -/
theorem unitarity {R : Type*} [Monoid R] [StarMul R] {U : R} (h : U ∈ unitary R) : star U * U = 1 :=
  Unitary.star_mul_self_of_mem h

/-- 16.2: Cantor's theorem: a set has more subsets than elements. -/
theorem cantor_theorem (α : Type) : Cardinal.mk α < Cardinal.mk (Set α) := by
  rw [Cardinal.mk_set]; exact Cardinal.cantor _

/-! ## The rows -/

/-- Which library. -/
inductive Library where
  | mathlib | physlib | ours
  deriving DecidableEq, Repr

def Library.name : Library → String
  | .mathlib => "Mathlib" | .physlib => "Physlib" | .ours => "ours"

/-- How a row is held: `proved` (our statement `thm`, proved by the library's `by_`), `held` (the library's
    declaration and what it states), `ours` (our own Lean), or `missing`. -/
inductive Holding where
  | proved (lib : Library) (thm by_ : Name)
  | held (lib : Library) (decl : Name) (note : String)
  | ours (decl : Name) (note : String)
  | missing (note : String)
  deriving Repr

def Holding.grade : Holding → String
  | .proved .. => "proved" | .held .. => "held" | .ours .. => "ours" | .missing .. => "missing"

/-- Every row, in the catalogue's order. -/
def rows : List (String × Holding) := [
  ("penrose-1-model-satisfaction", .held .mathlib ``FirstOrder.Language.Sentence.Realize
    "a sentence true in a structure (model theory's satisfaction)"),
  ("penrose-2-pythagorean-metric", .proved .mathlib ``pythagoras ``norm_add_sq_eq_norm_sq_add_norm_sq_real),
  ("penrose-2-constant-curvature-line-element", .missing
    "Mathlib has the upper half-plane's hyperbolic distance, not the disc's line element"),
  ("penrose-3-number-tower", .proved .mathlib ``number_tower ``Complex.ofReal_injective),
  ("penrose-4-imaginary-unit", .proved .mathlib ``imaginary_unit ``Complex.I_sq),
  ("penrose-4-complex-coordinate", .proved .mathlib ``complex_coordinate ``Complex.re_add_im),
  ("penrose-5-euler-formula", .proved .mathlib ``euler_formula ``Complex.exp_mul_I),
  ("penrose-5-complex-logarithm", .proved .mathlib ``complex_logarithm ``Complex.log_re),
  ("penrose-6-derivative", .proved .mathlib ``derivative ``hasDerivAt_iff_tendsto_slope),
  ("penrose-6-fundamental-theorem", .proved .mathlib ``fundamental_theorem
    ``intervalIntegral.integral_eq_sub_of_hasDerivAt),
  ("penrose-7-cauchy-integral-formula", .held .mathlib ``DiffContOnCl.two_pi_i_inv_smul_circleIntegral_sub_inv_smul
    "Cauchy's formula on a circle, for a function complex-differentiable inside it and continuous up to it"),
  ("penrose-8-riemann-sphere", .held .mathlib ``OnePoint "the one-point compactification; of ℂ, the Riemann sphere"),
  ("penrose-8-conformal-metric", .held .mathlib ``DifferentiableAt.conformalAt
    "a holomorphic map with nonzero derivative is conformal (it scales lengths by |f'|)"),
  ("penrose-9-fourier-transform", .held .mathlib ``Real.instFourierTransform
    "the Fourier transform on a real inner product space (Mathlib's convention puts 2π in the exponent)"),
  ("penrose-9-inverse-transform", .held .mathlib ``Continuous.fourierInv_fourier_eq
    "Fourier inversion, for a continuous integrable function with an integrable transform"),
  ("penrose-10-cauchy-riemann-equations", .missing
    "Mathlib states holomorphy as conformality (Complex.conformalAt_iff_differentiableAt_or_differentiableAt_comp_conj), not the partial derivatives"),
  ("penrose-11-quaternion-units", .proved .mathlib ``quaternion_units ``QuaternionAlgebra.ext),
  ("penrose-11-clifford-relation", .proved .mathlib ``clifford_relation ``CliffordAlgebra.ι_mul_ι_add_swap),
  ("penrose-12-nilpotent-exterior-derivative", .held .mathlib ``extDeriv_extDeriv
    "d ∘ d = 0 for smooth differential forms"),
  ("penrose-12-tensor-transformation", .missing
    "Physlib has Lorentz tensors and their group action, not the general coordinate change"),
  ("penrose-13-lie-bracket", .proved .mathlib ``lie_bracket ``Ring.lie_def),
  ("penrose-13-unitarity", .proved .mathlib ``unitarity ``Unitary.star_mul_self_of_mem),
  ("penrose-14-geodesic-equation", .missing "no Christoffel symbols or geodesics in either library"),
  ("penrose-14-curvature-commutator", .missing "no Riemann curvature of a connection in either library"),
  ("penrose-15-gauge-curvature", .missing
    "Physlib has the electromagnetic field strength (the abelian F = dA), not the non-abelian curvature"),
  ("penrose-15-covariant-derivative", .missing "no gauge covariant derivative in either library"),
  ("penrose-16-cantor-theorem", .proved .mathlib ``cantor_theorem ``Cardinal.cantor),
  ("penrose-17-newton-equation", .held .physlib ``ClassicalMechanics.FreeParticle.NewtonsSecondLaw
    "Newton's second law, for a free particle"),
  ("penrose-17-null-cone", .held .physlib ``Lorentz.Vector.lightLike_iff_norm_sq_zero
    "a vector is light-like exactly when its Minkowski norm squared is zero"),
  ("penrose-18-minkowski-interval", .held .physlib ``minkowskiMatrix "the Minkowski metric η = diag(1, -1, ..., -1)"),
  ("penrose-18-relativistic-energy", .ours ``Fishing.KleinGordon.dispersion
    "as the plane wave's dispersion, ω² = v²(p² + m²)"),
  ("penrose-19-maxwell-equations", .held .physlib
    ``Electromagnetism.ElectromagneticPotential.isExtrema_iff_gauss_ampere_magneticFieldMatrix
    "Maxwell's equations as the action's extremum: Gauss's and Ampère's laws (Faraday's and the magnetic Gauss law \
      hold by construction; Physlib's three-vector forms are private to their module)"),
  ("penrose-19-weyl-tensor-split", .missing "no Weyl tensor in either library"),
  ("penrose-20-euler-lagrange-equation", .held .physlib ``ClassicalMechanics.euler_lagrange_varGradient
    "the Euler-Lagrange equations as the action's variational gradient"),
  ("penrose-20-hamilton-equations", .held .physlib ``ClassicalMechanics.hamiltonEqOp_eq_zero_iff_hamiltons_equations
    "Hamilton's equations"),
  ("penrose-21-schroedinger-equation", .held .physlib
    ``QuantumMechanics.OneDimension.HarmonicOscillator.schrodingerOperator
    "the Schrödinger operator, time-independent, for the harmonic oscillator"),
  ("penrose-21-born-density", .missing "no Born rule in either library"),
  ("penrose-22-unitary-evolution", .held .physlib ``QuantumMechanics.FiniteTarget.timeEvolution
    "the time-evolution operator exp(-iHt/ħ)"),
  ("penrose-22-pauli-algebra", .held .physlib ``PauliMatrix.pauliMatrix_anticommutator
    "the anticommutator half: σᵢσⱼ + σⱼσᵢ = 2δᵢⱼ"),
  ("penrose-23-bell-state", .missing "no entangled states in either library"),
  ("penrose-23-chsh-bound", .held .mathlib ``CHSH_inequality_of_comm
    "the CHSH bound for commuting observables (the classical bound; Tsirelson's in tsirelson_inequality)"),
  ("penrose-24-klein-gordon-equation", .ours ``Fishing.KleinGordon.dispersion
    "a plane wave solves it exactly at the dispersion relation"),
  ("penrose-24-dirac-equation", .missing "Physlib has Dirac spinors and the γ matrices, not the equation"),
  ("penrose-25-standard-model-gauge-group", .held .physlib ``StandardModel.GaugeGroupI "SU(3) × SU(2) × U(1)"),
  ("penrose-25-yang-mills-action", .missing "no Yang-Mills action in either library"),
  ("penrose-26-path-integral", .missing "no path integral in either library"),
  ("penrose-26-canonical-commutator", .missing
    "Physlib proves the position-momentum commutator [x, p] = iħ, not the field modes'"),
  ("penrose-27-boltzmann-entropy", .missing "Physlib's ensembles have entropy, not S = k log Ω"),
  ("penrose-27-black-hole-entropy", .missing "no black holes in either library"),
  ("penrose-27-friedmann-equation", .held .physlib ``Cosmology.FLRW.FriedmannEquation.FirstOrderFriedmann
    "the first Friedmann equation, as a condition on the scale factor and the density"),
  ("penrose-28-slow-roll-friedmann", .missing "no inflation in either library"),
  ("penrose-28-weyl-low-entropy-condition", .missing "a conjecture (Penrose's), not an equation of a library"),
  ("penrose-29-density-matrix", .missing "no density matrices in this Physlib"),
  ("penrose-29-unit-trace", .missing "no density matrices in this Physlib"),
  ("penrose-30-objective-reduction-timescale", .missing "a conjecture (Penrose's), not an equation of a library"),
  ("penrose-30-schroedinger-newton-system", .missing "no Schrödinger-Newton system in either library"),
  ("penrose-31-supersymmetry-algebra", .missing "no supersymmetry in either library"),
  ("penrose-31-compactification-ansatz", .missing "no compactification in either library"),
  ("penrose-32-ashtekar-bracket", .missing "no loop quantum gravity in either library"),
  ("penrose-33-twistor-incidence", .missing "no twistors in either library"),
  ("penrose-33-twistor-norm", .missing "no twistors in either library")]

/-- The rows are the catalogue's, in its order. -/
theorem rows_are_the_catalogue : rows.map (·.1) = TTLib.Penrose.all.map (·.id) := by decide

def count (g : String) : Nat := (rows.filter (·.2.grade == g)).length

#guard [count "proved", count "held", count "ours", count "missing"].sum == rows.length

/-! ## The checks: each proof uses its library theorem; nothing rests on `sorryAx` -/

def names : Holding → List Name
  | .proved _ t b => [t, b] | .held _ d _ => [d] | .ours d _ => [d] | .missing _ => []

run_meta do
  let env ← getEnv
  let allowed := [``propext, ``Classical.choice, ``Quot.sound]
  for (id, h) in rows do
    if let .proved _ t b := h then
      let some info := env.find? t | throwError "{id}: {t} not found"
      let used := info.type.getUsedConstants ++ ((info.value? (allowOpaque := true)).map (·.getUsedConstants) |>.getD #[])
      unless used.contains b do throwError "{id}: {t}'s proof does not use {b}"
    for n in names h do
      let axs ← Lean.collectAxioms n
      for a in axs do
        unless allowed.contains a do throwError "{id}: {n} rests on {a}"

/-! ## The export -/

def Holding.toJson (id : String) : Holding → Json
  | .proved l t b => Json.mkObj [("id", id), ("grade", "proved"), ("library", l.name), ("ours", toString t),
      ("theorem", toString b)]
  | .held l d n => Json.mkObj [("id", id), ("grade", "held"), ("library", l.name), ("decl", toString d), ("note", n)]
  | .ours d n => Json.mkObj [("id", id), ("grade", "ours"), ("library", "ours"), ("decl", toString d), ("note", n)]
  | .missing n => Json.mkObj [("id", id), ("grade", "missing"), ("note", n)]

def toJson : Json := Json.mkObj [
  ("source", "TTLib/Penrose/InLean.lean"),
  ("counts", Json.mkObj [("rows", rows.length), ("proved", count "proved"), ("held", count "held"),
    ("ours", count "ours"), ("missing", count "missing")]),
  ("rows", Json.arr (rows.map fun (id, h) => h.toJson id).toArray)]

end TTLib.PenroseInLean
