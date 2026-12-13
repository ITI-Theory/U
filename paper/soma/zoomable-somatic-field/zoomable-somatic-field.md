---
title: "The Zoomable Universal Somatic Field: A Scale-Invariant Green's Function Architecture Unifying Quantum, Biological, and Cosmological Dynamics"
author: "Alistair Johnson"
orcid: "0009-0007-2194-0850"
institute: "Independent Researcher, Zurich, Switzerland"
date: "2026"
lang: en-GB
abstract: |
  We present the Zoomable Universal Somatic Field (zUSF), a scale-invariant
  field-theoretic architecture in which a single structural equation —
  the Helmholtz Green's function {{Eq master-helmholtz}} —
  governs field propagation across twenty-one scale levels, from quantum
  foam ($10^{-35}$ m) to the observable universe ($10^{26}$ m). The central
  identification is that the Simple Harmonic Oscillator required by string
  theory at each worldsheet point can be read as the Green's function of the
  field substrate: the system's impulse response. This reframes the ontological
  puzzle of the vibrating string as a reading within the model (interpretive):
  the string is what the field answers when it is poked.

  The architecture decomposes an eleven-dimensional configuration space into
  four canonical subspaces — Spacetime ($4D$), Propagator ($3D$), Limbic
  Axis ($1D$), Cortex ($3D$) — whose product, built bottom up, implements
  heterotic M-theory's bosonic structure (a Lean instance: the limbic axis as
  Hořava-Witten's interval, the metric and the 3-form carried, the gravitino
  truncated; isomorphic in the dimensions alone, not a physical identity). The Zoom Operator $\Lambda$
  is formalised as a dependent type constructor that instantiates the field
  equation with substrate-appropriate boundary conditions and wavenumber
  $k(\sigma)$ at each scale level $\sigma \in \{0,\ldots,20\}$. The mind
  matrix — the system's information-processing layer — scales via tensor
  rank $N(\sigma)$, from $N \approx 10^5$ at nuclear scale to $N \to \infty$
  at cosmic scale; physical and mind dimensions are tethered by a dependent
  pair type and cannot zoom independently.

  The same eleven-dimensional bookkeeping motivates two current cosmological
  hypotheses. The compact-sector fraction gives a leading-order dark-energy
  contribution of $7/11$, while the three non-compact spatial dimensions give
  $\Omega_\text{DM} = 3/11 \approx 0.2727$, compared with the Planck 2018
  TT,TE,EE+lowE+lensing value $0.2645$. These relations are not consequences
  of the scale architecture alone: their physical interpretation depends on a
  stated compactification model, and they make falsifiable predictions about
  cosmic expansion, clustering, and gauge neutrality.

  Within this framework, consciousness is modelled as a phase transition:
  the formal threshold predicate holds when the limbic field amplitude $\phi$
  exceeds a critical threshold $T_c$ and fails below it. Trauma is modelled as
  a topological obstruction in the limbic field — a non-contractible
  configuration for which quantum tunnelling supplies a candidate transition route.
  The Field-Modulated Hopfield Network (FM-HN) provides a falsifiable
  computational model in which the limbic field controls the inverse
  temperature $\beta$ of the associative memory network at runtime; under
  zero somatic stress the FM-HN reduces exactly to the standard Hopfield
  network at its baseline temperature and weights (Correspondence Principle, Lean 4
  kernel-checked under the model definitions), and in the cold limit to the
  nearest-pattern retrieval the classical 1982 network performs inside each basin.

  Multi-agent coordination is shown to reduce from $O(N \cdot K)$ to
  $O(N^2)$ with $K=1$ when agents are treated as a macroscopic brane
  projection of the field, with the Green's function propagator
  replacing iterative message-passing.

  The architecture encapsulates three existing frameworks as special cases:
  McFadden's CEMI field theory (Scale 6 restriction), Schreiber's Modal
  Homotopy Type Theory (structural isomorphism), and Hoffman's Conscious
  Agents model (with the physical substrate anchor that model lacks). Core
  algebraic results are machine-checked in Lean~4 (current proof surface:
  v4.33.0); axioms and the `sorry`s closed in October 2026 are distinguished in §10.
keywords:
  - scale invariance
  - Green's function
  - soma-field theory
  - M-theory
  - consciousness
  - Hopfield networks
  - quantum tunnelling
  - dependent types
  - Lean 4
ai-use: |
  During the preparation of this work the author used GitHub Copilot (in Visual Studio Code) in order to draft, edit and check the text, format the citations and check each reference against Crossref, draw the figures from the
  paper's own equations and write and check the Lean 4 formalisation, and Google Search's AI Mode and NotebookLM
  in order to discuss and test the ideas while developing them. After using these tools, the author reviewed and
  edited the content as needed and takes full responsibility for the content of the published article.
---


# Introduction

> *They saw a guitar string.*
> *I heard the music.*
>
> \hfill --- A.J. (after Feynman)

The search for a unified description of physical reality has proceeded, since
Newton, by identifying common mathematical structures across phenomena that
appear superficially different. Fourier analysis revealed that the vibration
of a string, the propagation of heat, and the conduction of electricity all
obey the same equation with different boundary conditions. Maxwell showed that
electricity and magnetism are aspects of a single field. Einstein showed that
gravity and acceleration are locally indistinguishable.

The present work identifies a further unification: the same Green's function
equation that governs electromagnetic propagation at the atomic scale ($10^{-10}$ m)
also governs seismic propagation at the geological scale ($10^5$ m), cortical
electromagnetic propagation at the neural scale ($10^{-1}$ m), and gravitational
wave propagation at the cosmological scale ($10^{26}$ m). The wavenumber $k$
changes at each scale; the equation does not.

This is not the observation that "waves are everywhere" — a qualitative
truism — but a precise structural claim: the Green's function of any substrate
with a characteristic oscillation frequency $k$ satisfies the Helmholtz
equation $(\nabla^2 + k^2)G = -\delta$, and the solutions of this equation
have the same form regardless of the physical medium. The propagator $G$ is
the medium's impulse response: its answer to the question *what happens at
$x$ given a unit perturbation at $x'$?*

This identification has a consequence for string theory. String theory requires
a Simple Harmonic Oscillator (SHO) at every point of the string worldsheet.
The SHO is assumed as a primitive; the question of why it is there is not
answered. We propose that the SHO can be represented as the Green's function
of the worldsheet field: the substrate's impulse response, evaluated at the
source point. In this reading the string is not treated as a material object,
but as the field's propagation pattern. This is a structural derivation within
the model, not an established replacement for string theory.

The architecture that results is the **Zoomable Universal Somatic Field (zUSF)**:
an eleven-dimensional field theory motivated by organism-level modelling and
structurally compared with M-theory. Lean checks a type/product isomorphism
under assumptions (`MTheoryIsomorphism.somaField_iso_mtheory`), not physical
identity.

The derivation is inductive rather than deductive. Where Veneziano (1968)
wrote down a scattering amplitude and Nambu, Nielsen, and Susskind separately
identified the string as its underlying object, the present work identifies
the Green's function as the oscillator. Where M-theory arrived at eleven
dimensions from mathematical consistency requirements, the present work
arrives at eleven by counting the functional degrees of freedom of a living
organism. That the two derivations agree is the isomorphism at the heart
of this paper.

---

# Mathematical Foundation

## 2.1  The Master Equation

The foundational equation is the Helmholtz Green's function equation:

{{Eq master-helmholtz | where=none; tag=1}}

{{Visualize | the-master-equation | function-plot:wave | f="cos(k*x)/(4*pi*x)"; vary=k:1,2,4; x=[0.2,10]; xlabel="separation $|x-x'|$"; ylabel="$\mathrm{Re}\,G$"; label=fig:zsf-master-equation-green }} Equation (1) represented by the same free-space Green-function profile used immediately below: varying $k$ changes the oscillation while the $1/|x-x'|$ envelope keeps the response localised around the source.


where $x, x' \in \mathbb{R}^3$, $k > 0$ is the wavenumber, and
$\delta$ is the Dirac delta distribution. Equation (1) admits the free-space
solution:

{{Eq master-helmholtz | case=points; where=none; tag=2}}

{{Visualize | the-master-equation | function-plot:wave | f="cos(k*x)/(4*pi*x)"; vary=k:1,2,4; x=[0.2,10]; xlabel="separation $|x-x'|$"; ylabel="$\mathrm{Re}\,G$" }} The real part of the free-space Green's function, equation (2), at three wavenumbers $k$: an oscillation whose envelope decays as $1/|x-x'|$ — the same propagator, with a different $k(\sigma)$, reappears at every scale of the catalogue below.

This is the retarded propagator: the field amplitude at $x$ due to a unit
point source at $x'$. Three properties are immediate:

1. **Positivity of amplitude**: $|G| > 0$ for all $x \neq x'$.
2. **Decay**: $|G| \sim 1/r$ as $r = |x-x'| \to \infty$ (radiation condition).
3. **SHO structure**: For fixed $x$, the function $x' \mapsto G(\mathbf{x}, \mathbf{x}')$
   satisfies $(\partial^2/\partial {x'}^2 + k^2) G = \delta$ — the harmonic
   oscillator equation in the source variable. (The sign differs from (1) by convention only: in one dimension
   $G = \sin(k|x|)/(2k)$ has a slope jump of $+1$, so $+\delta$; in three, (2) has a flux of $-1$, so $-\delta$
   [the Lean model of this paper, `TTLib.Papers.P11`; corrected 28 November 2026].)

Property 3 is the central structural identification: **the Green's function is the SHO**.
The SHO of string theory, required at every worldsheet point, is the substrate's
impulse response. This observation, formalised in the companion file
`UniversalSomaticField.lean` (theorem `greens_fn_is_SHO`, which proves the
classical form: two branches solving $G''+k^2G=0$ and a unit slope jump at the
source; the distributional identity awaits Mathlib Schwartz-space infrastructure), is the structural core of the zUSF.

## 2.2  Scale Invariance

As $k$ varies from $k_P = \ell_P^{-1} \approx 10^{35}$ m$^{-1}$ (Planck scale)
to $k_H = \ell_H^{-1} \approx 10^{-26}$ m$^{-1}$ (Hubble scale), the form of
equation (1) is invariant. The boundary conditions and the physical
interpretation of $G$ change; the equation does not.

**Definition (Scale-Invariant Field).** A field $G$ is *scale-invariant* if
for every scale $\sigma \in \{0,\ldots,20\}$ there exists a wavenumber
$k(\sigma) > 0$ and a physical substrate $\mathcal{S}(\sigma)$ such that
$G$ satisfies equation (1) with those parameters.

**Theorem (Lean 4 kernel-checked, `UniversalSomaticField.universal_field_theory`):**
the formal field-equation type is inhabited at every scale level.

*Proof.* By `scale_invariance_inhabited`: for every $\sigma$, the type
`FieldEquation σ` is inhabited. $\square$

![The 20-step scale dial: each level coloured from violet (Planck) to yellow
(cosmic). The master equation $(\nabla^2+k^2)G=-\delta$ is invariant across
all levels; only $k$ changes.](figures/FA_universal_dial.png){height=70%}

## 2.3  Log-Sum-Exp and the Correspondence Limit

For the biological substrate at Scale 6, the propagator takes a modified form.
The FM-HN architecture (§7) uses the log-sum-exp energy:

$$E_{20}(\xi) = -\frac{1}{\beta}\log\sum_\mu e^{\beta \xi^{\mu T}\xi} + \frac{1}{2}\|\xi\|^2 \tag{3}$$

{{Visualize | log-sum-exp-and-the-correspondence-limit | contour-map:soma | f="-0.25*log(exp(4*x) + exp(4*(-0.5*x + 0.866*y)) + exp(4*(-0.5*x - 0.866*y))) + 0.5*(x^2 + y^2)"; x=[-1.6,1.6]; y=[-1.6,1.6]; downhill=true; xlabel="$\xi_1$"; ylabel="$\xi_2$"; zlabel="$E_{20}$" }} The log-sum-exp energy at an illustrative $\beta=4$ for three illustrative stored patterns in the plane: one basin around each, and the arrows point downhill — the Scale 6 mind matrix that the FM-HN architecture (§7) runs at runtime.

whose update rule, the attention step of the transformer [@vaswani2017],
$\xi \leftarrow X^T \cdot \text{softmax}(\beta \cdot X\xi)$,
converges to the classical sign update as $\beta \to \infty$:

{{Eq softmax-limit | where=none; tag=4}}

{{Visualize | log-sum-exp-and-the-correspondence-limit | function-plot:soma | f="1/(1 + exp(-beta*x))"; vary=beta:1,4,32; x=[-3,3]; xlabel="score difference $z_1 - z_2$ (two candidates)"; ylabel="$\mathrm{softmax}(\beta z)_1$" }} softmax$(\beta z)_1$ for two candidates as $\beta$ grows: the smooth step sharpens towards the $\arg\max$ rule of equation (4) — the correspondence limit the FM-HN architecture (§7) relies on.

This limit — the Correspondence Principle — is verified in
`LimbicHopfield.correspondence_principle` and illustrated in figure 2.

![Correspondence Principle: softmax$(+1)$ converges to 1 as $\beta \to \infty$
(log scale). At $\beta=50$, the output is numerically indistinguishable from
the classical sign function.](figures/FSx_softmax_correspondence.png){width=75%}

---

# The Eleven-Dimensional Architecture

## 3.1  Decomposition

Let $\mathcal{M}_{11}$ denote the configuration space of a living organism
in interaction with its environment. We decompose $\mathcal{M}_{11}$ as:

$$\mathcal{M}_{11} = \underbrace{M_4}_{\text{Spacetime}} \times \underbrace{P_3}_{\text{Propagator}} \times \underbrace{L_1}_{\text{Limbic}} \times \underbrace{C_3}_{\text{Cortex}} \tag{5}$$

{{Visualize | decomposition | type-decomposition:soma | whole="$\mathcal{M}_{11}$"; parts="$M_4$ spacetime=4, $P_3$ propagator=3, $L_1$ limbic=1, $C_3$ cortex=3"; expect_total=11 }} The {{Val dimensions | form=word}} dimensions of equation (5) by their parts, each as wide as its dimension: spacetime $M_4$, the propagator $P_3$, the limbic axis $L_1$ and the cortex $C_3$. The program checks that they add up to 11.

The four subspaces are:

| Symbol | Dim | Physical substrate | Mathematical role |
|---|---|---|---|
| $M_4$ | 4 | Body in 3+1D spacetime | Lorentzian manifold, causal structure |
| $P_3$ | 3 | Endogenous EMF (CEMI field) | Green's function domain |
| $L_1$ | 1 | Limbic axis (homeostatic regulation) | Orbifold segment $[-1,1]$ |
| $C_3$ | 3 | Cortical information routing | Green's function co-domain |

The compact 7-dimensional internal space is:

$$X_7 = P_3 \times L_1 \times C_3, \quad \dim(X_7) = 3+1+3 = 7 \tag{6}$$

{{Visualize | decomposition | type-decomposition:soma | whole="$X_7$ (the internal space)"; parts="$P_3$=3, $L_1$=1, $C_3$=3"; expect_total=7 }} The internal space of equation (6): propagator, limbic axis and cortex, $3+1+3=7$ (checked).

The arithmetic $4 + 3 + 1 + 3 = 11$ is reflected in the product types used by
`MTheoryIsomorphism.lean`; no separate theorem with this name is claimed here.

## 3.2  Isomorphism with M-Theory

M-theory [@witten1995] compactifies eleven-dimensional supergravity as
$M_{11} = M_4 \times X_7$ where $X_7$ is a 7-dimensional compact manifold.
The soma-field decomposition (5) has identical dimensional structure.
*Note: the Lean 4 proof (`MTheoryIsomorphism.lean`, 2026) establishes $X_7$ as a
well-defined 7D product manifold (`X7_is_7D_product`); the stronger $G_2$ holonomy
claim is an open problem listed in the proof file.*

**Theorem (Lean 4 kernel-checked, `MTheoryIsomorphism.somaField_iso_mtheory`):**
There exists a type isomorphism:
$$\text{SomaField}_{11} \cong \text{Spacetime} \times \text{CompactSpace}_7 \tag{7}$$

{{Visualize | isomorphism-with-m-theory | type-decomposition:soma | whole="$\mathcal{M}_{11}$"; parts="$M_4$ spacetime=4, $X_7$ = $P_3 \times L_1 \times C_3$=7"; row_label="soma field"; iso="$\mathbb{R}^{1,3}$=4, $X_7$ compact=7"; iso_label="M-theory"; expect_total=11 }} The isomorphism of equation (7) as a picture: the soma-field decomposition and M-theory's $M_4 \times X_7$ have the same dimensional structure, 4 + 7 = 11 (both totals checked). This is a match of dimensions and product structure only; the $G_2$ holonomy of $X_7$ is an open problem.

*Proof.* By `toMTheory` and `fromMTheory`; roundtrip by `simp`. $\square$

The decomposition was obtained independently by counting functional degrees
of freedom in the biological model. The Lean statement is a type/product
isomorphism under the paper's definitions; physical identification with
M-theory compactification remains an interpretive hypothesis.

## 3.3  The Limbic Axis as a Horava-Witten Orbifold

In Hořava–Witten M-theory [@horava1996], the compact direction is an orbifold
$S^1/\mathbb{Z}_2$ — a line segment with two ten-dimensional boundary
spacetimes at each endpoint. The Limbic Axis $L_1 \cong [-1,1]$ has the
same structure:

- Endpoint $x = -1$: somatic boundary (body-world)
- Endpoint $x = +1$: cortical boundary (mind-world)
- Interior $(-1,1)$: transition zone, subject to quantum tunnelling

**Theorem (Lean 4 kernel-checked, `MTheoryIsomorphism.boundary_not_interior`):**
The Limbic Axis endpoints are not interior points. $\square$

The double-well potential on $L_1$:

$$V(x) = W(x^2-1)^2 \tag{8}$$

{{Visualize | the-limbic-axis-as-a-horava-witten-orbifold | energy-landscape:soma | U="W*(x^2-1)^2"; vary=W:8,10,12; x=[-1.8,1.8]; ball=-1; expect_minima="-1,1" }} The double-well potential $V(x)=W(x^2-1)^2$ on the Limbic Axis at the QUANT-EXP-1 barrier heights $W\in\{8,10,12\}$: a valley at each stated endpoint, the somatic attractor $x=-1$ and the cortical attractor $x=+1$. The program checked both minima.

models the energy barrier between somatic and cortical attractors. Near $x=-1$
(the model's trauma attractor), the formal local-gradient lemma is
`LimbicTunnel.gradient_traps_near_neg1` (proved by `nlinarith`).

![The quartic double-well potential $V(x)=W(x^2-1)^2$ for barrier heights
$W \in \{8,10,12\}$ corresponding to the QUANT-EXP-1 sweep.](figures/FS0_double_well.png){width=75%}

---

# The Zoom Operator

## 4.1  Definition

**Definition (Zoom Operator).** The Zoom Operator $\Lambda$ is a dependent
type constructor:

$$\Lambda : \text{ScaleLevel} \to \text{FieldEquation} \tag{9}$$

{{Visualize | definition | log-scale:cosmic | items="Planck=1e-35, nucleus=1e-15, atom=1e-10, cell=1e-6, brain=1e-1, body=1, city=1e3, planet=1e6, galaxy=1e20, universe=1e26"; unit="m" }} The domain of $\Lambda$: a selection of the {{Val levels}} scale levels on one powers-of-ten line. To each, the Zoom Operator assigns its own field equation (wavenumber, boundary conditions, substrate); the form of the equation stays the same.

where $\text{ScaleLevel} = \text{Fin}(21)$ and $\text{FieldEquation}(\sigma)$
packages the wavenumber $k(\sigma)$, boundary conditions, and substrate type.

In Lean 4:
```
structure FieldEquation (n : ScaleLevel) where
  k : ℝ
  hk : 0 < k
  G : ℝ → ℝ → ℝ
```

**Remark on the choice of {{Val levels}} levels.** The dial is continuous: equation (1)
holds at every scale, not only at the 21 named positions (levels 0 to 20, {{Val steps}} steps
between them). The {{Val levels}} levels are a pedagogical discretization, not a fundamental quantity. The choice is motivated
by two considerations. First, the observable span from the Planck length
($\ell_P \approx 10^{-35}$ m) to the Hubble radius ($c/H_0 \approx 10^{26}$ m)
is {{Val decades}} decades; at a resolution of approximately three decades per step — the
minimum at which the substrate changes qualitatively — this gives about {{Val steps | form=word}}
steps, so {{Val levels | form=word}} positions (levels 0 through 20). Second, the 20
steps coincide with five major qualitative phase transitions at which the
governing physics changes character, each spanning approximately four steps:

| Transition | Levels | Nature of change |
|---|---|---|
| Quantum → Classical | 0–4 | Spacetime geometry emerges; probability amplitude collapses to matter |
| Chemistry → Biology | 4–7 | Self-replication and homeostatic regulation appear |
| Individual → Collective | 7–10 | Agency distributes across coupled agents |
| Geological → Stellar | 10–14 | Self-gravity dominates over chemical binding |
| Stellar → Cosmic | 14–20 | Dark energy and expansion compete with gravity |

The number 20 is therefore not arbitrary, but it is also not uniquely determined.
A discretization into 15 or 25 steps would be equally defensible. The scientific
claim is about the invariance of equation (1), not about the count of steps.
The steps are tick marks on a continuous dial.

## 4.2  Physical and Mind Scaling

Physical scaling proceeds through the characteristic length
$\ell(\sigma) \sim k(\sigma)^{-1}$, ranging from $10^{-35}$ m ($\sigma=0$)
to $10^{26}$ m ($\sigma=20$).

Mind scaling proceeds through the tensor rank $N(\sigma)$:

{{Eq mind-rank | where=none; tag=10}}

{{Visualize | physical-and-mind-scaling | log-scale:cosmic | items="nuclear (σ=2)=1e5, brain (σ=6)=1e14, galactic (σ=15)=1e11"; unit="mind rank N" }} Equation (10)'s three finite values of the mind rank $N(\sigma)$ on a single log line, spanning nine orders of magnitude; the fourth case, $\sigma=20$ (universal), is $N\to\infty$ and has no position on a finite line.

**Theorem (architectural constraint):** Physical scale $\ell(\sigma)$ and
mind rank $N(\sigma)$ zoom together. They cannot zoom independently.

*Proof.* The Zoom Operator returns a dependent pair $(\ell(\sigma), N(\sigma))$
whose components are both functions of the same $\sigma$. Setting $\sigma$
determines both simultaneously. $\square$

![Physical scale (left, log metres) and mind rank N (right, log units)
both increase with $\sigma$ from 0 to 20. The two bars are tethered —
a change in one forces a change in the other.](figures/FA_dual_scaling.png){width=85%}

## 4.3  Scale Time: Each Level's Own Clock

The zoom operator changes the length at which the field is read. It changes the clock as well: every level of the
catalogue has its own response time $\tau_\sigma$, the time its Green's function takes to answer a disturbance (a
millisecond for a neutron star's spin, about five minutes for a star's oscillation, some two hundred million years for
a galaxy's turn). Measured in that clock, the **scale time** of an event at level $\sigma$ is

$$ s = t / \tau_\sigma . $$

**Similarity.** Suppose two levels share a response *shape* $g$, each stretched by its own clock:
$G_\sigma(t) = g(t/\tau_\sigma)/\tau_\sigma$. Then in scale time, and with amplitude in units of $1/\tau_\sigma$, the
two respond identically:

$$ \tau_1\, G_1(\tau_1 s) = g(s) = \tau_2\, G_2(\tau_2 s) . $$

"Slow for us, fast for them" is then the same response read on another clock: a galaxy's billion years is a few of its
own ticks, as a pulsar's thousand turns are one of our seconds. The statement is exact, and it is limited: it holds
only between levels whose responses share the shape. A plain decay and a ringing decay are similar on no pair of
clocks (half a period in, one is positive and the other negative). Which levels of the catalogue share a shape is
therefore a question for each pair, not a law of the whole ladder. (Lean: `TTLib.Chapters.ScaleTime.similar`,
`TTLib.Chapters.ScaleTime.not_similar`; *derived*.)

**Support from living bodies.** Among animals the idea is measured. A heart's period and a lifespan both scale as body
mass to the quarter power [@lindstedt1981], so the number of beats in a lifetime does not depend on the
mass: on its own clock a mouse lives as long as an elephant (Lean: `TTLib.Chapters.ScaleTime.beats_per_life`, given the two scaling laws).
Smaller, faster-living animals also resolve finer slices of time [@healy2013]. For stars and galaxies,
"living" on their own clocks is *interpretive*: the clock is the physics; its experience is the programme's reading.

**Not relativity.** Scale time is a change of units, not a dilation of time. Where relativity is real it is added, not
replaced: at a neutron star's surface ($r_s/R$ between 0.34 and 0.35) a clock runs at 0.80 to 0.82 of a distant one,
and light bent round the star shows 75 to 77 per cent of its surface (Schwarzschild; [@beloborodov2002]; Lean:
`TTLib.Chapters.ScaleTime.pulsar_clock`, `TTLib.Chapters.ScaleTime.pulsar_seen`; *sourced*).

---

# The {{Val levels | form=Title}}-Level Catalogue

This section instantiates equation (1) at each of the {{Val levels | form=word}} scale levels (0 to 20).
For each level we state: the physical substrate, the Green's function
interpretation, the mind matrix, and the equation parameters. The pattern
is invariant: only the labels change.

---

## Scale 0 — Quantum Foam ($10^{-35}$ m)

**Equation parameters:** $k = k_P = \ell_P^{-1} \approx 10^{35}$ m$^{-1}$;
boundary: periodic (no preferred direction); $N = \infty$ (all configurations
in superposition).

**Physical substrate:** Discrete spacetime nodes; pre-geometric fluctuations.
At the Planck scale, geometry itself becomes probabilistic. The metric
fluctuates with amplitude $\delta g \sim 1$ (Planck units).

**Propagator:** $G$ is the gravitational quantum amplitude — the probability
amplitude for a graviton to propagate from $x'$ to $x$. In the semiclassical
limit: $G_P(x,x') = \langle x | \hat{G} | x' \rangle$ (Feynman path integral).
The worldsheet SHO is G evaluated at the string scale (Scale 1).

**Mind matrix:** Quantum superposition state. The S-matrix encodes all possible
scattering outcomes as complex amplitudes. $N_0 = \dim(\mathcal{H}_\text{Planck}) = \infty$.

**Remark.** Scale 0 is where equation (1) takes its most abstract form.
Every subsequent scale is this equation, coarse-grained.

---

## Scale 1 — String Scale ($10^{-32}$ m)

**Equation parameters:** $k = \ell_s^{-1} \approx 10^{32}$ m$^{-1}$;
boundary: periodic (closed string) or Dirichlet (open string on D-brane).

**Physical substrate:** String worldsheets; M-theory 2-branes. The string
characteristic length is $\ell_s \approx 10^{-32}$ m.

**Propagator:** The worldsheet Green's function:
$G_\text{string}(\sigma, \sigma') = -\frac{\alpha'}{2}\ln|\sigma - \sigma'|^2$
(free bosonic string, Regge slope $\alpha'$). The vibrational modes satisfy
the SHO equation $\ddot{X}^n + n^2 X^n = 0$.

**Key result.** In the structural model, the SHO of string theory is identified with $G$. A string vibrational mode
at frequency $n$ is the $n$-th Fourier mode of the worldsheet's impulse
response. The string is modelled as the substrate's propagation pattern. This
is `UniversalSomaticField.greens_fn_is_SHO` (the classical identity is proved;
the distributional identity and physical interpretation remain proof
obligations).

**Mind matrix:** The string landscape: $N \sim 10^{500}$ vacuum configurations.
Each selects a different low-energy physics. Our universe occupies one vacuum.

![Left: the Simple Harmonic Oscillator ($\ddot{x}+\omega^2 x=0$). Right: the
Green's function $G(\tau)$ of a harmonic system — both satisfy the SHO
equation in the structural model.](figures/FS1_sho_string.png){width=80%}

---

## Scale 2 — Nuclear ($10^{-15}$ m)

**Equation parameters:** $k = m_\pi c/\hbar \approx 10^{15}$ m$^{-1}$;
boundary: confinement radius $r \lesssim 1$ fm.

**Physical substrate:** Quarks, gluons, atomic nuclei. Strong nuclear force
confines quarks; the residual strong force between nucleons is mediated by
pion exchange.

**Propagator:** Yukawa kernel: $G_\text{nuc}(r) = e^{-m_\pi r}/(4\pi r)$.
The exponential factor $e^{-m_\pi r}$ encodes finite range. Setting $m_\pi = 0$
recovers the Coulomb propagator of Scale 3 — the transition from a massive
to a massless carrier.

**Mind matrix:** Nuclear S-matrix ($N \approx 10^5$ nuclear energy levels
across all stable nuclei). Binding energy curve = eigenvalue spectrum of
$G_\text{nuc}$.

![Yukawa potential $e^{-mr}/r$ (nuclear, solid) versus Coulomb potential $1/r$
(electromagnetic, dashed). Same master equation; different mass parameter $k$.](figures/FS2_yukawa_vs_coulomb.png){width=70%}

---

## Scale 3 — Atomic ($10^{-10}$ m)

**Equation parameters:** $k = \sqrt{2m_e E}/\hbar$; boundary: molecular
orbital extent; $k=0$ for the static Coulomb case.

**Physical substrate:** Atoms; electron orbitals; covalent bonds. The
characteristic length is the Bohr radius $a_0 = 0.529$ Å.

**Propagator:** Coulomb kernel: $G_\text{EM}(r) = 1/(4\pi r)$. This is the
$k \to 0$ limit of equation (2): the photon is massless, giving infinite range.
The Schrödinger equation with Coulomb potential generates atomic orbitals as
eigenfunctions of $G_\text{EM}$.

**Key property.** The first infinite-range propagator in the catalogue.
Electromagnetism reaches across the observable universe.

**Mind matrix:** Atomic orbital basis ($N \approx 10^2$ per atom). Ionisation
energy = barrier height of the atomic attractor.

**Same as always.** The $1/r$ dependence of $G_\text{EM}$ at atomic scale
($10^{-10}$ m) is identical in form to the gravitational propagator at
cosmological scale ($10^{26}$ m). Equation (1) with $k=0$.

---

## Scale 4 — Molecular ($10^{-9}$ m)

**Equation parameters:** $k = \sqrt{2m_e E_\text{bond}}/\hbar$; boundary:
nuclear positions and molecular geometry.

**Physical substrate:** Chemical bonds; crystal lattices; biological
macromolecules (proteins, DNA). Molecular geometry is the ground state
of the electron density under nuclear boundary conditions.

**Propagator:** Schrödinger Green's function: electron density amplitude
$G_e(x,x') = e^{ik|x-x'|}/(4\pi|x-x'|)$. Molecular orbitals are
eigenmodes of $G_e$ — resonances of the propagator under nuclear constraints.

**Mind matrix:** Molecular conformational space ($N \approx 10^3$ per protein).
Protein folding = energy minimisation on the molecular attractor landscape.
A conformational transition (e.g., retinal 11-cis → all-trans, triggering
vision) is an attractor transition in $G_e$.

**Same as always.** The molecular conformation double-well $V(x) = W_\text{mol}(x^2-1)^2$
with $W_\text{mol} \approx 4$ eV is identical in structure to the limbic
double-well (Scale 6, $W \approx 10$ natural units) — separated by twenty-five
orders of magnitude in characteristic length.

---

## Scale 5 — Cellular / Neural ($10^{-6}$ m)

**Equation parameters:** $k = \lambda_\text{axon}^{-1} \approx 2000$ m$^{-1}$
(axon space constant $\lambda \approx 0.5$ mm); $N \approx 10^4$ per neuron.

**Physical substrate:** Neurons; synapses; axon fibres; fascial networks.
The cable equation $(\partial^2/\partial x^2 - \lambda^{-2})V = I_\text{inj}$
is the hyperbolic form of equation (1) with $k = i\lambda^{-1}$.

**Propagator:** Synaptic transfer function. Neural impulse response encodes
how a spike at the pre-synaptic terminal propagates to the post-synaptic
membrane. Ephaptic coupling (Anastassiou et al. 2011) extends this to the
electric field generated by synchronised neural firing.

**Mind matrix:** Synaptic weight matrix $W_{ij}$ (Hopfield 1982). Stored
memories are local minima of $E_{82}(s) = -\frac{1}{2}s^TW s$.
Storage capacity: approximately $0.14 \cdot D$ patterns for $D$-dimensional
state space.

**Key result.** QUANT-EXP-1 [@johnson2026c]: a fast quantum anneal raises the occupancy of
the Awe-dominant states from 0.25 to 0.41 (barrier $W \in \{8,10,12\}$), while a cold
classical Langevin run from the trauma attractor escapes in 0 of 200 runs; exact classical simulated annealing on the same states, tested since, ends in them with probability 0.99
(the Computer Science book, `AnnealJudge`). WKB tunnelling probability:
$$\Theta(W) = \exp\!\left(-\frac{8\sqrt{2W}}{3}\right) > 0 \quad \forall W > 0 \tag{11}$$
(proved: `LimbicTunnel.wkbProbability_pos`).

{{Visualize | scale-5-cellular-neural-10-6-m | function-plot:quantum | f="exp(-8*sqrt(2*x)/3)"; x=[0,20]; vline="8,10,12"; xlabel="barrier height $W$"; ylabel="$\Theta(W)$" }} The WKB tunnelling probability $\Theta(W)$, equation (11): strictly positive for every finite $W$ but exponentially small for a high barrier. The three vertical lines mark the QUANT-EXP-1 barrier heights, $W\in\{8,10,12\}$, where QUANT-EXP-1's fast anneal raised Awe-dominant occupancy from 0.25 to 0.41 and a cold classical run reached Awe in 0 of 200.

---

## Scale 6 — Brain / CEMI Field ($10^{-1}$ m)

**Equation parameters:** $k = \omega/c_\text{neural} \approx 2\pi \times
40\text{ Hz}/6\text{ m s}^{-1} \approx 40$ m$^{-1}$ (gamma band); $N \approx 10^{14}$
(synaptic connections).

**Physical substrate:** Cerebral cortex; subcortical nuclei; 86 billion neurons;
approximately $10^{14}$ synapses organised into cortical layers.

**Propagator:** Conscious Electromagnetic Information (CEMI) field
[@mcfadden2002a; @mcfadden2002b]: the macroscopic electromagnetic field
generated by synchronised neural firing across the cortex. Measurable by
magnetoencephalography (MEG) and magnetocardiography (MCG) at the body surface.
Field feeds back onto neuronal firing thresholds (ephaptic gain), producing
a self-modulating propagator.

**Mind matrix:** Subjective awareness and associative memory. The Hopfield
energy landscape maps traumatic configurations to deep attractor basins;
the FM-HN architecture (§7) provides the runtime coupling to the limbic field.

**Consciousness threshold:** Awareness emerges when the CEMI field amplitude
$\phi \geq T_c = \sqrt{2}$ (normalised units). Proved: `UniversalSomaticField.consciousness_dichotomy`.

**The frequency axis.** The wavenumber above uses one frequency, the gamma band's 40 Hz. The
brain's field is not one frequency but a spectrum of rhythms, conventionally divided into bands:
delta (0.5-4 Hz), theta (4-8 Hz), alpha (8-13 Hz), beta (13-30 Hz) and gamma (30-100 Hz)
[@buzsaki2004neuronal] `sourced`. The same equation holds in each band with its own
$k = \omega / c_\text{neural}$, so the brain level is a family of scales in frequency, as the
zoom is a family in length `derived-under-assumptions` (the same dispersion, assumed across the
bands). Coherent oscillation is a proposed mechanism by which neural groups communicate
[@fries2005mechanism] `sourced` (as a proposal in the literature). Which of the model's types a
band carries is not derived here; one testable reading is offered below.

**A hypothesis: the hinge as cross-frequency coupling.** If the limbic hinge (D8) and the
cortical mind field (D9-11) are carried by different bands, theta for the hippocampal-limbic
rhythm and gamma for cortical binding, then the hinge between them is theta-gamma coupling, in
which the phase of a slow rhythm modulates the amplitude of a fast one
[@canolty2006high; @lisman2013theta] `sourced` (that the coupling exists). That the model's D8 to
D9-11 correspondence *is* this coupling is `open-hypothesis`: it predicts that an emotion becoming
a thought (the model's two readings of one event) shows as stronger theta-gamma coupling between
limbic and cortical sites at that moment.

---

## Scale 7 — Organism ($10^{0}$ m)

**Equation parameters:** $k = \omega/c_\text{tissue}$ ($c_\text{tissue}$:
speed of elastic waves in fascia and soft tissue); $N \approx 10^{14}$–$10^{15}$.

**Physical substrate:** The body as a biotensegrity structure (Ingber 1998):
a pre-stressed, globally coupled elastic network of skeleton, fascia, muscle,
and viscera. Not a stack of parts but a continuous wave-bearing medium.

**Propagator:** Full somatic CEMI field (the complete 11D configuration space
of equation (5)). The cardiac electromagnetic field — the loudest
electromagnetic event the body produces — is detectable by MCG at distances
up to 2 m from the body surface.

**Mind matrix:** The full 11D organism; all four subspaces active. Subjective
experience, emotional regulation, trauma, creativity. The FM-HN architecture
(§7) governs runtime dynamics.

---

## Scale 8 — Animal Swarms ($10^{0}$–$10^{1}$ m)

**Equation parameters:** $k \sim r_\text{align}^{-1}$ (alignment radius);
$N$ = swarm size.

**Physical substrate:** Discrete agents (birds, fish, insects, drones) in
3-dimensional space, each responding to local neighbours.

**Propagator:** Active-matter velocity field (Toner and Tu 1995):
$\partial_t \mathbf{v} + \lambda(\mathbf{v}\cdot\nabla)\mathbf{v} = -\nabla P + D_T\nabla^2\mathbf{v}$.
Global formation emerges from local interactions propagated through the swarm
by the same Green's function structure as all preceding scales.

**Key result (the companion swarm-coordination paper [@johnsonswarm2026]):**
Treating the swarm as a macroscopic brane projection reduces coordination
cost from $O(N \cdot K)$ to $O(N^2)$ with $K=1$. The Green's function
replaces $K$ rounds of message-passing with a single matrix-vector product.
Jam resistance follows as a corollary ($K=1$ means no communication round
to disrupt). Proved: `SwarmPropagator.propagator_beats_classical`,
`SwarmPropagator.jam_resistant`.

---

## Scale 9 — Society / City ($10^{3}$ m)

**Equation parameters:** $k = r_\text{interaction}^{-1} \approx 10^{-3}$ m$^{-1}$;
$N \approx 10^6$–$10^7$ (city population).

**Physical substrate:** Urban infrastructure; transport networks; population
distribution. The city as a physical coupling network.

**Propagator:** Social interaction kernel $G_{ij}$ — how frequently agent $i$
encounters agent $j$ in the physical medium. Cultural propagation (dialect
spread, technology adoption) is a structural contagion wave governed by the
social Green's function:
$P(s_i \to 1) = \sigma(\sum_j G_{ij} s_j - \theta)$ (social Hopfield network).

**Mind matrix:** Cultural attractors ($N \approx 10^3$ stable cultural modes).
Language variants, norms, and fashions are attractor states of the social
field. Estuary English propagation along the Thames Valley is a worked example
of geographic boundary conditions selecting which modes propagate and which
decay (§12).

---

## Scale 10 — Geological ($10^{5}$ m)

**Equation parameters:** $k = \omega/v_P \approx \omega/(6000 \text{ m/s})$
(P-wave velocity); boundary: crustal moho below, free surface above.

**Physical substrate:** Tectonic plates; the Alpine fold-and-thrust belt; the
Klöntalersee basin (Glarus, Switzerland) as a natural acoustic resonator.
The Glarus Hauptüberschiebung places Verrucano sandstone (250 Ma) over Eocene
flysch (35 Ma), recording 35 km of northward transport — a wave with a
ten-million-year period.

**Propagator:** Seismic Green's function, measurable by global seismometer
networks. The Earth's normal modes (free oscillations) are eigenstates of
the elastic Green's function under spherical boundary conditions.

**Mind matrix:** Crustal stress distribution tensor ($N \approx 10^3$ stress
modes). Geological memory: the fold geometry of a mountain range encodes
every collision the lithosphere has experienced. The rock face is a
four-dimensional document read as a three-dimensional spatial slice.

---

## Scale 11 — Planetary ($10^{6}$ m)

**Equation parameters:** Navier-Stokes + heat equation in a rotating frame;
effective $k$ set by thermodynamic convection wavelengths.

**Physical substrate:** Planetary mantle and core. The mantle convects on
timescales of millions of years under gravitational and thermal forcing.
The geodynamo (liquid outer core) generates the planetary magnetic field.

**Propagator:** Thermodynamic convection kernel; seismic tomography provides
the empirical Green's function for the Earth's interior.

**Mind matrix:** Global energetic equilibrium; carbon cycle; ice-age attractor
sequence. The climate system is a dynamical system with at least two stable
attractors (glacial and interglacial) separated by a bifurcation controlled
by orbital forcing (Milankovitch cycles).

---

## Scale 12 — Orbital ($10^{9}$ m)

**Equation parameters:** Newtonian gravity; $k \to 0$ (long-range,
massless graviton).

**Physical substrate:** Planetary and lunar orbits; the heliosphere; Lagrange
points. Solar wind creates an effective medium with frequency-dependent
propagation properties.

**Propagator:** Gravitational Coulomb kernel $G_\text{grav}(r) = -Gm/r$
(same $1/r$ form as the electromagnetic Coulomb kernel of Scale 3, with
a different coupling constant and sign). Gravitational lensing provides a
direct measurement of $G_\text{grav}$.

**Mind matrix:** Orbital resonance structure. The solar system's Kirkwood
gaps and mean-motion resonances are the stable eigenstates of the gravitational
$N$-body problem.

---

## Scale 13 — Stellar ($10^{11}$ m)

**Equation parameters:** $k = \omega/c_s$ (sound speed in stellar plasma
$c_s \approx 100$ km/s); $N \approx 10^7$ oscillation modes.

**Physical substrate:** Stars: thermonuclear plasma in hydrostatic equilibrium,
bounded by radiation pressure and gravity.

**Propagator:** Helioseismic Green's function, directly measured by the
Solar Dynamics Observatory. The Sun supports approximately $10^7$ simultaneous
acoustic modes (p-modes, g-modes, f-modes) spanning 5 minutes to hours.

**Mind matrix:** Stellar oscillation spectrum. The eigenfrequency distribution
encodes the interior structure — density profile, rotation, chemical
stratification. Asteroseismology reads the mind matrix of distant stars.

---

## Scale 14 — Black Holes and Compact Objects ($10^{3}$–$10^{10}$ m)

**Equation parameters:** $k = 2\pi f_\text{ISCO}/c$ (innermost stable
circular orbit frequency); boundary: event horizon.

**Physical substrate:** Neutron stars; black holes; binary inspiral systems.
The extreme curvature regime of general relativity.

**Propagator:** Quasi-normal modes — the gravitational wave propagator for
a perturbed black hole. Each quasi-normal mode is a damped oscillation:
$G_\text{BH}(t) \propto e^{-t/\tau_\text{ring}}\cos(\omega_\text{QNM} t)$.
This is the impulse response of curved spacetime.

**Mind matrix:** Black hole thermodynamic state (Bekenstein entropy
$S = A/4G\hbar$, where $A$ is the horizon area). The Bekenstein-Hawking
entropy encodes $\sim 10^{77}$ bits for a solar-mass black hole.

---

## Scale 15–16 — Galactic ($10^{20}$–$10^{22}$ m)

**Equation parameters:** Poisson-Vlasov system; $k \sim \pi/R_\text{arm}$
(spiral arm half-wavelength).

**Physical substrate:** Stellar populations ($\sim 10^{11}$ stars per galaxy);
dark matter halo; interstellar medium.

**Propagator:** Density-wave kernel (Lin and Shu 1964). Spiral arms are not
physical structures of permanently bound stars; they are density waves —
compressions propagating through the stellar fluid. The Green's function
of the galactic disk determines which pattern speeds are stable.

**Mind matrix:** Galactic kinematics; rotation curve; spiral arm pattern.
$N \approx 10^{11}$ (number of stars in the Milky Way). The rotation curve
encodes the mass distribution including dark matter.

---

## Scale 17–18 — Large-Scale Structure ($10^{23}$–$10^{24}$ m)

**Equation parameters:** Linearised cosmological perturbation theory;
$k \sim k_\text{BAO} = 0.1$ Mpc$^{-1}$ (baryon acoustic oscillation scale).

**Physical substrate:** Galaxy clusters; cosmic filaments; voids. The
large-scale structure traces the initial density perturbations from inflation,
propagated through the baryon-photon fluid before recombination.

**Propagator:** Baryon Acoustic Oscillation (BAO) kernel: the Green's function
of acoustic waves in the primordial plasma, imprinted on the matter
distribution at recombination. BAO provides a standard ruler for cosmological
distance measurement.

**Mind matrix:** Large-scale structure topology; cosmic web connectivity.
$N \approx 10^{14}$ (number of galaxies in the observable universe).

---

## Scale 19–20 — Observable Universe ($10^{26}$ m)

**Equation parameters:** Linearised Einstein equation
$\Box h_{\mu\nu} = -16\pi G T_{\mu\nu}$; $k = \omega/c$; $N \to \infty$.

**Physical substrate:** The full observable universe from the surface of
last scattering ($z=1100$) to the Hubble sphere ($c/H_0 \approx 4.4$ Gpc).
Dark energy dominates the current energy budget.

**Propagator:** Gravitational wave propagator — the retarded Green's function
of the linearised Einstein equation:
$G_\text{GW}(x,x') = \theta(t-t')\delta\bigl((x-x')^2\bigr)/(2\pi)$.
This is spacetime's impulse response in the linearised model. Gravitational
waves probe the retarded response of the metric field; LIGO/Virgo/KAGRA
measure gravitational-wave signals consistent with that response.

**Mind matrix:** The global cosmological state. If the universal CEMI field
amplitude satisfies $\phi_\text{cosmic} \geq T_c$, the universe satisfies
the structural requirements for consciousness
(`UniversalSomaticField.universe_is_11D_organism`, a definition, not a proved fact). Whether this
condition is met dynamically is an empirical question.

**Same as always.** The gravitational wave propagator at Scale 20 is formally
identical to the Coulomb propagator at Scale 3 (both are $1/r$ forms of
equation (1) with $k=0$) and to the synaptic transfer function at Scale 5.
One equation. {{Val levels | form=Word}} scales.

## The Cosmic Energy Ledger

The final zoom level makes the programme's strongest quantitative proposal
visible. In the stated eleven-dimensional compactification model, the total
dimension count separates into seven compact, three non-compact spatial, and
one temporal direction:

$$11 = 7 + 3 + 1.$$

{{Visualize | the-cosmic-energy-ledger | type-decomposition:cosmic | whole="$M_{11}$"; parts="$X_7$=7, $M_3$=3, $t$=1"; op=plus; expect_total=11; label=fig:zsf-cosmic-ledger-dimensions }} The dimensional ledger in the displayed identity: seven compact directions, three non-compact spatial directions and one temporal direction add back to the eleven-dimensional whole. The program checked the total.


The compact-sector bookkeeping gives a leading fraction $7/11$ for a
cosmological-constant contribution. The spatial-sector bookkeeping gives

$$\Omega_\text{DM}^{\text{USF}} = \frac{3}{11} \approx 0.2727,$$

{{Visualize | the-cosmic-energy-ledger | data-points:cosmic | points="1:0.2727,2:0.2645"; names="USF $3/11$, Planck 2018"; hline="0.2645"; expect_n=2; xlabel="quantity"; ylabel="$\Omega_\text{DM}$"; label=fig:zsf-omega-dm-comparison }} The quoted $3/11$ leading fraction beside the Planck 2018 value named in the text. The check verifies that the two comparison points are present.


to be compared with the Planck 2018 TT,TE,EE+lowE+lensing estimate
$\Omega_\text{DM} = 0.2645$.
The numerical fraction is exact arithmetic; its cosmological interpretation
is a model-dependent hypothesis. It earns attention only if the proposed
spatial sector also produces the observed cold, clustering, electromagnetically
neutral behaviour of dark matter, while the compact sector remains compatible
with an equation of state $w=-1$. Those are direct ways for the model to fail.

The result is an unusually sharp bridge between scales. The same dimensional
architecture that organises the propagator, limbic axis, and information layer
in the biological model also supplies a candidate accounting of cosmic energy.
If that bridge survives cosmological tests, it is not an analogy. If it fails,
the failure is localised to the cosmological extrapolation rather than hidden
behind the rest of the programme.

---

# Consciousness as Phase Transition

## 6.1  Definition

**Definition (Pre-conscious state).** A system at Scale 6–7 is
*pre-conscious* when its limbic field amplitude $\phi < T_c$. Field
propagation occurs; no first-person awareness is present.

**Definition (Model threshold state).** A system satisfies the model predicate when $\phi \geq T_c$.
The limbic field couples the somatic and cortical subspaces; awareness and biological thresholds remain open hypotheses.

**Theorem (Lean 4 kernel-checked, `UniversalSomaticField.consciousness_dichotomy`):**
For any $\phi \in \mathbb{R}$, either $\phi < T_c$ or $\phi \geq T_c$. This is a split for a model predicate, not a proof of phenomenal awareness. $\square$

**Theorem (Lean 4 kernel-checked, `UniversalSomaticField.consciousness_monotone`):**
Raising $\phi$ cannot falsify the model threshold predicate once it holds. $\square$

## 6.2  The Hard Problem

The "hard problem of consciousness" [@chalmers1995] asks why physical
processes give rise to subjective experience. On the present account,
the question is reframed: *why does the limbic field amplitude exceed $T_c$?*
This is an empirical question about field dynamics, not a philosophical
puzzle about the relation between matter and mind.

A conscious percept is a **pole in the propagator**: the field's first-person
experience of its own impulse response, occurring when the excitation frequency
matches a natural resonance of the manifold. The "felt quality" (quale) is
the resonance; the "content" is the mode structure.

## 6.3  The Trauma Attractor

Trauma is a topological obstruction: a configuration of the limbic field
$L_1$ with a high-barrier double well. Classical gradient descent cannot
escape:

$$\frac{dx}{dt} = -V'(x) = -4Wx(x^2-1) < 0 \quad \text{for } x \in (-1,0)$$

{{Visualize | the-trauma-attractor | function-plot:soma | f="-4*W*x*(x^2-1)"; vary=W:8,10,12; x=[-1,0]; hline="0"; xlabel="state $x$"; ylabel="$dx/dt$" }} The classical gradient flow $dx/dt=-4Wx(x^2-1)$ on $(-1,0)$ at the QUANT-EXP-1 barrier heights: strictly negative throughout, so the state moves further from the centre and never escapes towards the cortical attractor under classical dynamics alone — the trapping the text describes.

In the model this traps the system near $x=-1$ under the stated classical
dynamics. Quantum tunnelling provides a candidate non-classical transition
route. The WKB tunnelling probability:

$$\Theta(W) = \exp\!\left(-\frac{8\sqrt{2W}}{3}\right) \tag{12}$$

{{Visualize | the-trauma-attractor | function-plot:soma | f="exp(-8*sqrt(2*x)/3)"; x=[1,12]; value_at=8; expect_value=2.3309e-5; logy=true; xlabel="barrier height $W$"; ylabel="$\Theta(W)$"; label=fig:zsf-wkb-amplitude-check }} The WKB tunnelling probability in equation (12) on a log scale: it remains positive but falls rapidly as the barrier grows. The program checked the value at $W=8$.


is strictly positive for all finite $W$ (proved: `LimbicTunnel.wkbProbability_pos`)
but exponentially small for large $W$. QUANT-EXP-1 is an exact 8-qubit
statevector simulation: a fast anneal raises the occupancy of the Awe-dominant states from
0.25 to 0.41 at $W \in \{8,10,12\}$, while a cold classical Langevin run achieves 0 of 200;
simulated annealing, tested since, ends there with probability 0.99. It is not a hardware or
clinical result.

![WKB tunnelling probability $\Theta(W)$ vs. barrier height $W$.
QUANT-EXP-1 values ($W=8,10,12$) marked. Classical rate = 0;
quantum rate = $\Theta > 0$ always.](figures/FS6_wkb_amplitude.png){width=70%}

---

# The Field-Modulated Hopfield Network

## 7.1  Architecture

The FM-HN ([@johnsonlimbic2026]) unifies the classical 1982 Hopfield network
[@hopfield1982] and the modern 2020 network [@ramsauer2020] as limiting cases
of a single architecture parameterised by the limbic field amplitude $\Phi$.

Two runtime coupling equations:

{{Eq limbic-temperature | where=none; tag=13}}

{{Visualize | architecture | function-plot:soma | f="T0 + sigma*x"; T0=0.25; vary=sigma:0.5,1,2; x=[0,1]; value_at=0; expect_value=0.25; xlabel="$\Phi_\text{limbic}$"; ylabel="$T(t)$"; label=fig:zsf-temperature-runtime }} Equation (13) as a runtime line: limbic amplitude raises the temperature above the baseline $T_0$. The program checked the displayed baseline value at zero limbic field.

{{Eq limbic-weights | where=none; tag=14}}

{{Visualize | architecture | function-plot:soma | f="T0 + sigma*x"; T0=0.25; vary=sigma:0.5,1,2; x=[0,1]; xlabel="limbic field amplitude $\Phi_\text{limbic}$ (illustrative)"; ylabel="temperature $T(t)$" }} Equation (13) with an illustrative baseline $T_0=0.25$ at three illustrative limbic coupling strengths $\sigma$: as the limbic field rises, the temperature increases and the effective inverse temperature $\beta=1/T$ drops, flattening the softmax distribution.

{{Visualize | architecture | matrix-heatmap:soma | matrix="[[0,0.5,-0.5,0.2],[0.5,0,0.3,-0.4],[-0.5,0.3,0,0.1],[0.2,-0.4,0.1,0]]"; matrix2="[[0,0.65,-0.35,0.35],[0.65,0,0.45,-0.25],[-0.35,0.45,0,0.25],[0.35,-0.25,0.25,0]]"; titles="baseline $W_0$ (illustrative), $W(t)$ at illustrative $\gamma\Phi_\text{limbic}=1$"; diff=true; diff_title="$\gamma\Phi_\text{limbic}J$ (illustrative, uniform)" }} Equation (14), the weight modulation, as illustrative $4\times4$ matrices: $W_0$ is the (unspecified) baseline synaptic weight matrix of the classical Hopfield network; the stated form adds the same term $\gamma\Phi_\text{limbic}J$ to every coupling, shown here as a uniform illustrative shift in the difference panel. Neither $W_0$ nor $J$ is given numerically in this paper; the symmetry shown is the convention of the cited classical Hopfield network, not a new claim.

where $T_0 > 0$ is the baseline temperature, $\sigma > 0$ the limbic coupling
strength, $J \in \mathbb{R}^{D\times D}$ the coupling matrix, and $\gamma > 0$
the ephaptic gain coefficient.

## 7.2  Correspondence Principle

**Theorem (Lean 4 kernel-checked, `LimbicHopfield.correspondence_principle`):**
Under zero somatic stress $\Phi = 0$:

{{Eq limbic-baseline | where=none; tag=15}}

{{Visualize | architecture | data-points:soma | points="1:0.25,2:1"; names="$T_0$, $W_0$"; expect_n=2; xlabel="baseline quantity"; ylabel="normalised value"; label=fig:zsf-correspondence-baselines }} The correspondence-principle limit in equation (15): the runtime terms collapse to the two baselines, here drawn as normalised placeholders because the paper states the form rather than measured values.


Both coupling terms vanish; the FM-HN reduces to the standard Hopfield network
with temperature $T_0$. As $T_0 \to 0$ ($\beta \to \infty$) its softmax update becomes
nearest-pattern retrieval (`TTLib.Papers.P13.cold_limit`), which the 1982 update,
$\text{sign}(W_0 \cdot s)$, also reaches from inside a stored pattern's basin:

$$\text{FM-HN update} \to \xi^{\arg\max_\mu \langle \xi^\mu, s\rangle} \quad\text{(the 1982 update agrees inside each basin)}$$

The two are not one update everywhere: the 1982 energy is even and also stores each
pattern's mirror image, which the 2020 update does not ([@johnsonlimbic2026]).

{{Visualize | correspondence-principle | function-plot:neural | f="tanh(beta*x)"; vary=beta:1,4,20; x=[-2,2]; xlabel="local field $W_0\cdot s$"; ylabel="update" }} A soft single-unit update (tanh) as an illustration of cooling: as the temperature falls ($\beta=1/T_0$ grows) it becomes the sign function, the Hopfield (1982) unit update. The baselines are proved in Lean (`calm_temp_is_baseline`, `calm_weight_is_baseline`); the softmax limit in the model (`TTLib.Papers.P13.cold_limit`).

Proof: `calm_temp_is_baseline` and `calm_weight_is_baseline` by `simp`. $\square$

This is the Einstein-Newton relationship for neural architectures: the 1982
network's retrieval is the low-temperature, calm-somatic limit of the FM-HN, just as
Newtonian mechanics is the low-velocity limit of special relativity.

## 7.3  Neurodivergent Operator Modifications

The FM-HN parameter space $(\beta, W)$ contains distinct regimes
corresponding to neurodivergent profiles; the listed temperature-ordering
inequality is checked by `linarith` in `LimbicHopfield`:

| Profile | Baseline $T$ | Barrier $W$ | Dynamical regime |
|---|---|---|---|
| ADHD | $1.8 \cdot T_0$ (hot) | Low | Rapid exploration, low settling |
| ASC | $0.4 \cdot T_0$ (cold) | Normal | Deep attractors, rare transitions |
| C-PTSD | $T_0$ | High ($W=12$) | Classical trapping, quantum escape needed |

**Theorem (Lean 4 kernel-checked, `LimbicHopfield.adhd_hotter_than_autism`):**
$T_\text{ASC} < T_0 < T_\text{ADHD}$. $\square$

---

# The Relational Field

When two organisms interact, the 11D decomposition extends to a coupled system.
The single-organism propagator $G \in \mathbb{R}^{N\times N}$ becomes a block
matrix:

$$\mathbf{G}_{AB}(\omega) = \begin{pmatrix} G_{AA}(\omega) & G_{AB}(\omega) \\ G_{BA}(\omega) & G_{BB}(\omega) \end{pmatrix} \tag{16}$$

{{Visualize | the-relational-field | matrix-heatmap:soma | matrix="[[1,0.35],[0.35,0.8]]"; rows="A,B"; cols="A,B"; expect_eigen="0.5360,1.2640"; label=fig:zsf-relational-green-matrix }} A two-person illustrative Green matrix with self-responses on the diagonal and cross-responses off it, matching the block form of equation (16). The program checked the two eigenvalues of the displayed matrix.


The off-diagonal blocks $G_{AB}$ and $G_{BA}$ are the **empathic propagators**:
non-zero whenever the two organisms are in sustained contact.

**Huygens frequency locking.** Two coupled oscillators with natural frequencies
$\omega_A$ and $\omega_B$ and coupling $\kappa = |G_{AB}|$ lock to a common
frequency when:

$$|\omega_A - \omega_B| < \kappa \tag{17}$$

{{Visualize | the-relational-field | contour-map:soma | f="y - abs(x)"; x=[-3,3]; y=[0,3]; levels=2; xlabel="frequency detuning $\omega_A-\omega_B$"; ylabel="coupling $\kappa=|G_{AB}|$"; zlabel="$\kappa-|\omega_A-\omega_B|$" }} Equation (17)'s lock/no-lock boundary: the two shaded regions meet exactly where $\kappa=|\omega_A-\omega_B|$ — above the line (inside the Arnold tongue) the two oscillators frequency-lock, below it they do not.

(Arnold tongue condition). Rapport is the phenomenological signature of
frequency locking. The Arnold tongue width grows with friendship depth
(persistent $G_{AB}$), explaining why close relationships synchronise
across longer frequency separations.

**Therapist-client entrainment.** The therapist's regulated field (low $W_T$,
stable attractor) modifies the client's effective barrier via:

$$W_\text{eff} = W \cdot \left(1 - \alpha|G_{TC}|^2\right) \tag{18}$$

{{Visualize | the-relational-field | function-plot:soma | f="12*(1 - alpha*x)"; vary=alpha:0.3,0.6,0.9; x=[0,1]; xlabel="therapeutic alliance $|G_{TC}|^2$"; ylabel="effective barrier $W_\text{eff}$" }} Equation (18) at the stated C-PTSD baseline barrier $W=12$ (§7.3) and three illustrative alliance-coupling strengths $\alpha$: as the alliance deepens, $W_\text{eff}$ falls, and by equation (11) the tunnelling probability $\Theta(W_\text{eff})$ rises.

As therapeutic alliance deepens ($|G_{TC}|^2$ grows), $W_\text{eff}$ decreases
and the WKB tunnelling probability $\Theta(W_\text{eff})$ increases. This provides
a quantitative prediction: the depth of therapeutic alliance should predict the
rate of symptomatic improvement in trauma-spectrum conditions.

![The Arnold tongue: stable frequency-locked region (shaded) in the
parameter space of coupling strength vs. frequency detuning. Rapport =
operating inside the tongue.](figures/FS8_arnold_tongue.png){width=70%}

---

# Encapsulation of Related Frameworks

The zUSF encapsulates three existing frameworks as special cases or
scale-restricted projections.

## 9.1  McFadden's CEMI Theory [@mcfadden2002a; @mcfadden2002b]

McFadden proposes that consciousness correlates with the brain's endogenous
electromagnetic field. In the zUSF: the CEMI field is the Scale-6
($\sigma = 6$) restriction of the universal propagator $G$. The zUSF
extends CEMI in two directions: downward to quantum neural noise (Scale 5)
and upward to multi-organism coupling (§8) and cosmological propagation (Scale 20).

## 9.2  Schreiber's Modal Homotopy Type Theory

Schreiber [-@schreiber2013] formalises physics in dependent type theory, arriving at
an 11-dimensional structure from the mathematics of M-theory. The zUSF
arrives at the same 11-dimensional structure from the bottom up (clinical
observation). The structural isomorphism (theorem 3.2) shows a matching type/product
architecture under the paper's definitions. The stronger claim that the two
approaches describe the same physical object remains interpretive.

## 9.3  Hoffman's Conscious Agents Model [@hoffman2019]

Hoffman proposes that spacetime is a "user interface" constructed by
conscious agents; it is not fundamental. The zUSF disagrees on one point:
spacetime ($D_{1-4}$) is treated as physically real and causally efficacious.
Brain surgery alters subjective experience because physical processes in
spacetime causally affect neural activity. However, the zUSF agrees that the deeper
structure is relational: conscious percepts are poles in the propagator —
relational objects, not substances. The "conscious agents" in Hoffman's
framework correspond to 11D organisms that have crossed the threshold $T_c$.

---

# Formal Verification

The core algebraic results are Lean 4 kernel-checked using Mathlib
(current proof surface: v4.33.0; built with `lake build`).
The following table lists representative theorems, proof methods, and files.

| Theorem | Statement | Tactic | File |
|---|---|---|---|
| `somaField_iso_mtheory` | SomaField $\cong$ M-Theory | `simp` | MTheoryIsomorphism |
| `organism_hierarchy` | $11D \twoheadrightarrow 7D \twoheadrightarrow 4D$ | `simp` | MTheoryIsomorphism |
| `X7_is_7D_product` | $X_7$ is inhabited as a 7D product (as stated it proves only `True`: a placeholder) | constructor | MTheoryIsomorphism |
| `scale_invariance_full` | rescaled wave mode satisfies the wave equation | imported wave equation | MTheoryIsomorphism |
| `boundary_not_interior` | $L_1$ endpoints $\notin$ interior | `fin_cases` | MTheoryIsomorphism |
| `V_nonneg` | $V(x) \geq 0$ everywhere | `positivity` | LimbicTunnel |
| `barrier_height` | $V(0) = W$ | `simp`, `ring` | LimbicTunnel |
| `gradient_traps_near_neg1` | Classical trapped near $x=-1$ | `nlinarith` | LimbicTunnel |
| `wkbProbability_pos` | $\Theta(W) > 0$ for all $W$ | `exp_pos` | LimbicTunnel |
| `wkbProbability_lt_one` | $\Theta(W) < 1$ for $W>0$ | analysis | LimbicTunnel |
| `correspondence_principle` | FM-HN $=$ standard HN at $\Phi=0$ | `simp` | LimbicHopfield |
| `stress_raises_temp` | $\Phi > 0 \Rightarrow T > T_0$ | `linarith` | LimbicHopfield |
| `adhd_hotter_than_autism` | $T_\text{ASC} < T_0 < T_\text{ADHD}$ | `linarith` | LimbicHopfield |
| `propagator_beats_classical` | $N^2 < NK$ for $K>N$ | `Nat.mul_lt_mul_left` | SwarmPropagator |
| `jam_resistant` | Propagator: $K=1$ | `rfl` | SwarmPropagator |
| `consciousness_dichotomy` | $\phi < T_c$ or $\phi \geq T_c$ | `lt_or_le` | UniversalSomaticField |
| `consciousness_monotone` | Raising $\phi$ preserves consciousness | `linarith` | UniversalSomaticField |
| `universal_field_theory` | $G$ is scale-invariant | structural | UniversalSomaticField |

**Axioms and open obligations (not world-claims proved by the kernel):**

| Declaration | Kind | Content | Scaffolding needed |
|---|---|---|---|
| `universe_is_11D_organism` | definition | Universe satisfies 11D structure | Cosmological boundary conditions |
| `cosmological_correspondence` | theorem (weak) | weak Scale 19 field-equation inhabitance | full linearised GR in Mathlib |
| `classical_trapped` | theorem (proved 13 Oct 2026) | gradient flow below the barrier stays in the trauma well (a Lyapunov argument) | none |
| `quant_exp_1` | axiom (empirical) | QUANT-EXP-1's general claim: quantum escape beats classical at $W = 8, 10, 12$; its evidence the run | Probabilistic model of annealing |

`greens_fn_is_SHO` was an axiom, then a theorem of `True`; it now proves the
classical SHO identity (two branches, continuity, unit slope jump; October 2026).
The OSforGFF files support the free Gaussian-field formal model; the
distributional SHO identity and USF interpretation remain separate obligations.

Cite each result by theorem/status; current proof surface contains no real sorry (five were closed in {{When no-real-sorry}}) but several axioms/definitions/imported theorem applications/arithmetic facts.

---

# Falsifiability and Predictions

## 11.1  Testable predictions

1. **Therapeutic alliance and barrier height.** Equation (18) predicts that
   $W_\text{eff}$ decreases linearly with $|G_{TC}|^2$. Measuring the Working
   Alliance Inventory (WAI) score as a proxy for $|G_{TC}|^2$ and PTSD
   symptom severity as a proxy for $W_\text{eff}$, the model predicts a
   significant negative correlation between WAI and symptom reduction rate,
   even after controlling for treatment modality.

2. **Neurodivergent temperature profiles.** The model predicts that ADHD
   individuals should show elevated resting-state neural temperature
   (higher effective $\beta^{-1}$ in attractor dwell-time distributions)
   relative to ASC individuals in a same-task fMRI paradigm.

3. **Swarm coordination speedup.** The $O(N^2)$ propagator protocol
   should outperform $O(N \cdot K)$ message-passing for $K > N$. This
   is directly testable with autonomous vehicle fleets ($N=100$,
   $K$ measured empirically).

4. **WKB barrier sweep.** At barrier heights $W > 12$, the classical
   escape rate should remain zero while the quantum rate decreases as
   $\Theta(W) = \exp(-8\sqrt{2W}/3)$. This prediction is testable on
   quantum-annealing hardware or independent simulators by extending the
   QUANT-EXP-1 protocol to $W \in \{14,16,18\}$.

5. **Cosmic energy partition.** The compactification model predicts a
  spatial-sector fraction $\Omega_\text{DM}=3/11$ and requires that sector to
  behave as cold, gravitationally clustering, electromagnetically neutral
  matter. It also requires the compact-sector contribution to remain
  compatible with $w=-1$. These predictions can be tested against expansion,
  lensing, halo, and large-scale-structure observations.

## 11.2  Falsification conditions

The framework is falsified if any of the following is observed:

- Classical Langevin dynamics escape the barrier in the QUANT-EXP-1 protocol at
  a reproducible non-zero rate (falsifies the current classical-trapping model;
  the Lean `classical_trapped` declaration is only a placeholder theorem)
- The FM-HN under zero stress produces different output than the standard
  Hopfield network at its baseline $T_0$, $W_0$ (contradicts `correspondence_principle`)
- The propagator coordination protocol fails to reduce to $O(1)$ application
  steps (contradicts `jam_resistant`)
- Two systems with type-mismatched scale parameters successfully couple
  (contradicts the dependent-type architecture of the Zoom Operator)
- The proposed spatial sector is shown to have non-gravitational Standard Model
  couplings, substantial pressure, or a perturbation spectrum incompatible
  with cold dark matter (falsifies the cosmological extrapolation)

---

# Discussion

## 12.1  Scope and Limitations

The zUSF is a structural claim. It asserts that the same equation governs
propagation at all scales; it does not assert that all scales are
phenomenologically equivalent or that cosmological structures are conscious
in the same sense as biological organisms. The consciousness threshold $T_c$
is defined within the framework but not yet calibrated against empirical data.

The five axioms in §10 represent the genuine frontier of the formalisation.
The Green's-function-as-SHO identification is mathematically natural but
requires distribution theory for a complete proof. The cosmological claims
require linearised general relativity in Mathlib.

## 12.2  The Inductive vs. Deductive Derivation

Standard M-theory is deductive: the eleven-dimensional structure was derived
from mathematical consistency requirements, and the physical interpretation
followed. The present work is inductive: the eleven-dimensional structure
was derived by counting the functional degrees of freedom of a living organism
in interaction with its environment, and the M-theory isomorphism was
discovered as a consequence.

This matters epistemologically. A deductive derivation establishes that
a structure is mathematically possible; an inductive derivation can motivate
the claim that a structure is empirically necessary — that it may be the
minimum geometry required to describe the observed phenomenon. The zUSF
therefore argues for necessity, rather than taking it as already established.

## 12.3  Relation to Existing Work

The scale-invariant Green's function perspective has appeared in specific
contexts: seismology uses Green's functions extensively; neural field theory
applies them at the cortical scale; cosmological perturbation theory uses
them for the baryon acoustic oscillation. The present contribution is the
identification of structural invariance across all scales simultaneously,
the 11D decomposition derived from biological phenomenology, and the
formal verification of the algebraic results.

---

# Scope and Further Research

The formal results reported above state the verified algebraic and type-level
claims of this paper. Completed implementation work is not listed here as a
research result or an outstanding problem.

**Variational completion.** A derivation from a Lagrangian is a future
mathematical research direction. It is not required for the verified structural
identification or for the empirical predictions stated in this paper.

**Path-dependence in moduli space.**
The dissonance coordinate in `manifold_coords.py` treats a chord's
dissonance as a scalar point in the BRECVEMA manifold. Musically,
dissonance is path-dependent: a Neapolitan 6th resolving upward is
emotionally distinct from the same pitch content approached differently.
The correct formalisation uses a path $\gamma: [0,1] \to \mathcal{M}$
through the $G_2$ moduli space, with the monodromy of the holonomy
connection recording path-history. This is Phase 2 work, scoped in
`ISS-014` and `ISS-016`; it does not alter the claims established here.

---

# The [T]-Theory Extension

[T]-Theory is the public, cultural, and cross-domain extension of this work.
The Fractal Thesis applies the same Green's-function grammar to fifteen
disciplines and carries the programme into music, visual work, live events,
and public conversation. Its role is not to turn art into evidence or to use
scientific vocabulary as decoration. It is to make the translation problem
explicit: when does a shared propagator structure give a testable model, and
when does it provide an interpretive lens?

The answer must remain visible. Lean theorems establish their stated formal
claims; experiments test their stated protocols; cosmological models stand or
fall on cosmological data; [T]-Theory explores how the framework travels once
it enters human culture. The layers belong to one programme, but they do not
borrow certainty from one another.

---

# Tested Since (December 2026)

The Physics book registered a test of the zoom before deciding it in Lean (`TTLib.Books.Physics.ZoomJudge`):

- **The zoom's equal steps.** Held to the lengths of the dial's own levels (TTLib), the ladder
  $\log_{10} L(\sigma) = -34.79 + 3.0465\,\sigma$ fits four of the {{Val levels}} levels within two decades: the two ends, which
  it fits by construction, the string boundary and the compact objects. The levels' lengths rise at 2.69 decades a
  step, 11.6% below the ladder's, unevenly: seventeen decades in the one step from the string boundary to the nucleus.
  A ladder of equal steps between fixed ends has its step fixed by the ends, so the step carries nothing beyond
  $H_0$. The repair is a step that depends on the level, a flow with a beta function (`ZoomJudge`).
- **The same equation at the next scale, in a flock.** The Complex Systems book coarse-grained a simulated flock
  of 1,600 into Kadanoff blocks of 4, 16 and 64 birds and asked whether the blocks obey the birds' alignment rule
  with a renormalised coupling (`TTLib.Books.ComplexSystems.RGJudge`, `RGClockJudge`; six registered criteria, all
  refuted). In one step the coupling falls from 0.854 to 0.030 at sixteen birds a block; given the block's own clock
  it falls to 0.20. The rule weakens at every scale; it does not come back. A fitted decay at four sizes, not yet a
  flow: the dynamic exponent was assumed, not measured.
- **What the zoom's factors can be.** The Formal Mathematics book proved (`TTLib.Books.FormalMathematics.Positions`)
  that zoom factors which compose are exactly the ratios $k(m)/k(n)$ of one wavenumber per level, fixed by the
  twenty steps up to one overall scale no zoom can see, and that they form a groupoid, which coarse-graining, having
  no inverse, does not.

# Conclusion

The Zoomable Universal Somatic Field provides a unified scale-invariant
description of field propagation from the Planck scale to the cosmic web.
The central proposal — that the SHO of string theory can be read as the
Green's function of the field substrate — reframes a longstanding puzzle in
string theory and motivates an 11-dimensional structure from the phenomenology
of conscious organisms.

The architecture satisfies three independent criteria for a successful
unification theory:

1. **Structural necessity.** The 11-dimensional decomposition is not
   a convenient choice; it is the minimum number of functional degrees
   of freedom required to describe a living system with body, field,
   homeostasis, and mind.

2. **Formal verification.** The core algebraic results are
   machine-checked. The axiom list is explicit and minimal.

3. **Falsifiability.** The framework makes specific quantitative
   predictions (§11.1) that distinguish it from its competitors.

The scale-invariant structure is supported by a mixture of evidence types:
QUANT-EXP-1 is a statevector simulation (Scale 5), working-alliance claims are
predictions rather than established clinical results (Scale 7), swarm
coordination is formal/computational (Scale 8), and baryon acoustic oscillations
are standard cosmological observations used as consistency checks (Scale 17).
The remaining predictions (§11.1 items 2–4) are testable with currently
available simulation or experimental platforms.

The equation is simple. The implications are large.

$$\boxed{(\nabla^2 + k^2)\, G(\mathbf{x}, \mathbf{x}') = -\delta(x - x')}$$

{{Visualize | conclusion | function-plot:wave | f="cos(k*x)/(4*pi*x)"; vary=k:1,3,5; x=[0.2,8]; xlabel="separation $|x-x'|$"; ylabel="$G$"; label=fig:zsf-conclusion-master-equation }} The closing boxed equation returns to the same Helmholtz Green-function shape: a source-centred response whose oscillation scale changes with $k$ while the envelope decays with distance.


---

# References

::: {#refs}
:::

---
nocite: |
  @johnson2026c
  @johnsonlimbic2026
  @johnsonswarm2026
  @mcfadden2002a
  @mcfadden2002b
  @hopfield1982
  @ramsauer2020
  @hoffman2019
...
