/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.Ladder

/-!
# Complex Systems: the stubbornness ladder, judged (ISS-176)

Registered before it was run (ISSUES.md, ISS-176, commit 2edea22d); the record `Ladder` is written by
books/T-Theory/complex-systems/flock_ladder.py. The flock of `FlockJudge` with 20 informed agents of 400 and a rising
number of stubborn ones, under shared control: D, the one-step kernel; Z, the zero centre. The hypothesis, a balance: a
shared-control flock turns while its stubborn are fewer than its informed and stops once they outnumber them.

L1: Z succeeds in at least 10 of 20 seeds with 1% and with 2% stubborn. L2: Z succeeds in fewer than 10 of 20 with 6% and
with 8%. L3: the same two for D.
-/

namespace TTLib.Books.ComplexSystems.LadderJudge

open TTLib Ladder

opaque rungsObs : List Rung

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  rungs : rungsObs = Ladder.rungs

/-- The stubborn counts of the ladder, in the record's order (0, 1, 2, 3, 4, 5, 6, 8, 10% of 400). -/
def shares : List Nat := [0, 4, 8, 12, 16, 20, 24, 32, 40]

/-- The rung of protocol `p` (0 D, 1 Z) at the ladder's `i`th share. -/
def pick (l : List Rung) (p i : Nat) : Rung := l.getD (9 * p + i) default

/-- The record's order, checked: D then Z, each at the nine shares. -/
theorem order : Ladder.rungs.map (fun r => (r.protocol, r.stubborn)) =
    (shares.map fun k => ("D", k)) ++ (shares.map fun k => ("Z", k)) := rfl

/-- Successes out of the 20 seeds. -/
def successes (r : Rung) : Nat := (r.times.filter (0 < ·)).length

/-- The balance's two sides for protocol `p`: turning with 1% and 2% stubborn, not turning with 6% and 8%. -/
def Turns (l : List Rung) (p : Nat) : Prop := 10 ≤ successes (pick l p 1) ∧ 10 ≤ successes (pick l p 2)
def Held (l : List Rung) (p : Nat) : Prop := successes (pick l p 6) < 10 ∧ successes (pick l p 7) < 10

instance (l : List Rung) (p : Nat) : Decidable (Turns l p) := by unfold Turns; infer_instance
instance (l : List Rung) (p : Nat) : Decidable (Held l p) := by unfold Held; infer_instance

def cL1 : Claim where
  id := "ComplexSystems.l1-zero-turns"
  text := "Registered L1: the zero centre turns the flock in at least 10 of 20 seeds with 1% and with 2% stubborn \
    (stubborn fewer than half the 5% informed)."
  statement := ∀ [Recorded], Turns rungsObs 1
  denial := ∀ [Recorded], ¬ Turns rungsObs 1

instance : Refutation cL1 := .ofDenial fun {h} => by
  rw [h.rungs]; decide

def cL2 : Claim where
  id := "ComplexSystems.l2-zero-held"
  text := "Registered L2: the zero centre turns the flock in fewer than 10 of 20 seeds with 6% and with 8% stubborn."
  statement := ∀ [Recorded], Held rungsObs 1

instance : Witness cL2 := .of fun {h} => by
  rw [h.rungs]; decide

def cL3 : Claim where
  id := "ComplexSystems.l3-kernel-balance"
  text := "Registered L3: the one-step kernel turns the flock in at least 10 of 20 seeds with 1% and 2% stubborn, and \
    in fewer than 10 with 6% and 8%."
  statement := ∀ [Recorded], Turns rungsObs 0 ∧ Held rungsObs 0
  denial := ∀ [Recorded], ¬ (Turns rungsObs 0 ∧ Held rungsObs 0)

instance : Refutation cL3 := .ofDenial fun {h} => by
  rw [h.rungs]; decide

def cCommitment : Claim where
  id := "ComplexSystems.l-commitment"
  text := "What holds: the balance is not one of numbers. With 20 informed agents of 400, 8 stubborn ones (2%) already \
    hold the zero centre's flock in 18 of 20 seeds and the kernel's in 11, and 16 (4%) hold both in every seed. A \
    stubborn agent holds absolutely; an informed one only leans: commitment, not headcount, decides."
  statement := ∀ [Recorded], successes (pick rungsObs 1 2) = 2 ∧ successes (pick rungsObs 0 2) = 9 ∧
    successes (pick rungsObs 0 4) = 0 ∧ successes (pick rungsObs 1 4) = 0

instance : Witness cCommitment := .of fun {h} => by
  rw [h.rungs]; decide

def claims : List Claim := [cL1, cL2, cL3, cCommitment]

end TTLib.Books.ComplexSystems.LadderJudge
