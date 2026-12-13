/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The Trauma volume: the EMDR window, the record (ISS-176), written by books/T-Theory/clinical-psychology/emdr_network.py on 2026-12-13

The network and episode of `Emdr`; the load lambda (tenths) on the trauma memory (T, weight 3) and the neutral one (Q,
weight 1); up to 40 recalls; the sum over seeds 0-9 of R (per cent) after 5, 10, ..., 40 recalls. Registered
before any code (ISSUES.md, ISS-176, commit cafd5974); judged in `EmdrWindowJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ClinicalPsychology.EmdrWindow

structure Row where
  memory : String
  load : Nat
  sums : List Nat
  deriving Repr, Inhabited

def rows : List Row :=
  [⟨"T", 0, [1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000]⟩,
   ⟨"T", 5, [1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000]⟩,
   ⟨"T", 10, [1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000]⟩,
   ⟨"T", 15, [1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000]⟩,
   ⟨"T", 20, [0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"T", 30, [0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"T", 40, [0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"T", 60, [0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Q", 0, [486, 432, 344, 360, 368, 376, 394, 344]⟩,
   ⟨"Q", 5, [0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Q", 10, [0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Q", 15, [0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Q", 20, [0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Q", 30, [0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Q", 40, [0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Q", 60, [0, 0, 0, 0, 0, 0, 0, 0]⟩]

end TTLib.Books.ClinicalPsychology.EmdrWindow
