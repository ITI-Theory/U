/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P4
import TTLib.Papers.P12
import TTLib.Papers.P16
import TTLib.Papers.P17
import TTLib.Papers.P19
import TTLib.Books.SocialScience.ConventionsJudge
import TTLib.Books.SocialScience.NamingMemoryJudge
import TTLib.Books.SocialScience.RapportJudge
import TTLib.Theories.Conventions

/-!
# Social science · the Fractal Thesis's book

A book restates the papers: each ledger row is chained to the chapter that carries it, to the
programme's Lean as stated there (`type_of%`), or to the books' common claims; open rows are
readings, hypotheses and sourced results the model does not record. Row 5 (the dyadic
propagator) is in `TTLib.Books.SocialScience.Dyadic`: DyadicField cannot share an environment
with OSforGFF.

Source: `books/T-Theory/social-science/book-social-science.md`. Includes: P16, P19, P17, P4, P1.
-/

namespace TTLib.Books.SocialScience

open TTLib TTLib.Label TTLib.Books

opaque row1 : Prop

def c1 : Claim where
  id := "SocialScience.ledger-1"
  text := "The Rapport Propagator is a proposed social interaction kernel for dyadic and group \
      coupling."
  statement := row1

opaque row2 : Prop

def c2 : Claim where
  id := "SocialScience.ledger-2"
  text := "The book works mainly across the levels of its placement in the series (TTLib.Books.Series), from \
      dyads to regional/institutional fields."
  statement := row2

def c3 : Claim where
  id := "SocialScience.ledger-3"
  text := "Hopfield energy and Langevin notation provide the finite affective model imported into \
      social readings."
  statement := Papers.P2.cRecap.statement

instance [h : Witness Papers.P2.cRecap] : Witness c3 := .of h.proof
instance [r : Refutation Papers.P2.cRecap] : Refutation c3 := .of r.disproof

opaque row4 : Prop

def c4 : Claim where
  id := "SocialScience.ledger-4"
  text := "Rapport as Huygens/Kuramoto-like locking is a structured modelling proposal, not a \
      completed empirical identity."
  statement := row4

opaque row6 : Prop

def c6 : Claim where
  id := "SocialScience.ledger-6"
  text := "Real interpersonal rapport requires measurement beyond the formal dyadic operator."
  statement := row6

opaque row7 : Prop

def c7 : Claim where
  id := "SocialScience.ledger-7"
  text := "Social intelligence as a spectral gap should be narrowed to dyadic coupling bandwidth \
      until validated."
  statement := row7

opaque row8 : Prop

def c8 : Claim where
  id := "SocialScience.ledger-8"
  text := "Neurodivergent sociality as Arnold tongue geometry is a respectful modelling \
      hypothesis, not diagnosis."
  statement := row8

opaque row9 : Prop

def c9 : Claim where
  id := "SocialScience.ledger-9"
  text := "Social trust as network spectral gap is a hypothesis about coordination capacity, not \
      a full definition of trust."
  statement := row9

opaque row10 : Prop

def c10 : Claim where
  id := "SocialScience.ledger-10"
  text := "Geographic diffusion of dialect features can be modelled with kernels, thresholds, and \
      boundary conditions."
  statement := row10

opaque row11 : Prop

def c11 : Claim where
  id := "SocialScience.ledger-11"
  text := "Cultural boundaries as interference nodes are testable only when alternative \
      explanations are modelled."
  statement := row11

def c12 : Claim where
  id := "SocialScience.ledger-12"
  text := "The swarm cost theorem $N^2<NK$ for $K>N$ is a narrow arithmetic result."
  statement := type_of% @SomaField.SwarmPropagator.propagator_beats_classical

instance : Witness c12 := .of @SomaField.SwarmPropagator.propagator_beats_classical

def c13 : Claim where
  id := "SocialScience.ledger-13"
  text := "Global optimality of a Green's-function coordination update depends on assumptions \
      beyond the arithmetic theorem."
  statement := Papers.P12.cSwarmRepaired.statement

instance [h : Witness Papers.P12.cSwarmRepaired] : Witness c13 := .of h.proof
instance [r : Refutation Papers.P12.cSwarmRepaired] : Refutation c13 := .of r.disproof

opaque row14 : Prop

def c14 : Claim where
  id := "SocialScience.ledger-14"
  text := "Organisational routines can be read as stored propagators only by analogy unless \
      measurable coordination predictions follow."
  statement := row14

opaque row15 : Prop

def c15 : Claim where
  id := "SocialScience.ledger-15"
  text := "Synchrony is not automatically good; it may support solidarity, coercion, ritual, \
      conflict, or domination."
  statement := row15

opaque row16 : Prop

def c16 : Claim where
  id := "SocialScience.ledger-16"
  text := "The programme's social mappings do not replace ethnography, history, institutional \
      analysis, or critical theory."
  statement := row16

opaque row17 : Prop

def c17 : Claim where
  id := "SocialScience.ledger-17"
  text := "QUANT-EXP-1 and cosmology results are not direct evidence for social-science claims."
  statement := row17

opaque row19 : Prop

def c19 : Claim where
  id := "SocialScience.ledger-19"
  text := "A valid social extension requires independent operationalisation of variables such as \
      trust, rapport, and coupling."
  statement := row19

opaque row20 : Prop

def c20 : Claim where
  id := "SocialScience.ledger-20"
  text := "A plural-method research programme is required: sensors, surveys, networks, \
      experiments, ethnography, and history."
  statement := row20

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([openHypothesis], c1),
   ([interpretive], c2),
   ([kernelVerified], c3),
   ([openHypothesis], c4),
   ([openHypothesis], c6),
   ([interpretive], c7),
   ([openHypothesis], c8),
   ([openHypothesis], c9),
   ([openHypothesis], c10),
   ([openHypothesis], c11),
   ([kernelVerified], c12),
   ([derivedUnderAssumptions], c13),
   ([interpretive], c14),
   ([interpretive], c15),
   ([interpretive], c16),
   ([interpretive], c17),
   ([kernelVerified], cLean),
   ([openHypothesis], c19),
   ([interpretive], c20),
   ([empiricalResult], ConventionsJudge.cL2),
   ([empiricalResult], ConventionsJudge.cL3),
   ([simulated], NamingMemoryJudge.cC1),
   ([simulated], NamingMemoryJudge.cC2),
   ([simulated], NamingMemoryJudge.cC3),
   ([kernelVerified], Theories.Conventions.cTwoBasins),
   ([kernelVerified], Theories.Conventions.cThreshold),
   ([kernelVerified], Theories.Conventions.cMemory)]

#labels ledger

/-- The book's claims: its ledger, and the included papers'. -/
def claims : List Claim :=
  ledger.map (·.2) ++ Papers.P16.claims ++ Papers.P19.claims ++ Papers.P17.claims ++ Papers.P4.claims ++ Papers.P1.claims
  ++ [Theories.Conventions.cPremise, ConventionsJudge.cL1, RapportJudge.cN1, RapportJudge.cN2, RapportJudge.cN3]

#status claims

end TTLib.Books.SocialScience
