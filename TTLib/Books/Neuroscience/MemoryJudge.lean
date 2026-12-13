/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.MemoryRun

/-!
# The working model, steps 2b and 3: the nonlinear sheet's memory, judged (ISS-180)

Registered before any code was written (ISSUES.md, ISS-180, commit 9c0ec44a); the record `MemoryRun` is written by
books/T-Theory/neuroscience/sheet_memory.py. The acceptance tests are `WorkingModel`'s predicates W6 and W7, applied
to the run. With the registered readout (the parcels' mean wave field phi_e) no kappa of the grid kept one stored
pattern, so no trial was run and the record is zero.
-/

namespace TTLib.Books.Neuroscience.MemoryJudge

open TTLib WorkingModel

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  memory : memoryObs = MemoryRun.memory

/-- No kappa of the grid kept one stored pattern by the registered readout. -/
theorem no_kappa : MemoryRun.kappa = 0 := rfl

def cM6 : Claim where
  id := "WorkingModel.m6-recall-wave-readout"
  text := "W6 on the nonlinear sheet, read through the wave field as registered: a cue at 30% noise recalled in at \
    least 90 of 100 trials with six patterns. It is not: read through the wave, no memory strength held even one \
    pattern, because the patterns are finer than the wave's reach and the field blurs them."
  statement := ∀ [Recorded], w6 memoryObs = true
  denial := ∀ [Recorded], ¬ w6 memoryObs = true

instance : Refutation cM6 := .ofDenial fun {h} => by rw [h.memory]; decide

def cM7 : Claim where
  id := "WorkingModel.m7-heat-wave-readout"
  text := "W7 on the nonlinear sheet, read through the wave field as registered: heat lowers recall near capacity. Not \
    shown: with no memory held by this readout there was no recall to lower."
  statement := ∀ [Recorded], w7 memoryObs = true
  denial := ∀ [Recorded], ¬ w7 memoryObs = true

instance : Refutation cM7 := .ofDenial fun {h} => by rw [h.memory]; decide

def claims : List Claim := [cM6, cM7]

end TTLib.Books.Neuroscience.MemoryJudge
