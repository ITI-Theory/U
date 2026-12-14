/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.PsychiatryASD.EiSlopeJudge
import TTLib.Books.PsychiatryASD.LineGroups

/-!
# Psychiatry and ASD: the narrow tongue as a narrow line, judged (ISS-176)

Registered in commit 49e78b5b (after X1-X3; the pooled values seen, not their split by group); the record `LineGroups`
is written by books/T-Theory/psychiatry-asd/sheffield_groups.py. Medians as `EiSlopeJudge`'s. The rank AUC counts every
(autistic, neurotypical) pair: 2 if the autistic value is higher, 1 if tied; AUC >= 0.60 is 5 x count >= 6 x pairs.
-/

namespace TTLib.Books.PsychiatryASD.LineGroupsJudge

open TTLib LineGroups

opaque rowsObs : List Row

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  rows : rowsObs = LineGroups.rows

def taus (l : List Row) (a : Bool) : List Int := (l.filter (·.asd == a)).map (·.tau)
def dfas (l : List Row) (a : Bool) : List Int := (l.filter (·.asd == a)).map (·.dfa)

/-- Twice the number of (autistic, neurotypical) pairs ordered autistic-higher, ties counted once. -/
def score (xs ys : List Int) : Nat :=
  (xs.map fun x => (ys.map fun y => if y < x then 2 else if y == x then 1 else 0).sum).sum

def aucAtLeast60 (xs ys : List Int) : Bool := decide (6 * (xs.length * ys.length) ≤ 5 * score xs ys)

def med := EiSlopeJudge.twiceMedian

def cN1 : Claim where
  id := "PsychiatryASD.n1-line-memory-longer"
  text := "Registered N1 (the narrow Arnold tongue as a narrow alpha line): the autistic adults' median line memory \
    exceeds the neurotypical adults'."
  statement := ∀ [Recorded], med (taus rowsObs false) < med (taus rowsObs true)
  denial := ∀ [Recorded], ¬ med (taus rowsObs false) < med (taus rowsObs true)

set_option maxRecDepth 20000 in
instance : Refutation cN1 := .ofDenial fun {h} => by rw [h.rows]; decide

def cN2 : Claim where
  id := "PsychiatryASD.n2-dfa-higher"
  text := "Registered N2 (deeper wells, more persistence): the autistic adults' median alpha amplitude DFA exceeds the \
    neurotypical adults'."
  statement := ∀ [Recorded], med (dfas rowsObs false) < med (dfas rowsObs true)
  denial := ∀ [Recorded], ¬ med (dfas rowsObs false) < med (dfas rowsObs true)

set_option maxRecDepth 20000 in
instance : Refutation cN2 := .ofDenial fun {h} => by rw [h.rows]; decide

def cN3 : Claim where
  id := "PsychiatryASD.n3-line-memory-auc"
  text := "Registered N3: the autistic adults' line memory ranks above the neurotypical adults' with an AUC of at least \
    0.60."
  statement := ∀ [Recorded], aucAtLeast60 (taus rowsObs true) (taus rowsObs false) = true
  denial := ∀ [Recorded], ¬ aucAtLeast60 (taus rowsObs true) (taus rowsObs false) = true

set_option maxRecDepth 20000 in
instance : Refutation cN3 := .ofDenial fun {h} => by rw [h.rows]; decide

def cN4 : Claim where
  id := "PsychiatryASD.n4-dfa-auc"
  text := "Registered N4: the autistic adults' alpha amplitude DFA ranks above the neurotypical adults' with an AUC of \
    at least 0.60."
  statement := ∀ [Recorded], aucAtLeast60 (dfas rowsObs true) (dfas rowsObs false) = true
  denial := ∀ [Recorded], ¬ aucAtLeast60 (dfas rowsObs true) (dfas rowsObs false) = true

set_option maxRecDepth 20000 in
instance : Refutation cN4 := .ofDenial fun {h} => by rw [h.rows]; decide

end TTLib.Books.PsychiatryASD.LineGroupsJudge
