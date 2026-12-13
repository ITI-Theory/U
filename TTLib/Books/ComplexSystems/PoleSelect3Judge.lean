/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.PoleSelect3
import TTLib.Books.ComplexSystems.PoleOregon

/-!
# Complex Systems: the selection rule on a third network, judged (ISS-176)

Registered before the data were downloaded, the bar fixed in advance (ISSUES.md, ISS-176, commit fd61e226); the records
`PoleSelect3` and `PoleOregon` are written by pole_selection.py and pole_network.py with the argument oregon: SNAP's
oregon1_010331, the Internet's autonomous systems.

S3: T_sim within 20% of 1/lambda_s, the first pole whose mode spans 5% of the network. S4: 1/lambda_s closer to T_sim
than the first pole.
-/

namespace TTLib.Books.ComplexSystems.PoleSelect3Judge

open TTLib PoleSelect3

opaque netObs : Net
opaque tObs : Nat

/-- The records, as the scripts wrote them. -/
class Recorded : Prop where
  net : netObs = (PoleSelect3.nets.headD default)
  t : tObs = PoleOregon.tSim

theorem one_net : PoleSelect3.nets.map (·.name) = ["oregon"] := rfl

def within (t s : Nat) : Bool := 0 < s && 4 * s ≤ 5 * t && 5 * t ≤ 6 * s
def dist (a b : Nat) : Nat := if a ≥ b then a - b else b - a

def cS3 : Claim where
  id := "ComplexSystems.s3-spanning-pole-third"
  text := "Registered S3 (the selection rule's real test, the bar fixed in advance): on the Internet's autonomous-system \
    graph the outbreak threshold lies within 20% of the first pole whose mode spans 5% of the network. It does not: \
    the spanning pole is at 0.164, the threshold at 0.025."
  statement := ∀ [Recorded], within tObs netObs.spanning = true
  denial := ∀ [Recorded], ¬ within tObs netObs.spanning = true

instance : Refutation cS3 := .ofDenial fun {h} => by rw [h.net, h.t]; decide

def cS4 : Claim where
  id := "ComplexSystems.s4-spanning-beats-first-third"
  text := "Registered S4: there, the spanning pole is closer to the threshold than the first pole. It is not: the first \
    pole, 0.0216, is the closer by far."
  statement := ∀ [Recorded], dist tObs netObs.spanning < dist tObs netObs.first
  denial := ∀ [Recorded], ¬ dist tObs netObs.spanning < dist tObs netObs.first

instance : Refutation cS4 := .ofDenial fun {h} => by rw [h.net, h.t]; decide

def cFirstHere : Claim where
  id := "ComplexSystems.first-pole-oregon"
  text := "What holds: on the autonomous-system graph the first pole (0.0216) lies within 20% of the threshold (0.025, \
    measured on a grid of 0.005), although its mode is localised (participation 59 of 10,670): neither the first pole \
    nor the first spanning one is the threshold on every network tried."
  statement := ∀ [Recorded], within tObs netObs.first = true ∧ netObs.n = 10670

instance : Witness cFirstHere := .of fun {h} => by rw [h.net, h.t]; decide

def claims : List Claim := [cS3, cS4, cFirstHere]

end TTLib.Books.ComplexSystems.PoleSelect3Judge
