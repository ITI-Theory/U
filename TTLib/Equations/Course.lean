/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Equations.Statements
import TTLib.Equations.Fields
import TTLib.Core.Equation

/-!
# The Field Atlas's and the course's shared equations (TTLib equations)

Each was written in both the Field Atlas (Part2/book/field-atlas) and the course (Part2/book/field-atlas-textbook)
until 11 Dec (`python sherlock/equations.py ttlib`'s census); here once, and both cite it.
-/

namespace TTLib.Course

def eqZoomTuple : Equation where
  id := "zoom-tuple"
  lean := [``TTLib.Fields.ZoomTuple]
  name := "The zoom operator on a level's description"
  family := "scaling"
  tex := "Z_{a\\to b}: (D_a,V_a,L_a,B_a,J_a,O_a)\\longrightarrow(D_b,V_b,L_b,B_b,J_b,O_b)"
  symbols := [⟨"D", "the domain", ""⟩, ⟨"V", "the value space", ""⟩, ⟨"L", "the operator", ""⟩,
    ⟨"B", "the boundary", ""⟩, ⟨"J", "the source", ""⟩, ⟨"O", "the observable", ""⟩]
  prose := "A strong transfer between levels maps each component that matters; a weak analogy carries only the roles."

def eqResponseGrammar : Equation where
  id := "response-grammar"
  lean := [``TTLib.Fields.responseGrammar]
  name := "The response grammar"
  family := "propagator"
  tex := "y=O\\left[\\int G_B(x,x')J(x')\\,dx'\\right]+\\epsilon"
  symbols := [⟨"y", "what an observer records", ""⟩, ⟨"O", "the projection to the observable", ""⟩,
    ⟨"G_B", "the kernel defined by the operator and the boundary condition", ""⟩, ⟨"J", "the source", ""⟩,
    ⟨"\\epsilon", "measurement error and model mismatch", ""⟩]
  prose := "A source disturbs a system; a kernel carries the response; a projection makes it recordable."

def eqCriticalDensity : Equation where
  id := "critical-density"
  lean := [``TTLib.Statements.criticalDensity]
  name := "The critical density"
  family := "cosmology"
  tex := "\\rho_c=\\frac{3H_0^2}{8\\pi G}"
  symbols := [⟨"\\rho_c", "the density of a flat universe", ""⟩, ⟨"H_0", "the Hubble constant", ""⟩,
    ⟨"G", "Newton's constant", ""⟩]
  prose := "The density at which the universe is spatially flat; the density fractions are measured against it."

def eqEnclosedMass : Equation where
  id := "enclosed-mass"
  lean := [``TTLib.Statements.enclosedMass]
  name := "The mass inside an orbit"
  family := "cosmology"
  tex := "M(<r) = \\frac{v^2r}{G}"
  symbols := [⟨"M(<r)", "the mass inside radius $r$", ""⟩, ⟨"v", "the circular orbital speed", ""⟩,
    ⟨"G", "Newton's constant", ""⟩]
  prose := "From a circular orbit's speed, the mass it encloses: flat rotation curves imply unseen mass."

def all : List Equation := [eqZoomTuple, eqResponseGrammar, eqCriticalDensity, eqEnclosedMass]

end TTLib.Course
