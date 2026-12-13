/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the memory in the body's slow rhythm, its record (ISS-176), written by books/T-Theory/neuroscience/hrv_linewidth.py on 2026-12-13

PhysioNet Fantasia, 40 records (f1y01-f2y10 young, then f1o01-f2o10 elderly), two hours at rest. Per record: its
number, elderly (1) or young (0), whether the LF line (0.02-0.15 Hz) was found, whether the Lorentzian fitted better
than the Gaussian, the line's centre (ten-thousandths of a hertz), its FWHM (micro-hertz), tau_m = 1/(pi FWHM)
(milliseconds), the share of RR intervals kept (thousandths). Registered before any code was written (ISSUES.md,
ISS-176, commit 12c424b2); judged in `SlowLineJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.SlowLine

/-- One record. -/
structure Rec where
  n : Nat
  elderly : Nat
  peak : Bool
  lorentzBetter : Bool
  centre : Nat
  fwhm : Nat
  tau : Nat
  kept : Nat
  deriving Repr, Inhabited

def recs : List Rec :=
  [⟨1, 0, true, true, 926, 148238, 2147, 964⟩,
   ⟨2, 0, true, true, 769, 94815, 3357, 977⟩,
   ⟨3, 0, true, true, 923, 53209, 5982, 999⟩,
   ⟨4, 0, true, true, 756, 92987, 3423, 991⟩,
   ⟨5, 0, true, true, 867, 9937, 32034, 993⟩,
   ⟨6, 0, true, true, 852, 63688, 4998, 994⟩,
   ⟨7, 0, false, false, 400, 52774, 6032, 946⟩,
   ⟨8, 0, true, false, 1111, 78393, 4060, 997⟩,
   ⟨9, 0, false, true, 400, 97552, 3263, 997⟩,
   ⟨10, 0, true, false, 916, 78454, 4057, 976⟩,
   ⟨11, 0, true, false, 988, 47618, 6685, 985⟩,
   ⟨12, 0, false, false, 407, 4000, 79577, 979⟩,
   ⟨13, 0, false, false, 400, 19347, 16453, 992⟩,
   ⟨14, 0, false, false, 750, 25252, 12605, 993⟩,
   ⟨15, 0, true, true, 1019, 29597, 10755, 992⟩,
   ⟨16, 0, true, true, 820, 58043, 5484, 993⟩,
   ⟨17, 0, true, true, 1019, 115527, 2755, 976⟩,
   ⟨18, 0, true, false, 984, 62094, 5126, 963⟩,
   ⟨19, 0, true, true, 710, 53634, 5935, 857⟩,
   ⟨20, 0, true, false, 687, 55244, 5762, 977⟩,
   ⟨21, 1, false, false, 400, 25216, 12624, 1000⟩,
   ⟨22, 1, false, false, 400, 12205, 26081, 996⟩,
   ⟨23, 1, true, true, 556, 75207, 4232, 997⟩,
   ⟨24, 1, false, true, 400, 65164, 4885, 997⟩,
   ⟨25, 1, false, false, 452, 15512, 20520, 999⟩,
   ⟨26, 1, false, true, 400, 20446, 15568, 998⟩,
   ⟨27, 1, false, false, 771, 36304, 8768, 984⟩,
   ⟨28, 1, false, false, 619, 4000, 79577, 997⟩,
   ⟨29, 1, true, true, 400, 90148, 3531, 960⟩,
   ⟨30, 1, false, true, 457, 4000, 79577, 1000⟩,
   ⟨31, 1, true, false, 766, 55467, 5739, 973⟩,
   ⟨32, 1, true, true, 687, 71067, 4479, 993⟩,
   ⟨33, 1, false, false, 424, 12475, 25516, 990⟩,
   ⟨34, 1, true, true, 400, 89149, 3571, 992⟩,
   ⟨35, 1, true, false, 400, 26384, 12064, 983⟩,
   ⟨36, 1, true, true, 637, 64631, 4925, 988⟩,
   ⟨37, 1, false, false, 633, 9668, 32923, 991⟩,
   ⟨38, 1, false, false, 585, 9584, 33212, 794⟩,
   ⟨39, 1, true, true, 400, 33477, 9508, 987⟩,
   ⟨40, 1, false, false, 753, 5733, 55523, 985⟩]

end TTLib.Books.Neuroscience.SlowLine
