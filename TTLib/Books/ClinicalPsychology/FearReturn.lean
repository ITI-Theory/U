/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The Trauma volume: the return of fear, the record (ISS-176), written by books/T-Theory/clinical-psychology/fear_return.py on 2026-12-14

N = 400; the fear memory at weight 2; extinction (ten sessions of 0.3 of the safe memory) against
reconsolidation-update (ten reactivations, rho 0.2); time fading every change since the fear memory by 0.3. Each
condition: for seeds 0-9, the per cent of 50 cues from which fear returned. Registered before any code
(ISSUES.md, ISS-176, commit 452c0507); judged in `FearReturnJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ClinicalPsychology.FearReturn

structure Condition where
  name : String
  returns : List Nat
  deriving Repr, Inhabited

def conditions : List Condition :=
  [⟨"extinctionNow", [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"extinctionLater", [100, 100, 100, 100, 100, 100, 100, 100, 100, 100]⟩,
   ⟨"updateLater", [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"extinctionLaterHot", [100, 100, 100, 100, 100, 100, 100, 100, 100, 100]⟩,
   ⟨"updatePropLater", [100, 100, 100, 100, 100, 100, 100, 100, 100, 100]⟩,
   ⟨"fearRecalledProp", [100, 100, 100, 100, 100, 100, 100, 100, 100, 100]⟩,
   ⟨"updatePropNow", [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"fearRecalledPropNow", [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩]

end TTLib.Books.ClinicalPsychology.FearReturn
