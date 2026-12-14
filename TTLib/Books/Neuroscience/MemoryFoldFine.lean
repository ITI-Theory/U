/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The working model, step 4d: the memory band on the folded sheet, the record (ISS-180), written by
books/T-Theory/neuroscience/sheet_fold_band.py on 2026-12-14

Per kappa (thousandths): whether one pattern persists (5 of 5, overlap >= 0.9 for 2 s), whether the six-pattern
coexistence run has an alpha peak by 3d's rule, its f0 (mHz; 0 without a peak); W6's recall at the smallest kappa with
both (0 if none). Step 4f: the fold at 4,096 vertices, registered in commit 764b1e5d. Registered in commit 1aa0e94e; judged in `MemoryFoldBandJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.MemoryFoldFine

structure Band where
  kappa : Nat
  persists : Bool
  peak : Bool
  f0 : Nat
  deriving Repr

def bands : List Band :=
  [⟨8000, false, true, 9895⟩,
   ⟨10000, false, true, 9000⟩,
   ⟨12000, true, true, 8250⟩,
   ⟨14000, true, true, 11000⟩,
   ⟨16000, true, false, 0⟩]

def recall : Nat := 64

end TTLib.Books.Neuroscience.MemoryFoldFine
