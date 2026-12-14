/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: Hopfield memory with Bach's distinct chorale contours, the record (ISS-176), written by
books/T-Theory/computer-science/hopfield_chorales.py --distinct on 2026-12-14

The 146 distinct contours (repeats removed). Capacity as in `HopfieldChorales`: random patterns, the distinct
contours, the distinct contours with centred learning and input. Registered in commit f44e5d49; judged in
`HopfieldChoralesJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.HopfieldDistinct

def contours : Nat := 146
def capRandom : Nat := 6
def capDistinct : Nat := 6
def capCentredInput : Nat := 4

end TTLib.Books.ComputerScience.HopfieldDistinct
