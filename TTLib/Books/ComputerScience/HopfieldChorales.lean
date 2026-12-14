/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: Hopfield memory with Bach's chorale contours, the record (ISS-176), written by
books/T-Theory/computer-science/hopfield_chorales.py on 2026-12-14

N = 48 contour bits; 161 chorales. Capacity (the largest M in 1..30 with at least 90% of stored patterns stable,
over 20 draws): random patterns, chorale contours, chorale contours with Hebb's rule centred. Registered in commit
8b74c617; judged in `HopfieldChoralesJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.HopfieldChorales

def chorales : Nat := 161
def capRandom : Nat := 6
def capChorales : Nat := 5
def capCentred : Nat := 4
/-- H3 (registered in commit 6417d399): centred learning and centred input. -/
def capCentredInput : Nat := 4

end TTLib.Books.ComputerScience.HopfieldChorales
