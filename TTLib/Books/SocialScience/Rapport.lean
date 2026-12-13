/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Social Science: synchrony and rapport, the record (ISS-176), written by books/T-Theory/social-science/synchrony_affect.py on 2026-12-13

Schnitzler, Perla and Korn's whole-body synchrony and PANAS positive affect (t0 and t1): Spearman's rho between
the dyad's synchrony and its mean change in positive affect, over 32 dyads and within the 11
non-autistic ones; in thousandths, plus 1000 (so 1000 is zero). Registered before the questionnaire values were read
(ISSUES.md, ISS-176, commit 51a4e1d2); judged in `RapportJudge`. Generated: do not edit.
-/

namespace TTLib.Books.SocialScience.Rapport

def dyads : Nat := 32
def rhoAll : Nat := 716
def rhoNonAutistic : Nat := 604

end TTLib.Books.SocialScience.Rapport
