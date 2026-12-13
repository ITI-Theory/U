/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.MemoryRunM

/-!
# The working model, step 3d: memory with a margin, and rhythm and memory at once, judged (ISS-180)

Registered after step 3c and because of it (ISSUES.md, ISS-180, commit 0db1b2b5); the record `MemoryRunM` is written
by books/T-Theory/neuroscience/sheet_memory.py, mode m. kappa, the least that holds one pattern through the cold noise
in 5 of 5 runs, came out 64, as in 3c. The recall tests W6, W7 and the rhythm tests W1-W3, W5 and W4 (with the data's
eyes-open setting) applied to the nonlinear sheet with six memories stored.
-/

namespace TTLib.Books.Neuroscience.MemoryMJudge

open TTLib WorkingModel

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  memory : memoryObs = MemoryRunM.memory
  sheet : sheetObs = MemoryRunM.sheet

theorem kappa_64 : MemoryRunM.kappa = 64000 := rfl

def cR6 : Claim where
  id := "WorkingModel.r6-recall-margin"
  text := "W6 with a memory strength chosen to hold one pattern through the noise: recall at least 90 of 100. It is 22, \
    as before: the strength was already enough; the memories are stable once reached but a cue with 30% of its signs \
    wrong does not flow into them. The valleys are narrow, not shallow."
  statement := ∀ [Recorded], w6 memoryObs = true
  denial := ∀ [Recorded], ¬ w6 memoryObs = true

instance : Refutation cR6 := .ofDenial fun {h} => by rw [h.memory]; decide

def cR7 : Claim where
  id := "WorkingModel.r7-heat-margin"
  text := "W7 with the margin: heat lowers recall with nine patterns. Not shown: recall is zero cold and hot."
  statement := ∀ [Recorded], w7 memoryObs = true
  denial := ∀ [Recorded], ¬ w7 memoryObs = true

instance : Refutation cR7 := .ofDenial fun {h} => by rw [h.memory]; decide

def cCoexist : Claim where
  id := "WorkingModel.rhythm-with-memory"
  text := "Rhythm and memory at once: with six memories stored the nonlinear sheet's alpha peak (9.0 Hz), its line's \
    memory (159 ms), its background slope (0.487) and its amplitude's DFA exponent (0.545) all lie within the thirty \
    subjects' ranges (W1, W2, W3, W5): storing memories does not wreck the rhythms."
  statement := ∀ [Recorded], (w1 sheetObs && w2 sheetObs && w3 sheetObs && w5 sheetObs) = true
  denial := ∀ [Recorded], ¬ (w1 sheetObs && w2 sheetObs && w3 sheetObs && w5 sheetObs) = true

set_option maxRecDepth 8000 in
instance : Witness cCoexist := .of fun {h} => by rw [h.sheet]; decide

def cOpenWithMemory : Claim where
  id := "WorkingModel.eyes-open-with-memory"
  text := "W4' with memories stored: the data's eyes-open setting leaves at most half the alpha power. It leaves 58% \
    (32% on the linear sheet without memory); the nonlinear sheet and the memory change together here, so which one \
    holds the rhythm up is not yet separated."
  statement := ∀ [Recorded], w4 sheetObs = true
  denial := ∀ [Recorded], ¬ w4 sheetObs = true

instance : Refutation cOpenWithMemory := .ofDenial fun {h} => by rw [h.sheet]; decide

def claims : List Claim := [cR6, cR7, cCoexist, cOpenWithMemory]

end TTLib.Books.Neuroscience.MemoryMJudge
