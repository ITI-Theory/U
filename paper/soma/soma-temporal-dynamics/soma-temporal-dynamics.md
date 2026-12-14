---
title: "Temporal Dynamics of the Universal Somatic Field: Retarded Propagators, Transition Rates, and the Memory of Feeling"
author: "Alistair Johnson"
orcid: "0009-0007-2194-0850"
institute: "Independent Researcher, Zurich, Switzerland"
date: "2026"
lang: en-GB
abstract: |
  The Universal Somatic Field (USF) has been proposed as a scale-indexed
  field-theoretic architecture. Previous papers have characterised the field's
  attractor structure and Green's-function analogy under stated modelling
  assumptions; Lean 4 support remains theorem-specific rather than a verification of
  the whole physical theory. The present paper develops a time-dependent formulation.
  We derive a model retarded Green's function $G_R(x,t;\,x',t')$, characterise the
  relaxation time $\tau$ of attractor dynamics as a function of the spectral gap,
  and give a Wentzel--Kramers--Brillouin (WKB) estimate for temporal barriers in
  emotional state transitions. We introduce the Somatic Memory Kernel $K(t - t')$ —
  the exponentially decaying influence of past field configurations on present
  dynamics — and propose it as a unified modelling language for autobiographical
  memory, trauma re-experiencing, and conditioned response decay. The
  Field-Modulated Hopfield Network (FM-HN) is extended to include an explicit
  time-dependent forcing current $J(x,t)$, suggesting an optimal-control framing of
  therapeutic intervention. Clinical implications are hypotheses: the paper models
  why trauma processing may be slower than trauma formation, and it interprets the
  window of tolerance as a temporal bandwidth constraint on the retarded propagator.
keywords:
  - temporal dynamics
  - retarded Green's function
  - somatic field theory
  - emotional transition rates
  - trauma well
  - memory kernel
  - WKB approximation
  - therapeutic window
  - time-dependent forcing
bibliography: ../../bibliography.bib
csl: ../../apa-7th.csl
ai-use: |
  During the preparation of this work the author used GitHub Copilot (in Visual Studio Code) in order to draft, edit and check the text, format the citations and check each reference against Crossref, draw the figures from the
  paper's own equations and write and check the Lean 4 formalisation, and Google Search's AI Mode and NotebookLM
  in order to discuss and test the ideas while developing them. After using these tools, the author reviewed and
  edited the content as needed and takes full responsibility for the content of the published article.
---

# Introduction: Time in the Somatic Field

The Universal Somatic Field has been introduced and developed across a series of
papers that have, with one exception, characterised it in the *stationary* regime:
attractor basins, energy landscapes, phase transitions at critical thresholds. The
exception is the exact 8-qubit statevector simulation QUANT-EXP-1
[@johnson2026quantum], which probed model-class reachability across energy barriers
and found successful reachability for the quantum-adjacent pathway where the cold
classical baseline failed in the tested cases.

But the stationary picture is incomplete. Real emotional life is not stationary. A
person moves through emotional states; those states influence each other across time;
past experiences leave traces that modulate present dynamics. The somatic field is not
just a landscape — it is a trajectory through a landscape, and the trajectory has a
velocity, an inertia, and a memory.

This paper develops a time-dependent formulation of the USF. The central object is
the **retarded Green's function** $G_R(x,t;\,x',t')$: the response of the somatic
field at position $x$ and time $t$ to a perturbation applied at position $x'$ at
the earlier time $t' < t$. The retarded Green's function is the causal propagator — it
encodes only the past influence on the present, respecting the arrow of time. It is
the natural object for describing memory, temporal integration, and the decay of
emotional states.

The retarded propagator is not a new concept in physics; it is a standard tool in
quantum field theory, classical electrodynamics, and the theory of open quantum
systems. Its application to emotional dynamics is, however, new. The consequences
are potentially clinically relevant: they give model-level quantitative meaning to concepts such as
the window of tolerance, the rate of trauma formation, the speed of therapeutic
change, and the timescale of emotional memory consolidation.

## Organisation of the Paper

Section 2 derives the retarded Green's function from the time-dependent somatic
field equation. Section 3 introduces the Somatic Memory Kernel and shows how it
unifies autobiographical memory, trauma re-experiencing, and conditioned response
decay. Section 4 develops the WKB estimate of the temporal barrier in emotional
state transitions. Section 5 extends the FM-HN to include time-dependent forcing
and formulates therapeutic intervention as an optimal control problem. Section 6
draws clinical implications. Section 7 places the results in the context of the
broader USF programme.

# The Time-Dependent Somatic Field Equation

## The Field Equation

The stationary somatic field equation (introduced in the companion papers) is:

$$(\nabla^2 + k^2)\,\Phi_{\mu\nu}(x) = -J_{\mu\nu}(x)$$

{{Visualize | the-field-equation | function-plot:wave | f="cos(k*x)/(4*pi*x)"; vary=k:1,2,4; x=[0.2,10]; xlabel="distance from source"; ylabel="$\Phi$ response"; label=fig:temporal-helmholtz-response }} The static Helmholtz field equation represented by its radial Green-function response: a source produces an oscillatory field whose envelope decays with distance.


where $\Phi_{\mu\nu}$ is the somatic tensor field, $k$ is the wavenumber
(scale-dependent via the Zoom Operator $\Lambda$), and $J_{\mu\nu}$ is the source
current encoding sensory input, motor output, and interoceptive signal.

The full time-dependent generalisation replaces the spatial Laplacian with the
d'Alembertian:

$$\left(\frac{1}{v_s^2}\frac{\partial^2}{\partial t^2} - \nabla^2 + k^2\right)\Phi_{\mu\nu}(x,t) = -J_{\mu\nu}(x,t)$$

{{Visualize | the-field-equation | spectrum:wave | f="sin(2*pi*f0*t)"; f0=0.5; x=[0,8]; n=512; fmax=2; peaks=1; expect_peak=0.5; xlabel="time"; label=fig:temporal-wave-operator }} The wave-operator version admits propagating oscillations; the illustrative signal has the checked temporal frequency $f_0=0.5$.


where $v_s$ is the somatic field propagation velocity — the speed at which
a perturbation in one part of the field influences another part. In neural tissue,
$v_s$ is determined by the conduction velocity of the electromagnetic field in
the medium and the coupling constants of the somatic interaction; it is bounded
above by the speed of light and below by the slowest neural conduction velocity.

The $k^2$ term acts as an effective mass: it prevents the field from propagating
freely to arbitrarily large distances and introduces a characteristic length scale
$\ell = 1/k$ beyond which field correlations decay exponentially. This length
scale is the somatic correlation length — the spatial range over which different
parts of the field influence each other. As the system approaches the consciousness
threshold $T_c$, $k \to 0$ and $\ell \to \infty$: the correlation length diverges,
signalling the onset of global integration.

## The Retarded Green's Function

As a memory in real time the field needs the damping term of the master equation's
extension, $\gamma\,\partial_t\Phi$, with $\gamma$ the medium's dissipation (the memory
kernel, below, shows why). The retarded Green's function $G_R(x,t;\,x',t')$ of the
damped equation satisfies:

$$\left(\frac{1}{v_s^2}\Big(\frac{\partial^2}{\partial t^2} + \gamma\,\frac{\partial}{\partial t}\Big) - \nabla^2 + k^2\right)G_R(x,t;\,x',t') = \delta^{(3)}(x - x')\,\delta(t - t')$$

{{Visualize | the-retarded-greens-function | function-plot:wave | f="where(x>=0, exp(-k*x), 0)"; vary=k:0.5,1,2; x=[-2,8]; value_at=-1; expect_value=0; xlabel="retarded time $t-t'$"; ylabel="$G_R$"; label=fig:temporal-retarded-green }} A causal slice of the retarded Green function: the response is zero before the source time and then decays forward. The program checked the pre-source value.


with the causal (retarded) boundary condition:

$$G_R(x,t;\,x',t') = 0 \quad \text{for } t < t'$$

{{Visualize | the-retarded-greens-function | function-plot:soma | f="where(x<0,0,1)"; x=[-3,3]; value_at=-1; expect_value=0; xlabel="time order $t-t'$"; ylabel="retarded support" }} The retarded boundary condition as a step: the propagator has no support when the observation time precedes the source time. The program checked the future side is zero.

The retarded condition is the mathematical statement that effects follow causes:
the somatic field at $(x,t)$ can be influenced only by sources at earlier times
$t' < t$, never by future events.

In the homogeneous, isotropic case (uniform medium, no preferred direction),
writing $G_R = e^{-\gamma\tau/2}\,g$ turns the damped equation into the undamped one
for $g$, with the effective mass $\mu^2 = k^2 - \gamma^2/(4v_s^2)$, whose retarded
Green's function is standard [@morse1953methods]:

$$G_R(r,\tau) = \frac{e^{-\gamma\tau/2}}{4\pi r}\left[\delta(\tau - r/v_s) - \frac{\mu v_s r\,J_1\big(\mu\sqrt{v_s^2\tau^2 - r^2}\big)}{\sqrt{v_s^2\tau^2 - r^2}}\,\theta(v_s\tau - r)\right]\theta(\tau)$$

At critical damping, $\gamma = 2kv_s$, the effective mass vanishes, the tail with it, and

{{Eq retarded-green-damped | where=none}}

{{Visualize | the-retarded-greens-function | function-plot:soma | f="where(x<0, 0, exp(-g*x/2))"; vary=g:0.4,1,2.4; x=[-2,10]; xlabel="elapsed time $\tau$"; ylabel="envelope of $G_R(r,\tau)$" }} The causal envelope of the retarded Green's function, $e^{-\gamma\tau/2}\,\theta(\tau)$, at three illustrative dampings $\gamma$: zero before the source event — causality — then an exponential decay whose rate is set by the damping.

where $r = |x - x'|$ is the spatial separation, $\tau = t - t' > 0$ is the
elapsed time, $\theta$ is the Heaviside step function enforcing causality, and
$J_1$ is the Bessel function of the first kind.

The key feature of this expression is the factor $e^{-\gamma\tau/2}$: the influence
of a past perturbation decays in time, at a rate set by the damping. Inside the light
cone the tail rings when the field is underdamped ($\gamma < 2kv_s$, $\mu$ real) and
creeps when it is overdamped ($\gamma > 2kv_s$). The memory time $\tau_m$, the decay
time of the field's slowest mode, depends on both $\gamma$ and the effective mass $k$,
the same parameter that sets the spatial correlation length:

- underdamped, the field rings as it fades: $\tau_m = 2/\gamma$; its rest mode
  $e^{-\gamma t/2}\cos\Omega t$ is Physlib's damped harmonic oscillator, unit mass, spring constant
  $(kv_s)^2$, damping $\gamma$, whose frequency squares to $\Omega^2$ and whose decay rate is $\gamma/2$
  (`Fishing.PhyslibTies.damped_is_trajectory`);
- at critical damping, $\gamma = 2kv_s$: $\tau_m = 1/(k v_s)$, the shortest;
- overdamped, the slowest mode decays at the rate $\gamma/2 - \sqrt{\gamma^2/4 - k^2v_s^2}$,
  so $\gamma/(2k^2v_s^2) \le \tau_m \le \gamma/(k^2v_s^2)$ (Sherlock's Lean,
  `Fishing.KleinGordon.slowRate_bounds`).

Overdamped, a small $k$ (near the consciousness threshold, or in a highly integrated
system) means slow temporal decay: the field "remembers" perturbations for a long
time, and as $k \to 0$ the decay rate vanishes (`slowRate_zero`). A large $k$
(sub-threshold, highly localised) means rapid decay, down to critical damping: the
field forgets quickly.

## The General Solution

Given the retarded Green's function, the general solution for the somatic field
at time $t$ is:

$$\Phi_{\mu\nu}(x,t) = \Phi_{\mu\nu}^{(0)}(x,t) + \int_{-\infty}^{t} dt'\int d^3x'\; G_R(x,t;\,x',t')\,J_{\mu\nu}(x',t')$$

{{Visualize | the-general-solution | convolution:soma | input="exp(-((t-1)/0.2)^2) + exp(-((t-9)/0.2)^2)"; kernel="exp(-t/5)"; x=[0,20]; input_label="two sensory events"; kernel_label="memory kernel, $\tau_m = 5$"; output_label="field response $\Phi$"; xlabel="time" }} The general solution as a convolution: two sensory events (top) each start a copy of the decaying memory kernel {{Eq kernel-memory}} (middle); the field's present state (bottom) is their sum — the integral of past influences. A second event arriving before the first has decayed adds to, rather than replaces, the trace of the first. Illustrative pulses and $\tau_m$.

where $\Phi_{\mu\nu}^{(0)}$ is the homogeneous solution (the field in the absence
of external sources, evolving freely from initial conditions). The integral
accumulates the influence of all past sources $J_{\mu\nu}(x',t')$ at earlier
times $t' < t$, weighted by the retarded Green's function. This is the field's
memory: it is the integral of past influences.

# The Somatic Memory Kernel

## Definition

The **Somatic Memory Kernel** $K(t - t')$ is the temporal part of the retarded
Green's function, integrated over the spatial variables. For it to decay in real time
the master equation needs a damping term (below); with it, in the overdamped limit,

$$K(\tau) = \int d^3x\; G_R(x,\tau;\,0,0) = K_0\,e^{-\tau/\tau_m}\,\theta(\tau)$$

{{Visualize | definition | function-plot:soma | f="where(x<0,0,exp(-x/tau_m))"; vary=tau_m:1,10,100; x=[0,300]; xlabel="elapsed time $\tau$ (illustrative units)"; ylabel="$K(\tau)/K_0$" }} The memory kernel {{Eq kernel-memory}} at three illustrative timescales $\tau_m$ spanning two orders of magnitude, corresponding qualitatively to the short-, medium- and long-term memory regimes described in the text.

where $\tau_m$ is the **somatic memory timescale** — the characteristic time over which
the field retains the influence of past events.

**What the kernel is.** Without damping, the master equation's retarded response does
not decay: it rings at $\omega = k v_s$ (Sherlock's Lean proves that $e^{-\tau/\tau_m}$ is
not a mode of the undamped equation, `kernel_not_mode`, sherlock/Fishing/KleinGordon.lean).
The decaying form is then the field's correlation in imaginary (Euclidean) time,
$\tau = it$, with $\tau_m = 1/(k v_s)$ exactly (`kernel_euclidean`): the reading of the
Euclidean field theory [@johnson2026euclidean]. As a memory in real time it needs the damping term
of the master equation's extension, $\gamma\,\partial_t\Phi$: the field then fades as it
rings, {{Eq kernel-memory | case=damped}}, with $\tau_m = 2/\gamma$, and
in the overdamped limit the decay above, with $\tau_m \approx \gamma/(k v_s)^2$. Both readings are kept: the Euclidean one for the
field theory, the damped one for the body's memory, whose timescale is then set by the
medium's dissipation and the effective mass.

The memory kernel is an exponentially decaying function of elapsed time. Recent
events (small $\tau$) have full influence; distant events have exponentially
reduced influence. The timescale $\tau_m$ determines how far back in time the field
"looks" when computing its present state.

## Three Regimes of Memory

The memory timescale $\tau_m$ takes qualitatively different values in three
phenomenologically distinct regimes:

**Short-term somatic memory** ($\tau_m \sim$ seconds to minutes): This is the
timescale of conscious emotional experience. A felt emotion influences the field
for this duration before decaying if no further reinforcement occurs. The
corresponding wavenumber $k$ was placed in the cortical-limbic coupling band
(theta/alpha range, 4--12 Hz); measured, the alpha line gives a memory of about
0.3 seconds, not seconds to minutes (Tested Since), so a memory this long would need
an infra-slow oscillation, below 0.1 Hz.

**Medium-term somatic memory** ($\tau_m \sim$ hours to days): This is the
timescale of mood and emotional state. A disrupted sleep, a difficult
conversation, a sustained stressor — these perturb the field on this timescale.
The corresponding $k$ is smaller, the spatial correlation length longer;
these states involve wider-spread field configurations.

**Long-term somatic memory** ($\tau_m \sim$ months to years, or indefinitely):
This is the timescale of autobiographical memory and, in the pathological case,
of trauma well structures. Long-term somatic memory corresponds to near-zero $k$:
the field is near the critical point, the correlation length is very large, and
past perturbations decay extraordinarily slowly — in the limit $k \to 0$,
the memory is permanent.

## Trauma Re-experiencing as Memory Kernel Resonance

The characteristic symptom of PTSD and complex PTSD — the involuntary
re-experiencing of traumatic events as if they were present — receives a precise
account in the memory kernel framework. A traumatic event creates a very deep
well in the energy landscape AND a very long memory timescale $\tau_m$: overdamped, the
body's regime, because the trauma-well basin's $k$ is anomalously small, so that
$\tau_m \approx \gamma/(k v_s)^2$ is anomalously large; if the basin rings, because its
damping is anomalously weak, so that $\tau_m = 2/\gamma$ is large (in the Euclidean reading,
its $k$ is anomalously small and $\tau_m = 1/(k v_s)$ large).

Re-experiencing occurs when a present stimulus (a sensory trigger) generates a
source current $J(x,t)$ that overlaps with the memory kernel of the trauma: the
integral $\int K(t-t') J(t')\, dt'$ yields a large response because the kernel
has not decayed to zero at the relevant times. The field "replays" the past event
because the memory kernel ensures the past event still has appreciable weight in
the field's present configuration.

This gives a quantitative criterion for trauma severity: the depth of the trauma
well determines the barrier height (relevant for escape rate, as in the existing
WKB analysis); the $k$-value of the trauma-well basin determines the memory
timescale (relevant for re-experiencing frequency and vividness).

## Conditioned Response Decay

The extinction of conditioned responses — the gradual weakening of an emotional
response to a stimulus after repeated unreinforced presentations — is the
exponential decay of the memory kernel in the absence of reinforcement. The
field's response to the conditioned stimulus decays as $e^{-\tau/\tau_m}$;
after a time of order several $\tau_m$, the response has substantially attenuated.

This gives a field-theoretic model of exposure-like learning: repeated presentation
of the conditioned stimulus without the unconditioned stimulus allows the memory
kernel contribution to decay. The model does not prescribe therapy or claim that
memory is erased; it represents attenuation as a reduction of $K_0$, the initial
amplitude of the kernel, through unreinforced presentations that progressively lower
the effective well depth.

# WKB Estimate of the Temporal Barrier

## Transition Rate in the Time Domain

The stationary WKB analysis gives the barrier *height* in the energy landscape.
The time-dependent formulation adds the temporal dimension: how long does a
transition between attractor basins take?

In the overdamped Kramers escape problem (which applies when the field's
effective temperature is low and the dynamics are diffusive rather than ballistic),
the mean first-passage time $\langle T \rangle$ from attractor basin A to
attractor basin B, with friction $\gamma$, is:

{{Eq kramers-escape-time | where=none}}

{{Visualize | transition-rate-in-the-time-domain | function-plot:soma | f="2*pi*exp(x)"; x=[0,6]; logy=true; xlabel="barrier height over diffusion, $\Delta V/D$"; ylabel="$\langle T \rangle$ (model units, $\gamma/(\omega_A\omega_B)=1$)" }} The Kramers mean first-passage time, illustrated with $\gamma/(\omega_A\omega_B) = 1$: the escape time grows exponentially with the barrier-to-diffusion ratio — the formal basis for the asymmetry between fast trauma formation (a small effective barrier, driven from above) and slow dissolution (the full barrier, from below).

where $\omega_A$ is the frequency of oscillation at the bottom of basin A
(the curvature of the well), $\omega_B$ is the magnitude of the imaginary
frequency at the saddle point between A and B (the curvature at the transition
state), $\Delta V$ is the barrier height (the energy difference between the
saddle and the bottom of A), and $D$ is the diffusion coefficient (proportional
to the field temperature $T_\text{field}$). The friction $\gamma$ stands in the numerator: in the
overdamped limit a more viscous field crosses more slowly (with unit mass, as here).

In the somatic field, this formula gives the expected time to make a spontaneous
emotional transition from state A to state B without external perturbation.

## Asymmetry of Formation and Dissolution

The Kramers formula offers a model for a clinically observed asymmetry:
**trauma formation is much faster than trauma dissolution**. The reason is the
asymmetry of the barrier structure:

- **Trauma formation**: The traumatic event delivers a large, brief forcing current
  $J_\text{trauma}(x,t)$ that drives the field over the barrier from the healthy
  attractor into the trauma well *from above* — the full barrier height is not
  required because the external forcing provides most of the needed energy. The
  formation time is of order the duration of the traumatic event: seconds to minutes.

- **Trauma dissolution**: Escape from the trauma well requires crossing the full
  barrier from *below* (from inside the well), without the benefit of a large
  external forcing. The mean first-passage time grows exponentially with the
  barrier height. For a deep trauma well ($\Delta V \gg D$), this time can be
  astronomically large without therapeutic intervention.

This is not framed as a failure of the person trapped in the trauma well. Within
the model, a ball dropped into a deep pit takes far less energy to drop than to
climb back out; the somatic field is following the assumed equations.

## The Window of Tolerance as Temporal Bandwidth

The clinical concept of the "window of tolerance" — here translated into model field temperatures —
within which therapeutic processing of traumatic material is possible — receives
a temporal reformulation in the retarded propagator framework.

The window of tolerance is the range of temperatures $[T_\text{min}, T_\text{max}]$
such that:

1. $T > T_\text{min}$: The relaxation time $\tau_\text{relax} = 1/(\omega_A^2/\gamma)$
   (where $\gamma$ is the damping coefficient) is short enough that the field
   can visit the trauma-adjacent region and return to safety within the
   therapeutic session. Below $T_\text{min}$ (frozen state), the relaxation time
   is too long: the field enters the vicinity of the trauma well but cannot
   return to the regulated basin within the session window.

2. $T < T_\text{max}$: The mean first-passage time $\langle T \rangle$ from the
   current regulated attractor to the trauma well is long enough that the field
   does not spontaneously cascade into the trauma well during the session.
   Above $T_\text{max}$ (flooding state), the field is too hot: it crosses the
   barrier into re-traumatisation without therapeutic benefit.

The window of tolerance is therefore a temporal bandwidth: a range of field
temperatures within which the retarded propagator ensures that the field can
approach and retreat from the trauma-adjacent region on therapeutic timescales.
This offers a quantitative model for the standard clinical instruction to "titrate"
trauma processing — to regulate arousal so that processing remains within a workable
window. It is not a treatment protocol.

# Therapeutic Intervention as Optimal Control

## The Forced Field Equation

The full time-dependent field equation with external therapeutic forcing is:

$$\left(\frac{1}{v_s^2}\frac{\partial^2}{\partial t^2} - \nabla^2 + k^2\right)\Phi(x,t) = -J_\text{endo}(x,t) - J_\text{therapy}(x,t)$$

{{Visualize | the-forced-field-equation | process-diagram:soma | steps="endogenous current, therapeutic current, driven field response"; layout=line; edges="adds to source, solves forced equation"; expect_steps=3 }} The forced equation as a flow: the endogenous and therapeutic currents enter the same source side and jointly drive the field response. This is a structural diagram of the equation, not a therapy protocol.

where $J_\text{endo}$ is the endogenous source current (the body's own sensory
and interoceptive signals) and $J_\text{therapy}$ is the external therapeutic
forcing current — the physical effect of the therapist's interventions on the
somatic field.

The therapeutic current $J_\text{therapy}(x,t)$ is non-zero during therapy
sessions and zero between sessions. Different therapeutic modalities are modelled as corresponding
to different spatial and temporal profiles of $J_\text{therapy}$:

- **Somatic therapies** (SE, SP, EMDR): $J_\text{therapy}$ has large amplitude
  at somatic field frequencies (low frequency, body-centred), high spatial
  correlation within the somatic register, and rapid temporal variation matched
  to the client's biological rhythms.

- **Cognitive therapies** (CBT, schema): $J_\text{therapy}$ has large amplitude
  at cortical frequencies (higher frequency, language-centred), centred on the
  cortical subspace, and slower temporal variation.

- **Pharmacological interventions**: $J_\text{therapy}$ modifies the field
  parameters themselves — the wavenumber $k$, the damping coefficient $\gamma$,
  or the field temperature $T_\text{field}$ — rather than applying a forcing
  current. SSRIs, for example, raise the field temperature by increasing
  serotonergic coupling, making the field more willing to explore the landscape.

## The Optimal Control Problem

Given a current field configuration $\Phi(x,t_0)$ (assessed at the start of
therapy) and a target configuration $\Phi^\star(x)$ (the healthy regulated
attractor), the optimal control problem is: find the therapeutic current
$J_\text{therapy}(x,t)$ that drives the field from $\Phi(x,t_0)$ to
$\Phi^\star(x)$ in minimum time, subject to the constraint that the field
remains within the window of tolerance throughout.

This is a standard variational problem with state constraints, and it can be
solved by the Pontryagin minimum principle. In a fully specified model, the solution would give an optimal therapeutic trajectory:
the sequence of interventions, each with its model amplitude and timing, that achieves
the formal target most efficiently.

The formal solution is beyond the scope of this paper (it requires specifying the
energy landscape, the window-of-tolerance constraints, and the admissible set of
therapeutic currents). However, the framework suggests an optimal-control formulation; existence, computability, and clinical usefulness require a specified landscape, constraints, and proof before it can provide a principled criterion for evaluating any proposed therapeutic approach: does it approximate
the optimal control trajectory, or does it systematically deviate from it?

## Why Somatic Entry Is Faster: A Formal Account

The claim made in the clinical companion papers [@johnson2026clinical] — that
somatic entry to traumatic material can sometimes be more efficient than cognitive
entry — is given a formal hypothesis here. The efficiency difference arises from the spatial structure
of $J_\text{therapy}$:

In this model, somatic interventions apply $J_\text{therapy}$ directly to the somatic-limbic
subspace of the field, which is the subspace containing the trauma well. The
forcing current reaches the trauma-well basin directly, without passing through
the EC (Emotional Core) junction.

In this model, cognitive interventions apply $J_\text{therapy}$ to the cortical subspace.
Reaching the somatic-limbic basin from the cortical subspace requires traversing
the EC junction, which is the point of maximum decoupling in CPTSD presentations.
The effective coupling between the cortical forcing and the trauma well is
proportional to the EC coupling constant $\kappa_\text{EC}$ — which is anomalously
small in CPTSD by definition.

The model efficiency ratio is therefore approximately $\kappa_\text{EC}^{-1}$:
a somatic forcing channel would perturb the trauma well more directly per unit of
model effort than a cognitive forcing channel. For severely decoupled model
presentations (small $\kappa_\text{EC}$), this ratio can be large. Whether this
maps to clinical outcome requires empirical testing and cannot be inferred from the
formal model alone.

# The Temporal Somatic Field Across Scales

## Developmental Timescales

The memory kernel framework applies across the developmental lifespan. The
somatic field of a developing organism has a time-dependent wavenumber $k(t)$
that decreases across development: the infant's field begins with large $k$
(short memory, high $k$, rapid emotional state transitions — consistent with
the rapid emotional cycling of early infancy) and develops toward smaller $k$
(longer memory, greater emotional stability, broader somatic integration).

The critical developmental events — secure attachment formation, the emergence
of language and narrative memory, the consolidation of identity — each correspond
to specific reductions in $k$: transitions to longer memory timescales at which
new categories of experience become possible.

The pre-verbal manifold [@johnson2026preverbal] — the field structure present
before language acquisition — is characterised by large $k$ (rapid decay, short
memory), which explains why pre-verbal memories are not accessible to verbal recall:
the memory kernel of the pre-verbal field has decayed to zero by the time the
verbal apparatus is present to encode it. The somatic field retained the event,
but in a form that does not project onto the language channel.

## Geological and Astrophysical Timescales

The same retarded-propagator form can be written at geological and astrophysical
scales, with scale-appropriate velocity $v_s$ and wavenumber $k$, if the USF scale
analogy is adopted. At geological
scale ($\sigma = 10$ in the Zoom Operator notation), the somatic field describes
seismic wave propagation and tectonic dynamics. The memory kernel at this scale
has timescale $\tau_m \sim 10^3$ to $10^6$ years — the timescale over which
geological stress distributions encode the history of past tectonic events.
This is a field-theoretic analogy for geological memory: rock strata encode traces
of past stress distributions [@johnson2026geophysics].

At cosmological scale ($\sigma = 19$--$20$), the retarded propagator is the
cosmological Green's function — the propagator for perturbations in the
early universe, whose memory kernel timescale is the Hubble time $\sim 10^{10}$
years. In the cosmological analogy, the cosmic microwave background is a long-memory trace
of quantum fluctuations in the very early universe: an exponentially evolved but still
detectable record of the universe's infancy.

# Implications and Open Questions

## Measurable Predictions

The temporal dynamics framework makes several predictions that are, in principle,
directly testable with existing technology.

**Memory timescale from EEG spectral width**: In real time the somatic memory timescale
is the inverse of the spectral linewidth: a damped oscillation's peak has width $\gamma$, and
$\tau_m = 2/\gamma$ (in the Euclidean reading, $\tau_m = 1/(k v_s)$, inversely proportional to
the effective wavenumber $k$).
In neural tissue, $k$ is related to the centre frequency and bandwidth of the
dominant EEG oscillation: broader spectral peaks correspond to larger effective
$k$ (shorter memory), narrower peaks to smaller $k$ (longer memory). A systematic
study of EEG spectral width in populations with different trauma histories would
test the prediction that longer trauma history correlates with narrower EEG
spectral peaks (smaller $k$, longer memory timescale).

**Transition rate asymmetry**: The Kramers formula predicts that the ratio of
trauma-formation time to trauma-dissolution time grows exponentially with barrier
height. An empirical study of how long clinically significant traumatic events
take to produce lasting field changes, compared with how long therapeutic
dissolution of equivalent changes requires, would test the predicted asymmetry
and constrain the barrier heights involved.

**Window of tolerance as frequency window**: The temporal bandwidth of the window
of tolerance should correspond to a specific frequency range in the physiological
data. Heart rate variability, skin conductance, and respiratory rate all have
frequency content that reflects the field temperature. The prediction is that
therapeutic sessions are most productive when physiological frequency indicators
are within a specific band — and that this band is the same band predicted by
the Kramers formula for the given barrier height.

## The Time Variable in the Lean 4 Formalisation

Some spatial and stationary components of the USF proof surface have Lean 4
formalisations [@johnson2026lean], while other files still contain open `sorry`s.
The time-dependent formulation introduced here is not yet formalised and creates
new proof obligations. The retarded boundary condition (causality) should be stated as a
Lean 4 theorem; the exponential decay of the memory kernel should follow as a
corollary; the Kramers mean first-passage time formula should be derived from
the field equation in the overdamped limit.

The formal statement of causality — that $G_R = 0$ for $t < t'$ — can be represented
as a **dependent type constraint** in the Lean 4 type system. In the proposed
type-theoretic reading, the retarded propagator has the type:

{{Eq retarded-green-type | where=none}}

{{Visualize | the-time-variable-in-the-lean-4-formalisation | process-diagram:soma | steps="choose times, supply proof $t'<t$, apply spatial points, return field"; layout=line; edges="causality premise, arguments, value"; expect_steps=4 }} The proposed type signature as a pipeline: a call to the retarded propagator must pass through the causality proof before it can return a field value. The program checks the four typed stages in the diagram.

The inequality $t' < t$ is a proof argument — a term of type `Prop` that must
be supplied at every call site. If formalised this way, the Lean 4 kernel would
enforce the causality premise at compile time: any use of the propagator that does
not supply a proof of $t' < t$ would be a type error. The temporal arrow of time
would then be represented as a structural constraint in the type signature of the
propagator.

This would be the type-theoretic completion of the USF's kinematic picture. The
spatial Σ-type (the soma-field as a dependent sum over scale levels, modelled in
`ScaleUniverse.lean`) would be joined by the temporal dependent type (the retarded
propagator as a function that takes a causality proof). Together they suggest the
full USF type:

$$\text{USF} \;\equiv\; \sum_{\sigma : \mathrm{Level}} \left( \mathrm{Substrate}(\sigma) \;\times\; G_R(\sigma) \right)$$

{{Visualize | the-time-variable-in-the-lean-4-formalisation | type-decomposition:soma | whole="one scale fibre of USF"; parts="Substrate($\sigma$), retarded $G_R(\sigma)$"; op=times }} One fibre of the dependent sum above: each scale carries a substrate together with its retarded propagator. Equal widths are used because the equation gives types, not dimensions.

where $G_R(\sigma)$ is the retarded propagator at scale $\sigma$, carrying the
causality constraint as a proof argument.

## The Unified Kinematic Picture

The temporal dynamics paper proposes a kinematic picture of the Universal
Somatic Field. The model specification now includes:

| Property | Object | Key formula |
|---|---|---|
| Spatial structure | Attractor landscape | $V[\Phi] = -\frac{1}{2}\Phi \cdot W \cdot \Phi$ (Hopfield) |
| Spatial propagation | Green's function $G(x,x')$ | $(\nabla^2 + k^2)G = -\delta^3(x-x')$ |
| Temporal propagation | Retarded propagator $G_R(x,t;x',t')$ | $(\Box + k^2)G_R = \delta^4(x-x')$, $G_R=0$ for $t<t'$ |
| Memory | Memory kernel $K(\tau)$ | $K_0 e^{-\tau/\tau_m}\theta(\tau)$ |
| Transition rate | Kramers formula | $\langle T\rangle = \frac{2\pi\gamma}{\omega_A \omega_B} e^{\Delta V/D}$ |
| Phase transition | Consciousness threshold | Spectral gap opens at $T_c$ |
| Scale invariance | Zoom Operator $\Lambda$ | $k \mapsto k(\sigma)$ for $\sigma \in \{0,\ldots,20\}$ |

The field is now fully specified in both space and time. The attractor landscape
tells us where the field goes; the temporal dynamics tell us how fast it gets
there, how long it stays, and what traces it leaves behind.

# Tested Since (December 2026)

The Neuroscience book registered tests of the first measurable prediction above before any data were downloaded,
and decided them in Lean:

- **The memory timescale from the EEG linewidth** (`TTLib.Books.Neuroscience.LinewidthJudge`). In thirty resting, eyes-closed EEGs (PhysioNet's EEG Motor
  Movement/Imagery Database, electrode Oz) the alpha peak, at a median 10.2 Hz, is fitted better by a damped
  oscillator's Lorentzian than by a Gaussian in 21. Its width gives, by $\tau_m = 2/\gamma$, a memory of 0.09 to
  0.85 s, median 0.29 s: not one subject reaches a second. The formula and the alpha band together give a
  percept's afterglow, not the "seconds to minutes" of short-term somatic memory; a memory that long would need an
  oscillation below 0.1 Hz with a line narrower than a tenth of a hertz, which hours of recording could test.
- **The same, replicated** (`TTLib.Books.Neuroscience.LinewidthSheffieldJudge`, registered again before any peak was
  computed). In 42 eyes-closed EEGs with an alpha peak from a second laboratory (Dickinson, Jeste and Milne's open
  Sheffield recordings), the peak is at a median 9.98 Hz and the memory again a median 0.27 s, at most 0.59 s: the
  short memory replicates. The damped-oscillator shape does not: the Lorentzian fits better in only 20 of 42.
- **The memory in the body's slow rhythm** (`TTLib.Books.Neuroscience.SlowLineJudge`). In two-hour resting heart-rate
  records of forty healthy adults (PhysioNet Fantasia), the 0.1 Hz line stands above the background in 23 (15 of 20
  young, 8 of 20 elderly) and is fitted better by a Lorentzian in 16 of them. The memory it gives has a median of
  5.0 s and a range of 2.1 to 32 s: seconds, as this paper says, and about seventeen times the alpha line's, but not
  minutes in any record. A memory of minutes would need a line narrower than about 0.005 Hz.
- **The line's width and the loop's damping** (`TTLib.Books.Neuroscience.LoopJudge`). Robinson's corticothalamic
  neural field model, a propagator of the cortex-thalamus loop, fits 24 of the same thirty resting spectra with a
  physiological loop delay; but its alpha pole decays faster than the line's width implies in 22 of 28, about twice
  as fast. In that model the width is made by damping and delay together, so $\tau_m = 2/\gamma$ read from the width
  is a property of the spectrum, not the decay time of the oscillation; the decay is to be measured in time.
- **Memory measured in time** (`TTLib.Books.Neuroscience.DfaJudge`). By detrended fluctuation analysis the forty
  resting heart records all persist over 16 to 64 beats (exponents 0.79 to 1.25): a memory of a minute and more, in
  the scale-free background rather than in any line. The "minutes" of somatic memory is there, but it needs a power
  law, not the exponential of $\tau_m = 2/\gamma$. In a minute of EEG the alpha amplitude's memory does not clearly
  exceed that of a phase-scrambled copy (19 of 30 by the registered margin, 20 needed).

# Conclusion

In this proposed temporal model, the Universal Somatic Field is described with the
retarded Green's function, the Somatic Memory Kernel, and the Kramers transition
rate formula. Together, these three objects provide a kinematic language for
emotional dynamics: where the field can go (the attractor landscape), how long it
takes to get there (the Kramers rate), how long it remembers where it has been (the
memory kernel), and how external support can be represented as an optimal-control
forcing term.

The framework reframes several clinical puzzles as hypotheses:
- Why trauma forms faster than it dissolves (asymmetric barrier crossing)
- Why somatic therapies are more efficient than cognitive ones for complex PTSD
  (somatic forcing bypasses the decoupled EC junction)
- Why pre-verbal memories are inaccessible to verbal recall (the pre-verbal
  memory kernel has decayed to zero by the time the verbal apparatus is present)
- What the window of tolerance is, formally (a temporal bandwidth constraint on
  the retarded propagator)

And it opens new empirical programmes:
- EEG spectral width as a proxy for somatic memory timescale
- Transition rate asymmetry as a quantitative test of the Kramers formula
- Therapeutic session physiology as a test of the window-of-tolerance bandwidth
  prediction

The somatic field has a past. The retarded propagator carries it. The
present is the integral of everything that has happened, weighted by how
long ago it happened and how much it mattered.

# References

<!-- References are generated from bibliography.bib by citeproc -->
