/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.SocialScience.Rapport

/-!
# Social Science: synchrony and rapport, judged (ISS-176)

Registered before the questionnaire values were read (ISSUES.md, ISS-176, commit 51a4e1d2); the record `Rapport` is
written by books/T-Theory/social-science/synchrony_affect.py. rho in thousandths plus 1000. N1: rho positive. N2: rho at
least 0.3. N3: within the non-autistic dyads, rho positive.
-/

namespace TTLib.Books.SocialScience.RapportJudge

open TTLib Rapport

opaque allObs : Nat
opaque ntObs : Nat

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  all : allObs = Rapport.rhoAll
  nt : ntObs = Rapport.rhoNonAutistic

def cN1 : Claim where
  id := "SocialScience.n1-synchrony-rapport"
  text := "Registered N1, coupling raises rapport: across 32 dyads moving without words, the more in step, the more \
    their positive affect rose. The reverse: rho -0.28."
  statement := ∀ [Recorded], 1000 < allObs
  denial := ∀ [Recorded], ¬ 1000 < allObs

instance : Refutation cN1 := .ofDenial fun {h} => by rw [h.all]; decide

def cN2 : Claim where
  id := "SocialScience.n2-synchrony-rapport-size"
  text := "Registered N2: rho at least 0.3. It is -0.28."
  statement := ∀ [Recorded], 1300 ≤ allObs
  denial := ∀ [Recorded], ¬ 1300 ≤ allObs

instance : Refutation cN2 := .ofDenial fun {h} => by rw [h.all]; decide

def cN3 : Claim where
  id := "SocialScience.n3-non-autistic"
  text := "Registered N3: within the eleven non-autistic dyads, rho positive. It is -0.40."
  statement := ∀ [Recorded], 1000 < ntObs
  denial := ∀ [Recorded], ¬ 1000 < ntObs

instance : Refutation cN3 := .ofDenial fun {h} => by rw [h.nt]; decide

def claims : List Claim := [cN1, cN2, cN3]

end TTLib.Books.SocialScience.RapportJudge
