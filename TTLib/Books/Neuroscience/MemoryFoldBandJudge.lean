/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.MemoryFoldBand
import TTLib.Books.Neuroscience.MemoryFoldArea
import TTLib.Books.Neuroscience.MemoryFoldFine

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

opaque areaBandsObs : List MemoryFoldArea.Band
opaque areaRecallObs : Nat

/-- Step 4e's record (parcels area-weighted), as the script wrote it. -/
class RecordedArea : Prop where
  bands : areaBandsObs = MemoryFoldArea.bands
  recall : areaRecallObs = MemoryFoldArea.recall

def bothArea (bs : List MemoryFoldArea.Band) : Bool := bs.any fun b => b.persists && b.peak

def cE1 : Claim where
  id := "Neuroscience.e1-fold-area-band"
  text := "Registered E1 (step 4e): with parcels area-weighted, some memory strength between 10 and 14 both holds a \
    pattern and leaves the alpha rhythm on the fold."
  statement := ∀ [RecordedArea], bothArea areaBandsObs = true
  denial := ∀ [RecordedArea], ¬ bothArea areaBandsObs = true

instance : Witness cE1 := .of fun {h} => by rw [h.bands]; decide

def cE2 : Claim where
  id := "Neuroscience.e2-fold-area-recall"
  text := "Registered E2 (step 4e): with parcels area-weighted, at the smallest such strength six patterns are recalled \
    from 30%-corrupted cues in at least 90 of 100 trials."
  statement := ∀ [RecordedArea], bothArea areaBandsObs = true ∧ 90 ≤ areaRecallObs
  denial := ∀ [RecordedArea], ¬ (bothArea areaBandsObs = true ∧ 90 ≤ areaRecallObs)

instance : Refutation cE2 := .ofDenial fun {h} => by rw [h.bands, h.recall]; decide

opaque fineBandsObs : List MemoryFoldFine.Band
opaque fineRecallObs : Nat

/-- Step 4f's record (the fold at 4,096 vertices; registered in commit 764b1e5d), as the script wrote it. -/
class RecordedFine : Prop where
  bands : fineBandsObs = MemoryFoldFine.bands
  recall : fineRecallObs = MemoryFoldFine.recall

def bothFine (bs : List MemoryFoldFine.Band) : Nat := (bs.filter fun b => b.persists && b.peak).length

def cF1 : Claim where
  id := "Neuroscience.f1-fold-fine-band"
  text := "Registered F1 (step 4f): on the finer fold (4,096 vertices), at two or more memory strengths in 8..16 one \
    pattern persists and the alpha rhythm stays: a band, not 4d's single step."
  statement := ∀ [RecordedFine], 2 ≤ bothFine fineBandsObs
  denial := ∀ [RecordedFine], ¬ 2 ≤ bothFine fineBandsObs

instance : Witness cF1 := .of fun {h} => by rw [h.bands]; decide

def cF2 : Claim where
  id := "Neuroscience.f2-fold-fine-recall"
  text := "Registered F2 (step 4f): at the smallest such strength, six patterns are recalled from 30%-corrupted cues in \
    at least 90 of 100 trials."
  statement := ∀ [RecordedFine], 1 ≤ bothFine fineBandsObs ∧ 90 ≤ fineRecallObs
  denial := ∀ [RecordedFine], ¬ (1 ≤ bothFine fineBandsObs ∧ 90 ≤ fineRecallObs)

instance : Refutation cF2 := .ofDenial fun {h} => by rw [h.bands, h.recall]; decide

end TTLib.Books.Neuroscience.MemoryFoldBandJudge
