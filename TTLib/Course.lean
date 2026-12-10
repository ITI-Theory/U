/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P10
import TTLib.Papers.P19
import TTLib.Papers.P21
import TTLib.Papers.P22
import TTLib.Papers.P24

/-!
# The course · The Field Atlas: a textbook, its labelled claims against the model

Source: `Part2/book/field-atlas-textbook` (fifteen chapters and six mathematics chapters). The
course has no ledger table: its claims carry their evidence labels inline, in sentences and in each
chapter's summary table. Each labelled claim is a claim here (the label tables, the exercises and
their answers, and chapter 15's account of the labels are not claims, and are left out), chained to
the chapter that carries it or open. Row 43 (the dyadic coupling) is in `TTLib.Course.Dyadic`:
DyadicField cannot share an environment with OSforGFF.
-/

namespace TTLib.Course

open TTLib TTLib.Label TTLib.Books

opaque row4 : Prop

def c4 : Claim where
  id := "Course.response-4"
  text := "That is a historical observation and an `interpretive` reading, not evidence for the \
      model."
  statement := row4

opaque row5 : Prop

def c5 : Claim where
  id := "Course.response-5"
  text := "The first two rows and the last two are `empirical-result`: measured and \
      textbook-standard."
  statement := row5

opaque row6 : Prop

def c6 : Claim where
  id := "Course.response-6"
  text := "That reading is `derived-under-assumptions` as mathematics and `open-hypothesis` as a \
      claim about people: the assumptions are explicit, and the test is whether a memory-weighted \
      kernel predicts measured physiology and behaviour better than a model without memory."
  statement := row6

opaque row7 : Prop

def c7 : Claim where
  id := "Course.frequencies-7"
  text := "Atomic | light from a gas | sharp lines; positions give energies, widths give lifetimes"
  statement := row7

opaque row8 : Prop

def c8 : Claim where
  id := "Course.frequencies-8"
  text := "Whole brain | EEG voltage | broad rhythms (alpha near $10\\,\\mathrm{Hz}$) over a \
      $1/f$ background"
  statement := row8

opaque row9 : Prop

def c9 : Claim where
  id := "Course.frequencies-9"
  text := "Human | interval between heartbeats | low- and high-frequency bands linked to \
      breathing and blood-pressure control"
  statement := row9

opaque row10 : Prop

def c10 : Claim where
  id := "Course.frequencies-10"
  text := "Human | emotional response to music | a response kernel with poles, read from physiology"
  statement := row10

opaque row11 : Prop

def c11 : Claim where
  id := "Course.frequencies-11"
  text := "Planetary | seismograms after a great earthquake | normal modes with $Q$ of hundreds"
  statement := row11

opaque row12 : Prop

def c12 : Claim where
  id := "Course.frequencies-12"
  text := "Cosmological | cosmic microwave background | acoustic peaks in the angular power \
      spectrum"
  statement := row12

opaque row13 : Prop

def c13 : Claim where
  id := "Course.frequencies-13"
  text := "As a way of organising measured spectra this is `interpretive`: it is a mapping, and \
      its value is in the comparisons it makes possible."
  statement := row13

opaque row14 : Prop

def c14 : Claim where
  id := "Course.frequencies-14"
  text := "The specific claim that human affective responses, for example to music, have a kernel \
      whose poles can be measured from physiology and that predicts later responses is an \
      `open-hypothesis`."
  statement := row14

opaque row15 : Prop

def c15 : Claim where
  id := "Course.frequencies-15"
  text := "The programme's pole reading of the ladder is `interpretive`; its affective-kernel \
      claim is an `open-hypothesis` with a stated test."
  statement := row15

opaque row17 : Prop

def c17 : Claim where
  id := "Course.zooming-17"
  text := "The organising idea that the same response grammar appears at every level is \
      `interpretive`: a way of reading many measurements together."
  statement := row17

opaque row18 : Prop

def c18 : Claim where
  id := "Course.zooming-18"
  text := "The stronger claim that particular cross-level transfers predict new measurements is \
      an `open-hypothesis`, and the zoom operator makes it falsifiable."
  statement := row18

opaque row19 : Prop

def c19 : Claim where
  id := "Course.zooming-19"
  text := "Near such points very different systems share exactly the same behaviour: the \
      liquid–gas critical point and the Curie point of a uniaxial magnet have the same critical \
      exponents, an `empirical-result` called **universality**."
  statement := row19

opaque row20 : Prop

def c20 : Claim where
  id := "Course.zooming-20"
  text := "The programme's zoom operator maps six components between levels along four kinds of \
      edge; the cross-level reading is `interpretive`, specific transfers are `open-hypothesis`."
  statement := row20

opaque row22 : Prop

def c22 : Claim where
  id := "Course.zooming-22"
  text := "Before group data are fitted, the transfer is `interpretive` as a modelling choice and \
      the prediction an `open-hypothesis`."
  statement := row22

opaque row23 : Prop

def c23 : Claim where
  id := "Course.atoms-23"
  text := "This is standard physics, surveyed in Penrose's chapters 24–26, and it is \
      `empirical-result` through every particle mass measured to date."
  statement := row23

opaque row24 : Prop

def c24 : Claim where
  id := "Course.atoms-24"
  text := "A spectrum is the pole set of an atom's response"
  statement := row24

opaque row25 : Prop

def c25 : Claim where
  id := "Course.atoms-25"
  text := "A particle is a pole of its field's propagator"
  statement := row25

def c26 : Claim where
  id := "Course.atoms-26"
  text := "The programme's nostalgia pattern lies near an eigenvector of its $W_8$ with \
      eigenvalue 2; the Lean theorem `perceptIsPropagatorPole_nostalgia` checks residual $673/2500$"
  statement := Papers.P1.cPoleNostalgia.statement

instance [h : Witness Papers.P1.cPoleNostalgia] : Witness c26 := .of h.proof
instance [r : Refutation Papers.P1.cPoleNostalgia] : Refutation c26 := .of r.disproof

opaque row27 : Prop

def c27 : Claim where
  id := "Course.atoms-27"
  text := "The entries of $W_8$ describe the couplings in a human body"
  statement := row27

opaque row28 : Prop

def c28 : Claim where
  id := "Course.atoms-28"
  text := "A percept *is* a pole of a somatic propagator"
  statement := row28

opaque row29 : Prop

def c29 : Claim where
  id := "Course.molecules-29"
  text := "Nernst potentials, cable spread and the all-or-none spike"
  statement := row29

opaque row30 : Prop

def c30 : Claim where
  id := "Course.molecules-30"
  text := "A Hopfield network stores patterns as energy minima, up to about $0.14N$"
  statement := row30

def c31 : Claim where
  id := "Course.molecules-31"
  text := "The FM-HN reduces to the standard network when $\\Phi = 0$"
  statement := Papers.P11.cFMHN.statement

instance [h : Witness Papers.P11.cFMHN] : Witness c31 := .of h.proof
instance [r : Refutation Papers.P11.cFMHN] : Refutation c31 := .of r.disproof

def c32 : Claim where
  id := "Course.molecules-32"
  text := "The smooth update tends to Hopfield's sign rule as $\\beta \\to \\infty$"
  statement := Papers.P11.cCorrespondence.statement

instance [h : Witness Papers.P11.cCorrespondence] : Witness c32 := .of h.proof
instance [r : Refutation Papers.P11.cCorrespondence] : Refutation c32 := .of r.disproof

opaque row33 : Prop

def c33 : Claim where
  id := "Course.molecules-33"
  text := "A body-wide somatic field modulates the weights and temperature of limbic memory"
  statement := row33

def c34 : Claim where
  id := "Course.human-34"
  text := "The mathematics is standard and the asymmetry follows from it, so the conditional \
      statement *if a state is a deep valley in such a landscape, then it forms faster than it \
      dissolves* is `derived-under-assumptions`."
  statement := Papers.P10.cKramers.statement

instance [h : Witness Papers.P10.cKramers] : Witness c34 := .of h.proof
instance [r : Refutation Papers.P10.cKramers] : Refutation c34 := .of r.disproof

opaque row35 : Prop

def c35 : Claim where
  id := "Course.human-35"
  text := "Whether distressing states are such valleys, with measurable barriers, is \
      `open-hypothesis`."
  statement := row35

opaque row36 : Prop

def c36 : Claim where
  id := "Course.human-36"
  text := "The correspondence is `interpretive`: it organises the clinical idea in the model's \
      terms, and it becomes testable only when arousal is measured and treated as $D$."
  statement := row36

opaque row37 : Prop

def c37 : Claim where
  id := "Course.human-37"
  text := "Overdamped relaxation, Kramers escape, critical slowing before tipping points"
  statement := row37

def c38 : Claim where
  id := "Course.human-38"
  text := "In an asymmetric landscape, forced entry is fast and noise-driven exit is slow"
  statement := Papers.P10.cKramers.statement

instance [h : Witness Papers.P10.cKramers] : Witness c38 := .of h.proof
instance [r : Refutation Papers.P10.cKramers] : Refutation c38 := .of r.disproof

opaque row39 : Prop

def c39 : Claim where
  id := "Course.human-39"
  text := "Emotional states are valleys of an eight-mode landscape with measurable ridges"
  statement := row39

def c40 : Claim where
  id := "Course.human-40"
  text := "QUANT-EXP-1: annealing reaches the Awe valley; the cold classical run does not"
  statement := Books.cReachability.statement

instance [h : Witness Books.cReachability] : Witness c40 := .of h.proof
instance [r : Refutation Books.cReachability] : Refutation c40 := .of r.disproof

opaque row42 : Prop

def c42 : Claim where
  id := "Course.two-people-42"
  text := "Coupled oscillators phase-lock above a threshold; crowds show a Kuramoto transition"
  statement := row42

opaque row44 : Prop

def c44 : Claim where
  id := "Course.two-people-44"
  text := "Interpersonal attunement is coupling between two somatic landscapes"
  statement := row44

opaque row45 : Prop

def c45 : Claim where
  id := "Course.two-people-45"
  text := "Co-regulated states are the coupled poles of the dyadic propagator"
  statement := row45

opaque row46 : Prop

def c46 : Claim where
  id := "Course.flocks-46"
  text := "Starlings interact with about seven neighbours; turns cross flocks as waves at \
      $20$–$40\\,\\mathrm{m\\,s^{-1}}$"
  statement := row46

opaque row47 : Prop

def c47 : Claim where
  id := "Course.flocks-47"
  text := "Vicsek-type models order below a critical noise; moving agents can order in two \
      dimensions"
  statement := row47

def c48 : Claim where
  id := "Course.flocks-48"
  text := "A single propagator step costs $N^2$ against $NK$, with break-even at $K = N$"
  statement := Papers.P19.cCost.statement

instance [h : Witness Papers.P19.cCost] : Witness c48 := .of h.proof
instance [r : Refutation Papers.P19.cCost] : Refutation c48 := .of r.disproof

opaque row49 : Prop

def c49 : Claim where
  id := "Course.flocks-49"
  text := "Propagator coordination outperforms iterative consensus in deployed swarms"
  statement := row49

opaque row50 : Prop

def c50 : Claim where
  id := "Course.flocks-50"
  text := "A flock's turn and a person's emotional response share one response grammar"
  statement := row50

opaque row51 : Prop

def c51 : Claim where
  id := "Course.earth-51"
  text := "Radiometric ages, plate motions, rate-and-state friction, Gutenberg–Richter statistics"
  statement := row51

opaque row52 : Prop

def c52 : Claim where
  id := "Course.earth-52"
  text := "Ice–albedo feedback can make two stable climates; Snowball Earth episodes occurred"
  statement := row52

opaque row53 : Prop

def c53 : Claim where
  id := "Course.earth-53"
  text := "Climate tipping elements show critical slowing before abrupt change"
  statement := row53

opaque row54 : Prop

def c54 : Claim where
  id := "Course.earth-54"
  text := "Geological path dependence is a slow memory kernel in the programme's grammar"
  statement := row54

opaque row55 : Prop

def c55 : Claim where
  id := "Course.earth-55"
  text := "The same propagator describes accents, flocks and valleys in one landscape"
  statement := row55

opaque row56 : Prop

def c56 : Claim where
  id := "Course.stars-56"
  text := "Stellar temperatures, distances, lifetimes, GPS clock corrections, black-hole ringdowns"
  statement := row56

opaque row57 : Prop

def c57 : Claim where
  id := "Course.stars-57"
  text := "Spiral galaxies have flat rotation curves that require unseen mass"
  statement := row57

opaque row58 : Prop

def c58 : Claim where
  id := "Course.stars-58"
  text := "The programme's field equations reduce to general relativity where gravity has been \
      tested"
  statement := row58

opaque row59 : Prop

def c59 : Claim where
  id := "Course.stars-59"
  text := "Stars, black holes and galaxies are resonators in one response grammar"
  statement := row59

opaque row60 : Prop

def c60 : Claim where
  id := "Course.cosmology-60"
  text := "Expansion, the CMB, acoustic peaks, flatness, $\\Omega$ values from Planck"
  statement := row60

def c61 : Claim where
  id := "Course.cosmology-61"
  text := "$7/11$, $3/11$, $1/22$ and their discrepancy bounds"
  statement := Papers.P21.cPartition.statement ∧ Papers.P22.cFractions.statement

instance [h : Witness Papers.P21.cPartition] [g : Witness Papers.P22.cFractions] : Witness c61 :=
  .of ⟨h.proof, g.proof⟩
instance [r : Refutation Papers.P21.cPartition] : Refutation c61 := .of fun h => r.disproof h.1
instance [r : Refutation Papers.P22.cFractions] : Refutation c61 := .of fun h => r.disproof h.2

opaque row62 : Prop

def c62 : Claim where
  id := "Course.cosmology-62"
  text := "The cosmic budget divides in proportion to the $7 + 3 + 1$ dimension blocks"
  statement := row62

def c63 : Claim where
  id := "Course.cosmology-63"
  text := "The spatial vacuum is pressureless and electrically neutral"
  statement := Papers.P22.cNeutral.statement ∧ Papers.P22.cPressureless.statement

instance [h : Witness Papers.P22.cNeutral] [g : Witness Papers.P22.cPressureless] : Witness c63 :=
  .of ⟨h.proof, g.proof⟩
instance [r : Refutation Papers.P22.cNeutral] : Refutation c63 := .of fun h => r.disproof h.1
instance [r : Refutation Papers.P22.cPressureless] : Refutation c63 := .of fun h => r.disproof h.2

opaque row64 : Prop

def c64 : Claim where
  id := "Course.cosmology-64"
  text := "Dark matter will never be detected non-gravitationally"
  statement := row64

opaque row65 : Prop

def c65 : Claim where
  id := "Course.cosmology-65"
  text := "That reading is `interpretive`."
  statement := row65

def c67 : Claim where
  id := "Course.eleven-dimensions-67"
  text := "The arithmetic is `derived-under-assumptions`; the comparison with the universe is \
      checked against Planck data in @ch:cosmology and tested further in @ch:dark-sectors."
  statement := Papers.P11.cLedger.statement

instance [h : Witness Papers.P11.cLedger] : Witness c67 := .of h.proof
instance [r : Refutation Papers.P11.cLedger] : Refutation c67 := .of r.disproof

def c68 : Claim where
  id := "Course.eleven-dimensions-68"
  text := "The trace arithmetic is formal and checked; reading the seven traceless directions as \
      a broken $G_2$ symmetry of a living system is `derived-under-assumptions` as mathematics \
      and `open-hypothesis` as biology."
  statement := Papers.P24.cDecomposition.statement ∧ Papers.P24.cNorms.statement

instance [h : Witness Papers.P24.cDecomposition] [g : Witness Papers.P24.cNorms] : Witness c68 :=
  .of ⟨h.proof, g.proof⟩
instance [r : Refutation Papers.P24.cDecomposition] : Refutation c68 := .of fun h => r.disproof h.1
instance [r : Refutation Papers.P24.cNorms] : Refutation c68 := .of fun h => r.disproof h.2

def c69 : Claim where
  id := "Course.eleven-dimensions-69"
  text := "Eleven-part bookkeeping | dark-sector fractions measured more precisely, and their \
      behaviour with redshift"
  statement := Papers.P11.cLedger.statement

instance [h : Witness Papers.P11.cLedger] : Witness c69 := .of h.proof
instance [r : Refutation Papers.P11.cLedger] : Refutation c69 := .of r.disproof

def c70 : Claim where
  id := "Course.eleven-dimensions-70"
  text := "Eight-to-seven fold | re-estimating $W_8$ from new data and recomputing trace split, \
      eigenvalues and Frobenius ratio"
  statement := Papers.P24.cDecomposition.statement ∧ Papers.P24.cNorms.statement

instance [h : Witness Papers.P24.cDecomposition] [g : Witness Papers.P24.cNorms] : Witness c70 :=
  .of ⟨h.proof, g.proof⟩
instance [r : Refutation Papers.P24.cDecomposition] : Refutation c70 := .of fun h => r.disproof h.1
instance [r : Refutation Papers.P24.cNorms] : Refutation c70 := .of fun h => r.disproof h.2

opaque row71 : Prop

def c71 : Claim where
  id := "Course.eleven-dimensions-71"
  text := "The bridge from M-theory to the programme's grammar as a whole is therefore an \
      `open-hypothesis`."
  statement := row71

opaque row72 : Prop

def c72 : Claim where
  id := "Course.dark-sectors-72"
  text := "This, measured in thousands of galaxies, is the first anchor for dark matter, an \
      `empirical-result`."
  statement := row72

def c73 : Claim where
  id := "Course.dark-sectors-73"
  text := "The fair summary is the one the programme's own status ledger gives: $\\Omega_\\Lambda \
      = 7/11$ and $\\Omega_{\\mathrm{DM}} = 3/11$ are derived numbers under the sector-count \
      model, `derived-under-assumptions`; their proximity to Planck 2018 is a comparison, not a \
      discovery."
  statement := Papers.P21.cPartition.statement ∧ Papers.P22.cFractions.statement

instance [h : Witness Papers.P21.cPartition] [g : Witness Papers.P22.cFractions] : Witness c73 :=
  .of ⟨h.proof, g.proof⟩
instance [r : Refutation Papers.P21.cPartition] : Refutation c73 := .of fun h => r.disproof h.1
instance [r : Refutation Papers.P22.cFractions] : Refutation c73 := .of fun h => r.disproof h.2

opaque row74 : Prop

def c74 : Claim where
  id := "Course.dark-sectors-74"
  text := "Dark matter and dark energy exist as measured | (the evidence above is independent and \
      repeated)"
  statement := row74

def c75 : Claim where
  id := "Course.dark-sectors-75"
  text := "$\\Omega_\\Lambda = 7/11$, $\\Omega_{\\mathrm{DM}} = 3/11$ under the sector count | \
      the arithmetic or the assumptions are wrong; Lean checks the arithmetic"
  statement := Papers.P21.cPartition.statement ∧ Papers.P22.cFractions.statement

instance [h : Witness Papers.P21.cPartition] [g : Witness Papers.P22.cFractions] : Witness c75 :=
  .of ⟨h.proof, g.proof⟩
instance [r : Refutation Papers.P21.cPartition] : Refutation c75 := .of fun h => r.disproof h.1
instance [r : Refutation Papers.P22.cFractions] : Refutation c75 := .of fun h => r.disproof h.2

opaque row76 : Prop

def c76 : Claim where
  id := "Course.dark-sectors-76"
  text := "These fractions describe our universe | $H(z)$, growth, lensing or CMB peaks disagree; \
      $6.6\\sigma$ already against $7/11$ alone"
  statement := row76

opaque row77 : Prop

def c77 : Claim where
  id := "Course.dark-sectors-77"
  text := "Dark matter is gravitational only | a dark-matter particle is detected directly"
  statement := row77

opaque row79 : Prop

def c79 : Claim where
  id := "Course.dark-sectors-79"
  text := "The fractions are `derived-under-assumptions`; their application to our universe is an \
      `open-hypothesis`."
  statement := row79

def c88 : Claim where
  id := "Course.evidence-88"
  text := "In the eight-mode model, cold classical dynamics stays trapped; quantum annealing \
      reaches the target basin in the tested cases"
  statement := Books.cReachability.statement

instance [h : Witness Books.cReachability] : Witness c88 := .of h.proof
instance [r : Refutation Books.cReachability] : Refutation c88 := .of r.disproof

opaque row89 : Prop

def c89 : Claim where
  id := "Course.evidence-89"
  text := "The landscape's valleys are emotional states"
  statement := row89

opaque row90 : Prop

def c90 : Claim where
  id := "Course.evidence-90"
  text := "Nervous systems use quantum dynamics of this kind"
  statement := row90

opaque row91 : Prop

def c91 : Claim where
  id := "Course.evidence-91"
  text := "The grammar claims a shared *form* of description, not a shared *substance*: \
      `interpretive` as an organising idea, and testable only row by row."
  statement := row91

def c92 : Claim where
  id := "Course.evidence-92"
  text := "QUANT-EXP-1 is a `simulated` result about a model; its biological reading is an \
      `open-hypothesis` and it makes no clinical claim."
  statement := Books.cReachability.statement

instance [h : Witness Books.cReachability] : Witness c92 := .of h.proof
instance [r : Refutation Books.cReachability] : Refutation c92 := .of r.disproof

opaque row97 : Prop

def c97 : Claim where
  id := "Course.numbers-97"
  text := "The exponent $3/4$ is neither the $2/3$ of pure surface scaling nor the $1$ of pure \
      volume scaling; why it takes this value is still debated, so in this course's language it \
      is an `empirical-result` without an agreed derivation."
  statement := row97

/-- The course's labelled claims, in the order of the chapters. -/
def ledger : List (List Label × Claim) :=
  [([interpretive], c4),
   ([empiricalResult], c5),
   ([derivedUnderAssumptions, openHypothesis], c6),
   ([empiricalResult], c7),
   ([empiricalResult], c8),
   ([empiricalResult], c9),
   ([openHypothesis], c10),
   ([empiricalResult], c11),
   ([empiricalResult], c12),
   ([interpretive], c13),
   ([openHypothesis], c14),
   ([interpretive, openHypothesis], c15),
   ([interpretive], c17),
   ([openHypothesis], c18),
   ([empiricalResult], c19),
   ([interpretive, openHypothesis], c20),
   ([interpretive, openHypothesis], c22),
   ([empiricalResult], c23),
   ([empiricalResult], c24),
   ([empiricalResult], c25),
   ([kernelVerified], c26),
   ([openHypothesis], c27),
   ([interpretive], c28),
   ([empiricalResult], c29),
   ([sourced], c30),
   ([kernelVerified], c31),
   ([kernelVerified], c32),
   ([openHypothesis], c33),
   ([kernelVerified], c34),
   ([openHypothesis], c35),
   ([interpretive], c36),
   ([empiricalResult], c37),
   ([kernelVerified], c38),
   ([openHypothesis], c39),
   ([simulated], c40),
   ([empiricalResult], c42),
   ([openHypothesis], c44),
   ([interpretive], c45),
   ([empiricalResult], c46),
   ([sourced], c47),
   ([kernelVerified], c48),
   ([openHypothesis], c49),
   ([interpretive], c50),
   ([empiricalResult], c51),
   ([empiricalResult], c52),
   ([openHypothesis], c53),
   ([interpretive], c54),
   ([openHypothesis], c55),
   ([empiricalResult], c56),
   ([empiricalResult], c57),
   ([openHypothesis], c58),
   ([interpretive], c59),
   ([empiricalResult], c60),
   ([kernelVerified], c61),
   ([openHypothesis], c62),
   ([openHypothesis], c63),
   ([openHypothesis], c64),
   ([interpretive], c65),
   ([kernelVerified], c67),
   ([kernelVerified, openHypothesis], c68),
   ([kernelVerified], c69),
   ([kernelVerified, openHypothesis], c70),
   ([openHypothesis], c71),
   ([empiricalResult], c72),
   ([kernelVerified], c73),
   ([empiricalResult], c74),
   ([kernelVerified], c75),
   ([openHypothesis], c76),
   ([openHypothesis], c77),
   ([derivedUnderAssumptions, openHypothesis], c79),
   ([simulated], c88),
   ([interpretive], c89),
   ([openHypothesis], c90),
   ([interpretive], c91),
   ([simulated, openHypothesis], c92),
   ([empiricalResult], c97)]

#labels ledger

/-- The course's claims. -/
def claims : List Claim := ledger.map (·.2)

#status claims

end TTLib.Course
