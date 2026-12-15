/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Shapes
import TTLib.Papers.P9
import TTLib.Equations.Hopfield
import TTLib.Books.FormalMathematics.Winding
import TTLib.Equations.Statements
import TTLib.Equations.Fields
import TTLib.Core.Equation

/-!
# The books' headline equations (TTLib equations)

Each book of the fractal thesis shows one equation in its block identity (`hud_equation` in Dist/PAPERS.yaml,
which now cites these). First written there as plain text; here once, in LaTeX, with their symbols. The family
names the real grouping; the source names the book (its id in PAPERS.yaml) and the papers that write it too.
-/

namespace TTLib.Books

def eqScaleLength : Equation where
  id := "scale-length"
  lean := [``TTLib.Statements.scaleLength]
  name := "The scale's length"
  family := "master"
  tex := "\\ell = 1/k"
  symbols := [⟨"\\ell", "the reach of a response at the scale", ""⟩,
    ⟨"k", "the wavenumber of the master equation at that scale", ""⟩]
  prose := "Each scale has its own length, the inverse of its wavenumber: the zoom moves $\\ell$ and $k$ together."
  sources := [.document "C2-book-08", .document "P11"]

def eqEscape : Equation where
  id := "escape-probability"
  name := "Escape from a basin"
  family := "hopfield"
  tex := "P_{\\mathrm{escape}} \\sim e^{-\\Delta H/T}"
  symbols := [⟨"\\Delta H", "the height of the barrier between two basins", ""⟩,
    ⟨"T", "the effective temperature (the noise that drives the field)", ""⟩]
  prose := "Leaving an attractor is exponentially hard in the barrier's height and exponentially easier with noise."
  sources := [.document "C2-book-10"]
  lean := [``TTLib.Papers.P9.warmer_escapes]

def eqLinearUpdate : Equation where
  id := "linear-update"
  lean := [``TTLib.Statements.linearRun, ``TTLib.Statements.linearRun_succ]
  name := "One step of a propagator"
  family := "propagator"
  tex := "\\mathbf{x}(t+1) = G\\,\\mathbf{x}(t) + J(t)"
  symbols := [⟨"\\mathbf{x}", "the state", ""⟩, ⟨"G", "the propagator (one step of the response)", ""⟩,
    ⟨"J", "the input at that step", ""⟩]
  prose := "A system's next state is its propagated present plus what comes in."
  sources := [.document "C2-book-04"]

def eqMemory : Equation where
  id := "memory-convolution"
  lean := [``TTLib.Fields.memoryConvolution]
  name := "A response with memory"
  family := "propagator"
  tex := "\\phi(t) = \\int K(t-t')\\,J(t')\\,dt'"
  symbols := [⟨"\\phi", "the response", ""⟩, ⟨"K", "the memory kernel (how long a past input still acts)", ""⟩,
    ⟨"J", "the source", ""⟩]
  prose := "The present response sums every past input, each weighted by how far back it lies."
  sources := [.document "C2-book-09"]

def eqAffectResponse : Equation where
  id := "affect-response"
  lean := [``TTLib.Fields.memoryConvolution]
  name := "The affect's response to a stimulus"
  family := "propagator"
  tex := "\\delta\\mathbf{e}(t) = (G_{\\mathrm{affect}} * s)(t)"
  symbols := [⟨"\\delta\\mathbf{e}", "the change in the emotional state", ""⟩,
    ⟨"G_{\\mathrm{affect}}", "the affect's propagator", ""⟩, ⟨"s", "the stimulus (a sound or a scene)", ""⟩,
    ⟨"*", "convolution in time", ""⟩]
  prose := "What a piece does to a listener is its stimulus convolved with the affect's response."
  sources := [.document "C2-book-12"]

def eqStochasticUpdate : Equation where
  id := "stochastic-update"
  lean := [``TTLib.Statements.logistic, ``TTLib.Statements.flipUpProb]
  name := "A unit's stochastic update"
  family := "hopfield"
  tex := "P(s_i \\to 1) = \\sigma\\Bigl(\\sum_j G_{ij}\\,s_j - \\theta_i\\Bigr)"
  symbols := [⟨"s_i", "a unit's state (a person or a neuron)", ""⟩, ⟨"G_{ij}", "the coupling between units", ""⟩,
    ⟨"\\theta_i", "the unit's threshold", ""⟩, ⟨"\\sigma", "the logistic function", ""⟩]
  prose := "A unit switches on with a probability set by its coupled neighbours against its own threshold."
  sources := [.document "C2-book-13"]

def eqWinding : Equation where
  id := "winding-number"
  name := "The winding number"
  family := "topology"
  tex := "n = \\frac{1}{2\\pi}\\oint d\\theta"
  symbols := [⟨"n", "the winding number (an integer)", ""⟩, ⟨"\\theta", "the phase around a closed loop", ""⟩]
  prose := "How many times a phase turns around a loop: an integer, so it cannot change by small steps."
  sources := [.document "C2-book-15"]
  lean := [``TTLib.Books.FormalMathematics.Winding.turning]

def eqDevelopmentalWeight : Equation where
  id := "developmental-weight"
  lean := [``TTLib.Statements.developmentalWeight]
  name := "The developmental weight"
  family := "trauma"
  tex := "f(\\tau_d) = \\tanh(\\tau_d/\\tau_c)"
  symbols := [⟨"\\tau_d", "the developmental age in months at the primary traumatic modification", ""⟩,
    ⟨"\\tau_c", "the critical age (about 36 months)", ""⟩,
    ⟨"f", "the weight of the neurotypical coupling against the modified one", ""⟩]
  prose := "The earlier the modification, the more of the coupling it shapes: $W(\\tau_d) = f(\\tau_d)\\,W_0 + \
    (1 - f(\\tau_d))\\,W_{\\mathrm{trauma}}$."
  sources := [.document "C2-book-11", .document "P1"]
  cases := [⟨"measured", "\\tau_c \\approx 36\\text{ months}",
    "f(\\tau_d) = \\tanh\\!\\left(\\frac{\\tau_d}{\\tau_c}\\right), \\qquad \\tau_c \\approx 36 \\text{ months}"⟩]

def eqElastodynamics : Equation where
  id := "elastodynamics"
  lean := [``TTLib.Fields.SolvesElastodynamics, ``TTLib.Fields.stress]
  name := "Linear elastodynamics"
  family := "geophysics"
  tex := "\\rho\\,\\ddot u_i = \\partial_j \\sigma_{ij} + f_i,\\qquad \\sigma_{ij} = \\lambda\\,\\delta_{ij}\\,\\partial_k u_k+\\mu(\\partial_i u_j+\\partial_j u_i)"
  symbols := [⟨"\\rho", "the density", ""⟩, ⟨"u_i", "the displacement", ""⟩, ⟨"\\sigma_{ij}", "the stress tensor", ""⟩,
    ⟨"f_i", "the body force", ""⟩, ⟨"\\lambda", "the first Lamé parameter", ""⟩, ⟨"\\mu", "the shear modulus", ""⟩]
  prose := "Seismic waves in an isotropic elastic medium: its Green's tensor is the seismic propagator."
  sources := [.document "C2-book-06"]

def eqHopfieldSpins : Equation where
  id := "hopfield-spins"
  name := "The Hopfield energy of binary units"
  family := "hopfield"
  tex := "H(s)=-\\frac12\\sum_{i,j}W_{ij}s_is_j-\\sum_i b_is_i"
  symbols := [⟨"s_i", "a unit's binary state (a player's action)", ""⟩, ⟨"W_{ij}", "the symmetric coupling", ""⟩,
    ⟨"b_i", "the unit's bias", ""⟩]
  prose := "With symmetric weights, asynchronous best responses descend it: a potential game's equilibria are its minima."
  sources := [.document "C2-book-14"]
  lean := [``TTLib.Hopfield.energy]

def eqPotentialGame : Equation where
  id := "potential-game"
  name := "An exact potential game"
  family := "game"
  tex := "u_i(a_i,s_{-i})-u_i(b_i,s_{-i})=\\Phi(a_i,s_{-i})-\\Phi(b_i,s_{-i})"
  symbols := [⟨"u_i", "player i's payoff", ""⟩, ⟨"a_i", "one strategy of player i", ""⟩, ⟨"b_i", "another", ""⟩,
    ⟨"s_{-i}", "the other players' strategies", ""⟩, ⟨"\\Phi", "the potential", ""⟩]
  prose := "Every unilateral change of payoff is the same change of one potential: no move raises a payoff exactly when none raises $\\Phi$."
  sources := [.document "C2-book-14"]
  lean := [``TTLib.Shapes.ExactPotential, ``TTLib.Shapes.ExactPotential.nash_iff]

def eqQuantumHopfield : Equation where
  id := "quantum-hopfield"
  lean := [``TTLib.Fields.quantumHopfield]
  name := "The Hopfield energy with a transverse field"
  family := "hopfield"
  tex := "\\hat H_Q=-\\frac12\\sum_{ij}W_{ij}\\hat\\sigma_i^z\\hat\\sigma_j^z-\\sum_i b_i\\hat\\sigma_i^z-\\Gamma\\sum_i\\hat\\sigma_i^x"
  symbols := [⟨"\\hat\\sigma_i^z", "the Pauli z operator on unit i", ""⟩, ⟨"\\hat\\sigma_i^x", "the Pauli x operator on unit i", ""⟩,
    ⟨"W_{ij}", "the coupling", ""⟩, ⟨"b_i", "the bias", ""⟩, ⟨"\\Gamma", "the transverse field (the quantum tunnelling)", ""⟩]
  prose := "The Hopfield energy as an Ising Hamiltonian with a transverse field: the model QUANT-EXP-1 simulates."
  sources := [.document "C2-book-02", .document "P2"]

def all : List Equation :=
  [eqScaleLength, eqEscape, eqLinearUpdate, eqMemory, eqAffectResponse, eqStochasticUpdate, eqWinding,
   eqDevelopmentalWeight, eqElastodynamics, eqHopfieldSpins, eqPotentialGame, eqQuantumHopfield]

end TTLib.Books
