/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.MemoryRunU

/-!
# The working model, step 3b: the memory read through the local firing, judged (ISS-180)

Registered after step 3 and because of it (ISSUES.md, ISS-180, commit b6bac890); the record `MemoryRunU` is written by
books/T-Theory/neuroscience/sheet_memory.py with the readout through the cortical source u. kappa was calibrated to 1
(one pattern held 2 s); with six or nine patterns stored no cue was recalled.
-/

namespace TTLib.Books.Neuroscience.MemoryUJudge

open TTLib WorkingModel

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  memory : memoryObs = MemoryRunU.memory

theorem kappa_one : MemoryRunU.kappa = 1000 := rfl

def cU6 : Claim where
  id := "WorkingModel.u6-recall-local-readout"
  text := "W6 read through the local firing: a cue at 30% noise recalled in at least 90 of 100 trials with six patterns. \
    It is recalled in none: the memory layer's normalisation by the number of patterns weakens each as more are \
    stored, and the strength calibrated on one pattern holds none of six."
  statement := ∀ [Recorded], w6 memoryObs = true
  denial := ∀ [Recorded], ¬ w6 memoryObs = true

instance : Refutation cU6 := .ofDenial fun {h} => by rw [h.memory]; decide

def cU7 : Claim where
  id := "WorkingModel.u7-heat-local-readout"
  text := "W7 read through the local firing: heat lowers recall with nine patterns. Not shown: recall is zero cold and \
    hot."
  statement := ∀ [Recorded], w7 memoryObs = true
  denial := ∀ [Recorded], ¬ w7 memoryObs = true

instance : Refutation cU7 := .ofDenial fun {h} => by rw [h.memory]; decide

def claims : List Claim := [cU6, cU7]

end TTLib.Books.Neuroscience.MemoryUJudge
