/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, steps 2b and 3: the nonlinear sheet's memory, read through the cortical source u, the memory wired to the local firing, on finer parcels (ISS-180), written by books/T-Theory/neuroscience/sheet_memory.py on 2026-12-13

Step 2's sheet with the cortical source through tanh, and the memory layer over 16 x 16 parcels (Hebbian W, kappa times
W on the parcels' mean S(u), the local firing). kappa 16 (the smallest of [2, 4, 8, 16, 32, 64] at which one stored pattern persists 2 s
with the cold noise in 5 of 5 seeded runs; 0: none did); T0 0.1229 (the linear sheet's rest RMS of u to 0.1). Recall of 100 cues (30% of signs flipped):
M = 6 cold; M = 9 cold and hot (T = 3 T0). Registered (ISSUES.md, ISS-180, commit
12e847f7, after step 3g and because of it); judged in `MemoryFJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.MemoryRunF

/-- kappa, in thousandths. -/
def kappa : Nat := 16000

def memory : WorkingModel.Memory := ⟨100, 97, 97⟩

/-- Rhythm and memory at once (mode f): the alpha peak, its memory, the background, the eyes-open ratio, the DFA
    exponent; the spectrum's error is not measured here (0). -/
def sheet : WorkingModel.Sheet := ⟨9000, 159, 1304, 79, 513, 0⟩

end TTLib.Books.Neuroscience.MemoryRunF
