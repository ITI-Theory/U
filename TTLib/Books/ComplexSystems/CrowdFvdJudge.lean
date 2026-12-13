/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.CrowdFvd

/-!
# Complex Systems: the single file with the leader's pull, judged (ISS-176)

Registered in commit d5e44236 after the optimal velocity test's W1-W3 and because of them; the record `CrowdFvd` is
written by books/T-Theory/complex-systems/crowd_fvd.py. Stop-and-go: at least 10% of walker-frames slower than 0.1 m/s
(1000 ten-thousandths). A simulation that ran away reproduces nothing (resolved against the claim, after the first run).
-/

namespace TTLib.Books.ComplexSystems.CrowdFvdJudge

open TTLib CrowdFvd

opaque aObs : Int
opaque lamObs : Int
opaque runsObs : List Run

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  a : aObs = CrowdFvd.a
  lam : lamObs = CrowdFvd.lam
  runs : runsObs = CrowdFvd.runs

def observedSG (r : Run) : Bool := decide (1000 ≤ r.slowObs)

/-- F2: the margin's sign matches observed stop-and-go in at least 5 runs, with runs predicted on both sides. -/
def marginMatches (rs : List Run) : Bool :=
  decide (5 ≤ rs.countP (fun r => decide (0 < r.margin) == observedSG r)) &&
    rs.any (fun r => decide (0 < r.margin)) && rs.any (fun r => decide (r.margin ≤ 0))

/-- F3: the simulation reproduces observed stop-and-go (or its absence) in at least 5 runs, never by running away. -/
def simMatches (rs : List Run) : Bool :=
  decide (5 ≤ rs.countP (fun r => !r.ranAway && decide (1000 ≤ r.slowSim) == observedSG r))

def cF1 : Claim where
  id := "ComplexSystems.f1-fvd-physical"
  text := "Registered F1: fitted to the single file, the full velocity difference model relaxes towards the even flow \
    (a > 0) and the leader pulls (lam >= 0)."
  statement := ∀ [Recorded], 0 < aObs ∧ 0 ≤ lamObs
  denial := ∀ [Recorded], ¬ (0 < aObs ∧ 0 ≤ lamObs)

instance : Refutation cF1 := .ofDenial fun {h} => by rw [h.a, h.lam]; decide

def cF2 : Claim where
  id := "ComplexSystems.f2-fvd-margin"
  text := "Registered F2: the fitted model's ring margin predicts which runs stop and go, in at least 5 of 6."
  statement := ∀ [Recorded], marginMatches runsObs = true
  denial := ∀ [Recorded], ¬ marginMatches runsObs = true

instance : Refutation cF2 := .ofDenial fun {h} => by rw [h.runs]; decide

def cF3 : Claim where
  id := "ComplexSystems.f3-fvd-simulated"
  text := "Registered F3: the fitted model, simulated on each ring, stops and goes in the same runs as the walkers, in \
    at least 5 of 6."
  statement := ∀ [Recorded], simMatches runsObs = true
  denial := ∀ [Recorded], ¬ simMatches runsObs = true

instance : Refutation cF3 := .ofDenial fun {h} => by rw [h.runs]; decide

end TTLib.Books.ComplexSystems.CrowdFvdJudge
