/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: stop-and-go in a single file, its record (ISS-176), written by books/T-Theory/complex-systems/crowd_singlefile.py on 2026-12-13

Juelich BaSiGo single-file experiment (DOI 10.34735/ped.2013.7): six runs of walkers on an oval ring of centre length
26.5 m. The even flow V(h) = v0 (tanh((h - hc)/w) + tanh(hc/w)) and the relaxation rate a fitted on all runs pooled, each
weighted equally (millionths; m, m/s, 1/s). Per run, in order of N: the file's run number, N, frames used, frames where
the walkers' order along the ring changed, the mean headway 26.5/N (mm), the linear margin 2 V'(hbar) cos^2(pi/N) - a
(millionths; unstable iff positive), the shares of walker-frames slower than 0.1 m/s and faster than 0.3 m/s, observed
then simulated (ten-thousandths), the simulation's smallest headway (ten-thousandths of a metre). Registered before any
analysis code (ISSUES.md, ISS-176, commit 38c19bfd); judged in `CrowdJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.Crowd

/-- The fitted even flow: v0, hc, w, a (millionths). -/
structure Fit where
  v0 : Int
  hc : Int
  w : Int
  a : Int
  deriving Repr, Inhabited

/-- One run. -/
structure Run where
  file : Nat
  n : Nat
  frames : Nat
  orderChanges : Nat
  hbar : Nat
  margin : Int
  slow : Nat
  fast : Nat
  simSlow : Nat
  simFast : Nat
  simMinHeadway : Int
  deriving Repr, Inhabited

def fit : Fit := ⟨598794, 876100, 436401, -79990⟩

def runs : List Run :=
  [⟨1, 15, 325, 0, 1767, 251470, 125, 9565, 4667, 5333, -330981898925864⟩,
   ⟨2, 30, 625, 0, 883, 2793497, 21, 9943, 5000, 5000, -2059128637746486⟩,
   ⟨3, 47, 1225, 0, 564, 1781527, 251, 3053, 4894, 5106, -1514589286439268⟩,
   ⟨5, 52, 1345, 0, 510, 1528637, 3376, 51, 5000, 5000, -1349013624188500⟩,
   ⟨4, 55, 2325, 4, 482, 1405208, 3646, 135, 4909, 5091, -1259931393094082⟩,
   ⟨6, 59, 1645, 0, 449, 1267549, 3696, 20, 5085, 4915, -1152974966490228⟩]

end TTLib.Books.ComplexSystems.Crowd
