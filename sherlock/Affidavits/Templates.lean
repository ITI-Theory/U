/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Lean

/-!
# Sherlock's arithmetic templates (epic D9; ISS-141)

The templates a claim's numbers are checked by, over exact rationals: `eq`, `ne`, `lt`; `sum x₁ … xₙ s`
(x₁ + … + xₙ = s); `diff a b d` (a − b = d); `rel-between x ref lo hi` (lo ≤ |x − ref| / ref < hi);
`monotone`, `not-monotone`. One definition, used by the `.aff` language (`Affidavits/DSL.lean`) and by
`Tools/Checks.lean` (the YAML's checks, until they are retired).
-/

namespace Sherlock

/-- A rational as numerator and positive denominator. -/
abbrev Q := Int × Int

def Q.add (a b : Q) : Q := (a.1 * b.2 + b.1 * a.2, a.2 * b.2)
def Q.sub (a b : Q) : Q := (a.1 * b.2 - b.1 * a.2, a.2 * b.2)
def Q.eq (a b : Q) : Bool := a.1 * b.2 == b.1 * a.2
def Q.le (a b : Q) : Bool := a.1 * b.2 ≤ b.1 * a.2
def Q.lt (a b : Q) : Bool := a.1 * b.2 < b.1 * a.2
def Q.abs (a : Q) : Q := (if a.1 < 0 then -a.1 else a.1, a.2)
/-- |x − ref| / ref, for ref > 0. -/
def Q.relDiff (x ref : Q) : Q :=
  let d := (Q.sub x ref).abs
  (d.1 * ref.2, d.2 * ref.1)

def nondecreasing : List Q → Bool
  | a :: b :: rest => Q.le a b && nondecreasing (b :: rest)
  | _ => true

/-- The templates. -/
def holds : String → List Q → Bool
  | "eq", [a, b] => Q.eq a b
  | "ne", [a, b] => !Q.eq a b
  | "lt", [a, b] => Q.lt a b
  | "sum", xs => match xs.reverse with
    | s :: rest => Q.eq (rest.foldl Q.add (0, 1)) s
    | [] => false
  | "diff", [a, b, d] => Q.eq (Q.sub a b) d
  | "rel-between", [x, ref, lo, hi] => Q.le lo (Q.relDiff x ref) && Q.lt (Q.relDiff x ref) hi
  | "monotone", xs => nondecreasing xs
  | "not-monotone", xs => !nondecreasing xs
  | _, _ => false

end Sherlock
