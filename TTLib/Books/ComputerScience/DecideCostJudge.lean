/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComputerScience.DecideCost
import TTLib.Books.ComputerScience.DecideProfile

/-!
# Computer Science: the cost of judging a law by its theory, judged (ISS-176)

Registered in commit 038bd3e1 before any code; the record `DecideCost` is written by
books/T-Theory/computer-science/decide_cost.py, from the registered first run.
-/

namespace TTLib.Books.ComputerScience.DecideCostJudge

open TTLib DecideCost

opaque sizesObs : List Size
opaque slopeFullObs : Option Int
opaque slopeAdjacentObs : Option Int

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  sizes : sizesObs = DecideCost.sizes
  full : slopeFullObs = DecideCost.slopeFull
  adjacent : slopeAdjacentObs = DecideCost.slopeAdjacent

def inRange (o : Option Int) (lo hi : Int) : Bool :=
  match o with
  | some x => decide (lo ≤ x ∧ x ≤ hi)
  | none => false

def cK1 : Claim where
  id := "ComputerScience.k1-full-quadratic"
  text := "Registered K1: deciding the theory's own predicate costs as n^2: the slope of log cost on log n in \
    [1.6, 2.4]."
  statement := ∀ [Recorded], inRange slopeFullObs 1600 2400 = true
  denial := ∀ [Recorded], ¬ inRange slopeFullObs 1600 2400 = true

instance : Refutation cK1 := .ofDenial fun {h} => by rw [h.full]; decide

def cK2 : Claim where
  id := "ComputerScience.k2-adjacent-linear"
  text := "Registered K2: deciding the adjacent paraphrase costs as n: the slope in [0.6, 1.4]."
  statement := ∀ [Recorded], inRange slopeAdjacentObs 600 1400 = true
  denial := ∀ [Recorded], ¬ inRange slopeAdjacentObs 600 1400 = true

instance : Refutation cK2 := .ofDenial fun {h} => by rw [h.adjacent]; decide

def cheaper (ss : List Size) : Bool :=
  ss.any fun s => s.n == 128 && decide (10 * s.adjacentMs ≤ s.fullMs)

def cK3 : Claim where
  id := "ComputerScience.k3-adjacent-cheaper"
  text := "Registered K3: at 128 levels the adjacent paraphrase is at least ten times cheaper than the theory's own \
    predicate."
  statement := ∀ [Recorded], cheaper sizesObs = true

instance : Witness cK3 := .of fun {h} => by rw [h.sizes]; decide

opaque profFullObs : Option Int
opaque profAdjacentObs : Option Int

/-- The in-Lean record (the profiler's type-checking times), as the script wrote it. -/
class Profiled : Prop where
  full : profFullObs = DecideProfile.slopeFull
  adjacent : profAdjacentObs = DecideProfile.slopeAdjacent

def cK4 : Claim where
  id := "ComputerScience.k4-full-quadratic-in-lean"
  text := "Registered K4: measured inside Lean (the kernel's type-checking time), deciding the theory's own predicate \
    costs as n^2: the slope in [1.6, 2.4]."
  statement := ∀ [Profiled], inRange profFullObs 1600 2400 = true

instance : Witness cK4 := .of fun {h} => by rw [h.full]; decide

def cK5 : Claim where
  id := "ComputerScience.k5-adjacent-linear-in-lean"
  text := "Registered K5: measured inside Lean, deciding the adjacent check costs as n: the slope in [0.6, 1.4]."
  statement := ∀ [Profiled], inRange profAdjacentObs 600 1400 = true

instance : Witness cK5 := .of fun {h} => by rw [h.adjacent]; decide

end TTLib.Books.ComputerScience.DecideCostJudge
