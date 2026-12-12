---
title: "Dark Matter as the Spatial Vacuum of the Universal Somatic Field: Ω_DM = 3/11"
subtitle: "Non-Compact Dimensional Vacuum Energy as the Origin of Dark Matter"
author: "Alistair Johnson"
date: "2026"
lang: en-GB
bibliography: ../../bibliography.bib
csl: ../../apa-7th.csl
abstract: |
  We propose identifying dark matter with the vacuum expectation value of the
  Universal Somatic Field (USF) restricted to the three non-compact spatial dimensions
  of the M-theory compactification $M_{11} = \mathbb{R}_t \times M_3 \times X_7$.
  The leading-order prediction from dimensional counting is:
  $$\Omega_\text{DM}^\text{USF} = \frac{N_\text{spatial}}{N_\text{total}}
    = \frac{3}{11} \approx 0.2727$$
  compared with the Planck 2018 TT,TE,EE+lowE+lensing value
  $\Omega_\text{DM}^\text{obs} = 0.2645$ — a **3.1\% high discrepancy**.
  The physical mechanism is distinct from particle dark
  matter models: the spatial vacuum block of $\Phi_{ij}$ couples to the 4D
  Einstein equations but carries no Standard Model gauge charges (EM, weak, or
  strong), because gauge fields are localised on the compact sector $X_7$. It
  is modelled as clustering gravitationally (w = 0) while the compact-sector
  vacuum gives the cosmological constant (w = -1). Together with the companion
  cosmological-constant model's result
  $\Omega_\Lambda = 7/11$, dimensional counting from the 11D USF accounts
  for 91\% of today's energy budget (dark energy and dark matter), 95\% with
  the auxiliary baryon fraction. The partition is compared with today's values;
  why it should hold at the present epoch is an open question.
ai-use: |
  During the preparation of this work the author used GitHub Copilot (in Visual Studio Code) in order to draft, edit and check the text, format the citations and check each reference against Crossref, draw the figures from the
  paper's own equations and write and check the Lean 4 formalisation, and Google Search's AI Mode and NotebookLM
  in order to discuss and test the ideas while developing them. After using these tools, the author reviewed and
  edited the content as needed and takes full responsibility for the content of the published article.
---

# The Dark Matter Problem — USF Perspective

The dark matter problem is observationally well established: gravitational
lensing, rotation curves, CMB angular power spectra, and large-scale structure
formation all require $\sim 27\%$ of the cosmic energy budget to be in a
cold, pressureless, electromagnetically neutral component
[@planck2018cosmology]. Despite decades of dedicated searches (LHC, direct
detection experiments, indirect astrophysical searches), no Standard Model
particle or its extension has been detected with the required properties.

The standard particle dark matter paradigm postulates a new particle species
(WIMP, axion, sterile neutrino, etc.) added to the Standard Model with
tuned couplings. The USF framework offers a structurally different
resolution: **dark matter is not a new particle but the vacuum field energy
of the three non-compact spatial dimensions of the M-theory compactification**.

This paper is the direct companion to *The Cosmological Constant as the Vacuum
Amplitude of the Universal Somatic Field* [@johnson2026cosconst], which
identifies the cosmological constant $\Lambda$ with the vacuum energy of the
seven compact dimensions. The complete dimensional partition of the 11D USF
gives:

- **7 compact** ($X_7$): proposed cosmological-constant sector.
- **3 spatial non-compact** ($M_3$): dark matter — **this paper**.
- **1 temporal** ($\mathbb{R}_t$): baryonic matter — auxiliary claim, §4.

{{Visualize | the-dark-matter-problem-usf-perspective | type-decomposition:cosmic | whole="$M_{11}$"; parts="compact $\Omega_\Lambda$=7, spatial $\Omega_\text{DM}$=3, time sector=1"; expect_total=11 }} The leading dimensional bookkeeping behind the abstract's $3/11$ claim: seven compact directions, three non-compact spatial directions, and one temporal direction. The program checked that the parts add to the eleven-dimensional total; assigning the three-direction block to dark matter is the model assumption, not an observation.

---

# The Dimensional Partition and Leading-Order Prediction

## Review: USF on $M_{11} = \mathbb{R}_t \times M_3 \times X_7$

The Universal Somatic Field is a symmetric tensor field
$\Phi_{MN}$ on the 11-dimensional spacetime
$M_{11} = \mathbb{R}_t \times M_3 \times X_7$,
where $M_3$ is the three non-compact spatial dimensions and $X_7$ is a
compact seven-manifold whose $G_2$-holonomy interpretation remains an open
physical/geometric hypothesis. This is the same dimensional compact-sector
structure used throughout the USF programme
[@johnson2026usf; @johnson2026cosconst].

The total vacuum energy is $\rho_\text{vac} = k^2_\text{cosm}\,\Phi_0^2/M_\text{Pl}^2$,
distributed among the {{Val dimensions}} dimensions by the block decomposition of $\Phi_{MN}$:
$$\Phi_{MN} = \begin{pmatrix}
  \Phi_{00} & \Phi_{0i} & \Phi_{0a} \\
  \Phi_{i0} & \Phi_{ij} & \Phi_{ia} \\
  \Phi_{a0} & \Phi_{ai} & \Phi_{ab}
\end{pmatrix}$$

{{Visualize | review-usf-on-m_11-mathbbr_t-times-m_3-times-x_7 | type-decomposition:cosmic | whole="$\Phi_{MN}$ (the 11x11 vacuum block)"; parts="time $\Phi_{00}$=1, spatial $\Phi_{ij}$=3, compact $\Phi_{ab}$=7"; expect_total=11 }} The diagonal blocks of the matrix above, the ones that dominate the vacuum energy: one time direction, three non-compact spatial directions, seven compact directions. The program checked that they add to the full 11 dimensions of $M_{11}$.

where $\mu=0$ is the time index, $i,j \in \{1,2,3\}$ are spatial indices, and
$a,b \in \{4,\ldots,10\}$ are compact indices.

To leading order, the off-diagonal blocks (spatial-compact, time-compact,
time-spatial) contribute subdominantly; the diagonal blocks dominate the
vacuum energy budget. The time component $\Phi_{00}$ represents a
one-dimensional boundary in the compactification: it decomposes into
forward-propagating (particle) and backward-propagating (antiparticle) modes;
the net baryonic contribution inherits only the forward-propagating half
(see §4.1 for the full argument). The leading-order partition is therefore:
$$\Omega_\Lambda : \Omega_\text{DM} : \Omega_b \;\approx\;
  N_\text{compact} : N_\text{spatial} : N_\text{time}/2
  \;=\; 7 : 3 : 1/2$$

{{Visualize | review-usf-on-m_11-mathbbr_t-times-m_3-times-x_7 | type-decomposition:cosmic | whole="predicted energy-budget ratio"; parts="dark energy $\Omega_\Lambda$=7, dark matter $\Omega_\text{DM}$=3, baryons $\Omega_b$=0.5" }} The leading-order ratio above as a picture: the same 7:3:1/2 split of dimensional counting, now read as the relative sizes of the three energy-budget sectors it predicts.

## The spatial block identifies as dark matter

The dark matter prediction follows from the spatial block $\langle\Phi_{ij}\rangle_0$:
$$\Omega_\text{DM}^\text{USF} = \frac{N_\text{spatial}}{N_\text{total}}
  = \frac{3}{11} \approx 0.2727$$

{{Visualize | the-spatial-block-identifies-as-dark-matter | type-decomposition:cosmic | whole="$M_{11}$"; parts="spatial dark-matter block=3, remaining dimensions=8"; expect_total=11 }} The dark-matter fraction in the equation as a dimensional split: three spatial directions out of eleven are assigned to the spatial vacuum block. The program checked the total dimension count is 11.

## Numerical predictions

All three leading-order predictions from dimensional counting:

| Sector | USF fraction | Prediction | Observed (Planck 2018 TT,TE,EE+lowE+lensing) | Discrepancy |
|---|---|---|---|---|
| Dark energy ($\Lambda$) | $7/11$ | 0.6364 | 0.6847 | 7.1\% low |
| **Dark matter** | $3/11$ | **0.2727** | **0.2645** | **3.1\% high** |
| Baryons | $(1/11)/2$ | 0.0455 | 0.0493 | 7.8\% low |

The three largest components of the cosmic energy budget are each predicted
to within a single-digit percentage from a single integer decomposition
(7, 3, 1) of 11 spacetime dimensions. The $G_2$ moduli geometry of $X_7$ (open)
would introduce corrections of order $\mathcal{O}(\alpha')$ to each sector,
as proposed for the $\Lambda$ sector in the companion paper.

---

# Physical Mechanism: Why Spatial Vacuum $\Rightarrow$ Dark Matter

## The USF tensor decomposition

The vacuum expectation value $\langle\Phi_{MN}\rangle_0$ decomposes into
three geometrically distinct contributions in $M_{11}$. Each block has a
well-defined 4D interpretation under the Kaluza-Klein reduction:

**Compact block** $\langle\Phi_{ab}\rangle_0$: The vacuum energy in the
7 compact directions cannot propagate in 4D; it contributes equally to all
4D directions as a constant background. Under KK reduction, this appears as
the 4D cosmological constant $\Lambda$ with equation of state $w = -1$. This
is the proposed mechanism in the companion cosmological-constant paper
[@johnson2026cosconst].

**Spatial block** $\langle\Phi_{ij}\rangle_0$: The vacuum energy in the
3 non-compact spatial directions propagates in 4D Minkowski space. Under
Kaluza-Klein reduction (§3.4), the spatial block does not project onto the
massless zero mode; instead it yields a 4D field with mass
$m_\phi \sim M_\text{Pl}$. At all cosmological epochs this field is
completely non-relativistic — $E_\text{cosm}/m_\phi c^2 \sim 10^{-60}$ —
so $w = p/\rho \approx \langle v^2\rangle/3c^2 \approx 0$.

**Time block** $\langle\Phi_{00}\rangle_0$: The vacuum energy along the
time dimension creates the matter-generating sector; see §4.

## Clustering: compact vs non-compact

The key distinction between $\Lambda$ and dark matter in 4D cosmology is
that dark matter **clusters** (forms halos, seeds structure) while $\Lambda$
does not.

In the USF framework this distinction has a geometric origin:

- The compact block $\langle\Phi_{ab}\rangle_0$ is pinned to the compact
  manifold $X_7$, which is geometrically identical at every point of $M_4$
  to leading order. It cannot develop density perturbations $\delta\rho/\rho$
  in 4D space — any such perturbation would require $X_7$ to vary in 4D,
  violating the smooth compactification assumption. Hence $\delta\rho_\Lambda = 0$:
  no clustering, $w = -1$, cosmological constant. ✓

- The spatial block $\langle\Phi_{ij}\rangle_0$ lives in the non-compact
  $M_3$ and can respond to local gravitational potentials. Under gravitational
  collapse, the spatial vacuum condenses into high-density regions, developing
  perturbations $\delta\rho_\text{DM}/\rho_\text{DM} > 0$ on sub-Hubble scales.
  In the non-relativistic limit, its pressure is negligible: $w \approx 0$.
  This is the intended cold-dark-matter limit of the model. ✓

## Electromagnetic neutrality from gauge-field localisation

In M-theory on $M_{11} = M_4 \times X_7$, gauge symmetries arise from the
topology of $X_7$: the Standard Model gauge group
$SU(3) \times SU(2) \times U(1)$ emerges from the geometric and topological
structure of the compact manifold (intersecting cycles, wrapped M2/M5-branes,
or a candidate $G_2$-holonomy analogue of D-brane stacks).

The critical consequence is **gauge-field localisation**: SM gauge bosons
(photon, W, Z, gluons) are localised in the compact sector $X_7$. Any
field that couples to the photon must have a component in $X_7$.

The spatial block $\langle\Phi_{ij}\rangle_0$ lives entirely in $M_3$
and has no $X_7$ component. Therefore:

- **No electric charge** (no $U(1)$ coupling): electromagnetically dark. ✓
- **No color charge** (no $SU(3)$ coupling): no hadronic interactions. ✓
- **No weak isospin** (no $SU(2)$ coupling): no weak-force interactions. ✓
- **Gravitationally coupled**: the 4D Einstein equations include the
  stress-energy of $\langle\Phi_{ij}\rangle_0$ on their right-hand side,
  since the graviton propagates in all of $M_4$. ✓

Consequently, if the localisation assumptions hold, $\langle\Phi_{ij}\rangle_0$
interacts exclusively via the 4D metric $g_{\mu\nu}$ — the graviton — and is
designed to match the observational profile of Cold Dark Matter:
gravitationally active, electromagnetically dark, cold, pressureless, and
without SM self-interaction.

## Kaluza-Klein Reduction: Why $w = 0$ and not $w = -1$

A direct question arises: why does the spatial block produce pressureless
dark matter ($w = 0$) rather than a second cosmological constant ($w = -1$)?
Both are vacuum condensates in 11D — what distinguishes them?

The answer follows from the Kaluza-Klein spectrum. In KK reduction
$M_{11} \to M_4$, a field on the full 11D manifold decomposes into a
tower of 4D modes with masses $m_n \sim n\hbar/(R_7 c)$, where
$R_7 \sim \ell_P$ is the compactification radius.

**Compact block** $\langle\Phi_{ab}\rangle_0$: Integration over the compact
manifold $X_7$ projects the vacuum onto the **KK zero mode** — a 4D scalar
with $m = 0$. A constant, massless background field has stress-energy
$T_{\mu\nu} = -\rho\,g_{\mu\nu}$, which is precisely the cosmological
constant form: $w = -1$.

**Spatial block** $\langle\Phi_{ij}\rangle_0$: The non-compact spatial
background does not project onto a zero mode. Instead the KK reduction
yields the **lowest non-zero KK excitation** with mass:
$$m_\phi \sim \frac{\hbar}{R_7\,c} \sim \frac{M_\text{Pl}}{\sqrt{8\pi}}
  \sim 10^{18}\;\text{GeV}/c^2$$

{{Visualize | kaluza-klein-reduction-why-w-0-and-not-w--1 | log-scale:cosmic | items="KK mode mass $m_\phi c^2$=1e18, Planck mass $M_\text{Pl}c^2$=1.22e19"; unit="GeV" }} The mass scale above on a single log line: the lowest non-zero Kaluza-Klein excitation sits within an order of magnitude of the Planck mass, as $m_\phi \sim M_\text{Pl}/\sqrt{8\pi}$ requires.

This is a super-Planck-mass scalar. At cosmological energies
($E_\text{cosm} \sim H_0\hbar \sim 10^{-33}$ eV), it is non-relativistic
by 60 orders of magnitude:
$$\frac{E_\text{cosm}}{m_\phi c^2} \sim 10^{-60}$$

{{Visualize | kaluza-klein-reduction-why-w-0-and-not-w--1 | log-scale:cosmic | items="cosmological energy $E_\text{cosm}$=1e-33, KK mode rest energy $m_\phi c^2$=1e27"; unit="eV" }} The ratio above on a single log line (both in eV): sixty orders of magnitude separate today's cosmological energy from the rest energy of the KK mode, so the spatial block is non-relativistic to extraordinary precision — the structural reason $w\approx0$.

For any non-relativistic field, $w = p/\rho \approx \langle v^2\rangle/3c^2
\approx 0$. The spatial vacuum block is cold, pressureless dark matter.

The distinction between the two blocks is summarised:

| Block | KK mode | 4D mass | Equation of state |
|---|---|---|---|
| Compact ($X_7$, 7 dims) | Zero mode | $m = 0$ | $w = -1$ (Λ) |
| Spatial ($M_3$, 3 dims) | First KK excitation | $m \sim M_\text{Pl}$ | $w \approx 0$ (CDM) |

This is the structural mechanism proposed by the framework. A rigorous
derivation requires KK reduction applied to the block structure of
$\Phi_{MN}$, including the missing Mathlib formalism (§5.2, obligation 1).
If that derivation closes, the USF spatial vacuum would be a Planck-mass
cold-dark-matter candidate that is naturally cold ($v \ll c$) at all epochs.

---

# The Baryonic Sector and Radiation

## Time-block prediction: $1/11 \rightarrow$ baryonic matter

The remaining dimension is the time direction $\mathbb{R}_t$. Its vacuum
block $\langle\Phi_{00}\rangle_0$ contributes a fraction $1/11 \approx 0.091$
of the total vacuum energy. However, the observed baryonic fraction is
$\Omega_b = 0.0493 \approx (1/11)/2$. The factor of $\sim 2$ has a standard
cosmological interpretation:

The factor of $\sim 2$ is not explained by baryogenesis: with an asymmetry
$\eta = (n_b - n_{\bar{b}})/n_\gamma \approx 6\times10^{-10}$, only about $10^{-9}$ of
the initial matter survives annihilation, not half. Here the factor $1/2$ is an
unexplained fit factor:
$$\Omega_b^\text{USF} = \frac{1}{2}\cdot\frac{1}{11} = \frac{1}{22}
  \approx 0.0455 \quad\text{vs}\quad \Omega_b^\text{obs} = 0.0493 \quad(7.8\%\text{ low})$$

{{Visualize | time-block-prediction-111-rightarrow-baryonic-matter | function-plot:cosmic | f="x/11"; x=[0,1]; value_at=0.5; expect_value=0.0455; hline="0.0493"; xlabel="baryon fit factor (chosen, not derived)"; ylabel="$\Omega_b^\text{USF}$" }} The formula above as a function of the fit factor: the program checked that the chosen value 1/2 gives the stated $1/22\approx0.0455$; the line marks the observed $\Omega_b^\text{obs}=0.0493$, the 7.8\% gap this auxiliary factor does not explain from first principles.

This is an **auxiliary claim**, not an independent prediction: the factor
$1/2$ is chosen to fit, not derived from USF first principles or taken from
standard cosmology. The derivation of this
factor from the USF CP-violation structure is an open problem (see §5).

## The radiation sector and dilution resolution

The sum of the three USF predictions undershoots unity:
$$\frac{7}{11} + \frac{3}{11} + \frac{1}{22} = \frac{14 + 6 + 1}{22} = \frac{21}{22} \approx 0.955$$

{{Visualize | the-radiation-sector-and-dilution-resolution | type-decomposition:cosmic | whole="leading USF sectors"; parts="$\Omega_\Lambda$=7/11, $\Omega_\text{DM}$=3/11, $\Omega_b$=1/22"; expect_total=21/22 }} The leading USF sector sum in the equation: dark energy, dark matter and the auxiliary baryon term fill $21/22$ of the budget. The program checked the stated total.

The observed sum (including Planck 2018 neutrino contribution):
$$\Omega_\Lambda + \Omega_\text{DM} + \Omega_b + \Omega_\nu + \Omega_r
  \approx 0.6847 + 0.2645 + 0.0493 + 0.001 + 0.0001 \approx 0.9996$$

{{Visualize | the-radiation-sector-and-dilution-resolution | type-decomposition:cosmic | whole="today's observed energy budget"; parts="$\Omega_\Lambda$=0.6847, $\Omega_\text{DM}$=0.2645, $\Omega_b$=0.0493, $\Omega_\nu$=0.001, $\Omega_r$=0.0001"; expect_total=0.9996 }} The observed sum above as a picture: the five sectors side by side, each as wide as its measured fraction. The program checked that they add to the stated 0.9996 — short of unity by the small remainder the text assigns to rounding and sub-percent sectors.

The discrepancy of $\sim 4.5\%$ has two contributions:

1. **$G_2$ moduli corrections** (as proposed in the companion
  cosmological-constant paper): the $\mathcal{O}(\alpha')$
   geometry of $X_7$ adjusts each sector by $\sim 7\%$. For $\Lambda$ this
   shifts $7/11 \to 0.6847$ (a 7.1\% low leading-order discrepancy). For dark
   matter the exact Planck 2018 baseline is $3/11 \to 0.2645$ (3.1\% high),
   with a different sign because the spatial block couples differently to the CY moduli.

2. **Epoch.** The partition is compared with today's density parameters, but
   these change with time: $\Omega_\Lambda/\Omega_\text{DM}$ grows as $a^3$ because
   matter dilutes and $\Lambda$ does not. A fixed $7 : 3$ split can therefore
   match only one epoch, and the missing $1/22$ cannot be assigned to
   early-universe radiation without applying the partition at a different
   epoch. Why the partition should hold today is an open problem of the model.

---

# Formal Status

## Lean 4 formalisation

The numerical claims are formalised in
`paper/proofs/CosmologicalConstant.lean`:

| Statement | Lean name | Status |
|---|---|---|
| $\Omega_\text{DM} = 3/11$ at leading order | `omega_dm_fraction` | **proved** (`norm_num`) |
| Planck 2018 dark-matter discrepancy bound | `omega_dm_discrepancy_small` | **proved** (<4\%, `norm_num`) |
| Tight dark-matter agreement bound | `usf_dark_matter_tightest` | **proved** (<3.5\%, `norm_num`) |
| Spatial block → positive gravitational source fraction | `spatial_vacuum_gravity_coupling` | **proved weak form** (`∃ Ω_DM = 3/11 > 0`) |
| Spatial block → no EM charge | `spatial_vacuum_em_neutral` | holds by definition in the LocalGeometry model (the coupling is defined as zero) |
| Spatial block → $w = 0$ (clustering) | `spatial_vacuum_pressure_zero` | type-level placeholder: states only that some $w = 0$ exists, with the gauge lemma; pressure is not formalised |
| Baryonic fraction $= 1/22$ | `omega_baryon_fraction` | **proved** (`norm_num`, fit factor $1/2$ assumed) |
| Baryon discrepancy bound | `omega_baryon_discrepancy_small` | **proved** (<8\%, `norm_num`) |

## Remaining proof obligations

1. **KK reduction of spatial block.** A rigorous derivation of
   $w = 0$ for $\langle\Phi_{ij}\rangle_0$ requires the Kaluza-Klein
   reduction of the 11D USF action to 4D, then showing that the
   resulting 4D field is pressureless in the non-relativistic limit.
   This requires the full KK formalism in Mathlib — currently absent.

2. **Gauge localisation in $X_7$.** Formalising the claim that SM gauge
   fields are localised in $X_7$ requires either M-theory geometry in
   Mathlib or an axiomatic import from the BFSS/M-theory correspondence
   scaffolding in `BFSSIsomorphism.lean`.

3. **Baryogenesis factor.** Deriving the factor $1/2$ for the time-block
   from USF CP-violation structure requires: (a) identification of the
   USF analogue of the Sakharov conditions, (b) computation of the
  net baryon number from the time-block vacuum. This remains an open problem.

---

# Discussion

## Testable predictions

The USF identification of dark matter with the spatial vacuum makes specific
predictions beyond the density:

**No direct detection via SM particles.** If dark matter is the USF spatial
vacuum rather than a BSM particle, it cannot be detected by any
particle-physics experiment relying on SM couplings (WIMP-nucleon scattering,
annihilation to photons/leptons, etc.). The only observable signature is
gravitational. This is consistent with the null results of all direct and
indirect detection experiments to date.

**Equation of state $w_\text{DM} \approx 0$ (to about $10^{-60}$).** The spatial vacuum
condensate has no pressure in the non-relativistic limit. Any detection of
$w_\text{DM} \neq 0$ (e.g., warm dark matter with residual velocity
dispersion contributing measurably to $w$) would require modifying the
spatial vacuum picture.

**No self-interaction beyond gravity.** In the model, the spatial block
$\langle\Phi_{ij}\rangle_0$ does not carry $X_7$ gauge charges, so it cannot
self-interact via SM forces. If the localisation claim is correct, Bullet
Cluster constraints on dark matter self-interaction ($\sigma/m < 1$ cm$^2$/g)
would be satisfied.

**Density perturbation spectrum.** The USF spatial vacuum has the same
initial conditions as the 4D metric perturbations (both arise from the
11D $\Phi_{MN}$ vacuum). The primordial power spectrum of dark matter
perturbations should therefore be **adiabatic** and closely related to the
metric perturbation spectrum. This is consistent with CMB observations, which
strongly favour adiabatic initial conditions [@planck2018cosmology].

## Comparison with standard dark matter candidates

| Property | WIMP | Axion | USF spatial vacuum |
|---|---|---|---|
| Origin | BSM particle | BSM field | Dimensional counting |
| Direct detection | Predicted | Predicted | **None** (gravity only) |
| EM coupling | Yes (loops) | Yes (Primakoff) | **No** |
| Self-interaction | Possible | Negligible | **None** (no gauge charge) |
| Density prediction | Free parameter | Free parameter | **3/11 (3.1% high)** |
| Equation of state | $w\approx 0$ | $w\approx 0$ | $w \approx 0$ (non-relativistic) |

If its localisation and KK-reduction assumptions hold, the USF spatial vacuum is
consistent with the constraints listed above, and it makes the additional
prediction that **no direct detection will ever succeed**: a strong, falsifiable
claim.

## Is this coincidence?

The 3.1\% agreement between $3/11$ and $\Omega_\text{DM}$ warrants scrutiny.
The possible fractions $k/11$ for $k \in \{1,\ldots,10\}$ are uniformly
spaced at intervals of $1/11 \approx 0.091$. The nearest fraction to
$\Omega_\text{DM} = 0.2645$ is $3/11 = 0.2727$; the next-nearest is
$2/11 = 0.182$ (31\% off). The probability of the nearest fraction lying
within 3.5\% of a target by chance (given uniform spacing) is not
astronomically small in isolation.

What elevates this from coincidence to a physical argument is the
**structural reason** for the integer 3: these are precisely the three
non-compact spatial dimensions of 11D spacetime, already fixed by the
companion cosmological-constant model's $G_2$ compactification structure.
The integer 3 is not a fit parameter;
it is the number of non-compact spatial dimensions in the same M-theory
framework used to derive $\Lambda$ in that companion model. The model matches
$\Omega_\Lambda$ at the 7.1\% level (the comparison is $7/11$ against the measured
value, given $H_0$); the $\Omega_\text{DM}$ comparison at 3.1\% adds no new
continuous parameter to that dimensional bookkeeping. It does use discrete
choices: which sector each integer is assigned to, the epoch of comparison, and
the baryon factor $1/2$; a full look-elsewhere estimate would count them.

In fact, $N_\text{spatial} = 3$ is not even a choice within the framework.
Given the M-theory total $N_\text{total} = 11$ and the compact count
$N_\text{compact} = 7$ used by the companion compact-sector model, the spatial count is fully determined
by subtraction:
$$N_\text{spatial} = N_\text{total} - N_\text{compact} - N_\text{time}
  = 11 - 7 - 1 = 3$$

{{Visualize | is-this-coincidence | type-decomposition:cosmic | whole="$M_{11}$"; parts="compact $X_7$=7, time $\mathbb{R}_t$=1, residual spatial $M_3$=3"; expect_total=11 }} The subtraction in the displayed equation as a dimension split: after the seven compact and one time directions are accounted for, three non-compact spatial directions remain. The renderer checked only the integer bookkeeping, not the physical identification with dark matter.

The leading fraction $\Omega_\text{DM} = 3/11$ has no fitted continuous
parameters once the 11D partition is adopted: the integer 3 is fixed by the
same bookkeeping. The remaining question is whether this dimensional structure,
together with the open compactification and KK-reduction assumptions, agrees
with observation. At leading order it does, to 3.1\%.

## Scope of falsification

If the DM prediction fails — e.g., a WIMP is discovered at LHC Run 5, or
a dark matter self-interaction is detected by the Bullet Cluster successor
experiment — this would falsify the claim that dark matter is the USF
spatial vacuum. It would NOT falsify:

- The USF framework at clinical/biological scales (Scales 5–8).
- The Osterwalder-Schrader axiom verification.
- The companion cosmological-constant model.
- The QUANT-EXP-1 quantum annealing result.

The falsification is specific to the cosmological extrapolation of USF to
dark matter, not the core somatic field theory.

---

# Tested Since (December 2026)

The Physics book registered tests of this paper's fractions before deciding them in Lean (`TTLib.Books.Physics`,
`SkyJudge`):

- **The matter share $3/11 + 1/22 = 7/22$.** Within 0.9$\sigma$ of $\Omega_m$ for ACT DR6 with Planck's spectra
  (the CMB alone); 4.3$\sigma$ high for DESI DR2 BAO with the CMB.
- **The split.** From ACT DR6's physical densities with their own errors ($\Omega_c h^2 = 0.118 \pm 0.001$,
  $\Omega_b h^2 = 0.0226 \pm 0.0001$, $H_0 = 68.22 \pm 0.36$), $\Omega_{\mathrm{DM}} = 3/11$ is 5.6$\sigma$ high
  and $\Omega_b = 1/22$ 5.6$\sigma$ low. The 3.1% above looks close only against
  the total matter density's error (0.0073), the one Planck quotes; the dark-matter fraction's own, from ACT's
  densities, is less than half of it (0.0034), and $3/11$ lies more than five of those from the measured value.

# Conclusion

Dimensional counting in the 11D USF compactification predicts the dark matter
energy fraction:
$$\boxed{\Omega_\text{DM}^\text{USF} = \frac{3}{11} \approx 0.2727
  \quad\text{vs}\quad \Omega_\text{DM}^\text{obs} = 0.2645 \quad (3.1\%\text{ high})}$$

{{Visualize | conclusion | data-points:cosmic | points="1:0.2727,2:0.2645"; names="USF $3/11$, observed"; fit=none; expect_n=2; xlabel="comparison"; ylabel="$\Omega_\text{DM}$" }} The final dark-matter comparison as two points: the USF leading fraction sits slightly above the Planck 2018 value. The program checked that the figure contains the two stated numbers.

The proposed physical mechanism is the vacuum energy of the three non-compact
spatial dimensions of M-theory. Under the stated localisation and KK-reduction
assumptions, this vacuum energy clusters gravitationally (it lives in
non-compact space, not the pinned compact manifold), is electromagnetically
neutral (SM gauge fields are localised in $X_7$), and is pressureless ($w=0$
in the non-relativistic limit). It is intended to match the observational
profile of cold dark matter without introducing a new particle species.

Together with the companion model's proposed $\Omega_\Lambda = 7/11$
(about 7.1\% low against exact Planck 2018), the USF accounts for 91\% of
today's energy budget (the dark energy and dark matter sectors) from the single
integer decomposition $11 = 7 + 3 + 1$ of the M-theory spacetime dimension,
95\% with the auxiliary baryon fraction.

The primary open obligation is the Kaluza-Klein reduction of the 11D USF
spatial block to a 4D pressureless fluid, and the derivation of the
baryon factor $1/2$ from USF first principles, and the reason the partition
applies at the present epoch.

---

# References
