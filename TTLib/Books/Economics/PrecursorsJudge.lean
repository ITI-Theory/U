/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Economics.Precursors
import TTLib.Books.Economics.CorrelationPrecursor

/-!
# Economics: precursors of large falls, judged (ISS-176)

Registered in commit 916fce9e before any precursor statistic was computed; the record `Precursors` is written by
books/T-Theory/economics/precursors.py.
-/

namespace TTLib.Books.Economics.PrecursorsJudge

open TTLib Precursors

opaque eventsObs : List Event
opaque marketObs : List CorrelationPrecursor.Event × Int × Int

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  events : eventsObs = Precursors.events
  market : marketObs = (CorrelationPrecursor.events, CorrelationPrecursor.baselineMeanCorr,
    CorrelationPrecursor.baselineShare)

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

/-! K1-K2, registered in commit 879f5db4 after P1-P2: correlation before market-wide falls (`CorrelationPrecursor`). -/

def cK1 : Claim where
  id := "Economics.k1-correlation-precursor"
  text := "Registered K1 (correlation length grows): before at least two thirds of market-wide falls, the 20 stocks' \
    mean pairwise correlation is above its ordinary median."
  statement := ∀ [Recorded], 2 * marketObs.1.length ≤ 3 * marketObs.1.countP (fun e => marketObs.2.1 < e.meanCorr)
  denial := ∀ [Recorded], ¬ 2 * marketObs.1.length ≤ 3 * marketObs.1.countP (fun e => marketObs.2.1 < e.meanCorr)

instance : Witness cK1 := .of fun {h} => by rw [h.market]; decide

def cK2 : Claim where
  id := "Economics.k2-spectral-precursor"
  text := "Registered K2 (spectral concentration): so the largest eigenvalue's share of their correlation matrix."
  statement := ∀ [Recorded], 2 * marketObs.1.length ≤ 3 * marketObs.1.countP (fun e => marketObs.2.2 < e.share)
  denial := ∀ [Recorded], ¬ 2 * marketObs.1.length ≤ 3 * marketObs.1.countP (fun e => marketObs.2.2 < e.share)

instance : Witness cK2 := .of fun {h} => by rw [h.market]; decide

end TTLib.Books.Economics.PrecursorsJudge
