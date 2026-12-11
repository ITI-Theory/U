::: claim-panel
::: proved
**What Lean checks here**

- `propagator_beats_classical`: $N^2 < NK$ when $K > N$; `breakeven_at_N` at $K = N$;
  `classical_wins_single_round` at $K = 1$ (`kernel-verified`)
- `jam_resistant`: `propagatorStep G s = G.mulVec s`, by `rfl`: no communication once $G$ is local
- `correspondence_principle`: FM-HN equals the baseline Hopfield network at zero limbic field
- Datatypes, reductions and arithmetic; not that a strategy is wise or a model true
- No real `sorry` since {{When no-real-sorry}}
:::

::: numerical-hits
**What it does not establish**

- Global minimum-energy coordination: only under the named hypothesis `GreenMinimises`
- Any systems speed-up: setup, storage ($O(N^2)$ for a dense $G$) and updates are uncounted
- That emotion is verified: "Verified Emotional Computing" is a design ambition
- An alignment method: landscape compatibility is a research framing
- A clinical device, or a theorem prover for biology

*The next benchmark is mundane: coordination tasks with known geometries, against real baselines.*
:::
:::

# I · The One Field Equation

Every sheet of the series carries the same equation, in the same place; this one reads it for computing. The full
sheet is the Gateway's (Book 1).

{{Eq master-helmholtz | where=none}}

Here the propagator is a software interface: given a state and a source, return the response; its contract is its
type, its cost and its evidence label.

# II · {{Book computer-science | form=gid_name}}

**G-ID:** {{Book computer-science | form=gid_term}} `derived-under-assumptions`, with its update:

{{Eq linear-update | where=none}}

The scale note runs from cellular signalling through local circuits to flocks and crowds: proof kernels, local
software agents, organism-scale affect models, dyads and multi-agent swarms. Computer science has always replaced
vague competence with a specification; affect has become operational in ML (reward, preference, sentiment) without
becoming formal. The volume puts the formal parts of an affective-field model into a checked surface and labels the
rest.

# III · "Verified Emotional Computing"

The title phrase is not a claim that emotion has been verified. It names a design ambition: put the formal parts of
an affective-field model into a machine-checked surface, run the computational parts as reproducible simulations,
and label everything else. A Lean theorem about a real threshold proves a logical split in the model; it does not
prove that consciousness is a threshold crossing in a biological system.

**What it is not:** an AI-alignment solution, a clinical device, a production prover for biology, a model of any
user's feelings. **What it offers:** a layered architecture (state, energy, propagator, source, evidence,
renderer), a lineage (Hopfield to modern attention to FM-HN), a conditional algorithm (the swarm propagator) and a
discipline (labels, ledgers, a checker with an adversary) that ML systems exposing human-state models could adopt.

# IV · USF as Software Architecture

Five responsibilities, five interfaces:

1. **`StateSpace`:** dimensions, units, bounds, observables; a state is a typed vector, not a label
2. **`EnergyLandscape`:** $H$, $W$, barriers, basins; $W$ is the coupling contract
3. **`UpdateKernel`:** a Hopfield step, a modern softmax update, a Langevin step or a Green matrix-vector multiply:
   different answers to "what happens next"
4. **`Source`:** $J(t)$, where the world enters: a sound, a memory, a perturbation, an intention
5. **`EvidenceLedger`:** what ML calls data, validation, test, benchmark, ablation, model card and monitor

and a **renderer** that shows but never decides. The strong metaphysical claim (one field realised across scales)
is not established by software; the pattern survives if the physics fails: typed state, landscape, propagator,
evidence. **The call** is not to replace neural networks by hand-built dynamics, but to put a system's implicit
geometry under version control.

# V · Hopfield, Attention and FM-HN

Hopfield networks make memory geometric: a stored pattern is a basin, recall a dynamic. With symmetric $W$,
asynchronous updates never raise the energy:

{{Eq hopfield-energy | where=none}}

**Modern Hopfield attention:** Ramsauer and colleagues show transformer attention equivalent to a continuous
Hopfield update under their construction; propagator thinking and attention are structurally related
`interpretive`. **The benchmark** places four models side by side (Hopfield 1982, Krotov–Hopfield dense
associative memory, Hopfield 2020, FM-HN) on basin crossing: a simulation, not a general ML result `simulated`.

**FM-HN** adds the limbic state: a modulated temperature $T = T_0 + \sigma\,\phi$ (`modulatedTemp`), and modulated weights. **The invariant
is the test:** set $\phi = 0$ and the FM-HN must equal the baseline; that is a regression test, not prose.
Temperature becomes an affective control surface, weight modulation context-sensitive coupling. A practical start:
a low-dimensional state with operational components, a baseline Hopfield, then the modulation, with dwell times,
transition probabilities and hysteresis as falsifiers.

# VI · Swarm Propagators and Their Cost

A swarm state $s \in \mathbb{R}^N$, a propagator $G \in \mathbb{R}^{N\times N}$, one update $Gs$. Classical message
passing costs $O(NK)$ for $K$ rounds; the dense update $O(N^2)$.

- **Conditional, not inflated:** the propagator wins only when $K > N$ and $G$ is available
- **Uncounted:** distributing or learning $G$, storing it, updating it as geometry changes
- **Operation count is not systems cost:** a matrix-vector multiply is cheap on a GPU, dear on a microcontroller,
  impossible if the network partitions
- **Where it is attractive:** known geometry (a formation, a road network, a wireless environment) where boundary
  conditions matter; in learned latent spaces $G$ must itself be learned
- **The jellyfish drones:** a lead drone as source, followers on response contours: a design sketch

Multi-agent AI often hides its $O(N^2)$ in a server-side attention block; the lesson is honesty about where global
structure lives.

# VII · Lean as a Map

The repository pins `leanprover/lean4:v4.33.0`; Mathlib and physlib at v4.33.0, OSforGFF at a pinned commit.
Build-configuration facts, not proof results. A proof by `rfl` differs from arithmetic, both from an imported
theorem, all from an axiom: for an engineer that is not a defect, it is a map of dependency shapes. Five real
`sorry`s were closed in {{When no-real-sorry}}; none remains, and "everything is proved" stays false while axioms
stand. **Type safety, by analogy:** a checker proves a function never gets a string for an integer, not that the
product is wise.

# VIII · The Operator's Data Architecture

The Soma Field Operator keeps source authority out of the renderer: publication data in `Dist/PAPERS.yaml`, theory
in TTLib and the registries, generated app data, a small runtime contract (`somatic`, `limbic`, `cognitive` in
$[0,1]$). **Lessons for AI interfaces:** a displayed model of user affect must say whether it is measured,
inferred, simulated or interpretive; a confidence score is not an evidence label. Zoom is a typed morphism, not a
camera trick. A coverage list of dedicated and generic scenes keeps a speculative visual system honest.

# IX · Sherlock as Built

Since {{When sherlock-built}} Sherlock is software: a neuro-symbolic compiler for research prose (paper SH1).

- **OpenCyc as a deep embedding:** all of OpenCyc from NextKB, generated into Lean as facts about an opaque
  `Holds mt` $\varphi$, one microtheory to a module
- **Build engineering:** hours and gigabytes per process; Lake has no job limit, so the modules build one process at
  a time, smallest first
- **Search and its limits:** Aesop finds single facts and short chains, not the middle of a long `genls` chain
- **The affidavit as a language:** since {{When affidavits-lean}} a `.aff` beside its document, checked as Lean
  reads it: quotes in the frozen version, theorems that exist and prove what the claim says, falsifiers required
- **The ledger:** every Lean name a document cites, asked of the Lean one module per process; on
  12 October 2026, over the 24 papers of the time, it found 171 citations, 17 disagreeing with the Lean, one a
  theorem proving only `True`

**More of Sherlock:** *numbers as data* (a claim carries a check template, `eq`, `sum`, `diff`, `monotone`, with
the document's numbers, and Lean evaluates it); *types* (`Inst mt c`, the terms an OpenCyc microtheory says are
instances of a collection, each with its proof; a `genls` fact is a coercion, a `disjointWith` fact a refutation);
*structure mapping* (MAC/FAC retrieval and the Structure-Mapping Engine test "the same equation at every scale" as an
analogy claim); *slices first* (develop on a small generated module, release on the full knowledge base). On
12 October 2026: affidavits for all 24 papers of the time, 248 claims, 42 problems in 16 papers, 301
kernel-checked templates.

**For AI researchers:** adversarial evaluation with provenance. A model proposes a claim; an auditor maps it to
declarations, papers, simulations and assumptions; an adversary searches for the fact that would collapse it.
**The security lesson:** generated prose is not trusted input; a claim becomes a record only after parsing, source
resolution and checking, and an agent must not promote an `open-hypothesis` to `kernel-verified`.

# X · Ten Implementation Patterns

1. **The affective state object,** typed by observability: measured, inferred, simulated, interpretive
2. **The propagator adapter:** a function object with input and output shapes, boundary conditions, update and
   storage cost, refresh policy, evidence status
3. **The correspondence test:** a model that contains a simpler one proves it, or tests it (FM-HN at $\phi = 0$)
4. **The falsifier harness:** make the model easy to break: no hysteresis, no dwell-time change, a baseline that wins
5. **The claim compiler:** badges compiled from claim sources (proposition, paper, theorem, simulation, label),
   never written by hand; this is where Sherlock becomes a build tool
6. **Benchmark stratification:** formal, synthetic, task and empirical layers, never one number
7. **Provenance-preserving visualisation:** a visual object knows whether it is formal, sourced, interpretive or
   placeholder, and which scale and projection it shows
8. **Retyping at boundaries:** `memory` at human scale is not `memory` in a flock
9. **Graceful degradation of ontology:** turn off the consciousness claims and the state-space model remains
10. **Adversarial documentation:** every chapter, panel and benchmark says what would make it fail

Proof prefers small exact statements, ML approximate performance; the bridge is not to force one into the other,
but to let each layer be rebuilt and audited on its own: proof, simulation, benchmark, presentation.

# XI · Reading the Swarm Paper, Stratified

Read it as an algorithmic proposal with formal arithmetic support: distribute $G$, then one matrix-vector product.
Not a universal proof that every distributed system has an $O(N^2)$ bound; its displayed result is narrower and more
useful: a crossover, a break-even, a speed-up ratio, a jam-resistance property, each with its conditions.

**Benchmarks in four layers:**

1. **Formal:** the theorems and invariants (the crossover, the correspondence principle)
2. **Synthetic:** toy state spaces where the expected behaviour is known
3. **Task:** coordination with known geometry (formation keeping, coverage, consensus under noise), scored on
   consensus error, formation error, energy, latency and robustness, not on operation count alone
4. **Empirical:** real robots or real users, with setup, storage and refresh costs paid

For the four-model Hopfield benchmark the same split separates executable code from the conceptual claim: in a
stylised landscape a gate moves the state where cold classical relaxations do not; that is the result, and nothing
about general ML follows until the other layers are run.

# XII · The Papers Behind It

- **The Swarm Propagator:** the complexity model and its theorems
- **Experimental Validation:** the four-model basin-crossing benchmark
- **The Synthesis** and **Mathematical Co-identification:** the method and its failure protocol
- **The Soma-Field paper:** the landscape, the coupling contract, the source

# XIII · The Claims, Labelled

- USF as a software architecture, not a completed ontology: `interpretive`
- Lean checks consequences of definitions and axioms: `kernel-verified`
- The swarm comparison, conditional on $K > N$ and an available $G$: `kernel-verified` / `derived-under-assumptions`
- FM-HN reduces to Hopfield at zero field: `kernel-verified`
- The four-model benchmark: `simulated`
- Alignment as landscape compatibility: `open-hypothesis`
- Jam resistance only after $G$ is distributed: `derived-under-assumptions`
- Operator controls are visual state, not clinical measurement: `derived-under-assumptions`
- Multi-agent applications need benchmarks with setup and storage costs: `open-hypothesis`
