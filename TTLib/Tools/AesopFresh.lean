/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.Shapes

/-! The twelve fresh obligations of AG1-AG2 (ISS-176; registered in commit c3109b6e), each tried with the
frozen rule set and bare; written by books/T-Theory/computer-science/aesop_fresh.py. A failed attempt falls
back to `sorry`, so this file always compiles and its `sorry` warnings are the misses. -/

open TTLib TTLib.Shapes TTLib.Theories TTLib.Theories.Shapes

example (K d : ℝ) : (locking K).margin d < 0 ↔ d < (locking K).critical := by first | (aesop (rule_sets := [Shapes]); done) | sorry
example (K d : ℝ) : 0 < (locking K).margin d ↔ (locking K).critical < d := by first | (aesop (rule_sets := [Shapes]); done) | sorry
example (a c2 v : ℝ) (ha : 0 < a) (hc : 0 < c2) : 2 * v * c2 - a < 0 ↔ v < a / (2 * c2) := by first | (aesop (rule_sets := [Shapes]); done) | sorry
example (a c2 v : ℝ) (ha : 0 < a) (hc : 0 < c2) : 0 < 2 * v * c2 - a ↔ a / (2 * c2) < v := by first | (aesop (rule_sets := [Shapes]); done) | sorry
example (dS dR g : ℝ) : relayStable dS dR g false ↔ g < dR := by first | (aesop (rule_sets := [Shapes]); done) | sorry
example (dS dR g : ℝ) : relayStable dS dR g true ↔ dS < g := by first | (aesop (rule_sets := [Shapes]); done) | sorry
example (a b b' : ℚ) (ha : 0 < a) (hb : 0 < b) (h : b < b') : a / (a + b') < a / (a + b) := by first | (aesop (rule_sets := [Shapes]); done) | sorry
example {Ω : Type} [Fintype Ω] (m : EquityDefaultSwap.Market Ω) (T : ℕ) : Antitone (fun b => EquityDefaultSwap.annuity m b T) := by first | (aesop (rule_sets := [Shapes]); done) | sorry
example : MonotoneAlong id SomaField.Universal.characteristicLength := by first | (aesop (rule_sets := [Shapes]); done) | sorry
example (c d : Polyvagal.Cue) (e : Polyvagal.threat c = Polyvagal.threat d) : Polyvagal.neuroception c = Polyvagal.neuroception d := by first | (aesop (rule_sets := [Shapes]); done) | sorry
example {O : Type} (s : Proportionality.Scale O Nat) (k : Nat) (h : Proportionality.LimitedWeight s k) (a : O) (r : Nat) : s.severity a r ≤ s.severity a k := by first | (aesop (rule_sets := [Shapes]); done) | sorry
example (c : ℚ) (h : 1 / 2 < c) (h1 : c < 1) : Conventions.maj1 c < Conventions.maj5 c := by first | (aesop (rule_sets := [Shapes]); done) | sorry
example (K d : ℝ) : (locking K).margin d < 0 ↔ d < (locking K).critical := by first | (aesop; done) | sorry
example (K d : ℝ) : 0 < (locking K).margin d ↔ (locking K).critical < d := by first | (aesop; done) | sorry
example (a c2 v : ℝ) (ha : 0 < a) (hc : 0 < c2) : 2 * v * c2 - a < 0 ↔ v < a / (2 * c2) := by first | (aesop; done) | sorry
example (a c2 v : ℝ) (ha : 0 < a) (hc : 0 < c2) : 0 < 2 * v * c2 - a ↔ a / (2 * c2) < v := by first | (aesop; done) | sorry
example (dS dR g : ℝ) : relayStable dS dR g false ↔ g < dR := by first | (aesop; done) | sorry
example (dS dR g : ℝ) : relayStable dS dR g true ↔ dS < g := by first | (aesop; done) | sorry
example (a b b' : ℚ) (ha : 0 < a) (hb : 0 < b) (h : b < b') : a / (a + b') < a / (a + b) := by first | (aesop; done) | sorry
example {Ω : Type} [Fintype Ω] (m : EquityDefaultSwap.Market Ω) (T : ℕ) : Antitone (fun b => EquityDefaultSwap.annuity m b T) := by first | (aesop; done) | sorry
example : MonotoneAlong id SomaField.Universal.characteristicLength := by first | (aesop; done) | sorry
example (c d : Polyvagal.Cue) (e : Polyvagal.threat c = Polyvagal.threat d) : Polyvagal.neuroception c = Polyvagal.neuroception d := by first | (aesop; done) | sorry
example {O : Type} (s : Proportionality.Scale O Nat) (k : Nat) (h : Proportionality.LimitedWeight s k) (a : O) (r : Nat) : s.severity a r ≤ s.severity a k := by first | (aesop; done) | sorry
example (c : ℚ) (h : 1 / 2 < c) (h1 : c < 1) : Conventions.maj1 c < Conventions.maj5 c := by first | (aesop; done) | sorry
