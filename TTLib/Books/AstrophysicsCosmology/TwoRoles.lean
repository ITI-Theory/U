/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims

/-!
# One field, two roles? (Astrophysics and Cosmology)

The friction chapter's field acts as dark energy while overdamped and as dark matter once it oscillates; it crosses
the edge when the Hubble rate falls to about its mass, `m = 3H/2`. Today's edge, in energy units, is
`3ħH₀/2 ≈ 2.2 × 10⁻³³` eV (`ħ = 6.582119569 × 10⁻¹⁶` eV s, `H₀ = 67.4` km/s/Mpc). Every mass of plug F's registered
grid, the masses whose cores a galaxy can hold (`m22 = 0.1` to `300`), lies more than a billion times above it: such
a field has oscillated, as matter, for almost all of cosmic history, and cannot be thawing today. One field at one
mass can take one of the two roles at the present epoch, not both.
-/

namespace TTLib.Books.AstrophysicsCosmology.TwoRoles

open TTLib

/-- `ħ` in eV s. -/
def hbar : ℚ := 6582119569 / 10 ^ 25
/-- `H₀ = 67.4` km/s/Mpc in s⁻¹; one megaparsec is `3.0856775814913673 × 10²²` m. -/
def hubble : ℚ := 67400 / (30856775814913673 * 10 ^ 6)
/-- Today's edge between frozen and oscillating, `3ħH₀/2`, in eV. -/
def edge : ℚ := 3 * hbar * hubble / 2
/-- Plug F's grid, in eV (`m22 × 10⁻²²`). -/
def grid : List ℚ := [1 / 10 ^ 23, 3 / 10 ^ 23, 1 / 10 ^ 22, 3 / 10 ^ 22, 1 / 10 ^ 21, 3 / 10 ^ 21, 1 / 10 ^ 20,
  3 / 10 ^ 20]

def cTwoRoles : Claim where
  id := "AstrophysicsCosmology.two-roles"
  text := "Every mass a galaxy's core can hold (plug F's grid, 1e-23 to 3e-20 eV) lies more than a billion times above \
    today's edge between frozen and oscillating, 3 hbar H0 / 2: a field heavy enough to be the galaxies' dark matter \
    cannot be thawing dark energy today."
  statement := grid.all (fun m => decide (10 ^ 9 * edge < m)) = true

instance : Witness cTwoRoles :=
  .of (show grid.all (fun m => decide (10 ^ 9 * edge < m)) = true by decide +kernel)

end TTLib.Books.AstrophysicsCosmology.TwoRoles
