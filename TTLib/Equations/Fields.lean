/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.InnerProductSpace.Laplacian
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Calculus.Gradient.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import TTLib.Concepts.Scale

/-!
# The programme's field equations, stated in Lean (ISS-141, item 9, batch 3)

The equations with derivatives in space, and the rest that `TTLib.Statements` left: each stated as a predicate a
solution must satisfy (an equation of motion), a definition, or a fact proved. Space is `ℝ³`
(`EuclideanSpace ℝ (Fin 3)`), the Laplacian Mathlib's (`Laplacian.laplacian`), time derivatives `deriv` in `t`.

Where a printed equation has a point source (`= -δ`), what is stated is the equation away from the source: a Lean
statement of the delta itself needs distributions, which Mathlib does not yet have (the Formal Mathematics volume's
open route 2). Two kernels that are themselves deltas (the cosmic web's light-cone kernel, the damped retarded kernel)
are not stated for the same reason.
-/

namespace TTLib.Fields

open Real MeasureTheory

/-- Physical space. -/
abbrev Space := EuclideanSpace ℝ (Fin 3)

/-- The `i`-th unit vector. -/
noncomputable def e (i : Fin 3) : Space := EuclideanSpace.single i 1

/-- The Laplacian. -/
noncomputable def lap {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] (f : Space → F) : Space → F :=
  Laplacian.laplacian f

/-- `∂_t u` at `(t, x)`. -/
noncomputable def dt {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] (u : ℝ → Space → F) (t : ℝ) (x : Space) : F :=
  deriv (fun s => u s x) t

/-- `∂_t² u` at `(t, x)`. -/
noncomputable def dtt {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] (u : ℝ → Space → F) (t : ℝ) (x : Space) :
    F :=
  deriv (fun s => dt u s x) t

/-- `∂_j g` at `x`. -/
noncomputable def pd (j : Fin 3) (g : Space → ℝ) (x : Space) : ℝ := fderiv ℝ g x (e j)

/-- The divergence `∇·v`. -/
noncomputable def div (v : Space → Space) (x : Space) : ℝ := ∑ i, fderiv ℝ v x (e i) i

/-! ## Potentials and waves -/

/-- Poisson: `∇²Φ = 4πGρ` (the solar and galactic-halo levels). -/
def SolvesPoisson (G : ℝ) (ρ Φ : Space → ℝ) : Prop := ∀ x, lap Φ x = 4 * π * G * ρ x

/-- Helmholtz with a point source, away from the source: `(∇² + k²)G = 0` for `x ≠ x₀` (the stellar,
regional-institutional and whole-brain levels; the `-δ` at `x₀` needs distributions). -/
def HelmholtzAway (k : ℝ) (G : Space → ℝ) (x₀ : Space) : Prop := ∀ x, x ≠ x₀ → lap G x + k ^ 2 * G x = 0

/-- Klein-Gordon with a source: `(v_s⁻² ∂_t² - ∇² + k²)Φ = -J` (the local circuit). -/
def SolvesKleinGordon (vs k : ℝ) (Φ J : ℝ → Space → ℝ) : Prop :=
  ∀ t x, dtt Φ t x / vs ^ 2 - lap (Φ t) x + k ^ 2 * Φ t x = -J t x

/-- Linearised gravity: `□h_μν = -16πG T_μν`, with `□ = -∂_t² + ∇²` (signature `(-,+,+,+)`, `c = 1`), component by
component (the observable universe). -/
def SolvesLinearisedGravity (G : ℝ) (h T : Fin 4 → Fin 4 → ℝ → Space → ℝ) : Prop :=
  ∀ μ ν t x, -dtt (h μ ν) t x + lap (h μ ν t) x = -16 * π * G * T μ ν t x

/-- The cosmological wave of a perturbation, away from its source event: `(∂_η² + 2ℋ∂_η - c_s²∇²)G = 0` (the galaxy
clusters and cosmic filaments; the `δ⁴` at the source needs distributions). -/
def CosmicWaveAway (ℋ : ℝ → ℝ) (cs : ℝ) (G : ℝ → Space → ℝ) (η₀ : ℝ) (x₀ : Space) : Prop :=
  ∀ η x, (η, x) ≠ (η₀, x₀) → dtt G η x + 2 * ℋ η * dt G η x - cs ^ 2 * lap (G η) x = 0

/-- The cortical wave: `[γ_e⁻² ∂_t² + 2γ_e⁻¹ ∂_t + 1 - r_e²∇²] φ_e = S(V_e)`. -/
def SolvesCorticalWave (γe re : ℝ) (S : ℝ → ℝ) (φ V : ℝ → Space → ℝ) : Prop :=
  ∀ t x, dtt φ t x / γe ^ 2 + 2 / γe * dt φ t x + φ t x - re ^ 2 * lap (φ t) x = S (V t x)

/-- The loop's filter `L(ω) = (1 - iω/α)⁻¹(1 - iω/β)⁻¹`. -/
noncomputable def loopL (α β ω : ℝ) : ℂ := 1 / ((1 - Complex.I * ω / α) * (1 - Complex.I * ω / β))

/-- The corticothalamic loop's spectrum: `q²r_e² = (1 - iω/γ_e)² - (G_ee L + (G_ese L² + G_esre L³) e^{iωt₀} /
(1 - G_srs L²)) / (1 - G_ei L)`. -/
def LoopSpectrum (q re γe ω t₀ α β Gee Gei Gese Gesre Gsrs : ℝ) : Prop :=
  let L := loopL α β ω
  ((q ^ 2 * re ^ 2 : ℝ) : ℂ) = (1 - Complex.I * ω / γe) ^ 2 -
    (Gee * L + (Gese * L ^ 2 + Gesre * L ^ 3) * Complex.exp (Complex.I * ω * t₀) / (1 - Gsrs * L ^ 2)) / (1 - Gei * L)

/-! ## Flows -/

/-- Reaction-diffusion: `∂_t u = D∇²u + f(u)` (the society and city). -/
def SolvesReactionDiffusion (D : ℝ) (f : ℝ → ℝ) (u : ℝ → Space → ℝ) : Prop :=
  ∀ t x, dt u t x = D * lap (u t) x + f (u t x)

/-- Continuity: `ρ̇ + ∇·(ρv) = 0` (the colony and roost). -/
def SolvesContinuity (ρ : ℝ → Space → ℝ) (v : ℝ → Space → Space) : Prop :=
  ∀ t x, dt ρ t x + div (fun y => ρ t y • v t y) x = 0

/-- An active flow: `∂_t v + λ(v·∇)v = -∇P + D∇²v + f` (the animal swarm with `f = 0`; the flock with its
aerodynamic force). -/
def SolvesActiveFlow (lam D : ℝ) (v : ℝ → Space → Space) (P : ℝ → Space → ℝ) (f : ℝ → Space → Space) : Prop :=
  ∀ t x, dt v t x + lam • fderiv ℝ (v t) x (v t x) = -gradient (P t) x + D • lap (v t) x + f t x

/-- Navier-Stokes: `ρ D_t u = -∇P + η∇²u + ρg`, with `D_t u = ∂_t u + (u·∇)u` (the planetary level). -/
def SolvesNavierStokes (ρ η : ℝ) (g : Space) (u : ℝ → Space → Space) (P : ℝ → Space → ℝ) : Prop :=
  ∀ t x, ρ • (dt u t x + fderiv ℝ (u t) x (u t x)) = -gradient (P t) x + η • lap (u t) x + ρ • g

/-! ## Solids -/

/-- The geological level: `ρ ∂_tt u_i = C_ijkl ∂_j ∂_k u_l`. -/
def SolvesAnisotropicElastic (ρ : ℝ) (C : Fin 3 → Fin 3 → Fin 3 → Fin 3 → ℝ) (u : ℝ → Space → Space) : Prop :=
  ∀ t x i, ρ * dtt (fun s y => u s y i) t x =
    ∑ j, ∑ k, ∑ l, C i j k l * iteratedFDeriv ℝ 2 (fun y => u t y l) x ![e j, e k]

/-- The isotropic stress `σ_ij = λδ_ij ∂_k u_k + μ(∂_i u_j + ∂_j u_i)`. -/
noncomputable def stress (lam μ : ℝ) (u : Space → Space) (i j : Fin 3) (x : Space) : ℝ :=
  (if i = j then lam * div u x else 0) + μ * (pd i (fun y => u y j) x + pd j (fun y => u y i) x)

/-- Elastodynamics: `ρ ü_i = ∂_j σ_ij + f_i`. -/
def SolvesElastodynamics (ρ lam μ : ℝ) (u f : ℝ → Space → Space) : Prop :=
  ∀ t x i, ρ * dtt (fun s y => u s y i) t x = ∑ j, pd j (stress lam μ (u t) i j) x + f t x i

/-! ## Particles and states -/

/-- Newton for the bird: `M ẍ = F_aero + F_gravity + F_muscle`. -/
def SolvesNewton (M : ℝ) (x Faero Fgrav Fmuscle : ℝ → Space) : Prop :=
  ∀ t, M • deriv (deriv x) t = Faero t + Fgrav t + Fmuscle t

/-- The human-vertebrate level's Langevin equation, path by path: `γė = -∇H(e) + √(2D) ξ(t) + J(t)`. -/
def SolvesLangevin {n : ℕ} (γ D : ℝ) (H : EuclideanSpace ℝ (Fin n) → ℝ) (ξ J e : ℝ → EuclideanSpace ℝ (Fin n)) :
    Prop :=
  ∀ t, γ • deriv e t = -gradient H (e t) + Real.sqrt (2 * D) • ξ t + J t

/-- The gradient flow with noise, path by path: `ė = -∇H(e) + η(t)`. -/
def SolvesGradientFlow {n : ℕ} (H : EuclideanSpace ℝ (Fin n) → ℝ) (η e : ℝ → EuclideanSpace ℝ (Fin n)) : Prop :=
  ∀ t, deriv e t = -gradient H (e t) + η t

/-- The quantum Hopfield Hamiltonian, given each unit's Pauli operators: `Ĥ_Q = -½∑W_ij σ^z_i σ^z_j - ∑ b_i σ^z_i -
Γ∑σ^x_i`. -/
noncomputable def quantumHopfield {n d : ℕ} (W : Matrix (Fin n) (Fin n) ℝ) (b : Fin n → ℝ) (Γ : ℝ)
    (σz σx : Fin n → Matrix (Fin d) (Fin d) ℂ) : Matrix (Fin d) (Fin d) ℂ :=
  -((1 / 2 : ℂ) • ∑ i, ∑ j, (W i j : ℂ) • (σz i * σz j)) - ∑ i, (b i : ℂ) • σz i - (Γ : ℂ) • ∑ i, σx i

/-! ## Kernels -/

/-- The compact object's ringdown: `G_14(t) ∝ e^{-t/τ} cos(ω t)`. -/
noncomputable def ringdown (τ ω t : ℝ) : ℝ := Real.exp (-(t / τ)) * Real.cos (ω * t)

/-- The string's boundary propagator: `G(s, s') = -(α'/2) log |s - s'|²`. -/
noncomputable def stringGreen (α' : ℝ) (s s' : ℂ) : ℝ := -(α' / 2) * Real.log (‖s - s'‖ ^ 2)

/-- The quantum foam's kernel: `G_P(x, x') = ⟨x|G|x'⟩`. -/
noncomputable def matrixElement {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] (G : E →L[ℂ] E)
    (x x' : E) : ℂ :=
  inner ℂ x (G x')

/-- The retarded Green function's type: `G_R : (t t' : Time) → t' < t → Space → Space → Field`. -/
def RetardedGreenType (Time Sp Field : Type*) [LT Time] : Type _ := (t t' : Time) → t' < t → Sp → Sp → Field

/-- A memory convolution: `φ(t) = ∫ K(t - t') J(t') dt'` (and the affect response `δe = (G_affect * s)(t)`). -/
noncomputable def memoryConvolution (K J : ℝ → ℝ) (t : ℝ) : ℝ := ∫ s, K (t - s) * J s

/-- The response grammar: `y = O[∫ G_B(x, x') J(x') dx'] + ε`. -/
noncomputable def responseGrammar {X : Type*} [MeasurableSpace X] (μ : Measure X) (O : ℝ → ℝ) (GB : X → X → ℝ)
    (J : X → ℝ) (ε : ℝ) (x : X) : ℝ :=
  O (∫ x', GB x x' * J x' ∂μ) + ε

/-- The two-point function `G_μν(x, x') = ⟨Φ_μ(x) Φ_ν(x')⟩₀`, the expectation over the vacuum's measure. -/
noncomputable def twoPoint {Ω : Type*} [MeasurableSpace Ω] (P : Measure Ω) (Φ : Ω → Fin 4 → Space → ℝ)
    (μ ν : Fin 4) (x x' : Space) : ℝ :=
  ∫ ω, Φ ω μ x * Φ ω ν x' ∂P

/-- Nucleation by tunnelling: `P ≈ exp(-(2/ħ) ∫_{q₁}^{q₂} √(2m(V(q) - E)) dq)`. -/
noncomputable def nucleationProb (ħ m E q₁ q₂ : ℝ) (V : ℝ → ℝ) : ℝ :=
  Real.exp (-(2 / ħ * ∫ q in q₁..q₂, Real.sqrt (2 * m * (V q - E))))

/-! ## Scaling -/

/-- The zoom map: `Λ : (σ : Step) → Substrate(σ) → Substrate(σ + 1)`, one step up the dial. -/
def ZoomMap (Substrate : TTLib.Level → Type) : Type :=
  (σ : TTLib.Step) → Substrate σ.lower → Substrate σ.upper

/-- The zoom tuple: `Z_{a→b} : (D_a, V_a, L_a, B_a, J_a, O_a) → (D_b, V_b, L_b, B_b, J_b, O_b)`. -/
def ZoomTuple (D V L B J O : TTLib.Level → Type) (a b : TTLib.Level) : Type :=
  D a × V a × L a × B a × J a × O a → D b × V b × L b × B b × J b × O b

/-! ## The early universe -/

/-- After neutrino decoupling and electron-positron annihilation, `T_ν = (4/11)^{1/3} T_γ`. -/
noncomputable def neutrinoTemp (Tγ : ℝ) : ℝ := (4 / 11 : ℝ) ^ ((1 : ℝ) / 3) * Tγ

/-- `T_ν < T_γ`. -/
theorem neutrino_colder {Tγ : ℝ} (h : 0 < Tγ) : neutrinoTemp Tγ < Tγ := by
  unfold neutrinoTemp
  have : (4 / 11 : ℝ) ^ ((1 : ℝ) / 3) < 1 := Real.rpow_lt_one (by norm_num) (by norm_num) (by norm_num)
  nlinarith

/-- The particles of the first step of nucleosynthesis. -/
inductive Particle
  | proton
  | neutron
  | deuteron
  | photon
  deriving DecidableEq

def Particle.charge : Particle → ℤ
  | .proton => 1
  | .neutron => 0
  | .deuteron => 1
  | .photon => 0

def Particle.baryons : Particle → ℤ
  | .proton => 1
  | .neutron => 1
  | .deuteron => 2
  | .photon => 0

/-- `p + n → ²H + γ` conserves charge and baryon number. -/
theorem deuterium_balanced :
    Particle.proton.charge + Particle.neutron.charge = Particle.deuteron.charge + Particle.photon.charge ∧
      Particle.proton.baryons + Particle.neutron.baryons = Particle.deuteron.baryons + Particle.photon.baryons := by
  decide

end TTLib.Fields
