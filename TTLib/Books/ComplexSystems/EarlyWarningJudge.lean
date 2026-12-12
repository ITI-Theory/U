/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.EarlyWarning

/-!
# Complex Systems: early warning in the ice, judged (ISS-176)

Registered before anything was computed (ISSUES.md, ISS-176, commit 0b1a367a); the record `EarlyWarning` is written by
books/T-Theory/complex-systems/ews_ngrip.py. If Greenland's abrupt warmings are critical crossings, the record slows
before them: the lag-1 autocorrelation (AR1) of the stadial before each warming rises (Kendall's tau > 0), beyond what
1,000 AR(1) surrogates give by chance (p < 0.05).

E1: before the Holocene, AR1 rises significantly. E2: it does so before at least 7 of the 14 Dansgaard-Oeschger
warmings. E3, sign only: AR1's tau is positive before at least 11 of the 14.
-/

namespace TTLib.Books.ComplexSystems.EarlyWarningJudge

open TTLib EarlyWarning

opaque eventsObs : List Event

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  events : eventsObs = EarlyWarning.events

/-- A significant rise: AR1's tau above zero, its p below 0.05 (thousandths). -/
def Rises (e : Event) : Prop := 0 < e.tau ∧ e.p < 50

instance (e : Event) : Decidable (Rises e) := by unfold Rises; infer_instance

/-- The Dansgaard-Oeschger warmings: the record after the Holocene and GI-1e. -/
def dosOf (l : List Event) : List Event := l.drop 2

def cE1 : Claim where
  id := "ComplexSystems.e1-holocene"
  text := "Registered E1: before the Holocene's onset (11,703 b2k) NGRIP's AR1 rises significantly (Kendall's tau > 0, \
    p < 0.05 against AR(1) surrogates)."
  statement := ∀ [Recorded], ∀ e ∈ eventsObs.head?, Rises e
  denial := ∀ [Recorded], ¬ ∀ e ∈ eventsObs.head?, Rises e

instance : Refutation cE1 := .ofDenial fun {h} => by
  rw [h.events]; decide

def cE2 : Claim where
  id := "ComplexSystems.e2-do"
  text := "Registered E2: AR1 rises significantly before at least 7 of the 14 Dansgaard-Oeschger warmings."
  statement := ∀ [Recorded], 7 ≤ ((dosOf eventsObs).filter fun e => decide (Rises e)).length
  denial := ∀ [Recorded], ¬ 7 ≤ ((dosOf eventsObs).filter fun e => decide (Rises e)).length

instance : Refutation cE2 := .ofDenial fun {h} => by
  rw [h.events]; decide

def cE3 : Claim where
  id := "ComplexSystems.e3-sign"
  text := "Registered E3: AR1's tau is positive before at least 11 of the 14 Dansgaard-Oeschger warmings."
  statement := ∀ [Recorded], 11 ≤ ((dosOf eventsObs).filter fun e => decide (0 < e.tau)).length
  denial := ∀ [Recorded], ¬ 11 ≤ ((dosOf eventsObs).filter fun e => decide (0 < e.tau)).length

instance : Refutation cE3 := .ofDenial fun {h} => by
  rw [h.events]; decide

def cNone : Claim where
  id := "ComplexSystems.e-none"
  text := "What holds: before none of the 16 warmings does AR1 rise significantly; before the Holocene it falls; its \
    tau is positive before 6 of the 14 Dansgaard-Oeschger warmings, as chance gives. The record does not slow: these \
    warmings are not seen as critical crossings."
  statement := ∀ [Recorded], (eventsObs.filter fun e => decide (Rises e)).length = 0 ∧
    (∀ e ∈ eventsObs.head?, e.tau < 0) ∧
    ((dosOf eventsObs).filter fun e => decide (0 < e.tau)).length = 6

instance : Witness cNone := .of fun {h} => by
  rw [h.events]; decide

def claims : List Claim := [cE1, cE2, cE3, cNone]

end TTLib.Books.ComplexSystems.EarlyWarningJudge
