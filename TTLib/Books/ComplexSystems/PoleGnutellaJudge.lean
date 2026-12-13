/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.PoleGnutella

/-!
# Complex Systems: the pole on a network without cliques, judged (ISS-176)

Registered before the data were read (ISSUES.md, ISS-176, commit ff39faf1); the record `PoleGnutella` is written by
books/T-Theory/complex-systems/pole_network.py with the argument gnutella: SNAP's p2p-Gnutella08, exactly the method of
the ca-GrQc test (`PoleJudge`). Thresholds in ten-thousandths, clustering in thousandths.

Q1: T_sim within 20% of 1/lambda_B. Q2: 1/lambda_B closer to T_sim than 1/lambda_A. Q3, a check on the premise: the
clustering coefficient below 0.05.
-/

namespace TTLib.Books.ComplexSystems.PoleGnutellaJudge

open TTLib

opaque tObs : Nat
opaque bObs : Nat
opaque aObs : Nat
opaque cObs : Nat

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  t : tObs = PoleGnutella.tSim
  b : bObs = PoleGnutella.invLambdaB
  a : aObs = PoleGnutella.invLambdaA
  c : cObs = PoleGnutella.clusteringCoeff

def cQ1 : Claim where
  id := "ComplexSystems.q1-pole-without-cliques"
  text := "Registered Q1 (the pole, where its assumptions hold): on a peer-to-peer network with almost no clustering, \
    the outbreak threshold lies within 20% of the first pole of the non-backtracking propagator, 1/lambda_B. It does \
    not: 0.100 against 0.0377, more than two and a half times off."
  statement := ∀ [Recorded], 4 * bObs ≤ 5 * tObs ∧ 5 * tObs ≤ 6 * bObs
  denial := ∀ [Recorded], ¬ (4 * bObs ≤ 5 * tObs ∧ 5 * tObs ≤ 6 * bObs)

instance : Refutation cQ1 := .ofDenial fun {h} => by rw [h.t, h.b]; decide

def cQ2 : Claim where
  id := "ComplexSystems.q2-nonbacktracking-closer"
  text := "Registered Q2: 1/lambda_B is closer to the simulated threshold than the adjacency's 1/lambda_A. It is, \
    barely (0.0377 against 0.0352, the threshold 0.100)."
  statement := ∀ [Recorded], tObs - bObs < tObs - aObs
  denial := ∀ [Recorded], ¬ tObs - bObs < tObs - aObs

instance : Witness cQ2 := .of fun {h} => by rw [h.t, h.b, h.a]; decide

def cQ3 : Claim where
  id := "ComplexSystems.q3-few-cliques"
  text := "Registered Q3, a check on the premise: the network's clustering coefficient is below 0.05 (it is 0.011)."
  statement := ∀ [Recorded], cObs < 50
  denial := ∀ [Recorded], ¬ cObs < 50

instance : Witness cQ3 := .of fun {h} => by rw [h.c]; decide

def claims : List Claim := [cQ1, cQ2, cQ3]

end TTLib.Books.ComplexSystems.PoleGnutellaJudge
