/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the threshold as a pole, its record (ISS-176), written by books/T-Theory/complex-systems/pole_network.py on 2026-12-13

SNAP's oregon1_010331 (links undirected), its largest connected component; bond percolation at T = 0.005 to 0.400, 100 realisations
each. Registered before the data were read (ISSUES.md, ISS-176, commit fd61e226); judged in `PoleOregonJudge`. Thresholds and
shares in ten-thousandths, degrees and clustering in thousandths. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.PoleOregon

def nodes : Nat := 10670
def edges : Nat := 22002
/-- Mean degree and the clustering coefficient, thousandths. -/
def meanDegree : Nat := 4124
def clusteringCoeff : Nat := 297
/-- 1/lambda_B (the non-backtracking propagator's pole), 1/lambda_A, 1/<k>, the configuration model's threshold. -/
def invLambdaB : Nat := 216
def invLambdaA : Nat := 170
def invMeanDegree : Nat := 2425
def configThreshold : Nat := 40
/-- The simulated threshold: the T of the susceptibility's maximum. -/
def tSim : Nat := 250
/-- The largest cluster's share at T_sim and at twice it. -/
def giantAt : Nat := 143
def giantAtTwice : Nat := 623

end TTLib.Books.ComplexSystems.PoleOregon
