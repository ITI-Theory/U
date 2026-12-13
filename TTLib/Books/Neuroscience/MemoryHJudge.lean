/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.MemoryRunH

/-!
# The working model, step 3c: the memory with Hopfield's normalisation, judged (ISS-180)

Registered after steps 3 and 3b and because of them (ISSUES.md, ISS-180, commit 23f407dc); the record `MemoryRunH` is
written by books/T-Theory/neuroscience/sheet_memory.py with the readout through the cortical source u and the memory
layer normalised by the parcels (the equation corrected at source). kappa was calibrated to 64.
-/

namespace TTLib.Books.Neuroscience.MemoryHJudge

open TTLib WorkingModel

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  memory : memoryObs = MemoryRunH.memory

theorem kappa_64 : MemoryRunH.kappa = 64000 := rfl

def cH6 : Claim where
  id := "WorkingModel.h6-recall-hopfield-norm"
  text := "W6 with Hopfield's normalisation, read through the local firing: a cue at 30% noise recalled in at least 90 \
    of 100 trials with six patterns. It is recalled in 22: the memory strength chosen as the least that holds one \
    pattern leaves every valley shallow, and noise and the other patterns' crosstalk break most recalls."
  statement := ∀ [Recorded], w6 memoryObs = true
  denial := ∀ [Recorded], ¬ w6 memoryObs = true

instance : Refutation cH6 := .ofDenial fun {h} => by rw [h.memory]; decide

def cH7 : Claim where
  id := "WorkingModel.h7-heat-hopfield-norm"
  text := "W7 with Hopfield's normalisation: heat lowers recall with nine patterns. Not shown: recall is zero cold and \
    hot."
  statement := ∀ [Recorded], w7 memoryObs = true
  denial := ∀ [Recorded], ¬ w7 memoryObs = true

instance : Refutation cH7 := .ofDenial fun {h} => by rw [h.memory]; decide

def cRecall : Claim where
  id := "WorkingModel.memory-what-holds"
  text := "What holds: with Hopfield's normalisation the sheet recalls 22 of 100 cues with six patterns and none with \
    nine; it holds one pattern indefinitely from a memory strength of 64."
  statement := ∀ [Recorded], memoryObs.recallLow = 22 ∧ memoryObs.recallCold = 0 ∧ memoryObs.recallHot = 0

instance : Witness cRecall := .of fun {h} => by rw [h.memory]; decide

def claims : List Claim := [cH6, cH7, cRecall]

end TTLib.Books.Neuroscience.MemoryHJudge
