---
title: "G₂ Symmetry Breaking in the Universal Somatic Field: The Biological Emotional Attractor and Geometric Ideal"
subtitle: "W = W_{G₂} + δW: Decomposing the BRECVEMA Coupling Matrix"
author: "Alistair Johnson"
date: "2026"
lang: en-GB
bibliography: ../../bibliography.bib
csl: ../../apa-7th.csl
abstract: |
  The BRECVEMA coupling matrix $W_8$ of the Universal Somatic Field decomposes
  uniquely as $W_8 = W_{G_2} + \delta W$, where $W_{G_2} = \tfrac{6}{5} I_8$ is the
  $G_2$-invariant component and $\delta W$ is a traceless symmetry-breaking term.
  The $G_2$-symmetric limit $W_{G_2}$ corresponds to perfectly balanced emotional
  processing — all eight BRECVEMA mechanisms equally self-coupled and mutually uncoupled, no directional
  anisotropy. The model matrix $W_8$ (coupling values chosen by the author,
  informed by the mechanism account of Juslin et al. [@juslin2010mechanisms]; not
  measured couplings) is $48.4\%$ symmetry-broken from this ideal:
  $\|\delta W\|_F / \|W_8\|_F = 0.484$, a figure that depends on the chosen values: since every
  self-coupling is $6/5$, it is the share of the norm carried by the couplings between mechanisms.
  The symmetry-breaking matrix is traceless (its eigenvalues sum to zero) and
  corresponds to specific emotional dynamics: strong positive anisotropy in the
  VI–EM and ME–AJ couplings; negative anisotropy in the BS–AJ channel (stress
  suppresses aesthetics). A therapeutic interpretation would seek reductions
  in $\|\delta W\|_F$, but clinical efficacy is not established here. This
  provides a quantitative connection between a $G_2$-symmetric compactification
  interpretation and the model coupling matrix. It shows algebraic compatibility with
  the $8 \to 7$ reduction (any traceless $8\times8$ matrix has seven independent
  eigenvalues); it does not derive a $G_2$-holonomy metric for $X_7$.
ai-use: |
  During the preparation of this work the author used GitHub Copilot (in Visual Studio Code) in order to draft, edit and check the text, format the citations and check each reference against Crossref, draw the figures from the
  paper's own equations and write and check the Lean 4 formalisation, and Google Search's AI Mode and NotebookLM
  in order to discuss and test the ideas while developing them. After using these tools, the author reviewed and
  edited the content as needed and takes full responsibility for the content of the published article.
---

# Introduction: The 8→7 Dimension Question

*Dark Matter as the Spatial Vacuum of the Universal Somatic Field*
[@johnson2026darkmatter] proposes that dark matter is the vacuum energy of the
three non-compact spatial dimensions of the USF and derived the cosmological
energy budget from the dimensional partition $11 = 7 + 3 + 1$. The compact sector
In an M-theory compactification interpretation, a compact seven-manifold may
carry $G_2$ holonomy [@witten1995; @horava1996; @berger1955; @joyce1996]. The
current USF formal core proves only a well-defined flat 7D product for $X_7$
[@johnson2026usf]. But the biological emotional field is 8-dimensional
(BRECVEMA, eight mechanisms). How does its algebraic structure relate to a
seven-dimensional compact-sector interpretation?

This paper offers an algebraic answer. The 8D BRECVEMA field $W_8$ decomposes
as the $G_2$-invariant part plus a traceless symmetry-breaking term. The
$G_2$-invariant part is exactly $\tfrac{6}{5} I_8$ — a diagonal matrix. The
symmetry-breaking term $\delta W$ is trace-free; at the eigenvalue level its
{{Val modes | form=word}} modes have one sum-zero constraint, leaving seven independent eigenvalue
directions. The
biological emotional system operates on the 8D field, while its traceless
symmetry-breaking spectrum has seven independent components. This supplies an algebraic
compatibility result for a 7D compact-sector interpretation; it does not by
itself prove the metric geometry or holonomy of $X_7$.

---

# The G₂-Symmetric Limit

The USF coupling matrix $W_8$ acts on the 8D BRECVEMA state space
$\psi = (\psi_0, \ldots, \psi_7)$ where the indices correspond to the eight
mechanisms: BrainStem (BS), Rhythmic Entrainment (RE), Evaluative Conditioning
(EC), Contagion (CO), Visual Imagery (VI), Episodic Memory (EM), Musical
Expectancy (ME), Aesthetic Judgement (AJ).

**Definition.** In this paper's algebraic model, a matrix $W$ acting on $\mathbb{R}^8$ is $G_2$-invariant if it
commutes with all $G_2$ transformations. By Schur's lemma, since $\mathbb{R}^8$
decomposes under $G_2$ as $\mathbb{R}^1 \oplus \mathbb{R}^7$ (real part $\oplus$
imaginary octonions), a $G_2$-invariant matrix must be block-diagonal:
$W_{G_2} = \lambda_0 P_0 + \lambda_1 P_1$, where $P_0, P_1$ are projections onto the
two invariant subspaces.

For the USF, the self-coupling sets $\lambda_0 = \lambda_1 = \tfrac{6}{5}$
(the diagonal of $W_8$), giving:
$$W_{G_2} = \frac{6}{5} I_8$$

{{Visualize | the-g₂-symmetric-limit | matrix-heatmap:soma | matrix="[[1.2,0,0,0,0,0,0,0],[0,1.2,0,0,0,0,0,0],[0,0,1.2,0,0,0,0,0],[0,0,0,1.2,0,0,0,0],[0,0,0,0,1.2,0,0,0],[0,0,0,0,0,1.2,0,0],[0,0,0,0,0,0,1.2,0],[0,0,0,0,0,0,0,1.2]]"; matrix2="[[1.2,0,0.3,0.4,0,0,0,-0.4],[0,1.2,0,0.5,0,0,0,0],[0.3,0,1.2,0.4,-0.3,0,0,0],[0.4,0.5,0.4,1.2,0,0,0,0],[0,0,-0.3,0,1.2,0.6,0,0],[0,0,0,0,0.6,1.2,0,0],[0,0,0,0,0,0,1.2,0.7],[-0.4,0,0,0,0,0,0.7,1.2]]"; rows="BS,RE,EC,CO,VI,EM,ME,AJ"; cols="BS,RE,EC,CO,VI,EM,ME,AJ"; titles="$W_{G_2}=\frac{6}{5} I_8$, $W_8$ (the model matrix)"; diff=true; diff_title="$\delta W$"; expect_sum=9.6 }} The decomposition from the Decomposition section below as three $8\times8$ grids, in the BS/RE/EC/CO/VI/EM/ME/AJ order the text uses: the $G_2$-symmetric ideal (left, diagonal, sum $48/5=9.6$ checked), the model's $W_8$ (middle, from the table of author-chosen coupling values), and their difference $\delta W$ (right) — the traceless symmetry-breaking term the next section analyses.

This is the $G_2$-symmetric attractor: all eight mechanisms are equally self-coupled and
mutually uncoupled (the ideal has no off-diagonal entries),
no mechanism is privileged. In the $G_2$-symmetric limit, the emotional field has
maximal symmetry — no directional anisotropy, no preferred emotional mode.

---

# The Decomposition of W₈

The model matrix $W_8$ has diagonal entries all equal to $\tfrac{6}{5}$ and
non-zero off-diagonal entries chosen by the author, informed by the mechanism
account and hypotheses of Juslin et al. [@juslin2010mechanisms, Table 22.3]. That
table is qualitative (survival value, information focus, development); it gives
no coupling values, so these numbers are modelling choices, not measurements:

| Coupling | Value |
|---|---|
| $W_{BS,EC}$ | $+3/10$ |
| $W_{BS,CO}$ | $+2/5$ |
| $W_{RE,CO}$ | $+1/2$ |
| $W_{EC,CO}$ | $+2/5$ |
| $W_{VI,EM}$ | $+3/5$ |
| $W_{ME,AJ}$ | $+7/10$ |
| $W_{BS,AJ}$ | $-2/5$ (negative) |
| $W_{EC,VI}$ | $-3/10$ (negative) |

The unique decomposition $W_8 = W_{G_2} + \delta W$ gives:
$$\delta W = W_8 - \frac{6}{5} I_8$$

{{Visualize | the-decomposition-of-w₈ | matrix-heatmap:soma | matrix="[[0,0,0.3,0.4,0,0,0,-0.4],[0,0,0,0.5,0,0,0,0],[0.3,0,0,0.4,-0.3,0,0,0],[0.4,0.5,0.4,0,0,0,0,0],[0,0,-0.3,0,0,0.6,0,0],[0,0,0,0,0.6,0,0,0],[0,0,0,0,0,0,0,0.7],[-0.4,0,0,0,0,0,0.7,0]]"; rows="BS,RE,EC,CO,VI,EM,ME,AJ"; cols="BS,RE,EC,CO,VI,EM,ME,AJ"; expect_eigen="-0.855,-0.742,-0.585,-0.226,0.113,0.591,0.718,0.984" }} The subtraction above leaves only the anisotropic couplings: a trace-free $\delta W$ with zero diagonal and the positive and negative off-diagonal entries named in the table. The program checked the spectrum of this symmetry-breaking matrix against the eigenvalues stated below.

$\delta W$ is traceless by construction: $\mathrm{tr}(\delta W) = \mathrm{tr}(W_8) - 8 \cdot \tfrac{6}{5} = \tfrac{48}{5} - \tfrac{48}{5} = 0$.

**Key numerical results:**

$$\|\delta W\|_F = 1.876, \quad \|W_8\|_F = 3.878$$

{{Visualize | the-decomposition-of-w₈ | data-points:soma | points="1:1.876,2:3.878"; names="$\|\delta W\|_F$, $\|W_8\|_F$"; fit=none; expect_n=2; xlabel="norm"; ylabel="Frobenius norm" }} The two Frobenius norms quoted in the equation, plotted on the same scale: the symmetry-breaking part is smaller than the full model matrix. The program checked that both quoted numbers are present in the plotted data.

$$\frac{\|\delta W\|_F}{\|W_8\|_F} = 0.484 \quad (48.4\%\text{ symmetry broken})$$

Because every diagonal entry of $W_8$ is $6/5$, $\delta W$ is exactly $W_8$'s off-diagonal part (the heatmap below has
a zero diagonal). The $48.4\%$ is therefore the share of the norm carried by the couplings between mechanisms, and the
split is the same under every group that fixes the identity, $O(8)$ as well as $G_2$. With any one mechanism as the
octonions' real unit, $\tfrac{6}{5} I_8$ is also the closest matrix of Schur's two-parameter $G_2$-invariant form
$\lambda_0 P_0 + \lambda_1 P_1$, so the split is $G_2$'s; what $G_2$ would add beyond it needs a distinguished
mechanism or a test against the octonions' three-form (both proved in TTLib, `TTLib.Books.Physics.G2Reading`).

The eigenvalues of $\delta W$ (sorted):
$+0.984$, $+0.718$, $+0.591$, $+0.113$, $-0.226$, $-0.585$, $-0.742$, $-0.855$

{{Visualize | the-decomposition-of-w₈ | matrix-heatmap:soma | matrix="[[0,0,0.3,0.4,0,0,0,-0.4],[0,0,0,0.5,0,0,0,0],[0.3,0,0,0.4,-0.3,0,0,0],[0.4,0.5,0.4,0,0,0,0,0],[0,0,-0.3,0,0,0.6,0,0],[0,0,0,0,0.6,0,0,0],[0,0,0,0,0,0,0,0.7],[-0.4,0,0,0,0,0,0.7,0]]"; rows="BS,RE,EC,CO,VI,EM,ME,AJ"; cols="BS,RE,EC,CO,VI,EM,ME,AJ"; expect_eigen="-0.855,-0.742,-0.585,-0.226,0.113,0.591,0.718,0.984" }} The symmetry-breaking matrix $\delta W$ above, as an $8\times8$ grid: the strongest positive anisotropies (ME-AJ, VI-EM) and the two negative ones (BS-AJ, EC-VI) stand out from the zero diagonal. The program checked the eight stated eigenvalues (ascending) against the matrix's own spectrum.

Their sum is exactly zero (tracelessness). The spectrum is non-degenerate:
biological emotional processing is not $G_2$-symmetric at any sub-eigenspace level.

---

# Physical Interpretation of the Symmetry-Breaking Modes

The traceless matrix $\delta W$ encodes the biological anisotropies of emotional
processing. Its non-zero entries correspond to:

**Positive anisotropy** (stronger coupling than the $G_2$ ideal):
- $\delta W_{ME,AJ} = +0.7$: Musical expectancy strongly drives aesthetic judgment — the strongest anisotropy in the biological system
- $\delta W_{VI,EM} = +0.6$: Visual imagery and episodic memory are tightly coupled
- $\delta W_{RE,CO} = +0.5$: Rhythmic entrainment drives emotional contagion
- $\delta W_{BS,CO} = +0.4$, $\delta W_{EC,CO} = +0.4$: Arousal and conditioning both activate social contagion

**Negative anisotropy** (weaker coupling than the $G_2$ ideal; anti-correlation):
- $\delta W_{BS,AJ} = -0.4$: BrainStem arousal and Aesthetic Judgement are *anti-correlated* in the biological system — when physiological arousal is high, aesthetic appreciation is suppressed. This is an interpretation (`interpretive`), not a sourced finding.
- $\delta W_{EC,VI} = -0.3$: Evaluative conditioning and visual imagery are anti-correlated — conditioned fear suppresses imagery (an `interpretive` reading)

**The $G_2$ interpretation:** The positive anisotropies represent the biological "short-cuts" — emotional couplings stronger than the symmetric ideal. The negative anisotropies represent the biological "blockers" — couplings weaker than symmetry would predict.

---

# Therapeutic Trajectory: Reducing δW

The decomposition suggests a speculative, non-clinical model of therapeutic change:

**Healthy processing** corresponds to $\|\delta W\|_F \to 0$ — the emotional coupling
approaching the $G_2$-symmetric ideal. Each self-coupling stays at $\tfrac{6}{5}$ and each
coupling between mechanisms relaxes toward zero: the positive couplings weaken, the
negative ones (BS–AJ, EC–VI) rise, and all of them return to zero.

**Trauma** corresponds to a large $\|\delta W\|_F$ with specific anisotropies amplified:
deep trauma strengthens the BS–AJ anti-correlation (arousal blocks aesthetic experience)
and the EC–VI anti-correlation (conditioned responses block visual processing).

**The somatic invariant:** $\mathrm{tr}(\delta W) = 0$ is preserved by this
decomposition. It is an algebraic constraint on the model, not an established
clinical conservation law. In this model, a possible therapeutic marker would
be reduction/redistribution of $\delta W$ across all modes (which by
tracelessness approaches zero entry-by-entry as the system approaches the
$G_2$ attractor); clinical goals and efficacy require evidence.

---

# Formal Status

| Statement | Lean location | Status |
|---|---|---|
| $W_{G_2} = (6/5) I_8$ defined | `BRECVEMAVariational.lean` | definition used in theorem |
| $\delta W = W_8 - W_{G_2}$ traceless | `BRECVEMAVariational.lean` | proved (`brecvema_G2_decomposition`, `norm_num`) |
| $G_2$-invariant matrix = $\lambda I_n$ | Schur's lemma | interpretation requires Lie-theory formalisation |
| $\text{moduli\_space\_is\_G2\_homotopy}$ | `BRECVEMAVariational.lean` | open formalisation (gauge constraint derivation); its hypotheses (trace 0, the AJ row summing to 0) do not hold for $W_8$ (trace $48/5$, no row sums to zero), so as stated it never applies to the model matrix |

The numerical decomposition ($\|\delta W\|_F / \|W_8\|_F = 0.484$) is computed
exactly using the rational matrix entries; Python floating-point is used only for
display. The tracelessness of $\delta W$ is an exact rational identity.

---

# Conclusion

The 8-dimensional BRECVEMA coupling matrix $W_8$ decomposes uniquely as:
$$\boxed{W_8 = \frac{6}{5} I_8 + \delta W, \quad \mathrm{tr}(\delta W) = 0, \quad
  \|\delta W\|_F / \|W_8\|_F = 0.484}$$

{{Visualize | conclusion | data-points:soma | points="0:0,1:0.484"; names="$G_2$ ideal, model ratio"; fit=none; hline=0.484; expect_n=2; xlabel="case"; ylabel="$\|\delta W\|_F / \|W_8\|_F$" }} The final boxed ratio compared with the symmetric ideal: the $G_2$ limit would have zero symmetry breaking, while this model matrix has ratio 0.484. The value is a property of the chosen coupling entries, not a measured clinical effect; the program checked the two plotted data points.

The $G_2$-symmetric component $\tfrac{6}{5} I_8$ is the mathematical ideal of
balanced emotional processing. The traceless symmetry-breaking $\delta W$ encodes the
biological anisotropies: the ME–AJ and VI–EM couplings are the dominant positive
anisotropies; the BS–AJ anti-correlation (stress suppresses aesthetics) is the
dominant negative anisotropy. The model represents one possible marker as $\|\delta W\|_F \to 0$ while $\mathrm{tr}(\delta W) = 0$ is conserved; this is not yet a validated therapeutic biomarker.

The $8 \to 7$ algebraic reduction is resolved at the level of the trace-free
eigenvalue budget: the 8D biological field has a symmetry-breaking spectrum
with seven independent components, compatible with the 7D
compact-sector interpretation used by the companion cosmological-constant and
spatial-vacuum papers. Deriving a compact $G_2$-holonomy metric remains a
separate open geometric problem.

---

# References
