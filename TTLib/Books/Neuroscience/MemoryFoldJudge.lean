/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.MemoryRunFold

/-!
# The working model, step 4b: memory on the folded sheet, judged (ISS-180)

Registered before any code (ISSUES.md, ISS-180, commit 4dcdd480); the record `MemoryRunFold` is written by
books/T-Theory/neuroscience/sheet_fold_memory.py. Step 3h's model on the MNI template's cortex (2,041 vertices, 256
parcels). G6 = W6, G7 = W7, the coexistence (W1, W2, W3, W5) and W4'.
-/

namespace TTLib.Books.Neuroscience.MemoryFoldJudge

open TTLib WorkingModel

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  memory : memoryObs = MemoryRunFold.memory
  sheet : sheetObs = MemoryRunFold.sheet

def cG6Fold : Claim where
  id := "WorkingModel.g6-fold-recall"
  text := "Registered G6 (W6 on the folded cortex, 256 parcels): recall at least 90 of 100 cues with 30% of their signs \
    wrong. It is 100 of 100, as on the flat sheet's 256 parcels."
  statement := ∀ [Recorded], w6 memoryObs = true

instance : Witness cG6Fold := .of fun {h} => by rw [h.memory]; decide

def cG7Fold : Claim where
  id := "WorkingModel.g7-fold-heat"
  text := "Registered G7 (W7 on the folded cortex): heat lowers recall with nine patterns. It does not: 97 cold, 97 \
    hot, as on the flat sheet's 256 parcels."
  statement := ∀ [Recorded], w7 memoryObs = true
  denial := ∀ [Recorded], ¬ w7 memoryObs = true

instance : Refutation cG7Fold := .ofDenial fun {h} => by rw [h.memory]; decide

def cCoexistFold : Claim where
  id := "WorkingModel.rhythm-with-fold-memory"
  text := "Rhythm and memory at once on the folded cortex: the alpha peak, its memory, the background slope and the \
    DFA exponent within the subjects' ranges (W1, W2, W3, W5). Not so: with six memories stored the spectrum has no \
    alpha peak by the chapter's rule (its maximum near 7.3 Hz too weak), so W1 and W2 fail."
  statement := ∀ [Recorded], (w1 sheetObs && w2 sheetObs && w3 sheetObs && w5 sheetObs) = true
  denial := ∀ [Recorded], ¬ (w1 sheetObs && w2 sheetObs && w3 sheetObs && w5 sheetObs) = true

set_option maxRecDepth 8000 in
instance : Refutation cCoexistFold := .ofDenial fun {h} => by rw [h.sheet]; decide

def cOpenFold : Claim where
  id := "WorkingModel.eyes-open-with-fold-memory"
  text := "W4' on the folded cortex with memories stored: the eyes-open setting leaves at most half the alpha power. \
    It leaves 79%."
  statement := ∀ [Recorded], w4 sheetObs = true
  denial := ∀ [Recorded], ¬ w4 sheetObs = true

instance : Refutation cOpenFold := .ofDenial fun {h} => by rw [h.sheet]; decide

def claims : List Claim := [cG6Fold, cG7Fold, cCoexistFold, cOpenFold]

end TTLib.Books.Neuroscience.MemoryFoldJudge
