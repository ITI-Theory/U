---
title: "Mathematical Co-identification: A Method for Structural Import Across Scientific Domains"
subtitle: "Or: What to Do When Your Problem Is Already Solved in a Different Field"
author: "Alistair Johnson"
orcid: "0009-0007-2194-0850"
institute: "Independent Researcher, Zurich, Switzerland"
date: "May 2026"
lang: en-GB
abstract: |
  The history of mathematical science contains a recurring event that is poorly
  named and therefore poorly taught: the discovery that a quantity in one domain
  is not merely *like* a quantity in another domain, but can sometimes be treated
  as the same mathematical object under an explicitly checked change of label.
  When this identification is made precisely, theorems about the source object become
  candidates for assumption-checked import into the target domain. The practitioner who can navigate the space of mathematical types —
  finding the object that matches their problem before re-deriving it from
  scratch — can compress decades of theoretical development into weeks.

  This paper names the practice **mathematical co-identification**, describes
  it as a formal procedure, and argues that it is a distinct scientific method
  with its own validity criteria, failure modes, and epistemological status. It
  is not loose analogy, metaphor, or speculation. It is a disciplined modelling
  act: recognising when two paths through the typeverse may lead to the same point
  for a specified theorem.

  Seven historical precedents are examined: Veneziano (1968), Hopfield (1982),
  Wilson (1971), Black-Scholes (1973), Jaynes (1957), Penrose (1971), and
  Selinger (2010). A worked example is provided in the form of the Soma-Field
  Model, where five sequential co-identifications proposed imports of the propagator,
  energy function, brane mechanics, G₂ holonomy, and renormalisation group
  flow from physics into emotional dynamics. The paper concludes with a partial
  catalogue of available mathematical structures — a field guide to the
  typeverse — and a discussion of the failure modes that distinguish genuine
  co-identification from mere analogy. A falsifiability protocol is provided
  to pre-register import claims, define disconfirmation criteria, and separate
  exploratory structural matches from publication-grade theorem transfer.
  The protocol is also given as code: its rows, scope labels and disconfirmation
  rules are a small model in the Lean 4 proof assistant, checked against this
  paper's own worked example, backtested on Einstein's 1905 derivation of
  E = mc², and run over the programme's own imports to give a public ledger of
  the rows it validates, the rows it falsifies and the assumptions it leaves open.

keywords:
  - mathematical co-identification
  - structural import
  - type theory
  - interdisciplinary methodology
  - dimensional analysis
  - category theory
  - analogy vs identity
  - soma-field model
ai-use: |
  During the preparation of this work the author used GitHub Copilot (in Visual Studio Code) in order to edit
  and check the text, format the citations and check each reference against Crossref, draw the figures from the
  paper's own equations and write and check the Lean 4 formalisation, and Google Search's AI Mode and NotebookLM
  in order to discuss and test the ideas while developing them. After using these tools, the author reviewed and
  edited the content as needed and takes full responsibility for the content of the published article.
ai-use-status: draft   # ISS-137: Copilot's draft from Sherlock's evidence (make -C sherlock ai-use); the author approves
---

# Introduction: The Two-Culture Problem Within Science

C. P. Snow's famous lecture identified a divide between the literary and scientific
cultures [@snow1959]. Less discussed, but equally consequential, is the divide *within*
mathematical science: between fields that have found their mathematical language and
fields that have not. The former possess machines — theorems, dualities, conservation
laws, spectral decompositions — that can be aimed at any problem of the appropriate
type. The latter rediscover wheels.

This is not ignorance. It is, more precisely, a naming problem. The mathematical
structures that govern quantum field theory, statistical mechanics, and information
geometry are not *specifically about* particles, spins, or probability distributions.
They are structures that happen to have been *discovered in* those contexts. The
structure belongs to no discipline. It lives in what we will call, following the
spirit of type theory, the **typeverse**: the space of all well-typed mathematical
objects.

The method described in this paper — **mathematical co-identification** — is the
procedure for navigating the typeverse productively. It has three steps:

1. **Extract the type signature** of the quantity you are trying to model:
   its dimensional units, its pole structure, its symmetries, the variational
   principle (if any) that governs its dynamics.

2. **Search the typeverse** for a known object with the same type signature.

3. **If found: identify within scope**, not merely analogise. The unknown quantity
   is treated as the known object under a change of label for theorem classes whose
   assumptions have been checked.

This is a stronger claim than analogy. Analogy notes structural similarity and stops.
Co-identification notes proposed structural identity and continues: if two objects have the
same type, they share properties that are consequences of that type, provided the
source theorem's assumptions also hold. The theorems travel only with that checked
scope.

It is also a weaker claim than reduction. Co-identification does not assert that
emotional dynamics *reduces to* quantum field theory, any more than Hopfield's result
asserts that neural memory *reduces to* ferromagnetism. It asserts that the same
mathematical engine, running in a different substrate, produces the same theorems.
The substrate is irrelevant to the mathematics; it is entirely relevant to the
interpretation.

---

# The Typeverse

The term is borrowed from Homotopy Type Theory [@hottbook], where the *universe*
$\mathcal{U}$ is the type of all types — the space in which all mathematical objects
live. We use it informally to mean: the totality of well-typed mathematical structures,
indexed by their signatures.

A **type signature** in our sense includes:

- **Dimensional units** (in the SI or natural-units sense)
- **Domain and codomain** (real/complex, scalar/vector/tensor)
- **Pole structure** (where is the object singular, and what is the residue?)
- **Symmetries** (what transformations leave the object invariant?)
- **Extremisation principle** (is there an action whose variation gives the object's
  dynamics?)
- **Conservation law** (what is the Noether charge associated with the symmetry?)

Two objects are **co-identifiable** if their type signatures match in all
dimensionally relevant respects and the assumptions of the intended theorem transfer
can be verified. The type signature is a fingerprint. When two fingerprints match,
the objects may be treated as the same for the specified formal purpose, not as
physically identical in every respect.

The typeverse is not randomly populated. Certain structures recur at enormous
frequency: the Lorentzian propagator, the quadratic energy function, the
exponential decay kernel, the two-by-two reflection-transmission matrix. These
recur because they are the *simplest* objects consistent with basic constraints
(linearity, locality, causality, conservation). The physicist's intuition that
"everything is a harmonic oscillator to first order" is a theorem about the
typeverse: the harmonic oscillator is the universal local approximation to any
smooth potential.

The practitioner who navigates the typeverse deliberately — who knows the
fingerprints of common objects before encountering them in the wild — can
recognise a new theoretical object immediately, rather than re-deriving its
properties from scratch.

---

# The Procedure in Detail

## Step One: Extract the Type Signature

Given an unknown quantity $Q$ in domain $D$, the investigator asks:

**Units.** What are the SI dimensions of $Q$? Can they be written as a
combination of standard dimensional quantities (mass, length, time, charge)?
More importantly: what *ratio* of known quantities has the same dimensions?
Newton's gravitational constant $G$ has units $\text{m}^3 \text{kg}^{-1}
\text{s}^{-2}$; this is acceleration divided by surface mass density, which
tells you immediately that $G$ converts between a source distribution and
the acceleration it generates — a fact about the *type*, not about gravity
specifically.

**Pole structure.** Does $Q$ have poles as a function of some natural parameter?
Where are they, and what are their residues? The location of a pole in a
propagator determines the mass of the corresponding particle; the residue
determines its coupling strength. These are type-theoretic facts, not facts
about particles.

**Symmetries.** What transformations leave $Q$ invariant? Invariance under
time-translation gives energy conservation (Noether). Invariance under spatial
translation gives momentum conservation. Invariance under $\text{SU}(n)$
gives a gauge field. These are type-level constraints.

**Extremisation.** Does $Q$ arise as the extremum of some action $S[Q]$?
If so, the variational principle is the fingerprint: two objects whose
dynamics are derived from the same variational structure are co-identifiable
even if their physical interpretations differ entirely.

## Step Two: Search the Typeverse

Armed with the type signature, the investigator searches for known objects
with the same signature. This is primarily a literature search across
*disciplines*, not within one. The mathematical structures developed in
quantum field theory, statistical mechanics, differential geometry, and
information theory are largely interchangeable if their type signatures
match.

Useful resources for this search include:

- **Dimensional analysis tables**: collections of physical quantities with
  their dimensional signatures
- **The nLab** [@nlab]: a category-theoretic encyclopaedia of mathematical
  structures indexed by their universal properties
- **Mathematical physics textbooks** with structural, not phenomenological,
  organisation (Nakahara [@nakahara2003] for geometry; Zinn-Justin [@zinnjustin2002]
  for path integrals)
- **One's own training**, which is why broad mathematical education is a
  productivity multiplier in theoretical science

## Step Three: Identify and Import

When a match is found, the investigator makes the identification explicit:

> $Q$ is the [name of known object] of domain $D$.

Not merely: "$Q$ behaves like" or "$Q$ resembles." Those phrases may be useful at
the exploratory stage, but they do not import theorems. The identification must
state its formal scope and assumption checklist to be scientifically productive.

The import then proceeds theorem by theorem:

- Every theorem about the source object that depends *only on its type*
  is eligible for import to $Q$ once its assumptions are checked.
- Every theorem that depends on *substrate-specific properties* of the
  source domain must be separately verified in domain $D$.

This distinction — type-level theorems vs. substrate theorems — is the
primary place where co-identification can fail, and is discussed in Section 7.

## The Formal Computational Structure: Abduction, Aesop, and the Loop

The three-step procedure of §§3.1–3.3 is, in formal terms, an instance of
**abductive inference** in the sense of Peirce (1878). Given an observation
$O$ and a hypothesis $H$ such that $H \Rightarrow O$, abduction infers $H$ as
the best explanation of $O$. Applied to the typeverse:

> *Observation*: the quantity $Q$ in domain $D$ has type signature $T$.
> *Hypothesis*: $Q$ is the known object $K$ with the same signature.
> *Abduction*: identify $Q := K$ and verify the structural import.

This is not guessing. It is a constrained search under a scoring function,
where the oracle is "type signatures match" rather than "hash matches" or
"goal is closed." The algorithm is the same in all three cases.

The Lean 4 proof assistant offers an analogy and possible automation route for this
search through the `aesop` tactic [@leanprover2021]. `Aesop` performs best-first search
through a registered lemma set, scores each partial proof state, keeps the best candidates,
and closes the goal when a complete proof is found. `AesopImplementsCoIdentification`
is an axiom/methodological claim, not machine verification of co-identification.

The loop in full:

$$
\text{Observation} \xrightarrow{\text{abduction}} \text{Hypothesis}
\xrightarrow{\text{Aesop}} \text{Proof} \xrightarrow{\text{import}}
\text{Predictions} \xrightarrow{\text{test}} \text{New observations}
\xrightarrow{\;} \cdots
$$

{{Visualize | the-formal-computational-structure-abduction-aesop-and-the-loop | process-diagram:generic | steps="Observation, Hypothesis, Proof, Predictions, New observations"; layout=cycle; edges="abduction, Aesop, import, test, repeat" }} The loop above as a cycle of five named steps, in the order the text gives them: each arrow is labelled with the step that produces the next state; the loop's own final arrow ("$\xrightarrow{\;}\cdots$") is drawn here as "repeat," closing the cycle rather than continuing it as an open-ended line.

The loop terminates locally when the registered predictions pass under the declared
test conditions, or when a prediction fails (type match was only partial — failure modes are discussed
in Section 7). At each iteration, the set of available theorems grows by
import, making subsequent co-identifications easier. This is why theoretical
progress compounds: each identification increases the density of the typeverse
neighbourhood around the domain under study.

The abductive loop is not specific to mathematical science. Holmes reasons
the same way from physical evidence; the password auditor reasons the same
way from a hash and a character set; the radiologist reasons the same way
from a film and a pathology atlas. What is specific to mathematical
co-identification is the nature of the oracle: the scoring function is
type-signature fit, and the proof assistant can evaluate it exactly.

---

# Historical Precedents

The history of science is full of co-identifications that were not named as such.
Examining them retroactively reveals the method clearly.

## Veneziano (1968): The Bootstrap Amplitude and String Theory

Veneziano was searching for an S-matrix element for meson scattering that satisfied
the crossing symmetry and Regge-pole requirements of the bootstrap programme [@veneziano1968].
He wrote down the Euler beta function:

$$A(s,t) = \frac{\Gamma(-\alpha(s))\Gamma(-\alpha(t))}{\Gamma(-\alpha(s)-\alpha(t))}$$

{{Visualize | veneziano-1968-the-bootstrap-amplitude-and-string-theory | complex-plane:quantum | points="0,1,2,3,4"; names="n=0,n=1,n=2,n=3,n=4"; poles=true; xlabel="Regge trajectory $\alpha(s)$ (real part)" }} The poles of $\Gamma(-\alpha(s))$ in the amplitude above, at the non-negative integers $\alpha(s)=n$: the Regge trajectory of resonances the bootstrap programme required — the structural fact Veneziano matched to a known special function rather than derived from a dynamical theory.

In this reading, this was a co-identification in reverse: he had a type signature (crossing-symmetric,
Regge-behaved, dual-resonance amplitude) and searched the typeverse for a known
function that matched it. The beta function matched. He did not derive the function
from a theory; he identified the function first, and the theory (string theory) was
inferred from the identification a year later.

The lesson: the typeverse can be entered from either end. You may start with a
quantity and find its type, or start with a type and find it instantiated in
your data.

## Hopfield (1982): The Ising Hamiltonian and Neural Memory

Hopfield introduced the energy function for a network of binary neurons
[@hopfield1982]:

$$H(\sigma) = -\frac{1}{2}\sum_{ij} J_{ij}\sigma_i\sigma_j$$

{{Visualize | hopfield-1982-the-ising-hamiltonian-and-neural-memory | energy-landscape:neural | U="x^4/4 - x^2/2 - h*x"; vary=h:-0.25,0,0.25; x=[-2,2]; xlabel="collective state $m$"; ylabel="$H$" }} The Hopfield energy, which is the Ising Hamiltonian, reduced to one collective coordinate (illustrative): two stored states are two valleys, and a field $h$ tilts one deeper. One picture serves both readings, which is the co-identification this section describes.

This is, to within notation, the Hamiltonian of the Ising spin glass:

$$H_\text{Ising}(\sigma) = -\frac{1}{2}\sum_{ij} J_{ij}\sigma_i\sigma_j$$

{{Visualize | hopfield-1982-the-ising-hamiltonian-and-neural-memory | matrix-heatmap:neural | matrix="[[0,0.6,-0.3,0.4],[0.6,0,0.5,-0.2],[-0.3,0.5,0,0.3],[0.4,-0.2,0.3,0]]"; rows="1,2,3,4"; cols="1,2,3,4" }} The exchange-coupling matrix $J_{ij}$ shared by both equations above, as an illustrative $4\times4$ grid: symmetric ($J_{ij}=J_{ji}$) and zero on the diagonal (no self-coupling), the standard convention of the Ising/Hopfield Hamiltonian the text identifies. No concrete weights are given by either Hopfield or the Ising model in general form; the entries here are illustrative only.

The co-identification was explicit. By identifying neural states $\sigma_i \in
\{-1, +1\}$ with spins, and synaptic weights $J_{ij}$ with exchange couplings,
the energy-function tools of statistical mechanics (convergence to energy minima,
capacity estimates under stated assumptions, stochastic escape via simulated
annealing) became available to neural-network theory. The Hopfield network shares
the spin-glass Hamiltonian form; biological interpretation remains separate.

## Wilson (1971): Block Spins and the Renormalisation Group

Wilson's insight was that the renormalisation group — a technique for removing
ultraviolet divergences in QFT — was the *same* mathematical object as Kadanoff's
block-spin coarse-graining in condensed matter physics [@wilson1971]. Two fields
that had developed independently were co-identified. Every result from one was
immediately available to the other. The result was a unified framework for critical
phenomena that earned Wilson the 1982 Nobel Prize.

The type signature that matched: both objects were *flows on the space of
coupling constants under a change of scale*. This is a clean type-level description
that carries no substrate information.

## Black and Scholes (1973): The Heat Equation and Options Pricing

Black and Scholes derived their celebrated options pricing formula by noticing
that the value of an option $V(S,t)$ as a function of underlying price $S$ and
time $t$ satisfies:

$$\frac{\partial V}{\partial t} + \frac{1}{2}\sigma^2 S^2 \frac{\partial^2 V}{\partial S^2}
+ rS\frac{\partial V}{\partial S} - rV = 0$$

{{Visualize | black-and-scholes-1973-the-heat-equation-and-options-pricing | function-plot:generic | f="x*normcdf((log(x/K)+(r+s^2/2)*T)/(s*sqrt(T))) - K*exp(-r*T)*normcdf((log(x/K)+(r-s^2/2)*T)/(s*sqrt(T)))"; vary=T:0.1,0.5,1; K=100; r=0.05; s=0.2; x=[50,150]; xlabel="underlying price $S$"; ylabel="call value $V$" }} The equation's solution for a European call (strike $K=100$, rate 5%, volatility 20%) at three times to expiry $T$: the kink at the strike spreads out as $T$ grows, exactly as heat spreads in the heat equation the change of variables reveals.

This is, after a change of variables, the heat equation [@blackscholes1973]:

$$\frac{\partial u}{\partial \tau} = \frac{\partial^2 u}{\partial x^2}$$

{{Visualize | black-and-scholes-1973-the-heat-equation-and-options-pricing | function-plot:generic | f="1/sqrt(4*pi*tau) * exp(-x^2/(4*tau))"; vary=tau:0.1,0.5,2; x=[-4,4]; xlabel="position $x$"; ylabel="$u(x,\tau)$" }} The fundamental solution of the heat equation above, spreading from a point source at three illustrative times $\tau$: the same diffusive flattening that, after the change of variables, is the mechanism the Black-Scholes identification above imports into options pricing.

The co-identification made the parabolic-PDE toolkit available to financial
mathematics under the Black-Scholes assumptions: existence and uniqueness of
solutions, boundary conditions, numerical methods, and the Feynman-Kac formula.
The financial quantity obeys the heat-equation form under the transform; it is
not physically a temperature distribution.

## Jaynes (1957): Thermodynamic Entropy and Bayesian Inference

Jaynes identified the entropy of statistical mechanics with the entropy of
Bayesian inference [@jaynes1957]. The type signature that matched: both are
functionals $S[p]$ on probability distributions satisfying the same axioms
(non-negativity, additivity, maximum at the uniform distribution). The
co-identification made thermodynamic entropy reasoning available to statistical
inference where the shared entropy axioms apply. The maximum entropy principle is
not merely a visual analogy to thermodynamics; it uses the same entropy functional
for the problem of belief.

## Penrose (1971): Spin Networks and Spacetime Geometry

Penrose introduced spin networks as combinatorial structures encoding angular
momentum [@penrose1971]. The identification: the geometry of spacetime arises as
the large-network limit of spin networks. This reversed the usual direction —
instead of importing a known mathematical structure to describe a new phenomenon,
Penrose constructed a new structure and identified it with a familiar one in
a limit. Loop quantum gravity later formalised this programme. The spin network
*is* a discretisation of spacetime geometry, not a model of one.

## Selinger (2010): Linear Maps and Quantum Processes

Selinger demonstrated that the category of finite-dimensional Hilbert spaces and
linear maps is co-identifiable with a certain category of string diagrams [@selinger2010].
This is a purely mathematical co-identification: the graphical calculus of
Penrose, Joyal, and Street was identified with the operational calculus of quantum
mechanics. The import: every calculation in quantum information theory can be done
diagrammatically, and every diagrammatic identity is a valid quantum identity.

---

# The Soma-Field as a Worked Example

The Soma-Field Model [@johnsonsoma2026] was developed through five sequential
co-identifications. Each is presented here as an explicit instance of the method.

## Co-identification I: The Conscious Percept as Green's Function

**The unknown quantity:** The relationship between the continuous emotional
field $\psi_i(t)$ and the discrete conscious emotional percept.

**Type signature extracted:** The percept is the output of the field when probed
at a single moment — the impulse response. Impulse responses have a universal
type: they are the inverse Laplace (or Fourier) transform of a rational function
with poles in the lower half-plane. For a simple damped oscillator:

$$\tilde{G}(\omega) = \frac{\sigma_\text{eff}^2}{\omega^2 + \lambda^2}$$

{{Visualize | co-identification-i-the-conscious-percept-as-greens-function | function-plot:quantum | f="sigma_eff^2/(x^2+lam^2)"; sigma_eff=1; vary=lam:0.5,1,2; x=[-5,5]; xlabel="frequency $\omega$"; ylabel="$\tilde G(\omega)$ (illustrative $\sigma_\text{eff}=1$)" }} The Lorentzian propagator above at three illustrative damping rates $\lambda$: a single peak at $\omega=0$ whose height is set by the coupling $\sigma_\text{eff}^2$ and whose width is set by $\lambda$ — the impulse-response shape the Green's-function identification in this section relies on.

**Typeverse search result:** This is the Euclidean propagator of a scalar field
with mass $\lambda$ and coupling $\sigma_\text{eff}^2$. In Minkowski space it is:

$$\tilde{G}_\text{QFT}(k) = \frac{i}{k^2 - m^2 + i\varepsilon}$$

{{Visualize | co-identification-i-the-conscious-percept-as-greens-function | complex-plane:quantum | points="m - j*eps/(2*m), -m + j*eps/(2*m)"; m=1; eps=0.3; poles=true; names="pole near $+m$,pole near $-m$"; xlabel="real part (momentum $k$)" }} The Feynman $i\varepsilon$ prescription in the propagator above: the two poles of $k^2-m^2+i\varepsilon=0$ sit just off the real axis, one in each half-plane (illustrative $m=1$, $\varepsilon=0.3$, exaggerated for visibility) — the prescription that fixes this as the Feynman propagator, the QFT analogue of the damped-oscillator Green's function above.

**The co-identification:** In the Soma-Field model, the conscious emotional percept
is represented as the Green's function of the soma-field. Both are treated as
propagator-pole objects in their respective fields. This is a structural import
claim, not an ontological claim that emotions are particles.

**Candidate theorem imports, subject to the stated modelling assumptions:**
- The Källén-Lehmann spectral representation: any physical propagator can be
  decomposed as a sum of poles. Emotional states have a spectral decomposition.
- The optical theorem: the imaginary part of the forward scattering amplitude
  equals the total cross-section. The dissipative component of the emotional
  field (damping $\lambda$) is related to the total coupling strength $\sigma_\text{eff}^2$.
- Pole structure ↔ mass spectrum: the location of the propagator pole gives
  the natural frequency $\omega_0 = \lambda$ of the emotional mode.

## Co-identification II: The Attractor Landscape as Ising Hamiltonian

**Type signature:** A scalar function $H: \mathbb{R}^n \to \mathbb{R}$ that
is always non-increasing along field trajectories, with isolated minima
corresponding to stable emotional states.

**Typeverse search result:** The Hopfield energy / Ising Hamiltonian:

$$H(\mathbf{e}) = -\frac{1}{2}\mathbf{e}^\top W \mathbf{e} - \boldsymbol{\theta}\cdot\mathbf{e}$$

{{Visualize | co-identification-ii-the-attractor-landscape-as-ising-hamiltonian | energy-landscape:neural | U="-exp(-(x+1.6)^2/0.3) - 0.6*exp(-x^2/0.3) - 0.9*exp(-(x-1.6)^2/0.15)"; x=[-3,3] }} An illustrative one-dimensional slice through the energy function above: several valleys, each a stable emotional state under the Hopfield/Ising identification; the actual number, depth and position of the valleys are set by the weight matrix $W$ and bias $\boldsymbol\theta$, which this general form leaves unspecified.

**Candidate theorem imports:** Convergence to attractors under the stated update map (the Lyapunov argument);
capacity bounds (Hopfield's $0.14N$ result); stochastic escape via Boltzmann
noise (simulated annealing = titrated arousal in clinical language).

## Co-identification III: The Perception Threshold as Brane Thickness

**Type signature:** A parameter $T_i$ that gates access from a lower-dimensional
subspace (the limbic field) to a higher-dimensional one (conscious awareness).
Varying $T_i$ continuously produces a family of gating behaviours.

**Typeverse search result:** The Randall-Sundrum model [@randallsundrum1999]: a
brane of thickness $T$ embedded in a higher-dimensional bulk, where Standard
Model fields are confined to the brane. The "hierarchy problem" — why the
electroweak scale is so much smaller than the Planck scale — maps onto the
model proposal that small perturbations of the limbic field may produce large
differences in subjective experience (alexithymia: thick brane; hypervigilance:
thin brane).

**Candidate theorem imports:** The Kaluza-Klein spectrum of the brane gives a prediction
for the discrete structure of emotional threshold levels. Brane localisation gives
the mechanism for why the field can be active without crossing into consciousness.

## Co-identification IV: The Coupling Matrix as G₂ Manifold

**Type signature:** The coupling matrix $W$ is an $11 \times 11$ real symmetric
matrix encoding the structure of an eleven-dimensional emotional space. The field
trajectories respect the geometry encoded in $W$.

**Typeverse search result:** The $G_2$ holonomy manifold of M-theory
[@berger1955; @joyce1996]: a seven-dimensional Riemannian manifold with the
exceptional holonomy group $G_2$. Its structure tensor encodes all curvature
information. Deforming the structure tensor changes the global geometry of the
manifold.

**The co-identification:** $W$ is modelled as the structure tensor of the emotional
manifold. In this reading, trauma is not only a parameter change; it is a
manifold deformation. Therapeutic intervention is described by differential
geometry within the model, not clinically reduced to it.

**Candidate theorem imports:** The Bochner-Weitzenböck formula constraining curvature;
the Berger classification of holonomy groups constraining what stable emotional
geometries are possible; the Hitchin flow as a possible model for the evolution
of $W$ under sustained therapeutic intervention.

## Co-identification V: Therapeutic Processing as Renormalisation Group Flow

**Type signature:** Therapeutic processing is a flow in the space of coupling
constants $W_{ij}$ parameterised by a scale $\mu$ (the "depth" or "resolution"
of emotional processing). The flow has fixed points, and the qualitative structure
of the attractor landscape is invariant under the flow.

**Typeverse search result:** The renormalisation group [@wilson1971]: a flow
on the space of coupling constants parameterised by an energy scale $\mu$,
with fixed points corresponding to universality classes. The $\beta$-function:

$$\frac{dW_{ij}}{d\log\mu} = \beta_{ij}(W)$$

{{Visualize | co-identification-v-therapeutic-processing-as-renormalisation-group-flow | matrix-heatmap:soma | matrix="[[0,0.7,-0.9,0.3],[0.7,0,0.4,-0.6],[-0.9,0.4,0,0.5],[0.3,-0.6,0.5,0]]"; matrix2="[[0,0.21,-0.27,0.09],[0.21,0,0.12,-0.18],[-0.27,0.12,0,0.15],[0.09,-0.18,0.15,0]]"; rows="Fight, Flight, Freeze, Calm"; cols="Fight, Flight, Freeze, Calm"; titles="UV: raw detail (illustrative), IR: integrated narrative (illustrative)"; diff=true; diff_title="detail lost to coarse-graining (illustrative)" }} An illustrative picture of the stated RG-invariance claim: the same sign pattern (the attractor topology — fight, flight, freeze, calm) survives from UV to IR, only the magnitudes shrink as coarse-graining removes detail, per the text's "the attractor topology ... is RG-invariant." The $\beta$-function itself is not given a concrete form in this paper; the numbers are illustrative only, chosen to keep the sign pattern fixed.

**The co-identification:** Therapeutic processing is modelled as an RG flow from UV (raw unprocessed
traumatic detail) to IR (integrated narrative). The attractor topology —
fight, flight, freeze, calm — is RG-invariant: the same basins appear at
each declared scale of analysis because they are treated as fixed points of
the flow, not artefacts of a particular resolution.

**Candidate theorem imports:** The irreversibility of the RG flow (Zamolodchikov's
c-theorem, adapted as a hypothesis about monotone integration); universality
(some detailed mechanisms may become irrelevant at long distances while attractor
class remains); dimensional transmutation (the traumatic scale $\tau_k$ of the
memory kernel is an emergent scale, not a fundamental parameter).

---

# A Partial Map of the Typeverse

For the practitioner wishing to apply the method, the following is a partial
field guide to frequently useful mathematical structures, indexed by their
type signatures.

## Propagator-Class Structures

**Type:** Complex function of frequency with poles on or near the real axis;
gives the response of a system to a delta-function input.

**Found in:** QFT (Feynman propagator), signal processing (transfer function),
linear systems theory (impulse response), harmonic analysis (Green's function
of the Laplacian).

**Typical imports:** Spectral decomposition; optical theorem; dispersion
relations (Kramers-Kronig: the real and imaginary parts of the response are
not independent — this imports into emotion as: the *dissipation* of an
emotional mode and its *natural frequency* are Hilbert transforms of each other).

## Energy-Function-Class Structures

**Type:** Scalar function $H: \mathbb{R}^n \to \mathbb{R}$ that is bounded
below and non-increasing along system trajectories.

**Found in:** Statistical mechanics (Hamiltonian), neural networks (Hopfield
energy), Lyapunov theory (stability analysis), optimisation (loss function).

**Typical imports:** Convergence guarantees; stability analysis; capacity bounds;
the fluctuation-dissipation theorem.

## Topological-Class Structures

**Type:** Integer-valued invariants of field configurations that are preserved
under continuous deformations.

**Found in:** Topological field theory (winding numbers, Chern-Simons invariants),
condensed matter (topological insulators, skyrmions), knot theory.

**Typical imports:** Protection from perturbation; the impossibility of smooth
deformation between distinct topological sectors; quantisation (only integer
winding numbers); threshold behaviour (the topological transition requires
a finite perturbation).

**Application to emotion:** The Soma-Field model hypothesises that traumatic
configurations with non-zero topological charge cannot be resolved by smooth
operators alone. Whether any clinical intervention instantiates a topological
operator is an open empirical and ethical question.

## Renormalisation-Class Structures

**Type:** A flow on a space of couplings, parameterised by a scale, with
fixed points and $\beta$-functions.

**Found in:** Quantum field theory (renormalisation group), statistical
mechanics (Kadanoff block spins), dynamical systems (centre manifold theorem),
machine learning (neural scaling laws).

**Typical imports:** Universality (the IR behaviour depends only on the
universality class, not the microscopic details); $c$-theorem (there is a
monotonically decreasing function along the flow — an arrow of processing);
fixed-point classification (relevant, irrelevant, marginal operators determine
what modifications matter at long distances).

## Scattering-Class Structures

**Type:** A map from in-states to out-states, constrained by unitarity,
analyticity, and crossing symmetry.

**Found in:** Quantum mechanics (S-matrix), scattering theory, optics
(transfer matrix), signal processing (scattering parameters).

**Application to emotion:** A therapeutic session can be modelled as a scattering event. The
patient arrives in an in-state $|\psi_\text{in}\rangle$, interacts with the
therapist (mediating field), and departs in an out-state $|\psi_\text{out}\rangle$.
The S-matrix of the therapeutic interaction has selection rules: not all
transitions are equally probable; some are symmetry-forbidden in the model.
Literal unitarity and conservation of emotional content are not established
clinical facts.

## Einstein-Coefficient-Class Structures

**Type:** Rates for spontaneous and stimulated transitions between energy levels
of a field mode.

**Found in:** Quantum optics (Einstein A and B coefficients), laser physics,
NMR relaxation theory (T₁ and T₂ relaxation times).

**Application to emotion:** In the proposed mapping, every emotional mode has a spontaneous relaxation
rate $A_i$ (how quickly it resolves without external input) and a stimulated
emission rate $B_i$ (how quickly it is triggered by an identical emotional
state in another person — contagion). The Einstein relation $A_i = f(\omega_i) B_i$
is the proposed constraint to test. Depression would correspond, in this mapping,
to suppressed $A_i$ with normal $B_i$. The T₁/T₂ analogy from NMR is structural,
not clinically exact: T₁ is the longitudinal relaxation time (return to
equilibrium); T₂ is the transverse relaxation time (dephasing of coherence).
Trauma and emotional numbing are candidate extensions of these time constants.

---

# Failure Modes

Mathematical co-identification can fail. Understanding the failure modes is
what distinguishes the method from wishful analogy.

## Type Coincidence Without Structural Identity

Two objects may have matching dimensional signatures without having matching
mathematical structures. The failure mode: a coincidence of units that does
not reflect a coincidence of theorems.

**Test:** Check whether the *equations of motion* have the same form, not
merely the *dimensional units*. A propagator is not just any function with
units of $\text{GeV}^{-2}$; it must satisfy the Källén-Lehmann representation.
An energy function is not just any bounded scalar; it must be non-increasing
along trajectories.

**Safeguard:** State the precise mathematical theorem you are importing, and
verify that its *assumptions* (not merely its *conclusions*) hold in the target
domain.

## Non-Commutative Functors

The functor $F: D_1 \to D_2$ that implements the co-identification may not
commute with composition. That is, co-identifying $A$ with $A'$ and $B$ with
$B'$ does not guarantee that $AB$ is co-identifiable with $A'B'$.

**Example:** The propagator identification and the energy-function identification
are each valid separately, but combining them requires checking that the path
integral (which links them in QFT) has a valid analogue in the emotional domain.
This is the check proposed in the Soma-Field Model by constructing the
Langevin equation and checking its consistency with both imported structures.

## Over-identification

The most common failure: importing a structure that is richer than what is
warranted. The soma-field is co-identifiable with an eleven-dimensional
bosonic field. It is *not* immediately co-identifiable with the full Standard
Model of particle physics, even though both are quantum field theories.
The identification is precise only up to the type signature that was matched;
nothing beyond that is claimed.

**Rule:** The identification holds only at the type level it was made.
Do not import theorems from substrates or assumptions that were not matched.

## The Metaphor Trap

The most dangerous failure is the one that the identification was designed to
prevent: sliding from co-identification back into analogy. This happens when
the language hedges — "like," "analogous to," "reminiscent of" — after the
identification was stated.

If the identification is correct within a declared scope, the language should name
that scope: "the conscious emotional percept is modelled as the Green's function
for theorem class X under assumptions Y." If the investigator is not prepared to
state the scope and assumptions, the identification has not been made, and no
theorems travel.

The test: would you submit the scoped claim and its assumptions to a mathematician
as a theorem schema? If not, it is analogy. If yes, it is a candidate
co-identification.

The risk was recognised early by practitioners. Introducing the energy landscape
for Hopfield networks, Hertz, Krogh, and Palmer note: *"It is often useful (but
sometimes dangerous) to think of the energy as something like this landscape"*
[@hertz1991]. The parenthetical is precise: the visualisation is heuristically
powerful, and that power makes it tempting to reason from the picture rather than
from the mathematics. Mathematical co-identification guards against this by
requiring that the *equations of motion* — not the landscape picture — are what
get matched across domains.

---

# Epistemological Status

Co-identification is a method for finding one structure in two domains, not clinical advice
or a treatment: a therapist or client reading it gains a mathematical vocabulary, not a procedure.

## What Co-identification Claims

Mathematical co-identification claims:

1. That the *mathematical structure* of quantity $Q$ in domain $D$ is identical
   to the mathematical structure of quantity $P$ in domain $D'$.
2. That therefore, theorems about $P$ that depend only on its mathematical
   structure and verified assumptions are valid theorems about $Q$.
3. That the *physical interpretation* of $Q$ and $P$ may differ, and does not
   follow from the mathematical identification.

It does not claim that the *mechanisms* are the same, that one domain *reduces*
to another, or that the substrate is irrelevant in any empirical sense.

## Why It Is Not Analogy

Analogy is:
- Informal: "the mind is like the brain" has no mathematical content
- Non-importing: noting that X resembles Y does not give you theorems about X
- Non-falsifiable: analogies can always be maintained by shifting which features
  are considered relevant

Co-identification is:
- Formal: it is a statement about type signatures, which are mathematically precise
- Theorem-importing: the identification carries eligible mathematical machinery
  within its checked scope
- Falsifiable: the identification fails if the equations of motion cannot be matched,
  if the symmetries do not correspond, or if imported predictions are empirically
  disconfirmed

## The Role of Artificial Intelligence

The author notes that several co-identifications in the Soma-Field Model were
identified in dialogue with AI systems. This requires explicit epistemological
comment, given the current discourse about AI-assisted science.

The AI did not produce the co-identifications. It accelerated the typeverse
search: a search that previously required reading across literatures in physics,
mathematics, and biology over many years can now be conducted in weeks. The AI is
a faster library, not a different epistemology.

The *validity* of each co-identification is independent of how it was found.
A theorem is a theorem regardless of whether it was proved in a dream
(Ramanujan), a bath (Archimedes), or a language model session. The claim
stands or falls on whether the type signatures match and whether the theorems
transfer. The methodology paper is, in part, a response to the question: "but
did you *really* do the mathematics?" The answer is in the equations.

---

# The Methodology as Practice

For the practitioner who wishes to apply mathematical co-identification to a
new domain, the following is a working procedure:

**Step 1: Write down what you know about your quantity.**
Its units. Its symmetries. Whether it grows or decays. Whether it has oscillatory
behaviour. Whether it responds to perturbations linearly or nonlinearly.
Whether there are conserved quantities. Whether it has a characteristic scale.

**Step 2: Eliminate analogies you already know.**
If you have been thinking "this is *like* X," stop, and ask instead: is this
*literally* X? Can I write the equations of X in the language of my domain,
with every symbol given a precise interpretation? If yes: do so. If not: why not?
The places where the identification breaks are as informative as the places
where it holds.

**Step 3: Consult the typeverse systematically.**
Read across fields, looking at the *form* of equations, not their interpretation.
The heat equation, the wave equation, the Schrödinger equation, the Fokker-Planck
equation, and the Black-Scholes equation are all the same equation under changes
of variable. Recognising the family by the form of the operator is the skill.

**Step 4: Make the identification explicit and public.**
State: "quantity $Q$ in my domain is the [known object] of domain $D'$." Put it in
writing. This forces precision: you cannot maintain a vague identification in writing
the way you can maintain it in your head.

**Step 5: Import one theorem at a time, checking assumptions.**
Do not import the entire theoretical apparatus at once. Take one theorem. State
its assumptions. Check each assumption against your domain. If they hold: the
theorem is valid in your domain. Write it as a theorem in your domain, with a
proof that consists of: (a) the co-identification, (b) the original theorem,
(c) verification of assumptions.

---

# Falsifiability Protocol for Publication Use

To make co-identification scientifically conservative rather than rhetorically
expansive, we propose a minimal publication protocol. Every import claim should
be registered in a compact table before narrative elaboration.

## Minimal Registration Template

For each proposed identification $Q := P$, the manuscript should provide:

| Field | Requirement |
|---|---|
| Claim ID | Stable identifier (e.g., `COID-3`) |
| Source object | Named theorem-bearing object in source domain |
| Target object | Precisely defined object in target domain |
| Signature match | Units, operator form, symmetry group, variational form |
| Imported theorem | The exact theorem being transferred |
| Assumptions | Source theorem assumptions, verbatim |
| Target verification | Explicit check for each assumption |
| Prediction | Quantitative, testable consequence |
| Disconfirmation criterion | What empirical or formal result would falsify this import |
| Status | exploratory / partially validated / validated / falsified |

This prevents drift from identity claims back into analogy language and makes
review straightforward: a reviewer can reject a single row without rejecting
the entire framework.

## Disconfirmation Rules

An import is treated as falsified if any one of the following holds:

1. A required theorem assumption cannot be established in the target domain.
2. The mapped operator fails to preserve the claimed invariance.
3. The pre-registered quantitative prediction is violated under a valid test.
4. A formally stronger competing mapping explains the same data with fewer assumptions.

This is deliberately strict. Co-identification is useful only to the extent that
it can fail clearly.

## Worked Registration Sketch (Soma-Field)

| Claim ID | Import | Prediction | Disconfirmation |
|---|---|---|---|
| `COID-PROP-1` | Percept $:=$ propagator pole | Measurable spectral pole structure in mode responses | No stable pole decomposition under repeated measurement |
| `COID-ENG-2` | Attractor landscape $:=$ Hopfield energy | Monotone descent under specified update map | Constructed counterexample with increasing energy step under stated rule |
| `COID-RG-5` | Therapy progression $:=$ RG flow | Scale-dependent coupling evolution with fixed-point classes | No scale-consistent coupling flow under repeated coarse-graining |

The point is not that these rows are finished; the point is that they can be
evaluated independently and rejected independently.

## Reviewer-Facing Scope Labels

To reduce over-claiming risk, each identification row should carry one of three
scope labels:

- `S1 (Structural)`: operator/formal identity shown; no empirical test yet.
- `S2 (Predictive)`: structural identity plus at least one passed quantitative prediction.
- `S3 (Validated)`: independent replication or cross-dataset confirmation.

Most new interdisciplinary work should expect to publish initially at `S1` or
`S2`, with explicit paths to `S3`.

## Negative Control: When Matching Units Is Not Enough

To prevent confirmation bias, each manuscript should include at least one explicit
non-transfer case. Consider two quantities with superficially compatible units but
non-matching dynamical structure:

- Candidate A: a damped propagator with pole structure and causal response kernel.
- Candidate B: a bounded scalar score with no response-operator interpretation.

Even if both can be normalised to the same units, co-identification fails unless
the operator class and theorem assumptions match. In this case:

1. A admits spectral decomposition and dispersion relations.
2. B does not define a Green's operator and therefore does not admit those imports.

Conclusion: dimensional compatibility is necessary but not sufficient. Theorem
transfer requires operator-level identity. This negative control should be treated
as a required publication check, not an optional caution.

## Worked External Example (Non-Soma): Black-Scholes to Heat Equation

To demonstrate portability beyond the Soma-Field case, we provide a compact
worked transfer in a separate domain.

**Target quantity:** option value $V(S,t)$ in quantitative finance.

**Source object:** solution class of the one-dimensional heat equation.

### Step A: Signature Match

Black-Scholes PDE:

$$
\frac{\partial V}{\partial t}
+ \frac{1}{2}\sigma^2 S^2 \frac{\partial^2 V}{\partial S^2}
+ rS \frac{\partial V}{\partial S}
- rV = 0.
$$

{{Visualize | step-a-signature-match | function-plot:generic | f="exp(-x^2/(4*tau))/sqrt(4*pi*tau)"; vary=tau:0.1,0.5,2; x=[-4,4]; xlabel="log-price $x$"; ylabel="heat kernel" }} After the log-price and time-reversal change of variables the equation is the heat equation, whose kernel, drawn at three times $\tau$, spreads as the option's value does. Step A's signature match is this identity of form, not of meaning.

After the standard log-price and time-reversal change of variables, this maps to:

$$
\frac{\partial u}{\partial \tau} = \frac{\partial^2 u}{\partial x^2},
$$

which is exactly the heat operator class.

{{Visualize | worked-external-example-non-soma-black-scholes-to-heat-equation | function-plot:generic | f="x*normcdf((log(x/K)+(r+0.5*sigma^2)*T)/(sigma*sqrt(T))) - K*exp(-r*T)*normcdf((log(x/K)+(r+0.5*sigma^2)*T)/(sigma*sqrt(T)) - sigma*sqrt(T))"; K=100; r=0.05; sigma=0.1; T=1; x=[50,150]; value_at=100; expect_value=6.80; xlabel="stock price $S$"; ylabel="call price $C(S)$" }} The standard closed-form solution of the Black-Scholes PDE above (the Feynman-Kac representation of Step A, using the normal CDF the heat-kernel integral above imports): at illustrative $\sigma=0.1$, $r=5\%$, $T=1$, strike $K=100$, the at-the-money call ($S=K$) prices at $6.80$ (checked). The PDE itself is given in the text; these parameter values are illustrative, chosen only to exercise the imported formula.

### Step B: Import Claim

`COID-BS-HEAT-1`: pricing function dynamics are co-identifiable with heat-flow
dynamics under the stated transform.

### Step C: Assumption Checklist

| Assumption | Status in target domain |
|---|---|
| Diffusion operator is parabolic | satisfied by transformed PDE |
| Volatility parameter treated as constant in base model | satisfied in baseline Black-Scholes |
| Boundary/terminal condition specified | satisfied by option payoff at expiry |
| Sufficient regularity for classical solution methods | assumed in standard derivation |

### Step D: Imported Theorem and Prediction

Imported theorem class: existence/uniqueness and smoothing properties for heat
equation solutions.

Prediction: option value surface inherits parabolic smoothing under the transform;
numerical schemes valid for heat-equation class apply directly.

### Step E: Disconfirmation Condition

If transformed dynamics are shown not to be parabolic (for the declared model
assumptions), or if required boundary regularity fails, this specific transfer is
invalid and theorem import must be withdrawn.

This worked example demonstrates the method in a domain with no dependence on the
Soma-Field framework.

## Replication Package Requirements

Publication-grade use of co-identification requires a compact artifact bundle for
each registered claim row. Minimum required contents:

1. claim registry table with IDs and scope labels,
2. assumption checklist tied to the imported theorem class,
3. executable derivation or notebook for the mapping transform,
4. quantitative test script for each predictive (`S2`) row,
5. disconfirmation log recording pass/fail outcomes by claim ID.

Without this package, rows may be read as suggestive structure, but not as
auditable theorem transfer.

## Reviewer-Risk Objections and Responses

| Reviewer objection | Response in this manuscript | Residual risk and next lift |
|---|---|---|
| "This renames analogy as mathematics." | Sections 3-4 and 10.1 require operator identity and theorem assumptions, not metaphorical similarity. | Add additional negative controls from unrelated domains. |
| "Imports are unfalsifiable in practice." | Section 10.2 defines strict disconfirmation rules and row-wise rejection logic. | Publish a public failure ledger with rejected rows. |
| "Worked examples are domain-selective." | Section 10.6 demonstrates a non-Soma transfer with explicit assumptions and withdrawal condition. | Add a second external example with different operator family. |
| "Scope claims may drift upward prematurely." | Section 10.4 enforces `S1`/`S2`/`S3` labels and independent evaluation path. | Require independent replication before any `S3` promotion. |

## Independent Replication Ledger Linkage

`S2` to `S3` promotion for registered imports is controlled by
`paper/INDEPENDENT_REPLICATION_LEDGER.md`.

Tracked claim IDs in ledger scope: `COID-PROP-1`, `COID-ENG-2`, `COID-RG-5`,
`COID-BS-HEAT-1`.

Promotion gate: a row may be relabeled `S3` only when a ledger entry reports
independent-operator `PASS`, explicit bundle hash, and linked derivation/test
artifacts for that claim ID.

# The Protocol as Code

The registration template, scope labels and disconfirmation rules of the
previous section depend on the author applying them. Written as code, they
apply themselves. They have been written as a small model in the Lean 4 proof
assistant (`sherlock/Method` in the programme's repository; ISS-126).

**The row.** A row is a record with the fields of the Minimal Registration
Template. Each assumption carries a witness of one of four kinds: a Lean
theorem, checked by the kernel; a cited source; an assumption the source's own
derivation makes; or an open note. Only the first two count as checked. The
labels are functions of the row, not words beside it:

- a row is falsified exactly when a disconfirmation rule has fired;
- it cannot rise above `S1` while any assumption lacks a checked witness, or
  before a test has passed;
- `S3` requires a validated status;
- a row without a negative control is not registered.

A row that breaks these rules fails the model's well-formedness check. A
witness that names a Lean theorem that does not exist does not compile.

**The loop.** The loop of the procedure (observation, hypothesis, proof,
prediction, test) becomes two operations on a row. A test of the prediction
either passes, which raises an exploratory row to partially validated, and to
`S2` only if no assumption is open, or fails, which falsifies the row under
rule 3. A witness found for an assumption changes that assumption and nothing
else. Two properties are proved in the kernel: a failed test always falsifies,
and a pass cannot lift a row above `S1` while an assumption is open. The open
assumptions of all rows together are the next turn's search list: what one
import leaves open is where the next search looks, and a theorem proved once
closes the assumption in every row that cites it.

**The acceptance test.** The model's first test is this paper's own worked
example, `COID-BS-HEAT-1`, entered exactly as registered above. It is well
formed and at `S1`, with exactly one open assumption: Step C's "sufficient
regularity for classical solution methods", which the paper marks as assumed
in the standard derivation. A passing numerical test therefore leaves the row
at `S1`. Once the regularity has a witness, the same pass lifts it to `S2`.
Applied mechanically, the protocol finds the one place where the paper's own
example rests on an assumption it does not check.

**A backtest.** Before the model was pointed at Soma-field claims, it was given
a case whose outcome history has settled: Einstein's argument of November 1905
for $E = mc^2$ [@einstein1905inertia]. A body at rest emits light of energy
$L$. In a frame moving at speed $v$ the light carries $L\gamma$, so energy
conservation in both frames gives a drop of $L(\gamma - 1) \approx (L/c^2)\,v^2/2$
in the body's kinetic energy. Lean proves that drop exactly from the two
conservation laws. It then proves, by a counter-model in which the mass is
unchanged, that nothing about mass follows from those premises. The step to
mass needs a lemma Einstein used without stating: that the kinetic energy is
Newtonian up to a constant, Planck's point of 1907. With that lemma written
in, Lean proves $\Delta m = 2L(\gamma - 1)/v^2 \to L/c^2$ as $v \to 0$. With the
relativistic kinetic energy instead, it proves $\Delta m = L/c^2$ exactly.

As a row, `COID-EINSTEIN-1905` identifies the coefficient of $v^2/2$ in the
radiating body's kinetic energy with Newton's mass. Its hidden lemma is
witnessed by a Lean theorem, and its negative control is the counter-model
itself. Its tests are Cockcroft and Walton's lithium mass defect
[@cockcroft1932disintegration] and a
direct comparison of $\Delta E$ with $\Delta m\,c^2$ to four parts in $10^7$
[@rainville2005direct]. Every assumption witnessed and two independent passes
make it the model's one `S3` row. It is also the second external example the
reviewer table above asks for. Its identification is of a coefficient, not an
operator, which a parabolic transfer such as Black-Scholes does not exercise.

**The failure ledger.** The same model was then run over imports the Soma-field
programme makes (Table 1). It holds sixteen rows: the backtest validated at
`S3`, two rows falsified, and thirteen exploratory rows at `S1` with 32 open
assumptions between them. The two falsifications both concern the
programme's cosmological budget.

- `COID-COSMO-1`: the published $\Omega_\Lambda = 7/11 = 0.636$ lies 6.6σ below
  Planck 2018 ($0.6847 \pm 0.0073$; rule 3) [@planck2018cosmology]. Its negative control records that
  $\Omega_c = 3/11$ passes at about one standard deviation by the same counting
  (1.1σ: the gap $0.0082$ over $0.0073$, the matter fraction's uncertainty, borrowed
  because Planck quotes none for $\Omega_c$ alone), so a pass in one row
  does not save another.
- `COID-COSMO-3`: reading the fractions as fixed at every epoch would need a
  single equation of state, hence a constant deceleration parameter and no
  decelerating era. The observed change of sign falsifies that reading
  (rule 3).

`COID-COSMO-2`, the flat closure of the same budget, is pre-registered rather
than counted as a pass. It moves the missing $1/22$ to dark energy, which gives
$\Omega_\Lambda = 15/22$ within 0.4σ of Planck. But a grid of 22nds puts some
point that close to any value about 13 per cent of the time. That is §7's
over-identification failure mode, caught by the protocol rather than by
judgement.

The table above asked for "a public failure ledger with rejected rows". This
is that ledger. Because it is generated by the build
(`make -C sherlock fishing`), it changes when the evidence does, not when the
prose is revised.

| Row | Source structure | Target in the programme | Status | Scope | Open |
|:--|:--|:--|:--|:--|--:|
| `COID-EINSTEIN-1905` | Newtonian kinetic energy | a radiating body's energy drop | validated | `S3` | 0 |
| `COID-GRAV-1` | screened Poisson (Yukawa) Green's function | the field's static response to a mass | exploratory | `S1` | 5 |
| `COID-GRAV-2` | massive graviton (GWTC-3 bound) | gravity as the field's static response | exploratory | `S1` | 1 |
| `COID-KG-1` | Klein-Gordon equation | the time-dependent master equation and memory kernel | exploratory | `S1` | 2 |
| `COID-KK-1` | Kaluza-Klein reduction on $S^1/\mathbb{Z}_2$ | the master equation's mass term | exploratory | `S1` | 2 |
| `COID-COSMO-1` | dimension counting, 7 + 3 + 1 = 11 | $\Omega_\Lambda, \Omega_c, \Omega_b$ | falsified | `S1` | 2 |
| `COID-COSMO-2` | Friedmann closure | the budget, which closes at 21/22 | exploratory | `S1` | 3 |
| `COID-COSMO-3` | FLRW dilution | fractions fixed at every epoch | falsified | `S1` | 0 |
| `COID-KRAMERS-1` | Kramers escape | trauma persistence in a double well | exploratory | `S1` | 3 |
| `COID-WKB-1` | WKB barrier penetration | limbic tunnelling | exploratory | `S1` | 3 |
| `COID-PREVERBAL-1` | an exponential memory kernel | the pre-verbal manifold | exploratory | `S1` | 2 |
| `COID-ADLER-1` | Adler's locking equation | rapport as frequency locking | exploratory | `S1` | 2 |
| `COID-SQ-1` | algebraic connectivity (Fiedler) | a network's synchronisation rate | exploratory | `S1` | 2 |
| `COID-NASH-1` | exact potential games | Nash equilibria as attractors | exploratory | `S1` | 1 |
| `COID-GR-1` | a critical point's moment law | Gutenberg-Richter's $b \approx 1$ | exploratory | `S1` | 2 |
| `COID-CLIN-1` | Kramers and Arrhenius dwell times | the clinical operators | exploratory | `S1` | 2 |

: The ledger of registered imports, as generated on 27 November 2026 (`make -C sherlock fishing`). "Open" counts the assumptions without a checked witness. {#tbl:coid-ledger}

The ledger's main finding is that thirteen of the programme's sixteen rows
remain at `S1`, and each carries its open assumptions by name. That does not
mean these imports are wrong. It means each says exactly what it still needs,
which is the difference between a co-identification and an analogy that this
paper set out to draw.

# Conclusions

Mathematical co-identification is a method, not a shortcut. It requires the same
precision as any other mathematical procedure, and it fails in precisely the ways
that imprecision permits. Its distinguishing feature is that it navigates the
typeverse rather than building within a single domain.

The history of mathematical science is largely a history of co-identifications
that were not named as such: Veneziano finding a string, Hopfield finding a spin
glass, Wilson finding a universal flow, Jaynes finding a thermodynamic engine
hidden in Bayesian inference. Naming the practice does not change it; it makes
it teachable, criticisable, and extensible.

The soma-field model is a worked example of the method applied to emotional
dynamics: five co-identifications, five theorem imports, and a body of
predictions that can be tested against clinical data. The paper is not a
claim that emotions are particles. It is a claim that selected mathematical
structures used for particles may also describe selected structures in emotional
dynamics, and that the transfer is useful when scoped and checked.

Scope boundary for publication use: co-identification transfers mathematical
structure, not ontology. A successful transfer means that equations, boundary
conditions, and theorem assumptions are preserved under the mapping. It does
not imply that the target domain is physically identical to the source domain,
nor that every theorem from the source domain transfers automatically. Each
import remains local, assumption-checked, and falsifiable.

The typeverse does not belong to physics. Physics was merely first to explore it.

Operationally, publication-grade use of this method requires claim-wise
registration, assumption checks, and explicit disconfirmation criteria.
Without that discipline, co-identification degrades into analogy; with it,
it becomes a compact engine for theorem transfer and testable prediction.

---

# Acknowledgements

The author thanks the mathematical physicists whose work formed the source
library for the co-identifications described here: Feynman, Hopfield, Wilson,
Randall, Sundrum, Joyce, and Veneziano. The methodological framework owes a
debt to Per Martin-Löf and the constructors of Homotopy Type Theory for
providing the language of the typeverse, and to Alexander Grothendieck for
the insight that mathematical objects are best understood by their morphisms,
not their elements.

---

# References

::: {#refs}
:::
