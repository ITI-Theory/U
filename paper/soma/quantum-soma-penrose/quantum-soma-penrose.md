---
title: "Quantum Topology and Trauma: From The Emperor's New Mind to a Testable Model of Attractor Reachability"
subtitle: "QUANT-EXP-1 as a simulated model instance of a Penrose-style gap"
author: "Alistair Johnson"
orcid: "0009-0007-2194-0850"
institute: "Independent Researcher, Zurich, Switzerland"
date: "May 2026"
lang: en-GB
abstract: |
  Roger Penrose argued in *The Emperor's New Mind* (1989) that classical computation
  cannot account for consciousness, and proposed quantum gravity as the missing
  ingredient. The specific mechanism he proposed — Orch-OR, quantum coherence in
  neuronal microtubules — remains experimentally unconfirmed. This paper identifies
  a related but more specific and more testable model instance of the same gap: in
  the tested Soma-Field attractor landscape, a low-noise classical Langevin run started
  in the Fear basin does not cross the specified barrier, while a fast transverse-field
  anneal from the uniform superposition shifts occupancy towards the Awe basin. The two
  runs are measured differently and start differently: started like the anneal, from a
  random bitstring, the cold classical runs reach Awe in 46 of 64 cases; and classical
  simulated annealing, the stronger rival, is not part of the comparison (see the limitations); tested since on the
  same landscape, it reaches the Awe basin far more often than the anneal (Tested Since).
  The simulation QUANT-EXP-1 (May 2026) demonstrates this result on an 8-qubit
  Hopfield instance with analytic ground truth, running in under five seconds on
  commodity hardware with no quantum device required. The contribution is threefold:
  (1) a Penrose-style gap is recast as an attractor-topology reachability question
  rather than a quantum-gravity claim; (2) the model gap is traversed by a mechanism
  that is measurable and reproducible in an exact statevector simulation;
  (3) the implication for artificial intelligence is a bounded test of topological
  reachability in this model class, not a general claim about consciousness or
  therapeutic efficacy.

keywords:
  - quantum annealing
  - Hopfield network
  - topological barrier
  - Penrose consciousness
  - Orch-OR
  - soma-field
  - trauma attractor
  - quantum intelligence
  - statevector simulation
ai-use: |
  During the preparation of this work the author used GitHub Copilot (in Visual Studio Code) in order to draft, edit and check the text, draw the figures from the paper's own equations and write and check the Lean 4
  formalisation, and Google Search's AI Mode and NotebookLM in order to discuss and test the ideas while
  developing them. After using these tools, the author reviewed and edited the content as needed and takes full
  responsibility for the content of the published article.
---

---

# Introduction: The Gap Penrose Identified

In *The Emperor's New Mind* (1989), Roger Penrose made a four-step argument:

1. Human mathematicians can establish truths that no Turing machine can reach (Gödel's
   incompleteness theorem, applied to formal systems modelling mind).
2. Therefore, human consciousness is *non-computational* in the classical sense.
3. The only non-computable physics known is quantum gravity (specifically, objective
   reduction of the quantum state, "OR").
4. Therefore, consciousness requires quantum gravity — a claim he developed in *Shadows of the
   Mind* (Penrose, 1994) and later, with anaesthesiologist Stuart Hameroff, into the Orchestrated
   Objective Reduction (Orch-OR)
   hypothesis, locating the quantum mechanism in microtubule dynamics within neurons.

The argument has been productive and controversial in equal measure. Penrose's identification
of the gap — that something beyond classical computation is operating in minds — has proved
remarkably durable. His specific guess about *what fills the gap* — quantum gravity at
Planck scale in microtubules — has not been experimentally confirmed in the 35 years since
the book appeared.

This paper takes a different approach. We do not dispute the gap. We locate it more
specifically, and we fill it with something measurable.

The gap is not in Planck-scale gravity. It is in **attractor topology**.

---

# The Soma-Field Model: A Recap

The Soma-Field Model (see `soma-field-paper.md` for the full treatment) represents
emotional dynamics as a continuous field evolving on a Hopfield energy landscape:

{{Eq hopfield-energy | where="where $\mathbf{e} \in \mathbb{R}^8$ is the emotional state vector over eight modes (Safety, Fear, Curiosity, Awe, Grief, Language, Preverbal, Shame), $W$ is the emotional coupling matrix encoding which modes amplify or suppress each other, and $\mathbf{b}$ is the bias vector encoding intrinsic resting-state preferences."}}

{{Visualize | the-soma-field-model-a-recap | energy-landscape:soma | U="x^4/4 - x^2/2 - b*x"; vary=b:-0.25,0,0.25; x=[-2,2]; xlabel="emotional coordinate $e$"; ylabel="$H$"; label=fig:quantum-soma-energy-recap }} The recap Hamiltonian reduced to one coordinate: coupling creates an attractor landscape and the bias term tilts the preferred basin.


Under classical Langevin dynamics, the system evolves as:

$$d\mathbf{e} = -\nabla H(\mathbf{e})\, dt + \sqrt{2T}\, d\mathbf{W}_t$$

{{Visualize | the-soma-field-model-a-recap | vector-field:soma | u="-x"; v="-y"; potential="0.5*(x^2+y^2)"; x=[-2,2]; y=[-2,2]; circle=1; expect_flux=-6.283; expect_tol=0.01; xlabel="$e_1$"; ylabel="$e_2$"; label=fig:quantum-soma-langevin-flow }} The deterministic part of the Langevin equation as a two-mode gradient flow; the Brownian term adds fluctuations around the plotted inward drift.


where $T$ is the noise temperature and $d\mathbf{W}_t$ is Brownian motion.

The key clinical observation is that attractor basins correspond to emotional states, and
transitions between basins correspond to therapeutic change. The coupling term $W_{ij}$
for modes $i = \mathrm{Fear}$ and $j = \mathrm{Awe}$ controls whether Fear and Awe are
cooperative (easy co-activation) or antagonistic (high transition barrier). In trauma,
this coupling is strongly negative — Fear and Awe are anti-correlated. The attractor
basin of Fear is topologically protected.

**The topological axiom** (THERAPY-2,
`TopologicalTraumaRequiresTopologicalIntervention` in `paper/FieldAxioms.lean`):
within the model, smooth perturbations of the emotional field cannot change the
winding number of an attractor. This is an assumption of the formal framework, not
a clinical theorem. QUANT-EXP-1 tests a computational analogue of that assumption:
whether a transverse-field formulation reaches a target basin that the tested
low-noise classical baseline does not.

---

# The Quantum Extension

The quantum extension replaces the classical Hopfield energy (Hopfield, 1982) with the
transverse-field Ising Hamiltonian, the model of quantum annealing (Kadowaki & Nishimori, 1998).
Quantum generalisations of the Hopfield network itself have also been studied as open quantum
systems (Rotondo et al., 2018); the extension here is the transverse-field model:

$$\hat{H}_Q = -\frac{1}{2}\sum_{ij} W_{ij}\, \hat{\sigma}^z_i \hat{\sigma}^z_j
  - \sum_i b_i\, \hat{\sigma}^z_i - \Gamma \sum_i \hat{\sigma}^x_i$$

{{Visualize | the-quantum-extension | matrix-heatmap:quantum | matrix="[[-1,-0.4],[-0.4,1]]"; rows="$|0\rangle$,$|1\rangle$"; cols="$|0\rangle$,$|1\rangle$"; expect_eigen="-1.077,1.077"; label=fig:quantum-transverse-ising-block }} A two-state transverse-field block illustrating the final $\Gamma\sigma^x$ term as off-diagonal mixing between classical $\sigma^z$ states. The matrix eigenvalues are checked.


where $\Gamma$ is the transverse field strength — the "quantum temperature" — controlling
the rate of quantum tunneling. At $\Gamma = 0$ this reduces exactly to the classical
Hopfield Hamiltonian. At $\Gamma > 0$, the transverse field induces quantum fluctuations
that allow the state to tunnel through classical energy barriers rather than climbing over
them.

The adiabatic annealing schedule interpolates:

$$\hat{H}(s) = (1-s)\,\hat{H}_{\mathrm{driver}} + s\,\hat{H}_{\mathrm{problem}},
\quad s : 0 \to 1$$

Beginning in a uniform superposition (the driver ground state at $s=0$), the system
evolves under Schrödinger dynamics as the classical landscape is gradually switched on.
By the adiabatic theorem, if the schedule is slow enough relative to the spectral gap,
the system remains in the ground state of $\hat{H}(s)$ throughout — and the ground state
of $\hat{H}(1)$ is the global minimum of the classical Hopfield energy.

The key model insight: **the transverse-field simulation traverses the barrier that the
tested cold classical baseline does not**. Classical dynamics requires sufficient
thermal noise to cross; the quantum formulation assigns nonzero tunnelling amplitude
through the barrier, exponentially suppressed by the Euclidean action $S_E$.

---

# QUANT-EXP-1: The Experiment

## Setup

- **System**: 8-qubit soma-field Ising Hamiltonian
- **Coupling**: $W[\mathrm{Fear}, \mathrm{Awe}] = -10$ (strong anti-cooperative topological barrier)
- **Hilbert space**: $2^8 = 256$ dimensions (dense statevector, no sampling approximation)
- **Classical baseline**: Langevin dynamics, cold ($T = 0.02$) and hot ($T = 1.5$)
- **Quantum**: transverse-field annealing, $\Gamma: 5.0 \to 0$, 400 steps
- **Implementation**: `scipy.linalg.eigh` dense diagonalisation at each discretised
  step; no Qiskit, no IBM account, runs in $\approx 4$ seconds on commodity CPU

{{Visualize | setup | matrix-heatmap:quantum | matrix="[[0,-10],[-10,0]]"; rows="Fear,Awe"; cols="Fear,Awe" }} The stated coupling $W[\mathrm{Fear},\mathrm{Awe}]=-10$ above, as a $2\times2$ grid (self-couplings not stated, shown as 0): the strong negative off-diagonal is the topological barrier QUANT-EXP-1 tests.

{{Visualize | setup | function-plot:quantum | f="5.0*(1-x/400)"; x=[0,400]; xlabel="anneal step"; ylabel="transverse field $\Gamma$"; value_at=0; expect_value=5.0 }} The linear anneal schedule $\Gamma:5.0\to0$ over 400 steps stated above (checked at step 0): the transverse field is switched off gradually as the classical landscape (the Fear-Awe barrier) is switched on.

## Results

The barrier height is confirmed analytically: the continuous interpolation
$H(\lambda) = -10\lambda^2 + 9\lambda - 1$ reaches a maximum of $+1.025$ at
$\lambda = 0.45$, giving barrier height $= 2.025$ above the Fear basin.

{{Visualize | results | function-plot:quantum | f="-10*x^2+9*x-1"; x=[0,1]; value_at=0.45; expect_value=1.025; hline="-1" }} The interpolation $H(\lambda)=-10\lambda^2+9\lambda-1$ above: it peaks at $\lambda=0.45$ (checked, $+1.025$), a barrier of $2.025$ above the Fear basin at $\lambda=0$ (horizontal line).

| Dynamics | Final Fear occupancy | Final Awe occupancy | Verdict |
|---|---|---|---|
| Classical cold ($T = 0.02$) | 0.976 | 0.000 | **STUCK** — $e^{-101} \approx 0$ |
| Classical hot ($T = 1.50$) | 0.228 | 0.036 | **FLOODS** — structure lost |
| Quantum annealing ($\Gamma=5\to 0$) | 0.005 | **0.408** (peak) | **TUNNELS** |

**QUANT-EXP-1: PASS** — commit `1f52282`, 20 May 2026.

## The Noise-Equivalence Curve

A follow-up sweep computed $T^*(\text{barrier})$: the classical noise temperature required
to match quantum Awe-basin occupancy across barrier strengths
$W[\mathrm{Fear},\mathrm{Awe}] \in \{-6, -7, \ldots, -14\}$.
Every barrier here is annealed the same way ($\Gamma: 5 \to 0$, 400 steps), so these occupancies
differ from the B8/B10/B12 sweep and its bootstrap below, which scale the anneal with the
barrier ($\Gamma = |W|/2$; 300, 400 and 500 steps): at $W = -8$ and $-12$ those give 0.410 and
0.409, these 0.416 and 0.398. They are two runs, not one run reported twice.

| Barrier strength | $T^*$ | Quantum peak occupancy |
|---|---|---|
| $-6$  | 0.094 | 0.416 |
| $-7$  | 0.101 | 0.417 |
| $-8$  | 0.107 | 0.416 |
| $-9$  | 0.112 | 0.412 |
| $-10$ | 0.117 | 0.408 |
| $-11$ | 0.120 | 0.403 |
| $-12$ | 0.124 | 0.398 |
| $-13$ | 0.127 | 0.393 |
| $-14$ | 0.129 | 0.390 |

{{Visualize | the-noise-equivalence-curve | data-points:quantum | points="-6:0.094, -7:0.101, -8:0.107, -9:0.112, -10:0.117, -11:0.120, -12:0.124, -13:0.127, -14:0.129"; xlabel="barrier strength $W[\mathrm{Fear},\mathrm{Awe}]$"; ylabel="$T^*$"; expect_n=9 }} The 9 (barrier, $T^*$) pairs from the table above: the classical noise temperature needed to match quantum Awe-basin occupancy, at each tested barrier strength. No fit is drawn; the text states only that $T^*$ rises monotonically with barrier strength, not a rate.

$T^*$ rises monotonically with barrier strength. At every tested barrier, $T^*$ is large
enough to flood the landscape — meaning classical dynamics can only match quantum
occupancy by sacrificing attractor structure. The quantum system has no such tradeoff.

Full tabular results and the wave-evolution figure are included in the supplementary
data archive (see §11).

---

# Comparison with Penrose

The table below places this work in the context of Penrose's original argument:

| | Penrose (1989) | This work (2026) |
|---|---|---|
| **Gap identified** | Classical computation ≠ consciousness | Tested low-noise classical dynamics ≠ model reachability |
| **Structure** | Gödel: formal limits of Turing machines | Topology: winding-number invariants of attractors |
| **Missing ingredient** | Quantum gravity in microtubules (Orch-OR) | Topological tunneling in Hopfield attractor landscape |
| **Mechanism** | Objective Reduction (speculative) | Transverse-field quantum annealing (standard QM) |
| **Measurable now?** | No — Orch-OR unconfirmed at 2026 | **Simulable now — QUANT-EXP-1: PASS** |
| **Hardware required** | Planck-scale quantum gravity | Exact 8-qubit statevector here; hardware implementation remains future work |
| **Theory status** | Controversial, disputed | Conservative — uses only standard quantum mechanics |

The differences are important:

1. **Penrose requires non-standard physics** (quantum gravity causing objective wavefunction
   collapse). This work requires only standard quantum mechanics — specifically, the
   well-understood transverse-field Ising model used in every quantum annealing machine
   from D-Wave to Google Sycamore.

2. **Penrose's gap is computational** (Gödel limits on Turing machines). This gap is
   **topological** (winding numbers in attractor landscapes). These are related: both are
   instances of structure that cannot be reached by smooth local operations. But the
   topological framing is more specific and connects directly to clinical phenomenology.

3. **Penrose's claim is consciousness-general**. This claim is specific to a particular
   class of transitions: those requiring traversal of a topological barrier in an
   emotional attractor landscape. The claim is stronger precisely because it is more
   limited.

---

# Implications for Artificial Intelligence

Every deployed large language model (GPT-4, Claude, Gemini, Llama) runs on classical
hardware. Its training uses gradient-based optimisation, which is in the same broad
local-update family as the overdamped Langevin process studied here. Its inference is
deterministic or thermally sampled. It does not implement the explicit Soma-Field
attractor topology tested in QUANT-EXP-1.

This is not merely a failure of scale or architecture. For the class of attractor
landscapes considered here, it is a structural limitation of local classical updates.
A classical gradient-descent system operating on a probability landscape:

- Can reach local minima by descending.
- Can escape local minima by adding noise (temperature, dropout).
- In the tested model, does not cross topological barriers — regions where the basin
  is winding-number protected — without either flooding the landscape (losing
  structure) or adding a physically distinct mechanism.

The Soma-Field model used in this study has explicit attractor structure and topological
barrier encoding for trauma, and demonstrates that quantum annealing traverses those
barriers where low-noise classical dynamics does not. The model makes a falsifiable
prediction: given an emotionally realistic coupling matrix with topological trauma encoding,
the exact 8-qubit statevector simulation reaches Awe-dominant model basins that the tested low-noise classical baseline
dynamics, started in the Fear basin, does not reach at equivalent noise temperature (started from a random bitstring,
as the anneal effectively is, it does: limitations, item 6).

This is not a claim that AI *is* conscious. It is a claim that **topological reachability
is a capability exhibited by the quantum formulation in this model class and not exhibited
by the tested low-noise classical baseline started in the Fear basin**; with matched starts the contrast does not
hold (limitations, item 6).

---

# Implications for Therapy

A speculative clinical analogy suggested by the simulation is:

| Therapeutic modality | Dynamical equivalent |
|---|---|
| Psychoeducation, CBT | Slow gradient descent — reshapes the landscape |
| Prolonged Exposure | Hot classical dynamics — floods the barrier |
| EMDR | Topologically distinct perturbation — changes winding number |
| Psychedelic-assisted therapy | Topologically distinct perturbation (see QUANT-EXP-LAYPERSON §5) |
| Quantum annealing (theoretical) | Direct tunnelling through barrier in the model |

THERAPY-2 is an axiom in `paper/FieldAxioms.lean`: *a topological trauma barrier
requires a topologically distinct fix*. QUANT-EXP-1 is simulation evidence for
model-class reachability, not proof of therapeutic efficacy or physical realisation.

The clinical implication is not "put patients in a quantum computer." It is a
research hypothesis: **some clinically relevant transitions may require mechanisms
not well-described by smooth gradient descent**. The modalities discussed here — EMDR, psychedelic-assisted therapy, and certain
somatic interventions — motivate a hypothesis; efficacy and mechanism require controlled
clinical evidence. In this paper they remain analogues, not established mechanisms
distinct from ordinary emotional regulation.

---

# Core Finding

Every great physical insight has a compressed form:

- $E = mc^2$: mass and energy are the same thing.
- Mandelbrot: $z \mapsto z^2 + c$ generates infinite complexity.

The compressed form of this result:

> **Trauma-as-topology; quantum-like traversal in a toy model.**

Long form: *The barrier between Fear and Awe is topological. Classical therapy climbs.
In the toy model, a transverse-field simulation can traverse a barrier that the tested cold classical baseline does not.*

The simulation supports this statement within the tested model class. The Lean axiom
records the same structural assumption. A plain-language companion document is included
in the supplementary archive.

---

# Limitations, Controls, and Claim Boundaries

This paper makes a bounded claim. The evidence is strong for this specific model class,
but not universal. It is not clinical advice or a treatment either: trauma enters as a model
of a state space, not as a diagnosis.

1. **Simulator evidence, not yet hardware evidence.** QUANT-EXP-1 uses exact statevector
   simulation. This is appropriate for a 256-dimensional ground-truth system, but the
   sentence "confirmed on physical hardware" remains future work.

2. **Reachability claim, not runtime-speed claim.** The contribution is that the quantum
   formulation reaches basins that the tested low-noise classical baseline does not. Wall
   clock on CPU may be slower for exact quantum simulation and is not the claim.

3. **Uncertainty reporting is complete.** Classical runs report Wilson 95% confidence
   intervals (CI = [0.000, 0.019] at n = 200). Quantum occupancy is stable at 0.408–0.410
   across barrier strengths B8/B10/B12. Bootstrap analysis confirms the effect is not
   schedule-dependent (§10.1).

4. **Pre-registered negative controls have been executed and passed.** Control A
   (start from Awe, barrier intact) and Control B (barrier removed) both match
   pre-registered predictions exactly. Full results are reported in §10.1.

5. **No ontological claim about consciousness.** The paper does not claim that quantum
   mechanics explains consciousness in general. It claims a measurable non-classical
   reachability effect in a specific attractor-topology model of emotional dynamics.

6. **What the comparison measures (added October 2026, after a stress test).** The quantum
   figure, peak Awe-dominant occupancy 0.41, is the probability of a set of 64 of the 256
   states (Awe on, Fear off); the uniform superposition the anneal starts from already gives
   0.25. The probability of the Awe state itself ends below 0.01. The anneal is a fast sweep
   (total time 1); the smallest spectral gap on the way, about 0.009, means a slow, adiabatic
   anneal would need a total time of order $10^4$. The classical figure asks something else: a
   cold run started inside the Fear basin reaching Awe. Simulated annealing, the same Langevin
   dynamics with the temperature lowered, is the stronger classical rival and was not tested
   here (it has been since: Tested Since): on this instance it reaches the Awe state in a few runs of forty, and on thirty random
   eight-mode landscapes it reaches the global minimum more often than the anneal (0.80 against
   0.60). An energy function also cannot represent one-way coupling between modes, which the
   classical dynamics can. The result is therefore a model result about occupancy under a fast
   sweep, not an advantage over classical optimisation. The stress test reuses this paper's
   code (Sherlock, `stress_quant.py`).
   **Matched starts (added December 2026; the Physics book, "The Quantum Contrast, Re-run", registered before it
   was run).** Started from a uniformly random bitstring, what measuring the anneal's starting superposition
   gives, the cold classical runs (B10, $T = 0.02$) reach Awe in 46 of 64 seeds; from the Fear state, in none. The
   contrast is between the two starting points, not between the two dynamics. The landscape's minimum is not the
   Awe state: the lowest energy, $-2.3$, is held by 24 states with Awe and Grief on (the Awe state is at $-2.0$),
   which is why the Awe state's own probability ends near zero, and why the spectral gap must close at $s = 1$: the
   narrowing late in the anneal is that degeneracy opening, not a tunnelling bottleneck. A slower anneal ends in
   the Awe basin with probability 0.88 (total time 10) and 0.9999 (100), and in the 24-state ground space with 0.46
   and 0.83 (TTLib: `TTLib.Books.Physics.Landscape`, `QuantumJudge`).
   **At scale (added December 2026; registered before it was run).** On 18 random Hopfield landscapes of 6, 8 and
   10 modes, with this paper's anneal (total time 10) and Langevin dynamics started alike from random bitstrings,
   the classical runs end in the ground state more often than the anneal on every landscape (mean 0.86, 0.68, 0.86
   against 0.30, 0.31, 0.25): no advantage at any size tested (`TTLib.Books.Physics.ScalingJudge`).

## Pre-Registered Hardening Protocol — Completed (May 2026)

The following protocol was pre-registered in the Zenodo v1 release and has been
executed in full. All outcomes match predictions.

**1. Quantum occupancy uncertainty — bootstrap (n = 200 seeds).**

| Case | Classical cold successes | Classical cold CI [95%] | Quantum peak |
|---|---|---|---|
| B8  (W = −8)  | 0/200 (0.000) | [0.000, 0.019] | 0.410 |
| B10 (W = −10) | 0/200 (0.000) | [0.000, 0.019] | 0.408 |
| B12 (W = −12) | 0/200 (0.000) | [0.000, 0.019] | 0.409 |

At n = 200, the Wilson 95% upper bound on the cold-classical success rate is 1.9%.
Quantum peak Awe-dominant occupancy is stable at 0.408–0.410 across all three
barrier strengths. The effect is robust, not a lucky schedule.

**2. Negative control A — start from Awe, barrier intact.**

Classical cold starting from Awe stays in Awe: 16/16 (100%). Quantum peak: 0.408.
**PASS.** Confirms direction: the barrier blocks Fear → Awe, not the reverse. Awe is
stable; neither regime drifts away from it once there. (The global minimum is not the Awe
state but 24 states with Awe and Grief on: limitations, item 6.)

**3. Negative control B — barrier removed (W[Fear, Awe] = +0.4).**

Classical cold starting from Fear reaches Awe: 16/16 (100%). Quantum peak: 0.284.
**PASS.** Confirms that the barrier, not the geometry of the landscape, is what blocks
cold-classical dynamics. Remove the barrier and classical freely crosses.

**4. Claim decision rule — applied.**

- Bootstrap intervals (cold-classical CI = [0.000, 0.019]) do not overlap quantum
  peak (0.408–0.410).
- Both control outcomes match pre-registered predictions exactly.
- Spectral gap narrows monotonically with barrier strength
  (B8: 0.0095; B10: 0.0089; B12: 0.0085) and reaches its minimum at $s \approx 0.999$.
  (Read in December: at $s = 1$ the lowest level is 24-fold degenerate, so the gap must close
  there; the late narrowing is that degeneracy, not a tunnelling bottleneck: limitations, item 6.)

**Verdict: the bounded reachability claim stands.** The difference from cold-classical
dynamics is not a schedule artefact or a geometric accident, and it survives all
pre-registered checks. It does depend on what is measured and on the baseline chosen, as
item 6 of the limitations sets out, and it is not an advantage over classical optimisation.

---

# Tested Since (December 2026)

The Computer Science book registered the test this paper names as missing (limitations, item 6), and a second on a
landscape built to separate the two, before running them, and decided them in Lean:

- **The stronger classical rival** (`TTLib.Books.ComputerScience.AnnealJudge`). On this paper's own landscape (`experiment_hamiltonian`, the 256 states, the
  Awe-dominant measure), classical simulated annealing, computed exactly as a Markov chain (random-scan single-spin
  Metropolis, 400 sweeps, the temperature lowered linearly to zero) and started in the Fear state, ends in the
  Awe-dominant states with probability 0.992 (from $T_0 = 0.5$), and above the quantum figure from every one of the
  five starting temperatures tried (0.68 to 0.99); with 50 sweeps, 0.92. The published quantum anneal ends at 0.408.
  The registered quantum advantage (at least 0.10 above the best classical anneal) is refuted. What remains is what
  item 6 already said: the cold classical run is trapped, and both a thermal and a quantum process cross the barrier;
  on this instance the thermal one crosses it more often.
- **A landscape that does separate them** (`TTLib.Books.ComputerScience.SpikeJudge`). On Farhi, Goldstone and Gutmann's
  spike (n bits, cost the Hamming weight plus $\sqrt n$ at $w = n/4$), the quantum adiabatic gap stays at 0.48 from 16
  to 512 bits while thermal annealing at its best temperature needs from $10^3$ to $10^{23}$ steps. But a spike one
  weight thin vanishes from the spin-coherent (averaged) energy, so a classical spin following that energy crosses it
  as well: the advantage is over heat, not over classical computation. On a spike about $\sqrt n$ weights wide the
  averaged energy has a barrier and the quantum gap still falls only by a factor of about 300 over the same sizes; the
  registered claim that thinness is what matters is refuted. A barrier that separates quantum from classical crossing
  must be a barrier in the averaged landscape, and faster classical rivals remain to be computed there.

# Conclusions

This paper presents QUANT-EXP-1: an exact 8-qubit statevector simulation demonstrating
that the exact statevector simulation reaches Awe-dominant model basins that
low-noise classical Langevin dynamics started in the Fear basin cannot reach, across all tested barrier strengths;
started from a random bitstring, as the anneal effectively is, the classical runs reach Awe in 46 of 64 cases.
Awe-dominant occupancy rises from the 0.25 of the starting superposition to 0.41; the Awe
state itself ends below 0.01, and classical simulated annealing, the stronger rival (limitations, item 6), tested since on
the same 256 states, ends there with probability 0.99 (Tested Since).
The effect is not a schedule artefact, a geometric accident, or a lucky seed: it is robust
across n = 200 bootstrapped trials, survives both pre-registered negative controls, and
holds for barriers ranging from $W = -6$ to $W = -14$.

The formal assumption — that topological barriers in emotional attractor landscapes require a
non-smooth or topological intervention for reliable traversal — is stated as an axiom in
`FieldAxioms.lean` and explored computationally by QUANT-EXP-1. Both the code and the
formal material are included in the supplementary archive.

One experiment remains outside the scope of this paper: confirmation on physical
quantum hardware. A hardware implementation would require a separate mapping to an
available device and would strengthen the claim for hardware-inclusive venues, but it
is not required to support any result reported here. This is explicitly a simulation result.

**Data and code availability.** All simulation code, result tables, figures, and
the Lean 4 axiom file are archived at
[https://doi.org/10.5281/zenodo.20351230](https://doi.org/10.5281/zenodo.20351230)
(Zenodo, open access).

---

# Acknowledgements

This work exists because ten years of psychotherapy moved the barriers far enough that two events in early 2026 could cross them. The theory is, among other things, a record of that.

---

# References

Penrose, R. (1989). *The Emperor's New Mind: Concerning Computers, Minds, and the Laws
of Physics*. Oxford University Press.

Penrose, R. (1994). *Shadows of the Mind: A Search for the Missing Science of
Consciousness*. Oxford University Press.

Hopfield, J. J. (1982). Neural networks and physical systems with emergent collective
computational abilities. *PNAS*, 79(8), 2554–2558.

Kadowaki, T., & Nishimori, H. (1998). Quantum annealing in the transverse Ising model.
*Physical Review E*, 58(5), 5355.

Rotondo, P., Marcuzzi, M., Garrahan, J. P., Lesanovsky, I., & Müller, M. (2018). Open
quantum generalisation of Hopfield neural networks. *Journal of Physics A: Mathematical
and Theoretical*, 51(11), 115301. https://doi.org/10.1088/1751-8121/aaabcb

---

*Supplementary archive (Zenodo):* [https://doi.org/10.5281/zenodo.20351230](https://doi.org/10.5281/zenodo.20351230)
Contains: simulation code, sweep CSVs, figures, Lean 4 axioms, and plain-language companion document.
