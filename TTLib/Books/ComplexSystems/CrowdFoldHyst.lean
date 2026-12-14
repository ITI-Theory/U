/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the single file's fold, the record (ISS-176), written by
books/T-Theory/complex-systems/crowd_fold.py on 2026-12-14

A delayed two-gap model with a body's stop at d = 0.4375 m (the median gap of standing walkers, N = 52-59), tau =
0.8125 s, A1's pooled fit, v0 = 1.1616 m/s. Per ring: N; after a small kick, the fraction of walker-frames slower than
0.1 m/s in the last 100 s (ten-thousandths) and whether it ran away; the same after a large kick. Registered in commit
9a789cfc (stop and restart, d_go 0.4457 m: registered in commit 18a7d288); judged in `CrowdFoldJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.CrowdFoldHyst

structure Ring where
  n : Nat
  slowSmall : Nat
  awaySmall : Bool
  slowLarge : Nat
  awayLarge : Bool
  deriving Repr

def dMicro : Int := 437536

def rings : List Ring :=
  [⟨15, 0, false, 0, true⟩,
   ⟨30, 0, false, 0, true⟩,
   ⟨47, 0, false, 7195, false⟩,
   ⟨52, 0, false, 7941, false⟩,
   ⟨55, 0, false, 8279, false⟩,
   ⟨59, 0, false, 8626, false⟩]

end TTLib.Books.ComplexSystems.CrowdFoldHyst
