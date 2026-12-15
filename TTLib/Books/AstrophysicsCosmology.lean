/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Books.Physics.GravityJudge
import TTLib.Books.AstrophysicsCosmology.Dial
import TTLib.Books.AstrophysicsCosmology.Bathtubs
import TTLib.Books.AstrophysicsCosmology.Friction
import TTLib.Books.Physics.Slowing
import TTLib.Books.Physics.SkyJudge
import TTLib.Books.AstrophysicsCosmology.Spine
import TTLib.Books.AstrophysicsCosmology.RotationJudge
import TTLib.Books.AstrophysicsCosmology.PlugCJudge
import TTLib.Books.AstrophysicsCosmology.PlugFJudge
import TTLib.Books.AstrophysicsCosmology.TwoRoles
import TTLib.Books.AstrophysicsCosmology.ClusterJudge
import TTLib.Books.AstrophysicsCosmology.RingdownJudge
import TTLib.Books.AstrophysicsCosmology.Native
import TTLib.Books.AstrophysicsCosmology.BackgroundJudge
import TTLib.Books.AstrophysicsCosmology.FirstSecond
import TTLib.Chapters.MTheoryWeb

/-!
# Astrophysics and Cosmology · the missing book (ISS-114)

The levels above the planet: each ledger row chained to the Lean that carries it, or open (a reading, a sourced
result the model does not record). Source: `books/T-Theory/astrophysics-cosmology/book-astrophysics-cosmology.md`.
-/

namespace TTLib.Books.AstrophysicsCosmology

open TTLib TTLib.Label TTLib.Books

opaque rowRingdown : Prop

def cRingdown : Claim where
  id := "AstrophysicsCosmology.ringdown-poles"
  text := "Ringdowns are sums of quasinormal modes, the poles of the perturbation equation's Green's function; the \
    grammar's description is general relativity's."
  statement := rowRingdown

opaque rowAcoustic : Prop

def cAcousticRing : Claim where
  id := "AstrophysicsCosmology.acoustic-green"
  text := "The baryon acoustic peak is the Green's function of the early plasma: a point-like perturbation's expanding \
    shell, frozen at decoupling."
  statement := rowAcoustic

opaque rowEquivalence : Prop

def cEquivalence : Claim where
  id := "AstrophysicsCosmology.equivalence"
  text := "Gravity is removable by a change of frame only locally; what no frame removes, the tidal part, is curvature."
  statement := rowEquivalence

opaque rowInside : Prop

def cInside : Claim where
  id := "AstrophysicsCosmology.observer-inside"
  text := "At the largest and the most personal scales the observer is inside the system observed: a structural \
    parallel, no causal link."
  statement := rowInside

opaque rowFuzzy : Prop

def cFuzzy : Claim where
  id := "AstrophysicsCosmology.oscillating-dark-matter"
  text := "An oscillating scalar field acts as pressureless dark matter (Turner 1983; fuzzy dark matter)."
  statement := rowFuzzy

opaque rowWhyNow : Prop

def cWhyNow : Claim where
  id := "AstrophysicsCosmology.why-now"
  text := "Constant budget fractions can match the evolving observed shares at one epoch only: the programme owes an \
    account of why now."
  statement := rowWhyNow

opaque rowSwitchOn : Prop

def cSwitchOn : Claim where
  id := "AstrophysicsCosmology.levels-switch-on"
  text := "Each dial level switching on when the Hubble rate falls below its rate is a hypothesis; the top level's \
    sitting at today's edge is built in, not evidence."
  statement := rowSwitchOn

opaque rowVacuum : Prop

def cVacuum : Claim where
  id := "AstrophysicsCosmology.vacuum-everywhere"
  text := "The compact seven's vacuum as dark energy fills all space on the programme's reading; its seven-elevenths \
    share failed every dataset tested."
  statement := rowVacuum

opaque rowBelowThreshold : Prop

def cBelowThreshold : Claim where
  id := "AstrophysicsCosmology.below-threshold"
  text := "By the programme's own threshold, a smooth vacuum amplitude is below awareness: the dimensions of mind \
    everywhere, not a mind."
  statement := rowBelowThreshold

opaque rowLimbicGap : Prop

def cLimbicGap : Claim where
  id := "AstrophysicsCosmology.limbic-gap"
  text := "In the ekpyrotic model the big bang is two boundary worlds colliding across M-theory's interval; read in \
    the programme's labels, the universe's limbic flood. A likeness of shape, no causal link."
  statement := rowLimbicGap

opaque rowSpine : Prop

def cSpine : Claim where
  id := "AstrophysicsCosmology.spine"
  text := "At most levels above the planet the grammar is physics' own language or silent; its own claims there (the \
    zoom as mass, the budget's split) have failed so far."
  statement := rowSpine

def ledger : List (List Label × Claim) :=
  [([kernelVerified], Physics.GravityJudge.cNewton),
   ([empiricalResult], Physics.GravityJudge.cMassless),
   ([kernelVerified], Dial.cCorrected),
   ([kernelVerified], Dial.cAgree),
   ([kernelVerified], Dial.cRanges),
   ([kernelVerified], FirstSecond.cClimb),
   ([kernelVerified], FirstSecond.cLadder),
   ([kernelVerified], FirstSecond.cQuench),
   ([kernelVerified], Dial.cAcoustic),
   ([empiricalResult], Bathtubs.cBathtubs),
   ([kernelVerified], Physics.Slowing.cBounds),
   ([kernelVerified], Friction.cOscillates),
   ([kernelVerified], TwoRoles.cTwoRoles),
   ([kernelVerified], Native.cLinewidth),
   ([kernelVerified], Native.cGrowth),
   ([sourced], cFuzzy),
   ([interpretive], cWhyNow),
   ([openHypothesis], cSwitchOn),
   ([empiricalResult], RotationJudge.cS1),
   ([empiricalResult], RotationJudge.cS2),
   ([empiricalResult], RotationJudge.cS3),
   ([empiricalResult], PlugCJudge.cC1),
   ([empiricalResult], PlugCJudge.cC2),
   ([empiricalResult], PlugFJudge.cTrained),
   ([empiricalResult], PlugFJudge.cF1),
   ([empiricalResult], PlugFJudge.cF2),
   ([empiricalResult], PlugFJudge.cF3),
   ([empiricalResult], ClusterJudge.cX2),
   ([empiricalResult], ClusterJudge.cX3),
   ([empiricalResult], RingdownJudge.cFour),
   ([empiricalResult], BackgroundJudge.cG2),
   ([empiricalResult], BackgroundJudge.cOnlyPPTA),
   ([sourced], cRingdown),
   ([sourced], cAcousticRing),
   ([sourced], cEquivalence),
   ([interpretive], cInside),
   ([kernelVerified], Chapters.MTheoryWeb.cMap),
   ([openHypothesis], cVacuum),
   ([interpretive], cBelowThreshold),
   ([interpretive], cLimbicGap),
   ([interpretive], cSpine)]

def claims : List Claim := ledger.map (·.2) ++ [PlugFJudge.cF0, ClusterJudge.cX1, RingdownJudge.cR1, RingdownJudge.cR2, BackgroundJudge.cG1]

/-- Every claim the spine cites as backing exists: in this book's ledger or the Physics volume's gravity and sky
judges. -/
def knownIds : List String :=
  (claims ++ Physics.GravityJudge.claims ++ Physics.SkyJudge.claims ++ RotationJudge.claims ++ PlugCJudge.claims).map (·.id)

#guard Spine.rows.all fun r => r.backing.all (knownIds.contains ·)

end TTLib.Books.AstrophysicsCosmology
