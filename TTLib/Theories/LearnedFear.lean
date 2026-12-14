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

/-! ## Unlearning fear does not restore safety; learning safety does -/

/-- The persist chain's ends: the loss chain's last box inside its first, its last box inside fear's valley. -/
theorem persist_ends :
    insideB (ofPacked (LimbicChains.loss.getD (3 * 133) 0)).box (ofPacked (LimbicChains.persist.getD 0 0)).box = true ∧
    insideB (ofPacked (LimbicChains.persist.getD (3 * 3) 0)).box (ball (centres 0)) = true ∧
    3 * 3 < LimbicChains.persist.length := by decide +kernel

/-- From safety's centre, 399 steps of learned fear, then the bias removed: in fear's valley from 9 steps later on, for
ever. Unlearning the fear leaves the state in fear, not in safety. -/
theorem fear_persists (n : ℕ) :
    (ball (centres 0)).Holds ((tstep 1 (1 / 20))^[n + 9]
      ((bstep1 lossBias)^[399] (fun i => (centres 2 i : ℝ)))) := by
  rw [Function.iterate_add_apply]
  refine four_valleys 0 n ?_
  have h0 : (⟨centres 2, centres 2⟩ : Box 8).Holds (fun i => (centres 2 i : ℝ)) := fun i => ⟨le_rfl, le_rfl⟩
  have h := chain_segs lossBias LimbicChains.loss 3 133 loss_ends.2.2 LimbicChainChecks.loss_segs
    (insideB_spec loss_ends.1 h0) 133 le_rfl
  have h2 := chain_segs 0 LimbicChains.persist 3 3 persist_ends.2.2 LimbicChainChecks.persist_segs
    (insideB_spec persist_ends.1 h) 3 le_rfl
  rw [bstep1_zero] at h2
  exact insideB_spec persist_ends.2.1 h2

/-- The biased step is odd in the bias and the state together. -/
theorem bstep1_neg (b : Fin 8 → ℚ) (e : Fin 8 → ℝ) : bstep1 (-b) (-e) = -(bstep1 b e) := by
  funext i
  simp only [bstep1, Learning.tstep_neg, Pi.neg_apply, Rat.cast_neg]
  ring

theorem iterate_neg (b : Fin 8 → ℚ) (e : Fin 8 → ℝ) (n : ℕ) :
    (bstep1 (-b))^[n] (-e) = -((bstep1 b)^[n] e) := by
  induction n generalizing e with
  | zero => rfl
  | succ n ih => rw [Function.iterate_succ_apply, Function.iterate_succ_apply, bstep1_neg, ih]

/-- The mirror of a box. -/
def negBox (b : Box 8) : Box 8 := ⟨fun i => -b.hi i, fun i => -b.lo i⟩

theorem negBox_holds {b : Box 8} {e : Fin 8 → ℝ} (h : b.Holds e) : (negBox b).Holds (-e) := by
  intro i
  simp only [negBox, Pi.neg_apply, Rat.cast_neg]
  exact ⟨neg_le_neg (h i).2, neg_le_neg (h i).1⟩

theorem centres_mirror : ∀ i, centres 0 i = -centres 2 i := by decide +kernel

/-- Learned safety, by the mirror: from fear's centre, with the opposite bias, in the deepened safety (the mirror of
the deepened fear) from step 399 on, for ever. -/
theorem safety_learned (n : ℕ) :
    (negBox deepBall).Holds ((bstep1 (-lossBias))^[n + 399] (fun i => (centres 0 i : ℝ))) := by
  have hc : (fun i => (centres 0 i : ℝ)) = -(fun i => (centres 2 i : ℝ)) := by
    funext i
    simp only [Pi.neg_apply, centres_mirror i, Rat.cast_neg]
  rw [hc, iterate_neg]
  exact negBox_holds (safety_lost n)

def cFearPersists : Claim where
  id := "LearnedFear.fear-persists"
  text := "Unlearning fear does not restore safety: from safety's centre, after 399 steps of learned fear (bias 3/5), \
    the bias removed, the repaired model is in fear's valley from 9 steps later on, for ever."
  statement := ∀ n : ℕ, (ball (centres 0)).Holds ((tstep 1 (1 / 20))^[n + 9]
      ((bstep1 lossBias)^[399] (fun i => (centres 2 i : ℝ))))

instance : Witness cFearPersists := .of fear_persists

def cSafetyLearned : Claim where
  id := "LearnedFear.safety-learned"
  text := "Learning safety does restore it: by the model's mirror symmetry, from fear's centre with a learned-safety \
    bias (the opposite pull, 3/5), the state is in a deepened safety from step 399 on, for ever."
  statement := ∀ n : ℕ,
    (negBox deepBall).Holds ((bstep1 (-lossBias))^[n + 399] (fun i => (centres 0 i : ℝ)))

instance : Witness cSafetyLearned := .of safety_learned

def cSafetyLost : Claim where
  id := "LearnedFear.safety-lost"
  text := "In the repaired eight-mechanism model at gain 1, learned fear without learned safety (a constant pull of 3/5 \
    towards fear's signs) captures safety: a state started at the centre of safety's valley is in a deepened fear from \
    step 399 on, for ever, and that fear's box is apart from safety's."
  statement := Apart deepBall (ball (centres 2)) ∧
    ∀ n : ℕ, deepBall.Holds ((bstep1 lossBias)^[n + 399] (fun i => (centres 2 i : ℝ)))

instance : Witness cSafetyLost := .of ⟨apart, safety_lost⟩

def claims : List Claim := [cSafetyLost, cFearPersists, cSafetyLearned]

end TTLib.Theories.LearnedFear
