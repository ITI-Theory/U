/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Economics.Precursors

/-!
# Economics: precursors of large falls, judged (ISS-176)

Registered in commit 916fce9e before any precursor statistic was computed; the record `Precursors` is written by
books/T-Theory/economics/precursors.py.
-/

namespace TTLib.Books.Economics.PrecursorsJudge

open TTLib Precursors

opaque eventsObs : List Event

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  events : eventsObs = Precursors.events

def cP1 : Claim where
  id := "Economics.p1-variance-precursor"
  text := "Registered P1: before at least two thirds of large falls, return variance is above the stock's ordinary \
    median."
  statement := ∀ [Recorded], 2 * eventsObs.length ≤ 3 * eventsObs.countP (·.varianceUp)

set_option maxRecDepth 20000 in
instance : Witness cP1 := .of fun {h} => by rw [h.events]; decide

def cP2 : Claim where
  id := "Economics.p2-slowing-down"
  text := "Registered P2 (critical slowing down): before at least two thirds of large falls, the lag-1 autocorrelation \
    of returns is above the stock's ordinary median."
  statement := ∀ [Recorded], 2 * eventsObs.length ≤ 3 * eventsObs.countP (·.autocorrUp)
  denial := ∀ [Recorded], ¬ 2 * eventsObs.length ≤ 3 * eventsObs.countP (·.autocorrUp)

set_option maxRecDepth 20000 in
instance : Refutation cP2 := .ofDenial fun {h} => by rw [h.events]; decide

end TTLib.Books.Economics.PrecursorsJudge
