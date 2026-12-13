/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComputerScience.Capacity

/-!
# Computer Science: temperature near capacity, judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit 9d1a8927); the record `Capacity` is written by
books/T-Theory/computer-science/hopfield_capacity.py. A classical Hopfield network of 400 units; per load 200
retrievals from 10% noise, at zero temperature and annealed (T from 0.3 to 0).

H1, a check: zero temperature retrieves at least 90% at alpha 0.10 and at most 10% at alpha 0.20. H2 (temperature
helps near capacity): at alpha 0.14 the annealed rate exceeds the zero-temperature rate by at least 0.10 (20 of 200).
H3 (it does not hurt far from capacity): at alpha 0.05 the annealed rate is at least the zero-temperature rate minus
0.02 (4 of 200).
-/

namespace TTLib.Books.ComputerScience.CapacityJudge

open TTLib Capacity

opaque loadsObs : List Load

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  loads : loadsObs = Capacity.loads

/-- The record's order, checked. -/
theorem order : Capacity.loads.map (·.alpha) = [50, 100, 120, 140, 160, 200] := rfl

def at_ (l : List Load) (a : Nat) : Load := (l.find? (·.alpha = a)).getD default

def cH1 : Claim where
  id := "ComputerScience.h1-textbook-capacity"
  text := "Registered H1, a check: the classical network at zero temperature retrieves at least 90% of noisy \\
    patterns at load 0.10 and at most 10% at load 0.20 (capacity near 0.14)."
  statement := ∀ [Recorded], 180 ≤ (at_ loadsObs 100).zero ∧ (at_ loadsObs 200).zero ≤ 20
  denial := ∀ [Recorded], ¬ (180 ≤ (at_ loadsObs 100).zero ∧ (at_ loadsObs 200).zero ≤ 20)

instance : Witness cH1 := .of fun {h} => by
  rw [h.loads]; decide

def cH2 : Claim where
  id := "ComputerScience.h2-temperature-helps"
  text := "Registered H2 (temperature helps near capacity, the field-modulated network's 'affective control surface'): \\
    at load 0.14, annealing from T = 0.3 raises retrieval by at least 0.10 over zero temperature."
  statement := ∀ [Recorded], (at_ loadsObs 140).zero + 20 ≤ (at_ loadsObs 140).annealed
  denial := ∀ [Recorded], ¬ (at_ loadsObs 140).zero + 20 ≤ (at_ loadsObs 140).annealed

instance : Refutation cH2 := .ofDenial fun {h} => by
  rw [h.loads]; decide

def cH3 : Claim where
  id := "ComputerScience.h3-harmless-far"
  text := "Registered H3: far from capacity (load 0.05) annealing costs at most 0.02 of the retrievals."
  statement := ∀ [Recorded], (at_ loadsObs 50).zero ≤ (at_ loadsObs 50).annealed + 4
  denial := ∀ [Recorded], ¬ (at_ loadsObs 50).zero ≤ (at_ loadsObs 50).annealed + 4

instance : Witness cH3 := .of fun {h} => by
  rw [h.loads]; decide

def cHurts : Claim where
  id := "ComputerScience.temperature-hurts"
  text := "What holds: near capacity temperature hurts. Annealing from T = 0.3 lowers retrieval at every load from \
    0.10 to 0.16 (179 against 199, 120 against 188, 46 against 157, 12 against 109 of 200)."
  statement := ∀ [Recorded], ∀ a ∈ [100, 120, 140, 160], (at_ loadsObs a).annealed < (at_ loadsObs a).zero

instance : Witness cHurts := .of fun {h} => by
  rw [h.loads]; decide

def claims : List Claim := [cH1, cH2, cH3, cHurts]

end TTLib.Books.ComputerScience.CapacityJudge
