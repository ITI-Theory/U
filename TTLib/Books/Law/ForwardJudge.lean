/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.Law.SentencingJudge
import TTLib.Books.Law.Forward

/-!
# Law: the US table against the forward-looking socket, judged (ISS-176, F1-F3)

Registered in commit ab851691 before the data were downloaded (category VI's rate seen in a search snippet first,
disclosed); the record `Forward` is written by books/T-Theory/law/forward.py, blind. The forward-looking bound
(`TTLib.Theories.ForwardLooking.RiskWeighted`) at an offence level: the worst record's minimum over the first offender's
is at most category VI's rearrest rate over category I's.
-/

namespace TTLib.Books.Law.ForwardJudge

open TTLib Sentencing

opaque rearrestObs : List (Nat × Nat)

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  rearrest : rearrestObs = Forward.rearrest

def rate (d : List (Nat × Nat)) (k : Nat) : ℚ := let (n, r) := d.getD k (1, 0); (r : ℚ) / n

def f1 (d : List (Nat × Nat)) : Bool := (List.range 5).all fun k => decide (rate d k < rate d (k + 1))

/-- At offence level `lv`, the table's VI/I minimum ratio is at most the rearrest ratio VI/I. -/
def bounded (t : List Level) (d : List (Nat × Nat)) (lv : Nat) : Bool :=
  decide (((SentencingJudge.cell t lv 5).lo : ℚ) * rate d 0 ≤ ((SentencingJudge.cell t lv 0).lo : ℚ) * rate d 5)

def f2 (t : List Level) (d : List (Nat × Nat)) : Bool := bounded t d 15

def f3 (t : List Level) (d : List (Nat × Nat)) : Bool :=
  decide (((SentencingJudge.cell t 38 5).lo : ℚ) * rate d 0 < ((SentencingJudge.cell t 38 0).lo : ℚ) * rate d 5)

/-- Levels 1-43 at which the table weighs record above the risk it predicts. -/
def over (t : List Level) (d : List (Nat × Nat)) : List Nat :=
  (List.range 43).map (· + 1) |>.filter fun lv => !bounded t d lv && decide (0 < (SentencingJudge.cell t lv 0).lo)

def cF1 : Claim where
  id := "Law.f1-rearrest-rises"
  text := "Registered F1 (a check): among federal offenders released in 2005, the eight-year rearrest rate rises with \
    every criminal history category, from 33.8 per cent in I to 80.1 in VI."
  statement := ∀ [Recorded], f1 rearrestObs = true

instance : Witness cF1 := .of fun {h} => by rw [h.rearrest]; decide +kernel

def cF2 : Claim where
  id := "Law.f2-forward-bounded-at-15"
  text := "Registered F2, the risky one: at offence level 15, where desert's verdict was worst, the US table's worst \
    record weighs no more than it predicts: its minimum over the first offender's (2.28) is at most the rearrest ratio \
    of category VI to I (2.37)."
  statement := ∀ [Recorded] [SentencingJudge.Recorded], f2 SentencingJudge.tableObs rearrestObs = true

instance : Witness cF2 := .of fun {h} {g} => by rw [h.rearrest, g.table]; decide +kernel

def cF3 : Claim where
  id := "Law.f3-forward-under-at-top"
  text := "Registered F3: at offence level 38 the US table weighs the worst record below what it predicts (1.53 \
    against 2.37)."
  statement := ∀ [Recorded] [SentencingJudge.Recorded], f3 SentencingJudge.tableObs rearrestObs = true

instance : Witness cF3 := .of fun {h} {g} => by rw [h.rearrest, g.table]; decide +kernel

/-- Diagnostic after the verdicts (not registered): the levels where the table weighs record above its predicted risk,
among those where a first offender's minimum is above zero, are 9 to 14. -/
theorem over_levels : over Sentencing.table Forward.rearrest = [9, 10, 11, 12, 13, 14] := by decide +kernel

def claims : List Claim := [cF1, cF2, cF3]

end TTLib.Books.Law.ForwardJudge
