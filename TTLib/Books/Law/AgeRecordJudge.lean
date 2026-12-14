/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.Law.AgeRecord

/-!
# Law: age against record, judged (ISS-176, A1-A3)

Registered in commit 50bb1a7d before age was crossed with record; the record `AgeRecord` is written by
books/T-Theory/law/age_record.py, blind (group sizes printed: the youngest band's heaviest-record group is 17 people,
under 50, reported and kept as registered).
-/

namespace TTLib.Books.Law.AgeRecordJudge

open TTLib AgeRecord

abbrev Band := String × (Nat × Nat) × (Nat × Nat) × (Nat × Nat)

opaque bandsObs : List Band

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  bands : bandsObs = AgeRecord.bands

def rate (c : Nat × Nat) : ℚ := (c.2 : ℚ) / c.1

def young (bs : List Band) : Band := bs.headD ("", (1, 0), (1, 0), (1, 0))
def old (bs : List Band) : Band := bs.getLastD ("", (1, 0), (1, 0), (1, 0))

def all (b : Band) : Nat × Nat := b.2.1
def light (b : Band) : Nat × Nat := b.2.2.1
def heavy (b : Band) : Nat × Nat := b.2.2.2

def a1 (bs : List Band) : Bool := decide (rate (all (old bs)) < rate (all (young bs)))

def a2 (bs : List Band) : Bool :=
  decide (rate (heavy (old bs)) * rate (light (young bs)) < rate (heavy (young bs)) * rate (light (old bs)))

def a3 (bs : List Band) : Bool := decide (rate (heavy (old bs)) < rate (light (young bs)))

def cA1 : Claim where
  id := "Law.a1-age-falls"
  text := "Registered A1 (a check): among Georgia parolees the three-year re-arrest rate falls from the youngest age band \
    at release (18-22, 72 per cent) to the oldest (48 or older, 42)."
  statement := ∀ [Recorded], a1 bandsObs = true

instance : Witness cA1 := .of fun {h} => by rw [h.bands]; decide +kernel

def cA2 : Claim where
  id := "Law.a2-record-matters-less-with-age"
  text := "Registered A2: prior record matters less with age: the heaviest-to-lightest record ratio of re-arrest is \
    smaller in the oldest band than in the youngest. Refuted: it rises, from 1.5 to 3.2."
  statement := ∀ [Recorded], a2 bandsObs = true
  denial := ∀ [Recorded], ¬ a2 bandsObs = true

instance : Refutation cA2 := .ofDenial fun {h} => by rw [h.bands]; decide +kernel

def cA3 : Claim where
  id := "Law.a3-age-outweighs-record"
  text := "Registered A3: age can outweigh record: the oldest band's heaviest-record re-arrest rate (57 per cent) is \
    below the youngest band's lightest-record rate (61)."
  statement := ∀ [Recorded], a3 bandsObs = true

instance : Witness cA3 := .of fun {h} => by rw [h.bands]; decide +kernel

def claims : List Claim := [cA1, cA2, cA3]

end TTLib.Books.Law.AgeRecordJudge
