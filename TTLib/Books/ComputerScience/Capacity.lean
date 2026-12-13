/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: temperature near capacity, its record (ISS-176), written by books/T-Theory/computer-science/hopfield_capacity.py on 2026-12-13

A classical Hopfield network of 400 units, Hebbian storage, loads alpha = 0.05 ... 0.20; per load 200 retrievals from
10% noise, at zero temperature and annealed (Glauber, T from 0.3 to 0 over 30 sweeps). Registered before any code was
written (ISSUES.md, ISS-176, commit 9d1a8927); judged in `CapacityJudge`. alpha in thousandths. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.Capacity

/-- One load: alpha, the patterns stored, the successes out of 200 at zero temperature and annealed. -/
structure Load where
  alpha : Nat
  patterns : Nat
  zero : Nat
  annealed : Nat
  deriving Repr, Inhabited

def loads : List Load :=
  [⟨50, 20, 200, 200⟩,
   ⟨100, 40, 199, 179⟩,
   ⟨120, 48, 188, 120⟩,
   ⟨140, 56, 157, 46⟩,
   ⟨160, 64, 109, 12⟩,
   ⟨200, 80, 12, 0⟩]

end TTLib.Books.ComputerScience.Capacity
