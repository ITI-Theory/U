/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.MemoryRunG

/-!
# The working model, step 3g: the memory wired to the local firing, judged (ISS-180)

Registered after step 3f and because of it (ISSUES.md, ISS-180, commit e4dab838); the record `MemoryRunG` is written
by books/T-Theory/neuroscience/sheet_memory.py, mode g. As step 3d, but the memory term reads the parcels' mean of the
local firing S(u) instead of the wave field phi_e. kappa, by 3d's margin rule on the grid 2 ... 64, came out 16.
-/

namespace TTLib.Books.Neuroscience.MemoryGJudge

open TTLib WorkingModel

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  memory : memoryObs = MemoryRunG.memory
  sheet : sheetObs = MemoryRunG.sheet

theorem kappa_16 : MemoryRunG.kappa = 16000 := rfl

def cG6 : Claim where
  id := "WorkingModel.g6-recall-local"
  text := "W6 with the memory wired to the local firing: recall at least 90 of 100. It is 74, up from 22 through the \
    wave field: the wiring was most of the trouble, but the bar is not reached."
  statement := ∀ [Recorded], w6 memoryObs = true
  denial := ∀ [Recorded], ¬ w6 memoryObs = true

instance : Refutation cG6 := .ofDenial fun {h} => by rw [h.memory]; decide

def cG7 : Claim where
  id := "WorkingModel.g7-heat-local"
  text := "W7 with the memory wired to the local firing: heat lowers recall with nine patterns. It does, 14 of 100 \
    cold, 4 hot: the first time the working model shows the heat's cost on retrieval."
  statement := ∀ [Recorded], w7 memoryObs = true

instance : Witness cG7 := .of fun {h} => by rw [h.memory]; decide

def cCoexistLocal : Claim where
  id := "WorkingModel.rhythm-with-local-memory"
  text := "Rhythm and memory at once, the memory wired to the local firing: with six memories stored the alpha peak \
    (10.5 Hz), its line's memory (159 ms), the background slope (1.028) and the amplitude's DFA exponent (0.569) lie \
    within the thirty subjects' ranges (W1, W2, W3, W5)."
  statement := ∀ [Recorded], (w1 sheetObs && w2 sheetObs && w3 sheetObs && w5 sheetObs) = true
  denial := ∀ [Recorded], ¬ (w1 sheetObs && w2 sheetObs && w3 sheetObs && w5 sheetObs) = true

set_option maxRecDepth 8000 in
instance : Witness cCoexistLocal := .of fun {h} => by rw [h.sheet]; decide

def cOpenLocal : Claim where
  id := "WorkingModel.eyes-open-with-local-memory"
  text := "W4' with the memory wired to the local firing: the data's eyes-open setting leaves at most half the alpha \
    power. It leaves 55%, against 58% wired to the field and 34.5% with no memories: the memories still hold the \
    rhythm up."
  statement := ∀ [Recorded], w4 sheetObs = true
  denial := ∀ [Recorded], ¬ w4 sheetObs = true

instance : Refutation cOpenLocal := .ofDenial fun {h} => by rw [h.sheet]; decide

def claims : List Claim := [cG6, cG7, cCoexistLocal, cOpenLocal]

end TTLib.Books.Neuroscience.MemoryGJudge
