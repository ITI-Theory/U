/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.Fairness

/-!
# Law: COMPAS, the record (ISS-176, G1-G2, V1-V4), written by books/T-Theory/law/compas.py on 2026-12-14

ProPublica's Broward County files, filtered as ProPublica did; aggregate counts only. Per file (general, violent) and
group (black: African-American; white: Caucasian): the four counts with "high" at decile 5 or above, and per decile
1-10 the number of people and of those who reoffended within two years. Registered in commit ae381c20. Generated: do
not edit.
-/

namespace TTLib.Books.Law.Compas

open TTLib.Theories.Fairness

structure Cell where
  file : String
  group : String
  counts : Confusion
  deciles : List (Nat × Nat)
  deriving Repr

def cells : List Cell :=
  [⟨"general", "black", ⟨1188, 641, 473, 873⟩, [(365, 85), (346, 105), (298, 125), (337, 158), (323, 158), (318, 187), (343, 209), (301, 215), (317, 229), (227, 190)]⟩,
   ⟨"general", "white", ⟨414, 282, 408, 999⟩, [(605, 128), (321, 100), (238, 82), (243, 98), (200, 91), (160, 93), (113, 68), (96, 72), (77, 55), (50, 35)]⟩,
   ⟨"violent", "black", ⟨250, 468, 154, 1046⟩, [(395, 31), (294, 28), (278, 55), (233, 40), (185, 42), (191, 59), (139, 48), (87, 37), (79, 45), (37, 19)]⟩,
   ⟨"violent", "white", ⟨64, 198, 110, 1087⟩, [(657, 41), (221, 18), (193, 26), (126, 25), (94, 13), (72, 18), (46, 13), (20, 6), (24, 12), (6, 2)]⟩]

end TTLib.Books.Law.Compas
