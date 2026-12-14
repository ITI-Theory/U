/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P4
import TTLib.Papers.P6
import TTLib.Papers.P8
import TTLib.Papers.P9
import TTLib.Papers.P26
import TTLib.Books.MusicArts.ChoraleJudge
import TTLib.Books.MusicArts.DeamJudge
import TTLib.Books.MusicArts.CadenceJudge
import TTLib.Theories.DecidableStats

/-!
# Music and the arts · the Fractal Thesis's book

A book restates the papers: each ledger row is chained to the chapter that carries it, to the
programme's Lean as stated there (`type_of%`), or to the books' common claims; open rows are
readings, hypotheses and sourced results the model does not record.

Source: `books/T-Theory/music-arts/book-music-arts.md`. Includes: P9, P8, P6, P4, P26.
-/

namespace TTLib.Books.MusicArts

open TTLib TTLib.Label TTLib.Books

opaque row1 : Prop

def c1 : Claim where
  id := "MusicArts.ledger-1"
  text := "BRECVEMA is treated as a mechanism taxonomy, not a mood list."
  statement := row1

opaque row2 : Prop

def c2 : Claim where
  id := "MusicArts.ledger-2"
  text := "The finite music-affect model uses a 16-component somatic/cognitive affect state."
  statement := row2

def c3 : Claim where
  id := "MusicArts.ledger-3"
  text := "The model uses Hopfield/Langevin-style energy and response dynamics."
  statement := Papers.P9.cEnergy.statement

instance [h : Witness Papers.P9.cEnergy] : Witness c3 := .of h.proof
instance [r : Refutation Papers.P9.cEnergy] : Refutation c3 := .of r.disproof

opaque row4 : Prop

def c4 : Claim where
  id := "MusicArts.ledger-4"
  text := "Brainstem reflex maps to a transient forcing term $J(t)$."
  statement := row4

opaque row5 : Prop

def c5 : Claim where
  id := "MusicArts.ledger-5"
  text := "Rhythmic entrainment maps to damping and phase locking."
  statement := row5

opaque row6 : Prop

def c6 : Claim where
  id := "MusicArts.ledger-6"
  text := "Evaluative conditioning maps to bias-vector shifts."
  statement := row6

opaque row7 : Prop

def c7 : Claim where
  id := "MusicArts.ledger-7"
  text := "Emotional contagion maps to interpersonal coupling $\\kappa$."
  statement := row7

opaque row8 : Prop

def c8 : Claim where
  id := "MusicArts.ledger-8"
  text := "Visual imagery maps to an endogenous source $J_{\\mathrm{internal}}(t)$."
  statement := row8

opaque row9 : Prop

def c9 : Claim where
  id := "MusicArts.ledger-9"
  text := "Episodic memory maps to the memory kernel $K(\\tau)$."
  statement := row9

opaque row10 : Prop

def c10 : Claim where
  id := "MusicArts.ledger-10"
  text := "Musical expectancy maps to transient wells and barriers $\\Delta V$."
  statement := row10

opaque row11 : Prop

def c11 : Claim where
  id := "MusicArts.ledger-11"
  text := "Aesthetic judgement maps to appraisal and bias update."
  statement := row11

opaque row12 : Prop

def c12 : Claim where
  id := "MusicArts.ledger-12"
  text := "The music-affect pilot is exploratory and not confirmatory."
  statement := row12

def c13 : Claim where
  id := "MusicArts.ledger-13"
  text := "*The Tensor* defines an artwork as an emotional score rendered through a medium."
  statement := Papers.P8.cTable.statement

instance [h : Witness Papers.P8.cTable] : Witness c13 := .of h.proof
instance [r : Refutation Papers.P8.cTable] : Refutation c13 := .of r.disproof

opaque row14 : Prop

def c14 : Claim where
  id := "MusicArts.ledger-14"
  text := "The score is not the viewer's actual felt state."
  statement := row14

opaque row15 : Prop

def c15 : Claim where
  id := "MusicArts.ledger-15"
  text := "Art as guided attractor traversal is a field-aesthetic thesis."
  statement := row15

opaque row16 : Prop

def c16 : Claim where
  id := "MusicArts.ledger-16"
  text := "The Soma Machine MVP is non-medical and educational."
  statement := row16

opaque row17 : Prop

def c17 : Claim where
  id := "MusicArts.ledger-17"
  text := "The MVP's body grid is a design map pending body-map audit."
  statement := row17

opaque row18 : Prop

def c18 : Claim where
  id := "MusicArts.ledger-18"
  text := "Cross-scale mirror profiles must not assert non-human human emotion."
  statement := row18

opaque row19 : Prop

def c19 : Claim where
  id := "MusicArts.ledger-19"
  text := "[T]-Theory art propagation is not validation of physical claims."
  statement := row19

opaque row20 : Prop

def c20 : Claim where
  id := "MusicArts.ledger-20"
  text := "Clinical or therapeutic uses require independent evidence beyond this volume."
  statement := row20

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([interpretive], c1),
   ([interpretive], c2),
   ([kernelVerified], c3),
   ([openHypothesis], c4),
   ([openHypothesis], c5),
   ([openHypothesis], c6),
   ([openHypothesis], c7),
   ([openHypothesis], c8),
   ([openHypothesis], c9),
   ([openHypothesis], c10),
   ([openHypothesis], c11),
   ([empiricalResult], c12),
   ([kernelVerified], c13),
   ([interpretive], c14),
   ([interpretive], c15),
   ([interpretive], c16),
   ([interpretive], c17),
   ([interpretive], c18),
   ([interpretive], c19),
   ([openHypothesis], c20),
   ([empiricalResult], ChoraleJudge.cArchMean),
   ([empiricalResult], DeamJudge.cB0),
   ([empiricalResult], DeamJudge.cR2),
   ([empiricalResult], DeamJudge.cR3),
   ([empiricalResult], CadenceJudge.cS1),
   ([kernelVerified], Theories.DecidableStats.cKth)]

#labels ledger

/-- The book's claims: its ledger, and the included papers'. -/
def claims : List Claim :=
  ledger.map (·.2) ++ Papers.P9.claims ++ Papers.P8.claims ++ Papers.P6.claims ++ Papers.P4.claims ++ Papers.P26.claims
  ++ [ChoraleJudge.cC1, ChoraleJudge.cC2, ChoraleJudge.cC3, DeamJudge.cB1, DeamJudge.cB2, DeamJudge.cR1, CadenceJudge.cS2]

#status claims

end TTLib.Books.MusicArts
