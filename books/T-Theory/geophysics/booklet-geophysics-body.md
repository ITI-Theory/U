::: claim-panel
::: proved
**What is checked here**

- The seismic Green's function is standard seismology: the response of an elastic medium to an impulsive source;
  the programme's master equation contains it as one restricted instance
- Equation-level identity is not identity of substrate, mechanism or ontology
- No derivation of Gutenberg–Richter $b \approx 1$ from the programme is available: the observed law is a
  constraint, not a trophy
- No real `sorry` in the programme's Lean since {{When no-real-sorry}}; nothing here predicts earthquakes
:::

::: numerical-hits
**What would break it**

- A WKB-like action does not improve nucleation-rate models over rate-and-state baselines
- Propagator aftershock kernels do no better than ETAS
- $b$-value deviations do not track the proposed coupling parameters, prospectively
- Spectral-gap precursors fail in laboratory stick-slip before they are tried in nature

*Use Gutenberg–Richter and Omori as constraints; test prospectively, never by hindsight.*
:::
:::

# I · The One Field Equation

Every sheet of the series carries the same equation, in the same place; this one reads it for the Earth sciences.
The full sheet is the Gateway's (Book 1).

{{Eq master-helmholtz | where=none}}

In seismology this needs no import: a force couple, a moment tensor or an acoustic emission, read through what
displacement is observed at $x$ and $t$ when the medium is perturbed at $x'$ and $t'$, is a Green's function.

# II · {{Book geophysics | form=gid_name}}

**G-ID:** {{Book geophysics | form=gid_term}} `open-hypothesis`. Its observed law is Gutenberg–Richter,

$$\log_{10} N(M) = a - bM,\qquad b \approx 1,$$

with Omori–Utsu aftershock decay $n(t)=K/(c+t)^p$, $p$ near one but not fixed. The zoom runs from the
geological to the planetary: basin acoustics, crustal waves, fault-zone nucleation, the plate.

# III · The Geological Soma, in Three Tiers

1. **Ordinary mathematics:** the elastodynamic Green's tensor $G_{ij}(x,t;x',t')$, the displacement in direction
   $i$ from an impulsive force in direction $j$ `derived-under-assumptions`
2. **A proposed co-identification:** tectonic stress landscapes as associative-memory energy landscapes; locked
   faults in metastable configurations; past ruptures as stored patterns `open-hypothesis`
3. **The boldest proposal:** nucleation as a WKB-like barrier crossing in an effective fault-state coordinate
   `open-hypothesis`

"Geological soma" is not a claim that the Earth feels: it is shorthand for a medium with long memory, distributed
coupling, thresholds and propagating responses `interpretive`.

# IV · What to Permit, What to Refuse

**Permit** familiar mathematics (impulse response, resolvent, kernel, eigenmode, spectral gap, basin) and analogy
declared as analogy. **Refuse** a name treated as a derivation: "criticality" does not derive the Gutenberg–Richter
exponent; "Green's function" does not solve nucleation. A derivation of $b$ would specify an ensemble, an event
measure, a magnitude–moment relation, finite-size effects; a derivation of Omori a triggering or relaxation
mechanism. The book's good double standard: the most charitable reading compatible with geophysics, then the
harshest compatible evidence label.

**Scale coupling is not scale erasure:** grain contacts, gouge, nucleation patches, faults, plates; the constitutive
law at a contact is not the equation for a teleseismic P wave.

# V · Seismic Green's Functions

In the simplest isotropic elastic case,

{{Eq elastodynamics | where=none; punct=.}}

The **representation theorem** gives the observed displacement as the Green's function convolved with a moment
tensor. Scalar Helmholtz is a pedagogical doorway, not a crustal model. In practice $G$ is computed numerically,
by ray theory (WKB and eikonal), from ambient-noise correlations or as an **empirical Green's function** (a small
event near a large one). **Attenuation** and **boundaries** (the free surface, basins, the Moho) shape it.

**Source, path, site:** three places for co-identification to fail. Finite faults are not delta sources; scattering
makes paths frequency-dependent; soft sediments can amplify shaking far beyond magnitude. The modest reading of
"scale invariance": the source–response grammar recurs, not the material equation.

# VI · Two Translation Tables

**Direct problems.** A hardened geophysics begins with a table, and marks anything beyond it as a modelling
proposal:

- **Source:** a moment tensor or a distributed slip history
- **Substrate:** a density–elastic–attenuation model
- **Operator:** elastodynamic, perhaps viscoelastic or poroelastic
- **Propagator:** source to displacement, velocity, strain or stress
- **Boundaries:** surfaces, interfaces, anisotropy, finite geometry
- **Evidence:** waveform fit, travel-time residual, amplitude, phase, correlation, inversion resolution

**Inverse problems.** In tomography and full-waveform inversion the unknown is the medium itself; sensitivity
kernels, Green's-function constructions too, say how a change in velocity, density or attenuation moves a misfit.
**A memory that cannot be observed through an inverse kernel remains poetic.**

**Ambient-noise interferometry:** under diffuse-wavefield assumptions the cross-correlation of noise at two stations
approximates the Green's function between them: the Earth asked by its own background noise
`derived-under-assumptions`. The assumptions (source distribution, scattering, equipartition, preprocessing,
seasons) are strong; the good version is precise.

**The medium has no single response independent of interrogation.** A sparse network, a dense array, a teleseismic
body wave and a basin accelerometer ask different questions. That does not refute the propagator; it makes it
operational `interpretive`. Receiver functions, site response and coda methods each extract one aspect under
assumptions: a propagator in applied geophysics is estimated, filtered, band-limited, regularised.

# VII · Faults, Friction, Criticality

- **Phase transition?** Operational only: an order parameter, a control parameter, a susceptibility, measured
- **Self-organised criticality:** the closest debate (Bak, Tang, Wiesenfeld); a hypothesis, not a foundation
- **Characteristic earthquakes:** some faults repeat similar ruptures, against pure scale-free statistics
- **Rate-and-state friction** (Dieterich–Ruina) is the correspondence principle: any nucleation proposal must
  reduce to it where it works. Its state variable $\theta$ already carries memory; Dieterich's formulation already
  turns a stress step into a seismicity rate
- **Slow slip and tremor:** faults traverse the landscape by many paths; slow-slip cycles test memory better
  than rare large earthquakes
- **Fluids and temperature:** an energy landscape must include effective stress, pore pressure and reactions;
  induced seismicity is a partly controlled test

**WKB and Kramers:** rare transitions scale as $\exp(-S/D)$; the semiclassical square-root action is imported from
tunnelling, so the defensible claim is an exponential sensitivity to an estimated barrier. **Spectral gaps** near
stability may be more promising than "tunnelling" rhetoric. A Yukawa-like aftershock kernel $e^{-kr}/r$ is familiar
in a screened scalar medium; real kernels are not homogeneous.

# VIII · Statistical Baselines, Against Hindsight

After a cluster one can always find a $b$-value change, a quiescence, a foreshock or an anomaly. **Nulls:** ETAS for
clustering, Coulomb stress transfer for triggering, rate-and-state for nucleation. **Prospective, not retrospective:**
an anomaly declared before the earthquake is a different object from one found afterwards. **Electromagnetic
precursors** come last: blind prospective monitoring, independent instruments, declared alarms.

# IX · Geological Memory

A bedding plane, an unconformity, a fault gouge, a pseudotachylyte vein, a coral terrace: geology has always read
memory. "Rock strata as geological memory" is acceptable broadly `interpretive`; misleading if it suggests strata
store patterns like a Hopfield net. **The archive is selective:** erosion removes, metamorphism overprints, faults
heal. **From poetic memory to measurable state:** choose a system, name a state vector (slip deficit, shear stress,
pore pressure, healing), estimate its kernel. Coda-wave velocity changes and postseismic deformation (afterslip,
poroelastic rebound, viscoelastic relaxation) are memories already measured.

**The Hopfield analogy, hardened.** For a fault, the "weights" might be frictional properties, normal stress,
damage, roughness, lithology, pore-pressure pathways and elastic coupling: a past rupture lowers resistance here,
loads a neighbouring patch there, seals or opens a fluid path. A **geological memory vector** (contact age, gouge
maturity, damage density, permeability, alteration, healing, cumulative slip, roughness, residual stress) makes $W$
a parameterised coupling among named variables, not a mystical field of the Earth. **Stratigraphy:** an
unconformity is a discontinuity in the preserved record; its comparison with dissociation is `interpretive`, not a
psychological mechanism. **Inversion decides:** if a stored pattern is below resolution or non-unique, it cannot
carry empirical weight.

**Universality needs more than a straight line on a log plot:** range, uncertainty, alternative distributions,
finite-size cut-off, catalogue bias and a generative mechanism. **Disciplined synthesis:** SOC as a debated
analogue, rate-and-state as the first translation layer, WKB only as an effective rare-transition formalism, Hopfield
landscapes only when the stored variables are named, spectral gaps only with the operator and data window stated.

# X · Nine Tests

1. **WKB-like nucleation** in laboratory stick-slip, where state is observed
2. **Induced seismicity:** controlled pore-pressure histories
3. **$b$-value variation** against specified coupling parameters
4. **Aftershock kernels** against ETAS and rate-and-state
5. **Spectral-gap precursors** from dense arrays and laboratory correlation matrices
6. **Electromagnetic anomalies:** last, blind and prospective
7. **Memory decay:** healing and fabric in drill core and exhumed faults
8. **Basin and topographic Green's functions:** safe ground; amplification is observable
9. **Cross-scale transfer:** does one response grammar actually help across scales?

**Pre-register:** the target system, the state variable, the forcing, the observable, the baseline, the decision
rule, the uncertainty (completeness, location, mechanism). A theory with many analogies explains anything unless it
commits in advance.

# XI · What Would Count as Success

Lowest: a clearer memory or response model, conceptually. Strongest: not deterministic prediction but a robust,
replicated relation between measurable fault state and nucleation rate, beating baselines prospectively. **Failure
has levels too:** an action that cannot be operationalised; a law that works in the lab but not in nature; a
grammar that adds nothing beyond seismology.

**Does it make better scientists?** A field vocabulary can expose hidden assumptions about sources, media,
boundaries and observables, or seduce into thinking that naming a Green's function solves a problem. The geological
soma is useful only if it sharpens the question: which medium, which operator, which memory, which observable, which
null model, which failure condition?

# XII · Reading The Geographic Somatic Field

Not seismology in the narrow sense: a landscape as a wave-guide. The **Klöntalersee** and **Glarus** passages sit
closest: a glacial valley as an acoustic resonator, a nappe as deformation recorded over geological time. Rewrite
each example seismologically: what is the source, the state, the medium, the boundary? Do not mine it for numerical
authority without the underlying data.

# XIII · The Papers Behind It

- ***The Geographic Somatic Field*:** valleys, boundaries, resonance
- **The Soma-Field Book** and **the Synthesis:** the landscape and the method
- ***Mathematical Co-identification*:** the checklist before any structure is imported
- **The physics volume:** the master Green's function and its conventions

# XIV · The Claims, Labelled

- The seismic Green's function: standard; its place in the master equation `derived-under-assumptions`
- A source through the 1D Green's function; Green's functions from noise: `kernel-verified`
- A month of noise at two Swiss stations: the Green's function between them at 2.7 km/s, its causal half only, as the one-sided model says `empirical-result`
- Switzerland's $b$, 2010-2024: 0.80 by maximum curvature, narrowly below the registered [0.8, 1.2]; 0.92 to 0.94 by the methods made for it; the Valais above the foreland under every protocol `empirical-result`
- Barrier crossing sets when a fault fails, not how large: the coupling sets $b$ `simulated`
- $b$ against the gap of the branching operator ($1 - n$): positive, not significant `empirical-result`
- Faults as stored patterns: `open-hypothesis`
- WKB-like nucleation, as a correction to nucleation rates: `open-hypothesis`
- $b$ from the programme: not derived
- Earthquake prediction: not claimed
