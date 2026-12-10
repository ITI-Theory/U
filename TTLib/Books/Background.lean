/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P1.Cyc
import TTLib.Papers.P10
import TTLib.Papers.P21
import TTLib.Papers.SH1
import Einstein1905

/-!
# Background · Book 0, its verdicts against the model

Source: `books/T-Theory/background/book-background.md`. The book has no ledger table: each entry
ends with the method's verdict and its evidence label, sometimes two (the counts and the reading,
the finding and the memory reading). Each label is a claim here, chained to the chapter, the
fishing (`sherlock/Fishing`) or the backtest that carries it; the readings and the open method
rows (COID-...) are open. The book's chronicles (the chats' threads) come with the chat model
(ISS-126).
-/

namespace TTLib.Books.Background

open TTLib TTLib.Label TTLib.Books

def c1 : Claim where
  id := "Background.usf-counts"
  text := "The eleven dimensions counted as 4 + 3 + 1 + 3 (P20) and as 7 + 3 + 1 (P21): \
      arithmetic, kernel-checked."
  statement := Papers.P20.cEleven.statement ∧ Papers.P11.cLedger.statement

instance [h : Witness Papers.P20.cEleven] [g : Witness Papers.P11.cLedger] : Witness c1 := .of ⟨h.proof, g.proof⟩
instance [r : Refutation Papers.P20.cEleven] : Refutation c1 := .of fun h => r.disproof h.1

opaque row2 : Prop

def c2 : Claim where
  id := "Background.usf-reading"
  text := "That the dimensions are these is the programme's modelling choice."
  statement := row2

def c3 : Claim where
  id := "Background.zoom-structure"
  text := "The level hierarchy is a formal structure in Lean."
  statement := Nonempty (type_of% @SomaField.Universal.hierarchy_4_lt_8) ∧
    Nonempty (type_of% @SomaField.Universal.hierarchy_8_lt_11)

instance : Witness c3 := .of ⟨⟨@SomaField.Universal.hierarchy_4_lt_8⟩,
    ⟨@SomaField.Universal.hierarchy_8_lt_11⟩⟩

opaque row4 : Prop

def c4 : Claim where
  id := "Background.zoom-grammar"
  text := "That one response grammar holds at every level is an organising idea, testable level \
      by level."
  statement := row4

opaque row5 : Prop

def c5 : Claim where
  id := "Background.televator"
  text := "The Televator is a design for navigation, not a claim about nature."
  statement := row5

def c6 : Claim where
  id := "Background.green-physics"
  text := "The screened (Yukawa) response solves the static operator with a mass term, does not \
      oscillate, and becomes Newton's 1/r as k -> 0."
  statement := Nonempty (type_of% @Fishing.Gravity.yukawa_solves) ∧
    Nonempty (type_of% @Fishing.Gravity.yukawa_not_oscillating) ∧
    Nonempty (type_of% @Fishing.Gravity.newton_limit)

instance : Witness c6 := .of ⟨⟨@Fishing.Gravity.yukawa_solves⟩,
    ⟨@Fishing.Gravity.yukawa_not_oscillating⟩,
    ⟨@Fishing.Gravity.newton_limit⟩⟩

opaque row7 : Prop

def c7 : Claim where
  id := "Background.green-reading"
  text := "Gravity read as the field's static response to a mass (COID-GRAV-1: five open \
      assumptions)."
  statement := row7

def c8 : Claim where
  id := "Background.kg-finding"
  text := "The memory kernel does not solve the real-time equation; it is the field's Euclidean \
      correlation."
  statement := ¬ Papers.P10.cKernel.statement ∧ Papers.P10.cEuclidean.statement

instance [r : Refutation Papers.P10.cKernel] [h : Witness Papers.P10.cEuclidean] : Witness c8 :=
  .of ⟨r.disproof, h.proof⟩

opaque row9 : Prop

def c9 : Claim where
  id := "Background.kg-memory"
  text := "The kernel read as a memory in real time: the damped equation's (a term γ∂ₜφ added), whose \
      solutions are proved to decay as e^{-γt/2}; whether the field is damped so is open (decided 9 Dec: both \
      readings kept)."
  statement := (Nonempty (type_of% @Fishing.KleinGordon.damped_solves) ∧
    Nonempty (type_of% @Fishing.KleinGordon.damped_envelope)) ∧ row9

opaque row10 : Prop

def c10 : Claim where
  id := "Background.kk"
  text := "The limbic dimension D8 as a Kaluza-Klein orbifold (COID-KK-1)."
  statement := row10

def c11 : Claim where
  id := "Background.budget-arithmetic"
  text := "The budget's arithmetic: 7/11 + 3/11 + 1/22 falls 1/22 short, 7/11 lies more than 6.5 \
      sigma below Planck, 15/22 within 0.4 sigma, and a grid of 22nds comes that close about 13 \
      per cent of the time."
  statement := Nonempty (type_of% @Fishing.Cosmology.budget_short) ∧
    Nonempty (type_of% @Fishing.Cosmology.published_misses) ∧
    Nonempty (type_of% @Fishing.Cosmology.flat_fit) ∧
    Nonempty (type_of% @Fishing.Cosmology.chance)

instance : Witness c11 := .of ⟨⟨@Fishing.Cosmology.budget_short⟩,
    ⟨@Fishing.Cosmology.published_misses⟩,
    ⟨@Fishing.Cosmology.flat_fit⟩,
    ⟨@Fishing.Cosmology.chance⟩⟩

opaque row12 : Prop

def c12 : Claim where
  id := "Background.budget-counting"
  text := "The cosmological fractions as dimension counting (COID-COSMO-2, registered for the \
      next surveys)."
  statement := row12

opaque row13 : Prop

def c13 : Claim where
  id := "Background.wkb"
  text := "Tunnelling between the limbic wells (COID-WKB-1: three open assumptions)."
  statement := row13

opaque row14 : Prop

def c14 : Claim where
  id := "Background.kramers"
  text := "A trauma state's persistence as Kramers escape (COID-KRAMERS-1: three open assumptions)."
  statement := row14

def c15 : Claim where
  id := "Background.einstein-derivation"
  text := "Einstein's 1905 argument, compiled: the mass loss L/c^2, every assumption witnessed \
      (COID-EINSTEIN-1905)."
  statement := Nonempty (type_of% @Backtest.Einstein1905.einstein_1905)

instance : Witness c15 := .of ⟨@Backtest.Einstein1905.einstein_1905⟩

opaque row16 : Prop

def c16 : Claim where
  id := "Background.einstein-measurement"
  text := "Mass-energy equivalence confirmed to four parts in 10^7 (Rainville et al. 2005)."
  statement := row16

opaque row17 : Prop

def c17 : Claim where
  id := "Background.adler"
  text := "Rapport as frequency locking between two people's rhythms (COID-ADLER-1)."
  statement := row17

opaque row18 : Prop

def c18 : Claim where
  id := "Background.clinical"
  text := "The clinical operators (autism with C-PTSD as high beta, ADHD as a flat landscape): a \
      model and a reading, not medical advice."
  statement := row18

opaque row19 : Prop

def c19 : Claim where
  id := "Background.fiedler"
  text := "The social quotient as a community's synchronisation rate, lambda_2 (COID-SQ-1)."
  statement := row19

opaque row20 : Prop

def c20 : Claim where
  id := "Background.nash"
  text := "Game theory as attractor dynamics: the social game has an exact potential (COID-NASH-1)."
  statement := row20

opaque row21 : Prop

def c21 : Claim where
  id := "Background.gutenberg-richter"
  text := "b close to 1 derived from the field at a critical point (COID-GR-1; its two premises \
      conflict at the critical point)."
  statement := row21

opaque row22 : Prop

def c22 : Claim where
  id := "Background.abduction-philosophy"
  text := "The methodology's loop is abductive (Peirce)."
  statement := row22

def c23 : Claim where
  id := "Background.abduction-model"
  text := "The loop as a Lean model: an import transfers only through its target check."
  statement := Nonempty (type_of% @TTLib.Chapters.Method.Import.transfer.{0, 0})

instance : Witness c23 := .of ⟨@TTLib.Chapters.Method.Import.transfer.{0, 0}⟩

opaque row24 : Prop

def c24 : Claim where
  id := "Background.falsification"
  text := "The failure ledger is public: rows falsified, a closure registered before the data."
  statement := row24

def c25 : Claim where
  id := "Background.structure"
  text := "Run as structure mapping, one 'same structure' claim hides a contradiction (SH1): it \
      stays inside its microtheory."
  statement := Papers.SH1.cContained.statement

instance [h : Witness Papers.SH1.cContained] : Witness c25 := .of h.proof
instance [r : Refutation Papers.SH1.cContained] : Refutation c25 := .of r.disproof

opaque row26 : Prop

def c26 : Claim where
  id := "Background.brecvema"
  text := "The eight BRECVEMA mechanisms read as inputs to the field: a design, not a derivation."
  statement := row26

def c28 : Claim where
  id := "Background.cyc"
  text := "A result against OpenCyc holds under OpenCyc's facts and the chosen mapping."
  statement := Papers.P1.Cyc.cFeelings.statement

instance [h : Witness Papers.P1.Cyc.cFeelings] : Witness c28 := .of h.proof
instance [r : Refutation Papers.P1.Cyc.cFeelings] : Refutation c28 := .of r.disproof

opaque row29 : Prop

def c29 : Claim where
  id := "Background.qp"
  text := "Qualitative process theory: a tool of the compiler's front end, not a row."
  statement := row29

/-- The verdicts, entry by entry, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([kernelVerified], c1),
   ([interpretive], c2),
   ([kernelVerified], c3),
   ([interpretive], c4),
   ([interpretive], c5),
   ([kernelVerified], c6),
   ([openHypothesis], c7),
   ([kernelVerified], c8),
   ([openHypothesis], c9),
   ([openHypothesis], c10),
   ([kernelVerified], c11),
   ([openHypothesis], c12),
   ([openHypothesis], c13),
   ([openHypothesis], c14),
   ([kernelVerified], c15),
   ([empiricalResult], c16),
   ([openHypothesis], c17),
   ([interpretive], c18),
   ([openHypothesis], c19),
   ([openHypothesis], c20),
   ([openHypothesis], c21),
   ([interpretive], c22),
   ([kernelVerified], c23),
   ([interpretive], c24),
   ([derivedUnderAssumptions], c25),
   ([interpretive], c26),
   ([kernelVerified], Books.cLean),
   ([derivedUnderAssumptions], c28),
   ([interpretive], c29)]

#labels ledger

/-- The volume's claims: its verdicts. -/
def claims : List Claim := ledger.map (·.2)

#status claims

end TTLib.Books.Background
