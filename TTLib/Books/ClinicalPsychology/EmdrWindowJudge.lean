/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ClinicalPsychology.EmdrWindow

/-!
# The Trauma volume: the EMDR window, judged (ISS-176)

Registered after E1 and because of it, before any code (ISSUES.md, ISS-176, commit cafd5974); the record `EmdrWindow`
is written by emdr_network.py with the argument window. Each row: the memory, the load (tenths), the sums over ten seeds
of R after 5, 10, ..., 40 recalls. A memory softens when the mean R is at most 50%, the sum at most 500. K, the first
count of recalls at which it does.
-/

namespace TTLib.Books.ClinicalPsychology.EmdrWindowJudge

open TTLib EmdrWindow

opaque rowsObs : List Row

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  rows : rowsObs = EmdrWindow.rows

/-- The index (0 = after 5 recalls) at which the sums first reach 500 or below. -/
def firstSoft : List Nat → Nat → Option Nat
  | [], _ => none
  | s :: rest, i => if s ≤ 500 then some i else firstSoft rest (i + 1)

/-- The least load (tenths) that softens the memory within 40 recalls, and its K's index. -/
def least (rs : List Row) (m : String) : Option (Nat × Nat) :=
  ((rs.filter (·.memory == m)).filterMap fun r => (firstSoft r.sums 0).map (r.load, ·)).head?

def twiceOrMore : Option (Nat × Nat) → Option (Nat × Nat) → Bool
  | some (a, _), some (b, _) => decide (2 * b ≤ a)
  | _, _ => false

def slower : Option (Nat × Nat) → Option (Nat × Nat) → Bool
  | some (_, i), some (_, j) => decide (j < i)
  | _, _ => false

def cW1 : Claim where
  id := "ClinicalPsychology.w1-window-exists"
  text := "Registered W1: some load softens the over-learned trauma memory within 40 recalls. One does: at a load of 2 \
    it is gone within five recalls; at 1.5 and below it stays whole."
  statement := ∀ [Recorded], (least rowsObs "T").isSome = true

instance : Witness cW1 := .of fun {h} => by rw [h.rows]; decide

def cW2 : Claim where
  id := "ClinicalPsychology.w2-load-scales"
  text := "Registered W2: the least load that softens the trauma memory is at least twice the least for the neutral \
    one. True, trivially: the neutral memory softens with no load at all (exposure alone takes it to about a third)."
  statement := ∀ [Recorded], twiceOrMore (least rowsObs "T") (least rowsObs "Q") = true

instance : Witness cW2 := .of fun {h} => by rw [h.rows]; decide

def cW3 : Claim where
  id := "ClinicalPsychology.w3-more-recalls"
  text := "Registered W3: at its least load the trauma memory takes more recalls to soften than the neutral one at its \
    own. It does not: both within the first five. The network has no graded middle: a memory is whole or gone."
  statement := ∀ [Recorded], slower (least rowsObs "T") (least rowsObs "Q") = true
  denial := ∀ [Recorded], ¬ slower (least rowsObs "T") (least rowsObs "Q") = true

instance : Refutation cW3 := .ofDenial fun {h} => by rw [h.rows]; decide

def claims : List Claim := [cW1, cW2, cW3]

end TTLib.Books.ClinicalPsychology.EmdrWindowJudge
