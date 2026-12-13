/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.Drive
import TTLib.Books.ComplexSystems.BreakJudge

/-!
# Complex Systems: the common drive and the coupling, judged (ISS-176)

Registered before any code (ISSUES.md, ISS-176, commit ec605a2e); the record `Drive` is written by kuramoto_drive.py
(TTLib's `forced-kuramoto`). A cell's verdict by its median over ten seeds, the mean of the 5th and 6th sorted.
K_half(F), the least coupling whose median order is at least 0.5. D0: without the drive, disorder at K = 1 and order at
K = 3. D1: the drive F = 0.5 halves K_half at least. D2: the drive F = 1 alone orders the room. D3: K_half does not
rise with the drive.
-/

namespace TTLib.Books.ComplexSystems.DriveJudge

open TTLib Drive BreakJudge

opaque cellsObs : List Cell

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  cells : cellsObs = Drive.cells

/-- Twice the median of ten, in thousandths. -/
def twiceMedian10 (l : List Nat) : Nat :=
  let s := isort l
  s.getD 4 0 + s.getD 5 0

def at? (cs : List Cell) (f k : Nat) : Option Cell := cs.find? (fun c => c.drive == f && c.coupling == k)

/-- The least coupling whose median order is at least 0.5 under drive `f`. -/
def kHalf (cs : List Cell) (f : Nat) : Option Nat :=
  ((cs.filter (·.drive == f)).find? (fun c => decide (1000 ≤ twiceMedian10 c.orders))).map (·.coupling)

def ordered (cs : List Cell) (f k : Nat) : Bool := (at? cs f k).any (fun c => decide (1000 ≤ twiceMedian10 c.orders))
def below (cs : List Cell) (f k : Nat) (bar : Nat) : Bool := (at? cs f k).any (fun c => decide (twiceMedian10 c.orders < 2 * bar))

def halves : Option Nat → Option Nat → Bool
  | some a, some b => decide (2 * b ≤ a)
  | some _, none => false
  | none, _ => false

def noRise : List (Option Nat) → Bool
  | some a :: some b :: rest => decide (b ≤ a) && noRise (some b :: rest)
  | [_] => true
  | [] => true
  | _ => false

def cD0 : Claim where
  id := "ComplexSystems.d0-kuramoto"
  text := "Registered D0, a check: without the drive the 400 rhythms stay apart at coupling 1 (median order under 0.3) \
    and agree at coupling 3 (at least 0.5), either side of Kuramoto's critical coupling 1.60."
  statement := ∀ [Recorded], (below cellsObs 0 1000 300 && ordered cellsObs 0 3000) = true

set_option maxRecDepth 8000 in
instance : Witness cD0 := .of fun {h} => by rw [h.cells]; decide

def cD1 : Claim where
  id := "ComplexSystems.d1-drive-halves-coupling"
  text := "Registered D1, the ballroom's claim: a common drive of 0.5 at least halves the coupling a room needs to \
    agree. It does, barely: 1.8 without the drive, 0.8 with it (the bar 0.9)."
  statement := ∀ [Recorded], halves (kHalf cellsObs 0) (kHalf cellsObs 500) = true
  denial := ∀ [Recorded], ¬ halves (kHalf cellsObs 0) (kHalf cellsObs 500) = true

set_option maxRecDepth 8000 in
instance : Witness cD1 := .of fun {h} => by rw [h.cells]; decide

def cD2 : Claim where
  id := "ComplexSystems.d2-drive-alone"
  text := "Registered D2: a drive of 1 alone, with no coupling at all, brings the room to an order of at least 0.5. It \
    does: 0.556."
  statement := ∀ [Recorded], ordered cellsObs 1000 0 = true
  denial := ∀ [Recorded], ¬ ordered cellsObs 1000 0 = true

set_option maxRecDepth 8000 in
instance : Witness cD2 := .of fun {h} => by rw [h.cells]; decide

def cD3 : Claim where
  id := "ComplexSystems.d3-drive-monotone"
  text := "Registered D3: the coupling a room needs to agree does not rise as the drive grows (0, 0.25, 0.5, 1). It \
    falls: 1.8, 1.4, 0.8, 0."
  statement := ∀ [Recorded], noRise ([0, 250, 500, 1000].map (kHalf cellsObs)) = true
  denial := ∀ [Recorded], ¬ noRise ([0, 250, 500, 1000].map (kHalf cellsObs)) = true

set_option maxRecDepth 8000 in
instance : Witness cD3 := .of fun {h} => by rw [h.cells]; decide

def claims : List Claim := [cD0, cD1, cD2, cD3]

end TTLib.Books.ComplexSystems.DriveJudge
