/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: Minnesota's Standard Grid, the record (ISS-176), written by books/T-Theory/law/minnesota.py on
2026-12-14

The Minnesota Sentencing Guidelines Commission's 2025 Standard Grid: per severity level 1-11, the fixed durations in
months at criminal history scores 0, 1, ..., 6 or more. Registered in commit c237b947 (the grid seen before the verdicts:
a check); judged in `MinnesotaJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Law.Minnesota

structure Level where
  level : Nat
  months : List Nat
  deriving Repr

def grid : List Level :=
  [⟨1, [12, 12, 12, 13, 15, 17, 19]⟩,
   ⟨2, [12, 12, 13, 15, 17, 19, 21]⟩,
   ⟨3, [12, 13, 15, 17, 19, 21, 23]⟩,
   ⟨4, [12, 15, 18, 21, 24, 27, 30]⟩,
   ⟨5, [18, 23, 28, 33, 38, 43, 48]⟩,
   ⟨6, [21, 27, 33, 39, 45, 51, 57]⟩,
   ⟨7, [36, 42, 48, 54, 60, 66, 72]⟩,
   ⟨8, [48, 58, 68, 78, 88, 98, 108]⟩,
   ⟨9, [86, 98, 110, 122, 134, 146, 158]⟩,
   ⟨10, [150, 165, 180, 195, 210, 225, 240]⟩,
   ⟨11, [306, 326, 346, 366, 386, 406, 426]⟩]

end TTLib.Books.Law.Minnesota
