/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Equations.Statements
import TTLib.Core.Equation

/-!
# Synchronisation: the common drive and the coupling (TTLib equations)

The ballroom's mechanism (ISS-176): many rhythms that lock to one another (Kuramoto's mean field) and to a rhythm they
all hear (a common drive). The Complex Systems volume tests what the drive does to the cost of coupling; the applied
volumes (Music and Arts, Social Science, Psychiatry and ASD) cite it for their cases.
-/

namespace TTLib.Sync

def eqForcedKuramoto : Equation where
  id := "forced-kuramoto"
  lean := [``TTLib.Statements.orderParameter, ``TTLib.Statements.forcedKuramotoField]
  name := "Rhythms locked to each other and to a common drive"
  family := "synchronisation"
  tex := "\\frac{d\\theta_i}{dt} = \\omega_i + K\\,r\\sin(\\psi - \\theta_i) - F\\sin\\theta_i, \\qquad r\\,e^{i\\psi} = \\frac{1}{N}\\sum_{j=1}^{N} e^{i\\theta_j}"
  symbols := [⟨"\\theta_i", "the phase of rhythm i in the drive's frame", ""⟩,
    ⟨"\\omega_i", "its own frequency less the drive's", ""⟩, ⟨"K", "the coupling between the rhythms", ""⟩,
    ⟨"F", "the strength of the common drive", ""⟩, ⟨"r", "how well the rhythms agree (0 to 1)", ""⟩,
    ⟨"\\psi", "their mean phase", ""⟩]
  prose := "Each rhythm runs at its own pace, pulled towards the others' mean (the coupling, Kuramoto's) and towards \
    a beat they all hear (the drive): couples in a ballroom keep time with the band without keeping time with each \
    other. Without the drive the room agrees only above a critical coupling, 2 / (pi g(0)) for a spread of own \
    frequencies g."
  sources := [.baseline "Kuramoto 1975; Strogatz 2000; Childs and Strogatz 2008 (the forced model)"]

def all : List Equation := [eqForcedKuramoto]

end TTLib.Sync
