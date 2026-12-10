/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Matrix.Mul
import Hopfield
import TTLib.Core.Equation

/-!
# The Hopfield energy (TTLib equations)

The energy of the emotional field, `H(e) = -½ eᵀWe - bᵀe`, written by P2, P3, P4, P7, P9, P17, the booklet
and six books, in three forms (with the bias `b`, with `θ`, without a bias). One form here, the bias written `b`
(θ is kept for thresholds); the form without a bias is its case `b = 0`, and the character-pattern
network of `paper/proofs/Hopfield.lean` is that case.
-/

namespace TTLib.Hopfield

open Matrix

variable {n : Type*} [Fintype n]

/-- The Hopfield energy with a bias: `H(e) = -½ eᵀWe - bᵀe`. -/
noncomputable def energy (W : Matrix n n ℝ) (b e : n → ℝ) : ℝ :=
  -(1 / 2) * (e ⬝ᵥ (W *ᵥ e)) - b ⬝ᵥ e

/-- Without a bias, the energy is the quadratic form alone. -/
theorem energy_no_bias (W : Matrix n n ℝ) (e : n → ℝ) :
    energy W 0 e = -(1 / 2) * (e ⬝ᵥ (W *ᵥ e)) := by
  simp [energy]

/-- The character-pattern network's energy (`paper/proofs/Hopfield.lean`) is the case `b = 0`. -/
theorem demo_energy_is_no_bias (w : HopfieldDemo.Wmat) (s : HopfieldDemo.Pattern) :
    HopfieldDemo.energy w s = energy w 0 s := by
  simp [energy, HopfieldDemo.energy, dotProduct]

/-- The equation, once. -/
def eqEnergy : Equation where
  id := "hopfield-energy"
  name := "The Hopfield energy"
  family := "hopfield"
  tex := "H(\\mathbf{e}) = -\\tfrac{1}{2}\\,\\mathbf{e}^\\top W\\,\\mathbf{e} - \\mathbf{b}^\\top\\mathbf{e}"
  symbols := [
    ⟨"\\mathbf{e}", "the emotional state vector (one component per mode)", ""⟩,
    ⟨"W", "the symmetric coupling matrix (which modes amplify or suppress each other)", ""⟩,
    ⟨"\\mathbf{b}", "the bias vector (each mode's resting preference: the depth of its attractor)", ""⟩]
  prose := "The field moves toward lower $H$; its local minima are the attractor basins, the stable \
    emotional states."
  sources := [.document "P2", .document "P3", .document "P4", .document "P7", .document "P9", .document "P17",
    .document "booklet"]
  cases := [⟨"no-bias", "\\mathbf{b} = 0",
    "H(\\mathbf{e}) = -\\tfrac{1}{2}\\,\\mathbf{e}^\\top W\\,\\mathbf{e}"⟩]
  lean := [``energy, ``energy_no_bias, ``demo_energy_is_no_bias]
  levels := ["human-vertebrate"]

def all : List Equation := [eqEnergy]

end TTLib.Hopfield
