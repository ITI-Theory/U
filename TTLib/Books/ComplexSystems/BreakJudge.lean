/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.Break

/-!
# Complex Systems: breaking and restoring order, judged (ISS-176)

Registered before any code (ISSUES.md, ISS-176, commit b4ab3daa); the record `Break` is written by flock_break.py.
A cell's verdict is by its median order over 20 seeds: with 20 values the median is the mean of the 10th and 11th, so
"median below 0.5" is "their sum below 1000". A0: at d = 0 the aligned flock keeps its median at least 0.9. A1: some
disruptor share breaks the aligned flock, and restoring needs at least twice it in committed agents. A2: some share
where the aligned flock stays ordered and the disordered one does not.
-/

namespace TTLib.Books.ComplexSystems.BreakJudge

open TTLib Break

opaque breakingObs : List Cell
opaque disorderObs : List Cell

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  breaking : breakingObs = Break.breaking
  disorder : disorderObs = Break.fromDisorder

/-- Insertion sort, structural so that `decide` evaluates it. -/
def ins (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: ins x ys

def isort : List Nat → List Nat
  | [] => []
  | x :: xs => ins x (isort xs)

/-- Twice the median, in thousandths (the sum of the 10th and 11th of the sorted 20). -/
def twiceMedian (l : List Nat) : Nat :=
  let s := isort l
  s.getD 9 0 + s.getD 10 0

def broken (c : Cell) : Bool := decide (twiceMedian c.orders < 1000)

def cA0 : Claim where
  id := "ComplexSystems.a0-flock-orders"
  text := "Registered A0, a check: with no disruptors the aligned flock stays aligned (median order at least 0.9). It \
    does, barely: 0.909."
  statement := ∀ [Recorded], (breakingObs.find? (·.share = 0)).all (fun c => decide (1800 ≤ twiceMedian c.orders)) = true

set_option maxRecDepth 8000 in
instance : Witness cA0 := .of fun {h} => by rw [h.breaking]; decide

def cA1 : Claim where
  id := "ComplexSystems.a1-few-break-many-restore"
  text := "Registered A1, the bad-apple asymmetry: some share of disruptors breaks the aligned flock, and restoring \
    order needs at least twice that share of committed members. It fails at its first step: no share up to 30% \
    breaks it; the median order stays at 0.62 or above."
  statement := ∀ [Recorded], breakingObs.any broken = true
  denial := ∀ [Recorded], ¬ breakingObs.any broken = true

set_option maxRecDepth 8000 in
instance : Refutation cA1 := .ofDenial fun {h} => by rw [h.breaking]; decide

def cA2 : Claim where
  id := "ComplexSystems.a2-order-remembers"
  text := "Registered A2: at some disruptor share the aligned flock stays ordered while the disordered one does not \
    become ordered. It holds at every share, zero included: from disorder the flock never orders within 1,000 steps \
    (median 0.29 to 0.44), from order it never loses it. The state depends on its history, before any bad apple."
  statement := ∀ [Recorded], (breakingObs.zip disorderObs).any (fun p => !broken p.1 && broken p.2) = true

set_option maxRecDepth 8000 in
instance : Witness cA2 := .of fun {h} => by rw [h.breaking, h.disorder]; decide

def cEverywhere : Claim where
  id := "ComplexSystems.order-history-everywhere"
  text := "What holds beyond A2: at all sixteen shares, 0 to 30%, the aligned flock stays ordered and the disordered \
    one stays disordered."
  statement := ∀ [Recorded], (breakingObs.zip disorderObs).all (fun p => !broken p.1 && broken p.2) = true ∧
    breakingObs.length = 16

set_option maxRecDepth 8000 in
instance : Witness cEverywhere := .of fun {h} => by rw [h.breaking, h.disorder]; decide

def claims : List Claim := [cA0, cA1, cA2, cEverywhere]

end TTLib.Books.ComplexSystems.BreakJudge
