/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.Crowd

/-!
# Complex Systems: stop-and-go in a single file, judged (ISS-176)

Registered before any analysis code (ISSUES.md, ISS-176, commit 38c19bfd); the record `Crowd` is written by
books/T-Theory/complex-systems/crowd_singlefile.py from the Juelich BaSiGo single-file experiment (DOI
10.34735/ped.2013.7). The even flow's optimal-velocity model fitted on all six runs; run r's linear margin
2 V'(26.5/N) cos^2(pi/N) - a, positive iff the even flow is linearly unstable (the ring-road chapter's criterion).
Stop-and-go: at least 5% of walker-frames slower than 0.1 m/s and at least 5% faster than 0.3 m/s.

W1 (the pole, in people): the margin's sign matches observed stop-and-go in at least 5 of 6 runs, with runs predicted
on both sides. W2 (the fitted model reproduces it): the fitted model, simulated on each run's ring, gives stop-and-go in
the same runs as observed, at least 5 of 6. W3, a check on the projection: the walkers' order changes in fewer than 1%
of the frames used.
-/

namespace TTLib.Books.ComplexSystems.CrowdJudge

open TTLib Crowd

opaque fitObs : Fit
opaque runsObs : List Run

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  fit : fitObs = Crowd.fit
  runs : runsObs = Crowd.runs

/-- The record's order: the runs by number of walkers. -/
theorem order : Crowd.runs.map (·.n) = [15, 30, 47, 52, 55, 59] := rfl

def stopGo (slow fast : Nat) : Bool := 500 ≤ slow && 500 ≤ fast
def observed (r : Run) : Bool := stopGo r.slow r.fast
def simulated (r : Run) : Bool := stopGo r.simSlow r.simFast
def unstable (r : Run) : Bool := 0 < r.margin

def poleTest (l : List Run) : Bool :=
  5 ≤ (l.filter fun r => unstable r == observed r).length && l.any unstable && l.any (!unstable ·)

def modelTest (l : List Run) : Bool := 5 ≤ (l.filter fun r => simulated r == observed r).length

def cW1 : Claim where
  id := "ComplexSystems.w1-pole-in-people"
  text := "Registered W1 (the pole, in people): in a single file of walkers on a ring, the sign of the measured even \
    flow's linear margin matches observed stop-and-go in at least 5 of 6 runs, with runs predicted on both sides. It \
    does not: the pooled relaxation rate came out negative (-0.08 per second), every margin is positive, and there is \
    no test."
  statement := ∀ [Recorded], poleTest runsObs = true
  denial := ∀ [Recorded], ¬ poleTest runsObs = true

instance : Refutation cW1 := .ofDenial fun {h} => by
  rw [h.runs]; decide

def cW2 : Claim where
  id := "ComplexSystems.w2-model-reproduces"
  text := "Registered W2 (the fitted model reproduces it): the fitted optimal-velocity model, simulated on each run's \
    ring, gives stop-and-go in the same runs as observed, in at least 5 of 6. It does not: with a negative rate the \
    simulation runs away in every run, and no run met the registered criterion of stop-and-go."
  statement := ∀ [Recorded], modelTest runsObs = true
  denial := ∀ [Recorded], ¬ modelTest runsObs = true

instance : Refutation cW2 := .ofDenial fun {h} => by
  rw [h.runs]; decide

def cW3 : Claim where
  id := "ComplexSystems.w3-order-kept"
  text := "Registered W3, a check on the projection: in each run the walkers' order along the ring changes in fewer \
    than 1% of the frames used."
  statement := ∀ [Recorded], runsObs.all (fun r => r.orderChanges * 100 < r.frames) = true
  denial := ∀ [Recorded], ¬ runsObs.all (fun r => r.orderChanges * 100 < r.frames) = true

instance : Witness cW3 := .of fun {h} => by
  rw [h.runs]; decide

def cWhatHolds : Claim where
  id := "ComplexSystems.crowd-what-holds"
  text := "What holds: the pooled relaxation rate is negative; no run meets the registered stop-and-go criterion, \
    because the dense runs' moving phases are slower than 0.3 m/s; yet the three densest runs (52 to 59 walkers) are \
    stopped more than 30% of the time and the three sparser (15 to 47) less than 3%: the change lies between mean \
    headways of 0.56 and 0.51 m."
  statement := ∀ [Recorded], fitObs.a < 0 ∧ runsObs.all (!observed ·) = true ∧
    (runsObs.filter (52 ≤ ·.n)).all (3000 < ·.slow) = true ∧ (runsObs.filter (·.n ≤ 47)).all (·.slow < 300) = true

instance : Witness cWhatHolds := .of fun {h} => by
  rw [h.fit, h.runs]; decide

def claims : List Claim := [cW1, cW2, cW3, cWhatHolds]

end TTLib.Books.ComplexSystems.CrowdJudge
