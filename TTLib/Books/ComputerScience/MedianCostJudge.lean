/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComputerScience.MedianCost
import TTLib.Books.ComputerScience.DecideCostJudge

/-!
# Computer Science: the median by sorting against the median by counting, judged (ISS-176)

Registered in commit 3398c0c1 before any code; the record `MedianCost` is written by
books/T-Theory/computer-science/median_cost.py.
-/

namespace TTLib.Books.ComputerScience.MedianCostJudge

open TTLib MedianCost DecideCostJudge

opaque sizesObs : List (Nat × Int × Int)
opaque slopeSortObs : Option Int
opaque slopeCountObs : Option Int

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  sizes : sizesObs = MedianCost.sizes
  sort : slopeSortObs = MedianCost.slopeSort
  count : slopeCountObs = MedianCost.slopeCount

def cS1 : Claim where
  id := "ComputerScience.s1-sort-quadratic"
  text := "Registered S1: deciding a median by Mathlib's insertion sort costs the kernel as n^2: slope in [1.6, 2.4]."
  statement := ∀ [Recorded], inRange slopeSortObs 1600 2400 = true

instance : Witness cS1 := .of fun {h} => by rw [h.sort]; decide

def cS2 : Claim where
  id := "ComputerScience.s2-count-linear"
  text := "Registered S2: deciding a median by counting (values in 0..40) costs the kernel as n: slope in [0.6, 1.4]."
  statement := ∀ [Recorded], inRange slopeCountObs 600 1400 = true

instance : Witness cS2 := .of fun {h} => by rw [h.count]; decide

def cS3 : Claim where
  id := "ComputerScience.s3-count-cheaper"
  text := "Registered S3: at 1,600 values the counting median is at least five times cheaper for the kernel."
  statement := ∀ [Recorded], (sizesObs.any fun s => s.1 == 1600 && decide (5 * s.2.2 ≤ s.2.1)) = true

instance : Witness cS3 := .of fun {h} => by rw [h.sizes]; decide

end TTLib.Books.ComputerScience.MedianCostJudge
