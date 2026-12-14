/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComputerScience.CertCost

/-!
# Computer Science: the cost of a certificate check, judged (ISS-176, CC1-CC3)

Registered in commit 81e01339 before the runs; the record `CertCost` is written by
books/T-Theory/computer-science/certificate_cost.py.
-/

namespace TTLib.Books.ComputerScience.CertCostJudge

open TTLib CertCost

opaque obs : List Size × Int × Int

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  values : obs = (sizes, slopeOne, slopeSplit)

def at48 (s : List Size) : Size := (s.find? (·.k == 48)).getD ⟨48, 0, 0⟩

def cCC1 : Claim where
  id := "ComputerScience.cc1-one-superlinear"
  text := "Registered CC1: checking k links of a certificate chain in one declaration costs superlinearly in k (slope of \
    log cost on log k above 1.3, k = 6 to 48)."
  statement := ∀ [Recorded], 1300 < obs.2.1
  denial := ∀ [Recorded], ¬ 1300 < obs.2.1

instance : Refutation cCC1 := .ofDenial fun {h} => by rw [h.values]; decide

def cCC2 : Claim where
  id := "ComputerScience.cc2-split-linear"
  text := "Registered CC2: split into declarations of three links, the cost is linear in k (slope in [0.7, 1.3])."
  statement := ∀ [Recorded], 700 ≤ obs.2.2 ∧ obs.2.2 ≤ 1300
  denial := ∀ [Recorded], ¬ (700 ≤ obs.2.2 ∧ obs.2.2 ≤ 1300)

instance : Witness cCC2 := .of fun {h} => by rw [h.values]; decide

def cCC3 : Claim where
  id := "ComputerScience.cc3-split-twice-cheaper"
  text := "Registered CC3: at 48 links, checking in three-link declarations is at least twice as cheap as in one."
  statement := ∀ [Recorded], 2 * (at48 obs.1).splitMs ≤ (at48 obs.1).oneMs
  denial := ∀ [Recorded], ¬ 2 * (at48 obs.1).splitMs ≤ (at48 obs.1).oneMs

instance : Refutation cCC3 := .ofDenial fun {h} => by rw [h.values]; decide

def claims : List Claim := [cCC1, cCC2, cCC3]

end TTLib.Books.ComputerScience.CertCostJudge
