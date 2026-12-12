---
title: "The Universal Somatic Field as a Euclidean Quantum Field Theory: Osterwalder–Schrader Axiom Verification via Lean 4"
author: "Alistair Johnson"
orcid: "0009-0007-2194-0850"
institute: "Independent Researcher, Zurich, Switzerland"
date: "2026"
lang: en-GB
abstract: |
  We show that the free-Gaussian representation of the Universal Somatic Field
  (USF) inherits all five Osterwalder–Schrader (OS) axioms for a Euclidean
  quantum field theory. Named free-GFF theorem applications are Lean-checked;
  USF=GFF is a model assumption / co-identification, and the wider proof
  surface has no real sorry left (five were closed in October 2026). The key identification is that the USF
  Green's function in momentum space, $G(p) = 1/(p^2 + k^2)$, is
  identical to the massive Gaussian Free Field (GFF) propagator with mass
  parameter $m = k$. Douglas, Hoback, Mei and Nissim (2026) established,
  also in Lean 4 with 0 sorries across 32\,000 lines, that the GFF
  satisfies OS0 (analyticity), OS1 (regularity), OS2 (Euclidean
  invariance), OS3 (reflection positivity) and OS4 (clustering). Under the
  identification $m \leftrightarrow k$ the USF inherits all five axioms.
  Reflection positivity (OS3) is the critical result: it is one of the
  conditions used to reconstruct a physical Hilbert space and justify Wick
  rotation to Minkowski signature. We compare the Minkowski continuation of the
  free-field USF with the retarded propagator treated in the companion paper on
  temporal dynamics. This places the free-Gaussian USF
  model, under its stated identification, within the axiomatic framework of
  constructive quantum field theory and opens the path to proving OS axioms
  for the interacting (Hopfield-coupled) theory.
keywords:
  - Osterwalder–Schrader axioms
  - Euclidean quantum field theory
  - Gaussian Free Field
  - reflection positivity
  - somatic field theory
  - Lean 4 verification
  - formal proof
  - Wick rotation
  - constructive QFT
bibliography: "../../bibliography.bib"
csl: "../../apa-7th.csl"
ai-use: |
  During the preparation of this work the author used GitHub Copilot (in Visual Studio Code) in order to draft, edit and check the text, format the citations and check each reference against Crossref, draw the figures from the
  paper's own equations and write and check the Lean 4 formalisation, and Google Search's AI Mode and NotebookLM
  in order to discuss and test the ideas while developing them. After using these tools, the author reviewed and
  edited the content as needed and takes full responsibility for the content of the published article.
---

# The Universal Somatic Field as a Euclidean Quantum Field Theory: Osterwalder–Schrader Axiom Verification via Lean 4

## 1 Introduction

The Universal Somatic Field (USF) was introduced as a scale-invariant
field-theoretic model of emotional and somatic dynamics, characterised by a
Helmholtz Green's function governing propagation across twenty orders of
magnitude from quantum foam to cosmological scales [@johnson2026soma].
Subsequent papers developed the field's attractor structure, its
M-theory compactification embedding, and its Lean 4 formalisation spanning
multiple proof files with mixed statuses [@johnson2026proofs]. The
temporal dynamics paper states Lean theorems for the model retarded
propagator and Somatic Memory Kernel, including causal support and exponential
decay with characteristic relaxation time $\tau$ [@johnson2026temporal].

A fundamental question remained open: can the free-field USF be represented by
a mathematically valid quantum field theory in the rigorous Euclidean sense?
Quantum field
theories are not generically well-defined; the Osterwalder–Schrader (OS)
axioms [@osterwalder1973] provide the canonical framework for determining
whether a Euclidean field theory possesses a consistent Minkowski
interpretation. In the standard Osterwalder--Schrader reconstruction setting, satisfaction of
the axioms supports:

1. **OS0 — Analyticity**: the generating functional is entire analytic;
2. **OS1 — Regularity**: polynomial bounds on the generating functional;
3. **OS2 — Euclidean invariance**: rotation and translation symmetry;
4. **OS3 — Reflection positivity**: existence of a physical Hilbert space
   via Wick rotation;
5. **OS4 — Clustering**: connected correlators vanish (the generating functional
   factorises) at large separation; the axiom states no rate.

The present paper addresses this question for the free-field model. We apply
OSforGFF Lean results to the free Gaussian model under the stated $m \leftrightarrow k$
identification. The proof rests on a one-line formal identification: the
free-field USF is represented as the Gaussian Free Field (GFF) with mass parameter
$m = k$, where $k$ is the USF wavenumber, and the GFF was proved by
Douglas, Hoback, Mei and Nissim [-@douglas2026osgff] to satisfy OS0–OS4.

### 1.1 Structure of this paper

Section 2 states the free-field USF and its propagator. Section 3 recalls
the GFF and the Douglas et al. result. Section 4 establishes the
identification and transfers the OS axioms in the formal model. Section 5 discusses the physical
interpretation, including the Minkowski continuation and the connection to
the temporal dynamics proof. Section 6 outlines the path to the interacting
theory.

---

## 2 The Free-Field Universal Somatic Field

The USF field equation in Euclidean momentum space is

$$
(p^2 + k^2)\,\tilde\phi(p) = \tilde J(p),
$$

{{Visualize | the-free-field-universal-somatic-field | function-plot:quantum | f="1/(x^2+k^2)"; vary=k:0.5,1,2; x=[-5,5]; value_at=0; expect_value=4; xlabel="momentum $p$ (one component)"; ylabel="response"; label=fig:osqft-field-equation-response }} The momentum-space field equation gives a response suppressed by $p^2+k^2$; for the $k=0.5$ curve the program checked the peak value $1/k^2=4$ at $p=0$.


where $p \in \mathbb{R}^4$ is the Euclidean 4-momentum, $k > 0$ is the
wavenumber (inverse correlation length), $\tilde\phi$ is the field and
$\tilde J$ is the source. The free-field ($J = 0$) Green's function is

$$
G_{\mathrm{USF}}(p) = \frac{1}{p^2 + k^2}.
$$

{{Visualize | the-free-field-universal-somatic-field | function-plot:quantum | f="1/(x^2+k^2)"; vary=k:0.5,1,2; x=[-5,5]; xlabel="momentum $p$ (one component, illustrative)"; ylabel="$G_\text{USF}(p)$" }} The free-field propagator above at three illustrative wavenumbers $k$: a single peak at $p=0$ whose height and width are set by $k$ — the Lorentzian form the next section identifies with the Gaussian Free Field propagator under $m=k$.

The Euclidean generating functional is

$$
Z_{\mathrm{USF}}[f] = \exp\!\left(-\tfrac{1}{2}\,C_{\mathrm{USF}}(f,f)\right),
\qquad
C_{\mathrm{USF}}(f,g) = \int \frac{\tilde f(p)^*\,\tilde g(p)}{p^2+k^2}\,\frac{d^4p}{(2\pi)^4}.
$$

{{Visualize | the-free-field-universal-somatic-field | distribution:quantum | pdf="exp(-x^2/2)/sqrt(2*pi)"; x=[-4,4]; shade=[-1,1]; expect_prob=0.6827; samples=400; seed=51; bins=32; xlabel="test-function amplitude"; label=fig:osqft-gaussian-functional }} The Gaussian generating functional is represented by its one-dimensional normal analogue, with the central one-standard-deviation mass shaded. The program checked the standard normal probability.


This is a Gaussian measure on the space of Schwartz test functions
$\mathcal{S}(\mathbb{R}^4)$, with covariance kernel $G_{\mathrm{USF}}$.

---

## 3 The Gaussian Free Field and the Douglas et al. Result

The massive Gaussian Free Field with mass $m > 0$ has momentum-space
propagator

$$
C_{\mathrm{GFF}}(p) = \frac{1}{p^2 + m^2}.
$$

{{Visualize | the-gaussian-free-field-and-the-douglas-et-al.-result | function-plot:quantum | f="1/(x^2+m^2)"; vary=m:0.5,1,2; x=[-5,5]; value_at=0; expect_value=4; xlabel="momentum $p$"; ylabel="$C_\mathrm{GFF}(p)$"; label=fig:osqft-gff-propagator }} The massive GFF propagator has the same Lorentzian form: the $m=0.5$ curve peaks at $4$, checked directly, and heavier fields have shorter momentum-space correlation width.


Douglas, Hoback, Mei and Nissim [-@douglas2026osgff] report a Lean 4
formalisation — with zero sorries and zero extra axioms, across approximately
32\,000 lines — of the following master theorem:

> **Theorem (Douglas et al. 2026).** For every $m > 0$, the GFF measure
> $\mu_{\mathrm{GFF}}(m)$ satisfies all five Osterwalder–Schrader axioms
> (OS0–OS4).

In the Lean 4 formalisation, this appears as:

```lean
theorem gaussianFreeField_satisfies_all_OS_axioms (m : ℝ) [Fact (0 < m)] :
    SatisfiesAllOS (μ_GFF m)
```

where `SatisfiesAllOS` is a structure bundling proofs of all five axioms.
The repository is publicly available at
<https://github.com/mrdouglasny/OSforGFF>.

---

## 4 The Identification and the Lean 4 Proof

### 4.1 The key identification

Comparing the two propagators:

$$
G_{\mathrm{USF}}(p) = \frac{1}{p^2 + k^2}
= \frac{1}{p^2 + m^2}\bigg|_{m = k}
= C_{\mathrm{GFF}}(p)\big|_{m = k}.
$$

{{Visualize | the-key-identification | function-plot:quantum | f="1/(x^2+k^2)"; f2="1/(x^2+m^2)"; name="USF $k=1$"; name2="GFF $m=1$"; k=1; m=1; x=[-5,5]; value_at=0; expect_value=1; xlabel="momentum $p$"; ylabel="propagator"; label=fig:osqft-key-identification }} Under $m=k$, the two displayed kernels lie on top of one another; the checked value at $p=0$ is $1$ for the shared $k=m=1$ case.


Under the identification $m \leftrightarrow k$, the free-field USF is
represented by the Gaussian Free Field. The formal covariance kernels coincide at
$p = 2\pi\xi$: OSforGFF writes its propagator $1/((2\pi)^2|\xi|^2 + m^2)$, with momentum
as a frequency $\xi$ (`TTLib.Papers.P14.propagators_coincide`). Identifying this
representation with the physical USF remains a model assumption.

### 4.2 The Lean 4 proof

The USF OS-axiom verification lives in `paper/proofs/USF_OSAxioms.lean` in
the companion Lean 4 repository. The file imports the OSforGFF library:

```lean
import OSforGFF.OS.Master
```

The master theorem is then a single application:

```lean
theorem freefield_USF_satisfies_OS_axioms (k : ℝ) [Fact (0 < k)] :
    SatisfiesAllOS (μ_GFF k) :=
  gaussianFreeField_satisfies_all_OS_axioms k
```

Individual axioms are extracted as corollaries:

```lean
theorem USF_OS0_Analyticity (k : ℝ) [Fact (0 < k)] :
    OS0_Analyticity (μ_GFF k) :=
  (gaussianFreeField_satisfies_all_OS_axioms k).os0

theorem USF_OS3_ReflectionPositivity (k : ℝ) [Fact (0 < k)] :
    OS3_ReflectionPositivity (μ_GFF k) :=
  (gaussianFreeField_satisfies_all_OS_axioms k).os3

theorem USF_OS4_Clustering (k : ℝ) [Fact (0 < k)] :
    OS4_Clustering (μ_GFF k) :=
  (gaussianFreeField_satisfies_all_OS_axioms k).os4_clustering
```

`USF_OSAxioms.lean` contains no `sorry`; the five real `sorry`s that
other files of the repository contained were closed in October 2026.

### 4.3 Axiom inventory

| Axiom | Statement | Local Lean surface |
|---|---|---|
| OS0 Analyticity | $Z[f]$ is entire analytic | `USF_OS0_Analyticity`, imported from OSforGFF |
| OS1 Regularity | Polynomial bounds on $Z[f]$ | bundled in `freefield_USF_satisfies_OS_axioms` |
| OS2 Euclidean invariance | $Z$ invariant under $E(4)$ | bundled in `freefield_USF_satisfies_OS_axioms` |
| OS3 Reflection positivity | OS reconstruction positivity condition | `USF_OS3_ReflectionPositivity`, imported from OSforGFF |
| OS4 Clustering | Factorisation at large separation (no rate) | `USF_OS4_Clustering`, imported from OSforGFF |

All five are established via `SatisfiesAllOS (μ_GFF k)` with
`k` playing the role of the GFF mass parameter.

---

## 5 Physical Interpretation

### 5.1 Reflection positivity and the Hilbert space

OS3 is the most physically significant axiom. It states that the Euclidean
field theory satisfies a certain positivity condition with respect to
time-reflection, which is one of the hypotheses used in the OS reconstruction
of a unitary Minkowski theory. Formally, in the standard setting, it supports
the construction of a Hilbert space $\mathcal{H}$, a Hamiltonian $H$, and
field operators $\hat\phi(x)$ after analytic continuation $\tau \to it$.

For the free-Gaussian USF representation, OS3 means that the formal Euclidean
model has the reflection-positivity property required for that reconstruction.
It does not by itself establish the physical interpretation of somatic
observables.

### 5.2 Connection to the retarded propagator

The temporal dynamics companion paper [@johnson2026temporal] contains a Lean
theorem for the model's damped retarded kernel, at critical damping $\gamma = 2kv_s$ (otherwise
its rate is set by $\gamma$ as well as $k$):

$$
G_R(\tau) = \theta(\tau)\,e^{-k v_s \tau},
$$

{{Visualize | connection-to-the-retarded-propagator | function-plot:quantum | f="where(x>=0, exp(-kv*x), 0)"; kv=0.5; x=[-2,10]; xlabel="time $\tau$ (illustrative $k v_s=0.5$)"; ylabel="$G_R(\tau)$" }} The retarded kernel above, illustrative: zero for $\tau<0$ (the causal support the Lean proves) and a damped decay for $\tau\geq0$ — the Minkowski-side kernel compared, under the free-field identification, with the Euclidean GFF propagator's analytic continuation.

causal ($G_R(\tau) = 0$ for $\tau < 0$) and bounded (`somaticRetardedPropagator_isRetarded`).
The underdamped form $\theta(t)\,e^{-\gamma t}\sin(\omega t)/\omega$, which changes sign, is causal
for the same reason (the step $\theta$), but its theorem is not in the Lean. This retarded propagator is compared with the Minkowski continuation of the
Euclidean GFF propagator under $t_E \to it$. Under that Wick rotation the same exponential,
$e^{-k v_s \tau_E}$, is the free field's correlation in imaginary time: there it needs no
damping (Sherlock's `kernel_euclidean`). As a decay in real time it needs the damping term
this kernel assumes, the master equation's extension in the temporal dynamics paper. The two proof surfaces are thus
complementary under the free-field identification:

| Proof | File | Statement |
|---|---|---|
| Euclidean: OS axioms hold | `USF_OSAxioms.lean` | `SatisfiesAllOS (μ_GFF k)` |
| Minkowski: retarded propagator is causal | `TemporalDynamics.lean` | `somaticRetardedPropagator_isRetarded` |

Together, they support the consistency of the free-field formal model: the
Euclidean side has imported OS structure, and the temporal model has a causal
retarded kernel.

### 5.3 OS4 and the Somatic Memory Kernel

The clustering axiom (OS4) states that connected two-point functions vanish at
large Euclidean separation; it gives no rate. For the free field the covariance
decays exponentially: OSforGFF's `GFFPropagator.decayBound` gives the rate $k/2$
(`TTLib.Papers.P14.covariance_decays`), and the standard 4D free-field form

$$
\langle\phi(x)\phi(0)\rangle_{\text{conn}} \sim e^{-k|x|}
\quad\text{as }|x|\to\infty
$$

is true but not proved here.

{{Visualize | os4-and-the-somatic-memory-kernel | function-plot:quantum | f="exp(-k*x)"; vary=k:0.5,1,2; x=[0,8]; xlabel="Euclidean separation $|x|$"; ylabel="$\langle\phi(x)\phi(0)\rangle_\text{conn}$" }} The clustering decay above at three illustrative rates $k$: the connected correlator falls off exponentially, faster for larger $k$ — the OS4 property identified with the Somatic Memory Kernel's decay rate $k=1/\tau_m$.

In the USF context this motivates the Somatic Memory Kernel
{{Eq kernel-memory}} introduced in the temporal
dynamics paper. The model identifies the clustering rate with $k = 1/\tau_m$,
so longer model memory corresponds to smaller $k$ (longer correlation length).
The kernel is the field's Euclidean correlation; read as a memory in real time it
needs the Wick rotation ($\tau \to it$), which this identification does not perform.
Clinical interpretation remains hypothetical.

---

## 6 Path to the Interacting Theory

The present result transfers the OS axioms for the *free*-field USF
representation. The
physically richer theory includes the Hopfield coupling:

$$
(p^2 + k^2)\,\tilde\phi(p) = \kappa\,\hat W[\phi](p) + \tilde J(p),
$$

{{Visualize | os4-and-the-somatic-memory-kernel | function-plot:quantum | f="(J + kappa*tanh(x))/(x^2+k^2)"; vary=kappa:0,0.5,1; J=1; k=1; x=[-5,5]; value_at=0; expect_value=1; xlabel="momentum $p$"; ylabel="$\tilde\phi(p)$ (illustrative)"; label=fig:osqft-interacting-response }} The interacting momentum equation as an illustrative response curve: increasing $\kappa$ bends the source term while the free denominator remains. The $\kappa=0$ value at $p=0$ is checked.


where $\hat W$ is the Hopfield weight operator and $\kappa > 0$ is the
coupling strength. Proving OS axioms for the interacting theory would require:

1. **Perturbative stability** (OS3 under $\kappa$-perturbation): the
   Glimm–Jaffe framework [@glimm1987quantum] for $\phi^4$ theory provides the
   template once the interaction has a quartic term. The Hopfield potential as
   the companion paper writes it, $V = -\tfrac12\sum_{ab} W_{ab}\phi^a\phi^b$, is quadratic
   in any number of components (`TTLib.Papers.P14.hopfieldV_quadratic`): that theory
   stays Gaussian and needs no Glimm–Jaffe. A trauma phase with wells needs a
   quartic term (e.g. the double well of `LimbicTunnel.lean`), and that lift is
   the $\phi^4$ programme.

2. **Constructive bounds**: establishing Euclidean path-integral convergence
   with the Hopfield weight matrix as interaction kernel.

3. **Lean 4 formalisation**: extending `USF_OSAxioms.lean` with the
   interacting sector, likely requiring new lemmas in the companion proof
   library.

This interacting extension constitutes the next major formal-verification
target.

---

## Tested Since (December 2026)

The identification of the clustering rate with $k = 1/\tau_m$ holds for the Euclidean correlation: the kernel
$e^{-\tau/\tau_m}$ solves the field equation in imaginary time, not in real time, where the field's modes ring.
A real-time memory needs damping. With damping $\gamma$, a mode at rest forgets at the rate $kv$ only at critical
damping; overdamped, its memory time lies between $\gamma/(2(kv)^2)$ and $\gamma/(kv)^2$ and grows as the square of
the correlation length near a transition (dynamic exponent 2, mean-field model A). Proved in Lean
(`TTLib.Books.Physics.Slowing`; Sherlock's `Fishing.KleinGordon`).

## 7 Conclusion

Under the free-Gaussian identification, the formal model inherits OS0–OS4 from
the imported GFF theorem; physical identification remains an assumption. The proof
surface is:

- **Lean-checked for named free-Gaussian theorem applications**; the repository-wide surface has no real sorry left and USF=GFF is derived under assumptions;
- **Tight**: a single application of the Douglas et al. master theorem under
  the identification $m \leftrightarrow k$;
- **Coherent** with the temporal dynamics proof, with OS3 explaining why the
  retarded propagator is a legitimate Minkowski continuation.

This gives a precise free-field QFT comparison for the USF programme. The
interacting extension is the natural sequel.

---

## References

::: {#refs}
:::
