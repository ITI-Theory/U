---
title: "The Cosmological Constant as the Vacuum Amplitude of the Universal Somatic Field"
subtitle: '$\Lambda \propto \langle\mathrm{tr}\,\Phi\rangle_0^2$ from USF Compactification'
author: "Alistair Johnson"
date: "2026"
lang: en-GB
bibliography: ../../bibliography.bib
csl: ../../apa-7th.csl
abstract: |
  Within the USF compactification model, we derive a candidate expression for
  the cosmological constant $\Lambda$ from the vacuum expectation value
  of the trace of the Universal Somatic Field tensor,
  $\Lambda \propto \langle\mathrm{tr}\,\Phi_{\mu\nu}\rangle_0^2$. The identification avoids the standard
  zero-point-energy approach (which overshoots by $10^{117}$) by treating $\Lambda$
  as a **classical background amplitude** rather than a quantum fluctuation sum.

  Numerical estimate: the required field amplitude $\Phi_0 \approx 1.4\,M_\text{Pl}$
  is a natural Planck-scale compactification value. The leading-order estimate
  gives $\Lambda_\text{USF} \approx H_0^2/c^2 \approx 0.49\,\Lambda_\text{obs}$;
  including the compact-dimension fraction (7 compact / 11 total) refines this to
  $\Lambda_\text{USF} = (21/11)H_0^2/c^2 \approx 0.93\,\Lambda_\text{obs}$. The fraction
  7/11 is a leading-order term, as Boyle's law was before van der Waals: 7.1\% low, which
  against Planck's $0.6847 \pm 0.0073$ is $6.6\sigma$, so it does not fit as it stands; the
  correction (the open $G_2$ moduli geometry of $X_7$) is still to be found. Because
  $H_0$ cancels in the ratio, this is equivalently the dimensionless comparison
  $\Omega_\Lambda = 7/11$ against the observed 0.6847, given the measured $H_0$. The full
  physical cosmological correspondence requires linearised general relativity in Mathlib.
ai-use: |
  During the preparation of this work the author used GitHub Copilot (in Visual Studio Code) in order to draft, edit and check the text, format the citations and check each reference against Crossref, draw the figures from the
  paper's own equations and write and check the Lean 4 formalisation, and Google Search's AI Mode and NotebookLM
  in order to discuss and test the ideas while developing them. After using these tools, the author reviewed and
  edited the content as needed and takes full responsibility for the content of the published article.
---

# The Cosmological Constant Problem — USF Reframing

The standard approach to the cosmological constant computes the zero-point
energy of all quantum fields up to a UV cutoff $k_c$:
$$\rho_\Lambda^\text{ZPE} = \frac{1}{2}\int_0^{k_c}\frac{d^3k}{(2\pi)^3}
  \sqrt{k^2+m^2} \approx \frac{k_c^4}{16\pi^2}$$

{{Visualize | the-cosmological-constant-problem-usf-reframing | function-plot:cosmic | f="x^4/(16*pi^2)"; x=[0,12]; vline="10"; xlabel="UV cutoff $\ell_P k_c$ (Planck units, illustrative)"; ylabel="$\rho_\Lambda^\text{ZPE}$ (Planck units, illustrative)" }} The zero-point-energy integral above grows as the fourth power of the cutoff; the line marks the string-scale cutoff $k_c\approx10/\ell_P$ the text uses, where $\rho_\Lambda^\text{ZPE}$ already overshoots $\Lambda_\text{obs}$ by $10^{117}$. Illustrative Planck units: the real cutoff and vacuum energy span far more orders of magnitude than one axis can show.

For a string-scale cutoff $k_c = \ell_s^{-1} \approx 10/\ell_P$, this gives
$\Lambda_\text{ZPE} \approx 6 \times 10^{64}$ m$^{-2}$, overshooting the observed
value $\Lambda_\text{obs} \approx 1.09 \times 10^{-52}$ m$^{-2}$ by $10^{117}$
[@planck2018cosmology].

The USF reframing abandons this calculation entirely. Instead, we identify $\Lambda$
with the **vacuum field amplitude** at the cosmological scale, not with the
zero-point energy of all modes.

**Definition.** The cosmological somatic field is the restriction of the USF
propagator to its top level ($\sigma = 20$, the observable universe). Rather than
constructing the vacuum state via the standard summation of Simple Harmonic
Oscillator (SHO) decoupling modes — which produces the $10^{117}$ ZPE
catastrophe — the USF defines the vacuum expectation value through
**non-local Green function boundary propagators**. This is mathematically
analogous to the strongly-correlated condensed-matter systems (e.g.
high-temperature superconductors) where non-local Green functions replace
the BCS phonon-SHO approximation. Its stable vacuum state is the regulated
attractor of the 11-dimensional field under cosmological boundary conditions.
The cosmological constant is:
$$\boxed{\Lambda \equiv \frac{k_\text{cosm}^2\,\langle\mathrm{tr}\,\Phi\rangle_0^2}
{M_\text{Pl}^2 c^2}}$$

{{Visualize | the-cosmological-constant-problem-usf-reframing | function-plot:cosmic | f="k^2*x^2"; vary=k:0.5,1,2; x=[0,3]; vline="1.43"; xlabel="vacuum amplitude $\langle\mathrm{tr}\,\Phi\rangle_0/M_\text{Pl}$ (illustrative)"; ylabel="$\Lambda$ (units $M_\text{Pl}=c=1$, illustrative)" }} The defining equation above as a family of curves: $\Lambda$ grows as the square of the vacuum amplitude, at three illustrative values of the cosmic wavenumber $k_\text{cosm}$ (units where $M_\text{Pl}=c=1$); the line marks the paper's own working amplitude, $\Phi_0\approx1.4\,M_\text{Pl}$, derived below.

where $k_\text{cosm} = H_0/c$ is the cosmic wavenumber, $\langle\mathrm{tr}\,\Phi\rangle_0$
is the vacuum amplitude of the somatic tensor trace, and $M_\text{Pl}^2 = \hbar c/G$.

---

# Numerical Estimate

## Required vacuum amplitude

From the Friedmann equation:
$$\Lambda_\text{obs} = \frac{3\Omega_\Lambda H_0^2}{c^2}
  \approx 1.09\times10^{-52}\,\text{m}^{-2} \quad (\Omega_\Lambda = 0.6847,\;
  H_0 = 67.36\;\text{km/s/Mpc})$$

{{Visualize | required-vacuum-amplitude | function-plot:cosmic | f="3*5.30e-53*x"; x=[0.55,0.85]; value_at=0.6847; expect_value=1.09e-52; xlabel="dark-energy density parameter $\Omega_\Lambda$"; ylabel="$\Lambda_\text{obs}$ (m$^{-2}$)" }} The Friedmann relation above, linear in $\Omega_\Lambda$ at the stated $H_0=67.36$ km/s/Mpc; the program checked that the measured $\Omega_\Lambda=0.6847$ gives $\Lambda_\text{obs}\approx1.09\times10^{-52}$ m$^{-2}$.

Setting $\Lambda_\text{USF} = \Lambda_\text{obs}$ and solving for $\Phi_0$:
$$\Phi_0 = \sqrt{\frac{\Lambda_\text{obs}\,M_\text{Pl}^2 c^2}{k_\text{cosm}^2}}
  \approx 8.9\times10^{34}\;\text{m}^{-1}$$

{{Visualize | required-vacuum-amplitude | log-scale:cosmic | items="required $\Phi_0$=8.9e34, inverse Planck length $\ell_P^{-1}$=6.19e34"; range=[34,35]; unit="m$^{-1}$" }} The raw vacuum amplitude from the equation on a log scale beside the inverse Planck length. The figure shows why the paper calls the required value Planck-scale rather than a tiny tuned amplitude.

In Planck units:
$$\ell_P\,\Phi_0 \approx 8.9\times10^{34}\times 1.616\times10^{-35} \approx 1.43
  = \sqrt{3\,\Omega_\Lambda}$$

{{Visualize | required-vacuum-amplitude | function-plot:cosmic | f="sqrt(3*x)"; x=[0,1]; value_at=0.6847; expect_value=1.43; expect_tol=0.003; xlabel="dark-energy density parameter $\Omega_\Lambda$"; ylabel="$\ell_P\,\Phi_0$ (Planck units)" }} The dimensionless amplitude $\ell_P\Phi_0=\sqrt{3\Omega_\Lambda}$ above: at the measured $\Omega_\Lambda=0.6847$ (checked) it is order-of-magnitude unity, $\approx1.43$ — the natural Planck-scale value the paper's compactification argument predicts.

**This is order-of-magnitude unity.** The required vacuum amplitude is approximately
$1.4\,M_\text{Pl}$ — a natural Planck-scale value at the compactification boundary.

## Derivation of $\Phi_0 \sim M_\text{Pl}$ from compactification

The USF is a tensor field on $M_{11} = M_4 \times X_7$, following the
eleven-dimensional compactification setting of M-theory [@witten1995] and its
manifold-with-boundary extension [@horava1996]. The USF scale architecture and
Zoom Operator are developed in [@johnson2026usf]. At the Planck scale
($\sigma = 0$), the field amplitude is set by the compactification scale:
$$\Phi_0^{(\sigma=0)} \sim \ell_P^{-1} = M_\text{Pl}/(\hbar c)$$

{{Visualize | derivation-of-phi_0-sim-m_textpl-from-compactification | log-scale:cosmic | items="inverse Planck length=6.19e34, required amplitude=8.9e34"; range=[34,35]; unit="m^{-1}" }} The compactification-scale estimate in the equation as a logarithmic scale: both the inverse Planck length and the required amplitude are order $10^{35}\,\mathrm{m}^{-1}$. The comparison is dimensional bookkeeping, not an independent measurement.

The Zoom Operator $\Lambda_Z:\sigma\mapsto k(\sigma)$ (written $\Lambda$ in the
zoom papers; subscripted here to keep it apart from the cosmological constant)
acts on the field by
the geometric RG flow (kernel-checked in `RenormalisationGroup.lean` as
`geometricFlow_waveEquation`):
$$k(\sigma) = k_0\,/\,\Lambda_Z^\sigma$$

{{Visualize | derivation-of-phi_0-sim-m_textpl-from-compactification | function-plot:cosmic | f="10^(-3.0465*x)"; x=[0,20]; logy=true; value_at=20; expect_value=10^(-60.93); expect_tol=0.01; xlabel="zoom step $\sigma$"; ylabel="$k(\sigma)/k_0$" }} The zoom relation above over the {{Val steps | form=word}} steps from the Planck scale to the top level: each step of $\Lambda_Z=10^{3.047}$ (stated below) divides the wavenumber by the same factor, and the program checked that after {{Val steps}} steps it has fallen by the stated 60.93 decades.

where $\Lambda_Z$ is the scale factor of the zoom step. At the top level, $\sigma=20$:
$$k_{20} = k_P / \Lambda_Z^{20} = H_0/c$$

{{Visualize | derivation-of-phi_0-sim-m_textpl-from-compactification | log-scale:cosmic | items="Planck wavenumber $k_P$=6.19e34, Hubble wavenumber $H_0/c$=7.28e-27"; range=[-27,35]; unit="m$^{-1}$" }} The endpoint relation in the equation spans about 61 decades, from the Planck wavenumber to the Hubble wavenumber. This is the same scale gap that the {{Val steps | form=word}} zoom steps bridge.

The **field amplitude** transforms under the zoom as:
$$\Phi_0^{(\sigma)} = \Phi_0^{(0)} \cdot (k_\sigma/k_0)^{\Delta_\Phi}$$

{{Visualize | derivation-of-phi_0-sim-m_textpl-from-compactification | function-plot:cosmic | f="x^Delta"; vary=Delta:0,0.5,1; x=[0.001,1]; logx=true; logy=true; xlabel="$k_\sigma/k_0$"; ylabel="$\Phi_0^{(\sigma)}/\Phi_0^{(0)}$" }} The scaling law in the equation for three illustrative scaling dimensions. The $\Delta_\Phi=0$ curve is flat, matching the classical-background assumption used next.

where $\Delta_\Phi = 1$ (canonical dimension of a scalar field). But $\Phi$ here is
a background field (classical condensate), not a quantum fluctuation — its
vacuum value is pinned to the attractor of the regulated calm state. At the
cosmological scale, the regulated calm attractor has:
$$\Phi_0^{(19)} \sim \Phi_0^{(0)} \cdot (H_0/k_P)^0 = \Phi_0^{(0)}$$

{{Visualize | derivation-of-phi_0-sim-m_textpl-from-compactification | function-plot:cosmic | f="1"; x=[0,19]; xlabel="zoom step $\sigma$"; ylabel="$\Phi_0^{(\sigma)}/\Phi_0^{(0)}$" }} With exponent zero, the background amplitude stays constant across the zoom steps. The flat line is the visual content of $(H_0/k_P)^0=1$.

(the classical background amplitude does **not** scale with the quantum
fluctuation dimension — it is set by the boundary condition at the compactification
surface). Hence $\Phi_0 \sim M_\text{Pl}$ at all scales, and the cosmological
constant is:
$$\Lambda_\text{USF} \sim k_\text{cosm}^2\cdot M_\text{Pl}^2 / M_\text{Pl}^2 = k_\text{cosm}^2 = H_0^2/c^2$$

{{Visualize | derivation-of-phi_0-sim-m_textpl-from-compactification | function-plot:cosmic | f="x^2"; x=[0,2]; value_at=1; expect_value=1; xlabel="relative cosmic wavenumber $k_\text{cosm}/k_0$"; ylabel="relative $\Lambda_\text{USF}$" }} After the Planck factors cancel, the estimate is quadratic in the cosmic wavenumber. The program checked the normalised point $k_\text{cosm}/k_0=1 \mapsto \Lambda/\Lambda_0=1$.

**What is input and what is predicted.** The numbers below use the measured
$H_0$, and $k_\text{cosm} = H_0/c$ enters through the zoom: {{Val steps | form=word}} steps of
$10^{3.047}$ span $\log_{10}(k_P c/H_0) = 60.93$ decades, so unless the zoom step
is fixed independently of $H_0$, $k_\text{cosm}$ is an input. $H_0$ then cancels
in $\Lambda_\text{USF}/\Lambda_\text{obs}$: the quantitative content of this paper
is the dimensionless prediction $\Omega_\Lambda = 7/11$ given the measured $H_0$,
not an independent value of $\Lambda$. A derivation of the zoom step that does not
use $H_0$ would turn this consistency check into a prediction of $H_0$.

## Preliminary first-order estimate

$$\Lambda_\text{USF}^\text{(1)} = H_0^2/c^2 \approx 5.30\times10^{-53}\,\text{m}^{-2}$$

{{Visualize | preliminary-first-order-estimate | function-plot:cosmic | f="5.30e-53*x^2"; x=[0.8,1.2]; value_at=1; expect_value=5.30e-53; xlabel="$H_0/H_0^\text{obs}$"; ylabel="$\Lambda_\text{USF}^{(1)}$ (m$^{-2}$)" }} The first-order estimate above, $\Lambda_\text{USF}^{(1)}=H_0^2/c^2$, as a function of the Hubble constant relative to its measured value; the program checked the stated $5.30\times10^{-53}$ m$^{-2}$ at $H_0=H_0^\text{obs}$. The quadratic rise is the same sensitivity to $H_0$ at issue in the Hubble-tension literature.

$$\frac{\Lambda_\text{USF}^\text{(1)}}{\Lambda_\text{obs}} = \frac{1}{3\Omega_\Lambda} \approx 0.49$$

{{Visualize | preliminary-first-order-estimate | function-plot:cosmic | f="1/(3*x)"; x=[0.55,0.85]; value_at=0.6847; expect_value=0.49; expect_tol=0.01; xlabel="dark-energy density parameter $\Omega_\Lambda$"; ylabel="$\Lambda_\text{USF}^{(1)}/\Lambda_\text{obs}$" }} The ratio above: the unrefined first-order estimate captures only $1/(3\Omega_\Lambda)$ of the observed value; the program checked that at the measured $\Omega_\Lambda$ this is the stated 49%, the shortfall the compact-dimension fraction resolves next.

This unrefined calculation captures 49\% of the observed value. The factor
$3\Omega_\Lambda \approx 2.05$ is resolved in \S2.4 by compact-dimension
counting, bringing the estimate to 93\%.

## Dark energy fraction from compact-dimension counting

The factor $3\Omega_\Lambda$ has a natural 11D interpretation. Of the 11
total dimensions:

- **7 compact** ($X_7$): vacuum energy cannot propagate in 4D; it
  contributes entirely to the 4D cosmological constant.
- **4 non-compact** ($M_4$): vacuum fluctuations distribute across
  matter, radiation, and curvature.

The leading-order vacuum energy partition fraction is:
$$\Omega_\text{vac}^\text{USF} = \frac{N_\text{compact}}{N_\text{total}} = \frac{7}{11} \approx 0.6364$$

{{Visualize | dark-energy-fraction-from-compact-dimension-counting | type-decomposition:cosmic | whole="$\mathcal{M}_{11}$"; parts="compact $X_7$=7, non-compact $M_4$=4"; row_label="vacuum energy"; expect_total=11 }} The dimension count behind $\Omega_\text{vac}^\text{USF}=N_\text{compact}/N_\text{total}$: of the eleven total dimensions, seven are compact and four are not; the program checked that they add to 11. The compact fraction, 7/11, is the dark-energy fraction the next two equations use.

The complementary non-compact spatial-sector accounting is developed in the
companion dark-matter analysis [@johnson2026darkmatter].

**Origin of the factor of 3.** The standard definition of critical density,
$\rho_\text{crit} = 3H^2/(8\pi G)$, introduces a factor of 3 relative to bare
energy densities. The cosmological constant inherits this factor:
$\Lambda = 8\pi G \rho_\Lambda / c^2 = 3\Omega_\Lambda H_0^2/c^2$.
With $\rho_\Lambda = (7/11)\rho_\text{vac}$ and the assumption that the total
vacuum energy equals the critical density of a flat universe,
$\rho_\text{vac} = \rho_\text{crit} = 3H_0^2/(8\pi G)$, the factor of 3 from the
Friedmann normalisation appears directly:
$$\Lambda_\text{USF} = 3 \times \frac{7}{11} \times \frac{H_0^2}{c^2}
  = \frac{21}{11}\,\frac{H_0^2}{c^2} \approx 1.01\times10^{-52}\;\text{m}^{-2}$$

{{Visualize | dark-energy-fraction-from-compact-dimension-counting | function-plot:cosmic | f="3*(x/11)*5.30e-53"; x=[0,11]; value_at=7; expect_value=1.01e-52; expect_tol=0.003; xlabel="compact dimensions $N_\text{compact}$ (out of 11)"; ylabel="$\Lambda_\text{USF}$ (m$^{-2}$)" }} The refined estimate above as a function of the assumed compact-dimension count: the program checked that the paper's own count, 7 of 11, gives the stated $1.01\times10^{-52}$ m$^{-2}$ — the Friedmann factor of 3, times the compact fraction, times $H_0^2/c^2$.

$$\frac{\Lambda_\text{USF}}{\Lambda_\text{obs}} = \frac{7/11}{\Omega_\Lambda}
  = \frac{0.6364}{0.6847} = 0.929 \approx 0.93 \quad (93\%\text{ of observed})$$

{{Visualize | dark-energy-fraction-from-compact-dimension-counting | function-plot:cosmic | f="(7/11)/x"; x=[0.55,0.85]; value_at=0.6847; expect_value=0.929; xlabel="dark-energy density parameter $\Omega_\Lambda$"; ylabel="$\Lambda_\text{USF}/\Lambda_\text{obs}$" }} The refined ratio above, $(7/11)/\Omega_\Lambda$: the program checked that at the measured $\Omega_\Lambda=0.6847$ it is the stated 0.929, 93\% of the observed value — up from 49\% before the compact-dimension correction.

This uses the exact Planck 2018 TT,TE,EE+lowE+lensing baseline and is 7.1\% low. Against
Planck's uncertainty ($0.6847 \pm 0.0073$) that is $6.6\sigma$: the leading-order count misses the
measurement; it does not agree with it within errors.

The 7.1\% discrepancy is assigned here to an open compactification-geometry
correction: the actual metric data on $X_7$ may depart from simple
dimension-counting by $\sim 7\%$, consistent with possible
$\mathcal{O}(\alpha')$ corrections in string compactifications.
It is not a computed correction, and no Lean statement carries it yet: the open axiom
`calabi_yau_rg_coefficients` asserts a rigid attractor and scale factors above 1, nothing
about the size of a correction.

**Note on $\Omega_\Lambda(t)$.** The parameter
$\Omega_\Lambda(t) = \rho_\Lambda/\rho_\text{crit}(t)$ is time-dependent.
The ratio 7/11 is the constant topological partition of vacuum energy,
not the dynamic density ratio. Comparing 7/11 with the current
$\Omega_\Lambda^\text{obs} = 0.6847$ is an empirical test, and at 7.1\% ($6.6\sigma$) the
leading-order count misses it: $\rho_\Lambda$ is constant while $\rho_\text{crit}(t)$ varies.

---

# Formal Status

## Lean 4 formalisation mapping

The structural claims of this paper are formalised in
`paper/proofs/CosmologicalConstant.lean` and `UniversalSomaticField.lean`,
using Lean 4 [@leanprover2021]:

| Statement | Lean name | Status |
|---|---|---|
| 7/11 vacuum partition | `omega_lambda_fraction` | **proved** (`norm_num`) |
| Planck 2018 discrepancy bound | `omega_lambda_discrepancy_small` | **proved for exact Planck 2018 values** (`norm_num`) |
| Positive vacuum amplitude witness | `cosmological_constant_identification` | **proved weak form** (`∃ Phi0 > 0`) |
| $\Lambda$ exists at scale 19 | `cosmological_correspondence` | **proved weak form** (field-equation inhabitance) |
| Geometric RG flow consistency | `geometricFlow_waveEquation` | **proved** |
| Calabi-Yau moduli coefficients | `calabi_yau_rg_coefficients` | axiom in `RenormalisationGroup.lean` |
| Universe satisfies 11D structure | `universe_is_11D_organism` | definition |
| $w = -1$ equation of state | `usf_equation_of_state` | type-level placeholder: states only that some $w = -1$ and some constant function with value 7/11 exist; the physics ($w = -1$ for the USF condensate) is not formalised |

## Remaining proof obligations

1. **Linearised GR in Mathlib.** The equation
   $\Box h_{\mu\nu} = -16\pi G T_{\mu\nu}$ needs to be formalised. Mathlib's
   differential geometry infrastructure (`Manifold`, `MetricSpace`) is
   approaching readiness; the linearised GR result is on the Mathlib roadmap.

2. **Moduli geometry coefficients.** The factor $3\Omega_\Lambda \approx 2.05$
   requires computing the projection of the 11D USF onto $M_4$ through the
   Calabi-Yau fibre. The open axiom `calabi_yau_rg_coefficients` names this step
   but does not yet state it (it asserts a rigid attractor and scale factors above 1).

3. **Renormalisation and propagator finiteness.** The USF 1-loop effective
   action needs to be shown UV-finite at the compactification cutoff
   $k_c = \ell_s^{-1}$. Because the framework replaces standard SHO mode-sums
   with non-local Green function propagators, UV-finiteness is naturally
   enforced via boundary-condition regulation rather than counter-term
  subtraction. For the free field, the current repository applies imported
  OSforGFF/Osterwalder--Schrader structure to the Gaussian free-field model
  [@osterwalder1973]. Extending this to a USF interaction and deriving
  UV-finiteness from it is the open programme of *Osterwalder–Schrader Axioms
  for the Interacting Universal Somatic Field*.

---

# Discussion

## Why this avoids the cosmological constant problem

The standard problem arises from computing $\rho_\Lambda = \frac{1}{2}\int
\omega_k\,d^3k/(2\pi)^3$ — the sum of zero-point energies of all modes up to
the cutoff. This requires fine-tuning $\rho_\Lambda$ to $\sim 10^{-123}$ of
its natural value.

The USF approach does not sum vacuum fluctuations. Instead, $\Lambda$ is the
trace of a **classical background condensate** — the somatic field in its
regulated calm vacuum state. The value of this condensate is fixed by the
boundary condition at the Planck compactification scale, which gives
$\Phi_0 \sim M_\text{Pl}$, and the cosmological frequency $k_\text{cosm} = H_0/c$
sets the scale of the result.

As an image (`interpretive`): the cosmological constant is the steady
background amplitude of the somatic field of the empty universe, the
11-dimensional field at Hubble frequency. It is not zero (the universe is not
truly empty — the somatic field has a non-zero vacuum) and it is not large
(the amplitude is Planck-scale but the frequency is Hubble-scale).

## The factor $3\Omega_\Lambda$

The first-order factor $\sim 2$ ($3\Omega_\Lambda \approx 2.05$) is accounted for
in \S2.4 up to the remaining 7.1\%. In the USF framework:

- The factor of 3 is the Friedmann normalisation of the critical density,
  $\rho_\text{crit} = 3H^2/(8\pi G)$ (\S2.4), under the assumption that the
  vacuum energy equals the critical density.
- $\Omega_\Lambda \approx 0.6847$ is the fraction of critical density in the
  cosmological constant. In the USF, this corresponds to the fraction of the
  somatic field vacuum energy that couples to the 4D metric (the rest couples
  to the compact dimensions and is not observable as $\Lambda$).

A precise derivation requires the $G_2$ moduli metric of $X_7$ (open), which determines
how the 11D energy density projects onto $M_4$.

## Testable predictions and current observational status

**Equation of state (w = −1 exactly).** A classical background condensate in
its regulated vacuum has $w = p/\rho = -1$ — de Sitter expansion, no phantom
energy. Any detection of $w \neq -1$ would **falsify this paper's claim** that
$\Lambda$ is a classical USF condensate; it would require either a dynamical
(quintessence) field or a modification to the USF framework at Scale 19–20.

*Current status (DESI DR2, arXiv:2503.14738 [@desi2025dr2]):* With a time-varying equation of
state ($w_0$, $w_a$), DESI BAO combined with the CMB prefer $w_0 > -1$ and $w_a < 0$, and DESI
report $\Lambda$CDM (this paper's $w = -1$) disfavoured at:

| Dataset combination | $w_0$ | $w_a$ | $\Lambda$CDM disfavoured at |
|---|---|---|---|
| DESI + CMB | — | — | $3.1\sigma$ |
| DESI + CMB + Pantheon+ | $-0.838\pm0.055$ | $-0.62^{+0.22}_{-0.19}$ | $2.8\sigma$ |
| DESI + CMB + Union3 | $-0.667\pm0.088$ | $-1.09^{+0.31}_{-0.27}$ | $3.8\sigma$ |
| DESI + CMB + DESY5 | $-0.752\pm0.057$ | $-0.86^{+0.23}_{-0.20}$ | $4.2\sigma$ |

DESI BAO alone are consistent with flat $\Lambda$CDM, as they were in the first release
[@desi2024vi], where a constant $w$ fitted to BAO alone gave $w = -0.99^{+0.15}_{-0.13}$. The
preference for evolving dark energy depends on the supernova sample and on the CMB data used;
no combination reaches $5\sigma$, and DESI name an unknown systematic in one or more datasets
as the alternative.

**Current verdict:** The USF predicts $w = -1$ exactly. It is consistent with DESI BAO alone,
and in tension, at $2.8$–$4.2\sigma$, with DESI combined with the CMB and supernovae. If that
preference reaches $5\sigma$ in independent data (Euclid, DESI's final release), this
cosmological-constant model is falsified. This is one of the most important live tests of the
proposal. (Corrected in this version: the earlier table mixed values from DESI's first release
with a Pantheon+ entry, $w_0 = -0.990$, that DESI does not report, and concluded consistency
with Pantheon+.)

**Null variation of Λ with redshift.** The USF condensate amplitude is fixed
by the Planck-scale boundary condition at $\sigma = 0$ and does not evolve
with redshift. The prediction is that $\Lambda$ (equivalently $\rho_\Lambda$)
is constant, so the dark-energy equation of state is $w = -1$; the density
parameter $\Omega_\Lambda(z) = \rho_\Lambda/\rho_\text{crit}(z)$ still evolves
because $\rho_\text{crit}$ does. This is testable to better than 1\% by Stage
IV surveys. Any detection of $d\rho_\Lambda/dz \neq 0$ would similarly falsify
the condensate picture.

**Scope of falsification.** The predictions test the Scale 19–20 (cosmological)
limit of the USF. If they fail, the USF framework at clinical, biological, and
quantum scales (Scales 5–8, as tested by QUANT-EXP-1 and the benchmark suite)
remains unaffected. The falsification is specific to the claim that the
cosmological constant is a USF condensate; it does not extend to the
Osterwalder–Schrader axiom verification, the swarm coordination theorem, or
the FM-HN correspondence principle.

---

# Tested Since (December 2026)

The Physics book registered tests of this paper's numbers before deciding them in Lean (`TTLib.Books.Physics`,
`SkyJudge`, `ZoomJudge`):

- **$\Omega_\Lambda = 7/11$ against newer data.** Below $1 - \Omega_m$ by 7.4$\sigma$ for ACT DR6 with Planck's
  spectra (P-ACT) and by 16.9$\sigma$ for DESI DR2 BAO with the CMB, as against 6.6$\sigma$ for Planck 2018. The
  correction this paper leaves open is the whole of the agreement.
- **$w = -1$.** DESI DR2 prefers dark energy that evolves at 3.1$\sigma$ (with the CMB), 2.8, 3.8 and 4.2$\sigma$
  (with the three supernova samples). This paper's falsifier, 5$\sigma$, is not met; three of the four pass
  3$\sigma$.
- **The zoom's equal steps.** Held to the lengths of the dial's own levels (TTLib), the ladder
  $\log_{10} L(\sigma) = -34.79 + 3.0465\,\sigma$ fits four of the {{Val levels}} levels within two decades: the two ends, which
  it fits by construction, the string boundary and the compact objects. The levels' lengths rise at 2.69 decades a
  step, 11.6% below the ladder's, unevenly: seventeen decades in the one step from the string boundary to the nucleus.
  A ladder of equal steps between fixed ends has its step fixed by the ends, so the step carries nothing beyond
  $H_0$. The repair is a step that depends on the level, a flow with a beta function (`ZoomJudge`).

# Conclusion

The cosmological constant is the vacuum expectation value of the somatic tensor
trace, $\Lambda = k_\text{cosm}^2\,\Phi_0^2/M_\text{Pl}^2$, where $\Phi_0 \approx
1.4\,M_\text{Pl}$ is a natural Planck-scale background amplitude of the 11D
somatic field. With $\Phi_0 = M_\text{Pl}$ this gives $\Lambda_\text{USF} \approx H_0^2/c^2$,
within a factor of 2 of $\Lambda_\text{obs}$; the compact-dimension fraction
accounts for that factor up to 7.1\%.

The derivation sidesteps the fine-tuning problem: $\Lambda$ is not
the sum of vacuum fluctuations but the amplitude of a compactification-scale
classical condensate. The compact-dimension fraction $7/11$ brings the
estimate to 93\% of $\Lambda_\text{obs}$. Since $H_0$ cancels, this is the prediction
$\Omega_\Lambda = 7/11$ given the measured $H_0$: a leading-order term, $6.6\sigma$ below
Planck's value as it stands, its correction (the open $G_2$ moduli) still to be found.
One candidate correction is registered in advance by the method (P3's row COID-COSMO-2, a reading proposed in the AI-assisted analysis, not by the author): the flat closure, which moves the budget's missing $1/22$ to dark energy, gives $\Omega_\Lambda = 15/22 \approx 0.682$, within $0.4\sigma$ of Planck; but a grid of 22nds comes that close to any value about 13 per cent of the time, so the next surveys decide.

The primary remaining formal obligation is linearised GR in Mathlib.

$$\boxed{\Lambda_\text{USF} = \frac{21}{11}\,\frac{H_0^2}{c^2}
  \approx 1.01\times10^{-52}\;\text{m}^{-2}
  \quad\text{vs}\quad
  \Lambda_\text{obs} \approx 1.09\times10^{-52}\;\text{m}^{-2} \;(7.1\%\text{ low})}$$

{{Visualize | conclusion | data-points:cosmic | points="1:1.01e-52,2:1.09e-52"; names="USF, observed"; fit=none; expect_n=2; xlabel="comparison"; ylabel="$\Lambda$ (m$^{-2}$)" }} The final cosmological-constant comparison as two points: the USF estimate is slightly below the observed value. The program checked that the figure contains the two stated numbers.

---

# References
