/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import TTLib.Core.Claims
import TTLib.Concepts.Levels
import TTLib.Books.AstrophysicsCosmology.EraData

/-!
# The first second (Astrophysics and Cosmology)

The Soma Machine's time axis reads its eras from registry/eras.yaml; `EraData` copies the cosmic band (times and the
dial level each era is assigned). Three things about them are computed or proved here.

* `climbs`: in time order, the eras climb the dial without a step down from the Planck epoch to recombination: the
  universe's first 380,000 years pass up the dial's levels in order. `web_first`: the order then breaks, the dark ages
  (the cosmic filaments' level) before the first stars (the stellar level): the web is built before what fills it.
* `ladder`: in the radiation era the temperature falls as `T ≈ 1 MeV · (t / 1 s)^(-1/2)` (Kolb and Turner, to a factor
  of order one). Each era with one standard energy `E` (the Planck energy, the electroweak crossover, the QCD transition,
  neutrino decoupling, the deuterium bottleneck) lies within a decade of that clock: `1/100 ≤ E² t ≤ 100` (MeV² s).
  Inflation (its scale model-dependent) and the hadron epoch (no single energy) are left out.
* `quench_denser`: Kibble and Zurek's law: cooled through a transition in a time `τ_Q`, a system freezes its defects
  at a spacing `ξ₀ (τ_Q / τ₀)^a` with `a = ν / (1 + z ν) > 0`; a faster passage leaves them closer together.
-/

namespace TTLib.Books.AstrophysicsCosmology.FirstSecond

open TTLib

abbrev Era := String × Nat × Int × String

opaque erasObs : List Era

class Recorded : Prop where
  eras : erasObs = EraData.eras

def pow10 (n : ℤ) : ℚ := if 0 ≤ n then (10 : ℚ) ^ n.toNat else 1 / (10 : ℚ) ^ (-n).toNat

/-- An era's time after the big bang, in seconds. -/
def time (e : Era) : ℚ := (e.2.1 : ℚ) / 10 ^ 6 * pow10 e.2.2.1

/-- An era's position on the dial (99 if its level were not on it). -/
def place (e : Era) : Nat := (Levels.coordinate e.2.2.2).getD 99

def timeSorted : List Era → Bool
  | a :: b :: rest => decide (time a < time b) && timeSorted (b :: rest)
  | _ => true

def nondecreasing : List Era → Bool
  | a :: b :: rest => decide (place a ≤ place b) && nondecreasing (b :: rest)
  | _ => true

/-- The eras up to and including recombination. -/
def toRecombination (d : List Era) : List Era :=
  (d.takeWhile (·.1 != "recombination")) ++ (d.filter (·.1 == "recombination"))

def climbs (d : List Era) : Bool := timeSorted d && nondecreasing (toRecombination d)

def placeOf (d : List Era) (id : String) : Nat := ((d.find? (·.1 == id)).map place).getD 99

def webFirst (d : List Era) : Bool := decide (placeOf d "first-stars" < placeOf d "dark-ages")

/-- The standard energies, in MeV: the Planck energy (1.22 × 10¹⁹ GeV), the electroweak crossover (160 GeV), the QCD
transition (155 MeV), neutrino decoupling (1 MeV), the deuterium bottleneck (0.07 MeV). -/
def energies : List (String × ℚ) :=
  [("planck-epoch", 122 * 10 ^ 20), ("electroweak", 160000), ("quark-epoch", 155),
   ("neutrino-decoupling", 1), ("big-bang-nucleosynthesis", 7 / 100)]

def onClock (d : List Era) : Bool :=
  energies.all fun (id, E) =>
    match d.find? (·.1 == id) with
    | some e => decide (1 / 100 ≤ E ^ 2 * time e ∧ E ^ 2 * time e ≤ 100)
    | none => false

def cClimb : Claim where
  id := "AstrophysicsCosmology.eras-climb-the-dial"
  text := "In the Soma Machine's cosmic eras, in time order, the dial level never steps down from the Planck epoch to \
    recombination (quantum foam, the string boundary, nuclear, atomic); then the dark ages sit at the cosmic \
    filaments' level before the first stars at the stellar: the web before what fills it."
  statement := ∀ [Recorded], (climbs erasObs && webFirst erasObs) = true

instance : Witness cClimb := .of fun {h} => by rw [h.eras]; decide +kernel

def cLadder : Claim where
  id := "AstrophysicsCosmology.first-second-clock"
  text := "Each early era with one standard energy (Planck, electroweak, QCD, neutrino decoupling, the deuterium \
    bottleneck) lies within a decade of the radiation era's clock, T = 1 MeV (t / 1 s)^(-1/2), at the time the \
    Soma Machine records for it."
  statement := ∀ [Recorded], onClock erasObs = true

instance : Witness cLadder := .of fun {h} => by rw [h.eras]; decide +kernel

/-- Kibble–Zurek: the frozen defects' spacing grows with the quench time, so a faster passage leaves them closer. -/
theorem quench_denser {ξ₀ a τ₁ τ₂ : ℝ} (hξ : 0 < ξ₀) (ha : 0 < a) (h₁ : 0 < τ₁) (h : τ₁ < τ₂) :
    ξ₀ * τ₁ ^ a < ξ₀ * τ₂ ^ a :=
  mul_lt_mul_of_pos_left (Real.rpow_lt_rpow h₁.le h ha) hξ

def cQuench : Claim where
  id := "AstrophysicsCosmology.quench-denser"
  text := "Kibble and Zurek's law: defects frozen in by a passage through a transition lie at a spacing growing as a \
    positive power of the passage's time; a faster passage leaves them closer together."
  statement := ∀ ξ₀ a τ₁ τ₂ : ℝ, 0 < ξ₀ → 0 < a → 0 < τ₁ → τ₁ < τ₂ → ξ₀ * τ₁ ^ a < ξ₀ * τ₂ ^ a

instance : Witness cQuench := .of fun _ _ _ _ hξ ha h₁ h => quench_denser hξ ha h₁ h

end TTLib.Books.AstrophysicsCosmology.FirstSecond
