/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P14
import TTLib.Papers.P15
import TTLib.Papers.P22
import TTLib.Papers.P24
import TTLib.Books.Physics.SkyJudge
import TTLib.Books.Physics.ZoomJudge
import TTLib.Books.Physics.Slowing
import TTLib.Books.Physics.Critical
import TTLib.Books.Physics.G2Reading
import TTLib.Books.Physics.Landscape
import TTLib.Books.Physics.QuantumJudge
import TTLib.Books.Physics.ScaleTime
import TTLib.Books.Physics.Thesis
import TTLib.Books.Physics.Running
import TTLib.Books.Physics.GravityJudge
import TTLib.Books.Physics.ScalingJudge
import TTLib.Books.Physics.Response

/-!
# Physics · the Fractal Thesis's physics book

A book restates the papers: each ledger row is chained to the chapter that carries it, or to the
books' common claims (`TTLib.Books.Common`); open rows are readings and hypotheses.

Source: `books/T-Theory/physics/book-physics.md`. Includes: P1, P2, P20, P11, P21, P22, P24, P14,
P15. Its own tests: `Physics.SkyJudge` (the eleven's partition and w = -1 against ACT DR6 and DESI DR2; Yukawa's
range, a check); `Physics.ZoomJudge` (P21's zoom ladder against the dial's own lengths); `Physics.Slowing`
(the damped slow mode: critical slowing down, z = 2);
`Physics.Critical` (P15's critical coupling: ν = 1/2, zν = 1); `Physics.G2Reading` (P24's split);
`Physics.Landscape`, `Physics.QuantumJudge` (QUANT-EXP-1 with a matched start); `Physics.ScaleTime` (one shape at
every floor?); registered before they
were judged (ISS-176).
-/

namespace TTLib.Books.Physics

open TTLib TTLib.Label TTLib.Books

opaque row1 : Prop

def c1 : Claim where
  id := "Physics.ledger-1"
  text := "The master equation used throughout the volume is a Green-function response form, not \
      a single identical physical medium."
  statement := row1

def c2 : Claim where
  id := "Physics.ledger-2"
  text := "The affective finite model uses Hopfield energy $H(e)=-\\tfrac12 e^\\top W e-b^\\top e$."
  statement := Papers.P2.cRecap.statement

instance [h : Witness Papers.P2.cRecap] : Witness c2 := .of h.proof

opaque row4 : Prop

def c4 : Claim where
  id := "Physics.ledger-4"
  text := "The product/type isomorphism is not a physical M-theory compactification."
  statement := row4

opaque row5 : Prop

def c5 : Claim where
  id := "Physics.ledger-5"
  text := "The product sector is formal; compact $G_2$ holonomy is an open physical hypothesis."
  statement := row5

def c6 : Claim where
  id := "Physics.ledger-6"
  text := "OS results are imported OSforGFF theorem applications to the Gaussian free field."
  statement := Papers.P14.cGFF.statement

instance [h : Witness Papers.P14.cGFF] : Witness c6 := .of h.proof

def c7 : Claim where
  id := "Physics.ledger-7"
  text := "Identifying that Gaussian free field with the physical USF is an interpretive model \
      step."
  statement := Papers.P14.Identification

opaque row12 : Prop

def c12 : Claim where
  id := "Physics.ledger-12"
  text := "P21 identifies $\\Lambda$ with a vacuum amplitude, not a naive ZPE sum."
  statement := row12

def c13 : Claim where
  id := "Physics.ledger-13"
  text := "With $H_0=67.36$, P21 gives \
      $\\Lambda_{\\mathrm{USF}}\\approx1.01\\times10^{-52}\\,\\mathrm{m}^{-2}$ versus \
      $\\Lambda_{\\mathrm{obs}}\\approx1.09\\times10^{-52}\\,\\mathrm{m}^{-2}$."
  statement := Papers.P21.cNumbers.statement

instance [h : Witness Papers.P21.cNumbers] : Witness c13 := .of h.proof

def c14 : Claim where
  id := "Physics.ledger-14"
  text := "$\\Lambda$ is constant in the model; $\\Omega_\\Lambda(z)$ is a changing density ratio."
  statement := ∀ ρ H₁ H₂ : ℝ, 0 < ρ → 0 < H₁ → 0 < H₂ → H₁ ≠ H₂ → ρ / H₁ ^ 2 ≠ ρ / H₂ ^ 2

/-- `Ω_Λ(z) = ρ_Λ/ρ_crit(z)`, `ρ_crit ∝ H(z)²`: a constant `ρ_Λ` gives a changing ratio. -/
instance : Witness c14 := .of fun ρ H₁ H₂ hρ h₁ h₂ hne h => by
  rw [div_eq_div_iff (by positivity) (by positivity)] at h
  have : H₂ ^ 2 = H₁ ^ 2 := mul_left_cancel₀ hρ.ne' h
  rcases lt_or_gt_of_ne hne with hl | hl <;> nlinarith

def c15 : Claim where
  id := "Physics.ledger-15"
  text := "$\\Omega_{\\mathrm{DM}}=3/11$ is an arithmetic sector-counting result."
  statement := (SomaField.DarkMatter.Omega_DM_USF : ℝ) = 3 / 11

instance : Witness c15 := .of SomaField.DarkMatter.omega_dm_fraction

def c16 : Claim where
  id := "Physics.ledger-16"
  text := "Dark-matter clustering, neutrality, and pressurelessness depend on local-geometry and \
      KK assumptions."
  statement := Papers.P22.cPressureless.statement

def c17 : Claim where
  id := "Physics.ledger-17"
  text := "$W_8=(6/5)I_8+\\delta W$ with traceless $\\delta W$ is an algebraic decomposition."
  statement := Papers.P24.cDecomposition.statement

instance [h : Witness Papers.P24.cDecomposition] : Witness c17 := .of h.proof

def c18 : Claim where
  id := "Physics.ledger-18"
  text := "The 48.4 per cent symmetry-breaking number is model-specific to the chosen BRECVEMA \
      matrix."
  statement := Papers.P24.cNorms.statement

instance [h : Witness Papers.P24.cNorms] : Witness c18 := .of h.proof

opaque row21 : Prop

def c21 : Claim where
  id := "Physics.ledger-21"
  text := "Direct detection of a somatic tensor remains an undeveloped experimental problem."
  statement := row21

opaque row22 : Prop

def c22 : Claim where
  id := "Physics.ledger-22"
  text := "Perturbative cosmology for P21/P22 remains to be done."
  statement := row22

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([interpretive], c1),
   ([kernelVerified], c2),
   ([kernelVerified], cIsomorphism),
   ([interpretive], c4),
   ([openHypothesis], c5),
   ([kernelVerified], c6),
   ([interpretive], c7),
   ([kernelVerified], cThreshold),
   ([openHypothesis], cCalibrated),
   ([simulated], cStatevector),
   ([simulated], cReachability),
   ([interpretive], c12),
   ([kernelVerified], c13),
   ([kernelVerified], c14),
   ([kernelVerified], c15),
   ([openHypothesis], c16),
   ([kernelVerified], c17),
   ([kernelVerified], c18),
   ([empiricalResult], cNoSorry),
   ([derivedUnderAssumptions], cRegistry),
   ([openHypothesis], c21),
   ([openHypothesis], c22),
   ([kernelVerified], SkyJudge.cRadial),
   ([sourced], SkyJudge.cPion),
   ([empiricalResult], SkyJudge.cP1Pact),
   ([empiricalResult], SkyJudge.cP4a),
   ([empiricalResult], SkyJudge.cP3Robust),
   ([empiricalResult], SkyJudge.cSky),
   ([kernelVerified], ZoomJudge.cForced),
   ([kernelVerified], ZoomJudge.cZoom),
   ([kernelVerified], ZoomJudge.cBohr),
   ([kernelVerified], Running.cFlow),
   ([kernelVerified], Running.cLeptons),
   ([kernelVerified], Slowing.cRoot),
   ([kernelVerified], Slowing.cBounds),
   ([kernelVerified], Slowing.cCritical),
   ([kernelVerified], Slowing.cSlowing),
   ([kernelVerified], Critical.cGap),
   ([kernelVerified], Critical.cMemory),
   ([kernelVerified], G2Reading.cSplit),
   ([kernelVerified], G2Reading.cOffDiagonal),
   ([kernelVerified], Landscape.cStart),
   ([kernelVerified], Landscape.cGround),
   ([simulated], QuantumJudge.cQ2a),
   ([simulated], QuantumJudge.cBasin),
   ([simulated], QuantumJudge.cFear),
   ([simulated], ScalingJudge.cClassical),
   ([empiricalResult], ScaleTime.cSpan),
   ([kernelVerified], Thesis.cThesis),
   ([kernelVerified], GravityJudge.cNewton),
   ([empiricalResult], GravityJudge.cMassless),
   ([kernelVerified], Response.cCausal)]

#labels ledger

/-- The book's claims: its ledger, the refuted registered predictions (their verdicts are the rows `cSky`, `cZoom` and `cBasin`), and
    the included papers'. -/
def claims : List Claim :=
  ledger.map (·.2) ++ [SkyJudge.cP1Desi, SkyJudge.cP1LB2, SkyJudge.cP2Pact, SkyJudge.cP2Desi, SkyJudge.cP3DM,
    SkyJudge.cP3B, SkyJudge.cP4b, ZoomJudge.cZ1, ZoomJudge.cZ2, ZoomJudge.cZ3,
    QuantumJudge.cQ1, QuantumJudge.cQ2b, ScaleTime.cS1, ScaleTime.cS2, GravityJudge.cG1, GravityJudge.cG2,
    ScalingJudge.cF1, ScalingJudge.cF2] ++ Papers.P1.claims ++ Papers.P2.claims ++ Papers.P20.claims ++ Papers.P11.claims ++ Papers.P21.claims ++
  Papers.P22.claims ++ Papers.P24.claims ++ Papers.P14.claims ++ Papers.P15.claims

#status claims

end TTLib.Books.Physics
