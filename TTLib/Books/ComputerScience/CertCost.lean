/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the cost of a certificate check, the record (ISS-176), written by
books/T-Theory/computer-science/certificate_cost.py on 2026-12-14

The learned-fear chain from entry 100: k links checked in one theorem (one) or in k/3 theorems of three links
(split). Per k: the cost over the baseline (26715 ms) in milliseconds, best of 2, floored at 500; the
least-squares slopes of log cost on log k (thousandths). Registered in commit 81e01339; judged in `CertCostJudge`.
Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.CertCost

structure Size where
  k : Nat
  oneMs : Int
  splitMs : Int
  deriving Repr

def sizes : List Size :=
  [⟨6, 2622, 3405⟩,
   ⟨12, 3156, 4048⟩,
   ⟨24, 8589, 8157⟩,
   ⟨48, 22566, 18307⟩]

def slopeOne : Int := 1076
def slopeSplit : Int := 829

end TTLib.Books.ComputerScience.CertCost
