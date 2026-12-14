/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Equations.Statements
import TTLib.Equations.Fields
import TTLib.Core.Equation

/-!
# The working model's equations: the cortex as a neural field (TTLib equations)

The soma-field network as a working model (ISS-180): Robinson's corticothalamic neural field (Robinson et al. 2001;
Rowe, Robinson and Rennie 2004) on the cortical sheet, with the programme's memory layer laid over its wiring. The
limbic layer's temperature and weights are cited, not repeated (`limbic-temperature`, `limbic-weights`).
-/

namespace TTLib.NeuralField

def eqCorticalWave : Equation where
  id := "cortical-wave"
  lean := [``TTLib.Fields.SolvesCorticalWave]
  name := "The cortical wave"
  family := "neural-field"
  tex := "\\left[\\frac{1}{\\gamma_e^{2}}\\partial_t^{2} + \\frac{2}{\\gamma_e}\\partial_t + 1 - r_e^{2}\\nabla^{2}\\right]\\phi_e(\\mathbf{r},t) = S\\big(V_e(\\mathbf{r},t)\\big)"
  symbols := [⟨"\\phi_e", "the excitatory activity spreading over the cortical sheet", ""⟩,
    ⟨"\\gamma_e", "its damping rate", ""⟩, ⟨"r_e", "its range along the sheet", ""⟩,
    ⟨"\\nabla^{2}", "the Laplacian on the folded sheet", ""⟩, ⟨"S(V_e)", "the firing rate at the soma", ""⟩]
  prose := "Activity spreads over the cortical sheet as a damped wave, driven by where the cells fire (Robinson's \
    neural field): the programme's master equation with the sheet as its space."
  sources := [.document "C2-book-05"]

def eqDendritic : Equation where
  id := "dendritic-response"
  lean := [``TTLib.Statements.SolvesDendritic]
  name := "The dendrites' response"
  family := "neural-field"
  tex := "\\left[\\frac{1}{\\alpha\\beta}\\frac{d^{2}}{dt^{2}} + \\left(\\frac{1}{\\alpha}+\\frac{1}{\\beta}\\right)\\frac{d}{dt} + 1\\right]V_a(t) = \\sum_b \\nu_{ab}\\,\\phi_b(t-\\tau_{ab})"
  symbols := [⟨"V_a", "the mean membrane potential of population a", ""⟩,
    ⟨"\\alpha", "the dendrites' decay rate", ""⟩, ⟨"\\beta", "their rise rate", ""⟩,
    ⟨"\\nu_{ab}", "the strength of the connection from b to a", ""⟩,
    ⟨"\\tau_{ab}", "its delay (half the cortex-thalamus round trip between cortex and thalamus)", ""⟩]
  prose := "Each population smooths its input in time and adds what arrives from the others after their delays: \
    cortex to thalamus and back is the loop whose ringing is the alpha rhythm."
  sources := [.document "C2-book-05"]

def eqFiring : Equation where
  id := "firing-response"
  lean := [``TTLib.Statements.firingResponse]
  name := "Firing from potential"
  family := "neural-field"
  tex := "S(V) = \\frac{Q_{\\max}}{1 + e^{-(V-\\theta)/\\sigma'}}"
  symbols := [⟨"Q_{\\max}", "the highest firing rate", ""⟩, ⟨"\\theta", "the threshold", ""⟩,
    ⟨"\\sigma'", "the spread of thresholds over the population", ""⟩]
  prose := "A population fires more as its potential rises past threshold and saturates: the field's nonlinearity, \
    and where a temperature acts."
  sources := [.document "C2-book-05"]

def eqLoopSpectrum : Equation where
  id := "loop-spectrum"
  lean := [``TTLib.Fields.LoopSpectrum, ``TTLib.Fields.loopL]
  name := "The cortex-thalamus loop's response"
  family := "neural-field"
  tex := "q^{2}r_e^{2} = \\left(1 - \\frac{i\\omega}{\\gamma_e}\\right)^{2} - \\frac{G_{ee}L + (G_{ese}L^{2} + G_{esre}L^{3})\\,e^{i\\omega t_0}/(1 - G_{srs}L^{2})}{1 - G_{ei}L}"
  symbols := [⟨"\\omega", "the angular frequency", ""⟩,
    ⟨"L", "the dendritic filter (1 - i\\omega/\\alpha)^{-1}(1 - i\\omega/\\beta)^{-1}", ""⟩,
    ⟨"G_{ab}", "the loop gains between cortex (e and i) and thalamus (s and r)", ""⟩,
    ⟨"t_0", "the cortex-thalamus round trip", ""⟩]
  prose := "Linearised about rest the model is a propagator whose poles are the brain's rhythms; this is the form \
    fitted to the resting EEG in the Neuroscience book (Rowe, Robinson and Rennie)."
  sources := [.document "C2-book-05"]

def eqMemoryLayer : Equation where
  id := "memory-layer"
  lean := [``TTLib.Statements.memoryCoupling]
  name := "The memory layer on the sheet"
  family := "neural-field"
  tex := "\\nu_{ee}^{ij} = \\nu_{ee} + \\frac{\\kappa}{N_p}\\sum_{\\mu=1}^{M}\\xi_i^{\\mu}\\xi_j^{\\mu}"
  symbols := [⟨"\\nu_{ee}^{ij}", "the excitatory coupling between patches i and j of the sheet", ""⟩,
    ⟨"\\kappa", "the strength of the stored memories", ""⟩, ⟨"\\xi^{\\mu}", "a stored pattern over the patches", ""⟩,
    ⟨"M", "the number of patterns", ""⟩, ⟨"N_p", "the number of patches the patterns span", ""⟩]
  prose := "The memories are written into the sheet's own wiring, Hebb's rule laid over the field: a thought is a \
    pattern of activity the wiring holds, and the limbic layer heats and reshapes it. Normalised as Hopfield's, by the \
    patches (corrected 13 Dec from 1/M, which weakened every pattern as more were stored: ISS-180). The \
    coupling acts on the local firing S(u), the parcels' mean, not on the wave field phi_e an EEG sees: through \
    the field it recalls 22 cues in 100, through the firing 74 on 64 parcels (the ideal Hopfield network's own \
    reach there, 72) and 100 of 100 on 256 (ISS-180, steps 3d, 3g, 3h)."
  sources := [.document "C2-book-05", .document "P13"]

def all : List Equation := [eqCorticalWave, eqDendritic, eqFiring, eqLoopSpectrum, eqMemoryLayer]

end TTLib.NeuralField
