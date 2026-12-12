/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the stubbornness ladder's record (ISS-176), written by books/T-Theory/complex-systems/flock_ladder.py on 2026-12-12

The flock of `Flock` (400 agents, 20 informed), protocols D and Z, the stubborn 0-40 agents, seeds 0-19.
Registered before it was run (ISSUES.md, ISS-176, commit 2edea22d); judged in `LadderJudge`. Each seed's turn time, 0
for a flock that never turns. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.Ladder

/-- One protocol with a number of stubborn agents: its turn time for each seed, 0 for a failed run. -/
structure Rung where
  protocol : String
  stubborn : Nat
  times : List Nat
  deriving Repr, Inhabited

def rungs : List Rung :=
  [⟨"D", 0, [48, 97, 49, 101, 84, 54, 63, 69, 69, 139, 90, 63, 56, 99, 55, 71, 81, 93, 73, 58]⟩,
   ⟨"D", 4, [55, 131, 86, 0, 154, 68, 95, 0, 369, 189, 146, 95, 67, 145, 70, 111, 139, 182, 222, 65]⟩,
   ⟨"D", 8, [67, 228, 0, 362, 0, 112, 293, 0, 0, 0, 0, 385, 88, 0, 144, 0, 0, 394, 0, 0]⟩,
   ⟨"D", 12, [0, 0, 303, 0, 0, 79, 0, 0, 430, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 196]⟩,
   ⟨"D", 16, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"D", 20, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"D", 24, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"D", 32, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"D", 40, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Z", 0, [107, 84, 64, 111, 344, 64, 117, 76, 70, 104, 75, 86, 70, 76, 76, 82, 91, 73, 71, 68]⟩,
   ⟨"Z", 4, [0, 129, 137, 0, 0, 85, 0, 0, 90, 0, 129, 0, 87, 125, 244, 320, 487, 98, 404, 93]⟩,
   ⟨"Z", 8, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 152, 0, 0, 280, 0, 0, 0]⟩,
   ⟨"Z", 12, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Z", 16, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Z", 20, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Z", 24, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Z", 32, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Z", 40, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩]

end TTLib.Books.ComplexSystems.Ladder
