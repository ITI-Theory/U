/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.LimbicChainChecks

/-!
# The fair benchmark: the same cue for every model, no gate (the Computer Science and Neuroscience volumes)

Registered in ISSUES.md (ISS-141, FB1-FB3) before any run. Every model starts from fear and gets the same cue, half
the awe pattern added once, and only its own dynamics:

* FB1, the 2020 model (softmax retrieval, β = 8): after one step it is within `1/1000` of fear, and stays (`fb1`).
  As registered ("stays within 1/10 for ever") FB1 includes the start, which the cue itself puts `1/2` from fear, so
  as worded it fails at step 0 by construction (`fb1_start`); the registration's wording is at fault.
* FB2, the repaired model at fixed gain 1: started at fear's valley centre plus the cue, it stays in fear's valley
  for ever (`fb2`): the valley holds against the cue.
* FB3, the hinge: the repaired model at fear's valley centre, run 1,000 steps at gain `3/10` (then within `10⁻⁴` of
  rest, by `one_valley`), given the cue, and run at gain 1, is in the valley the awe pattern runs to at gain 1 from step
  123 on, for ever (`fb3`). That valley is fear's mirror, which the author named safety (not awe; 14 Dec): a
  certified chain of 123 steps (41 segments, `LimbicChainChecks`), then the valley's invariant box.
-/

namespace TTLib.Theories.FairBenchmark

open Finset TTLib CertifiedSoftmax LimbicGain BoxChain

/-- The cue: half the awe pattern. -/
def cue : Fin 8 → ℚ := fun i => patterns 2 i / 2

/-! ## FB1 -/

/-- Fear plus the cue, as a box of width zero. -/
def cuedFear : Box 8 := ⟨fun i => patterns 0 i + cue i, fun i => patterns 0 i + cue i⟩

/-- After one certified step the cued start lies inside the ball about fear, and its scores are bounded. -/
def FB1Check : Prop :=
  cuedFear.Bounded beta patterns ∧
    ∀ i, fearBall.lo i ≤ (stepBox beta patterns cuedFear).lo i ∧ (stepBox beta patterns cuedFear).hi i ≤ fearBall.hi i

instance : Decidable FB1Check := by unfold FB1Check Box.Bounded; infer_instance

theorem fb1_check : FB1Check := by decide +kernel

/-- FB1, from the first step on: the 2020 model given the cue is within `1/1000` of fear at every step. -/
theorem fb1 (n : ℕ) (i : Fin 8) :
    |run beta patterns (n + 1) (fun j => ((patterns 0 j + cue j : ℚ) : ℝ)) i - (patterns 0 i : ℝ)| ≤ 1 / 1000 := by
  have h0 : cuedFear.Holds (fun j => ((patterns 0 j + cue j : ℚ) : ℝ)) := fun j => ⟨le_rfl, le_rfl⟩
  have h1 := step_mem beta patterns fb1_check.1 h0
  have hb : fearBall.Holds (step beta patterns (fun j => ((patterns 0 j + cue j : ℚ) : ℝ))) := by
    intro j
    have lo : ((fearBall.lo j : ℚ) : ℝ) ≤ ((stepBox beta patterns cuedFear).lo j : ℝ) := by
      exact_mod_cast (fb1_check.2 j).1
    have hi : (((stepBox beta patterns cuedFear).hi j : ℚ) : ℝ) ≤ (fearBall.hi j : ℝ) := by
      exact_mod_cast (fb1_check.2 j).2
    exact ⟨lo.trans (h1 j).1, (h1 j).2.trans hi⟩
  have h := run_stays beta patterns fear_invariant n hb i
  have hr : run beta patterns (n + 1) (fun j => ((patterns 0 j + cue j : ℚ) : ℝ)) =
      run beta patterns n (step beta patterns (fun j => ((patterns 0 j + cue j : ℚ) : ℝ))) := rfl
  rw [hr]
  simp only [fearBall] at h
  push_cast at h ⊢
  rw [abs_sub_le_iff]
  constructor <;> linarith [h.1, h.2]

/-- FB1 as registered fails at the start: the cue puts coordinate 6 at `1/2` from fear. -/
theorem fb1_start : ¬ ∀ i, |((patterns 0 i + cue i : ℚ) : ℝ) - (patterns 0 i : ℝ)| ≤ 1 / 10 := by
  intro h
  have hq : (patterns 0 6 + cue 6 - patterns 0 6 : ℚ) = 1 / 2 := by decide +kernel
  have := h 6
  rw [← Rat.cast_sub, hq] at this
  norm_num at this

/-! ## FB2 -/

theorem cue_small : ∀ i, |cue i| ≤ 1 / 2 := by decide +kernel

/-- FB2: at gain 1, fear's valley centre plus the cue stays in fear's valley for ever. -/
theorem fb2 (n : ℕ) :
    (ball (centres 0)).Holds ((tstep 1 (1 / 20))^[n] (fun i => ((centres 0 i + cue i : ℚ) : ℝ))) := by
  refine four_valleys 0 n ?_
  intro i
  have := cue_small i
  have h := abs_le.mp this
  simp only [ball]
  constructor
  · have : ((centres 0 i - 1 / 2 : ℚ) : ℝ) ≤ ((centres 0 i + cue i : ℚ) : ℝ) := by exact_mod_cast (by linarith)
    exact this
  · have : ((centres 0 i + cue i : ℚ) : ℝ) ≤ ((centres 0 i + 1 / 2 : ℚ) : ℝ) := by exact_mod_cast (by linarith)
    exact this

/-! ## FB3 -/

/-- The cue, widened by `10⁻⁴`: where the low-gain phase leaves the state once the cue is added. -/
def cueBox : Box 8 := ⟨fun i => cue i - 1 / 10000, fun i => cue i + 1 / 10000⟩

/-- The chain's ends: the cue box lies inside its first box, its last box inside safety's valley box. -/
theorem fb3_ends :
    insideB cueBox (ofPacked (LimbicChains.fb3.getD 0 0)).box = true ∧
    insideB (ofPacked (LimbicChains.fb3.getD (3 * 41) 0)).box (ball (centres 2)) = true ∧
    3 * 41 < LimbicChains.fb3.length := by decide +kernel

theorem low_gain_rest :
    ∀ i, |(tstep (3 / 10) (1 / 20))^[1000] (fun j => (centres 0 j : ℝ)) i| ≤ 1 / 10000 := by
  intro i
  have hM : ∀ j, |(centres 0 j : ℝ)| ≤ 121 / 50 := by
    intro j
    have : |centres 0 j| ≤ 121 / 50 := by revert j; decide +kernel
    have h' : ((|centres 0 j| : ℚ) : ℝ) ≤ ((121 / 50 : ℚ) : ℝ) := by exact_mod_cast this
    rw [Rat.cast_abs] at h'
    push_cast at h'
    exact h'
  have h := one_valley (g := 3 / 10) (dt := 1 / 20) (by norm_num) (by norm_num) (by norm_num) 1000 hM i
  have hp : (1 - 1 / 20 * (1 - 5 / 2 * (3 / 10)) : ℝ) ^ 1000 * (121 / 50) ≤ 1 / 10000 := by
    -- in stages: (79/80)^1000 = ((79/80)^40)^25 ≤ (61/100)^25 (a thousandth power is slow for the kernel)
    have e1 : (1 - 1 / 20 * (1 - 5 / 2 * (3 / 10)) : ℝ) = 79 / 80 := by norm_num
    have h40 : (79 / 80 : ℝ) ^ 40 ≤ 61 / 100 := by norm_num
    have h0 : (0 : ℝ) ≤ (79 / 80) ^ 40 := by positivity
    have h25 : (61 / 100 : ℝ) ^ 25 * (121 / 50) ≤ 1 / 10000 := by norm_num
    rw [e1, show (1000 : ℕ) = 40 * 25 by norm_num, pow_mul]
    calc ((79 / 80 : ℝ) ^ 40) ^ 25 * (121 / 50) ≤ (61 / 100 : ℝ) ^ 25 * (121 / 50) :=
          mul_le_mul_of_nonneg_right (pow_le_pow_left₀ h0 h40 25) (by norm_num)
      _ ≤ 1 / 10000 := h25
  exact h.trans hp

/-- FB3, the hinge: from fear's valley, the dial turned down for 1,000 steps, the cue, the dial turned up to 1: in safety's
valley from step 123 on, for ever. -/
theorem fb3 (n : ℕ) :
    (ball (centres 2)).Holds ((tstep 1 (1 / 20))^[n + 123]
      (fun i => (tstep (3 / 10) (1 / 20))^[1000] (fun j => (centres 0 j : ℝ)) i + (cue i : ℝ))) := by
  rw [Function.iterate_add_apply]
  refine four_valleys 2 n ?_
  have hin : cueBox.Holds (fun i => (tstep (3 / 10) (1 / 20))^[1000] (fun j => (centres 0 j : ℝ)) i + (cue i : ℝ)) := by
    intro i
    have := abs_le.mp (low_gain_rest i)
    simp only [cueBox]
    push_cast
    constructor <;> linarith [this.1, this.2]
  have h := chain_segs 0 LimbicChains.fb3 3 41 fb3_ends.2.2 LimbicChainChecks.fb3_segs
    (insideB_spec fb3_ends.1 hin) 41 le_rfl
  rw [bstep1_zero] at h
  exact insideB_spec fb3_ends.2.1 h

def cFB1 : Claim where
  id := "FairBenchmark.fb1"
  text := "Registered FB1: the 2020 model (softmax retrieval), started at fear plus half the awe pattern, stays within \
    1/10 of fear for ever. As worded it fails at the start, which the cue itself puts 1/2 from fear (the wording's \
    fault); from the first step on the model is within 1/1000 of fear for ever (certified)."
  statement := ∀ i, |((patterns 0 i + cue i : ℚ) : ℝ) - (patterns 0 i : ℝ)| ≤ 1 / 10
  denial := ¬ ∀ i, |((patterns 0 i + cue i : ℚ) : ℝ) - (patterns 0 i : ℝ)| ≤ 1 / 10

instance : Refutation cFB1 := .ofDenial fb1_start

def cFB1Step : Claim where
  id := "FairBenchmark.fb1-from-step-one"
  text := "The 2020 model given the awe cue is within 1/1000 of fear at every step from the first on: it cannot reach \
    awe."
  statement := ∀ (n : ℕ) (i : Fin 8),
    |run beta patterns (n + 1) (fun j => ((patterns 0 j + cue j : ℚ) : ℝ)) i - (patterns 0 i : ℝ)| ≤ 1 / 1000

instance : Witness cFB1Step := .of fb1

def cFB2 : Claim where
  id := "FairBenchmark.fb2"
  text := "Registered FB2: at fixed gain 1, the repaired model at fear's valley plus the awe cue stays in fear's valley \
    for ever: a valley holds against the cue."
  statement := ∀ n : ℕ,
    (ball (centres 0)).Holds ((tstep 1 (1 / 20))^[n] (fun i => ((centres 0 i + cue i : ℚ) : ℝ)))

instance : Witness cFB2 := .of fb2

def cFB3 : Claim where
  id := "FairBenchmark.fb3"
  text := "Registered FB3, the hinge: from fear's valley, the gain lowered to 3/10 for 1,000 steps, the awe cue given, \
    the gain raised to 1: the repaired model is in the valley the awe pattern runs to, from step 123 on, for ever. That \
    valley is fear's mirror, safety: the dial, not a gate, moves fear to safety."
  statement := ∀ n : ℕ, (ball (centres 2)).Holds ((tstep 1 (1 / 20))^[n + 123]
      (fun i => (tstep (3 / 10) (1 / 20))^[1000] (fun j => (centres 0 j : ℝ)) i + (cue i : ℝ)))

instance : Witness cFB3 := .of fb3

def claims : List Claim := [cFB1, cFB1Step, cFB2, cFB3]

end TTLib.Theories.FairBenchmark
