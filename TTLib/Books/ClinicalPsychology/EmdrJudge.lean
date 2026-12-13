/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ClinicalPsychology.Emdr

/-!
# The Trauma volume: EMDR's working-memory account in the memory network, judged (ISS-176)

Registered before any code (ISSUES.md, ISS-176, commit b5b1f926); the record `Emdr` is written by
books/T-Theory/clinical-psychology/emdr_network.py. Each arm's ten seeds' recall (per cent); the comparisons by sums,
so "20 points below in the mean" is "200 below in the sum".
-/

namespace TTLib.Books.ClinicalPsychology.EmdrJudge

open TTLib Emdr

opaque armsObs : List Arm

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  arms : armsObs = Emdr.arms

def total (as : List Arm) (n : String) : Nat := ((as.find? (·.name == n)).map (·.recall.sum)).getD 0
def drop (as : List Arm) (a b : String) : Nat := total as a - total as b

def cE1 : Claim where
  id := "ClinicalPsychology.e1-load-softens"
  text := "Registered E1, EMDR's working-memory account: twenty recalls under a load leave the over-learned trauma \
    memory at least 20 points less recallable than twenty without. They do not: 100% both ways. A load that moves an \
    ordinary memory does not reach a valley three times as deep."
  statement := ∀ [Recorded], total armsObs "load" + 200 ≤ total armsObs "exposure"
  denial := ∀ [Recorded], ¬ total armsObs "load" + 200 ≤ total armsObs "exposure"

instance : Refutation cE1 := .ofDenial fun {h} => by rw [h.arms]; decide

def cE2 : Claim where
  id := "ClinicalPsychology.e2-dose"
  text := "Registered E2: recall falls with the load (0, 0.5, 1). It does not move."
  statement := ∀ [Recorded], total armsObs "half" < total armsObs "exposure" ∧ total armsObs "load" < total armsObs "half"
  denial := ∀ [Recorded], ¬ (total armsObs "half" < total armsObs "exposure" ∧ total armsObs "load" < total armsObs "half")

instance : Refutation cE2 := .ofDenial fun {h} => by rw [h.arms]; decide

def cE3 : Claim where
  id := "ClinicalPsychology.e3-not-trauma-specific"
  text := "Registered E3: an ordinary memory under the same load softens (recall at least 20 points below the trauma \
    memory's exposure alone). It does, completely: 0%. The account is not specific to trauma; here it erases what is \
    shallow and leaves what is deep."
  statement := ∀ [Recorded], total armsObs "neutral" + 200 ≤ total armsObs "exposure"

instance : Witness cE3 := .of fun {h} => by rw [h.arms]; decide

def cP1 : Claim where
  id := "ClinicalPsychology.p1-preverbal"
  text := "Registered P1: the pre-verbal memory's drop under load is at least half the worded one's. True only \
    vacuously: neither dropped."
  statement := ∀ [Recorded], drop armsObs "exposure" "load" ≤ 2 * drop armsObs "preverbalExposure" "preverbalLoad"

instance : Witness cP1 := .of fun {h} => by rw [h.arms]; decide

def cC1 : Claim where
  id := "ClinicalPsychology.c1-cptsd-heat"
  text := "Registered C1: under load the hot (C-PTSD) arm drops at least as much as the cold. True only vacuously: \
    neither dropped."
  statement := ∀ [Recorded], drop armsObs "exposure" "load" ≤ drop armsObs "hotExposure" "hotLoad"

instance : Witness cC1 := .of fun {h} => by rw [h.arms]; decide

def cD1 : Claim where
  id := "ClinicalPsychology.d1-dbr"
  text := "Registered D1: softening the orienting units before recall (Deep Brain Reorienting's lever) leaves the \
    memory less recallable than exposure alone. It does not: 100% both ways."
  statement := ∀ [Recorded], total armsObs "dbr" < total armsObs "exposure"
  denial := ∀ [Recorded], ¬ total armsObs "dbr" < total armsObs "exposure"

instance : Refutation cD1 := .ofDenial fun {h} => by rw [h.arms]; decide

def claims : List Claim := [cE1, cE2, cE3, cP1, cC1, cD1]

end TTLib.Books.ClinicalPsychology.EmdrJudge
