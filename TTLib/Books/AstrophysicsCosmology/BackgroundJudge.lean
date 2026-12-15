/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.AstrophysicsCosmology.Background

/-!
# The gravitational-wave background's shape, judged (Astrophysics and Cosmology, G1-G2)

Registered in commit 2e05d433 before the papers' results were read; the record `Background` is written by
books/T-Theory/astrophysics-cosmology/pta.py. The timing residuals' power falls as `f^-γ`; circular binaries driven
by gravitational radiation give `γ = 13/3`. Indices are recorded in hundredths, so `13/3` is `1300/3`.
-/

namespace TTLib.Books.AstrophysicsCosmology.BackgroundJudge

open TTLib

abbrev PTA := String × Nat × Nat × Nat

opaque arraysObs : List PTA

class Recorded : Prop where
  arrays : arraysObs = Background.arrays

def holds133 (a : PTA) : Bool := decide ((a.2.2.1 : ℚ) ≤ 1300 / 3 ∧ (1300 / 3 : ℚ) ≤ a.2.2.2)

def g1 (d : List PTA) : Bool := decide (2 ≤ (d.filter holds133).length)
def g2 (d : List PTA) : Bool := d.all fun a => decide (200 ≤ a.2.1 ∧ a.2.1 ≤ 500)
def onlyPPTA (d : List PTA) : Bool := (d.filter holds133).map (·.1) == ["PPTA DR3"]

def cG1 : Claim where
  id := "AstrophysicsCosmology.g1-binary-slope"
  text := "Registered G1: the slope of circular binaries driven by gravitational radiation, gamma = 13/3, lies within \
    the credible interval of the background's spectral index in at least two of NANOGrav, EPTA and PPTA."
  statement := ∀ [Recorded], g1 arraysObs = true
  denial := ∀ [Recorded], ¬ g1 arraysObs = true

instance : Refutation cG1 := .ofDenial fun {h} => by rw [h.arrays]; decide +kernel

def cG2 : Claim where
  id := "AstrophysicsCosmology.g2-steep-red"
  text := "Registered G2: every array's median spectral index for the background lies between 2 and 5."
  statement := ∀ [Recorded], g2 arraysObs = true

instance : Witness cG2 := .of fun {h} => by rw [h.arrays]; decide +kernel

def cOnlyPPTA : Claim where
  id := "AstrophysicsCosmology.g-only-ppta"
  text := "Of the three arrays, only PPTA's interval holds 13/3; NANOGrav's and EPTA's lie below it."
  statement := ∀ [Recorded], onlyPPTA arraysObs = true

instance : Witness cOnlyPPTA := .of fun {h} => by rw [h.arrays]; decide +kernel

end TTLib.Books.AstrophysicsCosmology.BackgroundJudge
