/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The cosmic eras, the record (Astrophysics and Cosmology, the first second), written by
books/T-Theory/astrophysics-cosmology/eras.py on 2026-12-15

From registry/eras.yaml's cosmic band, in its order: (id, time after the big bang as mantissa x 10^6 and a power of
ten, in seconds; the dial level the registry assigns). Generated: do not edit.
-/

namespace TTLib.Books.AstrophysicsCosmology.EraData

def eras : List (String × Nat × Int × String) :=
  [("planck-epoch", 1000000, -43, "quantum-foam"),
   ("gut-inflation", 1000000, -36, "string-boundary"),
   ("electroweak", 1000000, -12, "string-boundary"),
   ("quark-epoch", 1000000, -6, "nuclear"),
   ("hadron-epoch", 1000000, -2, "nuclear"),
   ("neutrino-decoupling", 1000000, 0, "nuclear"),
   ("big-bang-nucleosynthesis", 1800000, 2, "nuclear"),
   ("recombination", 1199189, 13, "atomic"),
   ("dark-ages", 6311520, 14, "cosmic-filaments"),
   ("first-stars", 4733640, 15, "stellar"),
   ("reionization", 1735668, 16, "cosmic-filaments"),
   ("milky-way-assembly", 2524608, 16, "galactic-disc")]

end TTLib.Books.AstrophysicsCosmology.EraData
