/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Law.Minnesota

/-!
# Law: Minnesota's Standard Grid against von Hirsch's limits, judged (ISS-176)

Registered in commit c237b947 before the grid was downloaded (the grid seen before the verdicts: a check); the record
`Minnesota` is written by books/T-Theory/law/minnesota.py.
-/

namespace TTLib.Books.Law.MinnesotaJudge

open TTLib Minnesota

opaque gridObs : List Level

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  grid : gridObs = Minnesota.grid

def cellAt (g : List Level) (lv c : Nat) : Nat := ((g.find? (·.level == lv)).map (·.months.getD c 0)).getD 0

def levels (a b : Nat) : List Nat := (List.range (b + 1 - a)).map (· + a)

def rankOrdered (g : List Level) : Bool :=
  (levels 1 11).all fun lv => (List.range 7).all fun c =>
    (c == 6 || decide (cellAt g lv c ≤ cellAt g lv (c + 1))) && (lv == 11 || decide (cellAt g lv c ≤ cellAt g (lv + 1) c))

def cM1 : Claim where
  id := "Law.m1-minnesota-rank"
  text := "Registered M1: in Minnesota's grid no presumptive duration falls as the severity level or the criminal history \
    score rises."
  statement := ∀ [Recorded], rankOrdered gridObs = true

instance : Witness cM1 := .of fun {h} => by rw [h.grid]; decide

def cM3 : Claim where
  id := "Law.m3-minnesota-record-limited"
  text := "Registered M3: at every severity level the worst record's duration is at most twice the first offender's."
  statement := ∀ [Recorded], (levels 1 11).all (fun lv => decide (cellAt gridObs lv 6 ≤ 2 * cellAt gridObs lv 0)) = true
  denial := ∀ [Recorded], ¬ (levels 1 11).all (fun lv => decide (cellAt gridObs lv 6 ≤ 2 * cellAt gridObs lv 0)) = true

instance : Refutation cM3 := .ofDenial fun {h} => by rw [h.grid]; decide

def cM4 : Claim where
  id := "Law.m4-minnesota-record-below-seriousness"
  text := "Registered M4: at levels 1 to 7 the worst record is never worth more than four severity levels."
  statement := ∀ [Recorded], (levels 1 7).all (fun lv => decide (cellAt gridObs lv 6 ≤ cellAt gridObs (lv + 4) 0)) = true
  denial := ∀ [Recorded], ¬ (levels 1 7).all (fun lv => decide (cellAt gridObs lv 6 ≤ cellAt gridObs (lv + 4) 0)) = true

instance : Refutation cM4 := .ofDenial fun {h} => by rw [h.grid]; decide

end TTLib.Books.Law.MinnesotaJudge
