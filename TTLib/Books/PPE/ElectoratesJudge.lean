/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.PPE.Electorates

/-!
# PPE: do real electorates cycle?, judged (ISS-176, V1-V3)

The record `Electorates` is written by books/T-Theory/ppe/electorates.py, blind. Per election, from the pairwise counts:
a Condorcet winner beats every other alternative by majority; the strict majority relation is acyclic when the
alternatives can be removed one at a time, each beaten by none of those left (a peeling that is structurally recursive,
so the kernel can run it); Borda agrees when the Condorcet winner's Borda energy is the lowest.
-/

namespace TTLib.Books.PPE.ElectoratesJudge

open TTLib Electorates

abbrev Election := String × Nat × List (List Nat) × List Nat

opaque electionsObs : List Election

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  elections : electionsObs = Electorates.elections

def size (e : Election) : Nat := e.2.1
def count (e : Election) (a b : Nat) : Nat := (e.2.2.1.getD a []).getD b 0
def borda (e : Election) (a : Nat) : Nat := e.2.2.2.getD a 0
def alts (e : Election) : List Nat := List.range (size e)

/-- `a` beats `b` by strict majority. -/
def beats (e : Election) (a b : Nat) : Bool := decide (count e b a < count e a b)

def condorcet (e : Election) : Option Nat :=
  (alts e).find? fun a => (alts e).all fun b => a == b || beats e a b

/-- Peel off, `fuel` times, an alternative beaten by none of those left; acyclic when nothing is left. -/
def peel (e : Election) : Nat → List Nat → Bool
  | _, [] => true
  | 0, _ :: _ => false
  | fuel + 1, s =>
    match s.find? (fun a => s.all fun b => !beats e b a) with
    | some a => peel e fuel (s.filter (· != a))
    | none => false

def acyclic (e : Election) : Bool := peel e (size e) (alts e)

def bordaAgrees (e : Election) : Bool :=
  match condorcet e with
  | some w => (alts e).all fun b => decide (borda e w ≤ borda e b)
  | none => true

def withWinner (es : List Election) : List Election := es.filter fun e => (condorcet e).isSome

/-- V1: a Condorcet winner in at least 90 per cent of elections. -/
def v1 (es : List Election) : Bool := decide (9 * es.length ≤ 10 * (withWinner es).length)

/-- V2: an acyclic majority relation in at least 80 per cent. -/
def v2 (es : List Election) : Bool := decide (4 * es.length ≤ 5 * (es.filter acyclic).length)

/-- V3: where a Condorcet winner exists, Borda's winner is it in at least 80 per cent. -/
def v3 (es : List Election) : Bool :=
  let w := withWinner es
  decide (4 * w.length ≤ 5 * (w.filter bordaAgrees).length)

def cV1 : Claim where
  id := "PPE.v1-condorcet-winners"
  text := "Registered V1 (a check): in PrefLib's real ranked-ballot elections (401, strict orders), a Condorcet winner \
    exists in at least 90 per cent (397)."
  statement := ∀ [Recorded], v1 electionsObs = true

instance : Witness cV1 := .of fun {h} => by rw [h.elections]; decide +kernel

def cV2 : Claim where
  id := "PPE.v2-majority-acyclic"
  text := "Registered V2: the strict majority relation is acyclic, so majority has a landscape, in at least 80 per cent \
    of the elections (375 of 401); the cycles sit mostly in the Electoral Reform Society's small elections."
  statement := ∀ [Recorded], v2 electionsObs = true

instance : Witness cV2 := .of fun {h} => by rw [h.elections]; decide +kernel

def cV3 : Claim where
  id := "PPE.v3-borda-agrees"
  text := "Registered V3: where a Condorcet winner exists, it has the lowest Borda energy in at least 80 per cent of \
    elections (377 of 397)."
  statement := ∀ [Recorded], v3 electionsObs = true

instance : Witness cV3 := .of fun {h} => by rw [h.elections]; decide +kernel

def claims : List Claim := [cV1, cV2, cV3]

end TTLib.Books.PPE.ElectoratesJudge
