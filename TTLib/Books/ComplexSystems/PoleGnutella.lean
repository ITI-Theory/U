/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the threshold as a pole, its record (ISS-176), written by books/T-Theory/complex-systems/pole_network.py on 2026-12-13

SNAP's p2p-Gnutella08 (links undirected), its largest connected component; bond percolation at T = 0.005 to 0.400, 100 realisations
each. Registered before the data were read (ISSUES.md, ISS-176, commit ff39faf1); judged in `PoleGnutellaJudge`. Thresholds and
shares in ten-thousandths, degrees and clustering in thousandths. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.PoleGnutella

def nodes : Nat := 6299
def edges : Nat := 20776
/-- Mean degree and the clustering coefficient, thousandths. -/
def meanDegree : Nat := 6597
def clusteringCoeff : Nat := 11
/-- 1/lambda_B (the non-backtracking propagator's pole), 1/lambda_A, 1/<k>, the configuration model's threshold. -/
def invLambdaB : Nat := 377
def invLambdaA : Nat := 352
def invMeanDegree : Nat := 1516
def configThreshold : Nat := 600
/-- The simulated threshold: the T of the susceptibility's maximum. -/
def tSim : Nat := 1000
/-- The largest cluster's share at T_sim and at twice it. -/
def giantAt : Nat := 1365
def giantAtTwice : Nat := 4785

end TTLib.Books.ComplexSystems.PoleGnutella
