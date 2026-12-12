/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Physics: QUANT-EXP-1 at scale, the record (ISS-176), written by books/T-Theory/physics/q_scale.py on 2026-12-12

Random Hopfield landscapes (n = 6, 8, 10; six each): the anneal's final ground-space probability P_Q (Gamma 2, total
time 10) and the fraction P_C of 64 cold classical Langevin runs from random bitstrings that end in the ground space.
Registered before it was run (ISSUES.md, ISS-176, commit c5869f58); judged in `ScalingJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Physics.Scaling

/-- One landscape: its size, seed, ground-space size, P_Q and P_C. -/
structure Row where
  n : ℕ
  seed : ℕ
  ground : ℕ
  pQ : ℚ
  pC : ℚ
  deriving Repr

def rows : List Row := [
  ⟨6, 0, 1, (1179 / 10000 : ℚ), (5312 / 10000 : ℚ)⟩,
  ⟨6, 1, 1, (3655 / 10000 : ℚ), (9844 / 10000 : ℚ)⟩,
  ⟨6, 2, 1, (4349 / 10000 : ℚ), (9688 / 10000 : ℚ)⟩,
  ⟨6, 3, 1, (5150 / 10000 : ℚ), (10000 / 10000 : ℚ)⟩,
  ⟨6, 4, 1, (1356 / 10000 : ℚ), (7344 / 10000 : ℚ)⟩,
  ⟨6, 5, 1, (2472 / 10000 : ℚ), (9688 / 10000 : ℚ)⟩,
  ⟨8, 0, 1, (1534 / 10000 : ℚ), (5781 / 10000 : ℚ)⟩,
  ⟨8, 1, 1, (3407 / 10000 : ℚ), (5469 / 10000 : ℚ)⟩,
  ⟨8, 2, 1, (2239 / 10000 : ℚ), (5938 / 10000 : ℚ)⟩,
  ⟨8, 3, 1, (1413 / 10000 : ℚ), (3906 / 10000 : ℚ)⟩,
  ⟨8, 4, 1, (3133 / 10000 : ℚ), (10000 / 10000 : ℚ)⟩,
  ⟨8, 5, 1, (6722 / 10000 : ℚ), (10000 / 10000 : ℚ)⟩,
  ⟨10, 0, 1, (574 / 10000 : ℚ), (7031 / 10000 : ℚ)⟩,
  ⟨10, 1, 1, (3174 / 10000 : ℚ), (10000 / 10000 : ℚ)⟩,
  ⟨10, 2, 1, (3275 / 10000 : ℚ), (10000 / 10000 : ℚ)⟩,
  ⟨10, 3, 1, (5373 / 10000 : ℚ), (9844 / 10000 : ℚ)⟩,
  ⟨10, 4, 1, (1799 / 10000 : ℚ), (8438 / 10000 : ℚ)⟩,
  ⟨10, 5, 1, (656 / 10000 : ℚ), (6094 / 10000 : ℚ)⟩]

end TTLib.Books.Physics.Scaling
