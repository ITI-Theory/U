/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The Trauma volume: EMDR's working-memory account in the memory network, the record (ISS-176), written by books/T-Theory/clinical-psychology/emdr_network.py on 2026-12-13

N = 400, 20 background patterns, the trauma pattern at weight 3, a neutral one at 1; 20 episodes of 10
sweeps with reconsolidation (rho 0.2); then recall from 50 cues with 30% flipped, in per cent, for seeds 0-9.
Registered before any code (ISSUES.md, ISS-176, commit b5b1f926); judged in `EmdrJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ClinicalPsychology.Emdr

structure Arm where
  name : String
  recall : List Nat
  deriving Repr, Inhabited

def arms : List Arm :=
  [⟨"exposure", [100, 100, 100, 100, 100, 100, 100, 100, 100, 100]⟩,
   ⟨"half", [100, 100, 100, 100, 100, 100, 100, 100, 100, 100]⟩,
   ⟨"load", [100, 100, 100, 100, 100, 100, 100, 100, 100, 100]⟩,
   ⟨"neutral", [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"preverbalExposure", [100, 100, 100, 100, 100, 100, 100, 100, 100, 100]⟩,
   ⟨"preverbalLoad", [100, 100, 100, 100, 100, 100, 100, 100, 100, 100]⟩,
   ⟨"hotExposure", [100, 100, 100, 100, 100, 100, 100, 100, 100, 100]⟩,
   ⟨"hotLoad", [100, 100, 100, 100, 100, 100, 100, 100, 100, 100]⟩,
   ⟨"dbr", [100, 100, 100, 100, 100, 100, 100, 100, 100, 100]⟩]

end TTLib.Books.ClinicalPsychology.Emdr
