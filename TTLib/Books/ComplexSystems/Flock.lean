/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the flock's record (ISS-176), written by books/T-Theory/complex-systems/flock_sim.py on 2026-12-12

400 agents, three protocols (C the centre, D the one-step kernel, Z the zero centre), three conditions (intact, lost,
stubborn), seeds 0-49. Registered before any code was written (ISSUES.md, ISS-176, commit e5d4d376); judged in
`FlockJudge`. Each seed's turn time: the first step at which the active agents' mean heading, projected on the target,
reaches 0.8, within 500 steps; 0 if it never does. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.Flock

/-- One protocol in one condition: its turn time for each seed, 0 for a failed run. -/
structure Run where
  protocol : String
  condition : String
  times : List Nat
  deriving Repr, Inhabited

def runs : List Run :=
  [⟨"C", "intact", [3, 5, 4, 4, 4, 5, 5, 3, 4, 3, 4, 3, 3, 4, 5, 4, 4, 4, 3, 4, 3, 4, 4, 4, 4, 4, 5, 4, 3, 4, 4, 3, 4, 4, 4, 4, 4, 5, 4, 5, 4, 4, 3, 6, 4, 5, 5, 4, 3, 4]⟩,
   ⟨"C", "lost", [0, 5, 4, 4, 4, 5, 5, 3, 4, 3, 0, 3, 3, 4, 5, 4, 4, 4, 3, 4, 0, 4, 0, 4, 4, 4, 5, 4, 3, 4, 4, 3, 4, 4, 4, 4, 4, 5, 4, 5, 4, 4, 0, 6, 4, 5, 5, 4, 3, 4]⟩,
   ⟨"C", "stubborn", [3, 5, 4, 4, 4, 5, 5, 3, 4, 3, 4, 3, 3, 4, 5, 4, 4, 4, 3, 4, 3, 4, 4, 4, 4, 4, 5, 4, 3, 4, 4, 3, 4, 4, 4, 4, 4, 5, 4, 5, 4, 4, 3, 6, 4, 5, 5, 4, 3, 4]⟩,
   ⟨"D", "intact", [48, 97, 49, 101, 84, 54, 63, 69, 69, 139, 90, 63, 56, 99, 55, 71, 81, 93, 73, 58, 94, 85, 70, 116, 49, 65, 61, 63, 69, 64, 59, 66, 81, 66, 57, 55, 69, 46, 52, 62, 87, 70, 87, 73, 73, 48, 71, 66, 62, 66]⟩,
   ⟨"D", "lost", [49, 96, 48, 103, 85, 57, 75, 66, 66, 142, 87, 59, 52, 110, 58, 79, 80, 92, 73, 60, 94, 77, 121, 125, 48, 66, 63, 57, 70, 105, 55, 64, 85, 59, 71, 52, 65, 49, 51, 62, 84, 69, 92, 71, 66, 44, 65, 69, 64, 70]⟩,
   ⟨"D", "stubborn", [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
   ⟨"Z", "intact", [107, 84, 64, 111, 344, 64, 117, 76, 70, 104, 75, 86, 70, 76, 76, 82, 91, 73, 71, 68, 86, 224, 204, 102, 111, 91, 88, 73, 86, 79, 112, 81, 96, 0, 69, 71, 341, 72, 338, 65, 98, 77, 64, 354, 63, 73, 383, 92, 0, 72]⟩,
   ⟨"Z", "lost", [94, 100, 64, 105, 270, 72, 460, 73, 66, 80, 82, 74, 64, 88, 79, 83, 87, 67, 72, 65, 96, 135, 0, 111, 92, 97, 91, 64, 82, 95, 92, 87, 81, 89, 91, 65, 414, 99, 341, 64, 89, 75, 77, 386, 60, 72, 120, 99, 0, 79]⟩,
   ⟨"Z", "stubborn", [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩]

/-- For each seed, whether the centre's leader is among the lost. -/
def leaderLost : List Bool := [true, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, false, false, true, false, true, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false]

end TTLib.Books.ComplexSystems.Flock
