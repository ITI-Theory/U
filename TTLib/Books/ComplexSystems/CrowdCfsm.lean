/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the single file as a collision-free speed model, the record (ISS-176), written by
books/T-Theory/complex-systems/crowd_cfsm.py on 2026-12-14

Juelich BaSiGo single file (DOI 10.34735/ped.2013.7). The reaction time tau measured from the follow lag; l, T, v0 of
V(h) = max(0, min(v0, (h - l)/T)) fitted on the headway tau earlier (millionths; s, m, s, m/s). Per run, in order of
N: N, the ring margin V'(hbar) tau - theta/(4 sin(theta/2)) (millionths; positive: unstable), the observed and the
simulated fraction of walker-frames slower than 0.1 m/s (ten-thousandths), whether the simulation ran away. Registered
in commit f5dd36e0; judged in `CrowdCfsmJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.CrowdCfsm

structure Run where
  n : Nat
  margin : Int
  slowObs : Nat
  slowSim : Nat
  ranAway : Bool
  deriving Repr

def tau : Int := 812500
def l : Int := 331907
def timeGap : Int := 960333
def v0 : Int := 1159576

def runs : List Run :=
  [⟨15, -503674, 125, 0, false⟩,
   ⟨30, 345146, 21, 0, true⟩,
   ⟨47, 345688, 251, 0, true⟩,
   ⟨52, 345756, 3376, 0, true⟩,
   ⟨55, 345789, 3646, 0, true⟩,
   ⟨59, 345824, 3696, 0, true⟩]

end TTLib.Books.ComplexSystems.CrowdCfsm
