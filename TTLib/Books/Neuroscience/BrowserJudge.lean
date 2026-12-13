/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.BrowserRun
import TTLib.Books.Neuroscience.FoldMniRun

/-!
# The working model, step 4c: the field in the browser, patch by patch, judged (ISS-180)

Registered before any code (ISSUES.md, ISS-180, commit e903fd40; the mesh amended before any result); the record
`BrowserRun` is written by browser_record.py from scripts/cortex-check.mjs, run on the laptop's NVIDIA with the machine
otherwise quiet. W9: a simulated second in at most a second. B0: at least 20,000 patches. B1: the spectrum within 0.05
decades of the analytic one. B2: the alpha peak within 0.25 Hz of 4a''s.
-/

namespace TTLib.Books.Neuroscience.BrowserJudge

open TTLib WorkingModel

opaque patchesObs : Nat
opaque specObs : Nat
opaque peakObs : Nat

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  browser : browserObs = BrowserRun.browser
  patches : patchesObs = BrowserRun.patches
  spec : specObs = BrowserRun.specErr
  peak : peakObs = BrowserRun.alphaPeak

def dist (a b : Nat) : Nat := if a ≥ b then a - b else b - a

def cW9Patches : Claim where
  id := "WorkingModel.w9-patches-real-time"
  text := "Registered W9 (Computing, performance): a sheet of 20,000 patches runs in real time in the browser. Simulated \
    patch by patch in WebGPU on the cortex's 24,960 vertices, a simulated second took 66.5 s: sixty-six times too \
    slow. The explicit step the mesh forces (62.5 microseconds) costs 64,000 dispatches a simulated second."
  statement := ∀ [Recorded], w9 browserObs = true
  denial := ∀ [Recorded], ¬ w9 browserObs = true

instance : Refutation cW9Patches := .ofDenial fun {h} => by rw [h.browser]; decide

def cB0 : Claim where
  id := "WorkingModel.b0-patches"
  text := "Registered B0, a check: the browser's cortex has at least 20,000 patches. It has 24,960."
  statement := ∀ [Recorded], 20000 ≤ patchesObs

instance : Witness cB0 := .of fun {h} => by rw [h.patches]; decide

def cB1 : Claim where
  id := "WorkingModel.b1-patches-spectrum"
  text := "Registered B1: the spectrum within 0.05 decades of the analytic one. It is 0.086 over 60 s, the scatter of \
    a minute's Welch average on its own (about 0.085); the bar, W8's, was set for 180 s."
  statement := ∀ [Recorded], specObs ≤ 50
  denial := ∀ [Recorded], ¬ specObs ≤ 50

instance : Refutation cB1 := .ofDenial fun {h} => by rw [h.spec]; decide

def cB2 : Claim where
  id := "WorkingModel.b2-patches-peak"
  text := "Registered B2: the alpha peak within 0.25 Hz of the folded sheet's in Python (10.07 Hz). It is 9.61 Hz. A \
    peak measured from one minute scatters by up to 0.9 Hz between minutes of one run (diagnostic, labelled), so the \
    bar was tighter than its measurement."
  statement := ∀ [Recorded], peakObs ≠ 0 ∧ dist peakObs FoldMniRun.sheet.alphaPeak ≤ 250
  denial := ∀ [Recorded], ¬ (peakObs ≠ 0 ∧ dist peakObs FoldMniRun.sheet.alphaPeak ≤ 250)

instance : Refutation cB2 := .ofDenial fun {h} => by rw [h.peak]; decide

def claims : List Claim := [cW9Patches, cB0, cB1, cB2]

end TTLib.Books.Neuroscience.BrowserJudge
