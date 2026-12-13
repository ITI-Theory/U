/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.PPE.Legitimacy

/-!
# PPE: legitimacy as a basin on the Worldwide Governance Indicators, judged (ISS-176)

Registered before the data were downloaded (ISSUES.md, ISS-176, commit 8c3c7e0b); the record `Legitimacy` is written by
books/T-Theory/ppe/legitimacy.py. A basin predicts that leaving it is abrupt (a fall over a barrier) and returning slow.
-/

namespace TTLib.Books.PPE.LegitimacyJudge

open TTLib Legitimacy

opaque bigVAObs : List Int
opaque bigPVObs : List Int
opaque bigRLObs : List Int
opaque pairsObs : List (Int × Int)
opaque episodesObs : List (Int × Int)

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  va : bigVAObs = bigVA
  pv : bigPVObs = bigPV
  rl : bigRLObs = bigRL
  pairs : pairsObs = rlPairs
  episodes : episodesObs = Legitimacy.episodes

/-- L1 for one indicator: falls of at least 50 outnumber rises of at least 50. -/
def fallsWin (xs : List Int) : Bool := xs.countP (· ≤ -50) > xs.countP (· ≥ 50)

/-- Twice the average rank (1-based) of `v` among `xs`: ties share their mean rank. -/
def rank2 (xs : List Int) (v : Int) : Int := 2 * (xs.countP (· < v) : Int) + (xs.countP (· == v) : Int) + 1

/-- Spearman's rho on tied ranks is at least 0.8: Pearson's on the ranks, cov ≥ 0.8 · sd · sd, in integers. -/
def spearmanAtLeast08 (ps : List (Int × Int)) : Bool :=
  let xs := ps.map (·.1)
  let ys := ps.map (·.2)
  let rs := ps.map fun p => (rank2 xs p.1, rank2 ys p.2)
  let n : Int := rs.length
  let sx := (rs.map (·.1)).sum
  let sy := (rs.map (·.2)).sum
  let cov := n * (rs.map fun r => r.1 * r.2).sum - sx * sy
  let vx := n * (rs.map fun r => r.1 * r.1).sum - sx * sx
  let vy := n * (rs.map fun r => r.2 * r.2).sum - sy * sy
  decide (0 ≤ cov ∧ 16 * vx * vy ≤ 25 * cov * cov)

/-- L3: in at least half the falls of 75 or more, the largest single annual fall is at least half the total. -/
def sudden (es : List (Int × Int)) : Bool := 2 * es.countP (fun e => e.1 ≤ 2 * e.2) ≥ es.length

def cL1 : Claim where
  id := "PPE.l1-abrupt-falls"
  text := "Registered L1: in Voice and Accountability, Political Stability and Rule of Law, annual falls of at least \
    0.5 outnumber annual rises of at least 0.5."
  statement := ∀ [Recorded], fallsWin bigVAObs = true ∧ fallsWin bigPVObs = true ∧ fallsWin bigRLObs = true
  denial := ∀ [Recorded], ¬ (fallsWin bigVAObs = true ∧ fallsWin bigPVObs = true ∧ fallsWin bigRLObs = true)

instance : Refutation cL1 := .ofDenial fun {h} => by rw [h.va, h.pv, h.rl]; decide

def cL2 : Claim where
  id := "PPE.l2-persistence"
  text := "Registered L2 (weak): Rule of Law's rank order across countries persists from 2002 to the latest year, \
    Spearman's rho at least 0.8."
  statement := ∀ [Recorded], spearmanAtLeast08 pairsObs = true

set_option maxRecDepth 100000 in
instance : Witness cL2 := .of fun {h} => by rw [h.pairs]; decide +kernel

def cL3 : Claim where
  id := "PPE.l3-sudden-collapse"
  text := "Registered L3: in at least half of the large falls (0.75 or more, peak to later trough), the largest single \
    annual fall is at least half the total."
  statement := ∀ [Recorded], sudden episodesObs = true
  denial := ∀ [Recorded], ¬ sudden episodesObs = true

set_option maxRecDepth 20000 in
instance : Refutation cL3 := .ofDenial fun {h} => by rw [h.episodes]; decide

end TTLib.Books.PPE.LegitimacyJudge
