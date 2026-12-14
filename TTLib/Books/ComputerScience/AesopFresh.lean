/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: does a proof-search rule set generalise? The record (ISS-176), written by
books/T-Theory/computer-science/aesop_fresh.py on 2026-12-14

The twelve fresh obligations of TTLib/Tools/AesopFresh.lean: which closed with the frozen `Shapes` rule set and which
with bare Aesop (numbers 1-12, as registered). Registered in commit c3109b6e; judged in `AesopFreshJudge`. Generated:
do not edit.
-/

namespace TTLib.Books.ComputerScience.AesopFresh

def obligations : Nat := 12
def closedWithRules : List Nat := [5, 6, 8, 12]
def closedBare : List Nat := [5, 6]

end TTLib.Books.ComputerScience.AesopFresh
