::: claim-panel
::: proved
**What is checked here**

- In a finite exact potential game, pure Nash equilibria are exactly the local maxima of the potential $\Phi$;
  with $H=-\Phi$ they are Hopfield-style minima `derived-under-assumptions`
- Symmetric pairwise binary-action games under asynchronous best response descend the energy
- Rock–paper–scissors has no scalar potential: the negative control every economics-field model must pass
- `propagator_beats_classical` is arithmetic: a cost $N^2$ below $N^2K$ when $0<N<K$; no market efficiency follows
- No real `sorry` in the programme's Lean since {{When no-real-sorry}}; no investment or regulatory advice
:::

::: numerical-hits
**What would break it**

- Barrier heights fail to predict equilibrium selection in laboratory games with known payoffs
- Spectral concentration predicts liquidity stress no better than standard volatility measures
- Criticality "precursors" explain past crashes but fail out of sample
- A public risk metric is gamed until it measures nothing (reflexivity)

*Exact potential games license exact energy language; general games do not.*
:::
:::

# I · The One Field Equation

Every sheet of the series carries the same equation, in the same place; this one reads it for economics. The full
sheet is the Gateway's (Book 1).

{{Eq master-helmholtz | where=none}}

Economic disturbances propagate: a central-bank announcement, a margin change, a default cascade, a liquidity
withdrawal. The propagator is a resolvent of adjustment, not an equilibrium oracle.

# II · The Market Propagator

**G-ID:** $G$ as the transmission of valuation `open-hypothesis`. Its line: Nash equilibria correspond to minima of
$H$ **only for potential games**. The zoom runs from the group and the city to the civilisational economic landscape:
market microstructure, institutional coordination, populations of players.

# III · The Equilibrium Is Not Where You Think

A Nash equilibrium is a solution concept, not a story of arrival: no player can profitably deviate alone. It says
nothing of how play gets there. The slogan "Nash equilibrium = Hopfield minimum" is useful **only after repair**.

- **Game theorists:** equilibrium selection as a landscape problem; multiple equilibria as basins separated by
  barriers
- **Financial economists:** not whether a crash *is* a phase transition, but whether critical slowing down,
  growing correlation and closing gaps help predict stress
- **Behavioural economists:** loss aversion, framing and present bias already have rigorous models; field language
  must add, not rename
- **Not a policy manual:** "minimum regulatory intervention strength" is a model term

**What counts as an economic field?** Not a substance: a modelling stance. Choose a state space, define couplings,
specify how impulses enter, study the response. Input–output economics, impulse responses and production networks
already do this; a common grammar can conceal different mechanisms.

# IV · Beside Existing Dynamics, Not Above

DSGE models already specify shocks, states and policy rules; industrial organisation has entry deterrence; finance
has runs and funding spirals. Four possible contributions:

1. **Metastability, treated in common:** occasionally binding constraints, deterrence and runs as basins and
   barriers in one vocabulary
2. **Memory:** Markov models compress history into the state; credit histories, reputations, habits and
   institutions remember more, a kernel's work
3. **Scale:** micro choices, firm networks, sectors, markets, national policy and supply chains interact; the tools
   exist per level, the cross-scale bridges are thin
4. **Auditability:** the evidence labels force each borrowed term to show its status

**Rationality is not caricatured:** dynamic programming, stochastic games and adaptive learning are economics
already. "Somatic" here is historical and methodological: the economics book is one domain translation of a
programme that began with the body.

# V · Exact Where Exact

In a finite exact potential game, for every player $i$, every $s_{-i}$ and every pair $a_i, b_i$,

$$u_i(a_i,s_{-i})-u_i(b_i,s_{-i})=\Phi(a_i,s_{-i})-\Phi(b_i,s_{-i}).$$

No unilateral move raises a payoff exactly when none raises $\Phi$; set $H=-\Phi$. **Rosenthal's congestion games**
are the canonical case. For symmetric pairwise binary actions,

$$H(s)=-\frac12\sum_{i,j}W_{ij}s_is_j-\sum_i b_is_i,$$

and myopic asynchronous best responses descend it.

**The common overstatement:** symmetrise a payoff matrix and call it a Hopfield energy. That changes the game.
Economic conflict often lives in the **antisymmetric part**: bargaining, auctions, contests, arms races. Games
decompose into potential, harmonic (cyclic) and non-strategic components; replicator dynamics climb a potential but
cycle in the harmonic part.

- **Spectral gaps** control convergence and metastability; a small gap means a fragile coordination
- **Risk dominance and basin size:** stochastic stability selects the risk-dominant equilibrium
- **Logit quantal response:** a rationality parameter as an inverse temperature
- **Bounded rationality is not just noise:** attention, misspecified beliefs, social learning, affective salience
- **The Prisoner's Dilemma:** one-shot cooperation is not a Nash attractor; it lies uphill from individual
  incentives. Repetition, reputation or a changed payoff makes it one
- **Mechanism design** as landscape engineering; but **a stable attractor is not automatically good**: collusion,
  monopoly, discrimination and inefficient conventions are stable too

# VI · Worked Examples, From Congestion to Cycles

- **Road congestion:** the clean case; route changes move the Rosenthal potential exactly
- **Local public goods:** potential-like when spillovers are symmetric
- **Cournot oligopoly:** sometimes potential under restrictive demand and cost conditions
- **Auctions:** Bayesian equilibria of beliefs and information; an energy over bids misses them
- **Matching markets:** stability is about blocking pairs, not unilateral gradients
- **Rock–paper–scissors:** the incentive field curls; no potential
- **Zero-sum security games:** a saddle of the value function, not a common minimum
- **Mixed strategies** and **boundary equilibria** (capacity, non-negativity) need more than first-order conditions

**Classes for future work:** A, exact potential (exact after a sign change); B, near-potential; C, cyclic or
zero-sum (the analogy fails).

# VII · Three Agendas and a Future Paper

- **Laboratory games** with known payoffs: classify each (exact, ordinal, weighted potential, or not), estimate
  barriers on the profile graph, test whether barrier height predicts equilibrium selection
- **Complexity:** potential games guarantee pure equilibria under finite improvement paths, but convergence can be
  slow; local search can be hard
- **Institutional design:** if the landscape can be estimated, target the smallest modification that changes
  stability, with legitimacy and distribution kept in view

**A future economics anchor paper,** definitions first: (1) the finite theorem on the unilateral-deviation graph;
(2) continuous games with $\nabla_i u_i=\alpha_i\nabla_i\Phi$ on compact convex sets; (3) the counterexamples:
rock–paper–scissors has no potential, a zero-sum game a saddle; (4) dynamics: when the potential is a Lyapunov
function, when logit play has a Gibbs stationary distribution; (5) empirical definitions: barrier height as the
minimum maximal energy along paths, basin volume under an initial distribution. Modest, and valuable: it would say
exactly when the identification is a theorem, an approximation, or wrong.

# VIII · Equilibrium Concepts Not to Confuse

Pure, mixed, Bayesian, subgame-perfect, sequential, correlated, evolutionarily stable, competitive. **Correlated
equilibrium** needs a mediator and a joint distribution; **subgame perfection** needs time and credible threats that
an energy over terminal profiles misses; **general equilibrium** has prices, endowments and market clearing, and
its welfare theorems depend on convexity. These distinctions protect against false victories.

# IX · Markets Near Criticality

Markets are coupled systems with feedback: a fall in one price forces sales of another. Econophysics found heavy
tails, volatility clustering and long-range dependence. A phase-transition claim must name an **order parameter**,
a **control parameter**, a **susceptibility** and a **test**.

- **Signatures:** correlation length grows, susceptibility rises, recovery slows
- **"Correlation length"** must be translated: sectoral, balance-sheet, derivative-exposure or ownership distance
- **Temperature is not volatility:** it is a reduced-form parameter for noise, disagreement and leverage
- **Cascades can be landscape escapes without being thermodynamic:** runs, margin spirals, fire sales
- **The Lucas critique and reflexivity:** agents who know the rule change behaviour before the threshold
- **Panic is a coordination state,** not irrational noise; **affect** means embodied agents and algorithms trained
  on them, not an index that feels fear
- **The broadcast warning:** the cost theorem holds when $0<N<K$; an example with millions of listeners and five
  steps cannot be justified by it

**What financial economists can take** `interpretive`: dense common signals (prices, central-bank announcements,
benchmark rates, public stress tests) coordinate many agents faster than pairwise updating; they stabilise or
destabilise depending on incentives (a public backstop halts a run, a mark-to-market shock feeds one); and
distributing a global signal costs differently from computing it truthfully. **Institutions are couplings:** an
exchange rule, a circuit breaker, a margin model, a settlement cycle or bankruptcy law damps, delays, reroutes or
concentrates cascades; a topology of markets is a topology of legally structured obligations, not only of price
correlations `open-hypothesis`.

**Intervention, in its limited sense:** a market trapped in a run, a frozen credit market or a collusive convention;
an intervention as a source term or a parameter shift, failing below some scale and changing regime above it
`open-hypothesis`. Plausible, and not a recommendation. **Empirical projects,** each narrow: time-varying correlation
networks against volatility metrics; order-book basins and depth imbalance; clearing networks with default
thresholds; agent-based markets with known landscapes. **Normatively:** crashes redistribute wealth, work, housing
and trust; preventing every local failure breeds moral hazard. Attractor depth is descriptive, not normative.

# X · A Measurement Protocol

1. **Pick a domain,** never "the market": an order book, a repo network, a sovereign-bond market
2. **Define the state vector:** depth, arrival and cancellation rates, signed flow, spreads, leverage
3. **Define the coupling:** correlation is not coupling (a shared macro factor, rebalancing, common ownership)
4. **Name order parameters:** the largest eigenvalue, a liquidity network's connectivity, a common-mode share
5. **Name precursors:** variance, autocorrelation, slower recovery, shrinking depth
6. **Out of sample:** explaining 2008 or March 2020 afterwards is not enough
7. **Interventions:** a halt changes time and information; a facility changes funding
8. **Reflexivity:** a published gap measure becomes a target
9. **Ethical review:** crisis prediction moves markets and redistributes losses

**Microfoundations decide the remedy:** balance-sheet constraints point to capital and liquidity; information
cascades to disclosure; behavioural channels to framing. No universal crash formula.

# XI · Boundary Conditions Are Economic Content

A budget constraint, limited liability, a margin call, a redemption gate, a covenant: economics is largely about
boundaries. A basin shallow without borrowing constraints is deep with them; a value-at-risk rule turns a continuous
fall into a discrete institutional event; an option unnoticed is outside the effective action set. **Epistemic
boundaries:** unpaid care, informal insurance and climate exposure unmeasured are optimised around. **Do not compare
landscapes** until the axes, walls, shocks and observables are named `interpretive`.

# XII · The Papers Behind It

- **The game-theory paper:** the Nash–Hopfield co-identification
- **The economics anchor:** crashes as closing spectral gaps
- **The swarm propagator:** the cost theorem and its limits
- **The experimental-validation paper:** QUANT-EXP-1, simulation not market evidence

# XIII · The Claims, Labelled

- Nash–Hopfield in exact potential games: `derived-under-assumptions`
- General games as Hopfield systems: not claimed
- Crashes as phase transitions: `open-hypothesis`
- Barrier-based equilibrium selection: `open-hypothesis`, testable in the laboratory
- QUANT-EXP-1: `simulated`
- Investment, legal or regulatory advice: none
