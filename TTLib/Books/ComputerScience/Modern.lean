/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: FM-HN against the modern Hopfield network, its record (ISS-176), written by books/T-Theory/computer-science/modern_hopfield.py on 2026-12-13

Correlated patterns (N = 100; 5 prototypes, each stored pattern a prototype with 15% of signs flipped), cues with 20%
flipped, 200 cues per M. Per M: the cues retrieved exactly by the classical 1982 network, the modern network (beta
0.1), and FM-HN at Phi = 0, 0.5, 1 (beta = 1/(T0 (1 + Phi)), T0 = 10). Registered before any code was written
(ISSUES.md, ISS-176, commit 67e45ce8); judged in `ModernJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.Modern

/-- One load: M, then cues retrieved by the classical, the modern, and FM-HN at Phi 0, 0.5, 1 (of 200). -/
structure Row where
  m : Nat
  classical : Nat
  modern : Nat
  fm0 : Nat
  fm5 : Nat
  fm10 : Nat
  deriving Repr, Inhabited

def rows : List Row :=
  [⟨10, 0, 200, 200, 200, 187⟩,
   ⟨50, 0, 171, 171, 0, 0⟩,
   ⟨200, 0, 0, 0, 0, 0⟩]

end TTLib.Books.ComputerScience.Modern
