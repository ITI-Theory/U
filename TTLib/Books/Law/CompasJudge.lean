/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Law.Compas

/-!
# Law: COMPAS against the impossibility, judged (ISS-176, G1-G2, V1-V4)

Registered in commit ae381c20 before the download; the record `Compas` is written by books/T-Theory/law/compas.py,
blind (row counts printed, the rates after these verdicts). G1 and G2 are checks on the general file, whose figures were
known; V1-V4 are the predictions, on the violent file.
-/

namespace TTLib.Books.Law.CompasJudge

open TTLib Theories.Fairness Compas

opaque cellsObs : List Cell

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  cells : cellsObs = Compas.cells

def find (cs : List Cell) (f g : String) : Cell :=
  (cs.find? fun c => c.file == f && c.group == g).getD ⟨f, g, ⟨0, 0, 0, 0⟩, []⟩

def counts (cs : List Cell) (f g : String) : Confusion := (find cs f g).counts

def identityHolds (c : Confusion) : Bool := decide (fpr c = odds c * ((1 - ppv c) / ppv c) * (1 - fnr c))

def g1 (cs : List Cell) : Bool := identityHolds (counts cs "general" "black") && identityHolds (counts cs "general" "white")

def g2 (cs : List Cell) : Bool := decide (fpr (counts cs "general" "white") + 3 / 20 < fpr (counts cs "general" "black"))

def v1 (cs : List Cell) : Bool := decide (fpr (counts cs "violent" "white") + 1 / 10 < fpr (counts cs "violent" "black"))

def v2 (cs : List Cell) : Bool :=
  decide (|ppv (counts cs "violent" "black") - ppv (counts cs "violent" "white")| < 1 / 20)

def v3 (cs : List Cell) : Bool :=
  decide (1 / 20 < |base (counts cs "violent" "black") - base (counts cs "violent" "white")|)

/-- The deciles with at least 20 people in both groups, and of them those where the two groups' reoffence rates differ
by at most 1/10. -/
def deciles (cs : List Cell) : List ((Nat × Nat) × (Nat × Nat)) :=
  ((find cs "violent" "black").deciles.zip (find cs "violent" "white").deciles).filter
    fun ((nb, _), (nw, _)) => 20 ≤ nb && 20 ≤ nw

def agrees (d : (Nat × Nat) × (Nat × Nat)) : Bool :=
  let ((nb, rb), (nw, rw)) := d
  decide (|(rb : ℚ) / nb - (rw : ℚ) / nw| ≤ 1 / 10)

def v4 (cs : List Cell) : Bool := decide (8 ≤ ((deciles cs).filter agrees).length)

def cG1 : Claim where
  id := "Law.g1-compas-identity"
  text := "Registered G1 (a check): on ProPublica's general COMPAS file, Chouldechova's identity holds exactly on each \
    group's counts."
  statement := ∀ [Recorded], g1 cellsObs = true

instance : Witness cG1 := .of fun {h} => by rw [h.cells]; decide +kernel

def cG2 : Claim where
  id := "Law.g2-compas-fpr-gap"
  text := "Registered G2 (a check, the figures known): on the general score the false positive rate of Black \
    defendants exceeds that of White defendants by more than 0.15 (0.42 against 0.22)."
  statement := ∀ [Recorded], g2 cellsObs = true

instance : Witness cG2 := .of fun {h} => by rw [h.cells]; decide +kernel

def cV1 : Claim where
  id := "Law.v1-violent-fpr-gap"
  text := "Registered V1: on the violent score the false positive rate of Black defendants exceeds that of White \
    defendants by more than 0.10 (0.31 against 0.15)."
  statement := ∀ [Recorded], v1 cellsObs = true

instance : Witness cV1 := .of fun {h} => by rw [h.cells]; decide +kernel

def cV2 : Claim where
  id := "Law.v2-violent-ppv-close"
  text := "Registered V2: on the violent score the two groups' positive predictive values differ by less than 0.05. \
    Refuted: 0.35 against 0.24, higher for Black defendants."
  statement := ∀ [Recorded], v2 cellsObs = true
  denial := ∀ [Recorded], ¬ v2 cellsObs = true

instance : Refutation cV2 := .ofDenial fun {h} => by rw [h.cells]; decide +kernel

def cV3 : Claim where
  id := "Law.v3-violent-base-rates"
  text := "Registered V3: the two groups' two-year violent re-arrest rates differ by more than 0.05 (0.21 against 0.12)."
  statement := ∀ [Recorded], v3 cellsObs = true

instance : Witness cV3 := .of fun {h} => by rw [h.cells]; decide +kernel

def cV4 : Claim where
  id := "Law.v4-violent-calibrated"
  text := "Registered V4: calibration by decile: in at least 8 deciles of the violent score the two groups' re-arrest \
    rates differ by at most 0.10 (8 of the 9 deciles with 20 people in each group; decile 10 excluded)."
  statement := ∀ [Recorded], v4 cellsObs = true ∧ (deciles cellsObs).length = 9

instance : Witness cV4 := .of fun {h} => by rw [h.cells]; decide +kernel

def claims : List Claim := [cG1, cG2, cV1, cV2, cV3, cV4]

end TTLib.Books.Law.CompasJudge
