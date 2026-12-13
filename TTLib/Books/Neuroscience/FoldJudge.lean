/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.FoldRun
import TTLib.Books.Neuroscience.SheetRun

/-!
# The working model, step 4a: the field on the folded sheet, judged (ISS-180)

Registered before the simulation's code (ISSUES.md, ISS-180, commit 98c8629c; the weld's share was seen beforehand);
the record `FoldRun` is written by books/T-Theory/neuroscience/sheet_fold.py. G1, G2 check the geometry; W1-W3, W5,
W8 and W4' are step 2's tests on the folded sheet; F1 compares its alpha peak with the flat sheet's (`SheetRun`).
-/

namespace TTLib.Books.Neuroscience.FoldJudge

open TTLib WorkingModel

opaque flatObs : Sheet
opaque keptObs : Nat
opaque lambdaObs : Nat

/-- The records, as the scripts wrote them. -/
class Recorded : Prop where
  sheet : sheetObs = FoldRun.sheet
  flat : flatObs = SheetRun.sheet
  kept : keptObs = FoldRun.keptVertices
  lambda : lambdaObs = FoldRun.lambdaTop

def dist (a b : Nat) : Nat := if a ≥ b then a - b else b - a

def cG1 : Claim where
  id := "WorkingModel.g1-fold-connected"
  text := "Registered G1, a check: welded at 0.5 mm, the hemisphere's largest component holds at least 99% of its \
    vertices. It holds 99.46% (57,831 of 58,143)."
  statement := ∀ [Recorded], 99 * FoldRun.vertices ≤ 100 * keptObs

instance : Witness cG1 := .of fun {h} => by rw [h.kept]; decide

def cG2 : Claim where
  id := "WorkingModel.g2-fold-weyl"
  text := "Registered G2, a check: the 200th eigenvalue lies within 15% of Weyl's estimate 4 pi 200 / area. It is 25% \
    above (15,145 against 12,089 per m^2), and the area itself, 2,079 cm^2, is about twice a real hemisphere's \
    cortex: the BodyParts3D surface is not a clean single sheet."
  statement := ∀ [Recorded], 100 * dist lambdaObs FoldRun.weylTop ≤ 15 * FoldRun.weylTop
  denial := ∀ [Recorded], ¬ 100 * dist lambdaObs FoldRun.weylTop ≤ 15 * FoldRun.weylTop

instance : Refutation cG2 := .ofDenial fun {h} => by rw [h.lambda]; decide

def cFoldRhythms : Claim where
  id := "WorkingModel.fold-rhythms"
  text := "On the folded sheet the alpha peak (10.1 Hz), its line's memory (111 ms), the background slope (0.675) \
    and the amplitude's DFA exponent (0.699) lie within the thirty subjects' ranges (W1, W2, W3, W5), and the \
    simulated spectrum matches the analytic one on the cortex's own modes to 0.047 decades (W8)."
  statement := ∀ [Recorded], (w1 sheetObs && w2 sheetObs && w3 sheetObs && w5 sheetObs && w8 sheetObs) = true

set_option maxRecDepth 8000 in
instance : Witness cFoldRhythms := .of fun {h} => by rw [h.sheet]; decide

def cFoldOpen : Claim where
  id := "WorkingModel.fold-eyes-open"
  text := "W4' on the folded sheet: the data's eyes-open setting leaves at most half the alpha power. It leaves \
    37.8% (32% on the flat sheet)."
  statement := ∀ [Recorded], w4 sheetObs = true

instance : Witness cFoldOpen := .of fun {h} => by rw [h.sheet]; decide

def cF1 : Claim where
  id := "WorkingModel.f1-loop-sets-rhythm"
  text := "Registered F1: the loop, not the shape, sets the rhythm; the folded sheet's alpha peak within 0.25 Hz of \
    the flat sheet's. It is 0.31 Hz higher (10.11 against 9.80), within a minute's scatter of the measured peak \
    (up to 0.9 Hz): the bar was tighter than its measurement."
  statement := ∀ [Recorded], dist sheetObs.alphaPeak flatObs.alphaPeak ≤ 250
  denial := ∀ [Recorded], ¬ dist sheetObs.alphaPeak flatObs.alphaPeak ≤ 250

instance : Refutation cF1 := .ofDenial fun {h} => by rw [h.sheet, h.flat]; decide

def claims : List Claim := [cG1, cG2, cFoldRhythms, cFoldOpen, cF1]

end TTLib.Books.Neuroscience.FoldJudge
