/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.List.Sort
import TTLib.Core.Claims
import TTLib.Books.Economics.Criticality

/-!
# Economics: markets near criticality, judged (ISS-176)

Registered in commit 5b8ecc40 before any return was computed (the stylised facts known: a check of the programme's
reading); the record `Criticality` is written by books/T-Theory/economics/criticality.py. Medians by Mathlib's insertion
sort.
-/

namespace TTLib.Books.Economics.CriticalityJudge

open TTLib Criticality

opaque stocksObs : List Stock

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  stocks : stocksObs = Criticality.stocks

/-- Twice the median. -/
def twiceMedian (l : List Nat) : Nat :=
  let s := l.insertionSort (· ≤ ·)
  let n := s.length
  if n % 2 == 1 then 2 * s.getD (n / 2) 0 else s.getD (n / 2 - 1) 0 + s.getD (n / 2) 0

def cC1 : Claim where
  id := "Economics.c1-inverse-cubic"
  text := "Registered C1: the median tail exponent of daily absolute returns over 20 large stocks lies in [2, 4] (the \
    inverse cubic law)."
  statement := ∀ [Recorded], 4000 ≤ twiceMedian (stocksObs.map (·.hill)) ∧ twiceMedian (stocksObs.map (·.hill)) ≤ 8000

instance : Witness cC1 := .of fun {h} => by rw [h.stocks]; decide

def cC2 : Claim where
  id := "Economics.c2-volatility-memory"
  text := "Registered C2: volatility has long memory, the DFA exponent of absolute returns above 0.6 in at least 15 of \
    20 stocks."
  statement := ∀ [Recorded], 15 ≤ stocksObs.countP (fun s => decide (600 < s.dfa))

instance : Witness cC2 := .of fun {h} => by rw [h.stocks]; decide

def cC3 : Claim where
  id := "Economics.c3-shuffled-control"
  text := "Registered C3, the control: shuffled returns' DFA exponent has a median in [0.45, 0.55]."
  statement := ∀ [Recorded], 900 ≤ twiceMedian (stocksObs.map (·.dfaShuffled)) ∧
    twiceMedian (stocksObs.map (·.dfaShuffled)) ≤ 1100

instance : Witness cC3 := .of fun {h} => by rw [h.stocks]; decide

end TTLib.Books.Economics.CriticalityJudge
