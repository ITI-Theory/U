/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.Restore
import TTLib.Books.ComplexSystems.BreakJudge

/-!
# Complex Systems: restoring order, judged (ISS-176)

Registered after the bad-apples verdict and because of it, before it was run (ISSUES.md, ISS-176, commit d1810437);
the record `Restore` is written by flock_restore.py. c_r(d), the least committed share whose cell's median order is at
least 0.5, by `BreakJudge`'s median. R0: at d = 0, c = 0 the flock stays disordered. R1: c_r(0) exists and is at most
10%. R2: c_r(10) exists and exceeds c_r(0).
-/

namespace TTLib.Books.ComplexSystems.RestoreJudge

open TTLib Break BreakJudge

opaque cleanObs : List Cell
opaque disruptedObs : List Cell

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  clean : cleanObs = Restore.clean
  disrupted : disruptedObs = Restore.disrupted

/-- The least committed share that restores order, if any. -/
def restoring (cs : List Cell) : Option Nat := (cs.find? (fun c => !broken c)).map (·.share)

/-- Both shares exist and the second is larger. -/
def raises : Option Nat → Option Nat → Bool
  | some a, some b => decide (a < b)
  | _, _ => false

def cR0 : Claim where
  id := "ComplexSystems.r0-disorder-stays"
  text := "Registered R0, a check: with no committed members and no disruptors the disordered flock stays disordered \
    (median 0.436)."
  statement := ∀ [Recorded], (cleanObs.head?.map broken) = some true

set_option maxRecDepth 8000 in
instance : Witness cR0 := .of fun {h} => by rw [h.clean]; decide

def cR1 : Claim where
  id := "ComplexSystems.r1-committed-few-restore"
  text := "Registered R1: a committed minority of at most 10% restores order to the fragmented flock. It does: 4% \
    (median order 0.740); 2% does not."
  statement := ∀ [Recorded], (restoring cleanObs).all (· ≤ 10) = true ∧ (restoring cleanObs).isSome = true

set_option maxRecDepth 8000 in
instance : Witness cR1 := .of fun {h} => by rw [h.clean]; decide

def cR2 : Claim where
  id := "ComplexSystems.r2-bad-apples-raise-price"
  text := "Registered R2: with 10% disruptors, restoring needs more committed members than without. It does not: 4% \
    in both (median 0.640 against 0.740); the disruptors lower the order reached, not the share that restores it."
  statement := ∀ [Recorded], raises (restoring cleanObs) (restoring disruptedObs) = true
  denial := ∀ [Recorded], ¬ raises (restoring cleanObs) (restoring disruptedObs) = true

set_option maxRecDepth 8000 in
instance : Refutation cR2 := .ofDenial fun {h} => by
  rw [h.clean, h.disrupted]
  decide

def claims : List Claim := [cR0, cR1, cR2]

end TTLib.Books.ComplexSystems.RestoreJudge
