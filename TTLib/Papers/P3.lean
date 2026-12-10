/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Chapters.Method
import TTLib.Papers.P1
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Deriv

/-!
# P3 · Mathematical Co-identification

*A Method for Structural Import Across Scientific Domains*

[T]-Theory's third paper, as Lean. Source:
`paper/soma/mathematical-co-identification/mathematical-co-identification.md`; its id, title and
DOI are in `Dist/PAPERS.yaml` (P3).

P3 names a practice: treat a quantity in one domain as the same mathematical object as one in
another, under an explicit change of label, and import the source's theorems once their
assumptions are checked in the target. The procedure itself is `TTLib.Chapters.Method` (rows, the target
check, the negative control, the scope); this chapter runs it on the paper's worked registration
(§10.3): `COID-ENG-2`, the attractor landscape as Hopfield energy, with its prediction (monotone
descent under the update) and its disconfirmation criterion ("a constructed counterexample with an
increasing energy step"), both proved; and its worked external example (§10.6), `COID-BS-HEAT-1`,
Black-Scholes to the heat equation, with the transform proved.
-/

namespace TTLib.Papers.P3

open TTLib TTLib.Chapters.Method

/-! ## Co-identification II: the attractor landscape as Ising Hamiltonian

The structural identity is P1's: the soma energy, the Hopfield energy and the Ising Hamiltonian are
one expression (`P1.soma_is_hopfield`, `P1.ising_is_hopfield`, by `rfl`). What P3 imports along it
is Hopfield's theorem: an asynchronous update never raises the energy. -/

section Descent

variable {n : ℕ}

/-- The local field at node `k`: `h_k = Σ_j W_kj s_j + θ_k`. -/
noncomputable def localField (W : Fin n → Fin n → ℝ) (θ s : Fin n → ℝ) (k : Fin n) : ℝ :=
  ∑ j, W k j * s j + θ k

/-- The exact change of energy when node `k` is set to `x` (symmetric couplings):
    `ΔE = -(x - s_k) h_k - ½ W_kk (x - s_k)²`. -/
theorem energy_change (W : Fin n → Fin n → ℝ) (hW : ∀ i j, W i j = W j i) (θ s : Fin n → ℝ)
    (k : Fin n) (x : ℝ) :
    Papers.P1.hopfieldEnergy W θ (Function.update s k x) - Papers.P1.hopfieldEnergy W θ s =
      -(x - s k) * localField W θ s k - (1 / 2) * W k k * (x - s k) ^ 2 := by
  set d := x - s k with hd
  set a : Fin n → ℝ := fun i => if i = k then d else 0 with ha
  have hu : Function.update s k x = fun i => s i + a i := by
    funext i
    by_cases h : i = k
    · subst h; simp [ha, hd]
    · simp [ha, h]
  have hsa : ∀ g : Fin n → ℝ, ∑ j, g j * a j = g k * d := fun g => by simp [ha, mul_ite]
  have has : ∀ g : Fin n → ℝ, ∑ j, a j * g j = d * g k := fun g => by simp [ha, ite_mul]
  -- the quadratic term, row by row, then summed
  have row : ∀ i, ∑ j, W i j * (s i + a i) * (s j + a j) =
      ∑ j, W i j * s i * s j + W i k * s i * d + a i * (∑ j, W i j * s j + W i k * d) := by
    intro i
    have e : ∀ j, W i j * (s i + a i) * (s j + a j) =
        W i j * s i * s j + (W i j * s i) * a j + a i * (W i j * s j) + a i * (W i j * a j) :=
      fun j => by ring
    rw [Finset.sum_congr rfl fun j _ => e j]
    simp only [Finset.sum_add_distrib, ← Finset.mul_sum, hsa]
    ring
  have quad : ∑ i, ∑ j, W i j * (s i + a i) * (s j + a j) =
      ∑ i, ∑ j, W i j * s i * s j + 2 * d * ∑ j, W k j * s j + W k k * d ^ 2 := by
    simp only [row, Finset.sum_add_distrib]
    rw [has fun i => ∑ j, W i j * s j + W i k * d]
    have hsym : ∑ i, W i k * s i * d = d * ∑ j, W k j * s j := by
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun i _ => by rw [hW i k]; ring
    rw [hsym]
    ring
  have lin : ∑ i, θ i * (s i + a i) = ∑ i, θ i * s i + θ k * d := by
    simp only [mul_add, Finset.sum_add_distrib, hsa]
  rw [hu]
  simp only [Papers.P1.hopfieldEnergy, localField]
  rw [quad, lin]
  ring

/-- Hopfield's descent: with symmetric couplings and a non-negative self-coupling, setting a node so
    that its change agrees with its local field (`(x - s_k) h_k ≥ 0`, as the sign rule does) never
    raises the energy. -/
theorem descent (W : Fin n → Fin n → ℝ) (hW : ∀ i j, W i j = W j i) (θ s : Fin n → ℝ) (k : Fin n)
    (x : ℝ) (hkk : 0 ≤ W k k) (hx : 0 ≤ (x - s k) * localField W θ s k) :
    Papers.P1.hopfieldEnergy W θ (Function.update s k x) ≤ Papers.P1.hopfieldEnergy W θ s := by
  have h := energy_change W hW θ s k x
  nlinarith [sq_nonneg (x - s k)]

end Descent

/-! ## The negative control: same form, no symmetry

§10.5: "dimensional compatibility is necessary but not sufficient". Two nodes with
`W₀₁ = 2` and `W₁₀ = -1`: the same energy expression, the same update rule, but the coupling is not
symmetric. From `s = (1, 1)` node 1's local field is −1, so the rule sets it to −1, and the energy
rises from −½ to +½. This is P1's C-PTSD case (an asymmetric coupling is no gradient flow), met
here as the import's failure. -/

/-- The asymmetric coupling of the control. -/
def wAsym : Fin 2 → Fin 2 → ℝ := ![![0, 2], ![-1, 0]]

/-- The start, `(1, 1)`. -/
def sStart : Fin 2 → ℝ := ![1, 1]

theorem control_field : localField wAsym 0 sStart 1 = -1 := by
  simp [localField, wAsym, sStart, Fin.sum_univ_two]

/-- The rule's step (node 1 to −1, agreeing with its field) raises the energy from −½ to +½. -/
theorem control_rises :
    Papers.P1.hopfieldEnergy wAsym 0 sStart = -(1 / 2) ∧
    Papers.P1.hopfieldEnergy wAsym 0 (Function.update sStart 1 (-1)) = 1 / 2 := by
  constructor <;>
  simp [Papers.P1.hopfieldEnergy, wAsym, sStart, Fin.sum_univ_two, Function.update] <;> norm_num

/-- The control, as the row needs it: there is a coupling, a state and a step that follows the
    local field, and the energy rises. -/
theorem control : ∃ (W : Fin 2 → Fin 2 → ℝ) (s : Fin 2 → ℝ) (k : Fin 2) (x : ℝ),
    0 ≤ (x - s k) * localField W 0 s k ∧
    Papers.P1.hopfieldEnergy W 0 s < Papers.P1.hopfieldEnergy W 0 (Function.update s k x) := by
  refine ⟨wAsym, sStart, 1, -1, ?_, ?_⟩
  · rw [control_field]; norm_num [sStart]
  · rw [control_rises.1, control_rises.2]; norm_num

/-! ## The registered row (§10.3, `COID-ENG-2`) -/

/-- The row, on P1's companion (`SomaField.lean`, the coupling `W8`): the attractor landscape as
    Hopfield energy. Its premises are what Hopfield's theorem needs of the target's couplings. A
    soma-field coupling need not meet them (an asymmetric one is P1's C-PTSD), so they are checked
    for this target, not assumed for every one. -/
def rowEng : Row where
  id := "COID-ENG-2"
  source := "Hopfield energy and its asynchronous update"
  target := "the companion's attractor landscape (W8)"
  prediction := "Monotone descent under the specified update map."
  disconfirmation := "A constructed counterexample with an increasing energy step under the \
    stated rule."
  premises := (∀ i j, W8 i j = W8 j i) ∧ ∀ k, 0 ≤ W8 k k
  conclusion := ∀ (s : Fin N8 → ℝ) (k : Fin N8) (x : ℝ), 0 ≤ (x - s k) * localField W8 0 s k →
    Papers.P1.somaEnergy W8 0 (Function.update s k x) ≤ Papers.P1.somaEnergy W8 0 s
  transfer := fun h s k x hx => descent W8 h.1 0 s k x (h.2 k) hx
  control := ∃ (W : Fin 2 → Fin 2 → ℝ) (s : Fin 2 → ℝ) (k : Fin 2) (x : ℝ),
    0 ≤ (x - s k) * localField W 0 s k ∧
    Papers.P1.hopfieldEnergy W 0 s < Papers.P1.hopfieldEnergy W 0 (Function.update s k x)
  controlHolds := control

/-- The target check: `W8` is symmetric, and its diagonal is 6/5. -/
instance : Row.Holds rowEng := ⟨⟨W8_symm, fun k => by simp [W8]; norm_num⟩⟩

/-! ## The worked external example (§10.6, `COID-BS-HEAT-1`): Black-Scholes to the heat equation

Step A's change of variables, proved: `x = log S`, the time reversal `τ = (σ²/2)(T - t)`, and
`V = e^{αx+βτ} u(x, τ)` with `k = 2r/σ²`, `α = -(k-1)/2`, `β = -(k+1)²/4`. A classical solution of
the heat equation (`HeatSolution`: twice differentiable in `x`, once in `τ`, `u_τ = u_xx`) gives a
`V` with its derivatives in `S` and `t` that satisfies the Black-Scholes equation at every `S > 0`.
The paper's Step C marks the fourth assumption, "sufficient regularity for classical solution
methods", as assumed in the standard derivation: here it is the class's own fields, so the transfer
holds for every solution in the class and assumes nothing. What stays open is whether the option's
own solution is in the class (its payoff has a kink at expiry; the heat kernel smooths it for
`τ > 0`, a theorem not proved here). The negative control (Step E): the same weight and diffusion
with time running forward (`c = -σ²/2`, a backward heat equation, not parabolic) solves nothing,
already for `e^{x+τ}`. -/

section BlackScholes

/-- A classical solution of the heat equation `u_τ = u_xx`, with its derivatives: twice in `x`,
    once in `τ`, the `τ`-derivative being `u_xx`. -/
structure HeatSolution where
  u : ℝ → ℝ → ℝ
  ux : ℝ → ℝ → ℝ
  uxx : ℝ → ℝ → ℝ
  hx : ∀ x τ, HasDerivAt (fun y => u y τ) (ux x τ) x
  hxx : ∀ x τ, HasDerivAt (fun y => ux y τ) (uxx x τ) x
  hτ : ∀ x τ, HasDerivAt (fun s => u x s) (uxx x τ) τ

variable (σ r T c : ℝ)

noncomputable def bsK : ℝ := 2 * r / σ ^ 2
noncomputable def bsα : ℝ := -(bsK σ r - 1) / 2
noncomputable def bsβ : ℝ := -(bsK σ r + 1) ^ 2 / 4

noncomputable def weight (x t : ℝ) : ℝ := Real.exp (bsα σ r * x + bsβ σ r * (c * (T - t)))

variable (h : HeatSolution)

noncomputable def logValue (x t : ℝ) : ℝ := weight σ r T c x t * h.u x (c * (T - t))
noncomputable def logX (x t : ℝ) : ℝ :=
  weight σ r T c x t * (bsα σ r * h.u x (c * (T - t)) + h.ux x (c * (T - t)))
noncomputable def logXX (x t : ℝ) : ℝ :=
  weight σ r T c x t * (bsα σ r ^ 2 * h.u x (c * (T - t)) + 2 * bsα σ r * h.ux x (c * (T - t))
    + h.uxx x (c * (T - t)))
noncomputable def logT (x t : ℝ) : ℝ :=
  weight σ r T c x t * (-c) * (bsβ σ r * h.u x (c * (T - t)) + h.uxx x (c * (T - t)))

theorem weight_x (x t : ℝ) :
    HasDerivAt (fun y => weight σ r T c y t) (weight σ r T c x t * bsα σ r) x := by
  have := (((hasDerivAt_id x).const_mul (bsα σ r)).add_const (bsβ σ r * (c * (T - t)))).exp
  exact this.congr_deriv (by simp [weight])

theorem logValue_x (x t : ℝ) :
    HasDerivAt (fun y => logValue σ r T c h y t) (logX σ r T c h x t) x := by
  have := (weight_x σ r T c x t).mul (h.hx x (c * (T - t)))
  exact this.congr_deriv (by simp only [logX]; ring)

theorem logX_x (x t : ℝ) :
    HasDerivAt (fun y => logX σ r T c h y t) (logXX σ r T c h x t) x := by
  have hin := ((h.hx x (c * (T - t))).const_mul (bsα σ r)).add (h.hxx x (c * (T - t)))
  have := (weight_x σ r T c x t).mul hin
  exact this.congr_deriv (by simp only [logXX, Pi.add_apply]; ring)

theorem logValue_t (x t : ℝ) :
    HasDerivAt (fun s => logValue σ r T c h x s) (logT σ r T c h x t) t := by
  have hτ : HasDerivAt (fun s => c * (T - s)) (-c) t := by
    have := ((hasDerivAt_id t).const_sub T).const_mul c
    exact this.congr_deriv (by ring)
  have hw : HasDerivAt (fun s => weight σ r T c x s) (weight σ r T c x t * (bsβ σ r * -c)) t := by
    exact ((hτ.const_mul (bsβ σ r)).const_add (bsα σ r * x)).exp
  have hu : HasDerivAt (fun s => h.u x (c * (T - s))) (h.uxx x (c * (T - t)) * -c) t :=
    (h.hτ x (c * (T - t))).comp t hτ
  exact (hw.mul hu).congr_deriv (by simp only [logT]; ring)

/-- The bracket: the spatial part of the Black-Scholes operator in log-price, on the transform. -/
theorem bracket (hσ : σ ≠ 0) (u ux uxx : ℝ) :
    σ ^ 2 / 2 * (bsα σ r ^ 2 * u + 2 * bsα σ r * ux + uxx) + (r - σ ^ 2 / 2) * (bsα σ r * u + ux)
      - r * u = σ ^ 2 / 2 * (bsβ σ r * u + uxx) := by
  simp only [bsα, bsβ, bsK]
  field_simp
  ring

/-- The option's value, its Greeks' raw parts, in the stock price `S`. -/
noncomputable def optV (S t : ℝ) : ℝ := logValue σ r T c h (Real.log S) t
noncomputable def optS (S t : ℝ) : ℝ := logX σ r T c h (Real.log S) t / S
noncomputable def optSS (S t : ℝ) : ℝ :=
  (logXX σ r T c h (Real.log S) t - logX σ r T c h (Real.log S) t) / S ^ 2
noncomputable def optT (S t : ℝ) : ℝ := logT σ r T c h (Real.log S) t

/-- The Black-Scholes operator's value. -/
noncomputable def bsResidual (S V VS VSS Vt : ℝ) : ℝ := Vt + σ ^ 2 / 2 * S ^ 2 * VSS + r * S * VS - r * V

theorem opt_S (S t : ℝ) (hS : 0 < S) :
    HasDerivAt (fun s => optV σ r T c h s t) (optS σ r T c h S t) S := by
  have := (logValue_x σ r T c h (Real.log S) t).comp S (Real.hasDerivAt_log hS.ne')
  exact this.congr_deriv (by simp only [optS]; ring)

theorem opt_SS (S t : ℝ) (hS : 0 < S) :
    HasDerivAt (fun s => optS σ r T c h s t) (optSS σ r T c h S t) S := by
  have := ((logX_x σ r T c h (Real.log S) t).comp S (Real.hasDerivAt_log hS.ne')).div
    (hasDerivAt_id S) hS.ne'
  have hS0 : S ≠ 0 := hS.ne'
  exact this.congr_deriv (by simp only [optSS, id, Function.comp_apply]; field_simp)

theorem opt_T (S t : ℝ) :
    HasDerivAt (fun s => optV σ r T c h S s) (optT σ r T c h S t) t :=
  logValue_t σ r T c h (Real.log S) t

/-- The residual of the transform, at any clock rate `c`: `e^{αx+βτ} (σ²/2 - c) (β u + u_xx)`. -/
theorem residual (hσ : σ ≠ 0) (S t : ℝ) (hS : 0 < S) :
    bsResidual σ r S (optV σ r T c h S t) (optS σ r T c h S t) (optSS σ r T c h S t)
      (optT σ r T c h S t) =
    weight σ r T c (Real.log S) t * (σ ^ 2 / 2 - c) *
      (bsβ σ r * h.u (Real.log S) (c * (T - t)) + h.uxx (Real.log S) (c * (T - t))) := by
  have hb := bracket σ r hσ (h.u (Real.log S) (c * (T - t))) (h.ux (Real.log S) (c * (T - t)))
    (h.uxx (Real.log S) (c * (T - t)))
  have hS0 : S ≠ 0 := hS.ne'
  have e1 : ∀ A B : ℝ, σ ^ 2 / 2 * S ^ 2 * ((A - B) / S ^ 2) = σ ^ 2 / 2 * (A - B) := fun A B => by
    field_simp
  have e2 : ∀ B : ℝ, r * S * (B / S) = r * B := fun B => by field_simp
  simp only [bsResidual, optV, optS, optSS, optT, e1, e2]
  simp only [logValue, logX, logXX, logT]
  linear_combination weight σ r T c (Real.log S) t * hb

theorem weight_pos (x t : ℝ) : 0 < weight σ r T c x t := Real.exp_pos _

/-- `V`, made from `u` at clock rate `c`, solves Black-Scholes: at every price `S > 0` and time `t`
    it has the derivatives `V_S`, `V_SS` and `V_t`, and they satisfy the equation. -/
def SolvesBS : Prop :=
  ∀ S t : ℝ, 0 < S →
    HasDerivAt (fun s => optV σ r T c h s t) (optS σ r T c h S t) S ∧
    HasDerivAt (fun s => optS σ r T c h s t) (optSS σ r T c h S t) S ∧
    HasDerivAt (fun s => optV σ r T c h S s) (optT σ r T c h S t) t ∧
    bsResidual σ r S (optV σ r T c h S t) (optS σ r T c h S t) (optSS σ r T c h S t)
      (optT σ r T c h S t) = 0

/-- Step A, proved: with the time reversal `τ = (σ²/2)(T - t)` every classical solution of the heat
    equation gives, through `V = e^{αx+βτ} u(x, τ)` at `x = log S`, a solution of Black-Scholes. -/
theorem bs_of_heat (hσ : σ ≠ 0) : SolvesBS σ r T (σ ^ 2 / 2) h := fun S t hS =>
  ⟨opt_S σ r T _ h S t hS, opt_SS σ r T _ h S t hS, opt_T σ r T _ h S t,
    by rw [residual σ r T _ h hσ S t hS]; ring⟩

end BlackScholes

/-- `e^{x+τ}`: a solution of the heat equation (each derivative is itself). -/
noncomputable def expHeat : HeatSolution where
  u x τ := Real.exp (x + τ)
  ux x τ := Real.exp (x + τ)
  uxx x τ := Real.exp (x + τ)
  hx x τ := (((hasDerivAt_id x).add_const τ).exp).congr_deriv (by simp)
  hxx x τ := (((hasDerivAt_id x).add_const τ).exp).congr_deriv (by simp)
  hτ x τ := (((hasDerivAt_id τ).const_add x).exp).congr_deriv (by simp)

/-- The control: the same weight and the same diffusion without the time reversal (τ running
    forward, `c = -σ²/2`) gives no Black-Scholes solution, already for `e^{x+τ}` in the paper's
    illustrative market (σ = 0.1, r = 5%, T = 1): the residual there is `σ²(β + 1) e^{...} ≠ 0`. -/
theorem control_bs : ∃ h : HeatSolution, ¬ SolvesBS (1 / 10) (1 / 20) 1 (-((1 / 10 : ℝ) ^ 2 / 2)) h := by
  refine ⟨expHeat, fun hs => ?_⟩
  have h0 := (hs 1 0 one_pos).2.2.2
  rw [residual _ _ _ _ _ (by norm_num) 1 0 one_pos] at h0
  have hfac : ∀ a b : ℝ, bsβ (1 / 10 : ℝ) (1 / 20) * expHeat.u a b + expHeat.uxx a b =
      (bsβ (1 / 10 : ℝ) (1 / 20) + 1) * Real.exp (a + b) := fun a b => by simp only [expHeat]; ring
  rw [hfac] at h0
  have hβ : bsβ (1 / 10 : ℝ) (1 / 20) + 1 ≠ 0 := by norm_num [bsβ, bsK]
  have hc : ((1 / 10 : ℝ) ^ 2 / 2 - -((1 / 10 : ℝ) ^ 2 / 2)) ≠ 0 := by norm_num
  exact mul_ne_zero (mul_ne_zero (weight_pos _ _ _ _ _ _).ne' hc) (mul_ne_zero hβ (Real.exp_ne_zero _)) h0

/-- The registered row (§10.6), in the paper's illustrative market. -/
def rowBsHeat : Row where
  id := "COID-BS-HEAT-1"
  source := "solution class of the one-dimensional heat equation"
  target := "option value V(S,t) in quantitative finance (σ = 0.1, r = 5%, T = 1)"
  prediction := "The transform carries every classical solution of the heat equation to a solution of \
    Black-Scholes, so the heat class's solution methods apply to the option's value."
  disconfirmation := "Transformed dynamics shown not to be parabolic for the declared model \
    assumptions, or the required boundary regularity fails."
  premises := (1 / 10 : ℝ) ≠ 0
  conclusion := ∀ h : HeatSolution, SolvesBS (1 / 10) (1 / 20) 1 ((1 / 10 : ℝ) ^ 2 / 2) h
  transfer := fun hσ h => bs_of_heat (1 / 10) (1 / 20) 1 h hσ
  control := ∃ h : HeatSolution, ¬ SolvesBS (1 / 10) (1 / 20) 1 (-((1 / 10 : ℝ) ^ 2 / 2)) h
  controlHolds := control_bs

instance : Row.Holds rowBsHeat := ⟨show (1 / 10 : ℝ) ≠ 0 by norm_num⟩

/-! ## P3's claims -/

def cIdentity : Claim where
  id := "P3.coid-II"
  text := "Co-identification II: the attractor landscape is the Ising Hamiltonian (the energies \
    are one expression)."
  statement := ∀ n,
    @P1.somaEnergy n = @P1.hopfieldEnergy n ∧ @P1.isingEnergy n = @P1.hopfieldEnergy n

instance : Witness cIdentity := .of fun _ => ⟨rfl, rfl⟩

def cDescent : Claim where
  id := "P3.hopfield"
  text := "The imported theorem: with symmetric couplings and non-negative self-couplings, an \
    asynchronous update that follows the local field never raises the energy."
  statement := ∀ n (W : Fin n → Fin n → ℝ), (∀ i j, W i j = W j i) → ∀ (θ s : Fin n → ℝ)
    (k : Fin n) (x : ℝ), 0 ≤ W k k → 0 ≤ (x - s k) * localField W θ s k →
    Papers.P1.hopfieldEnergy W θ (Function.update s k x) ≤ Papers.P1.hopfieldEnergy W θ s

instance : Witness cDescent := .of fun _ W hW θ s k x hkk hx => descent W hW θ s k x hkk hx

def cNotSufficient : Claim where
  id := "P3.negative-control"
  text := "Dimensional compatibility is necessary but not sufficient: the same energy and update \
    without symmetric couplings do not descend."
  statement := ∃ (W : Fin 2 → Fin 2 → ℝ) (s : Fin 2 → ℝ) (k : Fin 2) (x : ℝ),
    0 ≤ (x - s k) * localField W 0 s k ∧
    Papers.P1.hopfieldEnergy W 0 s < Papers.P1.hopfieldEnergy W 0 (Function.update s k x)

instance : Witness cNotSufficient := .of control

def cBsHeat : Claim where
  id := "P3.bs-heat"
  text := "The worked external example's transform (§10.6, Step A): with x = log S and the time \
    reversal τ = σ²(T - t)/2, V = e^(αx+βτ) u(x, τ) solves Black-Scholes for every classical \
    solution u of the heat equation (k = 2r/σ², α = -(k-1)/2, β = -(k+1)²/4)."
  statement := ∀ (σ r T : ℝ) (h : HeatSolution), σ ≠ 0 → SolvesBS σ r T (σ ^ 2 / 2) h

instance : Witness cBsHeat := .of fun σ r T h hσ => bs_of_heat σ r T h hσ

/-- P3's claims: the identity, the source theorem, the registered row's three, the lesson; the
    external example's transform and its row's three. -/
def claims : List Claim :=
  [cIdentity, cDescent] ++ rowEng.claims ++ [cNotSufficient, cBsHeat] ++ rowBsHeat.claims

/-- P3's abstract, phrase by phrase. -/
def abstract : List (String × Claim) :=
  [("a quantity in one domain is not merely *like* a quantity in another domain, but can sometimes \
      be treated as the same mathematical object under an explicitly checked change of label",
      cIdentity),
   ("theorems about the source object become candidates for assumption-checked import into the \
      target domain", rowEng.claim),
   ("the failure modes that distinguish genuine co-identification from mere analogy",
      cNotSufficient),
   ("its rows, scope labels and disconfirmation rules are a small model in the Lean 4 proof \
      assistant", rowEng.structural)]

#status claims

#covers abstract claims

end TTLib.Papers.P3
