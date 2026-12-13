/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.FoldMniRun
import TTLib.Books.Neuroscience.SheetRun

/-!
# The working model, step 4a': the field on the MNI template's cortex, judged (ISS-180)

Registered after 4a and because of it, before any computation from the file (ISSUES.md, ISS-180, commit 4b0cdf3e; zero-area
faces dropped before results, an amendment); the record `FoldMniRun` is written by sheet_fold.py with the argument mni. G1, G2 check the geometry; W1-W3, W5,
W8 and W4' are step 2's tests on the folded sheet; F1 compares its alpha peak with the flat sheet's (`SheetRun`).
-/

namespace TTLib.Books.Neuroscience.FoldMniJudge

open TTLib WorkingModel

opaque flatObs : Sheet
opaque keptObs : Nat
opaque lambdaObs : Nat

/-- The records, as the scripts wrote them. -/
class Recorded : Prop where
  sheet : sheetObs = FoldMniRun.sheet
  flat : flatObs = SheetRun.sheet
  kept : keptObs = FoldMniRun.keptVertices
  lambda : lambdaObs = FoldMniRun.lambdaTop

def dist (a b : Nat) : Nat := if a ≥ b then a - b else b - a

def cG1 : Claim where
  id := "WorkingModel.g1-mni-connected"
  text := "Registered G1, a check: the mid-thickness surface's largest component holds at least 99% of its \
    vertices. It holds 99.2% (101,639 of 102,451)."
  statement := ∀ [Recorded], 99 * FoldMniRun.vertices ≤ 100 * keptObs

instance : Witness cG1 := .of fun {h} => by rw [h.kept]; decide

def cG2 : Claim where
  id := "WorkingModel.g2-mni-weyl"
  text := "Registered G2, a check: the 200th eigenvalue lies within 15% of Weyl's estimate 4 pi 200 / area. It does: \
    32,746 against 35,925 per m^2, 9% below; the area is 700 cm^2, a smoothed template's shallower folds."
  statement := ∀ [Recorded], 100 * dist lambdaObs FoldMniRun.weylTop ≤ 15 * FoldMniRun.weylTop

instance : Witness cG2 := .of fun {h} => by rw [h.lambda]; decide

def cFoldRhythms : Claim where
  id := "WorkingModel.mni-rhythms"
  text := "On the template's folded cortex the alpha peak (10.07 Hz), its line's memory (113 ms), the background slope \
    (0.663) and the amplitude's DFA exponent (0.714) lie within the thirty subjects' ranges (W1, W2, W3, W5), and the \
    simulated spectrum matches the analytic one on the cortex's own modes to 0.048 decades (W8)."
  statement := ∀ [Recorded], (w1 sheetObs && w2 sheetObs && w3 sheetObs && w5 sheetObs && w8 sheetObs) = true

set_option maxRecDepth 8000 in
instance : Witness cFoldRhythms := .of fun {h} => by rw [h.sheet]; decide

def cFoldOpen : Claim where
  id := "WorkingModel.mni-eyes-open"
  text := "W4' on the template's cortex: the data's eyes-open setting leaves at most half the alpha power. It leaves \
    38.6%."
  statement := ∀ [Recorded], w4 sheetObs = true

instance : Witness cFoldOpen := .of fun {h} => by rw [h.sheet]; decide

def cF1 : Claim where
  id := "WorkingModel.f1-mni-loop-sets-rhythm"
  text := "Registered F1 again: the alpha peak within 0.25 Hz of the flat sheet's. It is 0.27 Hz higher (10.07 against \
    9.80), as on the BodyParts3D surface (0.31). Not a folding effect: a peak measured from one minute scatters by \
    up to 0.9 Hz, and the noise-free analytic peaks differ by 0.08 Hz, the folded one lower (diagnostics, labelled)."
  statement := ∀ [Recorded], dist sheetObs.alphaPeak flatObs.alphaPeak ≤ 250
  denial := ∀ [Recorded], ¬ dist sheetObs.alphaPeak flatObs.alphaPeak ≤ 250

instance : Refutation cF1 := .ofDenial fun {h} => by rw [h.sheet, h.flat]; decide

def claims : List Claim := [cG1, cG2, cFoldRhythms, cFoldOpen, cF1]

end TTLib.Books.Neuroscience.FoldMniJudge
