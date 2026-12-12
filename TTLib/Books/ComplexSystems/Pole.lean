/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the threshold as a pole, its record (ISS-176), written by books/T-Theory/complex-systems/pole_network.py on 2026-12-12

SNAP's ca-GrQc, its largest connected component; bond percolation at T = 0.005 to 0.400, 100 realisations
each. Registered before the data were read (ISSUES.md, ISS-176, commit 2759377a); judged in `PoleJudge`. Thresholds and
shares in ten-thousandths, degrees and clustering in thousandths. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.Pole

def nodes : Nat := 4158
def edges : Nat := 13422
/-- Mean degree and the clustering coefficient, thousandths. -/
def meanDegree : Nat := 6456
def clusteringCoeff : Nat := 557
/-- 1/lambda_B (the non-backtracking propagator's pole), 1/lambda_A, 1/<k>, the configuration model's threshold. -/
def invLambdaB : Nat := 225
def invLambdaA : Nat := 219
def invMeanDegree : Nat := 1549
def configThreshold : Nat := 589
/-- The simulated threshold: the T of the susceptibility's maximum. -/
def tSim : Nat := 1400
/-- The largest cluster's share at T_sim and at twice it. -/
def giantAt : Nat := 1234
def giantAtTwice : Nat := 4522

end TTLib.Books.ComplexSystems.Pole
