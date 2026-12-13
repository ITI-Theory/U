/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.PoleMP

/-!
# Complex Systems: the propagator, not the pole, judged (ISS-176)

Registered after the Oregon verdict and because of it, before any code (ISSUES.md, ISS-176, commits ad9b6799 and
25ca2265); the record `PoleMP` is written by pole_mp.py. M1: message passing within 0.05 of the simulated giant share
at T_sim and 2 T_sim on all three networks. M2: closer than the configuration model at five of the six points or more.
M3, a check: message passing gives no outbreak (below 0.001) at 0.9/lambda_B.
-/

namespace TTLib.Books.ComplexSystems.PoleMPJudge

open TTLib PoleMP

opaque netsObs : List Net

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  nets : netsObs = PoleMP.nets

theorem three_nets : PoleMP.nets.map (·.name) = ["grqc", "gnutella", "oregon"] := rfl

def dist (a b : Nat) : Nat := if a ≥ b then a - b else b - a

/-- Both points within `tol` ten-thousandths. -/
def near (tol : Nat) (n : Net) : Bool := dist n.mpAt n.simAt ≤ tol && dist n.mpTwice n.simTwice ≤ tol

/-- How many of the six points message passing wins over the configuration model. -/
def wins (ns : List Net) : Nat :=
  (ns.map fun n => (if dist n.mpAt n.simAt < dist n.cmAt n.simAt then 1 else 0) +
    (if dist n.mpTwice n.simTwice < dist n.cmTwice n.simTwice then 1 else 0)).sum

def cM1 : Claim where
  id := "ComplexSystems.m1-message-passing-sizes"
  text := "Registered M1: Karrer, Newman and Zdeborova's message passing, the whole non-backtracking propagator, gives \
    the outbreak's size within 0.05 at T_sim and twice it on all three networks. It does not: on the clustered \
    collaboration network it is 0.194 against 0.123, and 0.506 against 0.452."
  statement := ∀ [Recorded], netsObs.all (near 500) = true
  denial := ∀ [Recorded], ¬ netsObs.all (near 500) = true

instance : Refutation cM1 := .ofDenial fun {h} => by rw [h.nets]; decide

def cM2 : Claim where
  id := "ComplexSystems.m2-message-passing-beats-degrees"
  text := "Registered M2: message passing is closer to the simulated outbreak than the configuration model, which \
    knows only the degrees, at five of the six points or more. It is closer at all six."
  statement := ∀ [Recorded], 5 ≤ wins netsObs

instance : Witness cM2 := .of fun {h} => by rw [h.nets]; decide

def cM3 : Claim where
  id := "ComplexSystems.m3-no-outbreak-below-pole"
  text := "Registered M3, a check: below the first pole, at 0.9/lambda_B, message passing gives no outbreak (a share \
    under 0.001) on all three networks: the first pole is where the propagator's outbreak begins."
  statement := ∀ [Recorded], netsObs.all (fun n => decide (n.mpBelow < 1000)) = true

instance : Witness cM3 := .of fun {h} => by rw [h.nets]; decide

def cTreeLike : Claim where
  id := "ComplexSystems.message-passing-unclustered"
  text := "What holds (not registered as such): on the two networks with less clustering, the peer-to-peer and the \
    router graphs, message passing gives the simulated outbreak to within 0.003 at both points (0.137 against \
    0.1365, 0.478 against 0.4785; 0.012 against 0.014, 0.0628 against 0.0623), although the first pole was 2.7 times \
    off on one of them. The pole marks where the outbreak can begin; the propagator gives how large it is."
  statement := ∀ [Recorded], (netsObs.drop 1).all (near 30) = true

instance : Witness cTreeLike := .of fun {h} => by rw [h.nets]; decide

def claims : List Claim := [cM1, cM2, cM3, cTreeLike]

end TTLib.Books.ComplexSystems.PoleMPJudge
