/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.CrowdCfsm

/-!
# Complex Systems: the single file as a collision-free speed model with a reaction time, judged (ISS-176)

Registered in commit f5dd36e0 after the full velocity difference test's F1-F3 and because of them; the record
`CrowdCfsm` is written by books/T-Theory/complex-systems/crowd_cfsm.py. Stop-and-go: at least 10% of walker-frames slower than 0.1 m/s
(1000 ten-thousandths). A simulation that ran away reproduces nothing (resolved against the claim, after the first run).
-/

namespace TTLib.Books.ComplexSystems.CrowdCfsmJudge

open TTLib CrowdCfsm

opaque tauObs : Int
opaque timeGapObs : Int
opaque runsObs : List Run

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  tau : tauObs = CrowdCfsm.tau
  timeGap : timeGapObs = CrowdCfsm.timeGap
  runs : runsObs = CrowdCfsm.runs

def observedSG (r : Run) : Bool := decide (1000 ≤ r.slowObs)

/-- F2: the margin's sign matches observed stop-and-go in at least 5 runs, with runs predicted on both sides. -/
def marginMatches (rs : List Run) : Bool :=
  decide (5 ≤ rs.countP (fun r => decide (0 < r.margin) == observedSG r)) &&
    rs.any (fun r => decide (0 < r.margin)) && rs.any (fun r => decide (r.margin ≤ 0))

/-- F3: the simulation reproduces observed stop-and-go (or its absence) in at least 5 runs, never by running away. -/
def simMatches (rs : List Run) : Bool :=
  decide (5 ≤ rs.countP (fun r => !r.ranAway && decide (1000 ≤ r.slowSim) == observedSG r))

def cCF1 : Claim where
  id := "ComplexSystems.cf1-reaction-time"
  text := "Registered CF1: the measured follow lag is a reaction time (0.25 to 1.5 s) and the fitted time gap positive."
  statement := ∀ [Recorded], 250000 ≤ tauObs ∧ tauObs ≤ 1500000 ∧ 0 < timeGapObs

instance : Witness cCF1 := .of fun {h} => by rw [h.tau, h.timeGap]; decide

def cCF2 : Claim where
  id := "ComplexSystems.cf2-delay-margin"
  text := "Registered CF2: with the reaction time measured, the ring margin predicts which runs stop and go, in at \
    least 5 of 6."
  statement := ∀ [Recorded], marginMatches runsObs = true
  denial := ∀ [Recorded], ¬ marginMatches runsObs = true

instance : Refutation cCF2 := .ofDenial fun {h} => by rw [h.runs]; decide

def cCF3 : Claim where
  id := "ComplexSystems.cf3-delay-simulated"
  text := "Registered CF3: the fitted model, simulated on each ring with its delay, stops and goes in the same runs as the walkers, in \
    at least 5 of 6."
  statement := ∀ [Recorded], simMatches runsObs = true
  denial := ∀ [Recorded], ¬ simMatches runsObs = true

instance : Refutation cCF3 := .ofDenial fun {h} => by rw [h.runs]; decide

end TTLib.Books.ComplexSystems.CrowdCfsmJudge
