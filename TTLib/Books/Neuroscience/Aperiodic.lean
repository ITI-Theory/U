/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the eyes-open slope with the spectrum parameterised, its record (ISS-176), written by books/T-Theory/neuroscience/eeg_specparam.py on 2026-12-13

PhysioNet EEGMMIDB, subjects S001-S030, runs 1 (eyes open) and 2 (eyes closed); specparam (fooof 1.1.1), 2-40 Hz,
aperiodic mode fixed. Per subject: the aperiodic exponent at Oz open and closed, its mean over O1, Oz, O2, PO7, PO3,
POz, PO4, PO8 open and closed, and the fit's R^2 at Oz open and closed (all thousandths). Registered before any code
was written (ISSUES.md, ISS-176, commit e02939a1); judged in `AperiodicJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.Aperiodic

/-- One subject. -/
structure Subject where
  id : Nat
  ozOpen : Int
  ozClosed : Int
  setOpen : Int
  setClosed : Int
  r2Open : Int
  r2Closed : Int
  deriving Repr, Inhabited

def subjects : List Subject :=
  [⟨1, 1721, 1606, 1681, 1580, 977, 975⟩,
   ⟨2, 916, 833, 1058, 950, 926, 968⟩,
   ⟨3, 1386, 1423, 1245, 1346, 957, 954⟩,
   ⟨4, 1418, 1205, 1378, 1195, 966, 980⟩,
   ⟨5, 1297, 1190, 1355, 1292, 978, 966⟩,
   ⟨6, 1181, 1070, 1140, 980, 946, 941⟩,
   ⟨7, 1515, 1632, 1450, 1604, 982, 986⟩,
   ⟨8, 1180, 1084, 1214, 1105, 958, 963⟩,
   ⟨9, 562, 727, 516, 740, 862, 955⟩,
   ⟨10, 1599, 1560, 1607, 1614, 976, 970⟩,
   ⟨11, 1383, 1236, 1456, 1291, 974, 977⟩,
   ⟨12, 1601, 1548, 1534, 1581, 968, 977⟩,
   ⟨13, 1519, 1365, 1517, 1379, 979, 980⟩,
   ⟨14, 1303, 1454, 1394, 1541, 979, 982⟩,
   ⟨15, 881, 883, 984, 1042, 921, 945⟩,
   ⟨16, 928, 1191, 971, 1243, 932, 967⟩,
   ⟨17, 903, 794, 940, 852, 840, 951⟩,
   ⟨18, 1607, 1413, 1631, 1413, 963, 970⟩,
   ⟨19, 1280, 1527, 1291, 1505, 953, 966⟩,
   ⟨20, 1232, 1450, 1195, 1476, 961, 974⟩,
   ⟨21, 2119, 1456, 2079, 1458, 989, 975⟩,
   ⟨22, 1752, 1564, 1624, 1456, 968, 972⟩,
   ⟨23, 1394, 1579, 1375, 1588, 968, 968⟩,
   ⟨24, 897, 843, 969, 896, 892, 920⟩,
   ⟨25, 796, 806, 834, 876, 920, 957⟩,
   ⟨26, 791, 791, 779, 844, 911, 963⟩,
   ⟨27, 808, 1474, 837, 1471, 927, 979⟩,
   ⟨28, 1781, 1821, 1752, 1840, 981, 980⟩,
   ⟨29, 1350, 1449, 1316, 1488, 972, 982⟩,
   ⟨30, 1402, 1115, 1435, 1161, 970, 977⟩]

end TTLib.Books.Neuroscience.Aperiodic
