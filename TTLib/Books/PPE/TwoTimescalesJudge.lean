/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.PPE.TwoTimescales

/-!
# PPE: trust on two timescales, judged (ISS-176, D1-D3)

Registered in commit 66d45fa8 before the trust data were downloaded; the record `TwoTimescales` is written by
books/T-Theory/ppe/two_timescales.py, blind. A series is 2007, 2010, 2013, 2019; its low is the lower of 2010 and
2013; its regained share is (2019 - low) / (2007 - low), when it fell.
-/

namespace TTLib.Books.PPE.TwoTimescalesJudge

open TTLib TwoTimescales

abbrev Series := List (Nat × Bool)
abbrev Row := String × Series × Series

opaque countriesObs : List Row

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  countries : countriesObs = TwoTimescales.countries

def complete (s : Series) : Bool := s.length == 4 && s.all (·.2)
def v (s : Series) (i : Nat) : ℚ := ((s.getD i (0, false)).1 : ℚ)
def low (s : Series) : ℚ := min (v s 1) (v s 2)
def fell (s : Series) : Bool := complete s && decide (low s < v s 0)
def fall (s : Series) : ℚ := v s 0 - low s
def share (s : Series) : ℚ := (v s 3 - low s) / fall s

def withCitizens (d : List Row) : List Row := d.filter fun r => complete r.2.1
def bothFell (d : List Row) : List Row := d.filter fun r => fell r.2.1 && fell r.2.2

/-- Citizens' trust fell by at least 10 points (100 tenths) in most countries present. -/
def d1 (d : List Row) : Bool :=
  let c := withCitizens d
  decide (c.length < 2 * (c.filter fun r => decide (100 ≤ fall r.2.1)).length)

/-- In most countries where both fell, the experts regained a larger share than the citizens. -/
def d2 (d : List Row) : Bool :=
  let b := bothFell d
  decide (b.length < 2 * (b.filter fun r => decide (share r.2.1 < share r.2.2)).length)

/-- On average over those countries, citizens regained less than half of their fall. -/
def d3 (d : List Row) : Bool :=
  let b := bothFell d
  decide (2 * (b.map fun r => share r.2.1).sum < (b.length : ℚ))

def cD1 : Claim where
  id := "PPE.d1-citizens-fell"
  text := "Registered D1 (a check): in most of the European crisis countries with the series (4 of 5), citizens' \
    confidence in national government fell by at least 10 points from 2007 to its 2010-13 low."
  statement := ∀ [Recorded], d1 countriesObs = true

instance : Witness cD1 := .of fun {h} => by rw [h.countries]; decide +kernel

def cD2 : Claim where
  id := "PPE.d2-experts-recover-faster"
  text := "Registered D2: where both fell (Greece, Ireland, Spain), the experts' rating of government effectiveness \
    regained a larger share of its fall by 2019 than citizens' trust did, in most (2 of 3; Ireland the exception)."
  statement := ∀ [Recorded], d2 countriesObs = true

instance : Witness cD2 := .of fun {h} => by rw [h.countries]; decide +kernel

def cD3 : Claim where
  id := "PPE.d3-citizens-under-half"
  text := "Registered D3: on average over those countries, citizens' trust regained less than half of its fall by 2019 \
    (about 44 per cent)."
  statement := ∀ [Recorded], d3 countriesObs = true

instance : Witness cD3 := .of fun {h} => by rw [h.countries]; decide +kernel

def claims : List Claim := [cD1, cD2, cD3]

end TTLib.Books.PPE.TwoTimescalesJudge
