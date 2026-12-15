/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Papers.P1
import TTLib.Papers.P11
import TTLib.Papers.P13
import TTLib.Papers.P6
import LimbicHopfield
import MTheoryIsomorphism
import TTLib.Core.Basic
import TTLib.Equations.Statements
import TTLib.Equations.Fields
import TTLib.Core.Equation

/-!
# The papers' and books' shared equations (TTLib equations)

Each was written out in two or more papers or books until 12 Dec (`python sherlock/equations.py ttlib`'s census of
equations written in two or more files); here once, and each document cites it (`{{Eq id}}`). The form is the one the
documents already wrote, so citing it changes no reader's page. Where TTLib already had the equation under another
name, the documents' form is a case of it instead (`Master.eqKernelEuclidean`'s `trauma`, `Books.eqDevelopmentalWeight`'s
`measured`, `Master.eqHelmholtz`'s `points`).
-/

namespace TTLib.Shared

def eqConsciousThreshold : Equation where
  id := "conscious-threshold"
  name := "The threshold of conscious perception"
  family := "threshold"
  tex := "\\text{Emotion } i \\text{ is consciously perceived} \\iff |\\mathbf{E}_i(t)| > T_i"
  symbols := [⟨"\\mathbf{E}_i(t)", "the field's i-th emotional component at time t", ""⟩,
    ⟨"T_i", "its threshold of perception", ""⟩]
  prose := "A feeling is felt when its component of the field crosses its threshold; below it the field still acts."
  sources := [.document "P1", .document "P7", .document "C2-book-09"]
  lean := [``TTLib.Papers.P1.Perceived]

def eqBodyNeural : Equation where
  id := "body-neural-field"
  name := "The emotional field as body and nervous system together"
  family := "field"
  tex := "\\mathbf{E}(x,t) = \\mathbf{E}_\\text{body}(x,t) \\otimes \\mathbf{E}_\\text{neural}(x,t)"
  symbols := [⟨"\\mathbf{E}(x,t)", "the emotional field", ""⟩,
    ⟨"\\mathbf{E}_\\text{body}", "its bodily part", ""⟩, ⟨"\\mathbf{E}_\\text{neural}", "its neural part", ""⟩]
  prose := "Neither the body nor the nervous system alone: the field is their product."
  sources := [.document "P1", .document "P7"]
  lean := [``TTLib.Core.Affect]

def eqGradientFlow : Equation where
  id := "gradient-flow"
  lean := [``TTLib.Fields.SolvesGradientFlow]
  name := "The emotional state's descent on its landscape"
  family := "hopfield"
  tex := "\\dot{\\mathbf{e}}(t) = -\\nabla H(\\mathbf{e}) + \\eta(t)"
  symbols := [⟨"\\mathbf{e}", "the emotional state vector", ""⟩, ⟨"H", "the Hopfield energy", ""⟩,
    ⟨"\\eta(t)", "noise", ""⟩]
  prose := "The state runs downhill on the energy landscape into a basin; noise lets it cross a barrier."
  sources := [.document "P1", .document "P6", .document "P7"]
  cases := [⟨"driven", "J_{\\text{user}} \\neq 0", "\\dot{e} = -\\nabla H(e) + J_{\\text{user}}(t) + \\eta(t)"⟩]

def eqKramers : Equation where
  id := "kramers-escape-time"
  lean := [``TTLib.Statements.kramersTime]
  name := "Kramers' mean escape time from a basin"
  family := "hopfield"
  tex := "\\langle T \\rangle = \\frac{2\\pi\\gamma}{\\omega_A \\omega_B}\\,e^{\\Delta V / D}"
  symbols := [⟨"\\langle T \\rangle", "the mean time to leave basin A", ""⟩, ⟨"\\gamma", "the damping", ""⟩,
    ⟨"\\omega_A", "the curvature frequency at the basin's floor", ""⟩,
    ⟨"\\omega_B", "the curvature frequency at the barrier's top", ""⟩,
    ⟨"\\Delta V", "the barrier's height", ""⟩, ⟨"D", "the noise strength", ""⟩]
  prose := "The time to leave a basin grows exponentially with the barrier: a deep pattern holds."
  sources := [.document "P10", .document "booklet", .baseline "Kramers (1940)"]

def eqTimeEvolution : Equation where
  id := "time-evolution"
  lean := [``TTLib.Statements.timeEvolution]
  name := "The quantum time-evolution operator"
  family := "quantum"
  tex := "U(t) = e^{-i\\hat{H}t/\\hbar}"
  symbols := [⟨"\\hat{H}", "the Hamiltonian", ""⟩, ⟨"t", "time", ""⟩, ⟨"\\hbar", "the reduced Planck constant", ""⟩]
  prose := "In real time the factor oscillates; in imaginary time it decays (the Wick rotation)."
  sources := [.document "P1", .document "P6"]
  cases := [⟨"wick", "t \\to -i\\tau", "e^{-i\\hat{H}(-i\\tau)/\\hbar} = e^{-\\hat{H}\\tau/\\hbar}"⟩]
  baseline := "penrose-22-unitary-evolution"

def eqDevelopmentalBlend : Equation where
  id := "developmental-blend"
  name := "The coupling blended by developmental age"
  family := "trauma"
  tex := "W(\\tau_d) = f(\\tau_d)\\cdot W_0 + \\bigl(1 - f(\\tau_d)\\bigr)\\cdot W_{\\text{trauma}}"
  symbols := [⟨"W_0", "the neurotypical coupling", ""⟩, ⟨"W_{\\text{trauma}}", "the modified coupling", ""⟩,
    ⟨"f(\\tau_d)", "the developmental weight", ""⟩]
  prose := "The earlier the modification, the more of the coupling it shapes."
  sources := [.document "P1", .document "P6"]
  lean := [``TTLib.Papers.P6.blend]

def eqLimbicTemperature : Equation where
  id := "limbic-temperature"
  name := "The limbic layer sets the temperature"
  family := "limbic"
  tex := "T(t) = T_0 + \\sigma \\cdot \\Phi_\\text{limbic}(t)"
  symbols := [⟨"T(t)", "the network's temperature", ""⟩, ⟨"T_0", "its baseline", ""⟩,
    ⟨"\\sigma", "the stress gain", ""⟩, ⟨"\\Phi_\\text{limbic}(t)", "the limbic field", ""⟩]
  prose := "Somatic stress heats the network: more noise and more basin-hopping."
  sources := [.document "P11", .document "P13"]
  lean := [``LimbicHopfield.modulatedTemp]

def eqLimbicWeights : Equation where
  id := "limbic-weights"
  name := "The limbic layer modulates the weights"
  family := "limbic"
  tex := "W(t) = W_0 + \\gamma \\cdot \\Phi_\\text{limbic}(t) \\cdot J"
  symbols := [⟨"W(t)", "the coupling matrix", ""⟩, ⟨"W_0", "its baseline", ""⟩,
    ⟨"\\gamma", "the modulation gain", ""⟩, ⟨"J", "the modulation's pattern", ""⟩]
  prose := "Somatic stress reshapes the landscape itself, not only the noise on it."
  sources := [.document "P11", .document "P13"]
  lean := [``LimbicHopfield.modulatedW]

def eqLimbicBaseline : Equation where
  id := "limbic-baseline"
  name := "With no somatic stress the limbic terms vanish"
  family := "limbic"
  tex := "T(t) = T_0, \\quad W(t) = W_0"
  symbols := [⟨"T_0", "the baseline temperature", ""⟩, ⟨"W_0", "the baseline coupling", ""⟩]
  prose := "The correspondence principle: at $\\Phi = 0$ the limbic model is the plain Hopfield network."
  sources := [.document "P11", .document "P13"]
  lean := [``LimbicHopfield.calm_temp_is_baseline, ``LimbicHopfield.calm_weight_is_baseline]

def eqSoftmaxLimit : Equation where
  id := "softmax-limit"
  name := "Softmax becomes a hard choice in the cold limit"
  family := "limbic"
  tex := "\\lim_{\\beta \\to \\infty} \\text{softmax}(\\beta \\cdot z)_i = \\mathbf{1}[i = \\arg\\max z]"
  symbols := [⟨"\\beta", "the inverse temperature", ""⟩, ⟨"z", "the scores", ""⟩]
  prose := "Cold, the soft attention picks one winner."
  sources := [.document "P13", .document "P11"]
  lean := [``TTLib.Papers.P13.softmax_tendsto, ``TTLib.Papers.P11.softmax_vanishes]

def eqFeynmanPropagator : Equation where
  id := "feynman-propagator"
  lean := [``TTLib.Statements.feynmanPropagator]
  name := "The propagator in frequency"
  family := "propagator"
  tex := "G(\\omega) = \\frac{1}{\\omega^2 - m^2 + i\\epsilon}"
  symbols := [⟨"\\omega", "the frequency", ""⟩, ⟨"m", "the mass", ""⟩,
    ⟨"\\epsilon", "the small positive number that picks the causal response", ""⟩]
  prose := "The response peaks where the frequency meets the mass: resonance."
  sources := [.document "P4", .document "P17"]

def eqRetardedDamped : Equation where
  id := "retarded-green-damped"
  name := "The damped retarded Green's function"
  family := "kernel"
  tex := "G_R(r,\\tau) = \\frac{1}{4\\pi r}\\,e^{-k v_s \\tau}\\,\\delta(\\tau - r/v_s)\\,\\theta(\\tau)"
  symbols := [⟨"r", "the distance from the source", ""⟩, ⟨"\\tau", "the time since the event", ""⟩,
    ⟨"v_s", "the signal speed", ""⟩, ⟨"k", "the damping per unit length", ""⟩]
  prose := "A poke arrives after the travel time $r/v_s$, weakened with distance and damped on the way."
  sources := [.document "P10", .document "booklet"]

def eqRetardedType : Equation where
  id := "retarded-green-type"
  lean := [``TTLib.Fields.RetardedGreenType]
  name := "The retarded Green's function as a Lean type"
  family := "kernel"
  tex := "G_R : (t\\,t' : \\mathrm{Time}) \\to (t' < t) \\to \\mathrm{Space} \\to \\mathrm{Space} \\to \\mathrm{Field}"
  prose := "Causality in the type: the function cannot be called without a proof that the cause came first."
  sources := [.document "P10", .document "booklet"]

def eqTwoPoint : Equation where
  id := "two-point-function"
  lean := [``TTLib.Fields.twoPoint]
  name := "The field's two-point function"
  family := "propagator"
  tex := "G_{\\mu\\nu}(x, x') = \\langle \\Phi_\\mu(x)\\, \\Phi_\\nu(x') \\rangle_0"
  symbols := [⟨"\\Phi_\\mu", "the field's components", ""⟩, ⟨"\\langle\\cdot\\rangle_0", "the free-field average", ""⟩]
  prose := "The propagator is the correlation of the field with itself between two points."
  sources := [.document "C2-book-02"]

def eqElevenParts : Equation where
  id := "eleven-parts"
  name := "The eleven dimensions by their parts"
  family := "eleven"
  tex := "M_{11}=M_4\\times P_3\\times L_1\\times C_3"
  symbols := [⟨"M_4", "spacetime", ""⟩, ⟨"P_3", "the propagator", ""⟩, ⟨"L_1", "the limbic axis", ""⟩,
    ⟨"C_3", "the cortex", ""⟩]
  prose := "Four, three, one and three: eleven, built bottom up."
  sources := [.document "C2-book-02", .document "C2-book-09"]
  lean := [``SomaField.MTheory.MTheory11D]

def eqNucleation : Equation where
  id := "nucleation-tunnelling"
  lean := [``TTLib.Fields.nucleationProb]
  name := "The rupture's nucleation as tunnelling"
  family := "geophysics"
  tex := "P_\\text{nucl} \\approx \\exp\\left(-\\frac{2}{\\hbar_\\text{geo}}\\int_{q_1}^{q_2} \\sqrt{2m\\,(V(q) - E)}\\,dq\\right)"
  symbols := [⟨"P_\\text{nucl}", "the probability that a rupture nucleates", ""⟩,
    ⟨"\\hbar_\\text{geo}", "the fault's effective noise scale", ""⟩, ⟨"V(q)", "the barrier along the slip path", ""⟩]
  prose := "A fault crosses its barrier the way a particle tunnels: the WKB exponent, read as a model."
  sources := [.document "C2-book-06"]
  difference := .reinterpretation

def all : List Equation := [eqConsciousThreshold, eqBodyNeural, eqGradientFlow, eqKramers, eqTimeEvolution,
  eqDevelopmentalBlend, eqLimbicTemperature, eqLimbicWeights, eqLimbicBaseline, eqSoftmaxLimit, eqFeynmanPropagator,
  eqRetardedDamped, eqRetardedType, eqTwoPoint, eqElevenParts, eqNucleation]

end TTLib.Shared
