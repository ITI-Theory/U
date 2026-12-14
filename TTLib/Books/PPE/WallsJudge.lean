/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.PPE.Walls

/-!
# PPE: walls before the index, judged (ISS-176, W1-W3)

Registered in commit f84b5803 before the walls data were downloaded; the record `Walls` is written by
books/T-Theory/ppe/walls.py, blind. Fallers: the index fell 150 or more (x1000) from 2004 to 2024; risers: rose 150
or more. A series crosses in the first year after 2004 at least 100 below (fallers) or above (risers) its 2004 value.
`first a b`: a crosses strictly before b (or a crosses and b never does).
-/

namespace TTLib.Books.PPE.WallsJudge

open TTLib Walls

opaque countriesObs : List Row

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  countries : countriesObs = Walls.countries

def crosses (fall : Bool) (b v : Nat) : Bool := if fall then decide (v + 100 ≤ b) else decide (b + 100 ≤ v)

/-- The first year index (1 = 2005) at which a series crosses. -/
def crossAt (fall : Bool) (b : Nat) : List (Option Nat) → Nat → Option Nat
  | [], _ => none
  | some v :: t, i => if crosses fall b v then some i else crossAt fall b t (i + 1)
  | none :: t, i => crossAt fall b t (i + 1)

def series (s : List (Option Nat)) (fall : Bool) : Option Nat :=
  match s with
  | some b :: t => crossAt fall b t 1
  | _ => none

def first : Option Nat → Option Nat → Bool
  | some x, some y => decide (x < y)
  | some _, none => true
  | _, _ => false

def faller (r : Row) : Bool := decide (r.2.1.getLast! + 150 ≤ r.2.1.head!)
def riser (r : Row) : Bool := decide (r.2.1.head! + 150 ≤ r.2.1.getLast!)
def hasBase (s : List (Option Nat)) : Bool := match s with | some _ :: _ => true | _ => false

def index (r : Row) (fall : Bool) : Option Nat := series (r.2.1.map some) fall

/-- (walls first, all with walls data) among fallers, judicial (`leg = false`) or legislative. -/
def fallTally (d : List Row) (leg : Bool) : Nat × Nat :=
  let g := d.filter fun r => faller r && hasBase (if leg then r.2.2.2 else r.2.2.1)
  ((g.filter fun r => first (series (if leg then r.2.2.2 else r.2.2.1) true) (index r true)).length, g.length)

def riseTally (d : List Row) : Nat × Nat :=
  let g := d.filter fun r => riser r && hasBase r.2.2.1
  ((g.filter fun r => first (index r false) (series r.2.2.1 false)).length, g.length)

def w1 (d : List Row) : Bool := let (k, n) := fallTally d false; decide (n < 2 * k)
def w2 (d : List Row) : Bool := let (k, n) := fallTally d true; decide (n < 2 * k)
def w3 (d : List Row) : Bool := let (k, n) := riseTally d; decide (n < 2 * k)

def cW1 : Claim where
  id := "PPE.w1-judicial-first"
  text := "Registered W1: among countries whose electoral democracy index fell 0.15 or more from 2004 to 2024, \
    judicial constraints on the executive fell by 0.1 strictly before the index did in more than half."
  statement := ∀ [Recorded], w1 countriesObs = true
  denial := ∀ [Recorded], ¬ w1 countriesObs = true

instance : Refutation cW1 := .ofDenial fun {h} => by rw [h.countries]; decide +kernel

def cW2 : Claim where
  id := "PPE.w2-legislative-first"
  text := "Registered W2: the same for legislative constraints on the executive."
  statement := ∀ [Recorded], w2 countriesObs = true
  denial := ∀ [Recorded], ¬ w2 countriesObs = true

instance : Refutation cW2 := .ofDenial fun {h} => by rw [h.countries]; decide +kernel

def cW3 : Claim where
  id := "PPE.w3-index-first-on-the-rise"
  text := "Registered W3: among countries whose index rose 0.15 or more, the index rose by 0.1 strictly before \
    judicial constraints did in more than half."
  statement := ∀ [Recorded], w3 countriesObs = true

instance : Witness cW3 := .of fun {h} => by rw [h.countries]; decide +kernel

def claims : List Claim := [cW1, cW2, cW3]

end TTLib.Books.PPE.WallsJudge
