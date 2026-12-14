/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Law.UkExchange

/-!
# Law: the exchange law on unseen grids, judged (ISS-176, E1-E4)

Registered in commit 88c4a8c8 before any page was downloaded; the record `UkExchange` is written by
books/T-Theory/law/uk_exchange.py, blind (sizes and counts printed, the grids after these verdicts). A pair is a cell
`(h, c)` with `h + 1` and `c + 1` inside the grid; the exchange law holds at it when one step down in harm and one step
down in culpability give the same starting point (`TTLib.Theories.Proportionality.TwoAxis.Exchange`).
-/

namespace TTLib.Books.Law.UkExchangeJudge

open TTLib UkExchange

opaque gridsObs : List Grid

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  grids : gridsObs = UkExchange.grids

def cell (g : Grid) (h c : Nat) : Nat := (g.rows.getD h []).getD c 0

def height (g : Grid) : Nat := g.rows.length

def width (g : Grid) : Nat := (g.rows.headD []).length

/-- The pairs `(h, c)` with a step down on both axes inside the grid. -/
def pairs (g : Grid) : List (Nat × Nat) :=
  (List.range (height g - 1)).flatMap fun h => (List.range (width g - 1)).map fun c => (h, c)

/-- Steps down along both axes (`TwoAxis.Axes`). -/
def axes (g : Grid) : Bool :=
  (List.range (height g)).all fun h => (List.range (width g)).all fun c =>
    (h + 1 == height g || decide (cell g (h + 1) c ≤ cell g h c)) && (c + 1 == width g || decide (cell g h (c + 1) ≤ cell g h c))

def exchanges (g : Grid) : Nat := ((pairs g).filter fun (h, c) => cell g (h + 1) c == cell g h (c + 1)).length

def roleHeavier (g : Grid) : Nat := ((pairs g).filter fun (h, c) => decide (cell g h (c + 1) < cell g (h + 1) c)).length

def plain (gs : List Grid) : List Grid := gs.filter (!·.drug)

def drugs (gs : List Grid) : List Grid := gs.filter (·.drug)

def pooledPairs (gs : List Grid) : Nat := (gs.map fun g => (pairs g).length).sum

def pooledExchanges (gs : List Grid) : Nat := (gs.map exchanges).sum

def exact (g : Grid) : Bool := exchanges g == (pairs g).length

def e1 (gs : List Grid) : Bool := gs.all axes

def e2 (gs : List Grid) : Bool := decide (2 * pooledPairs (plain gs) ≤ 3 * pooledExchanges (plain gs))

def e3 (gs : List Grid) : Bool := decide ((plain gs).length ≤ 2 * ((plain gs).filter exact).length)

def e4 (gs : List Grid) : Bool := decide (pooledPairs (drugs gs) < 2 * ((drugs gs).map roleHeavier).sum)

def cE1 : Claim where
  id := "Law.e1-exchange-axes"
  text := "Registered E1 (a check): all thirteen unseen grids step down along both axes, harm and culpability."
  statement := ∀ [Recorded], e1 gridsObs = true ∧ gridsObs.length = 13

instance : Witness cE1 := .of fun {h} => by rw [h.grids]; decide +kernel

def cE2 : Claim where
  id := "Law.e2-exchange-law"
  text := "Registered E2, the risky one: on the eleven unseen non-drug grids, one step down in harm lowers the starting \
    point exactly as one step down in culpability does in at least two thirds of the pooled pairs (41 of 54)."
  statement := ∀ [Recorded], e2 gridsObs = true ∧ pooledExchanges (plain gridsObs) = 41 ∧ pooledPairs (plain gridsObs) = 54

instance : Witness cE2 := .of fun {h} => by rw [h.grids]; decide +kernel

def cE3 : Claim where
  id := "Law.e3-exchange-exact"
  text := "Registered E3: at least half of the unseen non-drug grids obey the exchange law in every pair (7 of 11)."
  statement := ∀ [Recorded], e3 gridsObs = true ∧ ((plain gridsObs).filter exact).length = 7

instance : Witness cE3 := .of fun {h} => by rw [h.grids]; decide +kernel

def cE4 : Claim where
  id := "Law.e4-role-heavier"
  text := "Registered E4: in the two unseen drug grids one step down in role lowers the starting point more than one \
    step down in quantity in more than half of the pairs (7 of 12)."
  statement := ∀ [Recorded], e4 gridsObs = true ∧ ((drugs gridsObs).map roleHeavier).sum = 7

instance : Witness cE4 := .of fun {h} => by rw [h.grids]; decide +kernel

/-- Diagnostic after the verdicts (not registered): where the exchange law fails on the non-drug grids, culpability
weighs more (`culpHeavier`) in 11 of the 13 departures. -/
def culpHeavier (g : Grid) : Nat := roleHeavier g

def claims : List Claim := [cE1, cE2, cE3, cE4]

end TTLib.Books.Law.UkExchangeJudge
