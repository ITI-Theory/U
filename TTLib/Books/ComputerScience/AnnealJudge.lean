/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComputerScience.Anneal

/-!
# Computer Science: the stronger baseline for QUANT-EXP-1, judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit 43aa4858); the record `Anneal` is written by
books/T-Theory/computer-science/anneal_baseline.py. QUANT-EXP-1's landscape and measure; classical simulated annealing
on the same 256 states, computed exactly, against the published quantum anneal. Criteria on 400 sweeps (the first five
runs; 50 sweeps reported).

Q1 (the quantum advantage as the papers read it): the quantum final exceeds the best classical final by at least 0.10.
Q2 (the classical rival suffices): the best classical final is at least the quantum final. Q3 (not a lucky T0): the
classical final is at least the quantum final for at least three of the five T0.
-/

namespace TTLib.Books.ComputerScience.AnnealJudge

open TTLib Anneal

opaque runsObs : List Run
opaque quantumObs : Nat

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  runs : runsObs = Anneal.runs
  quantum : quantumObs = Anneal.quantumFinal

/-- The record's order, checked: 400 sweeps then 50, T0 = 0.25, 0.5, 1, 2, 4. -/
theorem order : Anneal.runs.map (fun r => (r.sweeps, r.t0)) =
    [400, 50].flatMap fun s => [250, 500, 1000, 2000, 4000].map fun t => (s, t) := rfl

/-- The 400-sweep runs' finals. -/
def finals (l : List Run) : List Nat := (l.take 5).map (·.final)

def best (l : List Run) : Nat := (finals l).foldl max 0

def cQ1 : Claim where
  id := "ComputerScience.q1-quantum-advantage"
  text := "Registered Q1 (the quantum advantage as the papers read it): on QUANT-EXP-1's own landscape the quantum \
    anneal's final Awe-dominant occupancy exceeds the best classical annealing's by at least 0.10. It does not: \
    0.408 against 0.992."
  statement := ∀ [Recorded], best runsObs + 1000 ≤ quantumObs
  denial := ∀ [Recorded], ¬ best runsObs + 1000 ≤ quantumObs

instance : Refutation cQ1 := .ofDenial fun {h} => by
  rw [h.runs, h.quantum]; decide

def cQ2 : Claim where
  id := "ComputerScience.q2-classical-suffices"
  text := "Registered Q2 (the classical rival suffices): exact classical simulated annealing on the same 256 states, \
    from the Fear state, ends in the Awe-dominant states at least as often as the published quantum anneal: 0.992 \
    (T0 = 0.5, 400 sweeps) against 0.408."
  statement := ∀ [Recorded], quantumObs ≤ best runsObs

instance : Witness cQ2 := .of fun {h} => by
  rw [h.runs, h.quantum]; decide

def cQ3 : Claim where
  id := "ComputerScience.q3-not-lucky"
  text := "Registered Q3 (not a lucky T0): the classical final is at least the quantum final for at least three of \
    the five starting temperatures; it is for all five (0.68 to 0.99)."
  statement := ∀ [Recorded], 3 ≤ ((finals runsObs).filter (quantumObs ≤ ·)).length

instance : Witness cQ3 := .of fun {h} => by
  rw [h.runs, h.quantum]; decide

def claims : List Claim := [cQ1, cQ2, cQ3]

end TTLib.Books.ComputerScience.AnnealJudge
