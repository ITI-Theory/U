/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Books.Geophysics.Data
import TTLib.Books.Geophysics.Protocol
import TTLib.Books.Geophysics.NoiseJudge
import TTLib.Books.Geophysics.GapJudge
import TTLib.Books.Geophysics.KJudge
import TTLib.Books.Geophysics.WJudge
import TTLib.Books.Geophysics.EJudge
import TTLib.Books.Geophysics.CKernel
import TTLib.Books.Geophysics.CJudge
import TTLib.Books.Geophysics.C2Judge
import TTLib.Books.Geophysics.AJudge

/-!
# Geophysics · the Fractal Thesis's book

A book restates the papers: each ledger row is chained to the chapter that carries it, to the
programme's Lean as stated there (`type_of%`), or to the books' common claims; open rows are
readings, hypotheses and sourced results the model does not record.

Source: `books/T-Theory/geophysics/book-geophysics.md`. Cites, no longer reprints: P16, P11, P1, P3, P20 and the
seismic-propagation anchor paper (P4's claims). Its own tests: `Geophysics.Formal`, `Geophysics.Data`, `Geophysics.NoiseJudge`, `Geophysics.Protocol`, `Geophysics.GapJudge`, `Geophysics.KJudge`, `Geophysics.WJudge`, `Geophysics.EJudge`, `Geophysics.CKernel`, `Geophysics.CJudge`, `Geophysics.C2Judge`, `Geophysics.AJudge`.
-/

namespace TTLib.Books.Geophysics

open TTLib TTLib.Label TTLib.Books

opaque row1 : Prop

def c1 : Claim where
  id := "Geophysics.ledger-1"
  text := "Seismic observations can be represented using elastic Green's functions that map \
      source perturbations to receiver response."
  statement := row1

opaque row2 : Prop

def c2 : Claim where
  id := "Geophysics.ledger-2"
  text := "The scalar Helmholtz equation is a pedagogical special case, not a complete model of \
      heterogeneous elastic crust."
  statement := row2

opaque row3 : Prop

def c3 : Claim where
  id := "Geophysics.ledger-3"
  text := "The [T]-Theory seismic propagator mapping is strongest at equation level and does not \
      imply biological identity."
  statement := row3

opaque row4 : Prop

def c4 : Claim where
  id := "Geophysics.ledger-4"
  text := "Moment-tensor waveform modelling is a native example of source convolved with Green's \
      functions."
  statement := row4

opaque row5 : Prop

def c5 : Claim where
  id := "Geophysics.ledger-5"
  text := "Attenuation, anisotropy, scattering, and boundary conditions must be included before \
      geological claims are operational."
  statement := row5

opaque row6 : Prop

def c6 : Claim where
  id := "Geophysics.ledger-6"
  text := "Gutenberg-Richter statistics constrain any tectonic criticality model."
  statement := row6

opaque row7 : Prop

def c7 : Claim where
  id := "Geophysics.ledger-7"
  text := "The programme has not yet supplied a full derivation of $b\\approx1$ from a specified \
      geological universality class."
  statement := row7

opaque row8 : Prop

def c8 : Claim where
  id := "Geophysics.ledger-8"
  text := "Omori-Utsu aftershock decay must be derived or modelled explicitly rather than named \
      as a solved result."
  statement := row8

opaque row9 : Prop

def c9 : Claim where
  id := "Geophysics.ledger-9"
  text := "Rate-and-state friction is the required translation layer for fault memory and \
      nucleation claims."
  statement := row9

opaque row10 : Prop

def c10 : Claim where
  id := "Geophysics.ledger-10"
  text := "Geological WKB nucleation should be read as an effective rare-transition proposal, not \
      literal quantum tunnelling."
  statement := row10

opaque row11 : Prop

def c11 : Claim where
  id := "Geophysics.ledger-11"
  text := "$\\hbar_{\\text{geo}}$ is an effective action/noise scale requiring operational \
      estimation."
  statement := row11

opaque row12 : Prop

def c12 : Claim where
  id := "Geophysics.ledger-12"
  text := "Fault-zone memory can be modelled through evolving friction, damage, roughness, \
      permeability, mineralogy, and stress variables."
  statement := row12

opaque row13 : Prop

def c13 : Claim where
  id := "Geophysics.ledger-13"
  text := "\"Strata as memory\" is a useful geological analogy when preservation and erasure \
      mechanisms are specified."
  statement := row13

opaque row14 : Prop

def c14 : Claim where
  id := "Geophysics.ledger-14"
  text := "Pre-seismic electromagnetic anomaly claims require prospective blinded controls and \
      are not present evidence for the programme."
  statement := row14

opaque row15 : Prop

def c15 : Claim where
  id := "Geophysics.ledger-15"
  text := "Aftershock spatial kernels should be anisotropic and fault-aware; the scalar Yukawa \
      form is only a first approximation."
  statement := row15

opaque row19 : Prop

def c19 : Claim where
  id := "Geophysics.ledger-19"
  text := "The geological programme should first be tested in laboratory, induced, and \
      well-instrumented systems before major tectonic claims."
  statement := row19

opaque row20 : Prop

def c20 : Claim where
  id := "Geophysics.ledger-20"
  text := "The book's central geological thesis is a disciplined response-and-memory framework, \
      not deterministic earthquake prediction."
  statement := row20

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([sourced], c1),
   ([interpretive], c2),
   ([interpretive], c3),
   ([sourced], c4),
   ([interpretive], c5),
   ([empiricalResult], c6),
   ([openHypothesis], c7),
   ([openHypothesis], c8),
   ([interpretive], c9),
   ([openHypothesis], c10),
   ([openHypothesis], c11),
   ([sourced], c12),
   ([interpretive], c13),
   ([openHypothesis], c14),
   ([openHypothesis], c15),
   ([simulated], cStatevector),
   ([kernelVerified], cLean),
   ([derivedUnderAssumptions], cRegistry),
   ([openHypothesis], c19),
   ([interpretive], c20),
   ([kernelVerified], Data.cThesis),
   ([empiricalResult], Data.cMLE),
   ([empiricalResult], Data.cP1Fails),
   ([empiricalResult], Data.cP2),
   ([openHypothesis], Data.cP3),
   ([empiricalResult], NoiseJudge.cN1),
   ([empiricalResult], NoiseJudge.cN2),
   ([empiricalResult], NoiseJudge.cN3),
   ([empiricalResult], NoiseJudge.cSpeed),
   ([empiricalResult], GapJudge.cDirection),
   ([kernelVerified], KJudge.cJump),
   ([kernelVerified], KJudge.cRecovery),
   ([kernelVerified], KJudge.cOmori),
   ([empiricalResult], KJudge.cSlow),
   ([kernelVerified], WJudge.cQuarter),
   ([kernelVerified], WJudge.cThicker),
   ([empiricalResult], WJudge.cW2),
   ([empiricalResult], WJudge.cW3),
   ([empiricalResult], WJudge.cGlarus),
   ([kernelVerified], EJudge.cNoMass),
   ([kernelVerified], EJudge.cRises),
   ([empiricalResult], EJudge.cE1),
   ([empiricalResult], EJudge.cE2),
   ([kernelVerified], CKernel.cCausal),
   ([kernelVerified], CKernel.cDecay),
   ([empiricalResult], CJudge.cC4),
   ([empiricalResult], CJudge.cBand),
   ([empiricalResult], C2Judge.cC1),
   ([empiricalResult], C2Judge.cCrust),
   ([kernelVerified], AJudge.cRing),
   ([empiricalResult], AJudge.cUndecided),
   ([empiricalResult], Protocol.cS1),
   ([empiricalResult], Protocol.cS2),
   ([empiricalResult], Protocol.cS3Stability),
   ([empiricalResult], Protocol.cS3Declustered),
   ([empiricalResult], Protocol.cGoodnessUndefined),
   ([empiricalResult], Protocol.cMcDecides),
   ([simulated], Data.cD1),
   ([simulated], Data.cD2),
   ([simulated], Data.cD3),
   ([simulated], Data.cD4)]

#labels ledger

/-- The book's claims: its ledger, and the refuted predictions, prediction 1 and S3 (their verdicts are the rows
    `cP1Fails` and `cS3Stability`). The papers are cited, not reprinted: their claims are theirs. -/
def claims : List Claim :=
  ledger.map (·.2) ++ [Data.cP1, Protocol.cS3, NoiseJudge.cAcausalFlat, GapJudge.cG1, GapJudge.cG2,
    KJudge.cK1, KJudge.cK2, WJudge.cW1, CJudge.cC1, CJudge.cC2, CJudge.cC3, C2Judge.cC2, C2Judge.cC3,
    C2Judge.cC4, AJudge.cA1]

#status claims

end TTLib.Books.Geophysics
