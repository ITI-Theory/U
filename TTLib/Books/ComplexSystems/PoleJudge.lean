/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.Pole

/-!
# Complex Systems: the threshold as a pole, judged (ISS-176)

Registered before the data were read (ISSUES.md, ISS-176, commit 2759377a); the record `Pole` is written by
books/T-Theory/complex-systems/pole_network.py. The programme's grammar says a transition is a pole of the propagator; on
a network, an outbreak would become possible where the non-backtracking propagator diverges, T = 1/lambda_B.

P1: the simulated threshold (the susceptibility's maximum, bond percolation on SNAP's ca-GrQc) lies within 20% of
1/lambda_B. P2: 1/lambda_B is closer to it than 1/lambda_A. Values in ten-thousandths.
-/

namespace TTLib.Books.ComplexSystems.PoleJudge

open TTLib

/-- The distance between two naturals. -/
def dist (a b : Nat) : Nat := if b ≤ a then a - b else b - a

opaque tObs : Nat
opaque bObs : Nat
opaque aObs : Nat
opaque kObs : Nat

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  t : tObs = Pole.tSim
  b : bObs = Pole.invLambdaB
  a : aObs = Pole.invLambdaA
  k : kObs = Pole.invMeanDegree

def cP1 : Claim where
  id := "ComplexSystems.p1-pole"
  text := "Registered P1 (the threshold as the propagator's pole): on ca-GrQc the simulated outbreak threshold lies \
    within 20% of 1/lambda_B, the non-backtracking propagator's pole."
  statement := ∀ [Recorded], 10 * dist tObs bObs ≤ 2 * tObs
  denial := ∀ [Recorded], ¬ 10 * dist tObs bObs ≤ 2 * tObs

instance : Refutation cP1 := .ofDenial fun {h} => by
  rw [h.t, h.b]; decide

def cP2 : Claim where
  id := "ComplexSystems.p2-nonbacktracking"
  text := "Registered P2: 1/lambda_B is closer to the simulated threshold than 1/lambda_A (it is, by six \
    ten-thousandths, with both six times too low: a nominal pass)."
  statement := ∀ [Recorded], dist tObs bObs < dist tObs aObs

instance : Witness cP2 := .of fun {h} => by
  rw [h.t, h.b, h.a]; decide

def cFirstPole : Claim where
  id := "ComplexSystems.p-first-pole"
  text := "What holds: the network's outbreak threshold is more than five times the first pole's, and within 15% of \
    1/<k>. The first poles belong to modes on a few dozen nodes (the large collaborations, cliques); the transition \
    across the network belongs to a later, spread-out mode. A transition is a pole, but not necessarily the first."
  statement := ∀ [Recorded], 5 * bObs < tObs ∧ 100 * dist tObs kObs ≤ 15 * tObs

instance : Witness cFirstPole := .of fun {h} => by
  rw [h.t, h.b, h.k]; decide

def claims : List Claim := [cP1, cP2, cFirstPole]

end TTLib.Books.ComplexSystems.PoleJudge
