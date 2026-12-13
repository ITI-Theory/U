/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the memory timescale from the EEG linewidth, its record (ISS-176), written by books/T-Theory/neuroscience/eeg_linewidth.py on 2026-12-13

PhysioNet EEGMMIDB, run 2 (eyes closed), subjects S001-S030 (those that loaded), channel Oz. Per subject: whether a
peak was found, its frequency and the Lorentzian's FWHM (mHz), tau_m = 1/(pi FWHM) (ms), and the Lorentzian's and
the Gaussian's residual sums of squares (normalised, millionths). Registered before any code was written (ISSUES.md,
ISS-176, commit 8c4b9cd7); judged in `LinewidthJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.Linewidth

/-- One subject: its number, whether kept, peak frequency, FWHM, tau_m, the two fits' residuals. -/
structure Subject where
  id : Nat
  kept : Bool
  peak : Nat
  fwhm : Nat
  tau : Nat
  rssL : Nat
  rssG : Nat
  deriving Repr, Inhabited

def subjects : List Subject :=
  [⟨1, true, 10034, 863, 369, 50369, 52718⟩,
   ⟨2, true, 11266, 675, 471, 19927, 115159⟩,
   ⟨3, true, 10497, 1108, 287, 165134, 28777⟩,
   ⟨4, true, 10661, 374, 851, 6171, 24725⟩,
   ⟨5, true, 11187, 3593, 89, 1880648, 2251798⟩,
   ⟨6, true, 6635, 580, 549, 391328, 289091⟩,
   ⟨7, true, 11437, 655, 486, 46731, 135468⟩,
   ⟨8, true, 9403, 1321, 241, 198189, 167152⟩,
   ⟨9, true, 10219, 953, 334, 106229, 214370⟩,
   ⟨10, true, 9251, 1459, 218, 309763, 221221⟩,
   ⟨11, true, 10368, 859, 371, 83736, 153397⟩,
   ⟨12, true, 11514, 1362, 234, 369591, 411808⟩,
   ⟨13, true, 8408, 1944, 164, 396781, 573830⟩,
   ⟨14, true, 9792, 1867, 170, 162412, 357070⟩,
   ⟨15, true, 10752, 1781, 179, 264622, 323009⟩,
   ⟨16, true, 12061, 2919, 109, 928092, 1049705⟩,
   ⟨17, true, 10933, 1701, 187, 435891, 349582⟩,
   ⟨18, true, 10368, 800, 398, 143861, 229490⟩,
   ⟨19, true, 9056, 714, 446, 209289, 352150⟩,
   ⟨20, true, 10938, 1239, 257, 267235, 123370⟩,
   ⟨21, true, 9597, 496, 642, 8906, 60738⟩,
   ⟨22, true, 9142, 1325, 240, 786328, 784438⟩,
   ⟨23, true, 10121, 748, 426, 15810, 76592⟩,
   ⟨24, true, 8509, 1076, 296, 182151, 206301⟩,
   ⟨25, true, 10845, 1074, 296, 221485, 258901⟩,
   ⟨26, true, 9463, 1648, 193, 524000, 687178⟩,
   ⟨27, true, 11150, 787, 404, 11124, 70422⟩,
   ⟨28, true, 9015, 1783, 179, 354634, 421268⟩,
   ⟨29, true, 9387, 738, 432, 86394, 76038⟩,
   ⟨30, true, 10003, 1274, 250, 162475, 129351⟩]

end TTLib.Books.Neuroscience.Linewidth
