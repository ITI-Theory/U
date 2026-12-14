/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.PPE.PublicGoods

/-!
# PPE: collective action, basins against a slide, judged (ISS-176)

Registered in commit 0c185b0e before the data were downloaded; the record `PublicGoods` is written by
books/T-Theory/ppe/public_goods.py.
-/

namespace TTLib.Books.PPE.PublicGoodsJudge

open TTLib PublicGoods

opaque gamesObs : List Game

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  games : gamesObs = PublicGoods.games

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

end TTLib.Books.PPE.PublicGoodsJudge
