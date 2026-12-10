/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Basic
import TTLib.Papers.P11
import Fishing.KleinGordon

/-!
# The master equation's sign, floor by floor

The author, 1 Dec 2026: "recall the sign that neither of us could decide on? in the end we said it could change per
level ... so is this best on the dependent type? so it's auto?". The programme's reading stays undecided
(`Core.programmeReading`, 28 Nov); this module makes `byLevel` automatic: a floor's reading is not chosen but read off
its own equation (the registry's, `registry/levels/<id>.yaml`), and the one rule kept for all, the source written `-δ`
in 3D, holds whatever the floor's form.

Four forms of a floor's equation:
* **screened**, `(∇² - k²) G = -δ`: a decay (nuclear: Yukawa's `e^{-mr}/(4πr)`; cellular: the cable equation's `-λ⁻²`);
* **massless**, `∇² G = -δ` (`k = 0`): Coulomb's or Newton's `1/(4πr)` (atomic, orbital, the galaxy's Poisson);
* **oscillating**, `(∇² + k²) G = -δ` or a wave equation: a ringing (the brain's CEMI, helioseismology, the
  ringdown, seismic waves, the cosmic sound waves, gravitational waves, the light cone);
* **other**: the floor's equation is not of this form (an amplitude, a worldsheet log, Schrödinger's bound states,
  Langevin, alignment, reaction-diffusion, convection).

Two findings follow. On gravity's floors the equation is Poisson's (`k = 0`), where the two readings coincide:
there the sign does not arise (`massless_both`), and Newton is exact. And floors of different forms are not similar
in scale time (`ScaleTime.not_similar`): the sign decides which floors share a clock's picture. `Core.levelReading`'s
sector guess (earth and cosmos screened, the rest oscillating) was superseded by `floorForm` and removed at the full
build of 1 Dec.

The reading by regime (ISS-142, decided 9 Dec, `Core.programmeReading`): one equation gives both readings, each in its
regime (`regime`, the last section); a floor's form is its usual regime.
-/

namespace TTLib.Chapters.Reading

open TTLib Real Filter Topology

/-- The form of a floor's equation. -/
inductive Form where
  | screened | massless | oscillating | other
  deriving DecidableEq, Repr

/-- Each floor's form, read off its own equation (the USF model universal-20-branch's 21 floors). -/
def floorForm : String → Form
  | "quantum-foam" => .other          -- G_P(x,x') = ⟨x|G|x'⟩, an amplitude
  | "string-boundary" => .other       -- G = -(α'/2) log|s - s'|², a worldsheet
  | "nuclear" => .screened            -- G_Y(r) = e^{-mr}/(4πr), Yukawa
  | "atomic" => .massless             -- G_C(r) = 1/(4πr), Coulomb
  | "molecular" => .other             -- Hψ = Eψ, bound states
  | "cellular-synaptic" => .screened  -- (∂ₓ² - λ⁻²)V = I, the cable equation
  | "whole-brain-cemi" => .oscillating -- (∇² + k²_CEMI) G = -δ
  | "human-vertebrate" => .other      -- γ ė = -∇H(e) + √(2D) ξ + J, Langevin
  | "animal-swarm" => .other          -- ∂ₜv + λ(v·∇)v = ..., alignment
  | "society-city" => .other          -- ∂ₜu = D∇²u + f(u), reaction-diffusion
  | "geological" => .oscillating      -- ρ ∂ₜₜu = C ∂∂u, elastic waves
  | "planetary" => .other             -- ρ Dₜu = -∇P + η∇²u + ..., convection
  | "orbital-system" => .massless     -- G(r) = -Gm/r, Newton
  | "stellar" => .oscillating         -- (∇² + k₁₃²) G = -δ, helioseismology
  | "compact-object" => .oscillating  -- G(t) ∝ e^{-t/τ} cos(ωt), the ringdown
  | "galactic-disc" => .massless      -- ∇²Φ = 4πGρ, Poisson
  | "galactic-halo" => .massless      -- ∇²Φ = 4πGρ_halo, Poisson
  | "galaxy-cluster" => .oscillating  -- (∂η² + 2H∂η - c_s²∇²) G, the sound waves
  | "cosmic-filaments" => .oscillating -- the same kernel, the web's
  | "observable-universe" => .oscillating -- □h = -16πG T, gravitational waves
  | "cosmic-web" => .oscillating      -- θ(t - t') δ((x - x')²)/(2π), the light cone
  | _ => .other

/-- The floors, in the model's order. -/
def floors : List String :=
  ["quantum-foam", "string-boundary", "nuclear", "atomic", "molecular", "cellular-synaptic", "whole-brain-cemi",
   "human-vertebrate", "animal-swarm", "society-city", "geological", "planetary", "orbital-system", "stellar",
   "compact-object", "galactic-disc", "galactic-halo", "galaxy-cluster", "cosmic-filaments", "observable-universe",
   "cosmic-web"]

/-- The reading a floor gives `Core.Reading`: its own where the sign arises; none where `k = 0` (both coincide) or
    the equation is of another form. -/
def floorReading (floor : String) : Option Core.Reading :=
  match floorForm floor with
  | .screened => some .screened
  | .oscillating => some .oscillating
  | .massless | .other => none

/-- The screened response, `e^{-kr}/(4πr)`. -/
noncomputable def screenedGreen (k r : ℝ) : ℝ := exp (-(k * r)) / (4 * π * r)

/-- The massless response, `1/(4πr)`. -/
noncomputable def masslessGreen (r : ℝ) : ℝ := 1 / (4 * π * r)

/-- A floor's Green's function, by its form (the oscillating one is P11's). -/
noncomputable def greenOf : Form → ℝ → ℝ → ℝ
  | .screened => screenedGreen
  | .massless => fun _ r => masslessGreen r
  | .oscillating => Papers.P11.green
  | .other => fun _ _ => 0

theorem screened_deriv (k : ℝ) {r : ℝ} (hr : r ≠ 0) :
    HasDerivAt (screenedGreen k) ((-(k * r) - 1) * exp (-(k * r)) / (4 * π * r ^ 2)) r := by
  have h1 : HasDerivAt (fun r => exp (-(k * r))) (exp (-(k * r)) * -(k * 1)) r :=
    (((hasDerivAt_id' r).const_mul k).neg).exp
  have h2 : HasDerivAt (fun r => 4 * π * r) (4 * π * 1) r := (hasDerivAt_id' r).const_mul (4 * π)
  have hne : 4 * π * r ≠ 0 := mul_ne_zero (by positivity) hr
  refine (h1.div h2 hne).congr_deriv ?_
  field_simp

theorem screened_flux_limit (k : ℝ) :
    Tendsto (fun r => 4 * π * r ^ 2 * deriv (screenedGreen k) r) (𝓝[>] 0) (𝓝 (-1)) := by
  have hc : Continuous (fun r : ℝ => (-(k * r) - 1) * exp (-(k * r))) := by fun_prop
  have h := (hc.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Set.Ioi 0))
  simp only [mul_zero, neg_zero, zero_sub, exp_zero, mul_one] at h
  refine h.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with r hr
  have hr' : r ≠ 0 := ne_of_gt hr
  rw [(screened_deriv k hr').deriv]
  field_simp

theorem massless_flux_limit :
    Tendsto (fun r => 4 * π * r ^ 2 * deriv masslessGreen r) (𝓝[>] 0) (𝓝 (-1)) := by
  refine tendsto_const_nhds.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with r hr
  have hr' : r ≠ 0 := ne_of_gt hr
  have h2 : HasDerivAt (fun r => 4 * π * r) (4 * π * 1) r := (hasDerivAt_id' r).const_mul (4 * π)
  have hne : 4 * π * r ≠ 0 := mul_ne_zero (by positivity) hr'
  have hd : HasDerivAt masslessGreen (-(4 * π * 1) / (4 * π * r) ^ 2) r :=
    (h2.inv hne).congr_of_eventuallyEq (Filter.Eventually.of_forall fun x => by simp [masslessGreen])
  rw [hd.deriv]
  field_simp

/-- The one rule kept for all (28 Nov): whatever a floor's form, where its equation is of the field's form the flux
    out of a small sphere tends to `-1`, so its source is `-δ`. -/
theorem source_is_minus_delta (f : Form) (hf : f ≠ .other) (k : ℝ) :
    Tendsto (fun r => 4 * π * r ^ 2 * deriv (greenOf f k) r) (𝓝[>] 0) (𝓝 (-1)) := by
  cases f with
  | screened => exact screened_flux_limit k
  | massless => exact massless_flux_limit
  | oscillating => exact Papers.P11.flux_limit k
  | other => exact absurd rfl hf

/-- Where `k = 0` the two readings coincide, and both are the massless one: on gravity's floors the sign does not
    arise. -/
theorem massless_both (r : ℝ) :
    greenOf .screened 0 r = greenOf .oscillating 0 r ∧ greenOf .screened 0 r = greenOf .massless 0 r := by
  simp [greenOf, screenedGreen, Papers.P11.green, masslessGreen]

/-- The census of the forms: 2 screened, 4 massless, 8 oscillating, 7 of another form. -/
theorem census :
    (floors.filter (floorForm · = .screened)).length = 2 ∧ (floors.filter (floorForm · = .massless)).length = 4 ∧
      (floors.filter (floorForm · = .oscillating)).length = 8 ∧ (floors.filter (floorForm · = .other)).length = 7 ∧
      floors.length = 21 := by decide

def cSource : Claim where
  id := "Reading.source"
  text := "Whatever a floor's form (screened, massless or oscillating), its Green's function's flux out of a small \
    sphere tends to -1: the source is -δ on every floor (the rule of 28 Nov, by level)."
  statement := ∀ (f : Form) (k : ℝ), f ≠ .other →
    Tendsto (fun r => 4 * π * r ^ 2 * deriv (greenOf f k) r) (𝓝[>] 0) (𝓝 (-1))

instance : Witness cSource := .of fun f k hf => source_is_minus_delta f hf k

def cMassless : Claim where
  id := "Reading.massless-both"
  text := "At k = 0 the screened and the oscillating readings coincide with Newton's and Coulomb's 1/(4πr): on the \
    floors whose equation is Poisson's (atomic, orbital, the galaxy) the sign does not arise."
  statement := ∀ r : ℝ, greenOf .screened 0 r = greenOf .oscillating 0 r ∧ greenOf .screened 0 r = greenOf .massless 0 r

instance : Witness cMassless := .of massless_both

def cCensus : Claim where
  id := "Reading.census"
  text := "Read off their own equations, the 21 floors are 2 screened (nuclear, cellular), 4 massless (atomic, \
    orbital, the galactic disc and halo), 8 oscillating and 7 of another form."
  statement := (floors.filter (floorForm · = .screened)).length = 2 ∧ (floors.filter (floorForm · = .massless)).length = 4 ∧
    (floors.filter (floorForm · = .oscillating)).length = 8 ∧ (floors.filter (floorForm · = .other)).length = 7 ∧
    floors.length = 21

instance : Witness cCensus := .of census

/-! ## The field's rank, floor by floor

The first of the three gaps the 22 Nov chat said Moriarty would flag in the master equation (recalled 27 Nov): scalar
against tensor. The master equation is a scalar's; a floor's own field may be a vector (electromagnetism, a flock's or
a fluid's velocity, a rock's displacement) or a tensor (the metric's perturbation: gravity, its waves, the ringdown).
The reduction is textbook and is assumed here as a microtheory, not proved: in the Lorenz gauge every component of the
electromagnetic potential obeys the scalar wave equation (`□A_μ = -μ₀ J_μ`; Jackson, Classical Electrodynamics, 6.3),
and in the harmonic gauge every component of the weak-field metric perturbation does (`□h̄_μν = -16πG T_μν`; Carroll,
Spacetime and Geometry, 7.1). Under it, a vector or tensor floor's form applies component by component. -/

/-- The rank of a floor's own field: a scalar, a vector, a tensor, or a state in an internal space (not a field in
    space). -/
inductive Rank where
  | scalar | vector | tensor | internal
  deriving DecidableEq, Repr

/-- Each floor's rank, read off the field its equation is written for. -/
def floorRank : String → Rank
  | "quantum-foam" => .scalar          -- an amplitude
  | "string-boundary" => .scalar       -- the worldsheet propagator, per component of X^μ
  | "nuclear" => .scalar               -- Yukawa's field (spin 0)
  | "atomic" => .vector                -- Coulomb's potential, the time component of A_μ
  | "molecular" => .scalar             -- the wavefunction ψ
  | "cellular-synaptic" => .scalar     -- the membrane potential V
  | "whole-brain-cemi" => .vector      -- the electromagnetic field
  | "human-vertebrate" => .internal    -- the emotional state e, in its own space
  | "animal-swarm" => .vector          -- the velocity field v
  | "society-city" => .scalar          -- a density u
  | "geological" => .vector            -- the displacement u_i (its stiffness C_ijkl a coefficient)
  | "planetary" => .vector             -- the velocity u
  | "orbital-system" => .tensor        -- Newton's potential, the metric's h₀₀ in the weak field
  | "stellar" => .scalar               -- the pressure's p-modes
  | "compact-object" => .tensor        -- the ringdown, the metric's perturbation
  | "galactic-disc" => .tensor         -- Poisson's Φ, the metric's h₀₀
  | "galactic-halo" => .tensor         -- Poisson's Φ, the metric's h₀₀
  | "galaxy-cluster" => .scalar        -- the density perturbation (its scalar modes)
  | "cosmic-filaments" => .scalar      -- the density perturbation (its scalar modes)
  | "observable-universe" => .tensor   -- h_μν, gravitational waves
  | "cosmic-web" => .scalar            -- the retarded light-cone propagator, as written
  | _ => .scalar

/-- That a field's components obey its floor's scalar equation (the reduction's content, kept abstract). -/
opaque ComponentsObeyScalar : Rank → Prop

/-- The gauge microtheory: in the Lorenz and harmonic gauges a vector's and a tensor's components obey the scalar
    equation (Jackson 6.3; Carroll 7.1). Sourced physics, assumed, not proved here. -/
class Gauged : Prop where
  reduce : ∀ r : Rank, (r = .vector ∨ r = .tensor) → ComponentsObeyScalar r

/-- Under the gauges, every vector or tensor floor's field obeys its own floor's form, component by component. -/
theorem floor_reduces [Gauged] (floor : String) (h : floorRank floor = .vector ∨ floorRank floor = .tensor) :
    ComponentsObeyScalar (floorRank floor) :=
  Gauged.reduce _ h

/-- The census of the ranks: 10 scalar, 5 vector, 5 tensor, 1 internal. -/
theorem rank_census :
    (floors.filter (floorRank · = .scalar)).length = 10 ∧ (floors.filter (floorRank · = .vector)).length = 5 ∧
      (floors.filter (floorRank · = .tensor)).length = 5 ∧ (floors.filter (floorRank · = .internal)).length = 1 := by
  decide

/-- The tensor floors are gravity's, and none of them is screened: massless where Newton holds, oscillating where
    the metric rings. -/
theorem tensor_floors_unscreened :
    ∀ f ∈ floors, floorRank f = .tensor → floorForm f = .massless ∨ floorForm f = .oscillating := by
  decide

def cReduces : Claim where
  id := "Reading.rank-reduces"
  text := "Scalar against tensor: in the Lorenz and harmonic gauges (assumed: Jackson 6.3, Carroll 7.1) every vector or tensor floor's field obeys its floor's scalar form component by component."
  statement := ∀ [Gauged] (floor : String), (floorRank floor = .vector ∨ floorRank floor = .tensor) →
    ComponentsObeyScalar (floorRank floor)

instance : Witness cReduces := .of fun floor h => floor_reduces floor h

def cRanks : Claim where
  id := "Reading.rank-census"
  text := "The 21 floors' fields: 10 scalar, 5 vector, 5 tensor (gravity's), 1 internal (the body's emotional state); no tensor floor is screened."
  statement := ((floors.filter (floorRank · = .scalar)).length = 10 ∧ (floors.filter (floorRank · = .vector)).length = 5 ∧
      (floors.filter (floorRank · = .tensor)).length = 5 ∧ (floors.filter (floorRank · = .internal)).length = 1) ∧
    ∀ f ∈ floors, floorRank f = .tensor → floorForm f = .massless ∨ floorForm f = .oscillating

instance : Witness cRanks := .of ⟨rank_census, tensor_floors_unscreened⟩

/-! ## The reading by regime

The author's decision of 9 Dec (ISS-142, D): both readings, from one equation. In the master equation's Klein-Gordon
form, `(∂ₜ²/v² - ∇² + k²) Φ = J`, a disturbance of frequency `ω` has the spatial wavenumber `p` with
`ω² = v²(p² + k²)` (the dispersion, `Fishing.KleinGordon.dispersion`). Faster than the floor's own frequency `kv`, `p`
is real: the disturbance travels, the oscillating reading. Slower, `p² < 0`: it decays over a range `1/κ`,
`ω² = v²(k² - κ²)`, the screened reading; a static source is screened over `1/k`. -/

/-- The reading a disturbance of frequency `ω` gets on a floor of wavenumber `k` and speed `v`. -/
noncomputable def regime (ω k v : ℝ) : Core.Reading :=
  if (k * v) ^ 2 < ω ^ 2 then .oscillating else .screened

theorem regime_oscillating_iff (ω k v : ℝ) : regime ω k v = .oscillating ↔ (k * v) ^ 2 < ω ^ 2 := by
  unfold regime
  split_ifs with h <;> simp [h]

theorem regime_screened_of_slow {ω k v : ℝ} (h : ω ^ 2 < (k * v) ^ 2) : regime ω k v = .screened := by
  unfold regime
  rw [if_neg (not_lt.mpr h.le)]

/-- Faster than `kv`, the disturbance travels: a real wavenumber `p > 0` with `ω² = v²(p² + k²)`. -/
theorem fast_travels {v : ℝ} (hv : v ≠ 0) {k ω : ℝ} (h : (k * v) ^ 2 < ω ^ 2) :
    ∃ p : ℝ, 0 < p ∧ ω ^ 2 = v ^ 2 * (p ^ 2 + k ^ 2) := by
  have hv2 : 0 < v ^ 2 := lt_of_le_of_ne (sq_nonneg v) (Ne.symm (pow_ne_zero 2 hv))
  have hpos : 0 < ω ^ 2 / v ^ 2 - k ^ 2 := by
    rw [sub_pos, lt_div_iff₀ hv2]
    linarith [show (k * v) ^ 2 = k ^ 2 * v ^ 2 by ring]
  refine ⟨Real.sqrt (ω ^ 2 / v ^ 2 - k ^ 2), Real.sqrt_pos.mpr hpos, ?_⟩
  rw [Real.sq_sqrt hpos.le]
  field_simp
  ring

/-- Slower than `kv`, it is screened: a range `1/κ`, `κ > 0`, with `ω² = v²(k² - κ²)`. -/
theorem slow_screened {v : ℝ} (hv : v ≠ 0) {k ω : ℝ} (h : ω ^ 2 < (k * v) ^ 2) :
    ∃ κ : ℝ, 0 < κ ∧ ω ^ 2 = v ^ 2 * (k ^ 2 - κ ^ 2) := by
  have hv2 : 0 < v ^ 2 := lt_of_le_of_ne (sq_nonneg v) (Ne.symm (pow_ne_zero 2 hv))
  have hpos : 0 < k ^ 2 - ω ^ 2 / v ^ 2 := by
    rw [sub_pos, div_lt_iff₀ hv2]
    linarith [show (k * v) ^ 2 = k ^ 2 * v ^ 2 by ring]
  refine ⟨Real.sqrt (k ^ 2 - ω ^ 2 / v ^ 2), Real.sqrt_pos.mpr hpos, ?_⟩
  rw [Real.sq_sqrt hpos.le]
  field_simp
  ring

/-- A static source is screened, over the range `1/k`: the only `κ > 0` is `k`. -/
theorem static_range {v : ℝ} (hv : v ≠ 0) {k : ℝ} (hk : 0 < k) :
    regime 0 k v = .screened ∧ ∀ κ : ℝ, 0 < κ → (0 : ℝ) ^ 2 = v ^ 2 * (k ^ 2 - κ ^ 2) → κ = k := by
  refine ⟨regime_screened_of_slow ?_, fun κ hκ h => ?_⟩
  · have : 0 < (k * v) ^ 2 := lt_of_le_of_ne (sq_nonneg _) (Ne.symm (pow_ne_zero 2 (mul_ne_zero hk.ne' hv)))
    simpa using this
  · have h1 : v ^ 2 * (k ^ 2 - κ ^ 2) = 0 := by rw [← h]; ring
    rcases mul_eq_zero.mp h1 with h2 | h2
    · exact absurd h2 (pow_ne_zero 2 hv)
    · have h3 : (k - κ) * (k + κ) = 0 := by rw [← h2]; ring
      rcases mul_eq_zero.mp h3 with h4 | h4
      · linarith
      · linarith

def cRegime : Claim where
  id := "Reading.regime"
  text := "One equation, both readings (ISS-142, decided 9 Dec): in the master equation's Klein-Gordon form a \
    disturbance faster than the floor's own frequency kv travels as a wave (a real wavenumber p, ω² = v²(p² + k²)), a \
    slower one is screened (a range 1/κ, ω² = v²(k² - κ²)), and a static source is screened over 1/k."
  statement := ∀ v k ω : ℝ, v ≠ 0 →
    (regime ω k v = .oscillating → ∃ p : ℝ, 0 < p ∧ ω ^ 2 = v ^ 2 * (p ^ 2 + k ^ 2)) ∧
    (ω ^ 2 < (k * v) ^ 2 → regime ω k v = .screened ∧ ∃ κ : ℝ, 0 < κ ∧ ω ^ 2 = v ^ 2 * (k ^ 2 - κ ^ 2))

instance : Witness cRegime := .of fun v k ω hv =>
  ⟨fun h => fast_travels hv ((regime_oscillating_iff ω k v).mp h),
   fun h => ⟨regime_screened_of_slow h, slow_screened hv h⟩⟩

/-! ## The damping, floor by floor

ISS-142 and ISS-130's kernel decision (9 Dec): as a memory in real time the kernel is the damped equation's,
`γ ∂ₜΦ` added, with `τₘ = 2/γ` (`Fishing.KleinGordon.damped_solves`, `damped_envelope`). Each floor's `γ` is read off
its own response time, registry/levels' `response_time` (sourced per floor, its basis named there): `γ = 2/τ`. That
reading is interpretive (the floor's response time taken as its memory time); what follows is proved: after one
response time a floor's memory has fallen to at most `1/e`. -/

/-- Each floor's response time, as the power of ten in seconds (registry/levels/<id>.yaml `response_time`). -/
def floorResponseExp : String → ℤ
  | "quantum-foam" => -44 | "string-boundary" => -41 | "nuclear" => -23 | "atomic" => -16 | "molecular" => -13
  | "cellular-synaptic" => -3 | "whole-brain-cemi" => -1 | "human-vertebrate" => 1 | "animal-swarm" => 0
  | "society-city" => 6 | "geological" => 13 | "planetary" => 3 | "orbital-system" => 7 | "stellar" => 2
  | "compact-object" => -3 | "galactic-disc" => 16 | "galactic-halo" => 17 | "galaxy-cluster" => 17
  | "cosmic-filaments" => 17 | "observable-universe" => 17 | "cosmic-web" => 17
  | _ => 0

/-- A floor's response time in seconds. -/
noncomputable def floorTau (f : String) : ℝ := (10 : ℝ) ^ floorResponseExp f

/-- A floor's damping, `γ = 2/τ`. -/
noncomputable def floorDamping (f : String) : ℝ := 2 / floorTau f

theorem floorTau_pos (f : String) : 0 < floorTau f := zpow_pos (by norm_num) _

/-- The memory time `2/γ` is the floor's response time. -/
theorem memory_time (f : String) : 2 / floorDamping f = floorTau f := by
  have h := (floorTau_pos f).ne'
  unfold floorDamping; field_simp

/-- After one response time a floor's damped memory has fallen to at most `1/e`, whatever its frequency. -/
theorem memory_fades (f : String) (Ω : ℝ) :
    |Fishing.KleinGordon.damped (floorDamping f) Ω (floorTau f)| ≤ Real.exp (-1) := by
  have h := (floorTau_pos f).ne'
  have e : -(floorDamping f / 2) * floorTau f = -1 := by unfold floorDamping; field_simp
  simpa [e] using Fishing.KleinGordon.damped_envelope (floorDamping f) Ω (floorTau f)

def cDamping : Claim where
  id := "Reading.damping"
  text := "The damping per floor (ISS-142): each floor's γ read off its own response time, γ = 2/τ (an interpretive \
    reading of the registry's sourced times); then the memory time 2/γ is the floor's response time, and after one \
    response time the damped memory has fallen to at most 1/e, at any frequency."
  statement := ∀ f : String, 2 / floorDamping f = floorTau f ∧
    ∀ Ω : ℝ, |Fishing.KleinGordon.damped (floorDamping f) Ω (floorTau f)| ≤ Real.exp (-1)

instance : Witness cDamping := .of fun f => ⟨memory_time f, memory_fades f⟩

/-- The sign and the rank by level's claims, the reading by regime and the damping. -/
def claims : List Claim := [cSource, cMassless, cCensus, cReduces, cRanks, cRegime, cDamping]

#status claims

end TTLib.Chapters.Reading
