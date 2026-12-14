/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.CertifiedSoftmax

/-!
# Attention's robustness and temperature (the Computer Science volume; registered as AT2-AT3)

At inverse temperature 8 the 2020 model holds every state within `1/1000` of the fear pattern for ever
(`CertifiedSoftmax.fear_stays`). Lower the inverse temperature and attention averages the stored patterns more evenly,
so the retrieved state drifts from the pattern. Where the robustness at radius `1/1000` is lost:

* `invariant_six`: at inverse temperature 6 the ball is still mapped into itself by a certified step, so it holds the
  real model for ever (AT2);
* `leaves_at_five`: at inverse temperature 5, one real step from the fear pattern itself lands outside the ball (AT3),
  so the ball is not invariant there.

The onset lies between 5 and 6, as an analytic estimate made before the run said (near 5.3).
-/

namespace TTLib.Theories.AttentionTemperature

open Finset TTLib CertifiedSoftmax

instance (β : ℚ) : Decidable (fearBall.Invariant β patterns) := by
  unfold Box.Invariant Box.Bounded; infer_instance

theorem invariant_six : fearBall.Invariant 6 patterns := by decide +kernel

/-- At inverse temperature 6 the real model started anywhere within `1/1000` of fear stays there for ever. -/
theorem holds_at_six (n : ℕ) {e : Fin 8 → ℝ} (he : fearBall.Holds e) : fearBall.Holds (run 6 patterns n e) :=
  run_stays 6 patterns invariant_six n he

/-- The fear pattern as a box of width zero. -/
def fearPoint : Box 8 := ⟨patterns 0, patterns 0⟩

/-- The certified step at inverse temperature 5 from the fear pattern leaves the ball in some coordinate. -/
def LeavesCheck : Prop :=
  fearPoint.Bounded 5 patterns ∧
    ∃ i, (stepBox 5 patterns fearPoint).hi i < patterns 0 i - 1 / 1000 ∨
      patterns 0 i + 1 / 1000 < (stepBox 5 patterns fearPoint).lo i

instance : Decidable LeavesCheck := by unfold LeavesCheck Box.Bounded; infer_instance

theorem leaves_check : LeavesCheck := by decide +kernel

/-- At inverse temperature 5, one step of the real model from the fear pattern lands outside the ball about it. -/
theorem leaves_at_five : ¬ ∀ i, |step 5 patterns (fun j => (patterns 0 j : ℝ)) i - (patterns 0 i : ℝ)| ≤ 1 / 1000 := by
  intro h
  obtain ⟨hb, i, hi⟩ := leaves_check
  have hm := step_mem 5 patterns hb (b := fearPoint) (e := fun j => (patterns 0 j : ℝ)) (fun j => ⟨le_rfl, le_rfl⟩) i
  have ha := abs_le.mp (h i)
  rcases hi with hi | hi
  · have : (((stepBox 5 patterns fearPoint).hi i : ℚ) : ℝ) < ((patterns 0 i - 1 / 1000 : ℚ) : ℝ) := by exact_mod_cast hi
    push_cast at this
    linarith [hm.2, ha.1]
  · have : ((patterns 0 i + 1 / 1000 : ℚ) : ℝ) < (((stepBox 5 patterns fearPoint).lo i : ℚ) : ℝ) := by exact_mod_cast hi
    push_cast at this
    linarith [hm.1, ha.2]

/-! ## The rule out of sample: nostalgia (registered as NT2-NT3) -/

/-- Everything within `1/1000` of the nostalgia pattern. -/
def nostBall : Box 8 := ⟨fun i => patterns 1 i - 1 / 1000, fun i => patterns 1 i + 1 / 1000⟩

instance (β : ℚ) : Decidable (nostBall.Invariant β patterns) := by
  unfold Box.Invariant Box.Bounded; infer_instance

theorem nost_invariant_six : nostBall.Invariant 6 patterns := by decide +kernel

theorem nost_holds_at_six (n : ℕ) {e : Fin 8 → ℝ} (he : nostBall.Holds e) : nostBall.Holds (run 6 patterns n e) :=
  run_stays 6 patterns nost_invariant_six n he

/-- The nostalgia pattern as a box of width zero. -/
def nostPoint : Box 8 := ⟨patterns 1, patterns 1⟩

def NostLeavesCheck : Prop :=
  nostPoint.Bounded 4 patterns ∧
    ∃ i, (stepBox 4 patterns nostPoint).hi i < patterns 1 i - 1 / 1000 ∨
      patterns 1 i + 1 / 1000 < (stepBox 4 patterns nostPoint).lo i

instance : Decidable NostLeavesCheck := by unfold NostLeavesCheck Box.Bounded; infer_instance

theorem nost_leaves_check : NostLeavesCheck := by decide +kernel

theorem nost_leaves_at_four :
    ¬ ∀ i, |step 4 patterns (fun j => (patterns 1 j : ℝ)) i - (patterns 1 i : ℝ)| ≤ 1 / 1000 := by
  intro h
  obtain ⟨hb, i, hi⟩ := nost_leaves_check
  have hm := step_mem 4 patterns hb (b := nostPoint) (e := fun j => (patterns 1 j : ℝ)) (fun j => ⟨le_rfl, le_rfl⟩) i
  have ha := abs_le.mp (h i)
  rcases hi with hi | hi
  · have : (((stepBox 4 patterns nostPoint).hi i : ℚ) : ℝ) < ((patterns 1 i - 1 / 1000 : ℚ) : ℝ) := by exact_mod_cast hi
    push_cast at this
    linarith [hm.2, ha.1]
  · have : ((patterns 1 i + 1 / 1000 : ℚ) : ℝ) < (((stepBox 4 patterns nostPoint).lo i : ℚ) : ℝ) := by exact_mod_cast hi
    push_cast at this
    linarith [hm.1, ha.2]

def cNT2 : Claim where
  id := "AttentionTemperature.nt2-nostalgia-invariant-at-six"
  text := "Registered NT2 (the rule out of sample): at inverse temperature 6 the 2020 model holds every state within \
    1/1000 of nostalgia for ever."
  statement := ∀ (n : ℕ) (e : Fin 8 → ℝ), nostBall.Holds e → nostBall.Holds (run 6 patterns n e)

instance : Witness cNT2 := .of fun n _ he => nost_holds_at_six n he

def cNT3 : Claim where
  id := "AttentionTemperature.nt3-nostalgia-leaves-at-four"
  text := "Registered NT3: at inverse temperature 4 one step from the nostalgia pattern lands more than 1/1000 from it, \
    bracketing the rule's estimate of 4.8."
  statement := ¬ ∀ i, |step 4 patterns (fun j => (patterns 1 j : ℝ)) i - (patterns 1 i : ℝ)| ≤ 1 / 1000

instance : Witness cNT3 := .of nost_leaves_at_four

/-! ## The rule, narrower (registered as NT4-NT5) -/

theorem nost_invariant_eleven_halves : nostBall.Invariant (11 / 2) patterns := by decide +kernel

def NostLeavesCheck9 : Prop :=
  nostPoint.Bounded (9 / 2) patterns ∧
    ∃ i, (stepBox (9 / 2) patterns nostPoint).hi i < patterns 1 i - 1 / 1000 ∨
      patterns 1 i + 1 / 1000 < (stepBox (9 / 2) patterns nostPoint).lo i

instance : Decidable NostLeavesCheck9 := by unfold NostLeavesCheck9 Box.Bounded; infer_instance

theorem nost_leaves_check9 : NostLeavesCheck9 := by decide +kernel

theorem nost_leaves_at_nine_halves :
    ¬ ∀ i, |step (9 / 2) patterns (fun j => (patterns 1 j : ℝ)) i - (patterns 1 i : ℝ)| ≤ 1 / 1000 := by
  intro h
  obtain ⟨hb, i, hi⟩ := nost_leaves_check9
  have hm := step_mem (9 / 2) patterns hb (b := nostPoint) (e := fun j => (patterns 1 j : ℝ))
    (fun j => ⟨le_rfl, le_rfl⟩) i
  have ha := abs_le.mp (h i)
  rcases hi with hi | hi
  · have : (((stepBox (9 / 2) patterns nostPoint).hi i : ℚ) : ℝ) < ((patterns 1 i - 1 / 1000 : ℚ) : ℝ) := by
      exact_mod_cast hi
    push_cast at this
    linarith [hm.2, ha.1]
  · have : ((patterns 1 i + 1 / 1000 : ℚ) : ℝ) < (((stepBox (9 / 2) patterns nostPoint).lo i : ℚ) : ℝ) := by
      exact_mod_cast hi
    push_cast at this
    linarith [hm.1, ha.2]

def cNT4 : Claim where
  id := "AttentionTemperature.nt4-nostalgia-invariant-at-eleven-halves"
  text := "Registered NT4: at inverse temperature 11/2 the 2020 model holds every state within 1/1000 of nostalgia for ever."
  statement := ∀ (n : ℕ) (e : Fin 8 → ℝ), nostBall.Holds e → nostBall.Holds (run (11 / 2) patterns n e)

instance : Witness cNT4 := .of fun n _ he => run_stays (11 / 2) patterns nost_invariant_eleven_halves n he

def cNT5 : Claim where
  id := "AttentionTemperature.nt5-nostalgia-leaves-at-nine-halves"
  text := "Registered NT5: at inverse temperature 9/2 one step from the nostalgia pattern lands more than 1/1000 from it: \
    with the second rival added, the rule's estimate (about 4.98) is bracketed within a unit."
  statement := ¬ ∀ i, |step (9 / 2) patterns (fun j => (patterns 1 j : ℝ)) i - (patterns 1 i : ℝ)| ≤ 1 / 1000

instance : Witness cNT5 := .of nost_leaves_at_nine_halves

/-! ## The rule on all four patterns (registered as AW1-AW2, EN1-EN2): the general form -/

/-- Everything within `1/1000` of pattern `k`. -/
def ballOf (k : Fin 4) : Box 8 := ⟨fun i => patterns k i - 1 / 1000, fun i => patterns k i + 1 / 1000⟩

/-- Pattern `k` as a box of width zero. -/
def pointOf (k : Fin 4) : Box 8 := ⟨patterns k, patterns k⟩

instance (β : ℚ) (k : Fin 4) : Decidable ((ballOf k).Invariant β patterns) := by
  unfold Box.Invariant Box.Bounded; infer_instance

/-- The certified step from pattern `k` at inverse temperature `β` leaves the ball about it. -/
def LeavesAt (β : ℚ) (k : Fin 4) : Prop :=
  (pointOf k).Bounded β patterns ∧
    ∃ i, (stepBox β patterns (pointOf k)).hi i < patterns k i - 1 / 1000 ∨
      patterns k i + 1 / 1000 < (stepBox β patterns (pointOf k)).lo i

instance (β : ℚ) (k : Fin 4) : Decidable (LeavesAt β k) := by unfold LeavesAt Box.Bounded; infer_instance

theorem leaves_real {β : ℚ} {k : Fin 4} (hc : LeavesAt β k) :
    ¬ ∀ i, |step β patterns (fun j => (patterns k j : ℝ)) i - (patterns k i : ℝ)| ≤ 1 / 1000 := by
  intro h
  obtain ⟨hb, i, hi⟩ := hc
  have hm := step_mem β patterns hb (b := pointOf k) (e := fun j => (patterns k j : ℝ)) (fun j => ⟨le_rfl, le_rfl⟩) i
  have ha := abs_le.mp (h i)
  rcases hi with hi | hi
  · have : (((stepBox β patterns (pointOf k)).hi i : ℚ) : ℝ) < ((patterns k i - 1 / 1000 : ℚ) : ℝ) := by
      exact_mod_cast hi
    push_cast at this
    linarith [hm.2, ha.1]
  · have : ((patterns k i + 1 / 1000 : ℚ) : ℝ) < (((stepBox β patterns (pointOf k)).lo i : ℚ) : ℝ) := by
      exact_mod_cast hi
    push_cast at this
    linarith [hm.1, ha.2]

theorem awe_invariant : (ballOf 2).Invariant (9 / 2) patterns := by decide +kernel
theorem awe_leaves : LeavesAt (7 / 2) 2 := by decide +kernel
theorem ent_invariant : (ballOf 3).Invariant (15 / 2) patterns := by decide +kernel
theorem ent_leaves : LeavesAt (13 / 2) 3 := by decide +kernel

def cAllFour : Claim where
  id := "AttentionTemperature.rule-all-four"
  text := "Registered AW1-AW2, EN1-EN2: the two-term rule's thresholds bracketed for awe (about 4.07: invariant at 9/2, a \
    step from awe leaves at 7/2) and entrainment (about 7.06: invariant at 15/2, leaves at 13/2)."
  statement :=
    (∀ (n : ℕ) (e : Fin 8 → ℝ), (ballOf 2).Holds e → (ballOf 2).Holds (run (9 / 2) patterns n e)) ∧
    (¬ ∀ i, |step (7 / 2) patterns (fun j => (patterns 2 j : ℝ)) i - (patterns 2 i : ℝ)| ≤ 1 / 1000) ∧
    (∀ (n : ℕ) (e : Fin 8 → ℝ), (ballOf 3).Holds e → (ballOf 3).Holds (run (15 / 2) patterns n e)) ∧
    (¬ ∀ i, |step (13 / 2) patterns (fun j => (patterns 3 j : ℝ)) i - (patterns 3 i : ℝ)| ≤ 1 / 1000)

instance : Witness cAllFour := .of ⟨fun n _ he => run_stays _ _ awe_invariant n he, leaves_real awe_leaves,
  fun n _ he => run_stays _ _ ent_invariant n he, leaves_real ent_leaves⟩

/-! ## The rule, risky (registered as AL1-AL2) -/


instance (β : ℚ) (k : Fin 4) : Decidable ((ballOf k).Bounded β patterns) := by
  unfold Box.Bounded; infer_instance

theorem three_at_eight :
    (ballOf 0).Invariant 8 patterns ∧ (ballOf 1).Invariant 8 patterns ∧ (ballOf 3).Invariant 8 patterns := by
  decide +kernel

/-- The reason AL1 failed when first judged: at inverse temperature 8 awe's own score passes 16, the exponential's
certified range then. -/
theorem awe_score_over_16 : 16 < scoreHi 8 patterns (ballOf 2) 2 := by decide +kernel

/-- With the range widened to 32 (after AL1's first verdict; disclosed), awe's ball is certified at 8 too. -/
theorem all_four_at_eight : ∀ k : Fin 4, (ballOf k).Invariant 8 patterns := by decide +kernel

theorem ent_leaves_seven : LeavesAt 7 3 := by decide +kernel

def cAL1 : Claim where
  id := "AttentionTemperature.al1-all-four-at-eight"
  text := "Registered AL1: at inverse temperature 8 all four balls are certified invariant. First judged refuted: awe's own \
    score (16.42) passed the exponential's certified range (16). The range was then widened to 32 (one more halving), \
    after the verdict and disclosed, and all four certify: the prediction about the model holds; the first verdict \
    stands in the record as a verdict about the tool."
  statement := ∀ k : Fin 4, (ballOf k).Invariant 8 patterns

instance : Witness cAL1 := .of all_four_at_eight

def cThreeAtEight : Claim where
  id := "AttentionTemperature.three-at-eight"
  text := "At inverse temperature 8 the 2020 model holds every state within 1/1000 of fear, of nostalgia and of \
    entrainment for ever (certified)."
  statement := ∀ k ∈ [(0 : Fin 4), 1, 3], ∀ (n : ℕ) (e : Fin 8 → ℝ), (ballOf k).Holds e →
    (ballOf k).Holds (run 8 patterns n e)

instance : Witness cThreeAtEight := .of fun k hk n _ he => by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hk
  rcases hk with rfl | rfl | rfl
  · exact run_stays _ _ three_at_eight.1 n he
  · exact run_stays _ _ three_at_eight.2.1 n he
  · exact run_stays _ _ three_at_eight.2.2 n he

def cAL2 : Claim where
  id := "AttentionTemperature.al2-entrainment-lost-at-seven"
  text := "Registered AL2 (risky: the rule's margin about 6%): at inverse temperature 7 one step from the entrainment \
    pattern lands more than 1/1000 from it."
  statement := ¬ ∀ i, |step 7 patterns (fun j => (patterns 3 j : ℝ)) i - (patterns 3 i : ℝ)| ≤ 1 / 1000

instance : Witness cAL2 := .of (leaves_real ent_leaves_seven)

def cAT2 : Claim where
  id := "AttentionTemperature.at2-invariant-at-six"
  text := "Registered AT2: at inverse temperature 6 the 2020 model (the benchmark's four patterns) holds every state within \
    1/1000 of fear for ever (a certified invariant box)."
  statement := ∀ (n : ℕ) (e : Fin 8 → ℝ), fearBall.Holds e → fearBall.Holds (run 6 patterns n e)

instance : Witness cAT2 := .of fun n _ he => holds_at_six n he

def cAT3 : Claim where
  id := "AttentionTemperature.at3-leaves-at-five"
  text := "Registered AT3: at inverse temperature 5 one step of the 2020 model from the fear pattern itself lands more than \
    1/1000 from it: the robustness at that radius is lost between 5 and 6."
  statement := ¬ ∀ i, |step 5 patterns (fun j => (patterns 0 j : ℝ)) i - (patterns 0 i : ℝ)| ≤ 1 / 1000

instance : Witness cAT3 := .of leaves_at_five

def claims : List Claim := [cAT2, cAT3, cNT2, cNT3, cNT4, cNT5, cAllFour, cAL1, cThreeAtEight, cAL2]

end TTLib.Theories.AttentionTemperature
