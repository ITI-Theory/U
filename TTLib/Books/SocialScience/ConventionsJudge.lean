/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.SocialScience.Conventions

/-!
# Social Science: conventions and committed minorities, judged (ISS-176)

Registered with the paper's headline known (ISSUES.md, ISS-176, commit 51a4e1d2): a transfer test of the flock's
committed share to people. A trial tips if its last round's alternative adoption is at least 500 per mille. Shares
compared by cross-multiplication (committed / size at least p per cent: 100 committed >= p size).
-/

namespace TTLib.Books.SocialScience.ConventionsJudge

open TTLib Conventions

opaque trialsObs : List Trial

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  trials : trialsObs = Conventions.trials

def tips (t : Trial) : Bool := decide (500 ≤ t.altPerMille)
def atLeast (p : Nat) (t : Trial) : Bool := decide (p * t.size ≤ 100 * t.committed)

def cL1 : Claim where
  id := "SocialScience.l1-flock-transfers"
  text := "Registered L1, the flock's numbers transferred to people: every trial with at least 4% committed overturns \
    the convention. Five of ten do not: with 17% to 21% committed the established name held."
  statement := ∀ [Recorded], (trialsObs.filter (atLeast 4)).all tips = true
  denial := ∀ [Recorded], ¬ (trialsObs.filter (atLeast 4)).all tips = true

instance : Refutation cL1 := .ofDenial fun {h} => by rw [h.trials]; decide

def cL2 : Claim where
  id := "SocialScience.l2-centola-threshold"
  text := "Registered L2, the paper's threshold from its own rows: every trial below 25% committed fails and every \
    trial at 25% or above tips. It holds: 17-21% fail, 25-31% tip."
  statement := ∀ [Recorded], trialsObs.all (fun t => tips t == atLeast 25 t) = true

instance : Witness cL2 := .of fun {h} => by rw [h.trials]; decide

def cL3 : Claim where
  id := "SocialScience.l3-five-times"
  text := "Registered L3: no trial tips below 20% committed: people need at least five times the flock's share."
  statement := ∀ [Recorded], (trialsObs.filter (fun t => !atLeast 20 t)).all (fun t => !tips t) = true

instance : Witness cL3 := .of fun {h} => by rw [h.trials]; decide

def claims : List Claim := [cL1, cL2, cL3]

end TTLib.Books.SocialScience.ConventionsJudge
