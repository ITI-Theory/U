/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, steps 2b and 3: the nonlinear sheet's memory (ISS-180), written by books/T-Theory/neuroscience/sheet_memory.py on 2026-12-13

Step 2's sheet with the cortical source through tanh, and the memory layer over 8 x 8 parcels (Hebbian W, kappa times
W on the parcels' mean phi_e). kappa 0.0 (the smallest of [0.5, 1, 2, 4, 8, 16] at which one stored pattern persists 2 s without
noise; 0: none did); T0 0.1229 (the linear sheet's rest RMS of u to 0.1). Recall of 100 cues (30% of signs flipped):
M = 6 cold; M = 9 cold and hot (T = 3 T0). Registered before any code was written (ISSUES.md, ISS-180, commit
9c0ec44a); judged in `MemoryJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.MemoryRun

/-- kappa, in thousandths. -/
def kappa : Nat := 0

def memory : WorkingModel.Memory := ⟨0, 0, 0⟩

end TTLib.Books.Neuroscience.MemoryRun
