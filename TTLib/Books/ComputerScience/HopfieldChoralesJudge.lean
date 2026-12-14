/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComputerScience.HopfieldChorales

/-!
# Computer Science: Hopfield memory with Bach's chorale contours, judged (ISS-176)

Registered in commit 8b74c617 before any code; the record `HopfieldChorales` is written by
books/T-Theory/computer-science/hopfield_chorales.py.
-/

namespace TTLib.Books.ComputerScience.HopfieldChoralesJudge

open TTLib HopfieldChorales

opaque randomObs : Nat
opaque choralesObs : Nat
opaque centredObs : Nat

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  random : randomObs = HopfieldChorales.capRandom
  chorales : choralesObs = HopfieldChorales.capChorales
  centred : centredObs = HopfieldChorales.capCentred

def cH1 : Claim where
  id := "ComputerScience.h1-chorales-lower-capacity"
  text := "Registered H1: Hebb's network stores fewer of Bach's chorale contours than random patterns of the same size."
  statement := ∀ [Recorded], choralesObs < randomObs

instance : Witness cH1 := .of fun {h} => by rw [h.chorales, h.random]; decide

def cH2 : Claim where
  id := "ComputerScience.h2-centring-restores"
  text := "Registered H2: Hebb's rule on centred contours restores at least 80% of the random patterns' capacity."
  statement := ∀ [Recorded], 4 * randomObs ≤ 5 * centredObs
  denial := ∀ [Recorded], ¬ 4 * randomObs ≤ 5 * centredObs

instance : Refutation cH2 := .ofDenial fun {h} => by rw [h.random, h.centred]; decide

end TTLib.Books.ComputerScience.HopfieldChoralesJudge
