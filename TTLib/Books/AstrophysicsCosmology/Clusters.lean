/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Clusters of galaxies, the record (Astrophysics and Cosmology, X1-X3), written by
books/T-Theory/astrophysics-cosmology/clusters.py on 2026-12-15

Vikhlinin et al. 2006, the masses table, as registered (commit 10837434): (cluster, r500 kpc, M500 in 10^12 M_sun,
f_g,500 in thousandths), h = 0.72 as published; clusters lacking any of the three left out. Generated: do not edit.
-/

namespace TTLib.Books.AstrophysicsCosmology.Clusters

def clusters : List (String × Nat × Nat × Nat) :=
  [("A133", 998, 314, 84),
   ("A383", 956, 310, 122),
   ("A478", 1359, 783, 118),
   ("A907", 1117, 471, 121),
   ("A1413", 1339, 778, 104),
   ("A1795", 1283, 657, 98),
   ("A1991", 753, 128, 99),
   ("A2029", 1380, 829, 121),
   ("A2390", 1448, 1088, 138),
   ("MKW4", 635, 74, 63)]

end TTLib.Books.AstrophysicsCosmology.Clusters
