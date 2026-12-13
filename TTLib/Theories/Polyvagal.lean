/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims

/-!
# Polyvagal theory as a model (ISS-176, the Trauma volume; ISS-141, the DSL's first outside user)

Polyvagal theory in Porges's current statement (Porges 2025, "Polyvagal Theory: Current Status, Clinical Applications,
and Future Directions", Clinical Neuropsychiatry 22(3):169-184, doi 10.36131/cnfioritieditore20250301), its critique
beside it (Grossman 2023, "Fundamental challenges and likely refutations of the five basic premises of the polyvagal
theory", Biological Psychology 180:108589, doi 10.1016/j.biopsycho.2023.108589). Written as the DSL's templates for
theory shapes should one day produce it (ISS-141): a hierarchy (an order of states by evolutionary age), a map from
cues to states (neuroception), and the order's reversal under threat (dissolution).

Two kinds of claim. The theory's internal logic (that dissolution follows from neuroception as the theory defines it) is
proved here. The theory's empirical premises are opaque propositions about the world, stated beside their critique's
denial; neither has a witness, so both are open, and "contested" is the computed state of the pair, not a word.
-/

namespace TTLib.Theories.Polyvagal

/-- The three autonomic states of the theory. -/
inductive AutonomicState
  | dorsalVagal
  | sympathetic
  | ventralVagal
  deriving DecidableEq, Repr

open AutonomicState

/-- The hierarchy: each state's evolutionary age, oldest first (the theory's phylogenetic order). -/
def age : AutonomicState → Nat
  | dorsalVagal => 0
  | sympathetic => 1
  | ventralVagal => 2

/-- What the body detects, below awareness: safety, danger, a threat to life. -/
inductive Cue
  | safe
  | danger
  | lifeThreat
  deriving DecidableEq, Repr

open Cue

/-- How threatening a cue is. -/
def threat : Cue → Nat
  | safe => 0
  | danger => 1
  | lifeThreat => 2

/-- Neuroception: the state a cue recruits. -/
def neuroception : Cue → AutonomicState
  | safe => ventralVagal
  | danger => sympathetic
  | lifeThreat => dorsalVagal

/-- Dissolution: the more threatening the cue, the older the state it recruits (the newest gives way first). -/
theorem dissolution : ∀ c d : Cue, threat c ≤ threat d → age (neuroception d) ≤ age (neuroception c) := by
  intro c d; cases c <;> cases d <;> decide

/-- Each cue recruits a different state: the hierarchy is used in full. -/
theorem neuroception_injective : ∀ c d : Cue, neuroception c = neuroception d → c = d := by
  intro c d; cases c <;> cases d <;> decide

def cDissolution : Claim where
  id := "Polyvagal.dissolution-follows"
  text := "Within the theory as stated, dissolution follows from neuroception: a more threatening cue recruits an \
    older state. A theorem about the theory's logic, not about the body."
  statement := ∀ c d : Cue, threat c ≤ threat d → age (neuroception d) ≤ age (neuroception c)

instance : Witness cDissolution := .of dissolution

/-- The theory's empirical premises, propositions about the world: Lean knows nothing of them. -/
opaque mammalianVentralVagus : Prop
opaque rsaIndexesVentralVagalTone : Prop
opaque dorsalShutdownIsVagal : Prop

def cMammalian : Claim where
  id := "Polyvagal.mammalian-ventral-vagus"
  text := "Porges: the myelinated ventral vagal complex, cardioinhibitory neurons migrated to the nucleus ambiguus, is \
    a mammalian innovation supporting social engagement."
  statement := mammalianVentralVagus

def cMammalianCritique : Claim where
  id := "Polyvagal.mammalian-ventral-vagus-critique"
  text := "Grossman: comparable vagal cardioinhibitory pathways and respiratory modulation of heart rate exist in other \
    vertebrates, so the phylogenetic premise fails."
  statement := ¬ mammalianVentralVagus

def cRsa : Claim where
  id := "Polyvagal.rsa-index"
  text := "Porges: respiratory sinus arrhythmia, measured appropriately, indexes ventral vagal regulation."
  statement := rsaIndexesVentralVagalTone

def cRsaCritique : Claim where
  id := "Polyvagal.rsa-index-critique"
  text := "Grossman: respiratory sinus arrhythmia depends on breathing rate and depth and does not by itself index \
    vagal tone, still less a ventral-vagal one."
  statement := ¬ rsaIndexesVentralVagalTone

def cShutdown : Claim where
  id := "Polyvagal.dorsal-shutdown"
  text := "Porges: immobilisation under threat to life (shutdown, collapse) is mediated by the dorsal vagal complex."
  statement := dorsalShutdownIsVagal

def cShutdownCritique : Claim where
  id := "Polyvagal.dorsal-shutdown-critique"
  text := "Grossman: the evidence that dorsal vagal activity mediates defensive immobilisation in humans is lacking."
  statement := ¬ dorsalShutdownIsVagal

/-- The contested pairs: a premise and its critique, both open while neither has a witness. -/
def contested : List (Claim × Claim) :=
  [(cMammalian, cMammalianCritique), (cRsa, cRsaCritique), (cShutdown, cShutdownCritique)]

def claims : List Claim :=
  [cDissolution] ++ contested.flatMap (fun p => [p.1, p.2])

end TTLib.Theories.Polyvagal
