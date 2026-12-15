/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Black-hole ringdowns, the record (Astrophysics and Cosmology, R1-R2), written by
books/T-Theory/astrophysics-cosmology/ringdown.py on 2026-12-15

LVK GWTC-3 tests of general relativity, as registered (commit 47f2cc9f): the damped-sinusoid fit of the fundamental
mode, (event, f, f+, f- Hz; tau, tau+, tau- in tenths of a ms; the IMR remnant spin in hundredths), redshifted, 90%
credible bounds. Generated: do not edit.
-/

namespace TTLib.Books.AstrophysicsCosmology.Ringdown

def events : List (String × Nat × Nat × Nat × Nat × Nat × Nat × Nat) :=
  [("GW191109_010717", 106, 6, 5, 153, 48, 35, 60),
   ("GW191222_033537", 156, 755, 55, 130, 319, 103, 67),
   ("GW200129_065458", 250, 40, 29, 28, 20, 15, 75),
   ("GW200224_222234", 192, 12, 21, 57, 56, 26, 73),
   ("GW200311_115853", 322, 625, 246, 214, 256, 192, 68)]

end TTLib.Books.AstrophysicsCosmology.Ringdown
