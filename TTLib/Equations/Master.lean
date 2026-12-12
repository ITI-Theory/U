/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import UniversalSomaticField
import Fishing.Gravity
import Fishing.KleinGordon
import Fishing.KaluzaKlein
import TTLib.Core.Equation

/-!
# The master equation (TTLib equations)

The programme's one equation in its three forms: Helmholtz (oscillation), screened (decay) and
Klein-Gordon (in time). The census of ISS-128 found documents writing the first and the last with
one letter `k` for two things; here `k` is a wavenumber and `m` a mass, and each form names the
Lean that solves it. The forms are related by their cases: Klein-Gordon at a single frequency with
no mass is Helmholtz with `k = ω/v` (`Fishing.KaluzaKlein.two_signs`); static, it is the screened
form.
-/

namespace TTLib.Master

def symG : Symbol := ⟨"G(\\mathbf{x},\\mathbf{x}')",
  "the field's response at $\\mathbf{x}$ to a unit poke at $\\mathbf{x}'$ (the Green's function)", ""⟩
def symDelta : Symbol := ⟨"\\delta", "the poke (a unit impulse)", ""⟩

def eqHelmholtz : Equation where
  id := "master-helmholtz"
  name := "The master equation, Helmholtz form"
  family := "master"
  tex := "(\\nabla^2 + k^2)\\,G(\\mathbf{x},\\mathbf{x}') = -\\delta(\\mathbf{x}-\\mathbf{x}')"
  symbols := [symG, ⟨"k", "the wavenumber ($\\omega/v$ for a field at one frequency)", ""⟩, symDelta]
  prose := "A poke at one point answers everywhere as an oscillation: the same operator at every scale, \
    with $k$ set by the scale's own wave."
  sources := [.document "P11"]
  cases := [⟨"three-d", "\\text{in three dimensions}",
    "G(r) = \\frac{e^{ikr}}{4\\pi r}"⟩,
    ⟨"points", "\\text{in three dimensions, between two points}",
    "G(x, x') = \\frac{e^{ik|x-x'|}}{4\\pi|x-x'|}"⟩]
  lean := [``SomaField.Universal.greens_fn_is_SHO, ``Fishing.Gravity.wave_solves]

def eqScreened : Equation where
  id := "master-screened"
  name := "The master equation, screened form"
  family := "master"
  tex := "(\\nabla^2 - m^2)\\,G(\\mathbf{x},\\mathbf{x}') = -\\delta(\\mathbf{x}-\\mathbf{x}')"
  symbols := [symG, ⟨"m", "the mass of the carrier (its inverse is the response's range)", ""⟩,
    symDelta]
  prose := "With a massive carrier the response decays instead of oscillating: a poke reaches about \
    $1/m$ and fades."
  sources := [.document "P11"]
  cases := [
    ⟨"yukawa", "\\text{in three dimensions}", "G_Y(r) = \\frac{e^{-mr}}{4\\pi r}"⟩,
    ⟨"coulomb", "m = 0", "G_C(r) = \\frac{1}{4\\pi r}"⟩]
  lean := [``Fishing.Gravity.yukawa_solves]
  levels := ["nuclear", "atomic"]

def eqKleinGordon : Equation where
  id := "master-klein-gordon"
  name := "The master equation in time, Klein-Gordon form"
  family := "master"
  tex := "\\left(\\frac{1}{v^2}\\partial_t^2 - \\nabla^2 + m^2\\right)\\Phi = -J"
  symbols := [⟨"\\Phi", "the field", ""⟩, ⟨"v", "the propagation speed at the scale", ""⟩,
    ⟨"m", "the mass", ""⟩, ⟨"J", "the source", ""⟩]
  prose := "The master equation in time: a plane wave solves it exactly when \
    $\\omega^2 = v^2(p^2 + m^2)$."
  sources := [.document "P10", .document "booklet"]
  cases := [
    ⟨"one-frequency", "m = 0,\\ \\Phi = \\psi\\cos\\omega t",
      "(\\nabla^2 + (\\omega/v)^2)\\,\\psi = J"⟩,
    ⟨"static", "\\partial_t\\Phi = 0", "(\\nabla^2 - m^2)\\,\\Phi = J"⟩]
  lean := [``Fishing.KleinGordon.dispersion, ``Fishing.KaluzaKlein.kk_reduction,
    ``Fishing.KaluzaKlein.two_signs]

/-- The two kernels (ISS-130, decided 9 Dec: both): the field's Euclidean correlation, symmetric in `τ`, and the
causal memory, which only remembers the past (`θ(τ)`) and, with the damping term, rings as it fades. -/
def eqKernelEuclidean : Equation where
  id := "kernel-euclidean"
  name := "The trauma kernel as the field's Euclidean correlation"
  family := "kernel"
  tex := "K(\\tau) = \\sum_k A_k\\,e^{-|\\tau|/\\tau_k}"
  symbols := [⟨"\\tau", "the Euclidean time between two moments", ""⟩,
    ⟨"A_k", "the weight of the k-th trace", ""⟩, ⟨"\\tau_k", "the k-th trace's correlation time", ""⟩]
  prose := "Symmetric in $\\tau$: a correlation, read both ways (the Wick rotation of the field's propagator)."
  sources := [.document "P1", .document "P14"]
  cases := [⟨"trauma", "\\text{the traces of trauma}", "K_{\\text{trauma}}(\\tau) = \\sum_k A_k\\, e^{-|\\tau|/\\tau_k}"⟩]
  lean := [``Fishing.KleinGordon.kernel_euclidean]

def eqKernelMemory : Equation where
  id := "kernel-memory"
  name := "The causal memory kernel"
  family := "kernel"
  tex := "K(\\tau) = K_0\\,e^{-\\tau/\\tau_m}\\,\\theta(\\tau)"
  symbols := [⟨"\\tau", "the time since the event", ""⟩, ⟨"K_0", "the kernel's strength", ""⟩,
    ⟨"\\tau_m", "the memory time", ""⟩, ⟨"\\theta", "the step function (only the past counts)", ""⟩]
  prose := "Only the past is remembered. As a real-time memory it needs the damping term: the field then rings as \
    it fades, $e^{-t/\\tau_m}\\cos\\omega t$ with $\\tau_m = 2/\\gamma$; overdamped it creeps, with \
    $\\tau_m \\approx \\gamma/(kv)^2$."
  sources := [.document "P10"]
  cases := [⟨"damped", "\\gamma > 0", "K(\\tau) = K_0\\,e^{-\\tau/\\tau_m}\\cos(\\omega\\tau)\\,\\theta(\\tau)"⟩,
    ⟨"overdamped", "\\gamma \\ge 2kv", "\\tau_m = 1\\big/\\big(\\gamma/2 - \\sqrt{\\gamma^2/4 - k^2v^2}\\big) \\approx \\gamma/(kv)^2"⟩]
  lean := [``Fishing.KleinGordon.kernel_not_mode, ``Fishing.KleinGordon.damped_solves,
    ``Fishing.KleinGordon.damped_envelope, ``Fishing.KleinGordon.slowMode_solves,
    ``Fishing.KleinGordon.slowRate_bounds]

def all : List Equation := [eqHelmholtz, eqScreened, eqKleinGordon, eqKernelEuclidean, eqKernelMemory]

end TTLib.Master
