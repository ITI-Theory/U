/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the flock renormalised, its record (ISS-176), written by books/T-Theory/complex-systems/flock_rg.py on 2026-12-12

The zero-centre flock at N = 1600 (radius 20), 300 steps to settle, 200 recorded, seeds 0-9; blocks of
b = 1, 4, 16, 64 agents on average. Registered before any code was written (ISSUES.md, ISS-176, commit e23c4fc7); judged
in `RGJudge`. The coupling a and R^2 in thousandths, the noise sigma in hundred-thousandths of a radian, the exponent x
in thousandths. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.RG

/-- One seed at one block size: the seed, b, the blocks kept, the coupling a, the noise sigma, R^2. -/
structure Fit where
  seed : Nat
  block : Nat
  blocks : Nat
  coupling : Int
  noise : Nat
  r2 : Int
  deriving Repr, Inhabited

def fits : List Fit :=
  [⟨0, 1, 1600, 855, 10117, 464⟩,
   ⟨0, 4, 340, 364, 5986, 190⟩,
   ⟨0, 16, 76, 32, 2711, 15⟩,
   ⟨0, 64, 16, 0, 1231, 0⟩,
   ⟨1, 1, 1600, 852, 10122, 462⟩,
   ⟨1, 4, 337, 337, 6087, 173⟩,
   ⟨1, 16, 80, 29, 2809, 13⟩,
   ⟨1, 64, 17, 3, 1230, 1⟩,
   ⟨2, 1, 1600, 852, 10110, 462⟩,
   ⟨2, 4, 328, 331, 6004, 172⟩,
   ⟨2, 16, 77, 23, 2821, 11⟩,
   ⟨2, 64, 17, 1, 1228, 0⟩,
   ⟨3, 1, 1600, 853, 10130, 463⟩,
   ⟨3, 4, 321, 247, 6169, 128⟩,
   ⟨3, 16, 72, 17, 2671, 8⟩,
   ⟨3, 64, 16, 0, 1344, 0⟩,
   ⟨4, 1, 1600, 854, 10124, 463⟩,
   ⟨4, 4, 342, 336, 6108, 174⟩,
   ⟨4, 16, 82, 37, 2830, 18⟩,
   ⟨4, 64, 16, 3, 1178, 1⟩,
   ⟨5, 1, 1600, 853, 10142, 464⟩,
   ⟨5, 4, 335, 319, 6128, 166⟩,
   ⟨5, 16, 79, 33, 2831, 17⟩,
   ⟨5, 64, 14, 1, 1145, -1⟩,
   ⟨6, 1, 1600, 854, 10128, 463⟩,
   ⟨6, 4, 321, 324, 6078, 168⟩,
   ⟨6, 16, 75, 27, 2867, 13⟩,
   ⟨6, 64, 16, 5, 1221, 2⟩,
   ⟨7, 1, 1600, 854, 10126, 464⟩,
   ⟨7, 4, 351, 378, 6158, 196⟩,
   ⟨7, 16, 81, 39, 2823, 19⟩,
   ⟨7, 64, 15, 5, 1159, -1⟩,
   ⟨8, 1, 1600, 857, 10127, 465⟩,
   ⟨8, 4, 324, 320, 6175, 165⟩,
   ⟨8, 16, 75, 14, 2723, 6⟩,
   ⟨8, 64, 17, 0, 1285, 0⟩,
   ⟨9, 1, 1600, 856, 10121, 465⟩,
   ⟨9, 4, 334, 329, 6068, 171⟩,
   ⟨9, 16, 84, 44, 2773, 23⟩,
   ⟨9, 64, 17, 9, 1289, 5⟩]

/-- The exponent x of sigma_b ~ b^-x, from the seeds' mean noise at b = 1, 4, 16, 64 (thousandths). -/
def exponent : Int := 512

end TTLib.Books.ComplexSystems.RG
