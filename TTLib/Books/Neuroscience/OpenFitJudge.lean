/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.OpenFit

/-!
# The eyes open, from the data, judged (ISS-180)

Registered before any code was written (ISSUES.md, ISS-180, commit bd79a6e1); the record `OpenFit` is written by
books/T-Theory/neuroscience/eeg_open_fit.py: the loop model fitted to the thirty subjects' eyes-open minute, and the
working model's flat sheet run with the eyes-open setting taken from those fits (the median ratio of each parameter).

E-O1: the eyes-open fits at R^2 0.9 or better in at least 20 of 30. E-O2: the loop gain G_ese + |G_esre| lower with the
eyes open in at least 20 of 30. W4': the sheet with the data's setting keeps at most half its alpha power.
-/

namespace TTLib.Books.Neuroscience.OpenFitJudge

open TTLib OpenFit

opaque fitsObs : List Fit
opaque ratioObs : Nat
opaque settingObs : List Int

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  fits : fitsObs = OpenFit.fits
  ratio : ratioObs = OpenFit.openRatio
  setting : settingObs = OpenFit.setting

theorem order : OpenFit.fits.map (·.id) = (List.range 30).map (· + 1) := rfl
theorem stable : OpenFit.stable = true := rfl

def cEO1 : Claim where
  id := "WorkingModel.eo1-open-fits"
  text := "Registered E-O1: the corticothalamic loop model fits the eyes-open resting spectrum (R^2 at least 0.9) in at \
    least 20 of 30 subjects. It does in 25."
  statement := ∀ [Recorded], 20 ≤ (fitsObs.filter (900 ≤ ·.r2)).length
  denial := ∀ [Recorded], ¬ 20 ≤ (fitsObs.filter (900 ≤ ·.r2)).length

instance : Witness cEO1 := .of fun {h} => by rw [h.fits]; decide

def cEO2 : Claim where
  id := "WorkingModel.eo2-loop-weakens"
  text := "Registered E-O2: opening the eyes weakens the cortex-thalamus loop (the fitted G_ese + |G_esre| lower) in at \
    least 20 of 30 subjects. It does in exactly 20."
  statement := ∀ [Recorded], 20 ≤ (fitsObs.filter fun f => f.gainOpen < f.gainClosed).length
  denial := ∀ [Recorded], ¬ 20 ≤ (fitsObs.filter fun f => f.gainOpen < f.gainClosed).length

instance : Witness cEO2 := .of fun {h} => by rw [h.fits]; decide

def cW4' : Claim where
  id := "WorkingModel.w4-eyes-open-data"
  text := "Registered W4': the working model's sheet with the eyes-open setting taken from the data (each fitted \
    parameter's median ratio, open over closed) keeps at most half its alpha power, as Berger saw. It keeps 32%."
  statement := ∀ [Recorded], ratioObs ≤ 500
  denial := ∀ [Recorded], ¬ ratioObs ≤ 500

instance : Witness cW4' := .of fun {h} => by rw [h.ratio]; decide

def cSetting : Claim where
  id := "WorkingModel.eyes-open-setting"
  text := "What the data say opening the eyes does to the model: the loop from cortex through thalamus and back falls \
    to about a third (G_ese times 0.31), the cortex's own excitation rises more than threefold (G_ee times 3.3), and \
    the thalamic feedback G_srs strengthens (times 1.76); delays and rates barely move."
  statement := ∀ [Recorded], settingObs = [3302, 1012, 313, 109, 1759, 1000, 1050, 1040]

instance : Witness cSetting := .of fun {h} => by rw [h.setting]; decide

def claims : List Claim := [cEO1, cEO2, cW4', cSetting]

end TTLib.Books.Neuroscience.OpenFitJudge
