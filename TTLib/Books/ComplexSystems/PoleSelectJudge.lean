/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.PoleSelect
import TTLib.Books.ComplexSystems.Pole
import TTLib.Books.ComplexSystems.PoleGnutella

/-!
# Complex Systems: the pole selection rule, judged (ISS-176)

Registered before any eigenvector beyond the first was computed, the rule proposed after both thresholds were seen
(ISSUES.md, ISS-176, commit 2d83d02d); the record `PoleSelect` is written by
books/T-Theory/complex-systems/pole_selection.py; the simulated thresholds are the records `Pole` and `PoleGnutella`.

S1: on both networks the simulated threshold within 20% of 1/lambda_s, the first real non-backtracking pole whose
mode's participation is at least 0.05 N. S2: on both, 1/lambda_s closer to it than the first pole 1/lambda_B.
-/

namespace TTLib.Books.ComplexSystems.PoleSelectJudge

open TTLib PoleSelect

opaque netsObs : List Net
opaque tGrqc : Nat
opaque tGnut : Nat

/-- The records, as the scripts wrote them. -/
class Recorded : Prop where
  nets : netsObs = PoleSelect.nets
  grqc : tGrqc = Pole.tSim
  gnut : tGnut = PoleGnutella.tSim

theorem order : PoleSelect.nets.map (·.name) = ["grqc", "gnutella"] := rfl

def within (t s : Nat) : Bool := 0 < s && 4 * s ≤ 5 * t && 5 * t ≤ 6 * s
def closer (t s b : Nat) : Bool := (if t ≥ s then t - s else s - t) < (if t ≥ b then t - b else b - t)

def pick (l : List Net) (name : String) : Net := (l.find? (·.name == name)).getD default

def cS1 : Claim where
  id := "ComplexSystems.s1-spanning-pole"
  text := "Registered S1 (the selection rule, proposed after the thresholds were seen): on both real networks the \
    outbreak threshold lies within 20% of the first pole whose mode spans at least 5% of the network: 0.124 against \
    0.140 on the collaboration network, 0.120 against 0.100 on the peer-to-peer one."
  statement := ∀ [Recorded], within tGrqc (pick netsObs "grqc").spanning = true ∧
    within tGnut (pick netsObs "gnutella").spanning = true
  denial := ∀ [Recorded], ¬ (within tGrqc (pick netsObs "grqc").spanning = true ∧
    within tGnut (pick netsObs "gnutella").spanning = true)

instance : Witness cS1 := .of fun {h} => by rw [h.nets, h.grqc, h.gnut]; decide

def cS2 : Claim where
  id := "ComplexSystems.s2-spanning-beats-first"
  text := "Registered S2: on both networks the spanning pole is closer to the threshold than the first pole."
  statement := ∀ [Recorded], closer tGrqc (pick netsObs "grqc").spanning (pick netsObs "grqc").first = true ∧
    closer tGnut (pick netsObs "gnutella").spanning (pick netsObs "gnutella").first = true
  denial := ∀ [Recorded], ¬ (closer tGrqc (pick netsObs "grqc").spanning (pick netsObs "grqc").first = true ∧
    closer tGnut (pick netsObs "gnutella").spanning (pick netsObs "gnutella").first = true)

instance : Witness cS2 := .of fun {h} => by rw [h.nets, h.grqc, h.gnut]; decide

def cMargin : Claim where
  id := "ComplexSystems.spanning-margin"
  text := "What holds, and its fragility: on the collaboration network the spanning mode's participation is 208 of \
    4,158, barely over the registered 5% (207.9); a stricter bar would pick a later pole. On the peer-to-peer network \
    it is 1,429 of 6,299, far over."
  statement := ∀ [Recorded], (pick netsObs "grqc").pr = 208 ∧ (pick netsObs "grqc").n = 4158 ∧
    (pick netsObs "gnutella").pr = 1429

instance : Witness cMargin := .of fun {h} => by rw [h.nets]; decide

def claims : List Claim := [cS1, cS2, cMargin]

end TTLib.Books.ComplexSystems.PoleSelectJudge
