/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 3e: the nonlinear sheet without memory (ISS-180), written by books/T-Theory/neuroscience/sheet_memory.py on 2026-12-13

Step 3d's coexistence run with no memory stored (kappa 0): the nonlinear sheet (tanh), the median set, cold noise
(T0 0.1229), seeds 404 and 405, the data's eyes-open setting. Registered after step 3d and because of it (ISSUES.md,
ISS-180, commit a869a255); judged in `NonlinJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.MemoryRunN

/-- The alpha peak, its memory, the background, the eyes-open ratio, the DFA exponent; the spectrum's error not
    measured here (0). -/
def sheet : WorkingModel.Sheet := ⟨9778, 124, 430, 345, 504, 0⟩

end TTLib.Books.Neuroscience.MemoryRunN
