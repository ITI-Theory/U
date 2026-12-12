/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Geophysics: chapter A's record (ISS-176), written by books/T-Theory/geophysics/a_spatial.py on 2026-12-12

Aftershocks in space: chapter K's 31 mainshocks, their aftershocks M >= 1.6, 0.01-10 days after and 0.5-30 km away,
stacked; maximum likelihood of the distances under Y (the Yukawa areal density e^(-r/lambda)/r) and P (the power law
(r^2 + d^2)^(-q)), each with a uniform background. Registered before any distance was computed (ISSUES.md, ISS-176,
commit 4ea6c83d); judged in `AJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Geophysics.Spatial

def mainshocks : ℕ := 31
def aftershocks : ℕ := 88

/-- AIC of each model (Y: 2 parameters; P: 3). -/
def aicY : ℚ := (15367 / 100 : ℚ)
def aicP : ℚ := (15348 / 100 : ℚ)

/-- Y's range (km) and background fraction; P's core (km), exponent and background fraction. -/
def lambda : ℚ := (555 / 1000 : ℚ)
def backgroundY : ℚ := (66 / 1000 : ℚ)
def core : ℚ := (835 / 1000 : ℚ)
def exponent : ℚ := (2491 / 1000 : ℚ)
def backgroundP : ℚ := (48 / 1000 : ℚ)

/-- The median distance (km). -/
def median : ℚ := (937 / 1000 : ℚ)

end TTLib.Books.Geophysics.Spatial
