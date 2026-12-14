/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.PPE.PublicGoods
import TTLib.Books.PPE.PublicGoodsGroups
import TTLib.Books.PPE.PublicGoodsHerrmann

/-!
# PPE: collective action, basins against a slide, judged (ISS-176)

Registered in commit 0c185b0e before the data were downloaded; the record `PublicGoods` is written by
books/T-Theory/ppe/public_goods.py.
-/

namespace TTLib.Books.PPE.PublicGoodsJudge

open TTLib PublicGoods

opaque gamesObs : List Game
opaque groupsObs : List PublicGoodsGroups.Group × Int × Int
opaque herrmannObs : List PublicGoodsGroups.Group × Int × Int

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  games : gamesObs = PublicGoods.games
  groups : groupsObs = (PublicGoodsGroups.withoutPunishment, PublicGoodsGroups.bcWithout,
    PublicGoodsGroups.bcWith)
  herrmann : herrmannObs = (PublicGoodsHerrmann.withoutPunishment, PublicGoodsHerrmann.bcWithout,
    PublicGoodsHerrmann.bcWith)

def game (gs : List Game) (n : String) : Game := (gs.find? (·.name == n)).getD ⟨n, 0, 0, 0⟩

def cT1 : Claim where
  id := "PPE.t1-threshold-two-basins"
  text := "Registered T1: in a threshold public goods game, pairs end in two kinds of outcome: their final \
    contributions are bimodal (Sarle's coefficient above 0.555)."
  statement := ∀ [Recorded], 555 < (game gamesObs "threshold").bimodality

instance : Witness cT1 := .of fun {h} => by rw [h.games]; decide

def cT2 : Claim where
  id := "PPE.t2-linear-slide"
  text := "Registered T2: in a linear public goods game, at least two thirds of pairs contribute less at the end than \
    at the start (the slide towards free riding)."
  statement := ∀ [Recorded], 2 * (game gamesObs "linear").pairs ≤ 3 * (game gamesObs "linear").declined
  denial := ∀ [Recorded], ¬ 2 * (game gamesObs "linear").pairs ≤ 3 * (game gamesObs "linear").declined

instance : Refutation cT2 := .ofDenial fun {h} => by rw [h.games]; decide

def cT3 : Claim where
  id := "PPE.t3-linear-no-basins"
  text := "Registered T3: in the linear game the pairs' final contributions are not bimodal (coefficient at most 0.555)."
  statement := ∀ [Recorded], (game gamesObs "linear").bimodality ≤ 555
  denial := ∀ [Recorded], ¬ (game gamesObs "linear").bimodality ≤ 555

instance : Refutation cT3 := .ofDenial fun {h} => by rw [h.games]; decide

/-! G1-G3, registered in commit e045a3f2 and amended to Arechar, Gaechter and Molleman's data in commit b9e04d87, both
before any download: groups of four (`PublicGoodsGroups`). -/

def cG1 : Claim where
  id := "PPE.g1-groups-slide"
  text := "Registered G1: without punishment, anonymous groups of four slide: the last three rounds' mean contribution \
    is below the first round's in at least two thirds of groups."
  statement := ∀ [Recorded], 2 * groupsObs.1.length ≤ 3 * groupsObs.1.countP (fun g => g.last3 < g.first)
  denial := ∀ [Recorded], ¬ 2 * groupsObs.1.length ≤ 3 * groupsObs.1.countP (fun g => g.last3 < g.first)

set_option maxRecDepth 20000 in
instance : Witness cG1 := .of fun {h} => by rw [h.groups]; decide

def cG2 : Claim where
  id := "PPE.g2-groups-no-basins"
  text := "Registered G2: without punishment, the groups' final contributions are not bimodal (Sarle's coefficient at \
    most 0.555): no cooperative basin in anonymous groups."
  statement := ∀ [Recorded], groupsObs.2.1 ≤ 555
  denial := ∀ [Recorded], ¬ groupsObs.2.1 ≤ 555

instance : Refutation cG2 := .ofDenial fun {h} => by rw [h.groups]; decide

def cG3 : Claim where
  id := "PPE.g3-punishment-basins"
  text := "Registered G3: with punishment, the groups' final contributions are bimodal (Sarle's coefficient above \
    0.555): punishment makes basins."
  statement := ∀ [Recorded], 555 < groupsObs.2.2
  denial := ∀ [Recorded], ¬ 555 < groupsObs.2.2

instance : Witness cG3 := .of fun {h} => by rw [h.groups]; decide

/-! HR, the replication on Herrmann, Thoeni and Gaechter's 16 subject pools (`PublicGoodsHerrmann`), registered in commit
24af837b before the download: G1-G3 as above, and the verdicts the same as on Arechar et al.'s data. -/

def cHG1 : Claim where
  id := "PPE.hg1-groups-slide-herrmann"
  text := "G1 on Herrmann et al.: without punishment, the last three rounds' mean is below the first round's in at least \
    two thirds of groups."
  statement := ∀ [Recorded], 2 * herrmannObs.1.length ≤ 3 * herrmannObs.1.countP (fun g => g.last3 < g.first)
  denial := ∀ [Recorded], ¬ 2 * herrmannObs.1.length ≤ 3 * herrmannObs.1.countP (fun g => g.last3 < g.first)

set_option maxRecDepth 40000 in
instance : Witness cHG1 := .of fun {h} => by rw [h.herrmann]; decide

def cHG2 : Claim where
  id := "PPE.hg2-groups-no-basins-herrmann"
  text := "G2 on Herrmann et al.: without punishment, the groups' final contributions are not bimodal (Sarle's \
    coefficient at most 0.555)."
  statement := ∀ [Recorded], herrmannObs.2.1 ≤ 555
  denial := ∀ [Recorded], ¬ herrmannObs.2.1 ≤ 555

instance : Witness cHG2 := .of fun {h} => by rw [h.herrmann]; decide

def cHG3 : Claim where
  id := "PPE.hg3-punishment-basins-herrmann"
  text := "G3 on Herrmann et al.: with punishment, the groups' final contributions are bimodal (Sarle's coefficient \
    above 0.555)."
  statement := ∀ [Recorded], 555 < herrmannObs.2.2
  denial := ∀ [Recorded], ¬ 555 < herrmannObs.2.2

instance : Witness cHG3 := .of fun {h} => by rw [h.herrmann]; decide

def cHR : Claim where
  id := "PPE.hr-replication"
  text := "Registered HR: on Herrmann et al.'s data G1-G3 get the verdicts they got on Arechar et al.'s (G1 holds, G2 \
    refuted, G3 holds)."
  statement := ∀ [Recorded], 2 * herrmannObs.1.length ≤ 3 * herrmannObs.1.countP (fun g => g.last3 < g.first) ∧
    ¬ herrmannObs.2.1 ≤ 555 ∧ 555 < herrmannObs.2.2
  denial := ∀ [Recorded], ¬ (2 * herrmannObs.1.length ≤ 3 * herrmannObs.1.countP (fun g => g.last3 < g.first) ∧
    ¬ herrmannObs.2.1 ≤ 555 ∧ 555 < herrmannObs.2.2)

set_option maxRecDepth 40000 in
instance : Refutation cHR := .ofDenial fun {h} => by rw [h.herrmann]; decide

end TTLib.Books.PPE.PublicGoodsJudge
