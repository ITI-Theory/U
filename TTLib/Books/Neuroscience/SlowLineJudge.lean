/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.SlowLine

/-!
# Neuroscience: the memory in the body's slow rhythm, judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit 12c424b2); the record `SlowLine` is written by
books/T-Theory/neuroscience/hrv_linewidth.py from PhysioNet Fantasia (40 healthy adults, two hours at rest). The LF
line of heart rate (0.02-0.15 Hz), fitted as a Lorentzian and as a Gaussian over a power-law background;
tau_m = 1/(pi FWHM). The median is taken over the records in which the line was found.

M1 (a damped oscillator): the Lorentzian better in at least two thirds of the records with a line. M2 (seconds): the
median tau_m at least 1 s. M3 (minutes): the median tau_m at least 60 s. M4, a check: a line in at least 27 of 40.
-/

namespace TTLib.Books.Neuroscience.SlowLineJudge

open TTLib SlowLine

opaque recsObs : List Rec

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  recs : recsObs = SlowLine.recs

/-- The record's order: records 1 to 40, the twenty young first. -/
theorem order : SlowLine.recs.map (fun r => (r.n, r.elderly)) =
    (List.range 40).map fun i => (i + 1, if i < 20 then 0 else 1) := rfl

/-- Structural insertion sort, so that `decide` can evaluate it. -/
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

def sort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (sort xs)

def withLine (l : List Rec) : List Rec := l.filter (·.peak)

def median (l : List Rec) : Nat :=
  let t := sort ((withLine l).map (·.tau))
  t.getD (t.length / 2) 0

def cM1 : Claim where
  id := "Neuroscience.m1-slow-line-damped"
  text := "Registered M1: in heart rate at rest, the 0.1 Hz line is fitted better by a damped oscillator's Lorentzian \
    than by a Gaussian in at least two thirds of the records in which it is found. It is, in 16 of 23."
  statement := ∀ [Recorded], 2 * (withLine recsObs).length ≤ 3 * ((withLine recsObs).filter (·.lorentzBetter)).length
  denial := ∀ [Recorded], ¬ 2 * (withLine recsObs).length ≤ 3 * ((withLine recsObs).filter (·.lorentzBetter)).length

instance : Witness cM1 := .of fun {h} => by
  rw [h.recs]; decide

def cM2 : Claim where
  id := "Neuroscience.m2-slow-memory-seconds"
  text := "Registered M2: the memory timescale the temporal-dynamics paper's formula gives from the 0.1 Hz line is at \
    least a second (median). It is: 5.0 s."
  statement := ∀ [Recorded], 1000 ≤ median recsObs
  denial := ∀ [Recorded], ¬ 1000 ≤ median recsObs

instance : Witness cM2 := .of fun {h} => by
  rw [h.recs]; decide

def cM3 : Claim where
  id := "Neuroscience.m3-slow-memory-minutes"
  text := "Registered M3: that timescale reaches minutes, a median of at least 60 s. It does not: 5.0 s."
  statement := ∀ [Recorded], 60000 ≤ median recsObs
  denial := ∀ [Recorded], ¬ 60000 ≤ median recsObs

instance : Refutation cM3 := .ofDenial fun {h} => by
  rw [h.recs]; decide

def cM4 : Claim where
  id := "Neuroscience.m4-slow-line-found"
  text := "Registered M4, a check: the 0.1 Hz line stands above the background in at least 27 of the 40 records. It \
    does in 23."
  statement := ∀ [Recorded], 27 ≤ (withLine recsObs).length
  denial := ∀ [Recorded], ¬ 27 ≤ (withLine recsObs).length

instance : Refutation cM4 := .ofDenial fun {h} => by
  rw [h.recs]; decide

def cWhatHolds : Claim where
  id := "Neuroscience.slow-line-what-holds"
  text := "What holds: the 0.1 Hz line is found in 15 of 20 young adults and 8 of 20 elderly; where found, the memory \
    it implies has a median of 5.0 s and a range of 2.2 to 32 s, about seventeen times the alpha line's."
  statement := ∀ [Recorded], ((withLine recsObs).filter (·.elderly = 0)).length = 15 ∧
    ((withLine recsObs).filter (·.elderly = 1)).length = 8 ∧ median recsObs = 4998 ∧
    (sort ((withLine recsObs).map (·.tau))).head? = some 2147 ∧
    (sort ((withLine recsObs).map (·.tau))).getLast? = some 32034

instance : Witness cWhatHolds := .of fun {h} => by
  rw [h.recs]; decide

def claims : List Claim := [cM1, cM2, cM3, cM4, cWhatHolds]

end TTLib.Books.Neuroscience.SlowLineJudge
