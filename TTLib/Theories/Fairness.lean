/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims

/-!
# Fairness impossible by arithmetic (ISS-176, the Law volume)

A risk instrument sorts people into "high" and "low"; afterwards each turns out to have reoffended or not. The four
counts (true and false positives, false and true negatives) give each group its base rate, its positive predictive
value (PPV: of those called high, the share who reoffended), its false negative rate (FNR) and its false positive rate
(FPR: of those who did not reoffend, the share called high).

Chouldechova's identity (Big Data 5 (2017) 153-163, doi 10.1089/big.2016.0047) ties them:
FPR = p/(1-p) x (1-PPV)/PPV x (1-FNR), with p the base rate. Its consequence is the impossibility at the centre of the
COMPAS debate: if two groups have the same PPV and the same FNR, their FPRs stand in the ratio of their base rates'
odds, so different base rates force different false positive rates. Here it is a theorem about counts, true of every
instrument, decided by nothing but arithmetic.
-/

namespace TTLib.Theories.Fairness

/-- One group's four counts. -/
structure Confusion where
  tp : ℕ
  fp : ℕ
  fn : ℕ
  tn : ℕ
  deriving Repr, DecidableEq

variable (c : Confusion)

/-- Reoffended, and did not. -/
def pos : ℕ := c.tp + c.fn
def neg : ℕ := c.fp + c.tn

def fpr : ℚ := (c.fp : ℚ) / (neg c : ℚ)
def ppv : ℚ := (c.tp : ℚ) / ((c.tp : ℚ) + c.fp)
def fnr : ℚ := (c.fn : ℚ) / (pos c : ℚ)
def base : ℚ := (pos c : ℚ) / ((pos c : ℚ) + neg c)

/-- The base rate's odds. -/
def odds : ℚ := (pos c : ℚ) / (neg c : ℚ)

/-- Chouldechova's identity, in odds form: FPR = odds × (1 − PPV)/PPV × (1 − FNR). -/
theorem identity (htp : 0 < c.tp) (hn : 0 < neg c) :
    fpr c = odds c * ((1 - ppv c) / ppv c) * (1 - fnr c) := by
  have hp : (0 : ℚ) < pos c := by unfold pos; exact_mod_cast Nat.add_pos_left htp _
  have hn' : (0 : ℚ) < neg c := by exact_mod_cast hn
  have ht : (0 : ℚ) < c.tp := by exact_mod_cast htp
  have hpos : (pos c : ℚ) = c.tp + c.fn := by unfold pos; push_cast; ring
  unfold fpr odds ppv fnr
  rw [hpos] at hp ⊢
  field_simp
  ring

/-- The odds are the base rate's: p / (1 − p). -/
theorem odds_eq (hn : 0 < neg c) : odds c = base c / (1 - base c) := by
  have hn' : (0 : ℚ) < neg c := by exact_mod_cast hn
  unfold odds base
  have : (pos c : ℚ) + neg c ≠ 0 := by positivity
  have hn0 : (neg c : ℚ) ≠ 0 := hn'.ne'
  field_simp
  rw [add_sub_cancel_left, mul_div_assoc, div_self hn0, mul_one]

/-- The impossibility: equal PPV and equal FNR (short of 1), with some false positives, and equal FPR force equal base
rates. So with different base rates, an instrument equally predictive and equally sensitive in two groups cannot have
equal false positive rates. -/
theorem impossibility (a b : Confusion) (ha : 0 < a.tp) (hb : 0 < b.tp) (hna : 0 < neg a) (hnb : 0 < neg b)
    (hfp : 0 < a.fp) (hppv : ppv a = ppv b) (hfnr : fnr a = fnr b) (hfnr1 : fnr a < 1)
    (hfpr : fpr a = fpr b) : base a = base b := by
  have hK : ((1 - ppv a) / ppv a) * (1 - fnr a) ≠ 0 := by
    have hppv1 : ppv a < 1 := by
      unfold ppv
      have : (0 : ℚ) < a.fp := by exact_mod_cast hfp
      have : (0 : ℚ) < a.tp := by exact_mod_cast ha
      rw [div_lt_one (by positivity)]
      linarith
    have hppv0 : 0 < ppv a := by
      unfold ppv
      have : (0 : ℚ) < a.tp := by exact_mod_cast ha
      positivity
    have : 0 < (1 - ppv a) / ppv a := div_pos (by linarith) hppv0
    exact (mul_pos this (by linarith)).ne'
  have ho : odds a = odds b := by
    rw [identity a ha hna, identity b hb hnb, ← hppv, ← hfnr, mul_assoc, mul_assoc] at hfpr
    exact mul_right_cancel₀ hK hfpr
  have hpa : (0 : ℚ) < neg a := by exact_mod_cast hna
  have hpb : (0 : ℚ) < neg b := by exact_mod_cast hnb
  unfold odds at ho
  unfold base
  rw [div_eq_div_iff hpa.ne' hpb.ne'] at ho
  rw [div_eq_div_iff (by positivity) (by positivity)]
  linarith

def cIdentity : Claim where
  id := "Fairness.chouldechova-identity"
  text := "For any risk instrument and any group with a true positive and a non-reoffender, the false positive rate \
    equals the base rate's odds times (1 - PPV)/PPV times (1 - FNR) (Chouldechova's identity), on the counts exactly."
  statement := ∀ c : Confusion, 0 < c.tp → 0 < neg c → fpr c = odds c * ((1 - ppv c) / ppv c) * (1 - fnr c)

instance : Witness cIdentity := .of fun c h1 h2 => identity c h1 h2

def cImpossibility : Claim where
  id := "Fairness.impossibility"
  text := "If two groups have equal positive predictive value and equal false negative rate (below 1, with some false \
    positives), equal false positive rates force equal base rates: with different base rates, calibration of this \
    kind and equal false positive rates cannot both hold."
  statement := ∀ a b : Confusion, 0 < a.tp → 0 < b.tp → 0 < neg a → 0 < neg b → 0 < a.fp → ppv a = ppv b →
    fnr a = fnr b → fnr a < 1 → fpr a = fpr b → base a = base b

instance : Witness cImpossibility := .of fun a b h1 h2 h3 h4 h5 h6 h7 h8 h9 =>
  impossibility a b h1 h2 h3 h4 h5 h6 h7 h8 h9

def claims : List Claim := [cIdentity, cImpossibility]

end TTLib.Theories.Fairness
