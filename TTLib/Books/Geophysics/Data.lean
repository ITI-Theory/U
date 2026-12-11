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
  (`mleAgrees`), and the predictions pre-registered before the data was fetched (ISSUES.md, ISS-176, commit ef2fa814)
  are decided here: prediction 1 (Switzerland's b in [0.8, 1.2]) refuted, narrowly; prediction 2 (the Valais above
  the northern foreland, the 95% intervals apart) holds; prediction 3 (b tracks the spectral gap) open: no measurable
  gap is defined for a fault population.
* **The synthetic test** (`Synthetic`, written by books/T-Theory/geophysics/ofc_kramers.py): one patch failing by
  barrier crossing gives one event size, no magnitude law (`cD1`); in Olami, Feder and Christensen's lattice the
  stress passed between patches sets b, falling as the coupling rises (`cD2`); failing by noise-driven escape
  (Arrhenius) keeps the power law and moves b little (`cD3`); no run of this small lattice reaches Switzerland's b
  (`cD4`).
-/

namespace TTLib.Books.Geophysics.Data

open TTLib

/-! ## The catalogue's record

What the Swiss catalogue gave (`Catalogue`, written by the script from the data). The model names the regions'
summaries (`opaque`: it knows nothing of their values) and `Catalogued` says what the data gave; a claim resting on the
data holds *in* `Catalogued` (an `empirical-result`). -/

opaque swissObs : Catalogue.Region
opaque valaisObs : Catalogue.Region
opaque forelandObs : Catalogue.Region
opaque glarusObs : Catalogue.Region

/-- The Swiss Seismological Service's catalogue, 2010 to 2024, as summarised (books/T-Theory/geophysics/sed_bvalues.py). -/
class Catalogued : Prop where
  swiss : swissObs = Catalogue.switzerland
  valais : valaisObs = Catalogue.valais
  foreland : forelandObs = Catalogue.foreland
  glarus : glarusObs = Catalogue.glarus

/-- log₁₀ e to eight places, the maximum-likelihood formula's constant. -/
def log10e : ℚ := 43429448 / 100000000

/-- A region's b is the formula's, b (mean - (Mc - 0.05)) = log₁₀ e, within the four places it is written to. -/
def mleAgrees (r : Catalogue.Region) : Prop :=
  |r.b * (r.mean - (r.mc - 1 / 20)) - log10e| ≤ 1 / 1000

def cMLE : Claim where
  id := "Geophysics.data-mle"
  text := "Each region's b (the Swiss catalogue, 2010 to 2024) is Aki and Utsu's maximum-likelihood estimate from its \
    events at or above the completeness magnitude."
  statement := ∀ [Catalogued], mleAgrees swissObs ∧ mleAgrees valaisObs ∧ mleAgrees forelandObs ∧ mleAgrees glarusObs

instance : Witness cMLE := .of fun {h} => by
  rw [h.swiss, h.valais, h.foreland, h.glarus]
  norm_num [mleAgrees, log10e, abs_le, Catalogue.switzerland, Catalogue.valais, Catalogue.foreland, Catalogue.glarus]

def cP1 : Claim where
  id := "Geophysics.data-p1"
  text := "Pre-registered prediction 1, the constraint: Switzerland's b lies in [0.8, 1.2]."
  statement := ∀ [Catalogued], 4 / 5 ≤ swissObs.b ∧ swissObs.b ≤ 6 / 5
  denial := ∀ [Catalogued], ¬ (4 / 5 ≤ swissObs.b ∧ swissObs.b ≤ 6 / 5)

instance : Refutation cP1 := .ofDenial fun {h} => by
  rw [h.swiss]; norm_num [Catalogue.switzerland]

def cP1Fails : Claim where
  id := "Geophysics.data-p1-fails"
  text := "Prediction 1 fails, narrowly: Switzerland's b is 0.798, below 0.8, though its 95% interval reaches 0.814."
  statement := ∀ [Catalogued], swissObs.b < 4 / 5 ∧ 4 / 5 < swissObs.hi

instance : Witness cP1Fails := .of fun {h} => by
  rw [h.swiss]; norm_num [Catalogue.switzerland]

def cP2 : Claim where
  id := "Geophysics.data-p2"
  text := "Pre-registered prediction 2, the stress association (Schorlemmer et al. 2005): b in the extensional Valais exceeds b \
    in the northern foreland, the 95% intervals apart."
  statement := ∀ [Catalogued], forelandObs.hi < valaisObs.lo

instance : Witness cP2 := .of fun {h} => by
  rw [h.valais, h.foreland]; norm_num [Catalogue.foreland, Catalogue.valais]

/-- The programme's own claim, that b tracks the spectral gap: no measurable gap is defined for a fault population. -/
opaque bTracksGap : Prop

def cP3 : Claim where
  id := "Geophysics.data-p3"
  text := "Pre-registered prediction 3, the programme's: b tracks the spectral gap of the fault population; untestable until \
    that gap is defined as something one can measure."
  statement := bTracksGap

/-! ## The simulation's record

What the synthetic test gave (`Synthetic`, written by books/T-Theory/geophysics/ofc_kramers.py); claims resting on it
hold *in* `Simulated` (`simulated`). -/

opaque d1Obs : Synthetic.Run
opaque ofcObs : Synthetic.Run
opaque ofc015Obs : Synthetic.Run
opaque ofc024Obs : Synthetic.Run
opaque lowObs : Synthetic.Run
opaque highObs : Synthetic.Run

/-- The synthetic runs, as summarised (seed fixed; the runs reproduce). -/
class Simulated : Prop where
  d1 : d1Obs = Synthetic.d1_single_patch
  ofc : ofcObs = Synthetic.d2_ofc
  ofc015 : ofc015Obs = Synthetic.d2_ofc_a015
  ofc024 : ofc024Obs = Synthetic.d2_ofc_a024
  low : lowObs = Synthetic.d3_escape_low
  high : highObs = Synthetic.d3_escape_high

def cD1 : Claim where
  id := "Geophysics.synthetic-d1"
  text := "One patch, loaded slowly and failing by barrier crossing, gives events of one size: timing, no magnitude law."
  statement := ∀ [Simulated], d1Obs.distinct = 1

instance : Witness cD1 := .of fun {h} => by rw [h.d1]; rfl

def cD2 : Claim where
  id := "Geophysics.synthetic-d2"
  text := "In the spring-block lattice the stress passed between patches sets b: the exponent falls as the coupling \
    rises (alpha 0.15, 0.20, 0.24)."
  statement := ∀ [Simulated], ofc024Obs.beta < ofcObs.beta ∧ ofcObs.beta < ofc015Obs.beta

instance : Witness cD2 := .of fun {h} => by
  rw [h.ofc024, h.ofc, h.ofc015]; norm_num [Synthetic.d2_ofc_a024, Synthetic.d2_ofc, Synthetic.d2_ofc_a015]

def cD3 : Claim where
  id := "Geophysics.synthetic-d3"
  text := "Failing by noise-driven escape (the programme's barrier crossing) keeps the lattice's power law and moves its \
    exponent by less than 0.1."
  statement := ∀ [Simulated], 1000 ≤ lowObs.tail ∧ 1000 ≤ highObs.tail ∧
    |lowObs.beta - ofcObs.beta| < 1 / 10 ∧ |highObs.beta - ofcObs.beta| < 1 / 10

instance : Witness cD3 := .of fun {h} => by
  rw [h.low, h.high, h.ofc]
  norm_num [Synthetic.d3_escape_low, Synthetic.d3_escape_high, Synthetic.d2_ofc, abs_lt]

def cD4 : Claim where
  id := "Geophysics.synthetic-d4"
  text := "No run of this small lattice (24 x 24, open boundaries) reaches Switzerland's b: every lattice run's b, 3/2 \
    beta, is above 1.3, beyond the Swiss interval."
  statement := ∀ [Simulated] [Catalogued], ∀ r ∈ [ofcObs, ofc015Obs, ofc024Obs, lowObs, highObs],
    swissObs.hi < 3 / 2 * r.beta

instance : Witness cD4 := .of fun {hs hc} => by
  rw [hs.ofc, hs.ofc015, hs.ofc024, hs.low, hs.high, hc.swiss]
  simp only [List.mem_cons, List.not_mem_nil, or_false]
  rintro r (rfl | rfl | rfl | rfl | rfl) <;>
    norm_num [Synthetic.d2_ofc, Synthetic.d2_ofc_a015, Synthetic.d2_ofc_a024, Synthetic.d3_escape_low,
      Synthetic.d3_escape_high, Catalogue.switzerland]

/-! ## The thesis -/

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

/-- The pilot's claims: the thesis, the data's verdicts, the synthetic test's. -/
def claims : List Claim := [cThesis, cMLE, cP1, cP1Fails, cP2, cP3, cD1, cD2, cD3, cD4]

end TTLib.Books.Geophysics.Data
