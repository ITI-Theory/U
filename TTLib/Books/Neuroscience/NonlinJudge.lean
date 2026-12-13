/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.MemoryRunN
import TTLib.Books.Neuroscience.MemoryRunM

/-!
# The working model, step 3e: the nonlinear sheet without memory, judged (ISS-180)

Registered after step 3d and because of it (ISSUES.md, ISS-180, commit a869a255); the record `MemoryRunN` is written by
books/T-Theory/neuroscience/sheet_memory.py, mode n: 3d's coexistence run with no memory stored. W4'n: the data's
eyes-open setting leaves at most half the alpha power. With 3d's record it separates the memory from the
nonlinearity.
-/

namespace TTLib.Books.Neuroscience.NonlinJudge

open TTLib WorkingModel

opaque nObs : Sheet
opaque mObs : Sheet

/-- The records, as the script wrote them. -/
class Recorded : Prop where
  n : nObs = MemoryRunN.sheet
  m : mObs = MemoryRunM.sheet

def cN4 : Claim where
  id := "WorkingModel.n4-eyes-open-nonlinear"
  text := "W4'n: on the nonlinear sheet without memory, the data's eyes-open setting leaves at most half the alpha \
    power. It leaves 34.5%."
  statement := ∀ [Recorded], w4 nObs = true
  denial := ∀ [Recorded], ¬ w4 nObs = true

instance : Witness cN4 := .of fun {h} => by rw [h.n]; decide

def cMemoryHolds : Claim where
  id := "WorkingModel.memory-holds-the-rhythm"
  text := "What the two runs together show: the same nonlinear sheet halves its alpha when the eyes open without \
    memories (34.5%) and does not with six memories stored (57.9%): the memories' recurrent excitation holds the \
    rhythm up against the change, not the nonlinearity."
  statement := ∀ [Recorded], w4 nObs = true ∧ w4 mObs = false

instance : Witness cMemoryHolds := .of fun {h} => by rw [h.n, h.m]; decide

def claims : List Claim := [cN4, cMemoryHolds]

end TTLib.Books.Neuroscience.NonlinJudge
