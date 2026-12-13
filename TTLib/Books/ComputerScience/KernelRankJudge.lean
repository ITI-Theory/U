/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComputerScience.KernelRank

/-!
# Computer Science: does the propagator step need N^2? judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit 99b47671); the record `KernelRank` is written by
books/T-Theory/computer-science/kernel_rank.py. The swarm paper's kernel e^(-d) between two cubes of points.

H1 (far blocks are low rank): separated, the epsilon-rank at most 40 at every m, and rank(4096) - rank(64) at most
10. H2 (near blocks are not): touching, rank(4096) at least rank(64) + 20. H3, a check: the separated m = 4096 block
truncated to its rank reproduces its product to a relative error at most 1e-5.
-/

namespace TTLib.Books.ComputerScience.KernelRankJudge

open TTLib KernelRank

opaque blocksObs : List Block
opaque errObs : Nat

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  blocks : blocksObs = KernelRank.blocks
  err : errObs = KernelRank.truncError

/-- The record's order: separated then touching, m = 64, 256, 1024, 4096. -/
theorem order : KernelRank.blocks.map (fun b => (b.kind, b.m)) =
    [0, 1].flatMap fun k => [64, 256, 1024, 4096].map fun m => (k, m) := rfl

def rank (l : List Block) (k m : Nat) : Nat := ((l.find? fun b => b.kind == k && b.m == m).map (·.rank)).getD 0

def cH1 : Claim where
  id := "ComputerScience.h1-far-blocks-low-rank"
  text := "Registered H1: for the swarm paper's kernel e^(-d), the block between two well-separated clusters has \
    numerical rank (to 1e-6) at most 40 however many agents they hold, growing by at most 10 from 64 agents to 4,096. \
    It does: 28, 37, 37, 38."
  statement := ∀ [Recorded], ((blocksObs.filter (·.kind = 0)).all (·.rank ≤ 40)) = true ∧
    rank blocksObs 0 4096 ≤ rank blocksObs 0 64 + 10
  denial := ∀ [Recorded], ¬ (((blocksObs.filter (·.kind = 0)).all (·.rank ≤ 40)) = true ∧
    rank blocksObs 0 4096 ≤ rank blocksObs 0 64 + 10)

instance : Witness cH1 := .of fun {h} => by
  rw [h.blocks]; decide

def cH2 : Claim where
  id := "ComputerScience.h2-near-blocks-not"
  text := "Registered H2: for touching clusters the rank grows with the agents, by at least 20 from 64 to 4,096. It \
    grows from 43 to 328."
  statement := ∀ [Recorded], rank blocksObs 1 64 + 20 ≤ rank blocksObs 1 4096
  denial := ∀ [Recorded], ¬ rank blocksObs 1 64 + 20 ≤ rank blocksObs 1 4096

instance : Witness cH2 := .of fun {h} => by
  rw [h.blocks]; decide

def cH3 : Claim where
  id := "ComputerScience.h3-truncation-exact-enough"
  text := "Registered H3, a check: the separated block of 4,096 agents a side, truncated to its 38 singular values, \
    reproduces its product with a random vector to a relative error of at most 1e-5 (2.2e-6)."
  statement := ∀ [Recorded], errObs ≤ 10 ^ 7
  denial := ∀ [Recorded], ¬ errObs ≤ 10 ^ 7

instance : Witness cH3 := .of fun {h} => by
  rw [h.err]; decide

def claims : List Claim := [cH1, cH2, cH3]

end TTLib.Books.ComputerScience.KernelRankJudge
