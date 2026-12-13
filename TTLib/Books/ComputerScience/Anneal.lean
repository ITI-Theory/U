/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the stronger baseline for QUANT-EXP-1, its record (ISS-176), written by books/T-Theory/computer-science/anneal_baseline.py on 2026-12-13

QUANT-EXP-1's landscape and measure; classical simulated annealing on the same 256 states from the Fear state,
computed exactly (random-scan single-spin Metropolis, T linear from T0 to 0); the published quantum anneal (Gamma
5 -> 0, 400 steps, from the driver's ground state). Registered before any code was written (ISSUES.md, ISS-176, commit
43aa4858); judged in `AnnealJudge`. Occupancies in ten-thousandths, T0 in thousandths. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.Anneal

/-- One classical run: its sweeps, its starting temperature T0, its final Awe-dominant occupancy. -/
structure Run where
  sweeps : Nat
  t0 : Nat
  final : Nat
  deriving Repr, Inhabited

def runs : List Run :=
  [⟨400, 250, 6794⟩,
   ⟨400, 500, 9922⟩,
   ⟨400, 1000, 9857⟩,
   ⟨400, 2000, 9743⟩,
   ⟨400, 4000, 9558⟩,
   ⟨50, 250, 1307⟩,
   ⟨50, 500, 7428⟩,
   ⟨50, 1000, 9245⟩,
   ⟨50, 2000, 8887⟩,
   ⟨50, 4000, 8396⟩]

/-- The published quantum anneal: its final and its peak Awe-dominant occupancy. -/
def quantumFinal : Nat := 4077
def quantumPeak : Nat := 4077

end TTLib.Books.ComputerScience.Anneal
