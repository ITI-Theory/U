/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the single file with the leader's pull, the record (ISS-176), written by
books/T-Theory/complex-systems/crowd_fvd.py on 2026-12-14

Juelich BaSiGo single file (DOI 10.34735/ped.2013.7), the full velocity difference model fitted pooled: a and lam in
millionths of 1/s. Per run, in order of N: N, the ring margin (millionths; positive: the even flow unstable), the
observed and the simulated fraction of walker-frames slower than 0.1 m/s (ten-thousandths), and whether the simulation
ran away (walkers passing through each other or speeds unbounded; its fraction then 0). Registered in commit d5e44236;
judged in `CrowdFvdJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.CrowdFvd

structure Run where
  n : Nat
  margin : Int
  slowObs : Nat
  slowSim : Nat
  ranAway : Bool
  deriving Repr

def a : Int := -108107
def lam : Int := 315329

def runs : List Run :=
  [⟨15, 23708, 125, 0, true⟩,
   ⟨30, -240459, 21, 0, true⟩,
   ⟨47, -128927, 251, 0, true⟩,
   ⟨52, -101319, 3376, 0, true⟩,
   ⟨55, -87848, 3646, 0, true⟩,
   ⟨59, -72826, 3696, 0, true⟩]

end TTLib.Books.ComplexSystems.CrowdFvd
