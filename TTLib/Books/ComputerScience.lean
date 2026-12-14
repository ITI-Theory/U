/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P3
import TTLib.Papers.P4
import TTLib.Papers.P12
import TTLib.Papers.P13
import TTLib.Papers.P19
import TTLib.Books.ComputerScience.AnnealJudge
import TTLib.Books.ComputerScience.CapacityJudge
import TTLib.Books.ComputerScience.SpikeJudge
import TTLib.Books.ComputerScience.KernelRankJudge
import TTLib.Books.ComputerScience.ModernJudge
import TTLib.Books.ComputerScience.LzJudge
import TTLib.Books.ComputerScience.LzNewJudge
import TTLib.Books.ComputerScience.Tours
import TTLib.Books.ComputerScience.DecideCostJudge
import TTLib.Books.ComputerScience.MedianCostJudge
import TTLib.Books.ComputerScience.HopfieldChoralesJudge
import TTLib.Books.ComputerScience.AesopFreshJudge
import TTLib.Theories.ComputableExp
import TTLib.Theories.CertifiedSoftmax
import TTLib.Theories.EightMechanisms
import TTLib.Theories.FairBenchmark
import TTLib.Books.ComputerScience.CertCostJudge
import TTLib.Theories.AttentionTemperature
import TTLib.Theories.DecidableStats
import TTLib.Theories.Proportionality

/-!
# Computer science · the Fractal Thesis's book

A book restates the papers: each ledger row is chained to the chapter that carries it, to the
programme's Lean as stated there (`type_of%`), or to the books' common claims. Row 8's benchmark
(`Benchmark.lean`) is `noncomputable`: Lean cannot run it, so its output is not recorded here.

Source: `books/T-Theory/computer-science/book-computer-science.md`. Includes: P19, P12, P4, P3, P1. Its own tests:
`ComputerScience.AnnealJudge` (QUANT-EXP-1 against exact classical annealing on the same landscape),
`ComputerScience.CapacityJudge` (temperature near a Hopfield network's capacity),
`ComputerScience.SpikeJudge` (the tall thin barrier: quantum adiabatic, thermal and semiclassical crossing),
`ComputerScience.KernelRankJudge` (the swarm kernel's block ranks: does the propagator step need N^2?),
`ComputerScience.ModernJudge` (FM-HN against the modern Hopfield network on correlated patterns), registered
before it was judged (ISS-176).
-/

namespace TTLib.Books.ComputerScience

open TTLib TTLib.Label TTLib.Books

opaque row1 : Prop

def c1 : Claim where
  id := "ComputerScience.ledger-1"
  text := "Affective State Propagator is this volume's G-ID."
  statement := row1

opaque row2 : Prop

def c2 : Claim where
  id := "ComputerScience.ledger-2"
  text := "USF can be represented computationally as state, source, propagator, and response."
  statement := row2

def c3 : Claim where
  id := "ComputerScience.ledger-3"
  text := "Hopfield energy is the finite attractor-landscape basis for the affect model."
  statement := Papers.P2.cRecap.statement

instance [h : Witness Papers.P2.cRecap] : Witness c3 := .of h.proof
instance [r : Refutation Papers.P2.cRecap] : Refutation c3 := .of r.disproof

opaque row4 : Prop

def c4 : Claim where
  id := "ComputerScience.ledger-4"
  text := "Modern Hopfield attention is structurally relevant to propagator-style updates."
  statement := row4

def c5 : Claim where
  id := "ComputerScience.ledger-5"
  text := "FM-HN temperature and weight modulation are encoded in `LimbicHopfield.lean`."
  statement := Papers.P13.cCorrespondence.statement

instance [h : Witness Papers.P13.cCorrespondence] : Witness c5 := .of h.proof
instance [r : Refutation Papers.P13.cCorrespondence] : Refutation c5 := .of r.disproof

def c6 : Claim where
  id := "ComputerScience.ledger-6"
  text := "Stress raises formal temperature under positive parameters in the encoded model."
  statement := type_of% @LimbicHopfield.stress_raises_temp

instance : Witness c6 := .of @LimbicHopfield.stress_raises_temp

opaque row7 : Prop

def c7 : Claim where
  id := "ComputerScience.ledger-7"
  text := "FM-HN biological adequacy is not established by those theorems."
  statement := row7

opaque row8 : Prop

def c8 : Claim where
  id := "ComputerScience.ledger-8"
  text := "The four-model benchmark is a simulation/demonstration."
  statement := row8

def c10 : Claim where
  id := "ComputerScience.ledger-10"
  text := "`propagator_beats_classical` proves $N^2<NK$ for $K>N$."
  statement := type_of% @SomaField.SwarmPropagator.propagator_beats_classical

instance : Witness c10 := .of @SomaField.SwarmPropagator.propagator_beats_classical

def c11 : Claim where
  id := "ComputerScience.ledger-11"
  text := "Propagator break-even is at $K=N$."
  statement := type_of% @SomaField.SwarmPropagator.breakeven_at_N

instance : Witness c11 := .of @SomaField.SwarmPropagator.breakeven_at_N

def c12 : Claim where
  id := "ComputerScience.ledger-12"
  text := "Classical one-round cost is lower than dense propagator cost for $N>1$."
  statement := type_of% @SomaField.SwarmPropagator.classical_wins_single_round

instance : Witness c12 := .of @SomaField.SwarmPropagator.classical_wins_single_round

def c13 : Claim where
  id := "ComputerScience.ledger-13"
  text := "Jam resistance holds for one local evaluation after $G$ is distributed."
  statement := type_of% @SomaField.SwarmPropagator.jam_resistant

instance : Witness c13 := .of @SomaField.SwarmPropagator.jam_resistant

def c14 : Claim where
  id := "ComputerScience.ledger-14"
  text := "Green-function global energy optimality rests on a named hypothesis in the file."
  statement := Papers.P12.cSwarmRepaired.statement

instance [h : Witness Papers.P12.cSwarmRepaired] : Witness c14 := .of h.proof
instance [r : Refutation Papers.P12.cSwarmRepaired] : Refutation c14 := .of r.disproof

opaque row19 : Prop

def c19 : Claim where
  id := "ComputerScience.ledger-19"
  text := "Operator runtime fields are visual controls, not measurements."
  statement := row19

opaque row20 : Prop

def c20 : Claim where
  id := "ComputerScience.ledger-20"
  text := "Operator source authority should live outside browser renderers."
  statement := row20

opaque row21 : Prop

def c21 : Claim where
  id := "ComputerScience.ledger-21"
  text := "Cross-scale affect display requires substrate retyping."
  statement := row21

opaque row22 : Prop

def c22 : Claim where
  id := "ComputerScience.ledger-22"
  text := "Sherlock is built as a neuro-symbolic compiler for the programme's papers (paper SH1)."
  statement := row22

opaque row23 : Prop

def c23 : Claim where
  id := "ComputerScience.ledger-23"
  text := "AI-assisted discovery accelerates search but does not change justification."
  statement := row23

opaque row24 : Prop

def c24 : Claim where
  id := "ComputerScience.ledger-24"
  text := "Alignment as landscape compatibility is a research framing."
  statement := row24

opaque row25 : Prop

def c25 : Claim where
  id := "ComputerScience.ledger-25"
  text := "A generated claim graph is the natural next computing deliverable."
  statement := row25

/-- The ledger, row by row, with the book's labels. -/
def ledger : List (List Label × Claim) :=
  [([interpretive], c1),
   ([interpretive], c2),
   ([kernelVerified], c3),
   ([interpretive], c4),
   ([kernelVerified], c5),
   ([kernelVerified], c6),
   ([openHypothesis], c7),
   ([simulated], c8),
   ([simulated], cStatevector),
   ([kernelVerified], c10),
   ([kernelVerified], c11),
   ([kernelVerified], c12),
   ([kernelVerified], c13),
   ([derivedUnderAssumptions], c14),
   ([kernelVerified], cThreshold),
   ([openHypothesis], cCalibrated),
   ([derivedUnderAssumptions], cRegistry),
   ([empiricalResult], cNoSorry),
   ([interpretive], c19),
   ([interpretive], c20),
   ([interpretive], c21),
   ([sourced], c22),
   ([interpretive], c23),
   ([openHypothesis], c24),
   ([openHypothesis], c25),
   ([simulated], AnnealJudge.cQ2),
   ([simulated], AnnealJudge.cQ3),
   ([simulated], CapacityJudge.cH1),
   ([simulated], CapacityJudge.cHurts),
   ([kernelVerified], Tours.cTours),
   ([simulated], SpikeJudge.cB1),
   ([simulated], SpikeJudge.cB2),
   ([simulated], SpikeJudge.cB4),
   ([simulated], SpikeJudge.cWhatHolds),
   ([simulated], KernelRankJudge.cH1),
   ([simulated], KernelRankJudge.cH2),
   ([simulated], KernelRankJudge.cH3),
   ([simulated], ModernJudge.cF2),
   ([simulated], ModernJudge.cF4),
   ([simulated], ModernJudge.cWhatHolds),
   ([simulated], LzJudge.cZ2),
   ([simulated], LzJudge.cZ3),
   ([empiricalResult], LzNewJudge.cZ5),
   ([empiricalResult], DecideCostJudge.cK3),
   ([empiricalResult], DecideCostJudge.cK4),
   ([empiricalResult], DecideCostJudge.cK5),
   ([kernelVerified], Theories.Proportionality.cAdjacent),
   ([empiricalResult], MedianCostJudge.cS1),
   ([empiricalResult], MedianCostJudge.cS2),
   ([empiricalResult], MedianCostJudge.cS3),
   ([kernelVerified], Theories.DecidableStats.cSort),
   ([simulated], HopfieldChoralesJudge.cH1),
   ([simulated], HopfieldChoralesJudge.cH4),
   ([simulated], AesopFreshJudge.cAG2),
   ([kernelVerified], Theories.ComputableExp.cCertified),
   ([kernelVerified], Theories.ComputableExp.cE),
   ([kernelVerified], Theories.CertifiedSoftmax.cEnclosed),
   ([kernelVerified], Theories.CertifiedSoftmax.cFearStays),
   ([kernelVerified], Theories.EightMechanisms.cNoMinimum),
   ([kernelVerified], Theories.EightMechanisms.cDiverges),
   ([kernelVerified], Theories.FairBenchmark.cFB1Step),
   ([kernelVerified], Theories.FairBenchmark.cFB2),
   ([kernelVerified], Theories.FairBenchmark.cFB3),
   ([empiricalResult], CertCostJudge.cCC2),
   ([kernelVerified], Theories.AttentionTemperature.cAT2),
   ([kernelVerified], Theories.AttentionTemperature.cAT3),
   ([kernelVerified], Theories.AttentionTemperature.cNT2),
   ([kernelVerified], Theories.AttentionTemperature.cNT3),
   ([kernelVerified], Theories.AttentionTemperature.cNT4),
   ([kernelVerified], Theories.AttentionTemperature.cNT5),
   ([kernelVerified], Theories.AttentionTemperature.cAllFour),
   ([kernelVerified], Theories.AttentionTemperature.cThreeAtEight),
   ([kernelVerified], Theories.AttentionTemperature.cAL2)]

#labels ledger

/-- The book's claims: its ledger, and the included papers'. -/
def claims : List Claim :=
  ledger.map (·.2) ++ [Theories.FairBenchmark.cFB1, Theories.AttentionTemperature.cAL1, CertCostJudge.cCC1, CertCostJudge.cCC3, AnnealJudge.cQ1, CapacityJudge.cH2, CapacityJudge.cH3, SpikeJudge.cB3, ModernJudge.cF1, ModernJudge.cF3, LzJudge.cZ1, LzNewJudge.cZ4, DecideCostJudge.cK1, DecideCostJudge.cK2, HopfieldChoralesJudge.cH2, HopfieldChoralesJudge.cH3, HopfieldChoralesJudge.cH5, AesopFreshJudge.cAG1] ++ Papers.P19.claims ++ Papers.P12.claims ++ Papers.P4.claims ++ Papers.P3.claims ++ Papers.P1.claims

#status claims

end TTLib.Books.ComputerScience
