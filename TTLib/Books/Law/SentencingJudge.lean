/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Law.Sentencing

/-!
# Law: von Hirsch's proportionality against the US Sentencing Table, judged (ISS-176)

Registered before the table was downloaded (ISSUES.md, ISS-176, commit c27c9ee4); the record `Sentencing` is written by
books/T-Theory/law/sentencing.py. Ordinal proportionality (von Hirsch 1992) read as four checks: P1 rank-ordering, P2
spacing, P3 prior record's limited weight, P4 record never outweighing four levels of seriousness.
-/

namespace TTLib.Books.Law.SentencingJudge

open TTLib Sentencing

opaque tableObs : List Level

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  table : tableObs = Sentencing.table

/-- The range at an offence level and a category (0 = I, 5 = VI). -/
def cell (t : List Level) (l c : Nat) : Range :=
  (((t.find? (·.level == l)).map (·.cells)).getD []).getD c default

def levels (a b : Nat) : List Nat := (List.range (b + 1 - a)).map (· + a)

/-- P1: in every category, neither end of the range falls as the level rises. -/
def rankOrdered (t : List Level) : Bool :=
  (levels 1 42).all fun l => (List.range 6).all fun c =>
    decide ((cell t l c).lo ≤ (cell t (l + 1) c).lo ∧ (cell t l c).hi ≤ (cell t (l + 1) c).hi)

/-- P2: in category I, levels 15-38, each ratio of successive minimums in [1.05, 1.20]. -/
def spaced (t : List Level) : Bool :=
  (levels 15 37).all fun l =>
    decide (105 * (cell t l 0).lo ≤ 100 * (cell t (l + 1) 0).lo ∧ 100 * (cell t (l + 1) 0).lo ≤ 120 * (cell t l 0).lo)

/-- P3: at levels 15-38, category VI's minimum at most twice category I's. -/
def recordLimited (t : List Level) : Bool :=
  (levels 15 38).all fun l => decide ((cell t l 5).lo ≤ 2 * (cell t l 0).lo)

/-- P4: at levels 15-34, category VI's minimum at most category I's four levels higher. -/
def recordBelowFour (t : List Level) : Bool :=
  (levels 15 34).all fun l => decide ((cell t l 5).lo ≤ (cell t (l + 4) 0).lo)

def cP1 : Claim where
  id := "Law.p1-rank-ordering"
  text := "Registered P1, ordinal proportionality's rank-ordering: in the US Sentencing Table no category's range ever \
    falls as the offence level rises. It never does."
  statement := ∀ [Recorded], rankOrdered tableObs = true

set_option maxRecDepth 20000 in
instance : Witness cP1 := .of fun {h} => by rw [h.table]; decide

def cP2 : Claim where
  id := "Law.p2-spacing"
  text := "Registered P2, spacing: from level 15 to 38 each level raises the minimum by a near-constant proportion, \
    5-20%."
  statement := ∀ [Recorded], spaced tableObs = true

set_option maxRecDepth 20000 in
instance : Witness cP2 := .of fun {h} => by rw [h.table]; decide

def cP3 : Claim where
  id := "Law.p3-record-limited"
  text := "Registered P3, prior record's limited weight (desert's progressive loss of mitigation): at every level from \
    15 to 38, the worst record's minimum is at most twice the first offender's."
  statement := ∀ [Recorded], recordLimited tableObs = true
  denial := ∀ [Recorded], ¬ recordLimited tableObs = true

set_option maxRecDepth 20000 in
instance : Refutation cP3 := .ofDenial fun {h} => by rw [h.table]; decide

def cP4 : Claim where
  id := "Law.p4-record-below-seriousness"
  text := "Registered P4: the worst record is never worth more than four levels of seriousness (category VI's minimum \
    at most category I's four levels higher), at levels 15 to 34."
  statement := ∀ [Recorded], recordBelowFour tableObs = true
  denial := ∀ [Recorded], ¬ recordBelowFour tableObs = true

set_option maxRecDepth 20000 in
instance : Refutation cP4 := .ofDenial fun {h} => by rw [h.table]; decide

end TTLib.Books.Law.SentencingJudge
