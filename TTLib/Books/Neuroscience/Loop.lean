/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the alpha line as the cortex-thalamus loop's pole, its record (ISS-176), written by books/T-Theory/neuroscience/eeg_corticothalamic.py on 2026-12-13

Robinson's corticothalamic model (Rowe, Robinson and Rennie 2004) fitted to the 30 eyes-closed EEG spectra at Oz
(PhysioNet EEGMMIDB), 1-40 Hz, log power. Per subject: its number, the fit's R^2 (thousandths), the loop delay t0
(microseconds), whether the uniform mode's alpha pole lies within 2 Hz of the measured peak, the measured peak (mHz)
and memory tau_m = 1/(pi FWHM) (ms), the pole's frequency (mHz) and decay time (ms; 0 if not near), the gains G_ee,
G_ei, G_ese, G_esre, G_srs (thousandths), alpha and beta (thousandths of 1/s). Registered before any code was written
(ISSUES.md, ISS-176, commit 9cb2ca46); judged in `LoopJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.Loop

/-- One subject's fit. -/
structure Fit where
  id : Nat
  r2 : Int
  t0 : Nat
  near : Bool
  f0 : Nat
  tauM : Nat
  fPole : Int
  tauPole : Nat
  gee : Int
  gei : Int
  gese : Int
  gesre : Int
  gsrs : Int
  alpha : Nat
  beta : Nat
  deriving Repr, Inhabited

def fits : List Fit :=
  [⟨1, 973, 80753, true, 10034, 369, 9927, 432, 0, -11830, 21026, -12251, -842, 58332, 466652⟩,
   ⟨2, 910, 71619, true, 11266, 471, 10764, 367, 0, -8880, 11548, 0, -82, 199995, 1599962⟩,
   ⟨3, 952, 72657, true, 10497, 287, 10411, 467, 0, -10367, 18314, -4609, -315, 84010, 672083⟩,
   ⟨4, 931, 70072, true, 10661, 851, 10501, 286, 860, -9185, 10467, 0, 0, 146813, 1174505⟩,
   ⟨5, 944, 65041, true, 11187, 89, 10631, 34, 544, 0, 1344, 0, -7568, 200000, 1600000⟩,
   ⟨6, 909, 97711, false, 6635, 549, 0, 0, 20000, -24262, 7028, 0, -2041, 175584, 1404670⟩,
   ⟨7, 971, 58148, true, 11437, 486, 10036, 162, 20000, -9877, 19105, -4378, -1105, 65064, 520510⟩,
   ⟨8, 903, 84822, true, 9403, 241, 8984, 146, 1958, -2589, 4217, -1190, -701, 200000, 1600000⟩,
   ⟨9, 876, 82686, true, 10219, 334, 9685, 123, 145, 0, 3836, 0, -5924, 200000, 1419186⟩,
   ⟨10, 974, 83832, true, 9251, 218, 9301, 259, 0, -10411, 14737, -5503, -473, 64655, 517241⟩,
   ⟨11, 916, 80850, true, 10368, 371, 9934, 290, 0, -11151, 17844, -6387, -844, 68944, 551554⟩,
   ⟨12, 958, 92564, false, 11514, 234, 0, 0, 12756, -4318, 0, -1986, -854, 200000, 1600000⟩,
   ⟨13, 947, 85490, true, 8408, 164, 8732, 81, 2792, -7479, 2740, 0, -99, 200000, 1600000⟩,
   ⟨14, 938, 64980, true, 9792, 170, 9581, 111, 6098, -4932, 3723, 0, -31, 200000, 1600000⟩,
   ⟨15, 829, 72492, true, 10752, 179, 10741, 68, 0, -10259, 5644, 0, -844, 98814, 790511⟩,
   ⟨16, 931, 60460, true, 12061, 109, 11120, 60, 2566, -2697, 2279, 0, -628, 200000, 1600000⟩,
   ⟨17, 843, 74134, true, 10933, 187, 10390, 117, 331, 0, 6031, 0, -8830, 200000, 1496977⟩,
   ⟨18, 932, 87924, true, 10368, 398, 9972, 102, 3019, -8569, 8954, -7442, -625, 103560, 828481⟩,
   ⟨19, 939, 96207, true, 9056, 446, 9363, 62, 3535, -5450, 3973, -3681, -195, 200000, 1600000⟩,
   ⟨20, 926, 67963, true, 10938, 257, 10533, 116, 1929, -7251, 5159, 0, 0, 172103, 1376825⟩,
   ⟨21, 932, 86587, true, 9597, 642, 9519, 146, 0, -11323, 11961, -7929, -588, 64324, 514592⟩,
   ⟨22, 976, 87522, true, 9142, 240, 7993, 50, 4184, -5141, 1314, 0, -857, 131522, 433432⟩,
   ⟨23, 941, 81656, true, 10121, 426, 10024, 161, 0, -10313, 13501, -9253, -234, 82525, 660203⟩,
   ⟨24, 837, 86667, true, 8509, 296, 8560, 124, 11408, -11993, 40000, 0, -5946, 200000, 1344466⟩,
   ⟨25, 867, 79455, true, 10845, 296, 9808, 124, 102, 0, 1499, 0, -1661, 200000, 1600000⟩,
   ⟨26, 810, 93995, true, 9463, 193, 8659, 96, 0, -9604, 4968, 0, -248, 200000, 1600000⟩,
   ⟨27, 948, 65647, true, 11150, 404, 10954, 458, 0, -12241, 22496, -7651, -789, 54585, 436683⟩,
   ⟨28, 903, 78538, true, 9015, 179, 7861, 67, 6660, -2604, 4102, -2576, -47, 199996, 1317549⟩,
   ⟨29, 941, 82363, true, 9387, 432, 9395, 738, 0, -11602, 21735, -8530, -538, 59215, 473718⟩,
   ⟨30, 944, 75786, true, 10003, 250, 9729, 350, 0, -10328, 12584, 0, 0, 106880, 855040⟩]

end TTLib.Books.Neuroscience.Loop
