/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Physics: QUANT-EXP-1's record (ISS-176), written by books/T-Theory/physics/q_contrast.py on 2026-12-12

The B10 case of QUANT-EXP-1 (W[Fear,Awe] = -10): classical Langevin at T = 0.02 from a uniformly random bitstring and
from the Fear state, 64 seeds each (the seeds reaching Awe >= 0.5); the anneal (Gamma 5, linear) from |+>^8 with
dt = 1/400 and total time tau, the final probabilities of the problem's ground space (24 states at the
minimum, all with Awe and Grief: not |Awe> alone, as the registration assumed from the script's docstring), of the
Awe-dominant states and of |Awe>. Registered before it was
run (ISSUES.md, ISS-176, commit 57033f60); judged in `QuantumJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Physics.Quantum

def seeds : ℕ := 64

/-- Seeds reaching Awe from a uniformly random bitstring (the matched start). -/
def matchedHits : ℕ := 46

/-- Seeds reaching Awe from the Fear state (the script's start). -/
def fearHits : ℕ := 0

/-- The problem's ground space: its size and energy (the minimum, every member Awe-dominant). -/
def groundStates : ℕ := 24

/-- An anneal: its total time and the final probabilities of the ground space, of the Awe-dominant states (Awe = 1,
    Fear = 0) and of the Awe state alone. -/
structure Run where
  tau : ℕ
  pGround : ℚ
  pDominant : ℚ
  pAwe : ℚ
  deriving Repr

def runs : List Run := [
  ⟨1, (1685 / 10000 : ℚ), (4077 / 10000 : ℚ), (66 / 10000 : ℚ)⟩,
  ⟨10, (4613 / 10000 : ℚ), (8755 / 10000 : ℚ), (141 / 10000 : ℚ)⟩,
  ⟨100, (8290 / 10000 : ℚ), (9999 / 10000 : ℚ), (82 / 10000 : ℚ)⟩]

end TTLib.Books.Physics.Quantum
