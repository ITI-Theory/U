/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.MemoryRunF
import TTLib.Books.Neuroscience.MemoryRunG
import TTLib.Books.Neuroscience.IdealRun

/-!
# The working model, step 3h: the ideal and the finer parcels, judged (ISS-180)

Registered after step 3g and because of it (ISSUES.md, ISS-180, commit 12e847f7). (I) The ideal: a discrete Hopfield
network on the same 64 parcels, patterns and cues (`IdealRun`, hopfield_ideal.py). (F) Step 3g on 16 x 16 parcels of
2 x 2 patches (`MemoryRunF`, sheet_memory.py mode f); kappa by 3d's margin rule came out 16.
-/

namespace TTLib.Books.Neuroscience.MemoryFJudge

open TTLib WorkingModel

opaque idealObs : Nat
opaque sheetRecallObs : Nat

/-- The records, as the scripts wrote them. -/
class Recorded : Prop where
  memory : memoryObs = MemoryRunF.memory
  sheet : sheetObs = MemoryRunF.sheet
  ideal : idealObs = IdealRun.recallSix
  sheetRecall : sheetRecallObs = MemoryRunG.memory.recallLow

def dist (a b : Nat) : Nat := if a ≥ b then a - b else b - a

def cI1 : Claim where
  id := "WorkingModel.i1-ideal-reaches-bar"
  text := "Registered I1: the ideal Hopfield network on the same 64 parcels, patterns and cues recalls at least 90 of \
    100. It recalls 72: at this load (6 patterns on 64 units) and this cue noise, W6's bar lies above Hopfield's own \
    reach."
  statement := ∀ [Recorded], 90 ≤ idealObs
  denial := ∀ [Recorded], ¬ 90 ≤ idealObs

instance : Refutation cI1 := .ofDenial fun {h} => by rw [h.ideal]; decide

def cI2 : Claim where
  id := "WorkingModel.i2-sheet-matches-ideal"
  text := "Registered I2: step 3g's sheet (74) lies within 10 of the ideal network's count (72). It does: the field \
    with its rhythms, delays and noise recalls as well as the ideal associative memory on the same parcels."
  statement := ∀ [Recorded], dist sheetRecallObs idealObs ≤ 10

instance : Witness cI2 := .of fun {h} => by rw [h.ideal, h.sheetRecall]; decide

def cF6 : Claim where
  id := "WorkingModel.f6-recall-fine"
  text := "Registered F6 (W6 on 16 x 16 parcels): recall at least 90 of 100. It is 100 of 100."
  statement := ∀ [Recorded], w6 memoryObs = true

instance : Witness cF6 := .of fun {h} => by rw [h.memory]; decide

def cF7 : Claim where
  id := "WorkingModel.f7-heat-fine"
  text := "Registered F7 (W7 on 16 x 16 parcels): heat lowers recall with nine patterns. It does not: 97 cold, 97 hot. \
    Far from capacity the valleys are deep enough that the limbic heat costs nothing."
  statement := ∀ [Recorded], w7 memoryObs = true
  denial := ∀ [Recorded], ¬ w7 memoryObs = true

instance : Refutation cF7 := .ofDenial fun {h} => by rw [h.memory]; decide

def cCoexistFine : Claim where
  id := "WorkingModel.rhythm-with-fine-memory"
  text := "Rhythm and memory at once on 16 x 16 parcels: the alpha peak (9.0 Hz), its line's memory (159 ms), the \
    background slope (1.304) and the amplitude's DFA exponent (0.513) lie within the thirty subjects' ranges."
  statement := ∀ [Recorded], (w1 sheetObs && w2 sheetObs && w3 sheetObs && w5 sheetObs) = true

set_option maxRecDepth 8000 in
instance : Witness cCoexistFine := .of fun {h} => by rw [h.sheet]; decide

def cOpenFine : Claim where
  id := "WorkingModel.eyes-open-with-fine-memory"
  text := "W4' on 16 x 16 parcels with six memories stored: the data's eyes-open setting leaves at most half the alpha \
    power. It leaves 7.9%: with memories that are fine-grained and lightly loaded, opening the eyes desynchronises \
    the rhythm again, as Berger saw."
  statement := ∀ [Recorded], w4 sheetObs = true

instance : Witness cOpenFine := .of fun {h} => by rw [h.sheet]; decide

def claims : List Claim := [cI1, cI2, cF6, cF7, cCoexistFine, cOpenFine]

end TTLib.Books.Neuroscience.MemoryFJudge
