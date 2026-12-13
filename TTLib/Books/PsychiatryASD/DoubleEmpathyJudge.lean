/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.PsychiatryASD.DoubleEmpathy
import TTLib.Books.ComplexSystems.BreakJudge

/-!
# Psychiatry and ASD: double empathy on data, judged (ISS-176)

Registered before the values were read (ISSUES.md, ISS-176, commit 9b7a18b8); the record `DoubleEmpathy` is written by
books/T-Theory/psychiatry-asd/double_empathy.py from Schnitzler, Perla and Korn's dyad-level synchrony. Medians compared
as twice the median (exact for odd and even counts). DE0: real synchrony in two thirds of the dyads. DE1 (double
empathy): the mixed dyads' median below both matched groups'. DE2 (the deficit account): the autistic pairs' median
the lowest.
-/

namespace TTLib.Books.PsychiatryASD.DoubleEmpathyJudge

open TTLib DoubleEmpathy ComplexSystems.BreakJudge

opaque dyadsObs : List Dyad

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  dyads : dyadsObs = DoubleEmpathy.dyads

/-- Twice the median of a list. -/
def twiceMedian (l : List Nat) : Nat :=
  let s := isort l
  let n := s.length
  if n % 2 == 1 then 2 * s.getD (n / 2) 0 else s.getD (n / 2 - 1) 0 + s.getD (n / 2) 0

def med2 (ds : List Dyad) (k : String) : Nat := twiceMedian ((ds.filter (·.kind == k)).map (·.observed))

theorem thirtyTwo : DoubleEmpathy.dyads.length = 32 := rfl

def cDE0 : Claim where
  id := "PsychiatryASD.de0-real-synchrony"
  text := "Registered DE0, a check: in at least two thirds of the 32 dyads the observed synchrony exceeds its \
    shuffled-pair null. In all 32."
  statement := ∀ [Recorded], 2 * dyadsObs.length ≤ 3 * (dyadsObs.filter (fun d => decide (d.shuffled < d.observed))).length

set_option maxRecDepth 8000 in
instance : Witness cDE0 := .of fun {h} => by rw [h.dyads]; decide

def cDE1 : Claim where
  id := "PsychiatryASD.de1-double-empathy"
  text := "Registered DE1, double empathy: the mixed dyads synchronise less than both matched kinds. They do not: \
    their median (0.107) is below the autistic pairs' (0.110) but above the non-autistic pairs' (0.093)."
  statement := ∀ [Recorded], med2 dyadsObs "ASD-NT" < med2 dyadsObs "ASD-ASD" ∧ med2 dyadsObs "ASD-NT" < med2 dyadsObs "NT-NT"
  denial := ∀ [Recorded], ¬ (med2 dyadsObs "ASD-NT" < med2 dyadsObs "ASD-ASD" ∧ med2 dyadsObs "ASD-NT" < med2 dyadsObs "NT-NT")

set_option maxRecDepth 8000 in
instance : Refutation cDE1 := .ofDenial fun {h} => by rw [h.dyads]; decide

def cDE2 : Claim where
  id := "PsychiatryASD.de2-deficit"
  text := "Registered DE2, the deficit account: autistic pairs synchronise least. They synchronise most: their median \
    0.110, the non-autistic pairs' 0.093."
  statement := ∀ [Recorded], med2 dyadsObs "ASD-ASD" < med2 dyadsObs "ASD-NT" ∧ med2 dyadsObs "ASD-ASD" < med2 dyadsObs "NT-NT"
  denial := ∀ [Recorded], ¬ (med2 dyadsObs "ASD-ASD" < med2 dyadsObs "ASD-NT" ∧ med2 dyadsObs "ASD-ASD" < med2 dyadsObs "NT-NT")

set_option maxRecDepth 8000 in
instance : Refutation cDE2 := .ofDenial fun {h} => by rw [h.dyads]; decide

def cOrder : Claim where
  id := "PsychiatryASD.synchrony-order"
  text := "What the data show instead (not registered as such): autistic pairs above mixed pairs above non-autistic \
    pairs, by median; differences small against the spread, as the authors report."
  statement := ∀ [Recorded], med2 dyadsObs "NT-NT" < med2 dyadsObs "ASD-NT" ∧ med2 dyadsObs "ASD-NT" < med2 dyadsObs "ASD-ASD"

set_option maxRecDepth 8000 in
instance : Witness cOrder := .of fun {h} => by rw [h.dyads]; decide

def claims : List Claim := [cDE0, cDE1, cDE2, cOrder]

end TTLib.Books.PsychiatryASD.DoubleEmpathyJudge
