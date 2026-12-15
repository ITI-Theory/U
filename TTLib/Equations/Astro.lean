/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Equation

/-!
# The standard equations of the levels above the planet (TTLib equations; Astrophysics and Cosmology)

The laws the cosmos book's spine sets beside the grammar, level by level, where neither the programme's master
equations nor the Penrose index already hold them. Each is standard physics, written fresh, with its source; none is
the programme's. `astro-yukawa` is the added term of the correspondence principle that the Physics volume refuted as
the zoom's reading of gravity.
-/

namespace TTLib.Astro

def all : List Equation := [
    { id := "astro-einstein-field", name := "Einstein's field equations", family := "astro",
      tex := "G_{\\mu\\nu}+\\Lambda g_{\\mu\\nu}=\\frac{8\\pi G}{c^4}\\,T_{\\mu\\nu}",
      prose := "Matter and energy tell spacetime how to curve; the curvature is the gravity.",
      sources := [.baseline "Einstein 1915; Will 2014, Living Reviews in Relativity 17, 4"],
      levels := ["orbital-system", "stellar", "compact-object", "galactic-disc", "galactic-halo", "galaxy-cluster",
        "cosmic-filaments", "observable-universe", "cosmic-web"] },
    { id := "astro-kepler-third", name := "Kepler's third law", family := "astro",
      tex := "T^2=\\frac{4\\pi^2a^3}{GM}",
      prose := "An orbit's period is set by its size and the central mass.",
      sources := [.baseline "Kepler 1619; Newton 1687"], levels := ["orbital-system"] },
    { id := "astro-yukawa", name := "Newton with a Yukawa term", family := "astro",
      tex := "\\Phi(r)=-\\frac{GM}{r}\\left(1+\\alpha\\,e^{-r/\\lambda}\\right)",
      prose := "The classic added term of a modified gravity: a mass for part of gravity, negligible at short range \
        when alpha is small or lambda large.",
      sources := [.baseline "Will 2014, Living Reviews in Relativity 17, 4"], levels := ["orbital-system"] },
    { id := "astro-poisson", name := "Poisson's equation", family := "astro",
      tex := "\\nabla^2\\Phi=4\\pi G\\rho",
      prose := "The potential of a mass distribution; its Green's function is Newton's 1/r.",
      sources := [.baseline "Poisson 1813; Binney and Tremaine, Galactic Dynamics, 2.1"],
      levels := ["galactic-disc", "galactic-halo", "galaxy-cluster"] },
    { id := "astro-radial-acceleration", name := "The radial acceleration relation", family := "astro",
      tex := "g_{\\mathrm{obs}}=\\frac{g_{\\mathrm{bar}}}{1-e^{-\\sqrt{g_{\\mathrm{bar}}/g_\\dagger}}}",
      prose := "In rotating galaxies the observed acceleration follows the visible matter's by one relation, with \
        one acceleration scale: an observed regularity, not a law of the programme.",
      sources := [.baseline "McGaugh, Lelli and Schombert 2016, Physical Review Letters 117, 201101"],
      levels := ["galactic-disc", "galactic-halo"] },
    { id := "astro-hydrostatic", name := "Hydrostatic equilibrium", family := "astro",
      tex := "\\frac{dP}{dr}=-\\frac{G\\,m(r)\\,\\rho(r)}{r^2}",
      prose := "A star's pressure holds up its weight at every radius: a balance, not a response.",
      sources := [.baseline "Kippenhahn, Weigert and Weiss, Stellar Structure and Evolution, 2"],
      levels := ["stellar"] },
    { id := "astro-acoustic-cavity", name := "The large frequency separation", family := "astro",
      tex := "\\Delta\\nu=\\left(2\\int_0^R\\frac{dr}{c_s}\\right)^{-1}",
      prose := "A star's p-modes are spaced by the inverse of twice the sound's crossing time: the star rings as a \
        cavity.",
      sources := [.baseline "Tassoul 1980; Aerts, Christensen-Dalsgaard and Kurtz, Asteroseismology, 3"],
      levels := ["stellar"] },
    { id := "astro-ringdown", name := "A black hole's ringdown", family := "astro",
      tex := "h(t)=A\\,e^{-t/\\tau}\\cos(2\\pi f t+\\varphi),\\quad (f,\\tau)=F_{\\mathrm{Kerr}}(M,\\chi)",
      prose := "After a merger the remnant rings at its quasinormal modes, the poles of its perturbation \
        equation's Green's function; frequency and damping time are fixed by its mass and spin.",
      sources := [.baseline "Leaver 1985; Berti, Cardoso and Starinets 2009"], levels := ["compact-object"] },
    { id := "astro-free-oscillation", name := "A planet's free oscillations", family := "astro",
      tex := "u(\\mathbf{x},t)=\\sum_k a_k\\,\\mathbf{s}_k(\\mathbf{x})\\,e^{-\\omega_k t/2Q_k}\\cos\\omega_k t",
      prose := "After a great earthquake the Earth rings in its normal modes, each with its frequency and quality \
        factor.",
      sources := [.baseline "Dahlen and Tromp, Theoretical Global Seismology, 4"], levels := ["planetary"] },
    { id := "astro-sound-horizon", name := "The sound horizon", family := "astro",
      tex := "r_s=\\int_0^{t_*}\\frac{c_s\\,dt}{a(t)}",
      prose := "The distance sound travelled in the early plasma before it froze: the acoustic ring's radius.",
      sources := [.baseline "Eisenstein, Seo and White 2007; Planck 2018 VI"],
      levels := ["cosmic-filaments", "observable-universe"] },
    { id := "astro-linear-growth", name := "Linear growth of structure", family := "astro",
      tex := "\\ddot\\delta+2H\\dot\\delta=4\\pi G\\bar\\rho\\,\\delta",
      prose := "A small overdensity grows under its own gravity against the expansion's drag.",
      sources := [.baseline "Peebles, The Large-Scale Structure of the Universe, 10"],
      levels := ["cosmic-filaments", "observable-universe", "cosmic-web"] },
    { id := "astro-hubble-friction", name := "A field with Hubble friction", family := "astro",
      tex := "\\ddot\\phi+3H\\dot\\phi+m^2\\phi=0",
      prose := "A light scalar field in an expanding universe: frozen while H is large, oscillating once H falls \
        below its mass.",
      sources := [.baseline "Turner 1983; Caldwell and Linder 2005"],
      levels := ["observable-universe", "cosmic-web"] }
  ]

end TTLib.Astro
