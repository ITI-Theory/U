/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Law.CarePolitics

/-!
# Law and Psychiatry: the politics of care, judged (ISS-176, I1-I4)

Registered in commit 5dd60b1d before any score was read; the record `CarePolitics` is written by
books/T-Theory/law/care_politics.py from the EIU's Mental Health Integration Index (2014) and the World Bank's
indicators.
-/

namespace TTLib.Books.Law.CarePoliticsJudge

open TTLib CarePolitics

opaque obs : List Int × List Nat

/-- The record, as the script wrote it: the coefficients (overall-GE, overall-HE, partial, Governance-Opportunities,
Access-Opportunities) and Switzerland's doubled domain ranks. -/
class Recorded : Prop where
  coefficients : obs = ([rhoOverallGE, rhoOverallHE, partialOverallGE, rhoGovOpp, rhoAccOpp], swissRanks2)

def c (k : Nat) : Int := obs.1.getD k 0

def cI1 : Claim where
  id := "Law.i1-politics-over-money"
  text := "Registered I1: across 30 European countries, the EIU's mental health integration score follows government \
    effectiveness more closely than health spending per head (Spearman)."
  statement := ∀ [Recorded], c 1 < c 0
  denial := ∀ [Recorded], ¬ c 1 < c 0

instance : Witness cI1 := .of fun {h} => by unfold c; rw [h.coefficients]; decide

def cI2 : Claim where
  id := "Law.i2-politics-money-fixed"
  text := "Registered I2: with health spending held fixed (partial rank correlation), government effectiveness still \
    goes with the integration score above 0.3."
  statement := ∀ [Recorded], 300 < c 2
  denial := ∀ [Recorded], ¬ 300 < c 2

instance : Witness cI2 := .of fun {h} => by unfold c; rw [h.coefficients]; decide

def cI3 : Claim where
  id := "Law.i3-policy-over-medicine"
  text := "Registered I3: inside the index, the Governance domain (stigma, awareness, policy) goes with the \
    Opportunities domain (work and education) more closely than the Access domain (medical care) does."
  statement := ∀ [Recorded], c 4 < c 3
  denial := ∀ [Recorded], ¬ c 4 < c 3

instance : Refutation cI3 := .ofDenial fun {h} => by unfold c; rw [h.coefficients]; decide

def cI4 : Claim where
  id := "Law.i4-swiss-uneven"
  text := "Registered I4 (a check on how uneven a profile can be): Switzerland's best and worst domain ranks differ \
    by at least 15 places."
  statement := ∀ [Recorded], 30 ≤ obs.2.foldl max 0 - obs.2.foldl min 60
  denial := ∀ [Recorded], ¬ 30 ≤ obs.2.foldl max 0 - obs.2.foldl min 60

instance : Refutation cI4 := .ofDenial fun {h} => by rw [h.coefficients]; decide

def claims : List Claim := [cI1, cI2, cI3, cI4]

end TTLib.Books.Law.CarePoliticsJudge
