/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib
import Method
import Fishing.KaluzaKlein

/-!
# Fishing: the floors of another form, linearised (USC; ISS-126, ISS-141)

The floor type (TTLib/Chapters/Reading.lean, 1 Dec 2026) reads each floor's form off its own equation: screened, massless,
oscillating, or of another form. Seven are of another form (the bait, bld/sherlock/bait-floors.md). Linearised round a
steady state, the textbook's way, each falls into one of the three; checked here where the calculus is short:

1. `oscillating_mode`, `evanescent_mode`: the molecular floor's Schrödinger equation with a constant potential is
   oscillating where E > V (ψ = cos kx, ψ'' = -k²ψ) and screened where E < V (ψ = e^{-κx}, ψ'' = κ²ψ): the classically
   allowed and forbidden regions. The forbidden one is where tunnelling lives (P11's WKB): the barrier is screened.
2. `relaxation`: the body's Langevin equation near a minimum is a relaxation, x = x₀ e^{-γt}: screened in time
   (Ornstein-Uhlenbeck's drift).
3. `reaction_diffusion_screened`: the city's reaction-diffusion round a stable state (f'(u*) = -a < 0): D u'' - a u = 0
   is solved by e^{-κx} with κ = √(a/D): screened, its range √(D/a).
4. `sound_mode`: the flock's alignment linearised (Toner and Tu 1995) carries sound: cos(kx - kct) has u_tt = c² u_xx:
   oscillating.
5. `below_onset`: convection below onset (the Rayleigh number under its critical value, Rayleigh 1916; Chandrasekhar
   1961) damps every perturbation, e^{σt} with σ < 0: screened in time; above onset the rolls grow.
6. `worldsheet_flux`: the worldsheet's propagator -(1/2π) log r is the 2D massless one: its flux through a circle,
   2πr G'(r), is -1 at every r: the -δ rule of the floor type, in two dimensions.
The quantum foam's amplitude stays assumed massless (a free field), as the bait says.
-/

open Real

namespace Fishing.Linear

/-- 1a. Oscillating where E > V: the second derivative of cos(kx) is -k² cos(kx). -/
theorem oscillating_mode (k x : ℝ) :
    HasDerivAt (fun x => -(k * Real.sin (k * x))) (-(k ^ 2) * Real.cos (k * x)) x :=
  Fishing.KaluzaKlein.dy2 k x

theorem evanescent_d1 (κ x : ℝ) : HasDerivAt (fun x => Real.exp (-(κ * x))) (-κ * Real.exp (-(κ * x))) x := by
  have h : HasDerivAt (fun x => Real.exp (-(κ * x))) (Real.exp (-(κ * x)) * -(κ * 1)) x :=
    (((hasDerivAt_id' x).const_mul κ).neg).exp
  refine h.congr_deriv ?_
  ring

/-- 1b. Screened where E < V: the second derivative of e^{-κx} is κ² e^{-κx}. -/
theorem evanescent_mode (κ x : ℝ) :
    HasDerivAt (fun x => -κ * Real.exp (-(κ * x))) (κ ^ 2 * Real.exp (-(κ * x))) x := by
  have h := (evanescent_d1 κ x).const_mul (-κ)
  refine h.congr_deriv ?_
  ring

/-- 2. The relaxation: x(t) = x₀ e^{-γt} has ẋ = -γ x. -/
theorem relaxation (x₀ γ t : ℝ) :
    HasDerivAt (fun t => x₀ * Real.exp (-(γ * t))) (-γ * (x₀ * Real.exp (-(γ * t)))) t := by
  have h := (evanescent_d1 γ t).const_mul x₀
  refine h.congr_deriv ?_
  ring

/-- 3. Reaction-diffusion round a stable state: with κ = √(a/D), D κ² e^{-κx} - a e^{-κx} = 0. -/
theorem reaction_diffusion_screened {a D : ℝ} (ha : 0 ≤ a) (hD : 0 < D) (x : ℝ) :
    D * ((Real.sqrt (a / D)) ^ 2 * Real.exp (-(Real.sqrt (a / D) * x))) - a * Real.exp (-(Real.sqrt (a / D) * x)) = 0 := by
  rw [Real.sq_sqrt (div_nonneg ha hD.le)]
  field_simp
  ring

/-- 4. Sound in the flock: along t, cos(a - b t) has second derivative -b² cos(a - b t). -/
theorem sound_d1 (a b t : ℝ) : HasDerivAt (fun t => Real.cos (a - b * t)) (b * Real.sin (a - b * t)) t := by
  have h := (((hasDerivAt_id' t).const_mul b).const_sub a).cos
  refine h.congr_deriv ?_
  ring

theorem sound_mode (a b t : ℝ) :
    HasDerivAt (fun t => b * Real.sin (a - b * t)) (-(b ^ 2) * Real.cos (a - b * t)) t := by
  have h := ((((hasDerivAt_id' t).const_mul b).const_sub a).sin).const_mul b
  refine h.congr_deriv ?_
  ring

/-- 4b. So u = cos(kx - kct) has u_tt = -(kc)² u = c² (-k² u) = c² u_xx: a wave at speed c. -/
theorem wave_speed (k c u : ℝ) : -((k * c) ^ 2) * u = c ^ 2 * (-(k ^ 2) * u) := by ring

/-- 5. Below onset every perturbation decays: e^{σt} < 1 for σ < 0 and t > 0. -/
theorem below_onset {σ t : ℝ} (hσ : σ < 0) (ht : 0 < t) : Real.exp (σ * t) < 1 :=
  calc Real.exp (σ * t) < Real.exp 0 := Real.exp_lt_exp.mpr (mul_neg_of_neg_of_pos hσ ht)
    _ = 1 := Real.exp_zero

/-- 6. The worldsheet's propagator -(1/2π) log r: its flux through a circle is -1 at every radius. -/
theorem worldsheet_flux {r : ℝ} (hr : 0 < r) :
    HasDerivAt (fun r => -(Real.log r) / (2 * π)) (-(1 / r) / (2 * π)) r ∧ 2 * π * r * (-(1 / r) / (2 * π)) = -1 := by
  refine ⟨((Real.hasDerivAt_log hr.ne').neg.div_const (2 * π)).congr_deriv (by simp), ?_⟩
  field_simp

/-- The catch as a row: linearised, the seven floors of another form fall into the floor type's forms. -/
def row : Method.Row where
  id := "COID-LIN-1"
  source := "linearisation round a steady state (the textbook's: Schrödinger with a constant potential, Ornstein-Uhlenbeck, reaction-diffusion, Toner-Tu, Rayleigh-Bénard, the 2D propagator)"
  target := "the seven floors of another form in TTLib/Chapters/Reading.lean: molecular, human-vertebrate, society-city, animal-swarm, planetary, string-boundary, quantum-foam"
  signature := [(.operatorForm, "linearised, each floor's operator is ∂² ± k² (or its time-relaxation analogue)"),
    (.poles, "oscillating: real k; screened: imaginary k (a decay length); massless: k = 0")]
  imported := "molecular: oscillating where E > V, screened where E < V; human-vertebrate: screened (relaxation); society-city: screened, range √(D/a); animal-swarm: oscillating (sound); planetary: screened below onset; string-boundary: massless in 2D (flux -1); quantum-foam: massless (assumed)"
  assumptions := [
    ⟨"molecular, E > V: oscillating", .lean ``Fishing.Linear.oscillating_mode⟩,
    ⟨"molecular, E < V: screened (the tunnelling barrier)", .lean ``Fishing.Linear.evanescent_mode⟩,
    ⟨"human-vertebrate near a minimum: a relaxation", .lean ``Fishing.Linear.relaxation⟩,
    ⟨"society-city round a stable state: screened", .lean ``Fishing.Linear.reaction_diffusion_screened⟩,
    ⟨"animal-swarm: sound modes", .lean ``Fishing.Linear.sound_mode⟩,
    ⟨"planetary below onset: damped", .lean ``Fishing.Linear.below_onset⟩,
    ⟨"string-boundary: the 2D massless propagator, flux -1", .lean ``Fishing.Linear.worldsheet_flux⟩,
    ⟨"the linearisation is valid near the steady state (small perturbations)",
      .cited "the textbook's linear stability analysis (e.g. Strogatz, Nonlinear Dynamics and Chaos; Cross and Hohenberg 1993)"⟩,
    ⟨"quantum-foam: the amplitude of a free (massless) field", .assumed "the registry's ⟨x|G|x'⟩ names no field; massless is the default"⟩,
    ⟨"planetary: the onset is Rayleigh's critical number", .cited "Rayleigh 1916; Chandrasekhar 1961 (Ra_c ≈ 1708, rigid walls)"⟩]
  prediction := "each of the seven floors, linearised, behaves as its form says: a decay length where screened, waves where oscillating, a constant flux where massless"
  disconfirmation := "a floor whose linear response contradicts its form (rule 3), e.g. waves in the city's linear regime"
  negativeControl := ⟨"far from a steady state (a city in transition, convection far above onset) the linear forms do not hold: turbulence and pattern selection are nonlinear",
    .cited "Cross and Hohenberg 1993, pattern formation outside of equilibrium"⟩

#guard row.wellFormed

#print axioms reaction_diffusion_screened
#print axioms worldsheet_flux

end Fishing.Linear
