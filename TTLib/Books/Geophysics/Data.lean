/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Geophysics.Formal
import TTLib.Books.Geophysics.Catalogue
import TTLib.Books.Geophysics.Synthetic

/-!
# Geophysics: the thesis, the checks and the data, judged (ISS-176, the pilot)

The book's thesis (the author's operator for it, 11 Dec: "the elastodynamic Green's tensor; Gutenberg-Richter a
constraint, not derived"), and what this module decides about it:

* **The formal core** (`Formal`): a source through the 1D Green's function is d'Alembert's solution; Green's functions
  are retrieved from noise from both sides (half from one side); and a moment law's exponent β gives b = 3β/2
  (`Formal.b_from_moment`).
* **The data** (`Catalogue`, the Swiss Seismological Service's catalogue, 2010 to 2024, written by
  books/T-Theory/geophysics/sed_bvalues.py): each region's b agrees with the maximum-likelihood formula
  (`mle_agrees`), and the predictions pre-registered before the data was fetched (ISSUES.md, ISS-176, commit ef2fa814)
  are decided here: P1 (Switzerland's b in [0.8, 1.2]) refuted, narrowly; P2 (the Valais above the northern foreland,
  the 95% intervals apart) holds; P3 (b tracks the spectral gap) open: no measurable gap is defined for a fault
  population.
* **The synthetic test** (`Synthetic`, written by books/T-Theory/geophysics/ofc_kramers.py): one patch failing by
  barrier crossing gives one event size, no magnitude law (`cD1`); in Olami, Feder and Christensen's lattice the
  stress passed between patches sets b, falling as the coupling rises (`cD2`); failing by noise-driven escape
  (Arrhenius) keeps the power law and moves b little (`cD3`); no run of this small lattice reaches Switzerland's b
  (`cD4`).
-/

namespace TTLib.Books.Geophysics.Data

open TTLib Catalogue

/-- log₁₀ e to eight places, the maximum-likelihood formula's constant. -/
def log10e : ℚ := 43429448 / 100000000

/-- Each region's b is the formula's, b (mean - (Mc - 0.05)) = log₁₀ e, within the four places it is written to. -/
def mleAgrees (r : Region) : Prop :=
  |r.b * (r.mean - (r.mc - 1 / 20)) - log10e| ≤ 1 / 1000

theorem mle_agrees : ∀ r ∈ regions, mleAgrees r := by
  intro r hr
  simp only [regions, List.mem_cons, List.not_mem_nil, or_false] at hr
  rcases hr with rfl | rfl | rfl | rfl <;>
    norm_num [mleAgrees, log10e, abs_le, switzerland, valais, foreland, glarus]

def cMLE : Claim where
  id := "Geophysics.data-mle"
  text := "Each region's b (the Swiss catalogue, 2010 to 2024) is Aki and Utsu's maximum-likelihood estimate from its \
    events at or above the completeness magnitude."
  statement := ∀ r ∈ regions, mleAgrees r

instance : Witness cMLE := .of mle_agrees

def cP1 : Claim where
  id := "Geophysics.data-p1"
  text := "Pre-registered P1, the constraint: Switzerland's b lies in [0.8, 1.2]."
  statement := 4 / 5 ≤ switzerland.b ∧ switzerland.b ≤ 6 / 5

/-- Refuted, narrowly: b = 0.798 (its 95% interval 0.781 to 0.814 reaches 0.8). -/
instance : Refutation cP1 := .of (by norm_num [cP1, switzerland])

def cP2 : Claim where
  id := "Geophysics.data-p2"
  text := "Pre-registered P2, the stress association (Schorlemmer et al. 2005): b in the extensional Valais exceeds b \
    in the northern foreland, the 95% intervals apart."
  statement := foreland.hi < valais.lo

instance : Witness cP2 := .of (by norm_num [cP2, foreland, valais])

/-- The programme's own claim, that b tracks the spectral gap: no measurable gap is defined for a fault population. -/
opaque bTracksGap : Prop

def cP3 : Claim where
  id := "Geophysics.data-p3"
  text := "Pre-registered P3, the programme's: b tracks the spectral gap of the fault population; untestable until \
    that gap is defined as something one can measure."
  statement := bTracksGap

/-- The formal core of the thesis. -/
def core : Prop :=
  (∀ (V v a : ℝ → ℝ), (∀ y, HasDerivAt V (v y) y) → (∀ y, HasDerivAt v (a y) y) → ∀ c : ℝ, c ≠ 0 → ∀ x t : ℝ,
      Formal.dalembert V c x 0 = 0 ∧ HasDerivAt (fun s => Formal.dalembert V c x s) (v x) 0 ∧
      HasDerivAt (fun s => Formal.dalembertT v c x s) (c * (a (x + c * t) - a (x - c * t)) / 2) t ∧
      HasDerivAt (fun y => Formal.dalembertX v c y t) ((a (x + c * t) - a (x - c * t)) / (2 * c)) x) ∧
  (∀ d₁ d₂ t τ : ℤ, Formal.corr Formal.record d₁ d₂ t τ = (if τ = d₂ - d₁ then 1 else 0) + (if τ = d₁ - d₂ then 1 else 0)) ∧
  (∀ logC β c M : ℝ, (logC - β * (1.5 * (M + 1) + c)) - (logC - β * (1.5 * M + c)) = -(3 / 2 * β))

theorem core_holds : core := by
  refine ⟨fun V v a hV hv c hc x t => ⟨Formal.dalembert_at_rest V c x, Formal.dalembert_velocity hV hc x,
    (Formal.dalembert_wave hv hc x t).1, (Formal.dalembert_wave hv hc x t).2.1⟩, Formal.retrieval,
    Formal.b_from_moment⟩

def cThesis : Claim where
  id := "Geophysics.thesis"
  text := "The book's thesis: in geophysics the programme's master equation is the elastodynamic Green's tensor; its \
    response grammar (source, operator, boundary, propagator, observable) is how seismology already works; its bolder \
    claims must be earned, Gutenberg-Richter a constraint any model must reproduce, not a consequence it already has. \
    Its formal core is checked here: a source through the Green's function, Green's functions from noise, b = 3β/2."
  statement := core

instance : Witness cThesis := .of core_holds

open Synthetic in
def cD1 : Claim where
  id := "Geophysics.synthetic-d1"
  text := "One patch, loaded slowly and failing by barrier crossing, gives events of one size: timing, no magnitude law."
  statement := d1_single_patch.distinct = 1

open Synthetic in
instance : Witness cD1 := .of (by simp [cD1, d1_single_patch])

open Synthetic in
def cD2 : Claim where
  id := "Geophysics.synthetic-d2"
  text := "In the spring-block lattice the stress passed between patches sets b: the exponent falls as the coupling \
    rises (alpha 0.15, 0.20, 0.24)."
  statement := d2_ofc_a024.beta < d2_ofc.beta ∧ d2_ofc.beta < d2_ofc_a015.beta

open Synthetic in
instance : Witness cD2 := .of (by norm_num [cD2, d2_ofc_a024, d2_ofc, d2_ofc_a015])

open Synthetic in
def cD3 : Claim where
  id := "Geophysics.synthetic-d3"
  text := "Failing by noise-driven escape (the programme's barrier crossing) keeps the lattice's power law and moves its \
    exponent by less than 0.1."
  statement := 1000 ≤ d3_escape_low.tail ∧ 1000 ≤ d3_escape_high.tail ∧
    |d3_escape_low.beta - d2_ofc.beta| < 1 / 10 ∧ |d3_escape_high.beta - d2_ofc.beta| < 1 / 10

open Synthetic in
instance : Witness cD3 := .of (by norm_num [cD3, d3_escape_low, d3_escape_high, d2_ofc, abs_lt])

open Synthetic in
def cD4 : Claim where
  id := "Geophysics.synthetic-d4"
  text := "Some run of this small lattice (24 x 24, open boundaries) reproduces Switzerland's b, 3/2 beta within its \
    95% interval."
  statement := ∃ r ∈ runs, 0 < r.beta ∧ switzerland.lo ≤ 3 / 2 * r.beta ∧ 3 / 2 * r.beta ≤ switzerland.hi

open Synthetic in
/-- Refuted: every run's b is above 1.3; reaching 0.8 needs a nearly conservative coupling and a larger lattice. -/
instance : Refutation cD4 := .of (by
  simp only [cD4, runs, List.mem_cons, List.not_mem_nil, or_false, not_exists, not_and]
  rintro r (rfl | rfl | rfl | rfl | rfl | rfl) <;>
    norm_num [d1_single_patch, d2_ofc, d2_ofc_a015, d2_ofc_a024, d3_escape_low, d3_escape_high, switzerland])

/-- The pilot's claims: the thesis, the data's verdicts, the synthetic test's. -/
def claims : List Claim := [cThesis, cMLE, cP1, cP2, cP3, cD1, cD2, cD3, cD4]

end TTLib.Books.Geophysics.Data
