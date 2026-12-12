---
title: "Towards the Osterwalder–Schrader Axioms for the Interacting Universal Somatic Field: A Proof Programme under Hopfield Coupling"
author: "Alistair Johnson"
orcid: "0009-0007-2194-0850"
institute: "Independent Researcher, Zurich, Switzerland"
date: "2026"
lang: en-GB
status: "Research programme — proof obligations identified, not yet closed"
abstract: |
  The companion paper *The Universal Somatic Field as a Euclidean Quantum
  Field Theory* established that the free-field Universal Somatic
  Field (USF) showed that the free-Gaussian USF representation inherits all
  five Osterwalder–Schrader (OS) axioms under the stated $m \leftrightarrow k$
  identification. The present paper develops the programme for proving OS axioms
  for the *interacting* USF — the theory with Hopfield coupling $\kappa > 0$
  between field modes. With the Hopfield potential as written here,
  $V = -\tfrac12\sum_{ab}W_{ab}\phi^a\phi^b$, the interaction is quadratic in any number
  of components, so below the critical coupling the theory stays Gaussian (a free
  field per eigenmode of $W$); a trauma phase with wells needs a quartic lift, and
  that lift is the constructive $\phi^4$ programme. We identify the key proof obligations: (i) a uniform lower
  bound on the Euclidean action; (ii) stability of reflection positivity
  (OS3) under $\kappa$-perturbation via the Glimm–Jaffe framework;
  (iii) an ultraviolet regularisation scheme compatible with the Hopfield
  weight matrix; and (iv) the thermodynamic limit. We state precise
  mathematical conjectures and outline a Lean 4 formalisation strategy.
  Reductions for obligations (i) and (ii) in the quadratic case are given in the
  body (checked in Lean in the programme's model); (iii), (iv) and the quartic lift
  remain open.
keywords:
  - interacting quantum field theory
  - Hopfield coupling
  - reflection positivity
  - phi-4 theory
  - Glimm–Jaffe
  - somatic field theory
  - constructive QFT
  - proof programme
bibliography: "../../bibliography.bib"
csl: "../../apa-7th.csl"
ai-use: |
  During the preparation of this work the author used GitHub Copilot (in Visual Studio Code) in order to draft, edit and check the text, format the citations and check each reference against Crossref, draw the figures from the
  paper's own equations and write and check the Lean 4 formalisation, and Google Search's AI Mode and NotebookLM
  in order to discuss and test the ideas while developing them. After using these tools, the author reviewed and
  edited the content as needed and takes full responsibility for the content of the published article.
---

# Osterwalder–Schrader Axioms for the Interacting Universal Somatic Field

## 1 Motivation and Context

The free-field USF was represented in the companion free-field paper by the
massive Gaussian Free Field and thereby inherits OS0–OS4 in the formal model
[@johnson2026usf; @douglas2026osgff; @osterwalder1973]. That result, though fundamental, covers
only the linearised theory. The physical USF includes a Hopfield coupling
$\kappa > 0$ that introduces non-linearity, attractor dynamics, and the
pattern-completion behaviour that constitutes emotional memory [@hopfield1982].

The interacting theory is:

$$
S_\kappa[\phi] = S_0[\phi] + \kappa\,V[\phi]
$$

{{Visualize | motivation-and-context | function-plot:quantum | f="S0 + kappa*V"; S0=1; V=0.6; vary=kappa:0,0.5,1; x=[0,1]; value_at=0; expect_value=1; xlabel="bookkeeping axis"; ylabel="$S_\kappa$"; label=fig:intqft-action-split }} Equation (1) as an action split: the free action is the intercept and the interaction strength tilts the line. The program checked that $\kappa=0$ leaves the free action.


where $S_0$ is the free Euclidean action and $V[\phi]$ is the Hopfield
interaction. In momentum space:

$$
S_0[\phi] = \tfrac{1}{2}\int (p^2 + k^2)|\tilde\phi(p)|^2\,\frac{d^4p}{(2\pi)^4}
$$

{{Visualize | motivation-and-context | function-plot:quantum | f="0.5*(x^2+k^2)*phi^2"; vary=k:0.5,1,2; phi=1; x=[0,5]; value_at=0; expect_value=0.125; xlabel="momentum $p$"; ylabel="free quadratic density"; label=fig:intqft-free-action-density }} The free action density weights modes by $p^2+k^2$; the checked value is the $k=0.5$, $\phi=1$ density at zero momentum.


$$
V[\phi] = -\tfrac{1}{2}\sum_{a,b} W_{ab}\int \phi(x)^a\phi(x)^b\,d^4x
$$

{{Visualize | motivation-and-context | matrix-heatmap:quantum | matrix="[[0,0.4,-0.2,0.3],[0.4,0,0.5,-0.1],[-0.2,0.5,0,0.3],[0.3,-0.1,0.3,0]]"; rows="1,2,3,4"; cols="1,2,3,4" }} The Hopfield weight matrix $W_{ab}$ above, as an illustrative $4\times4$ grid: symmetric, as for the Hopfield networks this paper's interaction is built from. No concrete weights are given for the field-component coupling; the entries are illustrative only.

where $W_{ab}$ is the Hopfield weight matrix and $a, b$ index field
components. For a single-component field and a scalar Hopfield weight $W$,
this reduces to:

$$
V[\phi] = -\tfrac{W}{2}\int \phi(x)^2\,d^4x = -\tfrac{W}{2}\int \frac{|\tilde\phi(p)|^2}{(2\pi)^4}\,d^4p,
$$

{{Visualize | motivation-and-context | function-plot:soma | f="-0.5*W*x^2"; vary=W:0.5,1,2; x=[-2,2]; value_at=1; expect_value=-0.25; xlabel="$\phi$"; ylabel="interaction density"; label=fig:intqft-quadratic-interaction }} The quadratic interaction term contributes a negative density proportional to $W\phi^2$; the program checked the $W=0.5$, $\phi=1$ value.


which is a mass renormalisation: $k^2 \to k^2 - \kappa W$. The multi-component
$V$ above is a quadratic form too ($V[t\phi] = t^2 V[\phi]$ for any number of components):
diagonalising $W$ gives independent free fields of mass$^2$ $k^2 - \kappa\lambda_i$, one per
eigenvalue $\lambda_i$ of $W$, so the multi-component theory is Gaussian as well. Only a
Hopfield lift with higher-order terms (a quartic double well, as in `LimbicTunnel.lean`)
leaves the Gaussian class; whether that lift lies in the constructive universality
class of $\phi^4$ is a proof obligation, not an established result.

---

## 2 Proof Obligations

### 2.1 Obligation 1: Action lower bound (stability)

**Conjecture 1.** For $\kappa$ sufficiently small (below the critical coupling
$\kappa_c = k^2/W_{\max}$ where $W_{\max}$ is the largest eigenvalue of $W$),
the interacting action satisfies:

$$
S_\kappa[\phi] \geq c_\kappa\,\|\phi\|_{H^1}^2 - C_\kappa
$$

for constants $c_\kappa > 0$ and $C_\kappa < \infty$ depending on $\kappa$.

**Proof strategy.** Below $\kappa_c$, the effective mass $k^2 - \kappa W_{\max} > 0$
and the theory is in the Gaussian basin. The lower bound follows from
completing the square in the action. At $\kappa = \kappa_c$ the Gaussian description
ends; with a quartic lift the theory there undergoes a phase transition (spontaneous
symmetry breaking), corresponding in USF terms to the model's attractor transition.

{{Visualize | obligation-1-action-lower-bound-stability | function-plot:quantum | f="sqrt(where(k^2-x*W>0, k^2-x*W, 0))"; k=2; W=1; x=[0,6]; vline="4"; value_at=4; expect_value=0 }} The effective mass $k_\text{eff}=\sqrt{k^2-\kappa W_{\max}}$ against the Hopfield coupling $\kappa$, at illustrative $k=2$, $W_{\max}=1$: it falls to zero exactly at the critical coupling $\kappa_c=k^2/W_{\max}=4$ (checked), the phase transition the text describes; the model's single-vacuum Gaussian description does not extend past this point, shown here as a flat zero.

### 2.2 Obligation 2: Stability of OS3 under perturbation

**Conjecture 2.** If $\mu_0$ satisfies OS3 and $V$ is a polynomial
interaction bounded below (in finite volume, with a cutoff), then the perturbed measure
$d\mu_\kappa \propto e^{-\kappa V[\phi]}\,d\mu_0$ satisfies OS3 for
$\kappa$ in a neighbourhood of 0. For the quadratic $V$ this density does not exist in
infinite volume (Gaussian measures of different mass are mutually singular); there
$\mu_\kappa$ is defined directly as the GFF at $k_\text{eff}$.

**Proof strategy.** This is the core result of the Glimm–Jaffe programme
[@glimm1987quantum, Ch. 8]. For $\phi^4_4$ theory it requires ultraviolet
renormalisation (see §2.3). For the Hopfield-USF as written, the interaction $V$ is
quadratic in single- and multi-component fields alike, and admits a direct spectral
argument (diagonalise $W$); a quartic lift requires the full Glimm–Jaffe machinery.

**Current status.** The quadratic (single-component, $V = -\frac{W}{2}\phi^2$)
case is handled by mass renormalisation: $k_{\text{eff}}^2 = k^2 - \kappa W > 0$.
OS3 holds by the free-field result with $k_{\text{eff}}$. The multi-component quadratic
case follows mode by mode below $\kappa_c = k^2/W_{\max}$ (each eigenmode a GFF of
positive mass), up to formalising the product of independent GFFs.

For a quartic Hopfield lift the proof is *open*.

### 2.3 Obligation 3: Ultraviolet regularisation

The interacting theory requires a UV cutoff $\Lambda$ and renormalisation.
The USF Hopfield coupling introduces a natural scale through the weight matrix
$W$, which in the neural network context is bounded (weights are learned from
data). This suggests a natural UV regularisation:

$$
W_{ab}(p) = W_{ab}^{(0)}\,f_\Lambda(p), \qquad f_\Lambda(p) = e^{-p^2/\Lambda^2}.
$$

{{Visualize | obligation-3-ultraviolet-regularisation | function-plot:quantum | f="exp(-x^2/Lambda^2)"; vary=Lambda:1,2,4; x=[-6,6]; xlabel="momentum $p$"; ylabel="$f_\Lambda(p)$" }} The Gaussian UV regulator $f_\Lambda(p)$ above, at three illustrative cutoffs $\Lambda$: it damps high-momentum modes of the Hopfield weight, and widens towards 1 everywhere as $\Lambda\to\infty$ — the cutoff the text says must be removed to close Obligation 3.

**Obligation 3.** Show that the $\Lambda \to \infty$ limit exists and yields
a well-defined interacting measure satisfying OS3.

**Current status.** *Open.* The Gaussian damping makes each finite-$\Lambda$
measure well-defined by the free-field argument. The limit requires uniform
bounds in $\Lambda$, which in $\phi^4_4$ theory require the full renormalisation
group.

### 2.4 Obligation 4: Thermodynamic limit

**Obligation 4.** Show that the measures on bounded domains $\Lambda_L
\uparrow \mathbb{R}^4$ converge to a well-defined infinite-volume measure.

**Current status.** *Open.* Standard for $\phi^4_2$ (proved); open for
$\phi^4_4$, which is one of the Millennium Prize Problems (Yang–Mills mass gap
is the gauge-theory analogue).

---

## 3 Lean 4 Formalisation Strategy

The formalisation for Obligations 1 and 2 (quadratic Hopfield case) would
extend `USF_OSAxioms.lean` with:

```lean
-- Effective mass after Hopfield coupling (single-component, below κ_c)
noncomputable def kEff (k κ W : ℝ) : ℝ := Real.sqrt (k ^ 2 - κ * W)

-- OS axioms for the single-component interacting USF below critical coupling
theorem below_critical (k κ W : ℝ) (h : κ * W < k ^ 2) :
    haveI : Fact (0 < kEff k κ W) := ⟨Real.sqrt_pos.mpr (by linarith)⟩
    SatisfiesAllOS (μ_GFF 4 (kEff k κ W)) :=
  haveI : Fact (0 < kEff k κ W) := ⟨Real.sqrt_pos.mpr (by linarith)⟩
  gaussianFreeField_satisfies_all_OS_axioms_dim4 _
```

`μ_GFF` takes the dimension first, and the effective mass's positivity is an
instance. This is checked in the programme's Lean model (`TTLib.Papers.P15.below_critical`)
and closes Obligations 1–2 for the single-component case; moving it into
`USF_OSAxioms.lean` is a copy. The quadratic multi-component case needs the
product of independent GFF measures; a quartic lift needs new machinery not yet
available in Lean 4's Mathlib.

---

## 4 Physical Interpretation of the Phase Transition

At $\kappa = \kappa_c = k^2/W_{\max}$, the effective mass vanishes and the
theory is critical. In USF terms this is the *trauma attractor transition*:
below $\kappa_c$ the field is in the Gaussian (healthy) phase with unique
vacuum; at $\kappa_c$ the correlation length diverges. Above $\kappa_c$ the quadratic
action has negative mass$^2$ and is unbounded below: it has no minimum, so no attractor
(`TTLib.Papers.P15.no_attractor`). A trauma basin needs a quartic term that bounds the
action again, such as the double well of `LimbicTunnel.lean`; with it, above $\kappa_c$
the symmetry breaks and the field settles into one of the wells. That lift is the
$\phi^4$ programme of section 5.

This phase structure is an interpretive analogy for clinical phenomenology
within the scale-dependent USF architecture [@johnson2026usf]:

| Phase | $\kappa$ | Field state | Clinical analogue |
|---|---|---|---|
| Healthy | $\kappa < \kappa_c$ | Gaussian, unique vacuum | Flexible emotional regulation |
| Critical | $\kappa = \kappa_c$ | Diverging correlations | Threshold/tipping point |
| Trauma | $\kappa > \kappa_c$ (with a quartic lift) | Broken symmetry, attractor | Trauma fixation, hypervigilance |

---

## Tested Since (December 2026)

The reduction below $\kappa_c$ needs $k_{\mathrm{eff}} > 0$, and so stops at $\kappa_c$. Approaching it, the squared
mass closes linearly, $k^2 - \kappa W = W(\kappa_c - \kappa)$, so the correlation length grows as
$(\kappa_c - \kappa)^{-1/2}$; with damping the memory time diverges as $(\kappa_c - \kappa)^{-1}$ (proved in Lean,
`TTLib.Books.Physics.Critical`). Above $\kappa_c$ the quadratic action has no minimum, so a basin there needs a
quartic term: the critical point becomes the $\phi^4$ theory's, constructed in two and three dimensions and trivial
in four.

## 5 Open Problems and Conclusion

The interacting USF presents a tractable research programme at the interface
of constructive QFT and formal verification:

**Established in the companion free-field paper:** the free-Gaussian USF
representation inherits OS0–OS4 through imported OSforGFF theorems in its
stated Lean 4 formalisation.

**Reduced (this paper):** the single-component Hopfield USF below critical
coupling reduces to a positive effective mass, checked in the programme's Lean
model (`TTLib.Papers.P15.below_critical`); the multi-component quadratic theory reduces
the same way, mode by mode.

**Open:** OS axioms for a quartic Hopfield lift (the one a trauma phase needs) require the full Glimm–Jaffe
programme. This is mathematically hard (analogous to constructive $\phi^4_4$ control) but
physically motivated: it would give a rigorous foundation for the FM-HN
model of emotional dynamics with multiple coupled modes.

**Very long-term:** The gauge-theory analogue — proving OS axioms for a
non-Abelian gauge theory over the USF target space — connects to the
Yang–Mills mass gap problem.

The present paper establishes the *proof programme* and reduces the easiest
case (subcritical, quadratic) to mass renormalisation. Full closure of
the quartic lift is designated the central open problem of the SFT
programme.

---

## References

::: {#refs}
:::
