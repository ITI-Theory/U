/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.CrowdAnticipation

/-!
# Complex Systems: anticipation in the single file, judged (ISS-176)

Registered in commit 801a9173 after the collision-free speed model's CF2 and because of its reading; the record
`CrowdAnticipation` is written by books/T-Theory/complex-systems/crowd_anticipation.py.
-/

namespace TTLib.Books.ComplexSystems.CrowdAnticipationJudge

open TTLib CrowdAnticipation

opaque b1Obs : Int
opaque b2Obs : Int
opaque r2BothObs : Int
opaque r2OneObs : Int

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  b1 : b1Obs = CrowdAnticipation.b1
  b2 : b2Obs = CrowdAnticipation.b2
  both : r2BothObs = CrowdAnticipation.r2Both
  one : r2OneObs = CrowdAnticipation.r2One

def cA1 : Claim where
  id := "ComplexSystems.a1-anticipation"
  text := "Registered A1: a walker's speed follows the gap two ahead as well as the gap in front: its coefficient \
    positive and at least a quarter of the first's."
  statement := ∀ [Recorded], 0 < b2Obs ∧ b1Obs ≤ 4 * b2Obs

instance : Witness cA1 := .of fun {h} => by rw [h.b1, h.b2]; decide

def cA2 : Claim where
  id := "ComplexSystems.a2-anticipation-explains"
  text := "Registered A2: the gap two ahead raises the explained variance of a walker's speed by at least 0.02."
  statement := ∀ [Recorded], r2OneObs + 20000 ≤ r2BothObs

instance : Witness cA2 := .of fun {h} => by rw [h.both, h.one]; decide

end TTLib.Books.ComplexSystems.CrowdAnticipationJudge
