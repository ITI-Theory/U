/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Law.UkGuidelines

/-!
# Law: the Sentencing Council's grids against rank-ordering, judged (ISS-176)

Registered in commit ada4c240 (the grids seen before the verdicts: a check, not a blind prediction); the record
`UkGuidelines` is written by books/T-Theory/law/uk_guidelines.py. Rows run from the most harmful down, columns from the
highest culpability down, so seriousness falls along both: rank-ordering asks that severity never rise along either.
The grids order seriousness in two dimensions, a partial order, so they do not plug into `Proportionality.Scale`,
whose seriousness is one number (ISS-141).
-/

namespace TTLib.Books.Law.UkGuidelinesJudge

open TTLib UkGuidelines

opaque gridsObs : List Grid

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  grids : gridsObs = UkGuidelines.grids

/-- Along a list from more to less serious, severity never rises (`strict`: always falls). -/
def descends (strict : Bool) : List Nat → Bool
  | a :: b :: rest => (if strict then decide (b < a) else decide (b ≤ a)) && descends strict (b :: rest)
  | _ => true

/-- A grid's columns, read down. -/
def columns (rows : List (List Nat)) : List (List Nat) :=
  (List.range ((rows.headD []).length)).map fun k => rows.map fun r => r.getD k 0

def ordered (strict : Bool) (g : Grid) : Bool :=
  g.rows.all (descends strict) && (columns g.rows).all (descends strict)

def cU1 : Claim where
  id := "Law.u1-uk-rank-ordering"
  text := "Registered U1: in six of the Sentencing Council's offence grids no starting point rises as harm or \
    culpability falls one step (rank-ordering read with <=)."
  statement := ∀ [Recorded], (gridsObs.all (ordered false)) = true ∧ gridsObs.length = 6

instance : Witness cU1 := .of fun {h} => by rw [h.grids]; decide

def cU2 : Claim where
  id := "Law.u2-uk-strict"
  text := "Registered U2: in all six grids every step down in harm or culpability lowers the starting point \
    (rank-ordering read strictly)."
  statement := ∀ [Recorded], (gridsObs.all (ordered true)) = true ∧ gridsObs.length = 6

instance : Witness cU2 := .of fun {h} => by rw [h.grids]; decide

end TTLib.Books.Law.UkGuidelinesJudge
