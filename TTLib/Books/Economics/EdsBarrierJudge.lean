/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Economics.EdsBarrier

/-!
# Economics: the EDS barrier against geometric Brownian motion, judged (ISS-176)

Registered before the archive was opened (ISSUES.md, ISS-176, commit c6689eac); the record `EdsBarrier` is written by
books/T-Theory/economics/eds_barrier.py. Heavy tails and volatility clustering predict more falls to 30% of the start
within five years than GBM, calibrated to each stock, expects.
-/

namespace TTLib.Books.Economics.EdsBarrierJudge

open TTLib EdsBarrier

opaque stocksObs : List Stock

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  stocks : stocksObs = EdsBarrier.stocks

def observedMicro (ss : List Stock) : Nat := (ss.map (·.observed * 1000000)).sum
def expectedMicro (ss : List Stock) : Nat := (ss.map (·.expectedMicro)).sum
def above (ss : List Stock) : Nat := ss.countP fun s => s.observed * 1000000 > s.expectedMicro
def below (ss : List Stock) : Nat := ss.countP fun s => s.observed * 1000000 < s.expectedMicro

def cE1 : Claim where
  id := "Economics.e1-more-than-gbm"
  text := "Registered E1: over 20 large US stocks, falls to 30% of the start within five years outnumber geometric \
    Brownian motion's expected count."
  statement := ∀ [Recorded], expectedMicro stocksObs < observedMicro stocksObs
  denial := ∀ [Recorded], ¬ expectedMicro stocksObs < observedMicro stocksObs

instance : Refutation cE1 := .ofDenial fun {h} => by rw [h.stocks]; decide

def cE2 : Claim where
  id := "Economics.e2-twice-gbm"
  text := "Registered E2: the falls are at least twice GBM's expected count."
  statement := ∀ [Recorded], 2 * expectedMicro stocksObs ≤ observedMicro stocksObs
  denial := ∀ [Recorded], ¬ 2 * expectedMicro stocksObs ≤ observedMicro stocksObs

instance : Refutation cE2 := .ofDenial fun {h} => by rw [h.stocks]; decide

def cE3 : Claim where
  id := "Economics.e3-most-stocks-above"
  text := "Registered E3: more stocks fall to the barrier more often than GBM expects than less often."
  statement := ∀ [Recorded], below stocksObs < above stocksObs
  denial := ∀ [Recorded], ¬ below stocksObs < above stocksObs

instance : Refutation cE3 := .ofDenial fun {h} => by rw [h.stocks]; decide

end TTLib.Books.Economics.EdsBarrierJudge
