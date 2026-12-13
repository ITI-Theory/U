/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 4b: memory on the folded sheet, the record (ISS-180), written by books/T-Theory/neuroscience/sheet_fold_memory.py on 2026-12-13

The MNI template's left mid-thickness cortex (the MNI notice in public/anatomy/ATTRIBUTION.txt) remeshed to 2041 vertices
(4074 faces; lambda_max 4.05e+05 per m^2, RK4 at 0.25 ms), 256 parcels of 2 to
15 vertices. Step 3h's model (tanh; the memory wired to the parcels' mean of S(u); Hebb over the
parcels). kappa 16 (the smallest of [2, 4, 8, 16, 32, 64] holding one pattern 2 s through the cold noise in 5 of 5 runs; 0: none
did); T0 0.1223. Recall of 100 cues (30% of signs flipped): M = 6 cold; M = 9 cold and hot (T = 3 T0). Registered
(ISSUES.md, ISS-180, commit 4dcdd480); judged in `MemoryFoldJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.MemoryRunFold

/-- kappa, in thousandths. -/
def kappa : Nat := 16000

def memory : WorkingModel.Memory := ⟨100, 97, 97⟩

/-- Rhythm and memory at once: the alpha peak, its memory, the background, the eyes-open ratio, the DFA exponent; the
    spectrum's error is not measured here (0). -/
def sheet : WorkingModel.Sheet := ⟨0, 0, 1105, 789, 547, 0⟩

end TTLib.Books.Neuroscience.MemoryRunFold
