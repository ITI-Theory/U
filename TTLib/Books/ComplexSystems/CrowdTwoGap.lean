/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the two-gap delayed model's ring stability, the record (ISS-176), written by
books/T-Theory/complex-systems/crowd_twogap.py on 2026-12-14

Per ring N: the worst margin over modes, |A_k| tau - (pi/2 - |arg(-A_k)|) (millionths; positive: unstable), with A1's
pooled coefficients and with the run's own. tau = 0.8125 s. Registered in commit 5b9dca76; judged in
`CrowdTwoGapJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.CrowdTwoGap

structure Ring where
  n : Nat
  pooled : Int
  own : Int
  deriving Repr

def rings : List Ring :=
  [⟨30, -34431, -124271⟩,
   ⟨47, -21524, -79669⟩,
   ⟨52, -19403, -79582⟩,
   ⟨55, -18321, -64270⟩,
   ⟨59, -17055, -66838⟩]

end TTLib.Books.ComplexSystems.CrowdTwoGap
