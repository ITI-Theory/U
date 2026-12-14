/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.SocialScience.NamingMemory

/-!
# Social Science: memory as the basin's depth, judged (ISS-176)

Registered in commit 8433de81 before any simulation; the record `NamingMemory` (c*(M) for M = 1..16, of 24 agents) is
written by books/T-Theory/social-science/naming_memory.py.
-/

namespace TTLib.Books.SocialScience.NamingMemoryJudge

open TTLib NamingMemory

opaque cstarObs : List Nat

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  cstar : cstarObs = NamingMemory.cstar

def cC1 : Claim where
  id := "SocialScience.c1-memory-deepens"
  text := "Registered C1 (check): in a naming game with finite memory, the committed share needed to tip a convention \
    never falls as the memory lengthens (M = 1..16)."
  statement := ∀ [Recorded], cstarObs.length = 16 ∧ (cstarObs.zip cstarObs.tail).all (fun p => p.1 ≤ p.2) = true

instance : Witness cC1 := .of fun {h} => by rw [h.cstar]; decide

def cC2 : Claim where
  id := "SocialScience.c2-memory-quarter"
  text := "Registered C2: some memory length (1..16) puts the tipping point at a quarter (6 of 24), as Centola's \
    groups tipped at 25% and held at 21%."
  statement := ∀ [Recorded], 6 ∈ cstarObs

instance : Witness cC2 := .of fun {h} => by rw [h.cstar]; decide

def cC3 : Claim where
  id := "SocialScience.c3-memoryless-flock"
  text := "Registered C3: without memory (M = 1) one committed agent in 24 (4%) tips the convention, the flock's number."
  statement := ∀ [Recorded], cstarObs.head? = some 1

instance : Witness cC3 := .of fun {h} => by rw [h.cstar]; decide

end TTLib.Books.SocialScience.NamingMemoryJudge
