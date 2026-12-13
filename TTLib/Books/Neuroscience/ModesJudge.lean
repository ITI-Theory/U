/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.ModesRun
import TTLib.Books.Neuroscience.FoldMniRun

/-!
# The working model, step 4c': the field in the browser in the cortex's modes, judged (ISS-180)

Registered after the patch-space version failed W9 and because of it, before any code (ISSUES.md, ISS-180, commit
3fab4015); the record `ModesRun` is written by modes_record.py from scripts/cortex-modes-check.mjs. W9': a simulated
second in at most a second, the field rebuilt at every vertex 60 times a simulated second. B1': the spectrum within 0.05
decades of the analytic one. B2': the alpha peak within 0.25 Hz of 4a''s.
-/

namespace TTLib.Books.Neuroscience.ModesJudge

open TTLib WorkingModel

opaque specObs : Nat
opaque peakObs : Nat

/-- The records, as the scripts wrote them. -/
class Recorded : Prop where
  browser : browserObs = ModesRun.browser
  spec : specObs = ModesRun.specErr
  peak : peakObs = ModesRun.alphaPeak

def dist (a b : Nat) : Nat := if a ≥ b then a - b else b - a

def cW9Modes : Claim where
  id := "WorkingModel.w9-modes-real-time"
  text := "Registered W9' (option 1): the cortex of 24,960 vertices in the browser, simulated in its 200 lowest modes \
    and rebuilt at every vertex 60 times a simulated second, runs in real time. It does: a simulated second in 404 ms, \
    on the CPU. The patches are shown, not simulated."
  statement := ∀ [Recorded], w9 browserObs = true

instance : Witness cW9Modes := .of fun {h} => by rw [h.browser]; decide

def cB1Modes : Claim where
  id := "WorkingModel.b1-modes-spectrum"
  text := "Registered B1': the browser's spectrum within 0.05 decades of the analytic one on the 200 modes. It is 0.084, \
    over 60 s; W8's bar was set for 180 s, and 60 s of Welch's average scatters by about 0.085 decades on its own. \
    A diagnostic after the verdict, labelled so: the same code over 180 s gives 0.045."
  statement := ∀ [Recorded], specObs ≤ 50
  denial := ∀ [Recorded], ¬ specObs ≤ 50

instance : Refutation cB1Modes := .ofDenial fun {h} => by rw [h.spec]; decide

def cB2Modes : Claim where
  id := "WorkingModel.b2-modes-peak"
  text := "Registered B2': the browser's alpha peak within 0.25 Hz of the folded sheet's in Python (10.07 Hz). It is \
    10.25 Hz."
  statement := ∀ [Recorded], peakObs ≠ 0 ∧ dist peakObs FoldMniRun.sheet.alphaPeak ≤ 250

instance : Witness cB2Modes := .of fun {h} => by rw [h.peak]; decide

def claims : List Claim := [cW9Modes, cB1Modes, cB2Modes]

end TTLib.Books.Neuroscience.ModesJudge
