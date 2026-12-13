/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 3f: the excitation-inhibition dial (ISS-180), written by books/T-Theory/neuroscience/sheet_memory.py on 2026-12-13

Step 3d's sheet with the cortical inhibition G_ei scaled by 1, 0.75, 0.5, 0.25 (T0 0.1229). Per level: the factor
(thousandths), kappa by 3d's margin rule (thousandths; 0: none held a pattern), recall of 100 cues among six patterns
(cold), and the coexistence run's Sheet (no eyes-open part: its ratio 999999; the spectrum's error not measured: 0).
Registered after step 3d and because of it (ISSUES.md, ISS-180, commit c2e74e7e); judged in `EIJudge`. Generated: do
not edit.
-/

namespace TTLib.Books.Neuroscience.EIRun

/-- One level of the dial. -/
structure Level where
  factor : Nat
  kappa : Nat
  recall : Nat
  sheet : WorkingModel.Sheet
  deriving Repr, Inhabited

def levels : List Level :=
  [⟨1000, 64000, 22, ⟨9000, 159, 487, 999999, 545, 0⟩⟩,
   ⟨750, 64000, 22, ⟨9000, 159, 548, 999999, 528, 0⟩⟩,
   ⟨500, 64000, 22, ⟨9000, 159, 565, 999999, 498, 0⟩⟩,
   ⟨250, 64000, 28, ⟨9250, 159, 1366, 999999, 678, 0⟩⟩]

end TTLib.Books.Neuroscience.EIRun
