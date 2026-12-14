/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Data.Matrix.Mul
import Mathlib.Data.ENat.Basic

/-!
# The programme's equations, stated in Lean (ISS-141, item 9)

Each equation the papers and books print that had no Lean holding it, stated here as what it is: a definition (a
quantity given by a formula), a predicate a solution must satisfy (an equation of motion), or a value. Stating an
equation checks its types and fixes its form; it proves nothing about the world. Each `Equation` in `TTLib.Equations`
names its statement in its `lean` field. Batch 2 (14 Dec): the algebraic and ordinary-differential ones.
-/

namespace TTLib.Statements

open Real Matrix Finset

/-! ## Lengths, weights and updates -/

/-- `ℓ = 1/k`: a wavenumber's length. -/
noncomputable def scaleLength (k : ℝ) : ℝ := 1 / k

/-- `f(τ_d) = tanh(τ_d / τ_c)`: the developmental weight. -/
noncomputable def developmentalWeight (τc τd : ℝ) : ℝ := Real.tanh (τd / τc)

/-- `x(t+1) = G x(t) + J(t)`: the linear update, run from `x₀`. -/
def linearRun {n : Type*} [Fintype n] (G : Matrix n n ℝ) (J : ℕ → n → ℝ) (x₀ : n → ℝ) : ℕ → n → ℝ
  | 0 => x₀
  | t + 1 => G *ᵥ linearRun G J x₀ t + J t

theorem linearRun_succ {n : Type*} [Fintype n] (G : Matrix n n ℝ) (J : ℕ → n → ℝ) (x₀ : n → ℝ) (t : ℕ) :
    linearRun G J x₀ (t + 1) = G *ᵥ linearRun G J x₀ t + J t := rfl

/-- The logistic function `σ(x) = 1 / (1 + e^{-x})`. -/
noncomputable def logistic (x : ℝ) : ℝ := 1 / (1 + Real.exp (-x))

/-- `P(s_i → 1) = σ(∑_j G_ij s_j - θ_i)`: the stochastic update. -/
noncomputable def flipUpProb {n : Type*} [Fintype n] (G : Matrix n n ℝ) (θ s : n → ℝ) (i : n) : ℝ :=
  logistic (∑ j, G i j * s j - θ i)

/-! ## The neural field -/

/-- `S(V) = Q_max / (1 + e^{-(V-θ)/σ'})`: the firing response. -/
noncomputable def firingResponse (Qmax θ σ' V : ℝ) : ℝ := Qmax / (1 + Real.exp (-((V - θ) / σ')))

/-- `ν_ee^{ij} = ν_ee + (κ/N_p) ∑_μ ξ_i^μ ξ_j^μ`: the memory layer's Hebbian couplings. -/
noncomputable def memoryCoupling {M n : ℕ} (ν κ : ℝ) (Np : ℕ) (ξ : Fin M → Fin n → ℝ) (i j : Fin n) : ℝ :=
  ν + κ / Np * ∑ μ, ξ μ i * ξ μ j

/-- The dendritic response: `[(1/αβ) d²/dt² + (1/α + 1/β) d/dt + 1] V(t) = ∑_b ν_b φ_b(t - τ_b)`. -/
def SolvesDendritic {m : ℕ} (α β : ℝ) (ν : Fin m → ℝ) (φ : Fin m → ℝ → ℝ) (τ : Fin m → ℝ) (V : ℝ → ℝ) : Prop :=
  ∀ t, deriv (deriv V) t / (α * β) + (1 / α + 1 / β) * deriv V t + V t = ∑ b, ν b * φ b (t - τ b)

/-- The cellular-synaptic level's cable equation: `(∂_x² - ℓ⁻²) V = I`. -/
def SolvesCable (ℓ : ℝ) (V I : ℝ → ℝ) : Prop :=
  ∀ x, deriv (deriv V) x - V x / ℓ ^ 2 = I x

/-! ## Oscillators -/

/-- `ω² = k/m`: a spring's angular frequency. -/
noncomputable def angularFrequency (k m : ℝ) : ℝ := Real.sqrt (k / m)

theorem angularFrequency_sq {k m : ℝ} (h : 0 ≤ k / m) : angularFrequency k m ^ 2 = k / m :=
  Real.sq_sqrt h

/-- The human group's Kuramoto field: `θ̇_i = ω_i + (K/N) ∑_j sin(θ_j - θ_i)`. -/
noncomputable def kuramotoField {N : ℕ} (ω : Fin N → ℝ) (K : ℝ) (θ : Fin N → ℝ) (i : Fin N) : ℝ :=
  ω i + K / N * ∑ j, Real.sin (θ j - θ i)

/-- The order parameter `r e^{iψ} = (1/N) ∑_j e^{iθ_j}`. -/
noncomputable def orderParameter {N : ℕ} (θ : Fin N → ℝ) : ℂ :=
  (1 / N : ℂ) * ∑ j, Complex.exp (θ j * Complex.I)

/-- The forced Kuramoto field: `θ̇_i = ω_i + K r sin(ψ - θ_i) - F sin θ_i`, with `r e^{iψ}` the order parameter. -/
noncomputable def forcedKuramotoField {N : ℕ} (ω : Fin N → ℝ) (K F : ℝ) (θ : Fin N → ℝ) (i : Fin N) : ℝ :=
  ω i + K * ‖orderParameter θ‖ * Real.sin (Complex.arg (orderParameter θ) - θ i) - F * Real.sin (θ i)

/-! ## Quantum -/

/-- `H ψ = E ψ`: a stationary state. -/
def IsEigenstate {n : Type*} [Fintype n] (H : Matrix n n ℂ) (ψ : n → ℂ) (E : ℂ) : Prop := H *ᵥ ψ = E • ψ

/-- `U(t) = e^{-iHt/ħ}`: the time evolution of a finite system. -/
noncomputable def timeEvolution {n : Type*} [Fintype n] [DecidableEq n] (H : Matrix n n ℂ) (ħ t : ℝ) : Matrix n n ℂ :=
  NormedSpace.exp ((-(Complex.I * (t / ħ : ℝ))) • H)

/-- `G(ω) = 1/(ω² - m² + iε)`: the Feynman propagator in frequency. -/
noncomputable def feynmanPropagator (ω m ε : ℝ) : ℂ := 1 / (((ω ^ 2 - m ^ 2 : ℝ) : ℂ) + (ε : ℂ) * Complex.I)

/-! ## Gravity and cosmology -/

/-- `G(r) = -Gm/r`: the orbital system's potential. -/
noncomputable def orbitalGreen (G m r : ℝ) : ℝ := -(G * m) / r

/-- `G_Y(r) = e^{-m r}/(4π r)`: Yukawa's screened potential (the hadron epoch). -/
noncomputable def yukawa (m r : ℝ) : ℝ := Real.exp (-(m * r)) / (4 * π * r)

/-- `a(t) ∝ e^{Ht}`: inflation's scale factor. -/
noncomputable def inflationScale (a₀ H t : ℝ) : ℝ := a₀ * Real.exp (H * t)

/-- `V(φ) = λ(φ² - η²)²`: the electroweak potential. -/
def higgsPotential (lam η φ : ℝ) : ℝ := lam * (φ ^ 2 - η ^ 2) ^ 2

/-- `t_P = √(ħG/c⁵)`: the Planck time. -/
noncomputable def planckTime (ħ G c : ℝ) : ℝ := Real.sqrt (ħ * G / c ^ 5)

/-- `ρ_c = 3H₀²/(8πG)`: the critical density. -/
noncomputable def criticalDensity (H₀ G : ℝ) : ℝ := 3 * H₀ ^ 2 / (8 * π * G)

/-- `M(<r) = v²r/G`: the mass a circular speed implies. -/
noncomputable def enclosedMass (v r G : ℝ) : ℝ := v ^ 2 * r / G

/-- `Λ_QCD ∼ 200 MeV` (the quark epoch's scale, in MeV). -/
def lambdaQCDMeV : ℕ := 200

/-- `1 + z_* ≈ 1090` (recombination). -/
def onePlusZRecombination : ℕ := 1090

/-! ## Escape and scaling -/

/-- Kramers' escape time: `⟨T⟩ = (2πγ/(ω_A ω_B)) e^{ΔV/D}`. -/
noncomputable def kramersTime (γ ωA ωB ΔV D : ℝ) : ℝ := 2 * π * γ / (ωA * ωB) * Real.exp (ΔV / D)

/-- The tensor rank at four scale levels: `N(2) ≈ 10⁵`, `N(6) ≈ 10¹⁴`, `N(15) ≈ 10¹¹`, `N(20) = ∞`; other levels not
given. -/
def mindRank : ℕ → Option ℕ∞
  | 2 => some (10 ^ 5)
  | 6 => some (10 ^ 14)
  | 15 => some (10 ^ 11)
  | 20 => some ⊤
  | _ => none

end TTLib.Statements
