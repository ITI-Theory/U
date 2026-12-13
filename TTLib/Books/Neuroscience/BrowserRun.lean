/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 4c: the field in the browser, the record (ISS-180), written by books/T-Theory/neuroscience/browser_record.py on 2026-12-13

scripts/cortex-check.mjs ran the cortex field (cortex-field.js, WebGPU) on nvidia turing
(CHECK_GPU=nvidia, 2026-12-13): 24960 patches, RK4 at 0.0625 ms. Registered before any code (ISSUES.md,
ISS-180, commit e903fd40; the mesh amended before any result); judged in `BrowserJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.BrowserRun

def patches : Nat := 24960

/-- W9: the wall time of a simulated second (ms). -/
def browser : WorkingModel.Browser := ⟨66542⟩

/-- B1: the spectrum against the analytic one on the 200 lowest modes (thousandths of a decade). -/
def specErr : Nat := 86

/-- B2: the alpha peak (mHz; 0 if the peak rule fails). -/
def alphaPeak : Nat := 9609

end TTLib.Books.Neuroscience.BrowserRun
