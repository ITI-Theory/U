/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 2: the flat sheet's run (ISS-180), written by books/T-Theory/neuroscience/sheet_flat.py on 2026-12-13

Robinson's corticothalamic field on a 0.5 m periodic sheet of 32 x 32 patches, the median of the thirty fits (gee 0.4375, gei -9.033, gese 6.529, gesre 0, gsrs -0.6265, alpha 173.8, beta 1331, t0 0.0808),
white noise into the relay, RK4 at 0.5 ms; stable: true. The record: the alpha peak (mHz; 0 if the peak
rule finds none), its memory (ms), the eyes-closed aperiodic exponent, the eyes-open power ratio, the alpha amplitude's
DFA exponent (thousandths), and the spectrum's RMS log error against the analytic one (thousandths of a decade).
Registered before any code was written (ISSUES.md, ISS-180, commit 656918f3); judged in `WorkingModelJudge`.
Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.SheetRun

/-- Whether the median set was stable on the grid. -/
def stable : Bool := true

def sheet : WorkingModel.Sheet := ⟨9804, 111, 479, 646, 588, 42⟩

end TTLib.Books.Neuroscience.SheetRun
