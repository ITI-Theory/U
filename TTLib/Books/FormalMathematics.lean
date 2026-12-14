/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P3
import TTLib.Papers.P12
import TTLib.Papers.P14
import TTLib.Papers.P22
import FieldProofs
import TTLib.Books.FormalMathematics.Green
import TTLib.Books.FormalMathematics.Positions
import TTLib.Books.FormalMathematics.Rosetta
import TTLib.Books.FormalMathematics.Winding
import TTLib.Books.FormalMathematics.Network
import TTLib.Books.FormalMathematics.Hypotheses
import TTLib.Theories.Shapes

/-!
# Formal mathematics · the Fractal Thesis's book

A book restates the papers: each ledger row is chained to the chapter that carries it, to the
programme's Lean as stated there (`type_of%`), or to the books' common claims; open rows are
readings and hypotheses. Rows 1-5 (the scale universe) are in
`TTLib.Books.FormalMathematics.Scales`:
`ScaleUniverse` imports Physlib, which cannot share an environment with OSforGFF. The book also
includes the Lean proofs appendix, which has no chapter.

Source: `books/T-Theory/formal-mathematics/book-formal-mathematics.md`. Includes: P3, P1, P20, P11,
?lean-proofs-appendix.
-/

namespace TTLib.Books.FormalMathematics

open TTLib TTLib.Label TTLib.Books

opaque row7 : Prop

def c7 : Claim where
  id := "FormalMathematics.ledger-7"
  text := "Physical M-theory compactification is not established by that product theorem."
  statement := row7

def c8 : Claim where
  id := "FormalMathematics.ledger-8"
  text := "Physlib oscillator and wave-equation theorems are applied under explicit hypotheses."
  statement := type_of% @SomaField.MTheory.somaticMode_waveEquation

instance : Witness c8 := .of @SomaField.MTheory.somaticMode_waveEquation

def c11 : Claim where
  id := "FormalMathematics.ledger-11"
  text := "`greens_fn_is_SHO` proves the classical SHO identity for $\\sin(k|x|)/(2k)$; it no \
      longer states `True`."
  statement := Papers.P20.cSHO.statement

instance [h : Witness Papers.P20.cSHO] : Witness c11 := .of h.proof
instance [r : Refutation Papers.P20.cSHO] : Refutation c11 := .of r.disproof

def c12 : Claim where
  id := "FormalMathematics.ledger-12"
  text := "`USF_OSAxioms.lean` imports OSforGFF results for `mu_GFF k`."
  statement := Papers.P14.cGFF.statement

instance [h : Witness Papers.P14.cGFF] : Witness c12 := .of h.proof
instance [r : Refutation Papers.P14.cGFF] : Refutation c12 := .of r.disproof

def c13 : Claim where
  id := "FormalMathematics.ledger-13"
  text := "Identifying the physical USF with that Gaussian free field is a modelling assumption."
  statement := Papers.P14.cMaster.statement

instance [h : Witness Papers.P14.cMaster] : Witness c13 := .of h.proof
instance [r : Refutation Papers.P14.cMaster] : Refutation c13 := .of r.disproof

def c14 : Claim where
  id := "FormalMathematics.ledger-14"
  text := "`EmotionLang` is a final-tagless algebra with multiple interpreters."
  statement := Nonempty (EmotionLang String) ∧ Nonempty (EmotionLang Valence) ∧
    Nonempty (EmotionLang CycRef)

instance : Witness c14 := .of ⟨⟨inferInstance⟩, ⟨inferInstance⟩, ⟨inferInstance⟩⟩

def c15 : Claim where
  id := "FormalMathematics.ledger-15"
  text := "`awe_is_universal` is true by definition for every `EmotionLang` interpreter."
  statement := type_of% @awe_is_universal

instance : Witness c15 := .of @awe_is_universal

def c16 : Claim where
  id := "FormalMathematics.ledger-16"
  text := "`W8ℝ_isHermitian` proves the exact BRECVEMA coupling matrix is Hermitian."
  statement := type_of% @W8ℝ_isHermitian

instance : Witness c16 := .of @W8ℝ_isHermitian

def c17 : Claim where
  id := "FormalMathematics.ledger-17"
  text := "`somaticPropagatorPoles` uses Mathlib eigenvalues of the Hermitian matrix."
  statement := somaticPropagatorPoles = W8ℝ_isHermitian.eigenvalues

instance : Witness c17 := .of rfl

def c18 : Claim where
  id := "FormalMathematics.ledger-18"
  text := "`perceptIsPropagatorPole_nostalgia` exhibits an eigenvalue residual below one \
      (673/2500 at witness 2)."
  statement := Papers.P1.cPoleNostalgia.statement

instance [h : Witness Papers.P1.cPoleNostalgia] : Witness c18 := .of h.proof
instance [r : Refutation Papers.P1.cPoleNostalgia] : Refutation c18 := .of r.disproof

def c19 : Claim where
  id := "FormalMathematics.ledger-19"
  text := "`brainStemActivatesContagion` shows one coupling step from the startle pattern \
      activates Contagion (23/25)."
  statement := type_of% @brainStemActivatesContagion

instance : Witness c19 := .of @brainStemActivatesContagion

opaque row21 : Prop

def c21 : Claim where
  id := "FormalMathematics.ledger-21"
  text := "No real sorry remains project-wide (five until October 2026), and no declaration \
      proves only `True`; axioms remain."
  statement := row21

def c22 : Claim where
  id := "FormalMathematics.ledger-22"
  text := "`LimbicTunnel` proves quartic-potential and WKB positivity facts."
  statement := (∀ (p : SomaField.LimbicTunnel.BarrierParam) x, 0 ≤ SomaField.LimbicTunnel.V p x) ∧
    ∀ W, 0 < SomaField.LimbicTunnel.wkbProbability W

instance : Witness c22 :=
  .of ⟨SomaField.LimbicTunnel.V_nonneg, SomaField.LimbicTunnel.wkbProbability_pos⟩

opaque row23 : Prop

def c23 : Claim where
  id := "FormalMathematics.ledger-23"
  text := "`quant_exp_1` is an axiom; QUANT-EXP-1 evidence is simulation output."
  statement := row23

def c24 : Claim where
  id := "FormalMathematics.ledger-24"
  text := "`propagator_beats_classical` proves `N * N < N * K` for `0 < N` and `N < K`."
  statement := type_of% @SomaField.SwarmPropagator.propagator_beats_classical

instance : Witness c24 := .of @SomaField.SwarmPropagator.propagator_beats_classical

def c25 : Claim where
  id := "FormalMathematics.ledger-25"
  text := "`greens_achieves_minimum_energy` holds only under a named hypothesis, not as a proved variational theorem."
  statement := Papers.P12.cSwarmRepaired.statement

instance [h : Witness Papers.P12.cSwarmRepaired] : Witness c25 := .of h.proof
instance [r : Refutation Papers.P12.cSwarmRepaired] : Refutation c25 := .of r.disproof

def c26 : Claim where
  id := "FormalMathematics.ledger-26"
  text := "Cosmological density fractions are model-derived comparisons under assumptions."
  statement := Papers.P21.cPartition.statement ∧ Papers.P22.cFractions.statement

instance [h : Witness Papers.P21.cPartition] [g : Witness Papers.P22.cFractions] : Witness c26 :=
  .of ⟨h.proof, g.proof⟩

opaque row27 : Prop

def c27 : Claim where
  id := "FormalMathematics.ledger-27"
  text := "Co-identification is a protocol for theorem transfer, not automatic validation."
  statement := row27

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([kernelVerified], cIsomorphism),
   ([openHypothesis], c7),
   ([kernelVerified], c8),
   ([kernelVerified], cThreshold),
   ([openHypothesis], cCalibrated),
   ([kernelVerified], c11),
   ([kernelVerified], c12),
   ([derivedUnderAssumptions], c13),
   ([kernelVerified], c14),
   ([kernelVerified], c15),
   ([kernelVerified], c16),
   ([kernelVerified], c17),
   ([kernelVerified], c18),
   ([kernelVerified], c19),
   ([derivedUnderAssumptions], cRegistry),
   ([empiricalResult], c21),
   ([kernelVerified], c22),
   ([simulated], c23),
   ([kernelVerified], c24),
   ([derivedUnderAssumptions], c25),
   ([kernelVerified], c26),
   ([interpretive], c27),
   ([kernelVerified], Green.cRingGreen),
   ([kernelVerified], Positions.cPositions),
   ([kernelVerified], Positions.cTransitions),
   ([kernelVerified], Positions.cGauge),
   ([kernelVerified], Positions.cGroupoid),
   ([kernelVerified], Positions.cCoherent),
   ([kernelVerified], Rosetta.cDagger),
   ([kernelVerified], Rosetta.cCoarse),
   ([kernelVerified], Rosetta.cReversal),
   ([kernelVerified], Rosetta.cDyadic),
   ([kernelVerified], Network.cNetwork),
   ([kernelVerified], Network.cRingIsCycle),
   ([kernelVerified], Winding.cWhole),
   ([kernelVerified], Winding.cProtected),
   ([kernelVerified], Hypotheses.cHypothesis),
   ([kernelVerified], Theories.Shapes.cTolerance),
   ([kernelVerified], Theories.Shapes.cMemoryChain),
   ([kernelVerified], Theories.Shapes.cPolyvagalParity),
   ([kernelVerified], Theories.Shapes.cPotential),
   ([kernelVerified], Theories.Locking.cAdler),
   ([kernelVerified], Theories.Shapes.cLocksOnset),
   ([kernelVerified], Theories.Shapes.cWalkersWindow)]

#labels ledger

/-- The book's claims: its ledger, and the included papers'. -/
def claims : List Claim :=
  ledger.map (·.2) ++ Papers.P3.claims ++ Papers.P1.claims ++ Papers.P20.claims ++ Papers.P11.claims

#status claims

end TTLib.Books.FormalMathematics
