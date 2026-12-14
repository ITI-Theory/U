/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the cost of judging a law by its theory, the record (ISS-176), written by
books/T-Theory/computer-science/decide_cost.py on 2026-12-14

Synthetic monotone tables of n levels by 6 categories, decided by `decide +kernel` in `lake env lean`: (a) the theory's
own `Ordinal` (all pairs), (b) the adjacent paraphrase. Per n: the cost over the baseline (12510 ms) in
milliseconds, best of 2; the least-squares slopes of log cost on log n (thousandths; none if a cost is not positive,
the log undefined). Times from the measuring run's log (decide_cost_run1.log), the registered first run. Registered in commit 038bd3e1; judged in `DecideCostJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.DecideCost

structure Size where
  n : Nat
  fullMs : Int
  adjacentMs : Int
  deriving Repr

def sizes : List Size :=
  [⟨16, 630, -1020⟩,
   ⟨32, -1360, -300⟩,
   ⟨64, 1140, -1680⟩,
   ⟨128, 12960, -1950⟩]

def slopeFull : Option Int := none
def slopeAdjacent : Option Int := none

end TTLib.Books.ComputerScience.DecideCost
