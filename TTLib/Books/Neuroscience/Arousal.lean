/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the field's temperature with the eyes open, its record (ISS-176), written by books/T-Theory/neuroscience/eeg_arousal.py on 2026-12-13

PhysioNet EEGMMIDB, subjects S001-S030 (those that loaded), runs 1 (eyes open) and 2 (eyes closed), Oz. Per subject:
the aperiodic exponent chi in each run (thousandths), whether an alpha peak was found in each, its Lorentzian FWHM
(mHz) and height (thousandths of a microvolt squared per hertz) in each. Registered before any code was written
(ISSUES.md, ISS-176, commit c82d1550); judged in `ArousalJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.Arousal

/-- One subject, eyes open and closed. -/
structure Pair where
  id : Nat
  chiOpen : Int
  chiClosed : Int
  peakOpen : Bool
  peakClosed : Bool
  fwhmOpen : Nat
  fwhmClosed : Nat
  heightOpen : Nat
  heightClosed : Nat
  deriving Repr, Inhabited

def pairs : List Pair :=
  [⟨1, 1338, 1035, true, true, 2813, 863, 30651, 2304444⟩,
   ⟨2, 666, 403, true, true, 1731, 675, 24133, 679637⟩,
   ⟨3, 1058, 1010, true, true, 1164, 1108, 32924, 1959904⟩,
   ⟨4, 1260, 900, false, true, 0, 374, 0, 678068⟩,
   ⟨5, 1328, 1231, false, true, 0, 3593, 0, 5997⟩,
   ⟨6, 1067, 965, true, true, 513, 580, 26396, 21912⟩,
   ⟨7, 1368, 1402, true, true, 588, 655, 585820, 1638837⟩,
   ⟨8, 1129, 941, true, true, 1325, 1321, 8631, 102655⟩,
   ⟨9, 466, 493, false, true, 0, 953, 0, 152780⟩,
   ⟨10, 1173, 1045, false, true, 0, 1459, 0, 817881⟩,
   ⟨11, 1212, 896, false, true, 0, 859, 0, 247435⟩,
   ⟨12, 1519, 1454, false, true, 0, 1362, 0, 11118⟩,
   ⟨13, 1395, 1172, false, true, 0, 1944, 0, 120020⟩,
   ⟨14, 1373, 1519, true, true, 7707, 1867, 17227, 104422⟩,
   ⟨15, 654, 583, true, true, 3641, 1781, 47918, 366432⟩,
   ⟨16, 966, 1081, false, true, 0, 2919, 0, 8612⟩,
   ⟨17, 965, 722, false, true, 0, 1701, 0, 250152⟩,
   ⟨18, 1445, 1133, false, true, 0, 800, 0, 51378⟩,
   ⟨19, 1412, 1642, true, true, 100, 714, 232438, 89952⟩,
   ⟨20, 1131, 1201, true, true, 613, 1239, 7743, 80864⟩,
   ⟨21, 1904, 1375, true, true, 3926, 496, 4912, 375683⟩,
   ⟨22, 1279, 1109, false, true, 0, 1325, 0, 29447⟩,
   ⟨23, 1076, 1231, true, true, 2518, 748, 31748, 1295665⟩,
   ⟨24, 904, 815, true, true, 120, 1076, 42827, 44282⟩,
   ⟨25, 472, 483, true, true, 1412, 1074, 16219, 115852⟩,
   ⟨26, 778, 665, false, true, 0, 1648, 0, 50674⟩,
   ⟨27, 853, 1202, true, true, 766, 787, 24080, 2045243⟩,
   ⟨28, 1787, 1849, true, true, 4179, 1783, 48847, 427104⟩,
   ⟨29, 1191, 1229, true, true, 2297, 738, 23789, 2298167⟩,
   ⟨30, 1150, 845, true, true, 914, 1274, 39170, 245465⟩]

end TTLib.Books.Neuroscience.Arousal
