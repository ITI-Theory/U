/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the propagator's kernel blocks, their ranks (ISS-176), written by books/T-Theory/computer-science/kernel_rank.py on 2026-12-13

The swarm paper's kernel e^(-d) between two cubes of side 2, separated (kind 0, centres 4 apart) or touching (kind 1,
centres 2 apart), m points uniform in each (seed 0). Per block: the kind, m, the epsilon-rank (singular values at
least 1e-6 of the largest). And the relative error of the separated m = 4096 block truncated to its rank, on a random
vector (units of 1e-12). Registered before any code was written (ISSUES.md, ISS-176, commit 99b47671); judged in
`KernelRankJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.KernelRank

/-- One block. -/
structure Block where
  kind : Nat
  m : Nat
  rank : Nat
  deriving Repr, Inhabited

def blocks : List Block :=
  [⟨0, 64, 28⟩,
   ⟨0, 256, 37⟩,
   ⟨0, 1024, 37⟩,
   ⟨0, 4096, 38⟩,
   ⟨1, 64, 43⟩,
   ⟨1, 256, 92⟩,
   ⟨1, 1024, 175⟩,
   ⟨1, 4096, 328⟩]

/-- The truncated product's relative error, separated m = 4096 (units of 1e-12). -/
def truncError : Nat := 2217994

end TTLib.Books.ComputerScience.KernelRank
