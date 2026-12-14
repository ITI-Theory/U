/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Law.Recidivism

/-!
# Law and Psychiatry: recidivism as a basin, judged (ISS-176, R1-R4)

Registered in commit 6121638c before the data were downloaded; the record `Recidivism` is written by
books/T-Theory/law/recidivism.py from NIJ's Recidivism Forecasting Challenge data. Hazards are compared as fractions,
cross-multiplied over the naturals: `h1 = arrests1 / n`, `h2 = arrests2 / atRisk2`, `h3 = arrests3 / atRisk3`.
-/

namespace TTLib.Books.Law.RecidivismJudge

open TTLib Recidivism

opaque obs : List Hazards

/-- The record, as the script wrote it: all, MH/SA no, MH/SA yes, priors 0-2, 3-5, 6-9, 10+. -/
class Recorded : Prop where
  counts : obs = [all, mhsaNo, mhsaYes, p0_2, p3_5, p6_9, p10]

def g (hs : List Hazards) (k : Nat) : Hazards := hs.getD k ⟨1, 0, 1, 0, 1, 0, 0⟩

/-- `h1 > h2 > h3`. -/
def Deepens (h : Hazards) : Prop :=
  h.arrests2 * h.n < h.arrests1 * h.atRisk2 ∧ h.arrests3 * h.atRisk2 < h.arrests2 * h.atRisk3

/-- The three-year rate of `a` is below `b`'s. -/
def RateBelow (a b : Hazards) : Prop := a.within3 * b.n < b.within3 * a.n

/-- `h3 / h1` is larger for `b` than for `a`: the hazard falls more slowly in `b`. -/
def SlowerFall (a b : Hazards) : Prop :=
  a.arrests3 * a.n * (b.atRisk3 * b.arrests1) < b.arrests3 * b.n * (a.atRisk3 * a.arrests1)

instance (h : Hazards) : Decidable (Deepens h) := by unfold Deepens; infer_instance
instance (a b : Hazards) : Decidable (RateBelow a b) := by unfold RateBelow; infer_instance
instance (a b : Hazards) : Decidable (SlowerFall a b) := by unfold SlowerFall; infer_instance

def cR1 : Claim where
  id := "Law.r1-desistance-deepens"
  text := "Registered R1 (a known result, a check): after release on parole the yearly hazard of re-arrest falls, \
    year 1 > year 2 > year 3. It cannot by itself tell a deepening basin from a mixture of fixed risks."
  statement := ∀ [Recorded], Deepens (g obs 0)

instance : Witness cR1 := .of fun {h} => by rw [h.counts]; decide

def cR2 : Claim where
  id := "Law.r2-history"
  text := "Registered R2 (a known result, a check): the three-year re-arrest rate rises strictly with prior felony \
    arrest episodes, 0-2, 3-5, 6-9, 10+."
  statement := ∀ [Recorded], RateBelow (g obs 3) (g obs 4) ∧ RateBelow (g obs 4) (g obs 5) ∧ RateBelow (g obs 5) (g obs 6)

instance : Witness cR2 := .of fun {h} => by rw [h.counts]; decide

def cR3 : Claim where
  id := "Law.r3-deeper-well-slower"
  text := "Registered R3: where parole requires mental health or substance abuse programming, the hazard of re-arrest \
    falls more slowly (year 3 over year 1 is larger) than where it does not: a deeper well is slower to leave."
  statement := ∀ [Recorded], SlowerFall (g obs 1) (g obs 2)
  denial := ∀ [Recorded], ¬ SlowerFall (g obs 1) (g obs 2)

instance : Witness cR3 := .of fun {h} => by rw [h.counts]; decide

def cR4 : Claim where
  id := "Law.r4-history-slower"
  text := "Registered R4: with 10 or more prior felony arrest episodes the hazard falls more slowly than with 0-2."
  statement := ∀ [Recorded], SlowerFall (g obs 3) (g obs 6)
  denial := ∀ [Recorded], ¬ SlowerFall (g obs 3) (g obs 6)

instance : Refutation cR4 := .ofDenial fun {h} => by rw [h.counts]; decide

def claims : List Claim := [cR1, cR2, cR3, cR4]

end TTLib.Books.Law.RecidivismJudge
