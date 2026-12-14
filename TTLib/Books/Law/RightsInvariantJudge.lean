/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Law.RightsInvariant

/-!
# Law: rights as invariants, judged (ISS-176, K1-K3)

Registered in commit 2176cc9b before the data were downloaded; the record `RightsInvariant` is written by
books/T-Theory/law/rights_invariant.py, blind. Counts are (kept, removed, added, stayed absent) over ten rights.
-/

namespace TTLib.Books.Law.RightsInvariantJudge

open TTLib RightsInvariant

abbrev Counts := Nat × Nat × Nat × Nat

opaque amendmentsObs : Counts
opaque replacementsObs : Counts

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  amendments : amendmentsObs = RightsInvariant.amendments
  replacements : replacementsObs = RightsInvariant.replacements

def kept (c : Counts) : Nat := c.1
def removed (c : Counts) : Nat := c.2.1
def added (c : Counts) : Nat := c.2.2.1

def k1 (a r : Counts) : Bool := decide (removed a + removed r < added a + added r)

/-- At replacement, kept / (kept + removed) at least 9/10. -/
def k2 (r : Counts) : Bool := decide (9 * (kept r + removed r) ≤ 10 * kept r)

/-- Removal per exposed right is more frequent at replacement than at amendment (cross-multiplied). -/
def k3 (a r : Counts) : Bool := decide (removed a * (kept r + removed r) < removed r * (kept a + removed a))

def cK1 : Claim where
  id := "Law.k1-rights-accumulate"
  text := "Registered K1 (a check): over every amendment and replacement in the Comparative Constitutions Project's \
    record, additions of ten basic rights outnumber their removals (441 to 147)."
  statement := ∀ [Recorded], k1 amendmentsObs replacementsObs = true

instance : Witness cK1 := .of fun {h} => by rw [h.amendments, h.replacements]; decide

def cK2 : Claim where
  id := "Law.k2-rights-survive-replacement"
  text := "Registered K2, the invariant: when a constitution is replaced, at least 90 per cent of the ten rights present \
    just before are present just after (1,608 of 1,749, 91.9 per cent)."
  statement := ∀ [Recorded], k2 replacementsObs = true

instance : Witness cK2 := .of fun {h} => by rw [h.replacements]; decide

def cK3 : Claim where
  id := "Law.k3-removal-is-discontinuous"
  text := "Registered K3, the discontinuity: per right exposed, removal is more frequent at a replacement (141 of 1,749) \
    than at an amendment (6 of 18,101), about 240 times."
  statement := ∀ [Recorded], k3 amendmentsObs replacementsObs = true

instance : Witness cK3 := .of fun {h} => by rw [h.amendments, h.replacements]; decide

def claims : List Claim := [cK1, cK2, cK3]

end TTLib.Books.Law.RightsInvariantJudge
