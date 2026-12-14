/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.LimbicChainChecks
import TTLib.Theories.Learning

/-!
# Learned fear without learned safety (the Neuroscience volume)

In the repaired model fear and safety are mirror valleys of the same depth (`Learning.mirror_trajectory`); a bias
breaks the mirror (`Learning.bias_breaks_mirror`). Here the bias is learned fear alone, a constant pull of `3/5`
towards fear's signs (`BoxChain.lossBias`), at gain 1 and `dt = 1/20`:

* `deep_stays`: a box of radius `1/2` about the deepened fear the bias produces holds every state that starts in it,
  for ever (a one-link self-check);
* `safety_lost`: a state started at the centre of safety's valley is inside that deepened fear from step 399 on, for
  ever (a certificate chain of 133 segments, `LimbicChainChecks.loss_segs`);
* `apart`: the deepened fear's box and safety's box do not overlap.

What is proved is that safety's former centre is captured by fear, not that no other safe state exists anywhere.
-/

namespace TTLib.Theories.LearnedFear

open Finset TTLib CertifiedSoftmax LimbicGain BoxChain

/-- The box of radius `1/2` about the deepened fear. -/
def deepBall : Box 8 := ball (fun i => (LimbicChains.deepFear100.getD i 0 : ℚ) / 100)

/-- A certificate entry for a box, with the enclosures of `tanh` at its ends. -/
def ofBox (b : Box 8) : Cert := ⟨b, fun j => thLo (b.lo j), fun j => thHi (b.hi j)⟩

theorem deep_self : chainCheck lossBias [ofBox deepBall, ofBox deepBall] = true := by decide +kernel

theorem deep_stays : ∀ (n : ℕ) {e : Fin 8 → ℝ}, deepBall.Holds e → deepBall.Holds ((bstep1 lossBias)^[n] e)
  | 0, _, he => he
  | n + 1, e, he => by
    rw [Function.iterate_succ_apply]
    refine deep_stays n ?_
    have := chain_sound lossBias [ofBox deepBall] (ofBox deepBall) deep_self (e := e) he
    simp only [List.length_singleton, Function.iterate_one] at this
    exact this

/-- The loss chain's ends: safety's centre inside its first box, its last box inside the deepened fear. -/
theorem loss_ends :
    insideB ⟨centres 2, centres 2⟩ (ofPacked (LimbicChains.loss.getD 0 0)).box = true ∧
    insideB (ofPacked (LimbicChains.loss.getD (3 * 133) 0)).box deepBall = true ∧
    3 * 133 < LimbicChains.loss.length := by decide +kernel

theorem apart : Apart deepBall (ball (centres 2)) := by
  unfold Apart; decide +kernel

/-- Learned fear without learned safety: from the centre of safety's valley, in the deepened fear from step 399 on. -/
theorem safety_lost (n : ℕ) :
    deepBall.Holds ((bstep1 lossBias)^[n + 399] (fun i => (centres 2 i : ℝ))) := by
  rw [Function.iterate_add_apply]
  refine deep_stays n ?_
  have h0 : (⟨centres 2, centres 2⟩ : Box 8).Holds (fun i => (centres 2 i : ℝ)) := fun i => ⟨le_rfl, le_rfl⟩
  have h := chain_segs lossBias LimbicChains.loss 3 133 loss_ends.2.2 LimbicChainChecks.loss_segs
    (insideB_spec loss_ends.1 h0) 133 le_rfl
  exact insideB_spec loss_ends.2.1 h

def cSafetyLost : Claim where
  id := "LearnedFear.safety-lost"
  text := "In the repaired eight-mechanism model at gain 1, learned fear without learned safety (a constant pull of 3/5 \
    towards fear's signs) captures safety: a state started at the centre of safety's valley is in a deepened fear from \
    step 399 on, for ever, and that fear's box is apart from safety's."
  statement := Apart deepBall (ball (centres 2)) ∧
    ∀ n : ℕ, deepBall.Holds ((bstep1 lossBias)^[n + 399] (fun i => (centres 2 i : ℝ)))

instance : Witness cSafetyLost := .of ⟨apart, safety_lost⟩

def claims : List Claim := [cSafetyLost]

end TTLib.Theories.LearnedFear
