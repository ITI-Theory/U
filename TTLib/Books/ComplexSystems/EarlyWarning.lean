/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: early warning's record (ISS-176), written by books/T-Theory/complex-systems/ews_ngrip.py on 2026-12-12

NGRIP d18O, 20-year resolution, GICC05 (NOAA); the stadials before Greenland's warmings, dated by Rasmussen et al. 2014,
Table 2, the last 2 points before each onset dropped. Registered before anything was computed (ISSUES.md, ISS-176,
commit 0b1a367a); judged in `EarlyWarningJudge`. Kendall's tau and the p-value in thousandths. Deviation, stated: GI-9 gives 29 points, one short of the registered 30 (the registration's count took the stadial's end points inclusively); kept, as the registration lists it, so that E2 and E3 keep their 14. Generated: do not
edit.
-/

namespace TTLib.Books.ComplexSystems.EarlyWarning

/-- One warming: its name, the stadial's points, AR1's Kendall tau, its p from 1000 AR(1) surrogates, and
    variance's tau (reported, not judged); tau and p in thousandths. -/
structure Event where
  name : String
  points : Nat
  tau : Int
  p : Nat
  varTau : Int
  deriving Repr, Inhabited

/-- The Holocene's onset, GI-1e (reported), then the 14 Dansgaard-Oeschger warmings. -/
def events : List Event :=
  [⟨"Holocene", 57, -485, 769, 389⟩,
   ⟨"GI-1e", 137, 156, 424, 535⟩,
   ⟨"GI-2.2", 207, -597, 862, -593⟩,
   ⟨"GI-3", 38, 32, 491, -589⟩,
   ⟨"GI-4", 82, -617, 885, 619⟩,
   ⟨"GI-5.1", 57, -16, 527, 85⟩,
   ⟨"GI-5.2", 40, -152, 594, 343⟩,
   ⟨"GI-6", 47, -693, 915, -20⟩,
   ⟨"GI-7c", 52, 647, 110, 123⟩,
   ⟨"GI-8c", 81, -368, 684, 268⟩,
   ⟨"GI-9", 29, 50, 458, -983⟩,
   ⟨"GI-10", 36, 228, 379, 626⟩,
   ⟨"GI-11", 44, 249, 356, -715⟩,
   ⟨"GI-12c", 71, 207, 394, -225⟩,
   ⟨"GI-14e", 31, -456, 756, -603⟩,
   ⟨"GI-15.2", 32, -221, 602, 44⟩]

def holocene : Event := events.head!
def dos : List Event := events.drop 2

end TTLib.Books.ComplexSystems.EarlyWarning
