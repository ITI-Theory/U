/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComputerScience.AesopFresh

/-!
# Computer Science: does a proof-search rule set generalise? judged (ISS-176)

Registered in commit c3109b6e before any run; the record `AesopFresh` is written by
books/T-Theory/computer-science/aesop_fresh.py (its first run misread Lean's `sorry` warnings and recorded every
obligation as closed; that record was discarded and the script corrected before the record judged here).
-/

namespace TTLib.Books.ComputerScience.AesopFreshJudge

open TTLib AesopFresh

opaque obs : Nat × List Nat × List Nat

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  values : obs = (AesopFresh.obligations, AesopFresh.closedWithRules, AesopFresh.closedBare)

def cAG1 : Claim where
  id := "ComputerScience.ag1-rules-generalise"
  text := "Registered AG1: the Shapes rule set, tuned to close 9 of 10 placements, closes at least two thirds (8) of 12 \
    fresh obligations."
  statement := ∀ [Recorded], 3 * obs.2.1.length ≥ 2 * obs.1
  denial := ∀ [Recorded], ¬ 3 * obs.2.1.length ≥ 2 * obs.1

instance : Refutation cAG1 := .ofDenial fun {h} => by rw [h.values]; decide

def cAG2 : Claim where
  id := "ComputerScience.ag2-bare-control"
  text := "Registered AG2 (the control): bare Aesop closes at most 3 of the 12."
  statement := ∀ [Recorded], obs.2.2.length ≤ 3
  denial := ∀ [Recorded], ¬ obs.2.2.length ≤ 3

instance : Witness cAG2 := .of fun {h} => by rw [h.values]; decide

end TTLib.Books.ComputerScience.AesopFreshJudge
