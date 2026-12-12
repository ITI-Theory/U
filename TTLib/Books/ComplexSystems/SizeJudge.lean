/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.Size

/-!
# Complex Systems: the ladder by size, judged (ISS-176)

Registered before it was run (ISSUES.md, ISS-176, commit 07bce1e0); the record `Size` is written by
books/T-Theory/complex-systems/flock_size.py. Does a flock without a centre tolerate fewer stubborn members as it
grows? The flock of `FlockJudge` at N = 100, 400, 1600 (the density kept), 5% informed, 0-3% stubborn.

G0, a check: intact, the zero centre turns in at least 15 of 20 seeds at every size. G1: with 1% stubborn, the zero
centre turns in fewer seeds at N = 1600 than at N = 100. G2: with 1% stubborn at N = 1600, it turns in at most 10 of 20.
-/

namespace TTLib.Books.ComplexSystems.SizeJudge

open TTLib Size

opaque cellsObs : List Cell

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  cells : cellsObs = Size.cells

/-- The cell at size index `s` (0: 100, 1: 400, 2: 1600), protocol `p` (0 D, 1 Z), stubborn share `k` per cent. -/
def pick (l : List Cell) (s p k : Nat) : Cell := l.getD (8 * s + 4 * p + k) default

/-- The record's order, checked. -/
theorem order : Size.cells.map (fun c => (c.size, c.protocol, c.share)) =
    [100, 400, 1600].flatMap fun n => ["D", "Z"].flatMap fun p => [0, 1, 2, 3].map fun k => (n, p, k) := rfl

/-- Successes out of the 20 seeds. -/
def successes (c : Cell) : Nat := (c.times.filter (0 < ·)).length

/-- The drop in successes from 1% to 2% stubborn, at size index `s`, protocol `p`. -/
def drop (l : List Cell) (s p : Nat) : Nat := successes (pick l s p 1) - successes (pick l s p 2)

def cG0 : Claim where
  id := "ComplexSystems.g0-intact"
  text := "Registered G0, a check: intact, the zero centre turns in at least 15 of 20 seeds at every size (it does not \
    at N = 100: 14, with only 5 informed agents)."
  statement := ∀ [Recorded], ∀ s ∈ [0, 1, 2], 15 ≤ successes (pick cellsObs s 1 0)
  denial := ∀ [Recorded], ¬ ∀ s ∈ [0, 1, 2], 15 ≤ successes (pick cellsObs s 1 0)

instance : Refutation cG0 := .ofDenial fun {h} => by
  rw [h.cells]; decide

def cG1 : Claim where
  id := "ComplexSystems.g1-size"
  text := "Registered G1 (tolerance shrinks with size): with 1% stubborn, the zero centre turns in fewer seeds at \
    N = 1600 than at N = 100."
  statement := ∀ [Recorded], successes (pick cellsObs 2 1 1) < successes (pick cellsObs 0 1 1)
  denial := ∀ [Recorded], ¬ successes (pick cellsObs 2 1 1) < successes (pick cellsObs 0 1 1)

instance : Refutation cG1 := .ofDenial fun {h} => by
  rw [h.cells]; decide

def cG2 : Claim where
  id := "ComplexSystems.g2-large"
  text := "Registered G2: with 1% stubborn at N = 1600, the zero centre turns in at most 10 of 20 seeds."
  statement := ∀ [Recorded], successes (pick cellsObs 2 1 1) ≤ 10
  denial := ∀ [Recorded], ¬ successes (pick cellsObs 2 1 1) ≤ 10

instance : Refutation cG2 := .ofDenial fun {h} => by
  rw [h.cells]; decide

def cSharpens : Claim where
  id := "ComplexSystems.g-sharpens"
  text := "What holds: the line between turning and being held lies between 1% and 2% stubborn at every size, and it \
    sharpens as the flock grows: from 1% to 2% the kernel's successes fall by 9 at N = 100 and by 18 at N = 1600, the \
    zero centre's by 4 and by 13. A transition that steepens with size, as a phase transition's does; no simple law \
    that bigger flocks are more fragile."
  statement := ∀ [Recorded], drop cellsObs 0 0 < drop cellsObs 2 0 ∧ drop cellsObs 0 1 < drop cellsObs 2 1

instance : Witness cSharpens := .of fun {h} => by
  rw [h.cells]; decide

def claims : List Claim := [cG0, cG1, cG2, cSharpens]

end TTLib.Books.ComplexSystems.SizeJudge
