/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: memory in time, its record (ISS-176), written by books/T-Theory/neuroscience/memory_dfa.py on 2026-12-13

Detrended fluctuation analysis exponents (thousandths; 500: no memory). EEG (PhysioNet EEGMMIDB, the 30 eyes-closed
minutes at Oz): per subject, the exponent of the alpha rhythm's amplitude (band f0 +- 2 Hz, Hilbert envelope, windows
2-10 s) and of the same from a phase-randomised copy (the control). Heart (PhysioNet Fantasia, 40 records, the twenty
young first): per record, elderly (1) or young (0), the RR intervals' exponent over 16-64 beats. Registered before any
code was written (ISSUES.md, ISS-176, commit bdaed63c); judged in `DfaJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.Dfa

/-- One EEG subject: its number, the alpha amplitude's exponent, its control's. -/
structure Eeg where
  id : Nat
  alpha : Nat
  control : Nat
  deriving Repr, Inhabited

/-- One heart record: its number, elderly or young, the RR exponent. -/
structure Heart where
  n : Nat
  elderly : Nat
  rr : Nat
  deriving Repr, Inhabited

def eeg : List Eeg :=
  [⟨1, 547, 723⟩,
   ⟨2, 1061, 498⟩,
   ⟨3, 908, 667⟩,
   ⟨4, 751, 961⟩,
   ⟨5, 690, 520⟩,
   ⟨6, 575, 668⟩,
   ⟨7, 822, 625⟩,
   ⟨8, 865, 529⟩,
   ⟨9, 621, 493⟩,
   ⟨10, 831, 598⟩,
   ⟨11, 791, 648⟩,
   ⟨12, 716, 476⟩,
   ⟨13, 640, 708⟩,
   ⟨14, 634, 582⟩,
   ⟨15, 783, 553⟩,
   ⟨16, 876, 706⟩,
   ⟨17, 676, 515⟩,
   ⟨18, 840, 706⟩,
   ⟨19, 814, 633⟩,
   ⟨20, 687, 571⟩,
   ⟨21, 695, 713⟩,
   ⟨22, 597, 664⟩,
   ⟨23, 1100, 712⟩,
   ⟨24, 808, 570⟩,
   ⟨25, 645, 526⟩,
   ⟨26, 638, 658⟩,
   ⟨27, 529, 524⟩,
   ⟨28, 558, 745⟩,
   ⟨29, 507, 858⟩,
   ⟨30, 477, 584⟩]

def heart : List Heart :=
  [⟨1, 0, 960⟩,
   ⟨2, 0, 1133⟩,
   ⟨3, 0, 918⟩,
   ⟨4, 0, 1119⟩,
   ⟨5, 0, 1021⟩,
   ⟨6, 0, 1176⟩,
   ⟨7, 0, 1170⟩,
   ⟨8, 0, 1100⟩,
   ⟨9, 0, 987⟩,
   ⟨10, 0, 877⟩,
   ⟨11, 0, 1023⟩,
   ⟨12, 0, 1048⟩,
   ⟨13, 0, 1250⟩,
   ⟨14, 0, 1109⟩,
   ⟨15, 0, 1040⟩,
   ⟨16, 0, 1077⟩,
   ⟨17, 0, 1039⟩,
   ⟨18, 0, 1080⟩,
   ⟨19, 0, 907⟩,
   ⟨20, 0, 790⟩,
   ⟨21, 1, 1082⟩,
   ⟨22, 1, 986⟩,
   ⟨23, 1, 968⟩,
   ⟨24, 1, 1167⟩,
   ⟨25, 1, 1191⟩,
   ⟨26, 1, 913⟩,
   ⟨27, 1, 977⟩,
   ⟨28, 1, 1106⟩,
   ⟨29, 1, 850⟩,
   ⟨30, 1, 1107⟩,
   ⟨31, 1, 886⟩,
   ⟨32, 1, 1120⟩,
   ⟨33, 1, 1153⟩,
   ⟨34, 1, 922⟩,
   ⟨35, 1, 1067⟩,
   ⟨36, 1, 1089⟩,
   ⟨37, 1, 1104⟩,
   ⟨38, 1, 1010⟩,
   ⟨39, 1, 785⟩,
   ⟨40, 1, 1223⟩]

end TTLib.Books.Neuroscience.Dfa
