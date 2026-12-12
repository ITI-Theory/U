/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.Flock

/-!
# Complex Systems: a flock without a brain, judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit e5d4d376); the record `Flock` is written by
books/T-Theory/complex-systems/flock_sim.py. Three ways of steering one flock of 400: C, the centre (a leader everyone
copies: the dictator); D, the one-step kernel (the swarm paper's precomputed Green matrix); Z, the zero centre (each
agent and its 7 nearest neighbours, a hidden 5% informed). Intact, with 10% lost, and with 10% stubborn.

S1: intact, D's median turn time is shorter than Z's. S2: lost, C succeeds in fewer seeds than Z. S3: lost, Z succeeds
in at least 45 of 50 seeds, its median turn time at most 20% above intact. S4: stubborn, Z succeeds in at least 25 of 50.
The counts and medians are computed here, from the seeds' turn times.
-/

namespace TTLib.Books.ComplexSystems.FlockJudge

open TTLib Flock

opaque runsObs : List Run
opaque leaderLostObs : List Bool

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  runs : runsObs = Flock.runs
  leaderLost : leaderLostObs = Flock.leaderLost

/-- Insertion into a sorted list (structural, so the kernel evaluates it). -/
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

def sort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (sort xs)

/-- The successful runs' turn times (0 marks a failure). -/
def wins (r : Run) : List Nat := r.times.filter (0 < ·)

/-- Successes out of the 50 seeds. -/
def successes (r : Run) : Nat := (wins r).length

/-- The median turn time of the successful runs, in tenths of a step (the mean of the two middle values when even). -/
def median10 (r : Run) : Nat :=
  let s := sort (wins r)
  5 * (s.getD ((s.length - 1) / 2) 0 + s.getD (s.length / 2) 0)

/-- The run of protocol `p` (0 C, 1 D, 2 Z) in condition `c` (0 intact, 1 lost, 2 stubborn): the record's order. -/
def pick (l : List Run) (p c : Nat) : Run := l.getD (3 * p + c) default

/-- The record's order, checked: protocols C, D, Z, each intact, lost, stubborn. -/
theorem order : Flock.runs.map (fun r => (r.protocol, r.condition)) =
    [("C", "intact"), ("C", "lost"), ("C", "stubborn"), ("D", "intact"), ("D", "lost"), ("D", "stubborn"),
     ("Z", "intact"), ("Z", "lost"), ("Z", "stubborn")] := rfl

def cS1 : Claim where
  id := "ComplexSystems.s1-kernel-speed"
  text := "Registered S1 (the swarm paper's claim): intact, the one-step kernel's median turn time is shorter than the \
    zero centre's."
  statement := ∀ [Recorded], median10 (pick runsObs 1 0) < median10 (pick runsObs 2 0)

instance : Witness cS1 := .of fun {h} => by
  rw [h.runs]; decide

def cS2 : Claim where
  id := "ComplexSystems.s2-dictator-price"
  text := "Registered S2 (the dictator's price): with 10% of agents lost, the centre succeeds in fewer seeds than the \
    zero centre."
  statement := ∀ [Recorded], successes (pick runsObs 0 1) < successes (pick runsObs 2 1)

instance : Witness cS2 := .of fun {h} => by
  rw [h.runs]; decide

def cS3 : Claim where
  id := "ComplexSystems.s3-zero-robust"
  text := "Registered S3 (the zero centre's robustness): with 10% lost, the zero centre succeeds in at least 45 of 50 \
    seeds, its median turn time at most 20% above intact."
  statement := ∀ [Recorded], 45 ≤ successes (pick runsObs 2 1) ∧
    10 * median10 (pick runsObs 2 1) ≤ 12 * median10 (pick runsObs 2 0)

instance : Witness cS3 := .of fun {h} => by
  rw [h.runs]; decide

def cS4 : Claim where
  id := "ComplexSystems.s4-goal-inertia"
  text := "Registered S4 (a goal against inertia): with 10% stubborn, the zero centre's 5% informed turn the flock in \
    at least 25 of 50 seeds."
  statement := ∀ [Recorded], 25 ≤ successes (pick runsObs 2 2)
  denial := ∀ [Recorded], ¬ 25 ≤ successes (pick runsObs 2 2)

instance : Refutation cS4 := .ofDenial fun {h} => by
  rw [h.runs]; decide

def cTradeoff : Claim where
  id := "ComplexSystems.s-tradeoff"
  text := "What holds: the dictator turns the flock in 4 steps (median) and ignores stubborn agents (50 of 50), but \
    fails in 5 of 50 seeds when 10% are lost; the kernel and the zero centre survive the loss (50 and 48 of 50) and \
    are held by 10% stubborn agents in every seed (0 of 50 each). Central control buys speed and immunity to \
    inertia and costs its single point of failure; shared control is robust to loss and captured by inertia."
  statement := ∀ [Recorded], median10 (pick runsObs 0 0) = 40 ∧ successes (pick runsObs 0 2) = 50 ∧
    successes (pick runsObs 0 1) = 45 ∧ successes (pick runsObs 1 1) = 50 ∧ successes (pick runsObs 2 1) = 48 ∧
    successes (pick runsObs 1 2) = 0 ∧ successes (pick runsObs 2 2) = 0

instance : Witness cTradeoff := .of fun {h} => by
  rw [h.runs]; decide

def cMechanism : Claim where
  id := "ComplexSystems.s2-mechanism"
  text := "What S2 rests on: with 10% lost, the dictator fails in exactly the seeds whose leader is among the lost (5 \
    of 50 here, 5 expected); S2's margin over the zero centre (45 to 48) is within the chance of that draw, and the \
    Soma Machine's own runs, with another generator, tie. The mechanism is the robust part."
  statement := ∀ [Recorded], (pick runsObs 0 1).times.map (· == 0) = leaderLostObs

instance : Witness cMechanism := .of fun {h} => by
  rw [h.runs, h.leaderLost]; decide

def claims : List Claim := [cS1, cS2, cS3, cS4, cTradeoff, cMechanism]

end TTLib.Books.ComplexSystems.FlockJudge
