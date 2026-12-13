/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Logic.Relation
import Mathlib.Tactic
import TTLib.Core.Claims
import TTLib.Books.FormalMathematics.Winding

/-!
# Formal Mathematics: an axiom recast as a hypothesis (ISS-176)

`FieldAxioms.lean` states THERAPY-2 as a global axiom over opaque types: a state with non-zero winding cannot be
brought to zero winding by smooth processes. A global axiom is trusted everywhere and can be tested nowhere. Recast as a
hypothesis, a class over a frame (states, a winding, a smoothness relation), the same statement becomes three things
the kernel can check:

* its consequence, for every frame that satisfies it (`unwinding_impossible`);
* a model, so it is consistent: the loops of phases of `Winding`, with quarter-turn smoothness (`loopFrame`);
* a counter-model, so it says something: the same loops with every move counted smooth (`anyFrame`).
-/

namespace TTLib.Books.FormalMathematics.Hypotheses

open TTLib Winding

/-- What THERAPY-2 speaks of: states, a winding number, and which moves are smooth. -/
structure Frame where
  State : Type
  winding : State → ℤ
  Smooth : State → State → Prop

/-- THERAPY-2 as a hypothesis on a frame: chains of smooth moves keep the winding. -/
class Protected (F : Frame) : Prop where
  keeps : ∀ s t, Relation.ReflTransGen F.Smooth s t → F.winding t = F.winding s

/-- FieldAxioms' statement, as a consequence of the hypothesis. -/
theorem unwinding_impossible (F : Frame) [Protected F] (s : F.State) (hs : F.winding s ≠ 0) :
    ¬ ∃ t, Relation.ReflTransGen F.Smooth s t ∧ F.winding t = 0 := by
  rintro ⟨t, h, ht⟩
  exact hs (by rw [← Protected.keeps s t h, ht])

/-- The loops of `Winding`: eight sites on a clock of eight ticks, quarter-turn smoothness. -/
def loopFrame : Frame where
  State := Fin 8 → ℤ
  winding := fun a => turning 8 a
  Smooth := Smooth 8

instance : Protected loopFrame where
  keeps := fun _ _ h => chain_preserves h

/-- The same loops with every move counted smooth. -/
def anyFrame : Frame where
  State := Fin 8 → ℤ
  winding := fun a => turning 8 a
  Smooth := fun _ _ => True

theorem anyFrame_not_protected : ¬ Protected anyFrame := by
  intro h
  have := h.keeps once (fun _ => 0) (Relation.ReflTransGen.single trivial)
  change turning 8 (fun _ : Fin 8 => (0 : ℤ)) = turning 8 once at this
  rw [turning_once, turning_flat] at this
  exact absurd this (by norm_num)

def cHypothesis : Claim where
  id := "FormalMathematics.therapy2-hypothesis"
  text := "THERAPY-2 recast from a global axiom to a hypothesis on a frame: its consequence holds on every frame that \\
    satisfies it; the loops of phases with quarter-turn smoothness satisfy it (it is consistent); the same loops with \\
    every move smooth do not (it says something)."
  statement := (∀ (F : Frame), Protected F → ∀ (s : F.State), F.winding s ≠ 0 →
      ¬ ∃ t, Relation.ReflTransGen F.Smooth s t ∧ F.winding t = 0) ∧
    Protected loopFrame ∧ ¬ Protected anyFrame

instance : Witness cHypothesis := .of ⟨fun F h s hs => @unwinding_impossible F h s hs, inferInstance,
  anyFrame_not_protected⟩

/-- The chapter's claims. -/
def claims : List Claim := [cHypothesis]

end TTLib.Books.FormalMathematics.Hypotheses
