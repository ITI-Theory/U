---
title: "[T]-Theory: Geophysics"
subtitle: "The Geological Soma"
author: "Alistair Johnson"
orcid: "0009-0007-2194-0850"
institute: "Independent Researcher, Zurich, Switzerland"
date: "2026"
lang: en-GB
bibliography: ../../paper/bibliography.bib
csl: ../../paper/apa-7th.csl
abstract: |
  This book argues one thesis from the standpoint of geophysics and seismology. In
  geophysics the [T]-Theory master equation is the elastodynamic Green's tensor: the
  programme's response grammar (source, operator, boundary, propagator, observable) is
  how seismology already works, and that is where the programme should be judged first.
  Its bolder geological claims must be earned: the Gutenberg-Richter law is a constraint
  any model has to reproduce, not a consequence the programme already has. The book
  tests the thesis three ways. Formally, two identities it rests on are checked in Lean:
  a source spread through the one-dimensional Green's function is d'Alembert's solution,
  and the Green's function between two stations emerges from the noise they record
  (with noise from one side, only half of it); on a month of real records from two
  Swiss stations, the Green's function between them emerges at 2.7 km/s, and only
  its causal half, as the one-sided model says. On data, three predictions registered
  before the Swiss Seismological Service's catalogue was fetched are decided:
  Switzerland's $b$-value falls narrowly short of the registered range, the extensional
  Valais has a higher $b$ than the northern foreland as the stress association predicts,
  and the programme's claim that $b$ tracks a spectral gap cannot yet be tested. A
  registered sensitivity study then shows how much those verdicts depend on the
  protocol: with completeness magnitudes chosen by the methods designed for the
  purpose, Switzerland's $b$ is 0.92 to 0.94, and the Valais stays above the foreland
  under every protocol, though not always significantly. Given an operator, the
  triggering operator of a branching model, the programme's claim that $b$ tracks the
  spectral gap is then tested for the first time, and is not supported. In
  simulation, a single fault patch failing by barrier crossing produces no magnitude
  law at all, while in an interacting spring-block lattice the coupling sets $b$ and
  noise-driven escape leaves the power law intact: barrier crossing is a model of when
  faults fail, not of how large their earthquakes are. The intended reader is a
  seismologist, geodynamicist or Earth scientist who wants to see what the programme
  adds, what it cannot claim, and where it has been tested.
---

# The Green Propagator

**G-ID:** *{{Book geophysics | form=gid}}* `open-hypothesis`. Its first instance is standard: the elastic Green's function for crustal wave propagation `derived-under-assumptions`; the memory of a fault zone is the open part. In this book the propagator is not introduced from the biological Soma-Field and then forced onto the Earth. It is already native to seismology. A force couple, a moment tensor, a pressure pulse, a teleseismic phase, or a laboratory acoustic emission is read through the same basic question: what displacement, strain, velocity, or stress is observed at $x$ and time $t$ when the medium is perturbed at $x'$ and time $t'$? That answer is a Green's function. The [T]-Theory claim begins only after this standard fact is acknowledged: seismic Green's functions may be treated as one restricted instance of the programme's master response grammar, provided the substrate, boundary conditions, material tensors, attenuation, and measurement scale are all kept explicit.

The zoom note for this volume is geological. It mainly works across {{Book geophysics | form=placement}} of the programme's pedagogical scale dial: basin acoustics, crustal seismic waves, fault-zone nucleation, aftershock diffusion, plate-boundary memory, and stratigraphic time. Nothing in the argument requires a rock to have a nervous system. The word "soma" is a programme name and an analogy when applied to the Earth; the co-identification, where defensible, is at the level of propagators and energy landscapes, not at the level of biological feeling `interpretive`.

# Introduction: The Geological Soma

Seismology is one of the most successful observational sciences of the hidden Earth. A global earthquake can now be recorded by dense broadband networks; source mechanisms are inverted from waveforms; tomographic images turn phase delays into structure; strong-motion records inform engineering spectra; ambient noise correlations recover empirical Green's functions between stations; laboratory friction experiments constrain constitutive laws; geodesy tracks interseismic loading at millimetre scale; InSAR resolves coseismic displacement fields across whole ruptures. The discipline is not short of mathematical machinery. It has wave theory, elasticity, fracture mechanics, statistical seismology, geodesy, thermodynamics, and numerical simulation. A serious cross-domain proposal must therefore begin by respecting the field's existing competence.

The difficulty is not that geophysics lacks equations. It is that its most consequential problem, earthquake occurrence in space and time, lies at the intersection of equations whose scales do not join cleanly. Elastic wave propagation is well posed once the source and structure are given. Kinematic rupture inversion can reconstruct what happened after it happened. Rate-and-state friction can reproduce laboratory instabilities and explain important features of nucleation. Coulomb stress transfer can estimate how one event changes the stress field for another. Epidemic-type aftershock models capture clustering statistics. Yet no accepted theory converts the full evolving crustal state into reliable prediction of the next large rupture. This is not a failure of intelligence; it is the signature of a multiscale, heterogeneous, dissipative, history-dependent system.

The [T]-Theory programme enters at exactly that multiscale seam. Its recurring object is the propagator: the response of a medium to an impulse. In physics this is standard. In seismology it is standard. In the programme as a whole it is made into a scale-indexed organising principle `derived-under-assumptions`. The useful geological question is therefore not whether seismic waves are "like" Green's functions. They are described by Green's functions in the normal language of the field. The useful question is whether the programme's additional grammar — energy landscapes, critical transitions, memory kernels, WKB barrier crossing, and mathematical co-identification — can sharpen any geological problem without blurring what seismology already knows.

The book's answer is deliberately tiered. At the first tier, the contact is ordinary mathematics. The elastodynamic Green's tensor $G_{ij}(x,t;x',t')$ is the displacement in direction $i$ at $x,t$ caused by an impulsive unit force in direction $j$ at $x',t'$, subject to the medium's density, elastic moduli, attenuation, anisotropy, interfaces, and boundary conditions. This is a genuine equation-level contact with the programme's master propagator `derived-under-assumptions`. A seismologist does not need a new ontology to recognise it.

At the second tier, the programme proposes a co-identification between tectonic stress landscapes and associative-memory energy landscapes. Locked faults occupy metastable configurations; past ruptures and inherited fabrics bias future paths; a fault zone has a state variable as well as a stress variable; the geometry of weakness matters. These facts are familiar in geology and rate-and-state friction. The programme's Hopfield language may provide a compact way of saying that a medium stores patterns in its couplings `interpretive`. But this is not yet a theorem about real faults. It is a modelling proposal whose validity depends on whether the state variables, kernels, and observables can be specified.

At the third tier, the programme makes the boldest geological proposal: nucleation can be read as a WKB-like barrier-crossing problem in an effective fault-state coordinate `open-hypothesis`. This is not a claim of literal quantum tunnelling through crustal rock. In this volume $\hbar_{\text{geo}}$ names an effective action or noise scale, not Planck's constant. The appropriate comparison is not a magical quantum earthquake. It is the family of asymptotic, large-deviation, Kramers, and WKB methods that estimate rare transitions across barriers in noisy dynamical systems. The proposal becomes scientific only when $q$, $V(q)$, $E$, and $\hbar_{\text{geo}}$ are operationally defined from laboratory, geodetic, and seismic data.

That distinction matters because earthquake science already has a long history of attractive but overextended metaphors. Self-organised criticality was introduced by Bak, Tang, and Wiesenfeld for slowly driven threshold systems and was soon proposed as a way to think about earthquake scaling [@bak1987self; @bak1989earthquakes]. It also provoked a durable debate: are faults genuinely critical systems, merely broadly distributed threshold systems, or heterogeneous frictional networks whose apparent scale invariance emerges from mixing, finite-size effects, and observation thresholds? The Gutenberg-Richter relation, usually written in cumulative form as $\log_{10}N(M)=a-bM$, is robust enough to demand explanation, but its $b$-value varies with region, stress regime, catalogue completeness, depth, temperature, and faulting style [@gutenberg1944frequency; @scholz2019mechanics]. Treating $b \approx 1$ as a universal constant is too crude for a geophysicist. Treating variation in $b$ as physically meaningful is more promising.

The same caution applies to Omori's law and its Utsu modification. Aftershock rates often decay approximately as $n(t)=K/(c+t)^p$, with $p$ commonly near one but not fixed [@omori1894on; @utsu1961statistical]. That empirical regularity is now embedded in richer models such as ETAS, in which earthquakes can trigger further earthquakes in a branching point process [@ogata1988statistical]. If [T]-Theory says "Omori follows from a propagator", that sentence is not enough. It must say which propagator, in what state space, under what assumptions about triggering, stress shadows, rate-state response, catalogue completeness, and finite fault geometry. Otherwise it has only renamed a law. A good geological version of the programme must be stricter than its own rhetoric.

Rate-and-state friction is the main discipline to which any nucleation proposal must answer. The Dieterich-Ruina framework writes friction as depending on slip rate and an evolving state variable, often in the form $\mu=\mu_0+a\ln(V/V_0)+b\ln(\theta V_0/D_c)$, with ageing or slip laws for $\theta$ [@dieterich1979modeling; @ruina1983slip]. It explains velocity weakening and strengthening, nucleation lengths, aftershock rate changes following stress steps, and laboratory stick-slip. If the programme's "geological memory" is to mean anything precise, it should meet this framework rather than bypass it. The natural bridge is that the state variable $\theta$, damage, gouge fabric, pore pressure, mineral alteration, and healed contact population are all memory-bearing quantities. The programme's Hopfield analogy is plausible only if it can be translated into these variables.

The audience for this book will also expect honesty about prediction. A WKB nucleation curve, even if successful, would not yield deterministic prediction of large earthquakes in the popular sense. It might yield a conditional hazard term, a rate multiplier, a testable departure from a baseline stochastic model, or a better account of why one cluster cascades and another dies. It might be more useful in laboratory stick-slip, mine seismicity, induced seismicity, volcanic tremor, or creeping fault sections than in plate-boundary earthquakes with centuries-long recurrence intervals. The appropriate success criterion is not "predict the earthquake". It is "improve a specified probabilistic forecast or discriminate between mechanisms under pre-registered conditions" `open-hypothesis`.

The phrase "geological soma" is therefore not a claim that the Earth feels. It is a shorthand for a medium with long memory, distributed coupling, thresholds, and propagating responses `interpretive`. Rock stores deformation. Fault zones remember previous slip through geometry, damage, gouge, mineralisation, permeability, and contact healing. Sedimentary basins amplify or attenuate waves according to their structure. Subduction zones carry inherited roughness, fluids, thermal gradients, and slab geometry into future rupture behaviour. These are geological facts in ordinary language. The programme's contribution, if it has one, is to place them in a common response-and-memory notation.

The thesis of this book, stated once, is this. In geophysics the programme's master equation is the elastodynamic Green's tensor; its response grammar (source, operator, boundary, propagator, observable) is how seismology already works; and its bolder claims must be earned, so that the Gutenberg-Richter law is a constraint any model must reproduce, not a consequence the programme already has.

The volume argues it in steps. The first chapter develops the seismic Green's-function contact in the field's own language: elastodynamics, source representation, reciprocity, attenuation, heterogeneous media and inverse problems. The second turns to faults, friction, Gutenberg-Richter statistics, Omori decay, rate-and-state nucleation and the criticality debates. The next six chapters test the thesis where it can be tested now: the identities it rests on, checked in Lean; the Green's function between two Swiss stations, retrieved from a month of their noise; a pre-registered test on the Swiss earthquake catalogue; a registered study of how much that test's verdicts depend on its protocol; the programme's own prediction, that $b$ tracks a spectral gap, given an operator and tested; and a synthetic test of the programme's barrier-crossing picture of nucleation. The ninth asks what "memory" could mean in geology and sets out the tests still to come. A last chapter says what each of the programme's papers contributes when read from geophysics; the papers are cited, not reprinted, and each is one step away in the programme's library.

The most important rule is this: identity at the level of an equation does not imply identity at the level of substrate, mechanism, or ontology. A seismic Green's tensor and a neural field propagator may share a formal grammar; they do not share material parameters. A Gutenberg-Richter power law and a critical phase transition may be mathematically connected in a model; the exponent still has to be derived or estimated. A fault-zone memory and a Hopfield attractor may both be energy-landscape phenomena; the mapping must preserve dimensions, variables, kernels, and observables. Mathematical co-identification is not permission to flatten science. It is a stricter demand that the type match before any theorem travels `derived-under-assumptions`.

## What a geophysicist should permit, and what they should refuse

A geophysicist should permit the programme to use familiar mathematical language. There is nothing exotic about an impulse response, a resolvent, a kernel, an eigenmode, a spectral gap, a basin, or an instability. These words already appear in wave propagation, inverse theory, normal-mode seismology, stability analysis, and nonlinear dynamics. If [T]-Theory had to invent a new physics in order to speak to the Earth, that would be a warning sign. Its most credible geological claims are precisely those that do not require new vocabulary at the first step.

A geophysicist should also permit analogy when it is declared as analogy. Science uses analogy constantly: hydraulic head and electrical potential, heat flow and diffusion, epidemics and aftershock branching, spring-slider systems and faults, sandpiles and avalanches. The problem is not analogy. The problem is an analogy that forgets its own limits. In this volume, "geological soma" is an analogy for a history-bearing medium; "fault memory" is a modelling phrase; "trauma well" is a borrowed image for metastability; "limbic constraint" is not literal geology. These phrases may help organise thought, but they do not count as evidence.

A geophysicist should refuse claims that treat a name as a derivation. Saying "criticality" does not derive the Gutenberg-Richter exponent. Saying "Green's function" does not solve earthquake nucleation. Saying "memory" does not identify a state variable. Saying "phase transition" does not define an order parameter. Saying "scale invariant" does not prove that a laboratory friction law, a regional catalogue, and a plate-boundary recurrence sequence belong to one universality class. This refusal is not hostility. It is the discipline that makes the programme testable.

The programme itself benefits from that refusal. Its evidence labels distinguish `kernel-verified`, `derived-under-assumptions`, `simulated`, `empirical-result`, `interpretive`, and `open-hypothesis`. Those labels are not cosmetic. They are the difference between a theorem in a proof assistant, a consequence of a model, a numerical result, a measurement, a conceptual reading, and a proposed research question. A geological book without those labels would be too easy to read as overclaim. A geological book with them can be bold because it is bounded.

This is why the book treats the word "exact" carefully. A seismic Green's function is exactly a Green's function for its specified operator. A scalar Helmholtz Green's function is exactly the solution of its specified scalar equation. A finite-element synthetic waveform is exactly the numerical output of a discretised model within numerical error. None of these exactitudes implies that the scalar equation exactly describes a subduction megathrust, that a social propagator exactly describes a seismic wave, or that a clinical memory kernel exactly describes a fault gouge. Exactness belongs to a statement, not to a mood.

The same care applies to "derivation". In seismology, a derivation of the Gutenberg-Richter law would specify a physical ensemble, event measure, magnitude-moment relation, scaling assumptions, finite-size cut-offs, stress or energy distribution, and observation process. It would show why the exponent has the observed value and why it varies. In the current programme, that full derivation is not present. What is present is a conjectural placement of Gutenberg-Richter statistics within a critical or near-critical field landscape. That is worth investigating, but it should be called an `open-hypothesis`.

Similarly, a derivation of Omori decay would specify the time-dependent triggering or relaxation mechanism. It might come from rate-and-state response to a stress step, afterslip-driven stressing, viscoelastic relaxation, fluid diffusion, cascade branching, or some mixture. A Green's-function phrase alone cannot decide among these. If [T]-Theory can express those mechanisms in a common kernel notation and show which conditions yield $p\approx1$, it will have added something. Until then, Omori remains a benchmark against which the programme must measure itself.

The book therefore adopts a double standard, in the good sense. It gives the programme the strongest charitable reading compatible with geophysics, then applies the harshest evidence label compatible with the current state of the work. When a claim is a standard seismological fact, it is treated as part of the field. When it is a programme mapping under assumptions, it is labelled as such. When it is an analogy, it says so. When it is a proposed test, it remains open. This is not an attempt to make the theory smaller. It is an attempt to make it usable.

## The scale of the problem

Earthquake processes span more scales than a single model usually handles. Grain contacts evolve at micrometre to millimetre scales. Gouge layers and shear bands organise at millimetres to metres. Nucleation patches may occupy metres to kilometres. Dynamic ruptures run over kilometres to hundreds of kilometres. Stress redistribution reaches fault networks and plate boundaries. Recurrence intervals range from laboratory seconds to geological millennia. Seismic waves then propagate through structures from near-fault damage zones to the whole Earth. A theory that speaks easily across scales is attractive because the problem itself demands scale coupling.

But scale coupling is not scale erasure. The constitutive law at a grain contact is not the same as the elastodynamic equation for a teleseismic P wave. A damage-zone permeability change is not an aftershock productivity law. A megathrust's thermal structure is not a basin site response. The programme's zoom operator is useful only if it keeps track of what changes when the scale changes. The geological reader should therefore interpret the "{{Val levels | form=word}} levels" not as a numerological ladder but as a reminder that every level has its own state variables and operators `interpretive`.

This point also protects the programme from a common criticism. If one hears "the same equation governs everything" as "nothing changes except labels", the claim is false. If one hears it as "many systems can be described by a source-response operator with scale-specific substrate and boundary conditions", the claim is far more defensible. Seismology already knows this. The elastic wave equation, diffusion equation, Darcy flow, heat equation, and rate-and-state ordinary differential equations are not the same equation. But all can be studied through operators, kernels, stability, and response.

The volume's title, *The Geological Soma*, should therefore be read as a provocation disciplined by method. The Earth has no clinical soma. It has crust, mantle, fluids, faults, sediments, basins, slabs, and waves. Yet it also has a body in the older physical sense: an extended material system whose present response depends on its structure and history. That is the permissible meaning. It is enough.

# Seismic Green's Functions and the Master Equation

The natural home for the programme's master equation in geophysics is not earthquake statistics but seismic wave propagation. In the simplest isotropic elastic case the displacement field $u_i(x,t)$ obeys an equation of the form

{{Eq elastodynamics | where=none; punct=,}}

{{Visualize | seismic-greens-functions-and-the-master-equation | convolution:earth | input="exp(-((t-0.3)/0.08)^2)"; kernel="exp(-((t-3)/0.15)^2) + 0.6*exp(-((t-6)/0.3)^2)"; x=[0,12]; input_label="source pulse"; kernel_label="toy Green's function $G$ (P then S)"; output_label="seismogram $= G * $ source"; xlabel="time (s, illustrative)" }} An illustrative reduction of the equation above to a single receiver: a narrow source pulse convolved with a toy Green's function kernel carrying a sharp fast (P) arrival and a broader, larger, slower (S) arrival gives an illustrative seismogram. The real Green's tensor $G_{ij}$ carries receiver direction, path, attenuation, and boundary effects that this scalar toy omits.

with density $\rho$, Lamé parameters $\lambda,\mu$, stress tensor $\sigma_{ij}$, and body force $f_i$. In a heterogeneous anisotropic Earth the constitutive tensor, density, attenuation, and interfaces become spatially dependent, and the scalar Helmholtz equation becomes a reduced or idealised member of a wider elastodynamic family. The relevant object is the Green's tensor, not merely a scalar $G$. It carries source and receiver components, phase conversions, boundary interactions, and polarisation.

A seismic Green's function can be written conceptually as $G_{ij}(x,t;x',t')$, the $i$-component of displacement at the receiver caused by an impulsive force in the $j$-direction at the source. In the frequency domain and under appropriate assumptions this becomes the resolvent of the elastic operator. It is the field's impulse response in exactly the sense used by mathematical physics. This is why the programme's Green-propagator language is not foreign to seismology `derived-under-assumptions`. It is a relabelling of something the field already uses, with the warning that the real elastic operator is richer than the scalar textbook form.

For earthquake sources, the representation theorem expresses the observed displacement as a convolution of the Green's function with an equivalent force system or moment tensor. The centroid moment tensor is not just a catalogue convenience; it encodes double-couple faulting, isotropic components, and compensated linear vector dipoles in a way that naturally couples to Green's tensors. A finite rupture is a distribution of slip in space and time convolved with these responses. To a seismologist, "source times Green's function" is not a metaphor. It is the practical architecture of waveform modelling.

This matters for [T]-Theory because it locates the strongest possible co-identification. The programme's master equation says: a substrate plus boundary conditions plus a source determines a response kernel. Seismology says: an elastic Earth model plus a source determines waveforms by Green's functions. At this tier, the mapping is a mathematical co-identification under the stated operator and boundary assumptions `derived-under-assumptions`. It does not depend on claims about consciousness, trauma, cosmology, or M-theory. Those may be part of the larger programme, but the geological contact can be assessed independently.

The scalar Helmholtz equation, $(\nabla^2+k^2)G=-\delta$, is best read as a pedagogical doorway rather than as a full crustal model. It is exact for simple scalar waves in simple media; it is an approximation or component reduction for elastic waves; it is inadequate for strong anisotropy, viscoelastic attenuation, poroelasticity, scattering in cracked media, and nonlinear near-fault damage. A hardened geophysical version of the programme should therefore speak of the elastic operator $\mathcal{L}$ and its resolvent $\mathcal{L}^{-1}$, with the scalar equation as a local or illustrative case. The programme is safer when it says "same response grammar" rather than "same scalar equation everywhere" `interpretive`.

In practice, seismic Green's functions are rarely known exactly. They are computed numerically, approximated by ray theory, inferred from ambient noise correlations, estimated by empirical Green's function methods, or embedded in inversion. Normal-mode summation works for global long-period signals; reflectivity and wavenumber integration handle layered media; finite-difference, finite-element, and spectral-element methods handle complex three-dimensional structure; full-waveform inversion updates Earth models by comparing predicted and observed waveforms. Each method is a way of approximating the response kernel of a complicated medium. The programme's language becomes useful if it can integrate these methods without pretending that a closed-form propagator exists.

The WKB or eikonal approximation occupies a particularly important place. In a slowly varying medium, high-frequency waves can be approximated by rays; phase accumulates along paths according to slowness; amplitudes evolve by geometrical spreading and focusing; caustics and shadow zones appear when the ray geometry folds. This is standard seismology, not a new theory. The programme's WKB nucleation proposal borrows the same asymptotic sensibility but applies it to transitions in a fault-state energy landscape rather than merely to wave travel through smooth velocity structure `open-hypothesis`. A geophysicist should keep those two WKB uses distinct.

Attenuation also matters. The Earth is not a lossless string. Intrinsic anelasticity, scattering, fluid effects, thermoelastic processes, grain-boundary relaxation, and partial melt can all reduce amplitudes and shift phases. The quality factor $Q$ is frequency-dependent and structure-dependent. In a Green's function this appears through complex velocities, damping kernels, or memory terms. A programme that treats the propagator as a pure Helmholtz object risks missing a central feature of seismology: the response of the Earth is dispersive and dissipative. That is not a defect for [T]-Theory; it is an opportunity to connect to its own memory-kernel language, provided the kernels are physically parameterised `derived-under-assumptions`.

Boundary conditions are equally important. A free surface doubles and converts phases; sedimentary basins trap surface waves; topography scatters; the Moho, core-mantle boundary, inner-core boundary, slab interfaces, and anisotropic fabrics all structure the response. The same source in two Earth models can yield different observed waveforms because the Green's function is different. In the programme's vocabulary, the medium is not a passive stage on which impulses travel. It is the operator that decides what an impulse can become. This sentence is interpretive, but it is grounded in ordinary wave physics `interpretive`.

The most useful geological reading of the programme's "scale invariance" is therefore modest. It should not claim that every scale has the same material equation. It should claim that the source-response architecture recurs: source, operator, boundary condition, propagator, observable. At one scale the operator is elastic; at another it may be acoustic, electromagnetic, hydrological, or social. A cross-scale comparison is legitimate only after the variables and operator class are named. The seismic case is the cleanest because the word "propagator" is already literal.

This has consequences for how the embedded Geographic Somatic Field paper should be read. The Thames Valley examples of dialect spread and parakeet flocking are not geophysics in the narrow sense. They are demonstrations of boundary-conditioned propagation across a landscape. For a seismologist, their value is not that they prove geology. Their value is that they make the programme's scale-translation rule explicit: only the response grammar is shared; the state variables and mechanisms change. That rule is precisely what prevents the geological book from becoming metaphor.

The Klöntalersee and Glarus examples sit closer to Earth science. A glacial valley can act as an acoustic resonator; a nappe structure records deformation and transport over geological time. The paper's phrase "ten-million-year wave" is best treated as interpretive compression, not as a literal oscillation in the acoustic sense `interpretive`. Geological structures do preserve the integrated result of long processes, but a preserved overthrust is not a seismogram. It is a deformed body whose present geometry constrains the history of stress, temperature, strain rate, lithology, and erosion. The propagator language should illuminate that constraint, not erase geological specificity.

A hardened [T]-Theory geophysics would therefore begin with a formal translation table. A seismic source is a moment tensor or distributed slip history. The substrate is a density-elastic-attenuation model. The operator is elastodynamic, possibly viscoelastic or poroelastic. The Green's function maps source to displacement, velocity, strain, or stress. The boundary conditions are surfaces, interfaces, anisotropy, and finite geometry. The evidence is waveform fit, travel-time residual, amplitude, phase, correlation, or inversion resolution. Any claim beyond that table should be marked as modelling proposal or interpretation.

There is a second translation table for inverse problems. In direct wave propagation, $G$ maps source to observation. In tomography or full-waveform inversion, the unknown may be the medium itself. Sensitivity kernels then describe how a perturbation in velocity, density, attenuation, or anisotropy changes a misfit. These kernels are Green's-function constructions too. If the programme speaks of the Earth as a field system with memory, inverse theory provides the technical discipline: what present observations constrain which past or present structures, and with what resolution? A "memory" that cannot be observed through an inverse kernel remains poetic.

Ambient noise interferometry is an especially suggestive example. Under suitable assumptions about diffuse wavefields and source distribution, cross-correlations of noise recorded at two stations approximate the Green's function between them [@campillo2003long; @shapiro2004emergence; @shapiro2005high]. The Earth is being "asked" by its own background noise what the response between stations is. The programme's impulse-response language maps naturally here `derived-under-assumptions`. Yet the assumptions are strong: source distribution, scattering, equipartition, preprocessing, seasonal variability, and anisotropic noise all matter. Again, the good version is precise.

## Empirical Green's functions and the discipline of approximation

Empirical Green's functions provide a useful model for how [T]-Theory should behave. In earthquake seismology, a small event near a larger event can sometimes be used as an empirical Green's function for the path and site effects shared by both. Deconvolving or scaling the small event helps isolate the source process of the larger one. The method is powerful because it does not pretend to know the whole Earth. It uses a nearby, similar path as a pragmatic kernel. Its limitations are equally instructive: source similarity, location mismatch, focal mechanism differences, finite-frequency effects, and noise all matter.

That attitude is exactly what the programme needs. A propagator is rarely a perfect Platonic object in applied geophysics. It is an estimated, filtered, band-limited, windowed, regularised, uncertainty-bearing object. If a scale-invariant theory cannot tolerate that messiness, it will fail. A mature geological [T]-Theory should speak about approximate kernels, confidence intervals, model covariance, resolution limits, and bias. The fact that the formal master equation is clean does not make the measured Earth clean.

The same lesson appears in receiver functions, site response, and coda methods. Each extracts some aspect of the medium's response under assumptions. Receiver functions separate converted phases to infer discontinuities; site-response studies estimate how shallow structure modifies shaking; coda waves sample scattering and attenuation. None is "the" Green's function in full. Each is a disciplined partial view. The programme's language of field response should therefore be plural: propagators for different observables, bands, windows, and approximations.

Full-waveform inversion makes this explicit. The forward model maps structure and source to data; the adjoint field maps residuals back into model updates; sensitivity kernels show where data constrain the Earth. The procedure is not a direct photograph of the planet but an iterative negotiation between data, physics, parameterisation, regularisation, and starting model. If the programme uses inversion as an analogy for reading geological memory, it should also inherit this humility. Memory is not recovered whole. It is inferred under constraints.

There is a philosophical payoff here. [T]-Theory often speaks as though the propagator is the field's answer to a question. Seismology teaches that the answer depends on the question's bandwidth, aperture, noise, geometry, and prior assumptions. A sparse network asks a different question from a dense array. A teleseismic body wave asks a different question from ambient noise. A strong-motion accelerometer in a basin asks a different question from a global normal-mode record. The medium has no single response independent of interrogation. This does not refute the propagator idea; it makes it operational `interpretive`.

## Source, path, site: three places for co-identification to fail

Seismologists often divide a record into source, path, and site contributions. The source describes rupture geometry, moment rate, directivity, stress drop, and focal mechanism. The path describes propagation through the Earth: velocity, attenuation, scattering, anisotropy, interfaces. The site describes local amplification, basin effects, topography, and near-surface nonlinearity. This decomposition is imperfect but practical. It also offers three distinct places where a cross-domain mapping can fail.

At the source, an earthquake is not merely a point impulse. Finite faults rupture with evolving slip, rupture velocity, healing, branching, and heterogeneity. Treating every event as a delta source may be adequate for some far-field purposes and wrong for near-fault hazard. If the programme's source term $J(t)$ is too simple, it will misrepresent rupture physics. The source is an operator in its own right, not only an input.

Along the path, scattering and attenuation alter phase and amplitude. A Green's function in a strongly heterogeneous crust may be multiply scattered, anisotropic, frequency-dependent, and sensitive to small-scale structure. The programme's scale-invariant form can accommodate this only if it allows the operator to become complex and nonlocal where needed. A scalar $1/r$ decay is not enough for coda waves, basin reverberations, or fractured media.

At the site, local geology can dominate damage. Soft sediments, basin edges, weathered layers, and topography may amplify shaking far beyond what regional source magnitude suggests. This is a reminder that boundary conditions are not decorative. They determine lived hazard. A geological [T]-Theory interested in propagators should therefore be naturally allied with seismic hazard analysis: it asks how a medium shapes response. But it must respect the empirical engineering literature rather than replacing it with a universal phrase.

The source-path-site decomposition also clarifies the programme's broader co-identification. If a social, neural, or geological system has a propagator, one still has to ask what counts as source, path, and site in that system. For faults, these are literal enough. For other domains, they may be only analogical. Geophysics can thus supply an audit template for the whole programme `interpretive`.

The chapter's conclusion is therefore simple. The seismic propagator is not a speculative import from the Soma-Field. It is standard seismology. The programme adds value only if it uses this native object as a constraint on the larger theory. If a cross-scale claim contradicts what is known about elastic Green's functions, attenuation, moment tensors, or inversion, the geological case should fail first. That is not a threat to the programme; it is the only way for the geological volume to be scientifically useful `open-hypothesis`.

# Faults, Friction, and Tectonic Criticality

The most tempting geological claim in the programme is that earthquakes are phase transitions. The temptation is understandable. A locked fault accumulates elastic strain; a small nucleation patch grows; dynamic rupture propagates; stress drops; radiated energy and frictional heat carry the transition away; aftershocks reorganise the surrounding stress field. The difference between interseismic quiet and coseismic rupture is abrupt, collective, and threshold-like. Critical language seems natural. But seismology has spent decades learning that natural language about thresholds can mislead.

The Gutenberg-Richter law is the usual entry point. In its cumulative form, $\log_{10}N(M)=a-bM$, the number of earthquakes at or above magnitude $M$ decreases approximately exponentially with magnitude, which corresponds to a power law in seismic moment. The $a$-value reflects productivity and catalogue scale; the $b$-value is commonly near one but varies. Low $b$-values are often associated with higher differential stress or larger relative proportion of big events; high $b$-values with swarms, volcanic settings, induced seismicity, or heterogeneous stress and material conditions. These associations are useful but not universal.

Some programme drafts have claimed that $b\approx1$ follows from the universality class of the somatic tensor field. In this book that sentence must be softened. No derivation is available here that takes an elastic-frictional fault ensemble, specifies its state variables and symmetries, computes a critical exponent, converts that exponent into a seismological $b$-value, and predicts regional variation. Until such a derivation exists, the Gutenberg-Richter connection is an `open-hypothesis`. It may be a valuable target. It is not yet a result.

Self-organised criticality is the closest existing debate. The sandpile image suggested that slowly driven threshold systems naturally evolve to a critical state in which events of all sizes occur without a characteristic scale. Earthquakes look similar in their frequency-magnitude statistics, clustering, and cascade behaviour. But faults are not simple sandpiles. They have long-range elastic interactions, dynamic weakening, fluids, thermal pressurisation, rate-dependent friction, geometrical segmentation, inherited roughness, off-fault damage, finite seismogenic thickness, aseismic creep, and catalogues with detection thresholds. Whether the crust is "self-organised critical" depends on which of these features are essential and which can be renormalised away.

The programme can improve its criticality language by refusing to use SOC as a slogan. A better claim is: some seismic observables resemble critical phenomena; the programme proposes an energy-landscape and propagator notation in which spectral-gap closure, correlation length, and barrier crossing can be stated; this notation should be compared against SOC, ETAS, rate-and-state, and characteristic-earthquake alternatives `open-hypothesis`. That comparison is a research programme, not a conclusion.

Omori decay is the second statistical pillar. After a mainshock, aftershock rates commonly follow $n(t)=K/(c+t)^p$. The modified law captures short-time regularisation by $c$ and variable decay by $p$. The law is compatible with several mechanisms: stress corrosion, afterslip, rate-and-state response to stress steps, viscoelastic relaxation, pore-fluid diffusion, and branching cascades. ETAS treats earthquakes as events that trigger further events according to empirical productivity, temporal, spatial, and magnitude kernels. It is phenomenological but powerful. A Green's-function account of aftershocks must therefore say whether it is replacing ETAS, deriving ETAS kernels, or adding a physical stress/state layer beneath them.

Rate-and-state friction offers a more mechanistic route. In the Dieterich seismicity-rate formulation, a sudden Coulomb stress change modifies seismicity rate through a state variable whose evolution depends on stressing rate and the parameter $A\sigma$ [@dieterich1994constitutive]. This produces aftershock-like decays without needing each aftershock to be a direct independent clock. It also connects to laboratory friction. If [T]-Theory's memory kernel is to be geological, it should probably pass through this door. The "field memory" of a fault is not just a poetic trace of past ruptures. It is the evolving distribution of contact age, real area of contact, gouge fabric, damage, pore pressure, chemical healing, and stress heterogeneity.

## Rate-and-state friction as a correspondence principle

The rate-and-state framework is a useful correspondence principle for this volume. In physics, a new theory is expected to reduce to a successful older theory in the regime where the older theory works. The same should be demanded here. Where laboratory friction and rate-and-state models explain observed behaviour, [T]-Theory should reduce to them or explicitly state why it differs. This is not optional. It is the price of entering fault mechanics.

The state variable $\theta$ is especially important because it already carries memory. In the ageing law, stationary contact allows state to grow; in the slip law, state evolves with slip. The critical slip distance $D_c$ sets a memory length. Velocity weakening, $a-b<0$, allows instability under appropriate stiffness; velocity strengthening promotes stable sliding. These are not metaphors for memory and stability; they are experimentally grounded parameters. If the programme wants a Hopfield-like memory matrix, it should show how such parameters populate or constrain it.

One can imagine a hierarchy. At the smallest level, contact populations age, break, and reform. At an intermediate level, gouge fabric and shear localisation evolve. At a fault-patch level, rate-and-state variables control stability. At a network level, elastic stress transfer couples patches. At a catalogue level, event statistics emerge. A Hopfield landscape might be a reduced description of this hierarchy. But the reduction must preserve what matters: frictional stability, stress conservation, pore pressure, normal stress, and geometry. A reduction that erases friction is not a geological theory.

The Dieterich aftershock formulation is also a warning against unnecessary novelty. It already converts a stress step into a time-dependent seismicity rate. If the programme claims a memory kernel explains aftershocks, it should compare directly with Dieterich's rate-state kernel. Does it reproduce the same form? Does it add spatial structure? Does it handle variable stressing rate or aseismic slip better? Does it predict where ETAS parameters should change? The answer may be yes, but only a head-to-head comparison will tell.

Laboratory data should be the first court of appeal. Stick-slip experiments can vary normal stress, stiffness, humidity, temperature, gouge, loading rate, and fluid pressure. Acoustic emissions give catalogues with known boundary conditions. High-speed imaging and strain measurements can reveal nucleation. If [T]-Theory cannot identify its $q$, $V(q)$, and effective noise scale in such systems, it is unlikely to do so first on the San Andreas or Nankai megathrust. Conversely, if it succeeds in the lab, it earns the right to scale up cautiously.

## Slow slip, tremor, and mixed modes

Any field account of faults must handle more than ordinary earthquakes. Slow slip events release strain over days to months with little high-frequency radiation. Tectonic tremor consists of low-amplitude, emergent signals often associated with deep slow slip. Very-low-frequency earthquakes, low-frequency earthquakes, repeating earthquakes, and aseismic creep occupy a spectrum between locked and dynamically rupturing behaviour. Subduction zones in particular show that the boundary between seismic and aseismic slip is not binary.

This spectrum is good news for an energy-landscape theory. It suggests that faults can traverse the landscape by different paths: abrupt inertial rupture, stable creep, episodic slow slip, tremor-mediated release, or mixed cascades. A single threshold model is too simple. The programme's language of basins and barriers could help describe why one region releases energy seismically and another aseismically under similar loading `open-hypothesis`. But it must incorporate frictional stability, effective normal stress, temperature, fluids, and lithology.

Slow slip also offers a better testing ground for memory than large earthquakes. Geodetic time series observe repeated slow slip cycles in some regions; tremor catalogues provide high-resolution timing; models can estimate slip distributions. If the programme predicts that previous slow slip changes the barrier for future episodes, or that a spectral gap narrows before slow slip onset, those predictions might be testable within years rather than centuries. The same is true for repeating earthquakes on creeping faults, where nearly identical sources reveal small-scale repeating failure of asperities.

Mixed modes also complicate Gutenberg-Richter interpretation. If part of the strain budget is released aseismically, event-size statistics alone do not describe the full energy landscape. A region with high tremor and slow slip may have different seismic $b$-values not because the universal exponent changed but because the system partitions deformation differently. A geological [T]-Theory should therefore include aseismic degrees of freedom in its state vector. Otherwise it risks fitting the shadow of the process rather than the process.

## Fluids, temperature, and effective stress

Faults are not dry elastic cracks in an otherwise simple solid. Fluids alter effective normal stress, promote or inhibit mineral reactions, change permeability, and mediate pressure diffusion. Elevated pore pressure can bring faults closer to failure; dehydration reactions in subduction zones may contribute fluids; hydrothermal systems produce swarms; injection can induce seismicity. Thermal processes such as flash heating and thermal pressurisation can dynamically weaken faults. These effects are central, not secondary.

For the programme, fluids and temperature are where the phrase "effective field" must earn its keep. An energy landscape for a fault cannot be only elastic strain energy. It must include effective stress, pore-pressure evolution, thermal state, chemical reactions, and permeability feedbacks where relevant. The "barrier" to rupture may be lowered by pressure diffusion or thermal weakening rather than by an abstract topological operation. If those processes can be represented in a reduced potential, the reduction should show how.

Induced seismicity again offers a test. Injection changes pore pressure and effective stress in partly measurable ways. Seismicity often migrates; $b$-values and rates can change; shut-in may or may not stop events immediately. A propagator model could describe pressure diffusion, poroelastic stress changes, and earthquake triggering in one operator framework. But this is already an active field with physical models. The programme must add predictive structure or conceptual clarity, not merely rename pressure diffusion as a somatic wave.

The same caution applies to volcanic and geothermal settings. Swarms, tremor, and deformation may be driven by fluids and magma rather than tectonic stress alone. They are attractive cases for field models because sources are distributed and media are responsive. They are also dangerous for over-generalisation because multiple mechanisms produce similar statistics. A geological soma that ignores fluids would be too dry to describe the Earth.

In rate-and-state language, nucleation occurs when a velocity-weakening patch exceeds a critical size or when stiffness falls below a frictional stability threshold. The details depend on $a-b$, normal stress, critical slip distance $D_c$, shear modulus, effective stiffness, geometry, and loading. This is already a barrier problem in a broad sense: the system can remain stable under small perturbations but become unstable when state and stress pass a condition. The programme's WKB expression becomes interesting only if it yields a calculable correction or alternative to the rate-and-state nucleation rate `open-hypothesis`.

One possible translation is to treat $q$ as a low-dimensional reaction coordinate extracted from a high-dimensional fault-state vector. That vector might include average slip deficit, maximum shear stress, state variable distribution, pore pressure, damage, and a measure of locked-patch coherence. The potential $V(q)$ would not be a literal gravitational potential but an effective quasipotential or large-deviation landscape estimated from simulations, laboratory experiments, or data-assimilating models. The "energy" $E$ would be the current driving level, and $\hbar_{\text{geo}}$ would be an effective noise/action parameter. In stochastic dynamical systems this is not absurd. But every word in that sentence requires operational work.

The language of WKB should also be compared with Kramers escape and Freidlin-Wentzell large deviations. Rare transitions in noisy systems often have probabilities proportional to $\exp(-S/D)$, where $S$ is an action or barrier and $D$ a noise amplitude. The programme's proposed

$$
P_{\text{nucl}}\approx \exp\left[-\frac{2}{\hbar_{\text{geo}}}
\int_{q_1}^{q_2}\sqrt{2m\,(V(q)-E)}\,dq\right]
$$

{{Visualize | fluids-temperature-and-effective-stress | energy-landscape:earth | U="x^2/2 - 0.6*x^3/3"; x=[-1,2.5]; ball=0; barrier=true; xlabel="reaction coordinate $q$ (illustrative)"; ylabel="$V(q)$" }} An illustrative shape for the reduction coordinate $q$ (of effective mass $m$, the $2m$ in the exponent): a locked state in the well and a barrier the state must cross to nucleate. The exponential in the equation above penalises crossing this barrier at a rate set by $\hbar_{\text{geo}}$; the real potential, its barrier height and its reaction coordinate are not yet specified from laboratory or field data.

has the right exponential sensitivity to barrier shape, but its exact square-root action is imported from semiclassical tunnelling. For geological systems the more defensible claim is that an exponential action law may describe nucleation probability under a suitable reduction `open-hypothesis`. Literal quantum terminology should be avoided unless a genuine quantum mechanism is being asserted, which this book does not assert.

The physical processes at a fault tip are not merely thermal noise crossing a smooth barrier. They include dilatancy, compaction, flash heating, thermal pressurisation, dynamic weakening, acoustic fluidisation hypotheses, off-fault plasticity, rupture directivity, supershear transition, roughness interactions, and fluid pressure changes. Some earthquakes begin with slow nucleation; others appear abrupt at available resolution. Slow slip and tremor show that faults can release strain aseismically or in mixed modes. Induced seismicity shows how fluid pressure and anthropogenic operations alter failure conditions. A [T]-Theory nucleation model must be humble before this diversity.

The programme's "spectral gap" language may be more promising than its "tunnelling" rhetoric. In a linearised system near stability, eigenvalues of the governing operator determine whether perturbations decay or grow. A locked fault approaching instability might be described by decreasing stability margins, increasing susceptibility, longer correlation lengths, or growing coherent modes. In laboratory stick-slip and numerical simulations, one can sometimes observe precursory localisation, accelerating acoustic emissions, changing $b$-values, or critical slowing down. A spectral-gap proposal could ask whether a measurable operator inferred from microseismicity, geodesy, or lab sensors loses its gap before failure `open-hypothesis`.

This connects naturally to aftershock spatial kernels. The generated anchor paper suggested an $e^{-kr}/r$ Yukawa-like decay. In a homogeneous scalar screened medium that form is familiar. Real aftershock zones, however, follow fault geometry, stress lobes, damage zones, depth limits, and network topology. A single isotropic radial kernel is unlikely to survive contact with data except as a first approximation. A stronger version would say: the aftershock spatial density should follow the anisotropic elastic or rate-state response kernel appropriate to the medium, and the scalar Yukawa form is a pedagogical special case. That version is testable and geophysically literate `derived-under-assumptions`.

Pre-seismic electromagnetic anomalies require even greater care. Reports of electric, magnetic, ionospheric, or luminous precursors have a complicated history, with problems of noise, retrospective selection, non-tectonic sources, instrumentation, and reproducibility. A programme claim that EM anomalies are "CEMI-like fluctuations" is at best an open hypothesis. To become science, it must specify frequency bands, sensor geometry, source mechanisms, controls for cultural and industrial noise, solar and ionospheric conditions, hydrological effects, and blind prospective tests. Otherwise it belongs to the long catalogue of earthquake precursor claims that looked suggestive after the fact `open-hypothesis`.

The criticality debate also intersects with the characteristic earthquake model. Some faults appear to have repeated ruptures of similar size on similar segments; palaeoseismic trenches show event histories that can look quasi-periodic; segmentation and barriers matter. Other catalogues look scale-free over broad ranges. The field has never been cleanly divided between "critical" and "characteristic"; both patterns can appear depending on scale, fault maturity, loading, and observation window. The programme's Hopfield landscape can accommodate both: a deep attractor may generate recurrent similar events, while a rough landscape near instability may generate scale-free cascades. But accommodating both is not predicting either.

For this reason, the geological use of "phase transition" should be operational. A phase transition in physics involves an order parameter, control parameter, susceptibility, correlation length, symmetry or topology change, and finite-size behaviour. What is the earthquake order parameter? Possibilities include slip rate, coherent rupture area, stress-drop connectivity, fraction of a fault patch in dynamic weakening, or a largest-cluster measure in a damage network. What is the control parameter? Shear stress, state variable, pore pressure, loading rate, effective temperature, or a composite? What diverges or peaks? Without answers, "phase transition" remains evocative `interpretive`.

The programme has one advantage here: it is willing to state failure conditions. A geological [T]-Theory should fail if WKB/action laws do not improve nucleation-rate models under pre-registered tests; if inferred spectral gaps do not behave differently before failure than in matched non-failure intervals; if $b$-value variations are fully explained by known catalogue and stress effects with no residual predicted by the proposed coupling variables; if aftershock kernels do not match the claimed propagator forms; or if the mapping to rate-and-state variables cannot be made dimensionally coherent. A theory that cannot lose cannot help seismology.

## Statistical baselines and the danger of hindsight

Earthquake catalogues invite hindsight. A cluster occurs, and afterwards one can often find a $b$-value change, a quiescence patch, a foreshock sequence, a geodetic anomaly, a gas signal, an electromagnetic fluctuation, or a pattern in small events. Some of these may be physically meaningful. Many will be products of multiple testing, catalogue incompleteness, changing detection thresholds, or ordinary clustering. Any new programme must protect itself against retrospective success.

The statistical baseline should therefore be explicit. For short-term clustering, ETAS or related branching models are natural nulls. For stress-mediated triggering, Coulomb and rate-state models are natural comparisons. For operational forecasting, one should compare against established prospective forecast experiments and scoring rules. For $b$-value studies, the null must include magnitude completeness, finite sample effects, spatial smoothing choices, and uncertainty in magnitude estimates. For laboratory failure, null models include standard frictional stability and acoustic-emission criticality analyses. A [T]-Theory prediction is useful only if it beats an appropriate null.

Prospective testing is particularly important for proposed precursors. A pre-seismic anomaly that is identified after the earthquake is not the same as an anomaly declared before the earthquake in a locked protocol. The protocol should define station selection, preprocessing, alarm thresholds, spatial and temporal windows, target magnitude range, and evaluation metrics. It should also count misses and false alarms. This is the difference between a research hypothesis and a story about a past event.

The WKB proposal lends itself to prospective form if made quantitative. Given a data stream and a fault-state estimate, it should output a rate multiplier or probability curve. That curve can be scored against observed events and non-events. If the model only explains why an event was likely after the event occurred, it has failed the operational test. If it raises probabilities too often, it may be scientifically interesting but operationally poor. The book does not demand immediate hazard utility, but it does demand honest scoring.

This statistical discipline should also be applied to claims of universality. Power laws are common in complex systems, but not every power law shares a universality class. Fitting a straight line on a log plot is not enough. One needs range, uncertainty, alternative distributions, finite-size cut-off, catalogue bias, and generative mechanism. The programme's scale-free language will be credible only when it distinguishes genuine scaling from broad but non-universal variability.

The chapter's positive proposal is therefore disciplined synthesis. Use Gutenberg-Richter and Omori not as trophies but as constraints. Use SOC not as a settled foundation but as a debated analogue. Use rate-and-state friction as the first required translation layer. Use WKB only as an effective rare-transition formalism. Use Hopfield energy landscapes only when the stored geological variables can be named. Use spectral gaps only when the operator and data window are specified. Then the geological soma becomes a research programme rather than a metaphor.

# Checked: The Identities the Thesis Rests On

The thesis says that the programme's response grammar is how seismology already works. That is a claim about mathematics before it is a claim about the Earth, and mathematics can be checked. This chapter takes the identities the claim rests on, states them in their simplest exact form, and has them checked by the Lean proof assistant. What Lean checks is narrow and hard: that a statement follows from its definitions, with no step taken on trust. It does not check that the Earth is one-dimensional, lossless or homogeneous; it checks that the identities say what seismologists use them to say. The label is therefore `kernel-verified` for the statements and `derived-under-assumptions` for their use on the Earth.

## A source through the Green's function

The representation theorem is the backbone of waveform modelling: the observed displacement is the source convolved with the medium's Green's function. Its simplest exact case is a uniform string, or a one-dimensional elastic medium of wave speed $c$, set moving by an initial velocity $v_0(x)$. The Green's function of the one-dimensional wave equation is $1/(2c)$ inside the cone $|x - s| < ct$ and zero outside it, and spreading the source through it gives d'Alembert's solution:

$$u(x,t) = \frac{1}{2c}\int_{x-ct}^{x+ct} v_0(s)\,ds = \frac{V(x+ct) - V(x-ct)}{2c}, \qquad V' = v_0 .$$

Lean checks the three things that make this the response to that source: the medium starts at rest, $u(x,0) = 0$ (`dalembert_at_rest`); it takes the source's velocity, $\partial_t u(x,0) = v_0(x)$ (`dalembert_velocity`); and it obeys the wave equation, $\partial_t^2 u = c^2\,\partial_x^2 u$, wherever the source is twice differentiable (`dalembert_wave`). The theorems are in `TTLib.Books.Geophysics.Formal` and rest only on Lean's standard axioms. Nothing here is new to seismology; that is the point. The programme's claim that its grammar is seismology's own is, in this case, not an analogy but a checked identity.

## Green's functions from noise

The second identity is younger and more surprising. Under suitable conditions the cross-correlation of noise recorded at two stations approximates the Green's function between them [@campillo2003long; @shapiro2004emergence]: the Earth's background noise answers the question that an earthquake between the stations would have asked. The programme reads this as the field's response measured without a source of one's own, and if that reading is right it should survive being stated exactly.

The exact statement is made in one dimension and in discrete time. Two stations sit at travel times $d_1$ and $d_2$ from a reference point. White noise arrives from both sides: from the left, reaching a station $d$ after it passed the reference point, and from the right, $d$ before. Each station records the sum. The average product of the two records at lag $\tau$, over the noise, is then one at $\tau = d_2 - d_1$, one at $\tau = d_1 - d_2$, and zero at every other lag (`retrieval`): a pulse travelling from the first station to the second and one travelling back, the causal and anticausal Green's functions between them, whatever the time at which one starts listening.

The same model shows what the method rests on. With noise from one side only, the average product keeps the causal pulse and loses the anticausal one (`one_sided`). Real noise is not white, not evenly spread, and not one-dimensional, and the assumptions of equipartition and source distribution are known to matter [@shapiro2005high]. The proof does not remove those assumptions; it makes them visible. A theorem in which the one-sided case visibly fails is a better guide to the method's limits than a sentence that says "under suitable conditions".

## The magnitude law and the moment law

A third identity is shorter. Magnitude is logarithmic in seismic moment, $\log_{10} M_0 = 1.5\,M + c$ [@hanks1979moment]. A population of earthquakes whose moments follow a power law, $N(\geq M_0) \propto M_0^{-\beta}$, therefore follows the Gutenberg-Richter law with $b = 3\beta/2$; Lean checks the step (`b_from_moment`). The identity matters for the thesis because it says what "deriving Gutenberg-Richter" would mean: deriving the exponent $\beta$ of the moment distribution from a specified fault population. A mean-field population gives $\beta = 1/2$ and so $b = 3/4$; $b = 1$ needs $\beta = 2/3$. The programme has not yet derived either.

## What the checks do not do

Three limits should be stated plainly. The one-dimensional representation is exact for its operator; the Earth's operator is elastic, three-dimensional, attenuating and heterogeneous, and the chapters above say what that adds. The noise identity is exact for white, two-sided noise in discrete time; real records need the corrections the seismological literature has developed. And the magnitude-moment step is exact for the stated scale; real catalogues mix magnitude types and detection limits. These limits are not failures of the checks. They are the boundary between what the programme can prove and what it must measure, and the next chapters move across it.

# Green's Functions from Swiss Noise

The previous chapter checked, in Lean, what the noise method rests on: in a one-dimensional model with white noise from both sides, the average product of two stations' records is the Green's function between them, a pulse each way; with noise from one side only, one pulse survives and the other is lost. A checked identity about a model is half of a claim. The other half is whether the Earth behaves like the model, and that can be measured with two seismometers and a month of the Earth's background hum.

## The noise and the stations

The Earth is never still. Below about one hertz its background motion is dominated by the microseism, a hum generated by ocean waves. The strongest part, the secondary microseism at periods of about five to ten seconds, comes from pairs of ocean waves travelling in opposite directions, whose interference presses on the sea floor at twice the waves' frequency [@longuethiggins1950theory]. In the European winter its main sources lie in the North Atlantic, and the noise it sends across the continent travels mostly as Rayleigh waves arriving from the north and west [@stehly2006study]. The noise is therefore neither white nor evenly spread, which makes it a good test of the one-sided case in the model.

Two stations of the Swiss national network were chosen with that in mind: MUTEZ, near Basel at the edge of the Jura, and PANIX, in the Grisons, 134 kilometres apart along a line running from north-west to south-east. Their broadband instruments record continuously; the study used the vertical component at one sample per second, for the thirty-one days of January 2023, from the European Integrated Data Archive's node at ETH Zurich [@sed1983networks]. The stations, the month, the processing, the windows and three predictions were registered before any record was fetched (commit `37cf3bf6`).

## The method

The processing is the standard one [@bensen2007processing], stated so that it could be repeated without asking. Each day's record at each station was demeaned, detrended and band-passed between 0.1 and 0.2 hertz, the band of the secondary microseism. Each sample was then replaced by its sign. This one-bit normalisation keeps the phase of the noise and discards its amplitude, so that an earthquake or a passing lorry cannot dominate a day. The spectrum was whitened over the band, so that no frequency within it dominates either. The two stations' days were then cross-correlated,

$$C(\tau) = \sum_t u_{\text{MUTEZ}}(t)\, u_{\text{PANIX}}(t + \tau),$$

for lags $\tau$ up to 200 seconds either way, and the thirty-one daily correlations were added. A positive lag means a wave that passes MUTEZ first and PANIX $\tau$ seconds later: the causal side, waves travelling south-east. A negative lag is the acausal side, waves travelling north-west. As registered, no correction for the instruments' response was made: the study measures an arrival time, and the last section says what that leaves out.

The predictions were tied to fixed windows. The signal window is the range of lags at which a surface wave of 2 to 4 kilometres per second would cross the 134 kilometres: from 33.5 to 67 seconds. The noise level is the root-mean-square of the stack at lags of 150 to 200 seconds, where no wave between the stations can be. The signal-to-noise ratio of a side is the peak of the stack's envelope inside the signal window, divided by that noise level.

- **N1.** The month's stack peaks, on at least one side, inside the signal window, with a signal-to-noise ratio above 5: the Green's function emerges, at a crustal surface-wave speed.
- **N2.** The causal side, waves from the north-west, is the larger: the noise is one-sided, as the Lean model's one-sided case describes.
- **N3.** The month's stack has a higher signal-to-noise ratio than the stack of its first five days: the arrival grows out of the noise as the noise is averaged.

## What the records say

All thirty-one days were complete at both stations. The script that fetches and processes them (`books/T-Theory/geophysics/noise_ncf.py`) writes the stack's measurements into Lean, where the predictions are decided (`TTLib.Books.Geophysics.NoiseJudge`).

| Stack | Side | Largest envelope at | Inside the window at | Signal-to-noise ratio |
|---|---|---|---|---|
| 31 days | causal (to the south-east) | 49 s | 49 s | 54.9 |
| 31 days | acausal (to the north-west) | 32 s | 34 s | 2.9 |
| first 5 days | causal | 49 s | 49 s | 44.9 |
| first 5 days | acausal | 63 s | 63 s | 3.6 |

**N1 holds.** On the causal side the stack has one clear arrival, at 49 seconds, standing nearly fifty-five times above the noise. Over 134 kilometres that is a speed of 2.73 kilometres per second (`cSpeed`), in the range at which a Rayleigh wave of five to ten seconds' period travels through a continental crust whose upper kilometres include the sediments of the Molasse basin. The Green's function between two points in Switzerland has been retrieved from a month of noise, with no earthquake and no source of the observer's own.

**N2 holds.** The acausal side has no arrival: its largest value stands three times above the noise, and the two largest values in the two stacks fall at different lags. The noise came from the north-west, as the microseism's sources predicted, and only the causal half of the Green's function was retrieved. This is the one-sided case of the Lean model, `one_sided`, met on real records: noise from one side keeps the pulse travelling away from it and loses the pulse travelling towards it.

**N3 holds.** The causal side's signal-to-noise ratio grows from 44.9 in five days to 54.9 in thirty-one. The acausal side's does not grow; it stays below five (`cAcausalFlat`). That contrast is the method's own test of what is signal. Averaging more noise strengthens what is coherent between the stations and leaves the rest where it was; an arrival that did not grow with the stack would not be an arrival.

## What the measurement says about the thesis

The thesis says that the programme's response grammar is how seismology already works. This chapter is the plainest evidence for it in the book, because the measurement does not use the programme's language at all. A source was never set off. The response between two points of the Earth was read from the medium's own background motion, and the result is a Green's function travelling at the speed the crust allows. The Lean model said in advance what the measurement should show, including the half that would be missing, and the records showed it.

The limits are the method's own. The growth of the signal-to-noise ratio is modest, from 44.9 to 54.9 rather than the factor of two and a half that averaging six times as much independent noise would give, because the microseism is not independent from day to day: a storm in the North Atlantic lasts for days. The one-sided noise means that only one direction was measured, and a second pair of stations at right angles, or a summer month with a different source distribution, would be needed to measure the other. The two instruments' responses were not removed, and a difference between them could move the arrival by a fraction of a period. One month and one band give one arrival time; the dispersion curve, the arrival time as a function of period, is what tomography needs, and it would take a longer record and a set of bands. What the chapter shows is the principle, measured: the propagator is not a metaphor in seismology. It can be recorded.

# The Swiss Catalogue: A Pre-registered Test

The thesis calls the Gutenberg-Richter law a constraint. A constraint is only as good as the number it fixes, so this chapter measures the number in the author's own country, on public data, under a protocol written down before the data were seen.

## Why Switzerland, and why pre-register

Switzerland is a small country with a dense national seismic network and an open catalogue, maintained by the Swiss Seismological Service at ETH Zurich and served through a standard web service [@sed1983networks]. Its seismicity is moderate and well recorded, and it spans two tectonic regimes close together: the Valais, in the south-west, where faulting is largely extensional and strike-slip, and the northern foreland of the Alps (the Molasse basin, the Jura and the edges of the Rhine Graben), where strike-slip and thrust faulting dominate. Glarus, where the programme began, lies between them.

A $b$-value is easy to compute and easy to compute wrongly: the result depends on the completeness magnitude, the estimator, the region and the period, and every one of those can be chosen after the fact to give a pleasing answer. The protection is pre-registration. Before any data were fetched, the method and three predictions were written into the programme's issue file and committed to its public repository (11 December 2026, commit `ef2fa814`). The method: the catalogue's earthquakes from 2010 to 2024 with a local magnitude, in three regions (Switzerland as a whole, 45.7-47.9° N, 5.8-10.6° E; the Valais, 45.9-46.5° N, 6.8-8.4° E; the northern foreland, 47.2-47.9° N, 7.0-9.6° E); magnitudes in 0.1 bins; the completeness magnitude by maximum curvature plus 0.2 [@woessner2005assessing]; $b$ by the maximum-likelihood estimate of Aki and Utsu with the bin correction [@aki1965maximum; @utsu1965method],

$$b = \frac{\log_{10} e}{\bar M - (M_c - \Delta M/2)},$$

and a 95% interval from 1000 bootstrap resamples. The predictions:

- **Prediction 1, the constraint.** Switzerland's $b$ lies in the conventional range [0.8, 1.2].
- **Prediction 2, the stress association.** $b$ in the Valais exceeds $b$ in the northern foreland, their 95% intervals apart. This is seismology's prediction, not the programme's: across stress regimes, $b$ is highest for normal faulting and lowest for thrust faulting [@schorlemmer2005variations].
- **Prediction 3, the programme's own.** "$b$ tracks the spectral gap": no measurable spectral gap is defined for a fault population, so the prediction cannot yet be tested, and the book says so instead of improvising one.

## What the data say

The catalogue holds 15,444 earthquakes in the period. The script that fetches and summarises it (`books/T-Theory/geophysics/sed_bvalues.py`) writes its numbers into Lean, where the verdicts are decided (`TTLib.Books.Geophysics.Data`); Lean also checks that each $b$ is the maximum-likelihood formula's from its region's mean magnitude.

| Region | Events | $M_c$ | Events at or above $M_c$ | $b$ | 95% interval |
|---|---|---|---|---|---|
| Switzerland | 15,444 | 1.0 | 7,480 | 0.798 | 0.781 to 0.814 |
| Valais | 6,019 | 1.0 | 2,372 | 0.886 | 0.856 to 0.922 |
| Northern foreland | 1,670 | 1.1 | 872 | 0.761 | 0.714 to 0.805 |
| Glarus | 866 | 1.0 | 463 | 0.763 | 0.708 to 0.825 |

**Prediction 1 fails, narrowly.** Switzerland's $b$ is 0.798, just below the registered lower bound of 0.8, although its interval reaches 0.814. The verdict stands as registered; the registered statement was about the estimate. It is worth saying what this does and does not mean. It does not mean that Swiss earthquakes violate the Gutenberg-Richter law: above the completeness magnitude their numbers fall away exponentially with magnitude, as the law says. It means that the conventional "$b$ near one" is too loose a description of this country, or that the protocol's choices pull the estimate down. Both are plausible. Maximum curvature is known to underestimate the completeness magnitude in catalogues that mix regions and periods of different completeness, and an underestimated $M_c$ biases $b$ low [@woessner2005assessing]; the catalogue was not declustered, and aftershock sequences and swarms move $b$ in either direction. A test with a different completeness method or a declustered catalogue is worth running, but it is a new test, labelled as such, not a rescue of this one; the next chapter runs it.

**Prediction 2 holds.** The Valais has $b = 0.886$, the northern foreland 0.761, and their intervals do not overlap. Switzerland reproduces the stress association that Schorlemmer, Wiemer and Wyss found worldwide. The credit belongs to seismology: the programme predicted nothing here that the field had not. That is exactly what the thesis says it should expect. A response-and-memory theory of faults earns its place only if it reproduces such variations and then explains something they do not.

**Prediction 3 stays open.** The programme's statement that $b$ tracks the spectral gap of the fault population becomes testable only once the operator is named, together with the window over which its gap is measured. In this test it was an `open-hypothesis`, and the honest verdict is that it was not tested. A later chapter names an operator, registers a test and runs it.

Glarus (46.8-47.2° N, 8.8-9.4° E) was not in the registration; it was added afterwards, by the same method, for description only. With $b = 0.763$ it sits with the foreland, as its thrust-dominated setting would lead one to expect, but nothing was predicted for it and nothing is claimed.

## What the test says about the thesis

The test supports the thesis in its modest form and corrects it in one place. The modest form: the Gutenberg-Richter law holds and its $b$ varies with stress regime in the way seismology predicts, so any field model of Swiss faults must reproduce both. The correction: "$b$ near one" is not the constraint; the constraint is the measured $b$ and its regional pattern. A programme that wants to derive Gutenberg-Richter must aim at Switzerland's measured $b$ and at the difference between the Valais and the foreland, not at a round number; the next chapter shows that the measured $b$ itself depends on how it is measured.

# How Much the Verdicts Depend on the Protocol

The previous chapter's verdicts came from one protocol, and a protocol is a set of choices. Each was defensible, and each could have been made otherwise: another way to find the completeness magnitude, another treatment of aftershocks, another estimator. A verdict that holds only under one set of choices says as much about the choices as about the Earth. The way to find out is a sensitivity study: the same data, the same question, under the other defensible choices, each stated in advance.

This study was designed after Prediction 1 had failed, and that fixes what it can do. It cannot reverse the verdict: a failed prediction followed by a search for the protocol under which it would have held is the familiar route to a false result, and the programme's pre-registration exists to close it. What the study can do is say how much the verdict tells us. So it was registered in the same way as the first test, before anything in it was computed: its variants and three predictions of its own were committed to the programme's issue file on the evening of 11 December 2026 (commit `dff47425`), together with the rule that each verdict is Lean's and that a failed prediction is reported as failed. The catalogue, the regions, the magnitude bins and the estimator are the first test's; only the choices under study change.

## The completeness magnitude

A catalogue records every earthquake above some magnitude and a falling fraction of those below it. The completeness magnitude $M_c$ is the magnitude above which the record is taken to be whole, and the Gutenberg-Richter fit uses only the events at or above it. The choice matters in one direction more than the other. Set $M_c$ too high and one discards good data, so the estimate is noisier but not biased. Set it too low and one includes a band of magnitudes in which small events are missing; the distribution looks flatter than it is, and $b$ comes out low.

The first test found $M_c$ by maximum curvature, the magnitude bin with the most events, plus 0.2 as a correction [@woessner2005assessing]. It is quick and robust, and it is known to underestimate $M_c$ when a catalogue joins regions or periods of different completeness. A national catalogue over fifteen years does both: the network was densified during the period, and station spacing differs between the Alpine valleys and the foreland. The study tried the two methods designed to do better.

**(a) $b$-value stability.** Above the true completeness magnitude, raising $M_c$ further should change $b$ only by chance; below it, raising $M_c$ removes the deficit and $b$ climbs. The method looks for the point where $b$ stops climbing [@cao2002temporal; @woessner2005assessing]. For each candidate $M_c$ it computes $b$ and compares it with the mean $\bar b$ of the estimates at $M_c, M_c + 0.1, \dots, M_c + 0.5$. It takes the smallest $M_c$ for which the difference lies within the estimate's own uncertainty, as given by Shi and Bolt [@shi1982standard]:

$$\left|\bar b - b(M_c)\right| \le \delta b, \qquad \delta b = 2.3\, b^2 \sqrt{\frac{\sum_{i=1}^{n} (M_i - \bar M)^2}{n(n-1)}} .$$

**(b) Goodness of fit.** A Gutenberg-Richter law with the estimated $b$, scaled to the number of events above $M_c$, predicts how many events fall in each magnitude bin. The method takes the smallest $M_c$ for which the observed counts $B_i$ and the predicted counts $S_i$ differ by at most ten per cent of the events [@wiemer2000minimum]:

$$\frac{100}{n} \sum_i \left|B_i - S_i\right| \le 10 .$$

Wiemer and Wyss, who proposed the method, fall back on another level, or on maximum curvature, when no magnitude meets the criterion. The registration named the ten per cent criterion and no fallback, so where no $M_c$ meets it the variant is reported as undefined for that region, not repaired.

Both methods were required to leave at least fifty events above $M_c$, and stability needs fifty above $M_c + 0.5$, so that each $b$ in the comparison is an estimate rather than an accident.

## Aftershocks

The Gutenberg-Richter law is usually stated for a catalogue's independent events, and the maximum-likelihood estimate assumes independent magnitudes. Real catalogues are clustered in space and time: aftershock sequences and swarms add many events whose magnitudes are not independent draws. Declustering removes the dependent events and keeps the rest. It is not a neutral operation. Every method embodies a model of what an aftershock is, and the remaining catalogue inherits the model's errors [@vanstiphout2012seismicity].

**(c) Declustered.** The study used the oldest and simplest method, Gardner and Knopoff's windows [@gardner1974sequence]: an event is removed if it is smaller than an earlier event and falls inside that event's window, which grows with magnitude in distance and in time. In the fitted form commonly used [@vanstiphout2012seismicity], an event of magnitude $M$ has a window of $L$ kilometres and $T$ days,

$$\log_{10} L = 0.1238\,M + 0.983, \qquad \log_{10} T = \begin{cases} 0.5409\,M - 0.547, & M < 6.5, \\ 0.032\,M + 2.7389, & M \ge 6.5 . \end{cases}$$

The windows were fitted to southern California's seismicity, not Switzerland's, and they treat swarms, which are common in the Alps and are not mainshock-aftershock sequences, as if they were. With those limits stated, the method removed 5,903 of the 15,444 events, leaving 9,541. The pilot's completeness method, maximum curvature plus 0.2, was then applied to what was left, so that variant (c) changes only the treatment of aftershocks.

## The registered predictions

Three predictions were registered with the variants.

- **S1.** With the completeness magnitude by $b$-value stability, Switzerland's $b$ is above the pilot's 0.798. This is what the known bias of maximum curvature predicts: if the pilot's $M_c$ was too low, a better one is higher and so is $b$.
- **S2.** Declustering moves Switzerland's $b$ by less than 0.1. Declustering is known to lower $b$ in many catalogues, but by amounts that are usually small next to the differences between regions.
- **S3.** Prediction 2, the Valais above the northern foreland with their 95% intervals apart, holds under each of the three variants. This asks whether the stress association found in the first test is a property of the regions or of the protocol.

## What the study found

The script that computes the variants (`books/T-Theory/geophysics/sed_sensitivity.py`) reads the catalogue already fetched for the first test and writes its numbers into Lean, where the verdicts are decided (`TTLib.Books.Geophysics.Protocol`). The intervals are again from 1000 bootstrap resamples with the seed fixed, so the study reproduces exactly.

| Region | Variant | $M_c$ | Events at or above $M_c$ | $b$ | 95% interval |
|---|---|---|---|---|---|
| Switzerland | first test (maximum curvature) | 1.0 | 7,480 | 0.798 | 0.781 to 0.814 |
| | (a) $b$-value stability | 1.6 | 2,660 | 0.943 | 0.909 to 0.979 |
| | (b) goodness of fit | 1.5 | 3,221 | 0.921 | 0.892 to 0.952 |
| | (c) declustered | 1.0 | 5,199 | 0.751 | 0.733 to 0.769 |
| Valais | first test | 1.0 | 2,372 | 0.886 | 0.856 to 0.922 |
| | (a) $b$-value stability | 1.4 | 1,082 | 0.938 | 0.885 to 0.995 |
| | (b) goodness of fit | 0.8 | 3,427 | 0.856 | 0.827 to 0.886 |
| | (c) declustered | 0.8 | 2,202 | 0.813 | 0.782 to 0.845 |
| Northern foreland | first test | 1.1 | 872 | 0.761 | 0.714 to 0.805 |
| | (a) $b$-value stability | 1.6 | 392 | 0.862 | 0.783 to 0.945 |
| | (b) goodness of fit | none | | | undefined |
| | (c) declustered | 1.1 | 637 | 0.710 | 0.664 to 0.765 |
| Glarus | first test | 1.0 | 463 | 0.763 | 0.708 to 0.825 |
| | (a) $b$-value stability | 1.4 | 259 | 0.913 | 0.807 to 1.045 |
| | (b) goodness of fit | none | | | undefined |
| | (c) declustered | 1.0 | 208 | 0.751 | 0.662 to 0.864 |

**S1 holds.** With the completeness magnitude by $b$-value stability, Switzerland's $M_c$ rises from 1.0 to 1.6 and $b$ from 0.798 to 0.943. Goodness of fit, which the prediction did not cover, agrees: $M_c$ 1.5, $b$ 0.921.

**S2 holds.** Declustering lowers Switzerland's $b$ from 0.798 to 0.751, by 0.047. It lowers every region's $b$, by between 0.01 and 0.08: the dependent events it removes are disproportionately small, as they are in sequences that produce many small aftershocks.

**S3 fails.** The Valais's $b$ is above the foreland's under every variant in which both are defined: 0.938 against 0.862 under stability, 0.813 against 0.710 declustered. But under stability the foreland's completeness magnitude rises to 1.6, only 392 events remain, and its interval widens to reach 0.945, overlapping the Valais's, which begins at 0.885. Declustered, the intervals stay apart. Under goodness of fit the comparison cannot be made, because no completeness magnitude meets the criterion in the foreland. Each of these is checked in Lean against the study's record; the prediction as registered, separation under all three, is refuted.

The undefined variant deserves a sentence of its own. In the foreland and in Glarus no single Gutenberg-Richter law fits the binned counts to within ten per cent above any completeness magnitude that leaves fifty events. These are small catalogues, a few hundred to under two thousand events, shaped by swarms and individual sequences, and their magnitude distributions are lumpy at the resolution of 0.1 units. That is not a failure of the law; it is a reminder that a $b$-value is a fit, and a fit should report how well it fits.

## What the study means for the first test

**For Prediction 1.** The verdict stands as registered: Switzerland's $b$, estimated as the protocol said, is 0.798, and 0.798 is below 0.8. But the study shows that the verdict was a verdict about the protocol as much as about Switzerland. With a completeness magnitude chosen by either method designed for the purpose, Switzerland's $b$ is 0.92 to 0.94, comfortably inside the conventional range (the model records this as `cMcDecides`). Maximum curvature put $M_c$ at 1.0; stability and fit put it at 1.5 and 1.6. Between those magnitudes the catalogue is not complete across the whole country for the whole period, which is the bias the method is known for. The reading a seismologist should take away is: estimated with care, Switzerland's $b$ is a little above 0.9; the quick estimate is 0.80; and a range prediction that sits close to a boundary must name the completeness method, because the method can decide it. Prediction 1 did name its method, and that is why it fails instead of being reinterpreted.

**For Prediction 2.** The direction of the stress association is robust: the extensional Valais has the higher $b$ under every protocol that can compare it with the foreland. Its strength at the 95% level is not. With the stricter completeness magnitude, the foreland keeps too few events to separate it from the Valais. The honest summary is that the Swiss catalogue points the way Schorlemmer, Wiemer and Wyss's global result predicts, consistently, and that whether it does so significantly depends on how many small foreland earthquakes one is prepared to count.

**For the programme.** The thesis said that the Gutenberg-Richter law is a constraint any model must reproduce. The study sharpens what that means. The constraint is not a number but a number with its protocol: $b$ is 0.80 by one defensible method, 0.92 to 0.94 by two others, 0.75 on a declustered catalogue. A model that claims to derive Switzerland's $b$ must say which of these it derives, and the regional contrast it must reproduce is a consistent direction, not yet a significant gap. A programme whose ambition is to derive laws from a field must be at least as careful about what it derives as the field's own statisticians are about what they measure.

There is a further point about method. The first test's verdicts and this study's sit side by side in the model, each a theorem about its own record. Prediction 1 is refuted in the first test's record; S1 holds in the study's; neither overwrites the other. Nothing was revised after the fact, and everything a reader needs in order to see how the verdicts depend on the choices is in one place, checked.

# Prediction 3 Made Testable: The Gap of the Branching Operator

The first test could not decide Prediction 3, the programme's own: that $b$ tracks the spectral gap of the fault population. It could not, because the programme had never said which operator's gap it meant, and a spectral gap without an operator is not a quantity. The book promised not to improvise one in the middle of a test. This chapter supplies one in advance, registers the test, and runs it.

## Which operator

The programme's anchor paper states the relation as $b \propto \Delta\lambda / k_B T_{\text{eff}}$: $b$ grows with the gap $\Delta\lambda$ of the governing operator and falls with an effective temperature. A gap is the distance of an operator's leading eigenvalue from the point at which the system becomes unstable. Seismology already has an operator of exactly this kind for a population of earthquakes. In the branching models of seismicity, the epidemic-type aftershock sequence (ETAS) model and the self-exciting point processes it descends from, every earthquake can trigger others, and the expected number of direct offspring per event is the branching ratio $n$ [@hawkes1971spectra; @ogata1988statistical]. The branching ratio is the spectral radius of the model's triggering operator: below one the cascade dies out, at one it is critical, above one it explodes. Its gap from criticality is therefore

$$\Delta\lambda = 1 - n .$$

A population far from criticality has a wide gap; one that triggers nearly as many events as it contains has almost none. The programme's relation, read with this operator, says: where a fault population is further from critical triggering, its $b$-value is higher. That is a definite and testable statement, and its direction is the programme's, not the author's of this chapter.

Estimating $n$ by fitting an ETAS model to each piece of a catalogue would bring in a dozen modelling choices. A simpler estimate needs no fitted model. Zaliapin and Ben-Zion's nearest-neighbour method [@zaliapin2008clustering; @zaliapin2013earthquake] measures, for each earthquake, how close it lies to the most plausible earlier event in a combined distance of time, space and magnitude,

$$\eta = t\, r^{d_f}\, 10^{-b M},$$

where $t$ is the time since the earlier event in years, $r$ the distance between epicentres in kilometres, $M$ the earlier event's magnitude, $d_f = 1.6$ a fractal dimension of epicentres and $b = 1$; both are the authors' standard values. In real catalogues $\log_{10}\eta$ has two modes: a background of independent events, and a cluster of events too close to an earlier one to be independent. The fraction of events in the clustered mode estimates the fraction of events triggered by others, which in a stationary branching process is $n$.

## The registered test

The test was registered before anything in it was computed (commit `a0bd45ad`), with one detail fixed afterwards but before it was run (commit `a3388850`): distances are floored at 0.1 kilometres, the catalogue's location precision, so that two events at the same epicentre do not give $\log_{10}\eta = -\infty$.

The events are the Swiss catalogue's at $M \ge 1.6$, the completeness magnitude that b-value stability gave for the whole country in the previous chapter: 2,660 events. The threshold between the two modes is where a two-component Gaussian mixture, fitted once to all of them, crosses. Each unit's $n$ is its fraction of clustered events, and its $b$ is the Aki-Utsu estimate at $M_c = 1.6$. The units are of two kinds. In space, the country is divided into cells of 0.5° of latitude by 0.75° of longitude, kept if they hold at least 80 events. In time, the units are the fifteen calendar years from 2010 to 2024. The test is Spearman's rank correlation between $b$ and $1 - n$, with a one-sided permutation p-value from 10,000 shuffles.

- **G1.** Across cells, $b$ rises with the gap: $\rho > 0$ with $p < 0.05$.
- **G2.** Across years, the same.

## What the test found

The two modes are clear. The mixture puts them at $\log_{10}\eta = -5.19$ (the clustered events) and $-1.95$ (the background), with equal weights, and the threshold between them at $-3.07$. 1,205 of the 2,660 events, 45 per cent, fall in the clustered mode. Twelve cells hold enough events.

| Cell (latitude, longitude) | Events | Clustered | $n$ | Gap $1 - n$ | $b$ |
|---|---|---|---|---|---|
| 45.7-46.2° N, 6.55-7.30° E | 316 | 167 | 0.53 | 0.47 | 1.09 |
| 45.7-46.2° N, 7.30-8.05° E | 174 | 78 | 0.45 | 0.55 | 1.00 |
| 46.2-46.7° N, 6.55-7.30° E | 160 | 93 | 0.58 | 0.42 | 1.00 |
| 46.2-46.7° N, 7.30-8.05° E | 329 | 204 | 0.62 | 0.38 | 0.92 |
| 46.2-46.7° N, 8.05-8.80° E | 101 | 31 | 0.31 | 0.69 | 1.07 |
| 46.2-46.7° N, 9.55-10.30° E | 125 | 27 | 0.22 | 0.78 | 1.15 |
| 46.2-46.7° N, 10.30-10.60° E | 108 | 45 | 0.42 | 0.58 | 1.14 |
| 46.7-47.2° N, 6.55-7.30° E | 125 | 49 | 0.39 | 0.61 | 0.97 |
| 46.7-47.2° N, 8.80-9.55° E | 234 | 161 | 0.69 | 0.31 | 0.99 |
| 46.7-47.2° N, 9.55-10.30° E | 111 | 45 | 0.41 | 0.59 | 0.82 |
| 47.2-47.7° N, 6.55-7.30° E | 88 | 55 | 0.63 | 0.38 | 0.76 |
| 47.2-47.7° N, 7.30-8.05° E | 95 | 25 | 0.26 | 0.74 | 0.80 |

The cells differ a great deal. Their clustered fractions run from 0.22 to 0.69, and their $b$-values from 0.76 to 1.15. The years differ less: $n$ from 0.16 in 2010 to 0.60 in 2019, $b$ from 0.81 to 1.10.

**G1 fails.** Across the cells, $\rho = 3/11 \approx 0.27$, with $p = 0.19$. **G2 fails.** Across the years, $\rho = 3/28 \approx 0.11$, with $p = 0.34$. The model does not take these numbers from the script that computed them: it checks that the ranks the script assigned order the cells' and years' values, pair by pair, and computes $\rho$ from the ranks itself (`TTLib.Books.Geophysics.GapJudge`); only the permutation p-values are the script's. Both registered predictions are refuted.

The correlations are positive in both tests, the direction the programme predicts, and the cells show it more than the years. In the table, the cell with the widest gap, in the Engadine, has the highest $b$-value; but the second widest has one of the lowest, and the most clustered cell, the one holding Glarus and the Linth valley, has a middling $b$. But twelve cells and fifteen years are few, and the pattern is weak enough that a reshuffling of the same numbers gives a correlation as large one time in five. The data do not show the relation, and they do not show its absence either: a test of this size could only have detected a strong one.

## What the result means

For Prediction 3 the result is a first verdict where there was none. With the most natural operator seismology offers, the triggering operator of a branching model, and a standard estimate of its gap, the programme's statement that $b$ tracks the gap is not supported by the Swiss catalogue at the registered level. The statement is not refuted in general. Another operator might do better, and the anchor paper's relation also contains an effective temperature that nobody has measured: if it varies from cell to cell as much as the gap does, a rank correlation between $b$ and the gap alone could be washed out even if the relation held. Those are the questions a next test should register. What has changed is that the claim now has a definite form, an operator, a dataset and a verdict, and the book records the verdict as it came out `empirical-result`.

The chapter also shows something about the method. The statement "$b$ tracks the spectral gap" sounded like physics and could not be tested; choosing the operator turned it into a statistical claim about a catalogue in a few hours. Most of the programme's geological claims are of that kind. They become science at the moment the operator and the data window are named, and the naming is the hard part.

# Barrier Crossing and the Magnitude Law: A Synthetic Test

The programme reads the nucleation of an earthquake as a state crossing a barrier, by noise or, in its WKB form, by an action-weighted rare transition. The previous chapters asked what that picture must reproduce. This chapter asks what it can produce, by simulation, before any claim about the Earth.

## One fault patch

Take a single fault patch, loaded slowly, that fails either when its stress reaches a threshold or earlier, by escape over the remaining barrier at an Arrhenius rate. This is the programme's barrier crossing in its plainest form. In a run of 2,000 events every event has the same size: one patch fails and resets. Barrier crossing decides when the patch fails, and with enough noise it spreads the failure times, but it produces no distribution of sizes, so there is no magnitude law at all. In hindsight this is obvious. It is still the first thing a geophysicist would ask of the programme's earlier claim that WKB effects produce departures from Gutenberg-Richter at small magnitudes: a single barrier has no magnitudes from which to depart.

## Many interacting patches

Sizes need interaction. The standard minimal model is the spring-block lattice of Olami, Feder and Christensen [@olami1992selforganized]: a grid of patches loaded uniformly, each failing at a threshold and passing a fraction $\alpha$ of its stress to each of its four neighbours, which may then fail in turn. An event's size is the number of patches that fail in it; its moment grows with that number, so the exponent $\beta$ of the size distribution gives $b = 3\beta/2$ as in the previous chapter. $\beta$ was estimated by maximum likelihood from events of size ten or more [@clauset2009power]. The simulation (`books/T-Theory/geophysics/ofc_kramers.py`, a 24 × 24 lattice with open boundaries, 40,000 recorded events per run after 10,000 to settle, its seed fixed) writes its results into Lean, where the verdicts are decided.

| Run | Coupling $\alpha$ | Noise | Largest event | $b = 3\beta/2$ |
|---|---|---|---|---|
| Threshold failure | 0.15 | none | 178 | 2.06 |
| Threshold failure | 0.20 | none | 238 | 1.67 |
| Threshold failure | 0.24 | none | 396 | 1.31 |
| Barrier crossing, low noise | 0.20 | 0.02 | 311 | 1.72 |
| Barrier crossing, high noise | 0.20 | 0.08 | 285 | 1.74 |

Three things follow, each checked in Lean against the runs' record. The coupling sets $b$: as more stress passes between patches, the exponent falls, from 2.06 to 1.67 to 1.31. Failing by noise-driven escape instead of at a hard threshold keeps the power law and moves its exponent by less than 0.1: barrier crossing neither creates the magnitude law nor destroys it. And no run of this small lattice reaches Switzerland's $b$, whether the first test's 0.80 or the careful estimate's 0.94; a lattice that did would need nearly conservative coupling and a larger size, the regime in which the model is known to show broad scaling.

## What the test says about the thesis

The result sharpens the programme's nucleation claim instead of retiring it. Barrier crossing is a model of when faults fail: of rates, waiting times and their sensitivity to noise and loading. The magnitude law comes from interaction: from how stress passes between parts of a fault system. A programme that wants its WKB action to matter for earthquakes should therefore state it as a correction to nucleation rates inside an interacting network, compared against rate-and-state and ETAS, and not as a source of the Gutenberg-Richter law. The labels are `simulated` for the runs and `interpretive` for this reading of them; the lattice is small, its boundaries open, its escape rate a chosen constant, and its event size a count of failures rather than a moment. Those are the limits of a first synthetic test, and stating them is what makes it one.

# Nucleation and Aftershocks: Kramers Against Rate-and-State

The synthetic chapter ended with an instruction: state barrier crossing as a correction to nucleation rates, and compare it with rate-and-state friction and with the branching models of seismicity. This chapter does both, first on paper, where the comparison can be proved, then on the Swiss catalogue, where it can fail. Everything in it was registered before it was computed (commit `af07e746`).

## Two laws for the same moment

Rate-and-state friction gives seismology its standard account of what a sudden stress change does to the rate of earthquakes. Dieterich [-@dieterich1994constitutive] showed that a population of faults, each nucleating according to laboratory friction, answers a stress step $\Delta\tau$ with a seismicity rate

$$R(t) = \frac{r}{1 - \left(1 - e^{-\Delta\tau/A\sigma}\right) e^{-t/t_a}},$$

where $r$ is the background rate, $A\sigma$ the direct effect of friction times the normal stress, and $t_a$ the duration of the aftershock sequence. The programme's account of nucleation is Kramers' [@kramers1940]: a state escapes over a barrier at a rate that grows exponentially as the barrier falls, so lowering it by $\Delta\tau$ multiplies the rate by $e^{\Delta\tau/D}$, with $D$ the noise.

Three things about the two laws are proved in Lean (`TTLib.Books.Geophysics.KJudge`), for all values of their parameters.

- **K0a.** At the moment of the step the two jumps agree: Dieterich's rate at $t = 0$ is exactly Kramers' with $D = A\sigma$, and the two agree only when the noise is $A\sigma$ `kernel-verified`. The programme's barrier noise, which it had left as a free effective temperature, is thereby identified with a quantity measured in the laboratory.
- **K0b.** Kramers' rate with the barrier held low is the same at every later time; Dieterich's falls `kernel-verified`. The decay of an aftershock sequence is therefore not a property of barrier crossing at all. It comes from the barrier's recovery, which rate-and-state describes with its state variable and the programme's picture does not contain.
- **K0c.** Dieterich's rate never exceeds $r(1 + t_a/t)$ `kernel-verified`. That is Omori's law with $p = 1$ [@omori1894on; @utsu1961statistical], here as a bound that follows from the friction law, not a fit.

Read together, the three say where barrier crossing fits. It is right about the instant of a stress change, and right in a way that names its noise. It is silent about what happens next, which is the larger part of what aftershocks are.

## The registered test

The Swiss catalogue of the earlier chapters supplies the sequences. Its events at $M \ge 1.6$, chapter G's completeness level, number 2,660. A mainshock is an event of $M_L \ge 3.5$ that does not itself follow a larger event within 10 kilometres and 30 days. Its aftershocks are the events at $M \ge 1.6$ within 10 kilometres of it and between 0.01 and 100 days after it.

- **K1.** Stacking all the sequences, the Omori-Utsu law $n(t) = K/(t + c)^p$ fitted by maximum likelihood [@ogata1983estimation] gives a $p$ whose 95 per cent interval, from 1,000 bootstrap resamples of the mainshocks, contains 1, rate-and-state's value.
- **K2.** A temporal ETAS model [@ogata1988statistical] fitted by maximum likelihood to the whole catalogue has a finite branching ratio, below 1 and within 0.15 of the clustered fraction chapter G found by a different method.

The analysis is `books/T-Theory/geophysics/k_aftershocks.py`; it writes its record into Lean, and the verdicts are decided there.

## What the test found

The catalogue holds 31 mainshocks, from $M_L$ 3.5 to 4.7, with 218 aftershocks between them: most sequences are small, and four of them, in 2013, 2017, 2019 and 2020, hold more than half of all the aftershocks. Stacked, the sequences fit the Omori-Utsu law with $c = 0.009$ days, about thirteen minutes, and $p = 0.85$.

**K1 fails, narrowly.** The 95 per cent interval for $p$ runs from 0.69 to 0.99. It stops just short of 1.

**K2 fails.** The ETAS fit puts about 31 per cent of the catalogue in its background and the rest in triggered cascades, with a productivity exponent $\alpha = 1.20$ and an Omori exponent $p = 0.87$. With $p$ below 1 the triggering kernel has no finite integral, so the branching ratio the registration defined is infinite, and the comparison with chapter G's 45 per cent cannot be made. Lean decides this from the fitted $p$ itself, not from the script's report of it.

What holds is the shared finding of both fits: the Swiss sequences decay more slowly than $1/t$ `empirical-result`. The stacked law's whole interval lies below 1, and the ETAS exponent, fitted to every event rather than to the 31 sequences, lies below 1 as well.

## What the result means

The test refutes neither rate-and-state friction nor barrier crossing; it refutes the simplest version of their prediction for this catalogue. K0c bounds the decay of one sequence produced by one stress step on a population of identical faults. A real sequence is many steps on many different faults, and a catalogue the size of Switzerland, read in time alone, also overlaps sequences that have nothing to do with one another. Both effects are known to flatten the apparent decay, and either could give $p$ below 1 without any failure of the friction law `interpretive`. Separating them needs a spatial ETAS model and sequence-by-sequence fits, and the largest Swiss sequences are big enough for that. That is the next test to register.

For the thesis the result is sharper than the earlier claim it replaces. The programme said barrier crossing explains nucleation and aftershocks. The proved part says it explains the jump and names its noise, $D = A\sigma$, and does not explain the decay. The measured part says the Swiss decay is slower than the simplest friction law allows, so neither picture alone describes the country's aftershocks. Both statements can be checked by anyone with the catalogue and the code, and one of them by anyone with Lean.

# Aftershocks in Space: Is the Decay a Propagator's?

Chapter K asked how aftershocks die away in time. The paper behind this book makes a prediction about space as well: that the spatial decay of an aftershock sequence follows the seismic propagator's own form, the Yukawa $e^{-kr}/r$ of a field with a mass. Seismology has its own description, a power law: the density of aftershocks falls with distance as $(r^2 + d^2)^{-q}$, flat inside a core of size $d$ and steep outside it [@felzer2006decay]. The two forms are not the same, and a large enough catalogue could tell them apart. This chapter registered the comparison before any distance was computed (ISS-176, commit `4ea6c83d`) and lets Lean decide it (`TTLib.Books.Geophysics.AJudge`).

## What the forms predict on a map

One step of geometry sets the test up. On a map, the number of aftershocks at distance $r$ from the mainshock is the areal density times the circumference of the ring, $2\pi r$. For the Yukawa form the ring's $r$ cancels the form's $1/r$, so the distances themselves are exponentially distributed, with a range $\lambda = 1/k$; Lean proves the cancellation (`cRing`) `kernel-verified`. For the power law the distances follow $r(r^2 + d^2)^{-q}$, which rises from zero, peaks near the core and falls as a power. An exponential and a power law differ most in their tails: whether aftershocks ten times farther out than the typical one are rare or merely uncommon.

## The registered test

The data are chapter K's: the Swiss catalogue from 2010 to 2024, its 31 mainshocks of magnitude 3.5 and above, and every event of magnitude 1.6 or more between 0.01 and 10 days after each, between half a kilometre and thirty kilometres away. Both forms were fitted by maximum likelihood to the stacked distances, each with a uniform background for events that merely happen to fall nearby. **A1**, the paper's prediction: the Yukawa form fits at least as well as the power law once the power law's extra parameter is charged for (the Akaike criterion).

## What the test found

There are 88 aftershocks in the window; half lie within 0.94 kilometres of their mainshock. The Yukawa fit has a range of 0.55 kilometres and attributes 7 per cent of the events to background; the power law a core of 0.84 kilometres and an exponent of 2.5. Their Akaike scores are 153.67 and 153.48.

**A1 fails, by 0.19.** By the letter of the registration the power law wins `empirical-result`. By any reasonable reading neither does: a difference below 2 is no evidence either way, and Lean records it so (`cUndecided`) `empirical-result`. The more telling number is the range. Swiss epicentres are located to within about a kilometre; a range of half a kilometre is the size of the catalogue's errors, not a property of the crust's response. At this magnitude the aftershocks of a Swiss sequence sit on top of their mainshock, inside the resolution, and the shape of their decay cannot be read from them.

## What the result means

One limit of the test is its own: it compares distances on the map, while aftershocks occur at depth, and a Yukawa form in three dimensions seen in epicentral distance is not exactly the exponential the test assumed near the origin. With 88 events and kilometre locations that refinement would not change the verdict, but a resolved test should use hypocentral distances. The prediction is not refuted; it is untested by data that cannot resolve it, and the registration has made that visible instead of letting a fit with a plausible range stand as support. Two routes would decide it. Relocated catalogues, with relative locations good to a hundred metres, resolve the near field of small sequences. Larger sequences, with rupture lengths of kilometres, carry their aftershocks out far enough for the tail to matter, and the comparison there is a staple of statistical seismology, where the power law has held [@felzer2006decay]. A field reading of aftershocks would have to say why a propagator's exponential range appears as a power law at scales where it can be measured: a distribution of ranges, perhaps, as a layered crust has a distribution of speeds. That is the reading this book has reached elsewhere: the same grammar, each level its own operator.

# Glarus and the Linth Valley: The Basin Answers

The paper behind this book used Glarus and the Klöntalersee as images: a valley that rings like an instrument, a nappe that holds a ten-million-year wave. The images are worth keeping only if the places can be written about as a seismologist would write about them. This chapter does that, and tests the one claim about them that a month of instrument time can decide: that a soft valley fill answers the ground's motion at a frequency of its own. The test was registered before any waveform was fetched (commit `c2fab7a5`).

## The places

Glarus sits on one of the clearest thrusts in the Alps. Along the Glarus thrust, older Permian rock was carried tens of kilometres north over younger Flysch, and the contact is exposed for anyone to touch; the region is a UNESCO World Heritage site for that reason. The thrust is a record of finite strain, not a wave: what the paper called a ten-million-year wave is best read as a deformation history `interpretive`. The region is also seismically active now. Its $b$-value in the Swiss catalogue, 0.76, is among the lowest in the country (chapter "The Swiss Catalogue"), and two of the largest sequences of the last fifteen years were near it: the $M_L$ 4.6 Urnerboden earthquake of 6 March 2017, about six kilometres from Linthal, and the $M_L$ 4.3 Elm earthquake of 25 October 2020, whose 58 aftershocks are the largest sequence in chapter K. In June 2024 an $M_L$ 4.4 event occurred about ten kilometres west of the Klöntalersee.

The Linth flows north from Linthal past Glarus into the Walensee basin, and its valley is a glacial trough: the ice cut it deeper than the river could, and the trough has since filled with lake and river sediments. Such fills are soft compared with the rock beneath, and a soft layer on hard rock traps shear waves between its surface and its base.

## Why a soft layer rings

The physics is the one-dimensional Green's function of the "Checked" chapter, between two boundaries. A shear wave travelling up through a layer of thickness $h$ and shear velocity $v$ is reflected at the free surface and again at the base, and the layer's transfer function is $1/\cos(2\pi f h / v)$. Lean proves (`TTLib.Books.Geophysics.WJudge`) that its first resonance is at

$$f_0 = \frac{v}{4h},$$

where the cosine vanishes, with no resonance below it; and that a thicker layer of the same material answers lower `kernel-verified`. This is the quarter-wavelength law of site response, and it is what makes basin amplification a hazard: shaking near $f_0$ is amplified. It can be measured without an earthquake. Ambient noise is dominated by surface waves, and the ratio of the horizontal to the vertical noise spectrum peaks near the fill's fundamental frequency [@nakamura1989method; @sesame2004guidelines].

## The registered test

Four stations of the Swiss network carry the same accelerometer. Three stand on the valley floor: Linthal (SLTM2), Glarus at the cantonal hospital (SGLK), and Walenstadt at the head of the Walensee (SWAS). One stands on rock, at the Linth-Limmern power plant at 1,860 metres (LLS). Three mornings of ambient noise, 5 to 7 March 2024 from 08:00 to 12:00 UTC, were cut into one-minute windows, transients removed by a fixed amplitude rule, and the horizontal-to-vertical ratio computed in each window after Konno-Ohmachi smoothing and averaged geometrically. A station's peak is its largest ratio between 0.5 and 10 Hz.

- **W1.** Each valley-floor station has a peak above 2.
- **W2.** The rock station has none.
- **W3.** The peak frequency falls downstream, from Linthal to Glarus to Walenstadt, as the fill thickens towards the lake.

The analysis is `books/T-Theory/geophysics/w_hv.py`; it writes its record into Lean, where the verdicts are decided.

## What the test found

| Station | Site | Windows kept | $f_0$ (Hz) | Peak $A_0$ |
|---|---|---|---|---|
| SLTM2, Linthal | valley floor | 650 of 715 | 9.6 | 1.53 |
| SGLK, Glarus | valley floor | 718 of 720 | 2.43 | 3.01 |
| SWAS, Walenstadt | valley floor | 697 of 720 | 0.56 | 4.90 |
| LLS, Linth-Limmern | rock | 699 of 720 | 7.7 | 1.14 |

**W1 fails.** Glarus and Walenstadt resonate clearly; Linthal does not. Its largest ratio, 1.53 at the top of the band, is not a peak at all, so the valley floor there either has little soft fill or a fill too stiff to stand out from the rock. **W2 holds.** The rock station's ratio stays near one across the band. **W3 holds as registered**, but only Glarus and Walenstadt carry it: Linthal's frequency is the position of a maximum, not of a resonance.

What holds clearly is the pair downstream `empirical-result`. Glarus answers at 2.4 Hz with a ratio of 3, Walenstadt at 0.56 Hz with a ratio of 5. By the quarter-wavelength law the fill at Walenstadt is more than four times thicker than at Glarus for the same material. With a shear velocity of 400 metres per second, an ordinary value for young lake and river sediments, the fills would be about 40 and 180 metres thick; the real velocities grow with depth, so these are orders of magnitude, not measurements `interpretive`.

## What the result means

The basin answers, and it answers as the propagator says it should: a resonance set by the fill's thickness and stiffness, read from the ground's noise without an earthquake. That is the programme's "boundary-conditioned propagation" in its most literal and least novel form, and the book should say so: nothing here is new seismology, which is why it is a good place to show the method working. The failure at Linthal is the useful part. A worked case is only worked if it can come out differently from the picture, and at the head of the valley it did.

The Klöntalersee has no station on its shore, so its case remains a prediction: a lake in a glacial trough, whose sediments should ring at a frequency set by their thickness. A temporary instrument on the lake's delta for a few days would measure it. That is the next registration for this chapter, and its answer, unlike the paper's image of a valley as an instrument, could come out wrong.

# The Earth's Operator: From One Dimension to the Crust

The book's formal core began with the simplest Green's function there is, a source on a line answering through the one-dimensional wave equation (chapter "Checked"). The Earth is not a line. This chapter asks which operator the Earth's answer actually comes from, and tests the programme's own candidate against it. The test was registered before it was computed (commit `c9f06b24`).

## From the line to the Earth

In a homogeneous, isotropic elastic solid the Green's function is a tensor, Stokes's solution of 1849: a point force radiates a compressional wave and a shear wave, each spreading as $1/r$ in the far field, with radiation patterns set by the force's direction [@aki2002quantitative]. Real rock adds two things. It absorbs: a wave of frequency $f$ travelling a distance $r$ at speed $v$ loses amplitude by $e^{-\pi f r / Q v}$, with $Q$ the rock's quality factor. And it is not homogeneous: the crust stiffens with depth, from soft sediments at the surface to granite and gneiss below. A free surface on top of such a structure traps energy in surface waves, and because waves of longer period reach deeper and faster rock, surface waves of different periods travel at different speeds. They disperse.

## The programme's candidate

The programme's master equation in time is the Klein-Gordon equation, $\left(\frac{1}{v^2}\partial_t^2 - \nabla^2 + m^2\right)\Phi = -J$ (TTLib's `master-klein-gordon`). A plane wave solves it exactly when $\omega = v\sqrt{k^2 + m^2}$ (`Fishing.KleinGordon.dispersion`). Two things follow, both proved in Lean (`TTLib.Books.Geophysics.EJudge`).

- **E0a.** Without mass every wavenumber travels at $v$: the equation does not disperse `kernel-verified`.
- **E0b.** With mass the group velocity is the derivative $d\omega/dk = v k / \sqrt{k^2 + m^2}$, and it rises with $k$: in the Klein-Gordon form, higher frequencies travel faster `kernel-verified`.

A crust that stiffens with depth does the opposite: lower frequencies travel faster. That is called normal dispersion, and it gives a sharp question for the Swiss data: in which order do the speeds come?

## The registered test

Chapter N retrieved the Green's function between the stations MUTEZ, in the Jura foothills, and PANIX, in the Grisons, 134 kilometres apart, from a month of noise in the band 0.1-0.2 Hz (periods of 5 to 10 seconds): an arrival at 49 seconds, 2.73 kilometres per second. The same records, processed in exactly the same way in the band 0.05-0.1 Hz (periods of 10 to 20 seconds), test the order.

- **E1.** At 10-20 seconds the stack has a causal arrival in the 2.0-4.0 km/s window with a signal-to-noise ratio above 5.
- **E2.** It travels faster than the 5-10 second arrival: normal dispersion, the reverse of the Klein-Gordon form's ordering.

The analysis is `books/T-Theory/geophysics/e_dispersion.py`; it reproduces chapter N's band first, then runs the longer one, and writes both into Lean.

## What the test found

| Band | Periods | Arrival | Signal to noise | Group velocity |
|---|---|---|---|---|
| 0.1-0.2 Hz | 5-10 s | 49 s | 55 | 2.73 km/s |
| 0.05-0.1 Hz | 10-20 s | 47 s | 105 | 2.85 km/s |

The first row reproduces chapter N exactly. **E1 holds**: at the longer periods the Green's function emerges even more clearly. **E2 holds**: the longer periods arrive two seconds earlier, at 2.85 against 2.73 kilometres per second `empirical-result`. The records are sampled once a second, so the difference is two samples. It is small, and its sign is the one a layered crust gives, and the opposite of the Klein-Gordon form's.

## What the result means

For the thesis this is a correction of its strongest phrase. The programme says the same operator acts at every scale. At the scale of the Swiss crust, at periods of seconds, the operator that the data follow is the layered elastic one: it disperses normally, because its rock stiffens with depth. The master equation's Klein-Gordon form disperses the other way, and a mass term cannot stand in for the Earth's layering `interpretive`. What does recur across scales is the grammar the book has used throughout: a source, a medium, a Green's function, a response read at a receiver. The operator inside the grammar is the level's own, and here it is the seismologist's.

The test is a first point on a curve. Seismologists measure dispersion across many periods at once and invert the curve for the crust's velocity with depth; attenuation enters the same operator as an imaginary part of the speed and can be measured from the same noise. Both are the next registrations for this chapter. They would turn the book's last claim about the Earth's operator from a sign into a profile.

# The Crust's Memory, Measured: Coda Waves and Rain

The programme's memory kernel, $K(\tau) = K_0 e^{-\tau/\tau_m}$, says that a field remembers a disturbance for a time $\tau_m$, fading exponentially. In the body that memory is hard to measure. In the crust there is a direct method. Ambient noise, correlated between the components of one station, gives a correlation function day after day: not the two-station Green's function chapter N recovered, but a signal whose late part, the coda, is made of waves scattered many times through the rock, and whose stability from day to day is all the method needs; and if the rock's seismic speed changes by a fraction $\delta v/v$, the whole coda is stretched by that fraction [@sens2006passive]. Seismologists use this to watch the crust soften after earthquakes and with the seasons, and one of the clearest signals is water: rain raises the pore pressure in the shallow crust, the speed drops, and it recovers as the water drains. A drop that follows rain and fades is exactly the programme's grammar, a response equal to the source convolved with a kernel, and the kernel's time is a memory that can be measured.

## The registered test

The test was registered before any waveform was fetched (ISS-176, commit `4bd53660`). The station is CH.WGT, a broadband sensor at 914 metres fifteen kilometres north-west of Glarus; the rain is MeteoSwiss's daily total at Glarus; the period is 2021 to 2023. For each day the three components were filtered to 0.1 to 0.4 Hz, the band of the station's continuous low-rate channels, reduced to their signs, and cross-correlated in hourly windows; each day's coda, between 10 and 60 seconds of lag, was compared with the three-year average by stretching, and the stretch that matched best is that day's $\delta v/v$. A day counted if its best match reached a correlation of 0.5 on all three component pairs. Three models were then fitted to the counted days, each with the seasons in it: no rain; rain convolved with $e^{-t/\tau}$, with $\tau$ chosen from one to two hundred days; and rain on the same day only.

Lean proves the kernel's two defining properties before the data are read: its response to a day's rain is zero before the rain and falls by the same factor $e^{-1/\tau}$ each day after it (`TTLib.Books.Geophysics.CKernel`) `kernel-verified`.

- **C1.** The measurement works: at least 70 per cent of days count.
- **C2.** Rain with memory explains $\delta v/v$ beyond the seasons, by at least 10 in the Akaike criterion, and rain lowers the speed.
- **C3.** The memory matters: the kernel beats same-day rain by at least 10, with $\tau$ of two days or more.
- **C4.** Fitted on 2021 and 2022, the kernel predicts 2023 better than no rain.

## What the test found

**C1 fails.** Only 172 of the 1,095 days pass the correlation threshold `empirical-result`. **C2 and C3 fail**: the kernel's best memory is four days and its coefficient has the expected sign, but it scores worse than no rain at all, and same-day rain scores better than both `empirical-result`. **C4 holds, emptily**: the kernel's prediction error for 2023 is smaller than no rain's by 0.06 per cent, which is no information `empirical-result`. The reason is in one number: on the days that count, $\delta v/v$ scatters by 0.44 per cent, about ten times the size of a hydrological signal (`cBand`) `empirical-result`. The measurement did not resolve the crust's speed from day to day.

## In the right band

The first test failed for a reason the registration named in advance, so the second was registered before its waveforms were fetched, in the band where hydrological signals are published (ISS-176, commit `ed653d7d`). The same station's high-rate channels were filtered to 1 to 5 Hz, which samples the upper kilometre or so of the crust, where rain's water goes; only the four hours after midnight were used, when traffic and machinery are quietest; each day's correlations were stacked with the two days either side, as is usual for $\delta v/v$; and the coda was taken between 4 and 20 seconds. The models and thresholds were C's, except that the Akaike criterion counted one effective day in five, because neighbouring five-day stacks share four of their days. One deviation was recorded before the run: the station's high-rate channels turned out to record 200 samples a second, not 100, and were decimated to the same 20.

**C1 now holds.** 1,020 of the 1,095 nights pass the correlation threshold, and on them $\delta v/v$ scatters by 0.13 per cent, under a third of the low band's scatter `empirical-result`. The instrument works. **C2, C3 and C4 still fail.** The best kernel has the expected sign, rain lowering the speed, and a long memory of 134 days, but it improves on no rain by only 2.9 in the Akaike criterion, against the 10 registered; it beats same-day rain by 3.9; and fitted on 2021 and 2022 it predicts 2023 slightly worse than the seasons alone `empirical-result`. The record and its judge (`TTLib.Books.Geophysics.Coda2`, `C2Judge`) prove each verdict from the numbers.

## What the result means

The excuse is gone, and that is the result. In the band where the method is known to work, at a station where it does work, rain adds nothing to the crust's speed that the seasons do not already carry. The 134-day memory the fit prefers is itself close to a season, which suggests that whatever slow loading the crust feels here, snowmelt, groundwater or temperature, is already in the seasonal terms, and that the daily rain at Glarus is the wrong source for it `interpretive`. Published hydrological signals come from sites with shallow, responsive water tables and from many station pairs stacked; one station on Alpine rock may simply not have one.

For the programme the outcome is clean. Its memory kernel has a proved shape in the crust (`CKernel`) and a measurement that resolves the crust's speed to about a tenth of a per cent; the particular source it was registered against, rain, does not drive that speed at this station beyond the seasons. The kernel's time in the crust remains unmeasured, and the next test is a different source, not a different band.

# Geological Memory, Inversion, and Tests

Geologists have always worked with memory. A bedding plane, an unconformity, a metamorphic fabric, a fault gouge, a pseudotachylyte vein, a coral terrace, a displaced channel, a turbidite, a varve, a speleothem, a thermochronological age, a palaeomagnetic direction, a cosmogenic exposure date: each is a present trace from which a past state is inferred. Seismologists do the same with waveforms. A seismogram is not the earthquake; it is the medium's recorded response to the earthquake. Geophysics is therefore already an art of reading memory through a propagator.

The [T]-Theory phrase "rock strata as geological memory" is acceptable if read in this broad sense `interpretive`. It becomes misleading if it suggests that strata store information the way a brain stores autobiographical memory. Rocks record by preservation, deformation, mineral reaction, damage, burial, erosion, and exposure. Their "forgetting" occurs by metamorphism, recrystallisation, diffusion, dissolution, overprinting, erosion, and tectonic reworking. The analogy to a memory kernel is useful only when one specifies the retention and erasure mechanisms.

Fault zones are especially memory-rich. Repeated slip localises in zones of weakness; gouge evolves; asperities break and heal; permeability changes; fluids migrate; mineral reactions alter friction; damage zones widen or narrow; roughness is worn down or preserved; previous ruptures leave stress heterogeneity and structural inheritance. Palaeoseismology reads past surface ruptures from colluvial wedges, offset layers, liquefaction features, tsunami deposits, and turbidites. These are not metaphors. They are physical records. The programme's Hopfield language becomes a compact way to say that the coupling matrix of the future system is changed by the past system `derived-under-assumptions`.

In a Hopfield network, patterns are stored in weights. A present input falls into an attractor basin shaped by those weights. For a fault, the analogue of weights might be spatial variations in frictional properties, normal stress, damage, roughness, lithology, pore pressure pathways, and elastic coupling. A previous rupture can lower resistance along part of a surface, increase stress on adjacent patches, seal or open fluid pathways, or create geometrical complexity that arrests later ruptures. In this sense, past events alter the landscape through which future events move. The analogy is legitimate as a modelling prompt. It is not yet a calibrated associative-memory theory of faults.

The clearest way to harden it is through state variables. Rate-and-state friction already gives one variable, but a real fault may need many. A "geological memory vector" could include contact age, gouge maturity, damage density, permeability, mineral alteration, healing state, cumulative slip, roughness spectrum, and residual stress. Laboratory experiments can observe some of these under controlled conditions; field studies can infer others from core, outcrop, geodesy, and seismic imaging. The programme's matrix $W$ would then be a parameterised coupling among these variables, not a mystical field of the Earth.

The same translation applies to stratigraphy. A sedimentary basin is a memory system because accommodation, sediment supply, subsidence, compaction, eustasy, climate, and tectonics are integrated into preserved layers. But the record is incomplete and biased. Hiatuses, erosion, non-deposition, diagenesis, and structural repetition complicate the archive. The anchor paper's comparison between unconformities and dissociation is evocative but should be labelled `interpretive`. A safer phrase is: an unconformity is a discontinuity in the preserved record; as an analogy it helps readers think about missing intervals, but it is not a psychological mechanism.

Geophysical inversion makes memory quantitative. A seismic image is an inference from present data to subsurface structure through a forward operator. Resolution matrices, point-spread functions, posterior covariances, and sensitivity kernels tell us what can be known. If the programme claims a fault stores a pattern, inversion asks whether that pattern is observable. If the pattern is below resolution or non-unique, the claim cannot carry empirical weight. This is an important correction to programme rhetoric: not every real memory is accessible; not every accessible pattern is uniquely interpretable.

## The archive is selective

Geological memory is not a faithful recording device. It is selective, lossy, and actively rewritten. Erosion removes records. Metamorphism overprints mineral assemblages. Fault reactivation reuses old weaknesses for new motions. Fluids dissolve and precipitate. Compaction changes porosity. Bioturbation disturbs sediment. Human land use destroys traces. Even when a record is preserved, dating uncertainty, correlation ambiguity, and structural complexity limit inference. A theory of geological memory must therefore include forgetting and distortion, not only storage.

This selectivity is geologically ordinary but theoretically important. A Hopfield network retrieves stored patterns because its weights encode them in a particular way. A geological medium preserves patterns only when physical processes permit. Some events leave strong traces; others leave none. A large earthquake under the sea may be recorded by turbidites, tsunami deposits, coral uplift, geodetic offsets, and changed stress. Another event of similar magnitude may leave an ambiguous or erased record. The "memory kernel" of the Earth is therefore medium-specific and observation-specific.

The programme's temporal-dynamics language can help if it treats memory as a kernel with decay, bias, and convolution. A stress perturbation may relax by afterslip, viscoelastic flow, fluid diffusion, or damage healing. A sedimentary signal may be filtered by accommodation and erosion. A seismic coda may retain scattering information over seconds to minutes. These are all memory effects, but their kernels differ. The word "memory" should always be followed by a mechanism and a timescale.

This selectivity also matters ethically and practically. Earthquake hazard often relies on incomplete records. A palaeoseismic trench may expose a few events over a few thousand years; a historical catalogue may be biased by settlement and literacy; instrumental catalogues are short relative to recurrence. The programme should not imply that a hidden field memory can overcome sparse data by conceptual elegance. It should instead help organise uncertainty: what does the medium remember, what have we measured, what have we missed, and how does that uncertainty enter hazard?

## From poetic memory to measurable state

The path from "geological memory" to science is a sequence of reductions. First, choose a system: a laboratory fault, a creeping segment, a subduction interface, a geothermal reservoir, a basin, or an exhumed fault zone. Second, define the state variables that carry memory. Third, define how those variables evolve under loading, slip, healing, fluids, temperature, and chemical change. Fourth, define observables: acoustic emissions, slip, stress drop, recurrence, waveform change, $b$-value, tremor, permeability, microstructure. Fifth, specify the kernel or coupling matrix that maps past state to future response. Sixth, test whether including the memory improves prediction or explanation over memoryless or simpler models.

This sequence is demanding, but it is not alien to Earth science. Hydrologists estimate aquifer memory from storage and transmissivity. Geodesists estimate postseismic relaxation from viscoelastic and afterslip kernels. Seismologists measure temporal changes in velocity using coda-wave interferometry. Rock physicists study healing and frictional ageing. Stratigraphers infer accommodation history. The programme's contribution is to put these examples in one conceptual frame: the present response of a geological medium depends on stored state `interpretive`.

One concrete example is coda-wave monitoring. Small changes in seismic velocity can be detected by comparing scattered waveforms over time. Stress changes, damage, fluids, and temperature may alter the medium. In this case the "memory" is not ancient stratigraphy but a short-term change in the scattering medium. Another example is repeating earthquakes, where nearly identical waveforms imply repeated rupture of the same asperity. Changes in recurrence interval and slip can reveal loading and aseismic creep. These are naturally memory-and-response phenomena.

Another example is postseismic deformation. After a large earthquake, GPS and InSAR may record months to years of motion due to afterslip, poroelastic rebound, and viscoelastic relaxation. Each mechanism has a temporal kernel. Disentangling them is difficult but standard. The programme's memory-kernel notation could be useful here if it encourages clear separation of kernels and observables. It would be unhelpful if it merely labels all relaxation as the Earth's soma recovering.

At longer timescales, thermochronology and structural geology record exhumation, burial, and deformation. These are not seismic memories, but they are geological state histories. A scale-indexed theory should not force them into one fault-nucleation model. It should allow different kernels at different timescales. The Earth has many memories, not one.

The first proposed test concerns WKB-like nucleation in controlled systems. Natural earthquakes are difficult because the state is poorly observed and recurrence is slow. Laboratory stick-slip experiments, biaxial fault apparatus, rotary shear, and acoustic-emission monitored rock failure offer better initial targets. There one can control normal stress, loading rate, pore pressure, roughness, temperature, and material; record acoustic emissions; image deformation; and observe repeated failures. A reaction coordinate $q$ could be learned from the experiment, and an action-like variable could be tested against failure probability. Success in the lab would not prove natural prediction, but failure in the lab would be informative.

The second test concerns induced seismicity. Fluid injection, reservoir impoundment, geothermal stimulation, mining, and hydrocarbon operations create catalogues where stressing changes are partly known. They also create ethical and practical urgency. A [T]-Theory model could test whether an action/barrier term improves forecasts over ETAS, Coulomb/rate-state, and operational traffic-light baselines. The prediction should be pre-registered: input data, training period, forecast window, magnitude threshold, spatial grid, evaluation score, and null models. Without that discipline, apparent improvement can be manufactured.

The third test concerns $b$-value variation. The programme suggests that $b$-value deviations might correlate with coupling parameters. A geophysical version would specify candidate parameters: differential stress proxies, heat flow, fault maturity, roughness, lithology, pore pressure, locking fraction, strain rate, depth, and catalogue completeness. It would then compare whether programme-derived variables explain residual $b$-value structure beyond known controls. The test must handle magnitude-of-completeness variation, short catalogue bias, spatial smoothing, and aftershock contamination. A single map with suggestive colours is not enough. The Swiss test in this book is a first, small instance of the discipline: three predictions registered before the data, one failed narrowly, one held, one honestly untested.

The fourth test concerns Omori and aftershock kernels. A propagator-based model should compete with ETAS and rate-and-state seismicity-rate formulations. Does it predict temporal decay exponent $p$, productivity, spatial anisotropy, stress-shadow effects, secondary triggering, and finite fault geometry? Can it distinguish afterslip-driven sequences from cascade-driven sequences? Does it predict when aftershock zones expand, contract, or migrate? If the programme only reproduces a generic inverse-time decay after fitting free parameters, it has not added much. If it predicts a kernel from independently measured structure, it has.

The fifth test concerns spectral-gap precursors. Dense seismic arrays and laboratory experiments can be used to construct evolving correlation, covariance, or interaction operators. One can ask whether leading eigenvalues, coherence lengths, susceptibility, or network measures change systematically before failure. Similar ideas already exist in critical-point and acoustic-emission studies; the programme's contribution would be to define a particular operator and failure criterion. The hard part is false positives: many systems become more coherent or noisier without failing. A useful precursor must beat matched controls.

The sixth test concerns electromagnetic anomalies, but this should be last rather than first. A rigorous protocol would require blind prospective monitoring, independent non-tectonic controls, solar-geomagnetic filtering, industrial noise characterisation, and pre-specified frequency-domain predictions. The programme's "imaginary pole" phrase should be turned into a measurable spectral peak or dispersion relation. Until then, pre-seismic EM claims remain `open-hypothesis` and should not be used as public-facing evidence.

The seventh test concerns geological memory decay. Drill core from active faults, exhumed fault zones, experimental gouge, and microstructural studies can constrain healing, pressure solution, grain growth, cementation, and damage annealing. If the programme predicts that recurrence memory decays with a diffusion-like or reaction-rate time constant, it should specify which mechanism dominates under which temperature, pressure, fluid, and mineralogical conditions. A mature version might connect laboratory healing laws to palaeoseismic recurrence variability. This would be a genuine contribution because it would join microphysics to long-term hazard.

The eighth test concerns basin and topographic Green's functions. Here the programme is on safe ground because wave amplification and resonance are already observable. Sedimentary basins amplify shaking; valleys trap waves; topography scatters; site response matters for hazard. The programme can use these as didactic cases of boundary-conditioned propagation without making new claims. If it wants novelty, it should propose a way to transfer intuition from these well-measured systems to less obvious memory systems, while keeping the evidence label modest.

The ninth test concerns cross-scale transfer itself. The programme says that a response grammar recurs across scales. A geophysicist can ask whether this grammar actually constrains models or merely redescribes them. A useful cross-scale theory should produce parameter correspondences, invariants, dimensionless groups, or failure modes that would not have been noticed otherwise. For example, it might identify when a social contagion kernel and an aftershock kernel are formally similar but differ in conservation, causality, and branching assumptions. That negative discrimination is as valuable as positive analogy.

## A pre-registration template for the geological programme

To make these tests real, the geological programme should adopt a pre-registration template. The first field is the target system: laboratory granite stick-slip, induced seismicity in a named reservoir, tremor in a named subduction zone, repeating earthquakes on a creeping fault, or regional catalogue $b$-values. The second is the baseline model: rate-and-state, ETAS, Coulomb stress, pressure diffusion, standard frictional stability, or a null statistical forecast. The third is the [T]-Theory addition: action term, memory matrix, spectral gap, propagator kernel, or scale-invariant parameter.

The fourth field is the observable. Examples include event rate, magnitude distribution, failure time distribution, acoustic-emission energy, slip velocity, geodetic displacement, waveform correlation, inferred stress change, or microstructural healing. The fifth is the prediction in a form that can fail: a sign, scaling exponent, curve shape, likelihood improvement, timing window, spatial anisotropy, or parameter correlation. The sixth is the exclusion criterion: what result would count as no support or active disconfirmation?

The seventh field is uncertainty. Earth data are incomplete. A pre-registration should state magnitude completeness, location uncertainty, focal mechanism uncertainty, geodetic noise, catalogue duration, laboratory sensor limits, model priors, and multiple-testing correction. The eighth is replication: what independent dataset, material, region, or laboratory would be tested next? The ninth is interpretation: if the prediction succeeds, which evidence label changes, and which does not? A successful lab action law might upgrade one nucleation model, not the entire Universal Somatic Field.

This template may seem bureaucratic, but it is the only way to protect a cross-scale theory from its own flexibility. A theory with many analogies can explain almost anything after the fact. A pre-registered test makes it choose. The result may be negative. That is acceptable. A failed geological prediction would be valuable because it would locate where the co-identification breaks: wrong state variable, wrong kernel, wrong scale, wrong analogy, or wrong theory.

## What would count as success?

Success has levels. The lowest useful success would be conceptual: the programme helps geophysicists formulate a clearer memory or response model, even if no new prediction follows. This is `interpretive` value. A stronger success would be model-comparative: adding a programme-derived memory or action term improves likelihood, forecast score, or explanatory parsimony over a baseline in a specified dataset. That would be `derived-under-assumptions` until replicated. A stronger success still would be prospective prediction in a laboratory or induced setting. That could become an `empirical-result`.

The strongest geological success would not be deterministic earthquake prediction. It would be a robust, independently replicated relation linking measurable fault-state variables to transition probabilities through an action or spectral-gap law, outperforming existing baselines in appropriate regimes. Even then, the result would remain a geophysical model, not evidence that all other [T]-Theory domains are correct. Cross-scale programmes earn trust locally before they earn trust globally.

Failure also has levels. If the WKB action cannot be operationalised, that weakens the nucleation proposal. If it works in the lab but fails in natural settings, it may mark a scale boundary. If $b$-value variation is fully explained by known stress and catalogue effects, the universality claim should be withdrawn or reformulated. If electromagnetic anomalies fail prospective tests, they should be removed from the evidence base. A serious programme should be willing to lose these parts.

The final test is philosophical but important: does the programme make better scientists? A field-theoretic vocabulary can help researchers see hidden assumptions about sources, media, boundaries, and observables. It can also seduce them into thinking that naming a Green's function solves a problem. This book argues for the first use and against the second. The geological soma is useful only if it increases the precision of the question: which medium, which operator, which memory, which observable, which null model, which failure condition?

If this discipline is followed, the programme's strongest geological claim becomes quite modest and potentially fruitful. Seismology is already a science of Green's functions and memory-bearing media. [T]-Theory offers a cross-scale notation that may help formulate rare-transition and geological-memory hypotheses. Those hypotheses must be tested first in systems where the state is observable, then against natural catalogues, and always against existing seismological models `open-hypothesis`. The Earth may be a field system with long memory, but the memory has to be read with the tools of Earth science.

# What the Papers Contribute

Seven of the programme's papers bear on this book, and all seven are printed in full at its end, so that the book stands on its own. Each was written for its own audience and in its own voice, so this chapter says what each contributes to geophysics before the reader meets it, and which of its claims the chapters above have tested.

*The Geographic Somatic Field* [@johnson2026geophysics] is not seismology in the narrow sense, and it is useful for that reason. Its examples (dialect spread and parakeet flocking in the Thames Valley, the acoustics of the Klöntalersee and the deep-time deformation of the Glarus thrust) separate the substrate from the response grammar: speakers, birds, acoustic waves and seismic waves are different things, but in each a medium, a boundary, an interaction length and a state variable decide which patterns travel and which decay `interpretive`. For a seismologist its lesson is that topography is not background: basins, interfaces and fault geometry shape the response, as corridors and barriers shape diffusion. Its phrase "a ten-million-year wave" is interpretive compression; a preserved overthrust constrains a history of stress and strain but is not a seismogram.

*The Zoomable Universal Somatic Field* [@johnsonzsf2026] supplies the scale language: at each scale, name the substrate, the state variable, the characteristic length, the boundary conditions and the propagator. Geological scales are one segment of that catalogue `derived-under-assumptions`. Its Lean results about scale structures are formal results about definitions; they do not show that the crust, a nervous system and the cosmic web are one physical field, and this book uses the scale map only as a notation. Its reading of the string's oscillator as the field's impulse response finds a modest echo in seismology, where a medium's modes are revealed by its response, but nothing in this book depends on it.

The book's earlier anchor paper, on seismic propagation and tectonic criticality, made the programme's most direct geological claims: seismic propagation as the master equation, locked faults as metastable configurations, earthquakes as phase transitions, and three proposed tests (WKB departures from Gutenberg-Richter at small magnitudes, pre-seismic electromagnetic anomalies, and aftershock correlation lengths). This edition takes those claims into its own chapters and tests what can be tested now. The seismic Green's function survives as standard seismology; the Gutenberg-Richter derivation remains open; the WKB claim is restated, after the synthetic test, as a claim about nucleation rates rather than magnitudes; the electromagnetic claim needs prospective controls before it can count as evidence.

*The Soma-Field* [@johnson2026b] is the programme's founding paper, written for clinical and computational psychology. It is the source of the programme's formal habits (energy landscapes, attractor basins, thresholds, memory kernels), and its Hopfield component is the part closest to fault mechanics: patterns stored in couplings, dynamics settling into attractors, barriers between them. Faults are not patients, and strata are not autobiographical memory; the mapping becomes useful only when fault variables (friction, state, pore pressure, damage, roughness, stress, lithology) are named `interpretive`. Its simulation of barrier crossing, QUANT-EXP-1, is a statevector model, not an earthquake experiment `simulated`.

*Mathematical Co-identification* [@johnsonco2026] states the method this book depends on: a structure may be imported from one science into another only when its type signature matches (dimensions, variables, boundary conditions, symmetries, operator and observables), and a theorem travels only with its assumptions. Its list of failure modes is the checklist this book applies: the seismic Green's function passes it, the Gutenberg-Richter universality claim has not, and the strata-as-memory analogy passes only as analogy.

*The Soma-Field Research Programme* [@johnson2026synthesis] puts method, model and computational test in one programme. Its rhetoric is sometimes stronger than this book can allow: it can read as though recognising a form ends the debate. A seismologist should be stricter. Recognising a Green's function is the beginning of the work (the elastic tensor, attenuation, source, boundary, frequency band and inversion uncertainty must still be specified); recognising a Hopfield-like energy does not calibrate a fault; recognising a power law does not derive Gutenberg-Richter. Its lasting use here is as a guardrail: a Lean theorem about a definition, a simulated annealing result, a clinical testimony and a seismic catalogue are different kinds of evidence, and this book keeps them apart by label.

*The Universal Somatic Field* [@johnson2026usf] gives the programme's broadest statement: the propagator as the common object beneath many scales, joined to an eleven-dimensional architecture that implements heterotic M-theory's structure, to consciousness thresholds and to cosmology. A geophysics book should not ask its readers to accept all of that before considering seismic propagation, and this one does not. It takes from the paper what is native to Earth science (fields are known by their responses, and seismic responses are Green's functions) and leaves the rest to the physics and philosophy books. Read it last: after the geological chapters its architecture reads as a demand, that every scale state its medium, operator, response, evidence and failure mode.

# Conclusion: The Earth as Field System

The geological version of [T]-Theory stands or falls on whether it can remain useful after its metaphors have been stripped away. The remaining core is clear. Seismic propagation is a Green's-function science. Faults are history-dependent frictional systems. Earthquake catalogues display scale-rich statistics. Aftershocks are clustered in time and space. Geological media preserve, erase, and overprint memory. These statements are ordinary geophysics. The programme's task is to organise them through a common response-and-memory grammar without claiming more than the evidence allows.

The strongest conclusion is therefore not that [T]-Theory has derived earthquake prediction. It has not. The strongest conclusion is that geophysics offers one of the programme's best tests because the propagator is already real in the field's mathematics `derived-under-assumptions`. A seismic Green's tensor is an impulse response. A site-response function is boundary-conditioned propagation. A tomographic sensitivity kernel is a response of data to structure. An ambient-noise correlation can approximate an interstation Green's function. These are not borrowed metaphors. They are points where the programme must match an existing technical discipline.

This book has also begun the testing it recommends. The identities the thesis rests on are checked in Lean: a source through the one-dimensional Green's function, and the Green's function between two stations from the noise they share `kernel-verified`. The second was then measured: a month of noise at two Swiss stations gave the Green's function between them, travelling at 2.73 km/s, and only its causal half, because the winter microseism comes from the north-west `empirical-result`. On the Swiss catalogue, three predictions registered before the data were seen were decided: the country's $b$-value, 0.80, fell narrowly short of the conventional range; the Valais and the northern foreland differ as the stress association predicts; the programme's own spectral-gap claim could not yet be tested. A registered sensitivity study found that the first verdict rests on the choice of completeness magnitude (with the methods designed for it, the country's $b$ is 0.92 to 0.94) and that the regional contrast is consistent in direction but not always significant. Given the triggering operator of a branching model, the programme's own claim that $b$ tracks the spectral gap was tested for the first time: the correlation runs the predicted way and is not significant across cells or years `empirical-result`. And in simulation, barrier crossing set when a fault patch failed but not how large its earthquakes were, while the coupling between patches set the magnitude law `simulated`. None of this proves the programme. It shows the thesis surviving its first contact with data, corrected where the data corrected it.

The second conclusion is that the programme's energy-landscape vocabulary is promising but unproven. Locked faults, asperity systems, and frictional patches can be described as metastable configurations. Past slip and inherited structure influence future behaviour. A Hopfield-like description may help formalise this memory, but only after the geological variables are specified. The coupling matrix of a fault is not a feeling; it is a shorthand for frictional, elastic, hydrological, mineralogical, and geometrical couplings. That translation is the next piece of work `open-hypothesis`.

The third conclusion is that the WKB nucleation proposal should be reframed as an effective rare-transition model. Its exponential action form is plausible enough to test in controlled settings and dangerous enough to overstate in public. It should not be advertised as quantum earthquake prediction. It should be compared against Kramers escape, large-deviation theory, rate-and-state nucleation, ETAS, and Coulomb/rate-state seismicity models. If it cannot improve or discriminate against those baselines, it should be discarded. If it can, it becomes a contribution to probabilistic hazard, not prophecy.

The fourth conclusion concerns Gutenberg-Richter and Omori. Both laws are central constraints, not solved examples. A future geological [T]-Theory must either derive the $b$-value and its variation from a specified universality class or stop saying it has done so. It must either derive aftershock temporal and spatial kernels from a stress/state propagator or treat Omori as an empirical law outside its derivation. The honest label for both in the present volume is `open-hypothesis`. The Swiss test makes the target precise: a derivation must reach the measured $b$, 0.80 to 0.94 for the country depending on the protocol, which it must therefore name, and its regional pattern, not a round number.

The fifth conclusion concerns memory. Here the programme is closest to geological intuition. Earth materials record stress, temperature, fluids, deformation, erosion, and time. Fault zones inherit weakness and complexity. Stratigraphy is a partial archive. Geophysical inversion is the art of reading present responses for hidden structure. Calling this "geological soma" is interpretive, but it points to something real: the Earth is not a memoryless medium. Its present operator has been written by its past `interpretive`.

The practical research path is staged. First, translate the programme's variables into rate-and-state, fracture, and elastic language. Second, test rare-transition action laws in laboratory stick-slip and acoustic-emission systems. Third, test induced-seismicity catalogues where forcing is partly known. Fourth, examine $b$-value, Omori, and aftershock-kernel predictions against strict null models. Fifth, attempt natural tectonic applications only when the smaller systems have constrained the parameters. Sixth, publish failures as carefully as successes. A programme that claims universality should welcome hard local tests.

For geophysicists and seismologists, the book's invitation is not to adopt a new faith. It is to use their field as an audit of a cross-scale theory. Seismology knows how waves propagate through complicated media. It knows how hard inversion is. It knows that power laws are seductive and that prediction is unforgiving. It knows that the Earth has memory but not intention. These are exactly the disciplines [T]-Theory needs. If the programme survives them, it will have earned a geological chapter. If it does not, geophysics will have done the programme a service by locating the fault.

This also means that the book's rhetoric should be read in the direction of geophysics, not away from it. The phrase "tectonic memory propagator" does not ask the reader to abandon elastodynamics for a new ontology. It asks whether the elastodynamic response, the frictional state, and the geological archive can be placed in a single bookkeeping system. The phrase "tectonic criticality" does not settle the SOC debate. It asks whether critical-like observables can be tied to a specified operator and state variable. The phrase "geological soma" does not personify the Earth. It asks whether a material body with history can be described through response, memory, and transition.

Earlier drafts of this book wished for a translation table instead of slogans. Here it is: seismology's construct, the programme's, and what this book can say of the pairing.

| Seismology | [T]-Theory | Status in this book |
|---|---|---|
| Elastodynamic Green's tensor $G_{ij}$ | the propagator | exact for its operator; the one-dimensional case checked in Lean |
| Moment tensor, source time function | the source term $J$ | exact (the representation theorem); the one-dimensional case checked |
| Ambient-noise cross-correlation | the field's response, read between two points | checked in a one-dimensional discrete model; measured between two Swiss stations, one-sided as the model says |
| Site response, basin amplification | boundary-conditioned propagation | standard seismology; the programme adds nothing new |
| Attenuation kernel, $Q$ | the damped memory kernel | an analogy until a kernel is specified |
| Rate-and-state state variable $\theta$ | a memory coordinate | open |
| Gutenberg-Richter $b$ | the moment exponent, $b = 3\beta/2$ | the relation checked; Switzerland's $b$ measured, 0.80 to 0.94 by protocol; not derived |
| Regional variation of $b$ | none yet | measured (the Valais above the foreland); the programme adds nothing yet |
| Omori $p$, ETAS kernels | the memory kernel, the propagator | open |
| Nucleation (rate-and-state, Kramers) | barrier crossing, the WKB action | a model of timing, not of size (simulated) |
| Branching ratio $n$ of the triggering operator (ETAS) | the spectral gap, $1 - n$ | defined and tested: $b$ against the gap, positive and not significant |

That table is more valuable than another declaration of universality.

The table also shows where [T]-Theory has nothing new to say. If a site-response problem is already solved by standard wave propagation, the programme should simply recognise it as a native case of response theory. If ETAS fits a catalogue as well as any proposed propagator model, the programme should not claim improvement. If rate-and-state friction explains an aftershock decay under a stress step, the programme should either reproduce that result or stay silent. A universal framework earns trust as much by declining claims as by making them `interpretive`.

There is a final reason to involve geophysics. Earth science is used to deep time and incomplete records. It knows that a theory may be constrained by traces rather than direct observation. It also knows that traces are ambiguous. That combination is precisely the philosophical situation of the wider [T]-Theory programme, which moves between formal structure, simulation, testimony, and interpretation. Geophysics can teach the programme how to reason from partial records without confusing reconstruction with proof.

That lesson is practical as well as philosophical. A seismic hazard model may be useful while incomplete, provided its uncertainties are explicit and its forecasts are scored. A palaeoseismic history may guide planning while remaining underdetermined, provided alternative correlations are acknowledged. A laboratory friction law may illuminate a fault while failing to capture every natural complication. Geological reasoning is comfortable with constrained humility. That is the tone this volume recommends for [T]-Theory: propose clearly, test locally, label evidence, and let the Earth decide which parts of the mapping survive.

If the programme is right, geophysics will not be absorbed into a theory of mind; it will be one of the places where the theory learns discipline. If it is wrong, geophysics will show where response grammar stops being explanatory. Both outcomes are scientifically respectable.

That is why this book has spoken more about operators, catalogues, friction, and tests than about grand unification. A universal claim that cannot survive local expertise is not universal. A local science that can discipline a universal claim is doing exactly what science is for.

The next move belongs in laboratories, catalogues, and field campaigns, where elegant mappings become numbers, errors, comparisons, decisions, and accountable geological knowledge under independent scrutiny worldwide.

The Earth is a field system in the modest, technical sense: perturbations propagate through media governed by operators, boundaries, and material histories. It is a memory system in the geological sense: structures preserve traces of former states while erasing others. Whether those two facts can be unified into a predictive theory of tectonic criticality remains open. This volume makes the proposal precise enough to be judged `open-hypothesis`.

## A minimal first study

The first serious geological study should be deliberately small. A laboratory stick-slip system with continuous acoustic-emission monitoring is preferable to a famous plate boundary. The apparatus should record loading, normal stress, slip, acoustic events, and any available imaging of damage or strain. A baseline rate-and-state or critical-point model should be fitted first. Then a [T]-Theory action variable should be defined from the evolving state: perhaps a low-dimensional coordinate learned from acoustic-emission covariance, slip deficit, and stress. The prediction would be whether an exponential action term improves the probability model for failure time or event-size distribution in held-out experiments.

The study should pre-register the reaction coordinate, the method for estimating $V(q)$ or its analogue, the effective noise/action parameter, the forecast window, the scoring rule, and the null models. It should include negative controls: shuffled event times, non-failing intervals, altered loading paths, and materials not expected to show the same memory. It should report failure as clearly as success. If the action term works only after post-hoc tuning, it has not worked. If it generalises across runs or materials under stated conditions, one geological claim moves from attractive analogy towards model evidence `open-hypothesis`.

The second study could move to induced seismicity, where forcing histories are partly known and catalogues are dense. The programme-derived model would compete against ETAS and pressure-diffusion or Coulomb/rate-state baselines. Its output should be probabilistic, not prophetic. A useful result might be improved short-term rate forecasts, better spatial anisotropy, or a parameter that tracks the transition from swarm-like activity to larger induced events. A failed result would still constrain the theory.

Only after such work should the programme be applied to natural tectonic prediction. The temptation to start with Parkfield, Nankai, Cascadia, or the San Andreas is understandable, but the state is too hidden and the stakes too high. The programme should earn scale by scale what it claims scale by scale. That would be a geophysical version of its own zoom doctrine.

## What survives if the bold claims fail?

It is possible that the Gutenberg-Richter derivation never materialises, that the WKB nucleation formula cannot be operationalised, and that electromagnetic precursor claims fail prospective tests. If so, much of the generated geological framing would need to be retired. But not everything would be lost. The response-kernel reading of seismology remains standard. The insistence on distinguishing equation-level identity from substrate analogy remains valuable. The memory-state vocabulary may still help organise frictional and geological histories. The evidence-label discipline would still improve cross-domain theorising.

This matters because the most durable part of [T]-Theory may be methodological. It asks researchers to state what is proved, what is simulated, what is measured, what is interpreted, and what is still open. Geophysics needs that discipline when it encounters large claims about prediction, precursors, criticality, or universality. A failed overclaim can still leave behind a better audit practice.

If some bold claims succeed, the same discipline will be needed even more. A successful laboratory action law would not authorise public earthquake prediction. A successful induced-seismicity forecast would not prove consciousness as phase transition. A successful $b$-value correlation would not prove a universal somatic field. Each success would update a bounded claim. The programme becomes credible not by leaping from one domain to all domains, but by carrying its labels with it.

The geological soma, then, is not a final doctrine. It is an invitation to make the Earth's long memory mathematically explicit and empirically accountable. The Earth already answers perturbations with waves, deformation, relaxation, and records. The task is to ask better questions of those answers.

## Future Work

The tests this book has registered, run and recorded leave a short list of the next ones, each chosen because it could
come out against the programme:

- **The crust's memory, another source.** Chapter C's protocol at 1 to 5 Hz, against a source the crust is known to
  feel: a station on a shallow aquifer with its groundwater level, or the seasons' snowmelt measured, not modelled.
- **Aftershocks in space, resolved.** Chapter A's comparison on a relocated catalogue, or on sequences large enough
  for their tails to count.
- **The crust's operator.** Surface-wave dispersion between many station pairs, inverted for the layered crust that
  chapter E found the Klein-Gordon form cannot stand in for.
- **A controlled push.** The Basel geothermal injection of 2006 as a known source: the seismicity's response to it,
  and its decay after shut-in, against rate-and-state.
- **Folding.** Biot's buckling law, fold wavelength from layer thickness and viscosity contrast, against measured
  Alpine folds: the physics behind the picture of strata as a folded record.
- **The laboratory.** Precursors of stick-slip in rock-friction experiments: critical slowing down before failure,
  where the state is observed and the barrier can be named.

## Outlook: Living, Not Thinking

A biologist can say that the Earth is a living organism and mean something definite; to say that it is a conscious one is a different claim. The question belongs to philosophy, and the programme's Philosophy book takes it up in full. But it rests on facts that are geophysical, and this book has met each of them, so it is fair to end by placing them.

The Earth responds. A force at one point is felt at another through the medium's Green's function, and the medium's own noise, read at two stations, gives that response back without any source of ours; the chapter on Swiss noise measured it `empirical-result`. The Earth remembers. Its rocks and faults keep the integrated record of stresses, temperatures and fluids, partially and selectively, as the memory chapter argued `interpretive`. And the Earth regulates. Over millions of years the carbonate-silicate cycle holds the planet's surface temperature within bounds: warmer climates weather silicate rocks faster, the weathering draws carbon dioxide out of the air into carbonates, and plate tectonics returns it through volcanoes; the loop pushes back against change [@walker1981negative] `sourced`. The Gaia hypothesis gathers such loops into the claim that the planet, its life included, regulates its own conditions [@lovelock1974gaia; @doolittle2019gaia]. Response, memory and regulation by feedback are what a biologist means by living, and the solid Earth supplies a share of each.

Conscious asks for more. The programme's model sets out the tests a theory of consciousness might use, from a self-model (a sign standing for the system's own state, read by the system to steer itself) to the integration and global-workspace tests, and computes, level by level, which levels each test admits. The planet is an aggregate under every test that tests anything: living by feedback, with no model of itself that it reads in order to steer (`TTLib.Chapters.Subjects`, `planet_aggregate`) `kernel-verified`. The carbonate-silicate thermostat corrects the climate without representing it. That is the biologist's difference, made precise: the Earth is living, not thinking.

There is one place where geophysics touches the exception. Frank, Grinspoon and Walker suggest that if the planet is growing a self-model, it is growing it through its technosphere: the record of the planet kept by its inhabitants, and used by them to steer [@frank2022planetary]. Seismic networks are part of that record; the stations this book used are among its sensors. A record becomes a self-model only when it is read to steer, and in Switzerland there is a small example of exactly that. In December 2006 a geothermal project in Basel, about ten kilometres from the station MUTEZ, injected water under high pressure into hot rock five kilometres down. The local network recorded the earthquakes the injection set off; a traffic-light rule turned the recorded magnitudes into decisions, and injection was stopped; after an earthquake of local magnitude 3.4 that was felt across the city, the project was suspended and later abandoned [@haring2008characterisation]. Such traffic-light systems, which turn the planet's recorded response into a decision about what to do to it, are now a standard way of controlling induced seismicity [@bommer2006control]. In Basel the Earth's response, recorded, changed what was done to the Earth: a small loop, local and human-made, of the kind that Frank and his colleagues mean `interpretive`.

Nothing in that example makes the planet conscious, and the book claims nothing of the sort. It shows where the question would have to be decided, if it is ever decided: not in the rocks, which respond, remember and regulate without reading themselves, but in the records that the planet's inhabitants keep of it and steer by. Geophysics builds those records. That is a reason for the programme to keep its geological claims modest and its measurements careful, since the instruments that test it are also the place where its largest question would be asked.

# Evidence Ledger

| Claim | Label | Source |
|---|---|---|
| Seismic observations can be represented using elastic Green's functions that map source perturbations to receiver response. | `sourced` [@aki2002quantitative] | Standard seismology; this volume's Green Propagator chapter |
| The scalar Helmholtz equation is a pedagogical special case, not a complete model of heterogeneous elastic crust. | `interpretive` | This volume's hardening of the programme claim |
| The [T]-Theory seismic propagator mapping is strongest at equation level and does not imply biological identity. | `interpretive` | Geographic Somatic Field; Zoomable Universal Somatic Field; this volume |
| Moment-tensor waveform modelling is a native example of source convolved with Green's functions. | `sourced` [@aki2002quantitative] | Standard source representation theory |
| Attenuation, anisotropy, scattering, and boundary conditions must be included before geological claims are operational. | `interpretive` | Standard seismological modelling practice |
| Gutenberg-Richter statistics constrain any tectonic criticality model. | `empirical-result` | Earthquake catalogues and statistical seismology |
| The programme has not yet supplied a full derivation of $b\approx1$ from a specified geological universality class. | `open-hypothesis` | This volume's audit of programme evidence boundaries |
| Omori-Utsu aftershock decay must be derived or modelled explicitly rather than named as a solved result. | `open-hypothesis` | This volume's audit of programme overclaim |
| Rate-and-state friction is the required translation layer for fault memory and nucleation claims. | `interpretive` | This volume's geophysical hardening |
| Geological WKB nucleation should be read as an effective rare-transition proposal, not literal quantum tunnelling. | `open-hypothesis` | Seismic Propagation and Tectonic Criticality; this volume |
| $\hbar_{\text{geo}}$ is an effective action/noise scale requiring operational estimation. | `open-hypothesis` | Seismic Propagation and Tectonic Criticality; conclusion |
| Fault-zone memory can be modelled through evolving friction, damage, roughness, permeability, mineralogy, and stress variables. | `sourced` [@dieterich1979modeling; @ruina1983slip; @scholz2019mechanics] | Standard fault mechanics; this volume |
| "Strata as memory" is a useful geological analogy when preservation and erasure mechanisms are specified. | `interpretive` | Seismic Propagation and Tectonic Criticality; this volume |
| Pre-seismic electromagnetic anomaly claims require prospective blinded controls and are not present evidence for the programme. | `open-hypothesis` | This volume's testing chapter |
| Aftershock spatial kernels should be anisotropic and fault-aware; the scalar Yukawa form is only a first approximation. | `open-hypothesis` | Seismic Propagation and Tectonic Criticality; this volume |
| QUANT-EXP-1 is an exact statevector simulation and supplies no direct seismic evidence. | `simulated` | Soma-Field paper; this volume's evidence-boundary discussion |
| Lean results cited by the wider programme prove formal statements under definitions and axioms, not earthquake physics. | `kernel-verified` | Formal proof-surface boundary discussed in this volume |
| `paper/FieldAxioms.lean` is an axiom registry; claims depending on it are not world-facts. | `derived-under-assumptions` | Formal proof-surface boundary discussed in this volume |
| The geological programme should first be tested in laboratory, induced, and well-instrumented systems before major tectonic claims. | `open-hypothesis` | This volume's proposed research path |
| The book's central geological thesis is a disciplined response-and-memory framework, not deterministic earthquake prediction. | `interpretive` | This volume |
| The thesis's formal core: a source through the one-dimensional Green's function, Green's functions retrieved from noise, $b = 3\beta/2$. | `kernel-verified` | `TTLib.Books.Geophysics.Data` (thesis), chapter "Checked" |
| Each region's $b$ is the maximum-likelihood estimate from its events at or above the completeness magnitude. | `empirical-result` | Swiss catalogue [@sed1983networks]; chapter "The Swiss Catalogue" |
| Prediction 1 fails narrowly: Switzerland's $b$ is 0.798, below 0.8, its 95% interval reaching 0.814. | `empirical-result` | Swiss catalogue; pre-registered, commit `ef2fa814` |
| Prediction 2 holds: $b$ in the Valais exceeds $b$ in the northern foreland, the intervals apart. | `empirical-result` | Swiss catalogue; the association as in Schorlemmer et al. [-@schorlemmer2005variations] |
| Prediction 3, $b$ tracks the spectral gap, is untestable until the gap is defined. | `open-hypothesis` | Chapter "The Swiss Catalogue" |
| N1 holds: a month of noise at MUTEZ and PANIX gives the Green's function between them, at 49 s, 55 times above the noise. | `empirical-result` | Registered, commit `37cf3bf6`; [@bensen2007processing]; chapter "Green's Functions from Swiss Noise" |
| N2 holds: only the causal half emerges; the noise is one-sided, as the model's one-sided case says. | `empirical-result` | [@stehly2006study]; chapter "Green's Functions from Swiss Noise" |
| N3 holds: the arrival grows with the stack; the side without an arrival does not. | `empirical-result` | Chapter "Green's Functions from Swiss Noise" |
| The arrival travels at 2.7 to 2.8 km/s, a Rayleigh wave in the microseism band. | `empirical-result` | Chapter "Green's Functions from Swiss Noise" |
| G1 and G2 fail: $b$ and the branching operator's gap $1 - n$ correlate positively but not significantly, across twelve Swiss cells ($\rho = 3/11$, $p = 0.19$) and fifteen years ($\rho = 3/28$, $p = 0.34$). | `empirical-result` | Registered, commit `a0bd45ad`; [@zaliapin2013earthquake]; chapter "Prediction 3 Made Testable" |
| K0a: at a stress step, Dieterich's rate-and-state rate and Kramers' escape rate jump by the same factor, and agree exactly when Kramers' noise is $A\sigma$. | `kernel-verified` | `TTLib.Books.Geophysics.KJudge`; [@dieterich1994constitutive; @kramers1940]; chapter "Nucleation and Aftershocks" |
| K0b: with the barrier held low Kramers' rate is constant; Dieterich's falls: the decay is the barrier's recovery. | `kernel-verified` | `TTLib.Books.Geophysics.KJudge`; chapter "Nucleation and Aftershocks" |
| K0c: Dieterich's rate obeys $R(t) \le r(1 + t_a/t)$, Omori's law with $p = 1$ as a bound. | `kernel-verified` | `TTLib.Books.Geophysics.KJudge`; chapter "Nucleation and Aftershocks" |
| K1 and K2 fail: the stacked Omori-Utsu $p$ is 0.85 (0.69 to 0.99), and the ETAS $p$ is 0.87, so its branching ratio is infinite; the Swiss sequences decay more slowly than $1/t$. | `empirical-result` | Registered, commit `af07e746`; [@ogata1983estimation; @ogata1988statistical]; chapter "Nucleation and Aftershocks" |
| W0: a soft layer of thickness $h$ and shear velocity $v$ over rock first resonates at $f_0 = v/(4h)$, and a thicker layer lower. | `kernel-verified` | `TTLib.Books.Geophysics.WJudge`; chapter "Glarus and the Linth Valley" |
| W1 fails: Linthal shows no H/V peak above 2. W2 holds: the rock station at Linth-Limmern has none. W3 holds as registered: the peak frequency falls downstream (Linthal's maximum is not a peak). | `empirical-result` | Registered, commit `c2fab7a5`; [@nakamura1989method; @sesame2004guidelines]; chapter "Glarus and the Linth Valley" |
| Glarus and Walenstadt resonate clearly (H/V 3.0 at 2.43 Hz, 4.9 at 0.56 Hz): by the quarter-wavelength law the fill at Walenstadt is more than four times thicker. | `empirical-result` | Chapter "Glarus and the Linth Valley" |
| E0: the master equation in time (Klein-Gordon) does not disperse without mass; with mass its group velocity $v k/\sqrt{k^2 + m^2}$ rises with $k$, higher frequencies faster. | `kernel-verified` | `TTLib.Books.Geophysics.EJudge`; chapter "The Earth's Operator" |
| E1 and E2 hold: between MUTEZ and PANIX the 10-20 s arrival emerges (SNR 105) and travels faster (2.85 km/s) than the 5-10 s one (2.73 km/s): normal dispersion, the layered crust's, the reverse of the Klein-Gordon form's. | `empirical-result` | Registered, commit `c9f06b24`; chapter "The Earth's Operator" |
| C0: the memory kernel's response to a day's rain is zero before the rain and falls by $e^{-1/\tau}$ each day after it. | `kernel-verified` | `TTLib.Books.Geophysics.CKernel`; chapter "The Crust's Memory, Measured" |
| C1, C2 and C3 fail: 172 of 1,095 days pass; rain with memory does not beat no rain or same-day rain. C4 holds emptily (0.06%). | `empirical-result` | Registered, commit `4bd53660`; [@sens2006passive]; chapter "The Crust's Memory, Measured" |
| At 0.1-0.4 Hz one station's daily $\delta v/v$ scatters by 0.44%, about ten times a hydrological signal: the band, not the crust. | `empirical-result` | Chapter "The Crust's Memory, Measured" |
| At 1-5 Hz the measurement works (C1 holds: 1,020 of 1,095 nights kept, $\delta v/v$ scattering 0.13%). | `empirical-result` | Registered, commit `ed653d7d`; chapter "The Crust's Memory, Measured" |
| C2, C3 and C4 fail at 1-5 Hz as well: rain adds 2.9 in AIC beyond the seasons and predicts 2023 no better than none. The band was not the reason. | `empirical-result` | Chapter "The Crust's Memory, Measured"; `Geophysics.C2Judge` |
| A0: a Yukawa areal density puts $2\pi e^{-r/\lambda}$ in the ring at distance $r$: its epicentral distances are exponential. | `kernel-verified` | `TTLib.Books.Geophysics.AJudge`; chapter "Aftershocks in Space" |
| A1 fails by 0.19 in AIC against a power law, no evidence either way, on 88 aftershocks; the Yukawa range, 0.55 km, is the catalogue's resolution. | `empirical-result` | Registered, commit `4ea6c83d`; [@felzer2006decay]; chapter "Aftershocks in Space" |
| S1 holds: with the completeness magnitude by $b$-value stability, Switzerland's $b$ (0.943) is above the first test's. | `empirical-result` | Registered, commit `dff47425`; chapter "How Much the Verdicts Depend on the Protocol" |
| S2 holds: declustering moves Switzerland's $b$ by less than 0.1. | `empirical-result` | [@gardner1974sequence]; chapter "How Much the Verdicts Depend on the Protocol" |
| S3 fails: under $b$-value stability the Valais stays above the foreland but the intervals overlap. | `empirical-result` | Chapter "How Much the Verdicts Depend on the Protocol" |
| Declustered, the Valais and the foreland stay apart. | `empirical-result` | Chapter "How Much the Verdicts Depend on the Protocol" |
| Goodness of fit at a 10% residual is undefined in the foreland and Glarus. | `empirical-result` | [@wiemer2000minimum]; chapter "How Much the Verdicts Depend on the Protocol" |
| With either registered completeness method Switzerland's $b$ is inside [0.8, 1.2]: the first test's failure rests on its completeness magnitude. | `empirical-result` | Chapter "How Much the Verdicts Depend on the Protocol" |
| One fault patch failing by barrier crossing gives events of one size, no magnitude law. | `simulated` | Chapter "Barrier Crossing and the Magnitude Law" |
| In the spring-block lattice the coupling sets $b$: the exponent falls as the coupling rises. | `simulated` | [@olami1992selforganized]; chapter "Barrier Crossing and the Magnitude Law" |
| Failing by noise-driven escape keeps the lattice's power law and moves its exponent by less than 0.1. | `simulated` | Chapter "Barrier Crossing and the Magnitude Law" |
| No run of the small lattice reaches Switzerland's $b$. | `simulated` | Chapter "Barrier Crossing and the Magnitude Law" |

## The ledger against the model {.unnumbered}

Each row of the Evidence Ledger: its labels against the state the Lean model computes for it (`TTLib.Books.Geophysics`; the verdicts as in the verification report, `docs/VERIFICATION.md`). Generated when the book is built: nothing in this table is typed.

::: {.model-ledger ledger="TTLib.Books.Geophysics.ledger"}
:::

::: {.book-papers}
\appendix

# The Papers {.unnumbered}

The seven papers the chapter "What the Papers Contribute" introduces, as published, each in its own voice. Their claims are read through this book's evidence labels and its ledger.

{{AddPaper ../../paper/soma/geographic-somatic-field/geographic-somatic-field.md}}

{{AddPaper ../../paper/soma/zoomable-somatic-field/zoomable-somatic-field.md}}

{{AddPaper soma-geophysics/soma-geophysics.md}}

{{AddPaper ../../paper/soma/soma-field-paper/soma-field-paper.md}}

{{AddPaper ../../paper/soma/mathematical-co-identification/mathematical-co-identification.md}}

{{AddPaper ../../paper/soma/soma-field-synthesis/soma-field-synthesis.md}}

{{AddPaper ../../paper/soma/universal-somatic-field/universal-somatic-field.md}}

:::

# [T]-Theory Cheatsheet

The booklet gives the compact visual vocabulary for this volume's place in the wider programme. Read it as a map of terms, not as an additional source of evidence: the evidential status of each geological claim is given in the ledger above.

{{AddBooklet ../bld/booklet-geophysics.pdf recto}}
