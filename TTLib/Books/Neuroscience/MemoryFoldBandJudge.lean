/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.MemoryFoldBand

/-!
# The working model, step 4d: the memory band on the folded sheet, judged (ISS-180)

Registered in commit 1aa0e94e after 4b and its diagnostic; the record `MemoryFoldBand` is written by
books/T-Theory/neuroscience/sheet_fold_band.py.
-/

namespace TTLib.Books.Neuroscience.MemoryFoldBandJudge

open TTLib MemoryFoldBand

opaque bandsObs : List Band
opaque recallObs : Nat

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  bands : bandsObs = MemoryFoldBand.bands
  recall : recallObs = MemoryFoldBand.recall

def both (bs : List Band) : Bool := bs.any fun b => b.persists && b.peak

def cM1 : Claim where
  id := "Neuroscience.m1-fold-band"
  text := "Registered M1: on the folded sheet some memory strength between 10 and 14 both holds a pattern and leaves \
    the alpha rhythm."
  statement := ∀ [Recorded], both bandsObs = true
  denial := ∀ [Recorded], ¬ both bandsObs = true

instance : Witness cM1 := .of fun {h} => by rw [h.bands]; decide

def cM2 : Claim where
  id := "Neuroscience.m2-fold-band-recall"
  text := "Registered M2: at the smallest such strength, six stored patterns are recalled from 30%-corrupted cues in \
    at least 90 of 100 trials."
  statement := ∀ [Recorded], both bandsObs = true ∧ 90 ≤ recallObs
  denial := ∀ [Recorded], ¬ (both bandsObs = true ∧ 90 ≤ recallObs)

instance : Refutation cM2 := .ofDenial fun {h} => by rw [h.bands, h.recall]; decide

end TTLib.Books.Neuroscience.MemoryFoldBandJudge
