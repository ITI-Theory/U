/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 4c': the field in the browser in the cortex's modes, the record (ISS-180), written by books/T-Theory/neuroscience/modes_record.py on 2026-12-13

scripts/cortex-modes-check.mjs ran cortex-modes.js on the CPU (2026-12-13): 200 modes, the field rebuilt at
24960 vertices 60 times a simulated second, RK4 at 0.5 ms. Registered before any code (ISSUES.md,
ISS-180, commit 3fab4015); judged in `ModesJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.ModesRun

def vertices : Nat := 24960

/-- W9': the wall time of a simulated second (ms). -/
def browser : WorkingModel.Browser := ⟨404⟩

/-- B1': the spectrum against the analytic one on the modes (thousandths of a decade). -/
def specErr : Nat := 84

/-- B2': the alpha peak (mHz; 0 if the peak rule fails). -/
def alphaPeak : Nat := 10246

end TTLib.Books.Neuroscience.ModesRun
