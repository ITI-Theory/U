/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The gravitational-wave background's slope, the record (Astrophysics and Cosmology, G1-G2), written by
books/T-Theory/astrophysics-cosmology/pta.py on 2026-12-15

As registered (commit 2e05d433): the Hellings-Downs-correlated power law's spectral index per array, (array, median,
lower, upper) in hundredths; NANOGrav and EPTA's 90% regions, PPTA's 68% half-width doubled. Generated: do not edit.
-/

namespace TTLib.Books.AstrophysicsCosmology.Background

def arrays : List (String × Nat × Nat × Nat) :=
  [("NANOGrav 15-year", 320, 260, 380),
   ("EPTA DR2new", 271, 198, 389),
   ("PPTA DR3", 387, 293, 481)]

end TTLib.Books.AstrophysicsCosmology.Background
