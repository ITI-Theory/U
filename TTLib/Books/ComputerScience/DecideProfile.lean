/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the cost of judging a law by its theory, measured inside Lean, the record (ISS-176), written by
books/T-Theory/computer-science/decide_cost.py --profile on 2026-12-14

The same synthetic tables; per n, Lean's profiler's cumulative "type checking" time for the file (milliseconds, best
of 2): the theory's own `Ordinal`, the adjacent check; the slopes of log time on log n (thousandths). Registered in
commit dddbc5f7; judged in `DecideCostJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.DecideProfile

def sizes : List (Nat × Int × Int) :=
  [⟨32, 778, 19⟩,
   ⟨64, 3290, 33⟩,
   ⟨128, 15200, 70⟩,
   ⟨256, 78800, 146⟩]

def slopeFull : Option Int := some 2219
def slopeAdjacent : Option Int := some 991

end TTLib.Books.ComputerScience.DecideProfile
