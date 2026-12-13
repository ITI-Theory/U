/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The eyes open, from the data (ISS-180), written by books/T-Theory/neuroscience/eeg_open_fit.py on 2026-12-13

The loop model fitted to the thirty subjects' eyes-open minute at Oz (PhysioNet EEGMMIDB run 1). Per subject: its
number, the fit's R^2, the loop gain G_ese + |G_esre| with the eyes open and closed (thousandths). The eyes-open
setting: the median ratio, open over closed, of G_ee, G_ei, G_ese, G_esre, G_srs, alpha, beta, t0 (thousandths; 1000
where no subject's closed value was away from zero). W4': the flat sheet with that setting, its alpha power over the
closed sheet's (thousandths). Registered before any code was written (ISSUES.md, ISS-180, commit bd79a6e1); judged in
`OpenFitJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.OpenFit

/-- One subject's eyes-open fit. -/
structure Fit where
  id : Nat
  r2 : Int
  gainOpen : Int
  gainClosed : Int
  deriving Repr, Inhabited

def fits : List Fit :=
  [⟨1, 976, 6088, 33277⟩,
   ⟨2, 914, 1323, 11548⟩,
   ⟨3, 962, 3956, 22923⟩,
   ⟨4, 966, 709, 10467⟩,
   ⟨5, 981, 896, 1344⟩,
   ⟨6, 928, 628, 7028⟩,
   ⟨7, 937, 3906, 23483⟩,
   ⟨8, 962, 2471, 5407⟩,
   ⟨9, 828, 2623, 3836⟩,
   ⟨10, 969, 1782, 20240⟩,
   ⟨11, 971, 3112, 24231⟩,
   ⟨12, 974, 3041, 1986⟩,
   ⟨13, 963, 1768, 2740⟩,
   ⟨14, 906, 1979, 3723⟩,
   ⟨15, 901, 6305, 5644⟩,
   ⟨16, 911, 8845, 2279⟩,
   ⟨17, 882, 14475, 6031⟩,
   ⟨18, 957, 2654, 16396⟩,
   ⟨19, 929, 1979, 7654⟩,
   ⟨20, 944, 6143, 5159⟩,
   ⟨21, 988, 21631, 19890⟩,
   ⟨22, 973, 13681, 1314⟩,
   ⟨23, 949, 2446, 22754⟩,
   ⟨24, 877, 9709, 40000⟩,
   ⟨25, 861, 3655, 1499⟩,
   ⟨26, 874, 11383, 4968⟩,
   ⟨27, 903, 12758, 30147⟩,
   ⟨28, 942, 834, 6678⟩,
   ⟨29, 931, 2445, 30265⟩,
   ⟨30, 943, 21893, 12584⟩]

/-- The eyes-open setting: G_ee, G_ei, G_ese, G_esre, G_srs, alpha, beta, t0 (thousandths). -/
def setting : List Int := [3302, 1012, 313, 109, 1759, 1000, 1050, 1040]

/-- The sheet stayed stable with the setting. -/
def stable : Bool := true

/-- W4': the eyes-open sheet's alpha power over the closed sheet's (thousandths). -/
def openRatio : Nat := 323

end TTLib.Books.Neuroscience.OpenFit
