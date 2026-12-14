/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the median by sorting against the median by counting, the record (ISS-176), written by
books/T-Theory/computer-science/median_cost.py on 2026-12-14

Per n: Lean's profiler's type-checking time (ms, best of 2) for deciding the median by Mathlib's List.insertionSort
and by counting; the slopes of log time on log n (thousandths). Each decision also checks the median against numpy's.
Registered in commit 3398c0c1; judged in `MedianCostJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.MedianCost

def sizes : List (Nat × Int × Int) :=
  [⟨200, 506, 361⟩,
   ⟨400, 1990, 697⟩,
   ⟨800, 7650, 1440⟩,
   ⟨1600, 28500, 2150⟩]

def slopeSort : Option Int := some 1939
def slopeCount : Option Int := some 877

end TTLib.Books.ComputerScience.MedianCost
