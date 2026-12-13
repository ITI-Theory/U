/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.EIRun

/-!
# The working model, step 3f: the excitation-inhibition dial, judged (ISS-180)

Registered after step 3d and because of it (ISSUES.md, ISS-180, commit c2e74e7e); the record `EIRun` is written by
books/T-Theory/neuroscience/sheet_memory.py, mode e: the cortical inhibition G_ei scaled by 1, 0.75, 0.5, 0.25.

V1 (inhibition narrows the valleys): recall never falls as inhibition weakens, and reaches at least 90 at 0.25. V2 (a
window): some level has recall at least 90 and W1, W2, W3, W5 all holding.
-/

namespace TTLib.Books.Neuroscience.EIJudge

open TTLib WorkingModel EIRun

opaque levelsObs : List Level

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  levels : levelsObs = EIRun.levels

theorem order : EIRun.levels.map (·.factor) = [1000, 750, 500, 250] := rfl

def nondecreasing : List Nat → Bool
  | a :: b :: rest => decide (a ≤ b) && nondecreasing (b :: rest)
  | _ => true

def rhythms (l : Level) : Bool := w1 l.sheet && w2 l.sheet && w3 l.sheet && w5 l.sheet

def cV1 : Claim where
  id := "WorkingModel.ei-v1-inhibition-narrows"
  text := "Registered V1: weaker cortical inhibition widens the memories' valleys: recall never falls as inhibition is \
    turned down, and reaches at least 90 of 100 at a quarter of it. It never falls (22, 22, 22, 28) but never comes near \
    90: inhibition is not what keeps the valleys narrow."
  statement := ∀ [Recorded], nondecreasing (levelsObs.map (·.recall)) = true ∧
    90 ≤ ((levelsObs.find? (·.factor == 250)).map (·.recall)).getD 0
  denial := ∀ [Recorded], ¬ (nondecreasing (levelsObs.map (·.recall)) = true ∧
    90 ≤ ((levelsObs.find? (·.factor == 250)).map (·.recall)).getD 0)

instance : Refutation cV1 := .ofDenial fun {h} => by rw [h.levels]; decide

def cV2 : Claim where
  id := "WorkingModel.ei-v2-window"
  text := "Registered V2: at some level of inhibition the sheet both recalls (at least 90 of 100) and keeps its rhythms \
    (W1, W2, W3, W5). No level recalls."
  statement := ∀ [Recorded], levelsObs.any (fun l => decide (90 ≤ l.recall) && rhythms l) = true
  denial := ∀ [Recorded], ¬ levelsObs.any (fun l => decide (90 ≤ l.recall) && rhythms l) = true

set_option maxRecDepth 8000 in
instance : Refutation cV2 := .ofDenial fun {h} => by rw [h.levels]; decide

def cRhythmsSurvive : Claim where
  id := "WorkingModel.ei-rhythms-survive"
  text := "What holds: at every level of inhibition, down to a quarter, the sheet with six memories keeps its rhythms \
    within the subjects' ranges (W1, W2, W3, W5); the background steepens as inhibition falls (0.49 to 1.37)."
  statement := ∀ [Recorded], levelsObs.all rhythms = true

set_option maxRecDepth 8000 in
instance : Witness cRhythmsSurvive := .of fun {h} => by rw [h.levels]; decide

def claims : List Claim := [cV1, cV2, cRhythmsSurvive]

end TTLib.Books.Neuroscience.EIJudge
