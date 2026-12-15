---
title: "[T]-Theory: Physics"
subtitle: "Field Equations of Mind"
author: "Alistair Johnson"
orcid: "0009-0007-2194-0850"
institute: "Independent Researcher, Zurich, Switzerland"
date: "2026"
lang: en-GB
bibliography: ../../paper/bibliography.bib
csl: ../../paper/apa-7th.csl
abstract: |
  This volume reads the Universal Somatic Field from the standpoint of mathematical physics. Its central object is a propagator: a Green function for a tensor-valued field whose lower-scale restrictions are proposed to resemble known response kernels, Hopfield energy dynamics, and cosmological vacuum sectors. The book is deliberately cautious about status. Lean files check type decompositions, algebraic identities, imported free-field Osterwalder--Schrader theorem applications, and arithmetic fractions under their definitions. They do not establish a physical M-theory compactification, a measured somatic tensor, or a clinical mechanism. The cosmological claims are model-derived comparisons: with $H_0=67.36\,\mathrm{km\,s^{-1}\,Mpc^{-1}}$, the current P21 estimate is $\Lambda_{\mathrm{USF}}\approx 1.01\times10^{-52}\,\mathrm{m}^{-2}$ against $\Lambda_{\mathrm{obs}}\approx 1.09\times10^{-52}\,\mathrm{m}^{-2}$, ratio $0.93$, and $\Lambda$ is constant rather than an evolving $\Omega_\Lambda(z)$. QUANT-EXP-1 is an exact statevector simulation, not hardware evidence. The aim is to make the claims precise enough for physicists to test, reject, or improve.
---

# The Green Propagator

**G-ID:** *{{Book physics | form=gid}}* (`derived-under-assumptions`). In this book the Green function is not a decorative metaphor for connectedness. It is the response kernel of a linearised field operator: given an operator $L_\sigma$ at scale $\sigma$, the propagator $G_\sigma(x,x')$ satisfies $L_\sigma G_\sigma(x,x')=\delta(x-x')$ subject to boundary conditions and sign conventions. The familiar Helmholtz form may be written $(\nabla^2+k^2)G=\pm\delta$, while Lorentzian Klein--Gordon conventions differ again by signature and factors of $i$. The programme's most compact physics claim is that many of its proposed correspondences should be read through this object. A perturbation $J$ produces a field response $\phi=G*J$; changing scale changes $L_\sigma$, $k(\sigma)$, source class, and boundary conditions, not the grammar of response itself `interpretive`.

The zoom note for this volume is broad: it works from Planck-scale bookkeeping through neural and organism-scale Hopfield reductions to cosmological boundary conditions. The central caution is equally broad. The Helmholtz, retarded, Feynman, Euclidean, and resolvent Green functions are not interchangeable. The retarded kernel encodes causal response, the Euclidean kernel supports reflection-positivity and constructive-field-theory arguments, and a Feynman propagator carries time-ordering. Where the papers move between them, the move is a Wick rotation or a model choice, not automatic physics. The reader should track the operator, signature, boundary condition, and evidence label at every step `derived-under-assumptions`.

For notation, $G$ in this book usually denotes a response kernel, not necessarily a particle propagator. $E(x,t)=E_{\mathrm{body}}\otimes E_{\mathrm{neural}}$ denotes the programme's body--neural field ansatz; $\mathbf{e}(t)$ denotes a finite affective state vector; $W$ denotes a coupling matrix; and $\Phi$ denotes the proposed Universal Somatic Field tensor. The same letter can occur at different levels of approximation, so the intended level is part of the claim. A statement about $\mathbf{e}(t)$ in a Hopfield landscape is not automatically a statement about $\Phi$ in an 11D compactification. A statement about $\Phi$ in a type product is not automatically a statement about a physical tensor field. This book repeatedly pauses over such distinctions because most errors in the source wrappers came from sliding across them too quickly `interpretive`.

One further convention governs the evidence labels. `kernel-verified` means that a named Lean theorem compiles as a statement about the formal objects in the file. It does not mean that the file's definitions are empirically adequate. `derived-under-assumptions` means the result follows from an explicit modelling choice, axiom, or approximation. `simulated` means a numerical model produced the result. `empirical-result` would require a documented measurement; this volume uses it sparingly because the central physics claims here are not yet independently measured. `interpretive` marks a conceptual reading. `open-hypothesis` marks a proposed physical, biological, or cosmological claim with a path to discrimination. These labels are not decorative. They are part of the book's notation.

Finally, the volume treats "mind" as a scale-specific physical problem, not as a licence to bypass physics. The word refers here to organised, embodied response: state variables, integration, thresholding, memory, reportability, and coupling to a body. Whether that organisation is identical with experience is not established by the equations. The physics task is prior and narrower: define the response system well enough that it can be perturbed, measured, and rejected. Only after that can broader metaphysical claims be assessed with any seriousness `open-hypothesis`.

This framing also explains why the book includes cosmology beside organism-scale dynamics. The claim is not that the cosmos has human-like feelings. The claim is that the same response architecture is being stress-tested at its most extreme boundary condition: no nervous system, no local organism, only vacuum sectors and cosmological scales. If the formalism cannot be made coherent there, the failure should be recorded. If it can, the result is still a cosmological model, not an anthropomorphic universe `interpretive`.

The reader should expect the papers printed after the book to speak more boldly than this framing. They are research papers and programme documents, not neutral review articles. Where they say "is", this book often reads "is modelled as"; where they say "proved", this book asks "proved in which file, from which assumptions?"; where they say "derived", this book asks whether the derivation is physical, formal, or conditional. That translation is not hostile. It is the work required to make ambitious prose legible to physicists `interpretive`.

The practical reward of that translation is a cleaner research agenda. A sceptic can reject the cosmology while still testing the Hopfield model; a string theorist can ignore the clinical language while examining the compactification claim; a mathematical physicist can inspect the OS and Lean files without endorsing the metaphysics. The book is modular because the evidence is modular `interpretive`.

That modularity is also an ethical constraint. Claims about trauma, consciousness, and neurodivergence affect vulnerable readers if they are written as settled fact. In this physics volume they are mechanisms under investigation, never treatment advice and never proof of personal destiny `open-hypothesis`.

The labels are therefore as much a safety device as a scholarly convention `interpretive`.

They tell the reader not only what is claimed, but how much weight the claim is allowed to bear in the argument that follows `interpretive`.

Without that load limit, precision vocabulary becomes another form of persuasion rather than a check on persuasion `interpretive`.

The remaining chapters apply that load limit repeatedly and without exception from this point onward, including every paper printed after it.

# Introduction: Field Equations of Mind

Physics is already a discipline of response. Faraday's lines of force and Maxwell's field equations replaced action at a distance with a local medium whose disturbances propagate [@faraday1852lines; @maxwell1865dynamical]. Quantum field theory sharpened the lesson: the propagator is not an afterthought to the theory but one of the principal ways the theory says what it can do. A source is inserted, a field responds, singularities and poles reveal the spectrum, and boundary conditions decide which mathematical solution is physically admissible. [T]-Theory asks whether a disciplined extension of that response language can accommodate the dynamics of felt organismic state without collapsing immediately into either metaphor or category error `interpretive`.

The question is not whether emotion has a physics in the banal sense that brains and bodies are physical. It plainly does. The question is whether there is a useful field variable, a useful state space, and a useful propagator for the body--brain dynamics that precede, accompany, and sometimes enter awareness. The Soma-Field papers answer by proposing an affect state $\mathbf{e}(t)$, a Hopfield-type energy

{{Eq hopfield-energy | where=none; punct=","}}

{{Visualize | introduction-field-equations-of-mind | energy-landscape:soma | U="-exp(-(x+1.5)^2/0.3) - 0.5*exp(-x^2/0.3) - 0.85*exp(-(x-1.5)^2/0.2)"; x=[-3,3]; xlabel="affective state (illustrative slice)"; ylabel="$H$" }} An illustrative one-dimensional slice through the energy function above: several valleys, each a candidate attractor basin under this reading. The actual number, depth, and position of the valleys are set by the coupling matrix $W$ and bias $\mathbf{b}$, which this general form leaves unspecified.

and a Langevin evolution

$$\gamma\dot{\mathbf{e}}=-\nabla H(\mathbf{e})+\sqrt{2D}\,\xi(t)+J(t),\qquad T_{\mathrm{eff}}=D/\gamma.$$

{{Visualize | introduction-field-equations-of-mind | distribution:soma | pdf="exp(-(-exp(-(x+1.5)^2/0.3) - 0.5*exp(-x^2/0.3) - 0.85*exp(-(x-1.5)^2/0.2))/D)"; D=0.15; x=[-3,3]; xlabel="affective state (illustrative slice)"; ylabel="stationary probability density" }} The stationary (Boltzmann-like) distribution implied by the Langevin equation above over the same illustrative landscape, with forcing $J(t)=0$ and an illustrative noise level $D=0.15$: the state settles mostly into the deepest basin. A larger $D$ (a higher $T_{\mathrm{eff}}$) would spread the distribution across the basins instead; neither value is measured.

This is a model class, not an observation. It inherits the strength of Hopfield networks as a theory of attractors [@hopfield1982] and the weakness of any coarse-grained reduction: the chosen variables, coupling matrix, noise model, and measurement map must be justified empirically `derived-under-assumptions`.

The physics volume therefore begins from an austere rule. A claim may be formal, numerical, simulated, empirical, interpretive, or open. The Lean kernel can check that a theorem follows from definitions and axioms; it cannot check that a human field variable is the right variable or that a clinical word names the same state as a mathematical attractor. The current proof surface contains valuable checked objects, and the five real `sorry`s it contained until {{When no-real-sorry}}, in `BRECVEMAVariational.lean`, `DyadicField.lean`, and `SomaNetwork.lean`, are closed; its axioms remain. `FieldAxioms.lean` is an axiom registry. Results depending on it are not theorems about nature; they are consequences of stated premises `derived-under-assumptions`.

For physicists, the most interesting object is the proposed somatic tensor $\Phi$ and its two-point function

{{Eq two-point-function | where=none; punct="."}}

{{Visualize | introduction-field-equations-of-mind | function-plot:quantum | f="exp(-m*abs(x))/(2*m)"; vary=m:0.5,1,2; x=[-6,6]; xlabel="separation $x-x'$"; ylabel="$G(x-x')$" }} An illustrative one-dimensional free-field reduction of the two-point function above, $G(x-x')=e^{-m|x-x'|}/(2m)$, at three illustrative masses $m$: narrower and taller for a larger mass. The full tensor two-point function's indices, state, and substrate are suppressed in this reduction.

Read this first as a formal aspiration: if a field $\Phi$ and vacuum state are given, the two-point function is the natural response object. The programme then proposes several reductions. At a neural or organism scale it reduces to a Hopfield/Langevin attractor model. At a free-field Euclidean scale it uses imported OSforGFF theorems for a Gaussian free field, with USF identification as an interpretation. At a cosmological scale it proposes that the vacuum amplitude of the tensor trace contributes to $\Lambda$. None of these reductions is automatic. Each is a correspondence principle with assumptions and possible failure modes `open-hypothesis`.

The compactification language requires particular care. The Lean theorem `MTheoryIsomorphism.somaField_iso_mtheory` proves a type/product round-trip: the programme's 11-dimensional structure can be written as a 4D spacetime factor together with a 7D product sector and mapped back without loss. That is a legitimate formal statement and useful bookkeeping `kernel-verified`. It is not a derivation of physical M-theory, not a proof of a compact $G_2$-holonomy metric, and not evidence that biological states literally are Kaluza--Klein modes. Standard M-theory compactifications require geometric, spectral, anomaly, moduli-stabilisation, and phenomenological work [@witten1995; @horava1996]. The programme has a type isomorphism and a compactification hypothesis, and those should not be confused.

The same distinction applies to the Simple Harmonic Oscillator claim. The papers' attractive idea is that the oscillator need not be postulated as a little material string; it can appear as the impulse response of a field operator. Away from a source singularity, Helmholtz slices solve oscillator equations, and the Lean surface now imports physlib harmonic-oscillator and wave-equation facts. Within that framework, the SHO structure is derived from field-response form rather than added as a primitive `derived-under-assumptions`. But the leap from that mathematical observation to a physical string-theory derivation remains conditional on the field identification and compactification programme. In this book "derived" always means "derived inside the stated model", not "settled as fundamental physics".

The cosmological material is similar. P21 no longer asks the reader to treat $\Omega_\Lambda(z)$ as a constant fraction at every redshift. It identifies $\Lambda$ with a vacuum amplitude; $\Lambda$ is constant. The fraction $7/11$ is a leading-order dimensional partition used to compare the model's present-day dark-energy density with Planck 2018 TT,TE,EE+lowE+lensing values; the chapter "The Sky's Verdict" holds it to the newer ACT and DESI data as well, where it misses by more. With $H_0=67.36\,\mathrm{km\,s^{-1}\,Mpc^{-1}}$, the text now gives
$$\Lambda_{\mathrm{USF}}=\frac{21}{11}\frac{H_0^2}{c^2}\approx 1.01\times10^{-52}\,\mathrm{m}^{-2},$$

{{Visualize | introduction-field-equations-of-mind | log-scale:cosmic | items="$\Lambda_\text{USF}$=1.01e-52, $\Lambda_\text{obs}$=1.09e-52"; unit="m^{-2}" }} The equation above's model estimate and the observed value on the same log scale: close enough to be interesting, with the model about 7 per cent below the observed value. The ratio is quoted as 0.93; the agreement is a comparison, not independent confirmation.

where $\Lambda_{\mathrm{obs}}\approx1.09\times10^{-52}\,\mathrm{m}^{-2}$ and the ratio is $0.93$ `derived-under-assumptions`. The numerical proximity is not independent confirmation. It is a model-derived comparison that lives or dies with the compactification, GR, vacuum-amplitude, and correction assumptions.

QUANT-EXP-1 also needs a clean boundary. It is an exact 8-qubit dense statevector simulation of a transverse-field Ising/Hopfield landscape. It reports cold classical non-escape across the hardened barriers and a quantum Awe-dominant peak around $0.408$--$0.410$ `simulated`. It did not use D-Wave, IBM, or other quantum hardware. It does not prove therapy, consciousness, or runtime quantum advantage. Its value for physicists is narrower than it first looked. Two chapters of this book rerun it. With the classical runs started where the anneal effectively starts, at random states, they reach Awe in most cases, so the contrast belonged to the starting states ("The Quantum Contrast, Re-run"); and on eighteen random landscapes of six to ten modes, started alike, the classical runs find the ground state more often than the anneal on every one ("QUANT-EXP-1 at Scale") `simulated`. What remains is a transparent, exact model of a small anneal: a teaching instrument for tunnelling, not evidence of an advantage.

What, then, should a physicist take from the volume? Not that physics has already absorbed experience. Not that a proof assistant has verified cosmology. Not that an 8-qubit simulation demonstrates a clinical mechanism. The proposition is more modest and more demanding: field theory supplies a precise language in which these claims can be written sharply enough to be wrong. The papers develop a chain from affective Hopfield dynamics, through quantum reachability, through 11D response bookkeeping, to cosmological comparisons and $G_2$-style symmetry breaking. This book's original prose supplies the warnings, units, labels, and physical reading needed to keep that chain from becoming a slogan.

## The Reader's Contract

The contract for this volume is stricter than the generated introduction it replaces. A claim is not strengthened by being repeated at another scale. It is strengthened only by a derivation, a theorem under named assumptions, a simulation whose code and parameters can be inspected, or a measurement whose protocol can be repeated. Conversely, a claim is not destroyed merely because it is speculative. Speculation is allowed when it is labelled, when its dependencies are visible, and when the author names what would make it fail `interpretive`.

The reader should therefore treat the book as a sequence of increasingly risky extensions. The Soma-Field paper begins with a comparatively modest effective model: affective states in a Hopfield-like landscape. The quantum paper adds a simulation of barrier traversal in that landscape. The USF and zUSF papers then ask whether the response formalism can be lifted to an eleven-dimensional scale architecture. The cosmology papers apply the architecture to dark-energy and dark-matter accounting. The $G_2$ paper returns to the biological interface and asks whether an 8D emotional mechanism space has a 7D traceless sector compatible with compactification language. Each step inherits unresolved assumptions from the previous one `derived-under-assumptions`.

This inheritance is not a reason to abandon the chain; it is a reason to keep a dependency graph. If the compactification hypothesis fails, the Soma-Field Hopfield model might still be useful. If QUANT-EXP-1 fails to scale, the classical affective landscape might still survive. If the cosmological fractions are coincidental, the OS free-field result and type-level scale architecture may still be mathematically interesting. Good scientific programmes degrade gracefully: local failures should identify which bridge collapsed. Bad programmes make every claim depend rhetorically on every other. This book tries to make [T]-Theory degrade gracefully `interpretive`.

The physicist's role is therefore partly adversarial. The right response to the equations is not politeness but attack. Does the kernel have the right dimensions? Does the compactification conserve what it must conserve? Does the dark sector overproduce isocurvature modes? Does the proposed detector couple to ordinary electromagnetism instead of a new tensor? Does a classical algorithm match the quantum simulation? Does the threshold model predict false positives in anaesthesia, sleep, dissociation, or high-arousal non-conscious states? These attacks are not external to the programme. They are the route by which it would become physics `open-hypothesis`.

## Why Include Experience at All?

A physicist might ask why this volume belongs in physics rather than neuroscience or philosophy. The answer is not that subjective experience is already a measured field quantity. It is not. The answer is that the programme proposes to treat experience-bearing organisms as physical systems whose internal regulatory dynamics may require field-level modelling. The object of physics, on this reading, is not private experience as such but the response structure that makes reportable, embodied state possible `open-hypothesis`.

This is continuous with existing physics when stated carefully. Statistical physics already studies macroscopic variables that are not microscopic substances: temperature, pressure, order parameters, phases, and correlation lengths. Condensed-matter physics studies quasiparticles and collective modes that are real at their scale without being fundamental particles. Affective field variables, if they become measurable and predictive, would occupy a similar effective status. They would not need to be fundamental to be physical. They would need to be well-defined, stable under appropriate coarse-graining, and experimentally useful `derived-under-assumptions`.

The hard problem of consciousness is not solved by declaring such variables. At most, the field approach relocates part of the problem. Instead of asking how inert matter gives rise to experience in one conceptual leap, it asks how a body--brain field becomes globally integrated, thresholded, and reportable; and separately whether the intrinsic nature of that field should be identified with experience. The first question can be physics and neuroscience. The second remains philosophical unless a new empirical handle is found `interpretive`.

This division of labour is important for the papers that follow. The physics reader is not being asked to accept a metaphysics of mind. The reader is being asked to inspect a proposed response formalism and decide whether it can earn physical content. If it cannot, the philosophical ambition fails with it. If it can, philosophy still has work to do.

## Ledger

| Claim | Label | Source |
|---|---|---|
| Hopfield energy is the finite affective state model used by SFT. | `derived-under-assumptions` | Soma-Field paper; Hopfield reference |
| Lean checks formal statements relative to definitions and axioms, not physical interpretation. | `interpretive` | Lean proof files and paper caveats |
| `somaField_iso_mtheory` is a product/type isomorphism. | `kernel-verified` | `MTheoryIsomorphism.lean` |
| Physical compactification remains a separate programme. | `open-hypothesis` | USF and zUSF papers |
| QUANT-EXP-1 is exact statevector simulation, not hardware evidence. | `simulated` | Quantum Soma paper |
| P21's current $\Lambda$ comparison is model-derived and constant-$\Lambda$ based. | `derived-under-assumptions` | Cosmological-constant paper |

# Propagators, Compactification, and Derivation

The word "propagator" hides several inequivalent objects. In a hyperbolic classical equation, the retarded Green function $G_R$ vanishes outside the future light cone and encodes causal response. In a quantum theory, the Feynman propagator encodes time-ordered correlation functions and perturbative amplitudes. In constructive Euclidean field theory, Schwinger functions live on a Riemannian signature and need Osterwalder--Schrader reconstruction conditions before they can be read as a relativistic quantum theory. A static Helmholtz Green function solves an elliptic boundary-value problem. The programme is strongest when it says exactly which of these it is using `derived-under-assumptions`.

For organism-scale dynamics, the relevant propagator is often closer to a resolvent or response kernel of a dissipative system than to a relativistic Feynman propagator. A perturbation $J(t)$ changes state through

{{Eq memory-convolution | where=none; punct=,}}

{{Visualize | propagators-compactification-and-derivation | convolution:wave | input="exp(-((t-0.3)/0.08)^2)"; kernel="0.6*exp(-t/2) + 0.4*exp(-t/20)"; x=[0,60]; input_label="perturbation $J$"; kernel_label="illustrative kernel $K$ (fast + slow)"; output_label="response $\phi$"; xlabel="time (illustrative)" }} An illustrative two-term version of the kernel $K$: a fast-decaying component and a slow, lingering one, convolved with a single perturbation to give an illustrative response. The real kernel's shape is not fixed by this general form.

where $K$ may be retarded, coarse-grained, and history-dependent. Trauma and memory kernels in the papers are usually of this form. If $K(\tau)=\sum_k A_k e^{-|\tau|/\tau_k}$, then it resembles a Euclidean massive propagator in one dimension; that resemblance is mathematically informative but physically conditional. It does not by itself turn memory into a quantum field or therapy into particle scattering `interpretive`.

The OS material sits at a different level. `USF_OSAxioms.lean` imports OSforGFF and applies the upstream Gaussian-free-field theorem surface to a massive Gaussian free field. The named results `USF_OS0_Analyticity`, `USF_OS3_ReflectionPositivity`, `USF_OS4_Clustering`, and `freefield_USF_satisfies_OS_axioms` are valuable because they anchor a free Euclidean field in a standard reconstruction framework `kernel-verified`. The status boundary is crucial: the theorems apply to the Gaussian free field object. Identifying that object with the physical USF, and then adding Hopfield couplings or organismic semantics, is an interpretation and further model construction `interpretive`.

This matters because reflection positivity is not a rhetorical badge. OS3 is the condition that allows a Euclidean measure to define a positive Hilbert space after reconstruction. Clustering controls the decay of correlations. Analyticity and Euclidean covariance are part of the machinery that keeps Wick rotation honest. If the interacting Hopfield-coupled field violates the assumptions, the imported free-field theorem does not follow it. A physicist should therefore treat the OS result as a clean free-field base case, not as a completed axiomatic QFT for emotional dynamics `derived-under-assumptions`.

The compactification picture has a similar base-case structure. The programme writes

{{Eq eleven-parts | punct=","; where=none}}

{{Visualize | propagators-compactification-and-derivation | type-decomposition:soma | whole="$M_{11}$"; parts="$M_4$=4, $P_3$=3, $L_1$=1, $C_3$=3"; expect_total=11 }} The {{Val dimensions | form=word}} dimensions of the equation above by their parts: spacetime $M_4$, the propagator $P_3$, the limbic axis $L_1$, and the cortex $C_3$. The program checked that they add up to 11.

with $P_3$ a propagator sector, $L_1$ a limbic axis, and $C_3$ a cortical or information sector. In Lean these are products of simple types, with maps `toMTheory` and `fromMTheory` proving a round-trip. This is useful because it prevents casual dimension drift. It also exposes the precise shortage: a type product is not a compact Riemannian 7-manifold with $G_2$ holonomy, a spectrum, moduli stabilisation, and low-energy physics `kernel-verified`.

If one reads the compactification physically, the burden increases. One needs a compact $X_7$ or a justified non-compact effective replacement; a metric; a moduli-space analysis; a Kaluza--Klein spectrum; couplings to Standard Model fields; and a reason why the biological or somatic tensor is one of the low-energy fields rather than a new name for an existing degree of freedom. The papers sometimes sketch these steps. They do not complete them. The correct label for the physical compactification is therefore `open-hypothesis`, even though the product decomposition itself is formally checked.

The programme's strongest physics move is to use correspondence principles. At zero somatic stress, a Field-Modulated Hopfield Network should reduce to an ordinary Hopfield network. At the free-field Euclidean limit, the field should reduce to a Gaussian free field with OS properties. At weak-field cosmological limits, the tensor stress contribution should resemble the relevant GR source. At a neural electromagnetic limit, it should be compatible with CEMI-style field views of consciousness [@mcfadden2002a]. Each reduction is a demand, not merely an analogy. If the reduction fails, the theory is constrained or falsified `open-hypothesis`.

The Simple Harmonic Oscillator claim can be understood in this correspondence spirit. Let a field equation at scale $\sigma$ have a characteristic $k(\sigma)$:
$$(\nabla^2+k(\sigma)^2)G_\sigma=-\delta.$$

{{Visualize | propagators-compactification-and-derivation | function-plot:soma | f="sin(k*abs(x))/(2*k)"; vary=k:0.5,1,2; x=[-10,10]; xlabel="$x-x'$"; ylabel="$\mathrm{Re}\,G_\sigma$" }} The one-dimensional free-space reduction of the equation above, $(\partial_{x}^2+k(\sigma)^2)G_\sigma=\delta(x-x')$ (in one dimension the source keeps the $+$ sign: the slope of $\sin(k|x|)/(2k)$ jumps by $+1$), $\mathrm{Re}\,G_\sigma(x-x')=\sin(k(\sigma)|x-x'|)/(2k(\sigma))$, at three illustrative scale-dependent wavenumbers $k(\sigma)$: a larger $k$ gives a faster oscillation. Boundary conditions and dimensionality are suppressed in this reduction.

Here the sign of the source term follows the book's response convention, not a universal Helmholtz convention. Away from the source, one-dimensional slices of $G_\sigma$ satisfy the homogeneous oscillator equation. Thus oscillator modes can be read as response modes of the substrate. This observation is standard enough in mathematical physics to be plausible; what is novel is the programme's attempt to use it as the bridge from string-theory worldsheet oscillator language to a universal response architecture `derived-under-assumptions`.

There is a helpful negative formulation: the programme does not need to say that all substrates are the same. Electromagnetic, elastic, neural, gravitational, and cosmological systems differ in signature, source terms, dispersion, dissipation, gauge symmetry, and boundary conditions. The commonality is response form under a family of operators. That is much weaker than monism about substance and much stronger than saying "waves appear everywhere." It is a mathematical co-identification claim: theorem transfer is allowed only when the type signature, units, symmetries, and boundary assumptions match `derived-under-assumptions`.

For physicists, this discipline is the difference between a research programme and a metaphor factory. The phrase "somatic tensor" should not be accepted until its transformation properties, units, coupling terms, conserved or broken symmetries, and measurement channels are specified. The phrase "Green function of feeling" should be read as a proposal for a response kernel, not as a direct detector event. The phrase "M-theory isomorphism" should be read as a formal structural isomorphism, not as a physical derivation. If the programme survives, it will do so by making these distinctions sharper, not softer.

## Compactification: Three Different Claims

There are three compactification claims in circulation, and confusing them produces most of the overreach. The first is a bookkeeping claim: the programme uses an eleven-dimensional product structure with four spacetime, three propagator, one limbic, and three cortical/information coordinates. This is the statement Lean handles well. It can prove that the proposed structure has the advertised decomposition, that projections commute in simple ways, and that a boundary point is not an interior point of the limbic interval `kernel-verified`.

The second is a structural analogy: M-theory also uses eleven-dimensional language and often studies compact seven-dimensional sectors. The programme's $P_3\times L_1\times C_3$ sector is therefore compared with an $X_7$ compact sector. This is a legitimate analogy when the comparison is restricted to dimension count and product structure. It becomes a co-identification only if the relevant geometric, spectral, and symmetry data match. At present, the papers supply some algebraic compatibility arguments and an explicit warning that full $G_2$ holonomy is not derived `interpretive`.

The third is a physical derivation: the somatic tensor would have to arise as a low-energy field in an actual compactification, with calculable couplings to matter and cosmological consequences. That claim is not established by the Lean type isomorphism. It would require the kind of work string phenomenology recognises: selecting or deriving the internal geometry, handling moduli stabilisation, computing the effective action, checking anomalies and symmetries, and showing how the Standard Model or its relevant effective degrees of freedom sit in the construction. The current programme points toward such a derivation but does not contain it `open-hypothesis`.

This three-way split also clarifies what the dark-sector papers can claim. If one assumes the physical compactification reading, then it is natural to ask which blocks of the eleven-dimensional field contribute to four-dimensional vacuum energy. If one has only the type-isomorphism reading, the same dimensional fractions are suggestive arithmetic, not cosmology. The status of $\Omega_\Lambda=7/11$ and $\Omega_{\mathrm{DM}}=3/11$ therefore depends not on arithmetic alone but on which compactification claim one has earned `derived-under-assumptions`.

## The Free Field and the Interacting Field

Another necessary split is between free and interacting theories. The OSforGFF import gives the programme a mathematically respectable free Euclidean base. A massive Gaussian free field satisfying OS axioms is exactly the kind of object constructive field theory knows how to handle. Reflection positivity gives a route to a Hilbert space; clustering controls long-range correlations; Euclidean invariance and regularity supply reconstruction data. This is a serious formal foothold `kernel-verified`.

The Soma-Field organism model, however, is not a free Gaussian field. It has nonlinear attractors, thresholds, memory kernels, effective temperature, asymmetric couplings, and external forcing. Those are precisely the features that make it interesting for affective dynamics, and precisely the features that can invalidate free-field theorems. An interacting Euclidean measure with Hopfield potential would require its own existence proof, positivity analysis, and reconstruction conditions. In a dissipative biological system, one may need a stochastic process or non-equilibrium field theory rather than OS reconstruction at all `open-hypothesis`.

This should not be read as a defect unique to [T]-Theory. Most physically useful models begin by solving a free or linearised case and then adding interactions. The defect would be to let the free case certify the interacting case by proximity of notation. The correct path is explicit perturbation theory, constructive bounds where possible, and numerical experiments where formal analysis is out of reach. The book therefore treats OS success as a base camp, not a summit.

## Green Functions and Memory

Memory kernels are where the physics language becomes most tempting. A traumatic trace written as
$$K_{\mathrm{trauma}}(\tau)=\sum_k A_k e^{-|\tau|/\tau_k}$$
resembles a sum of massive Euclidean propagators. This is mathematically useful. It says that slow modes, long correlation times, and near-zero poles can model persistence. It also suggests that interventions could be described as changes in pole location, residue, or damping. But an exponential memory kernel is common in many dissipative systems. Its presence does not by itself indicate quantum field ontology `derived-under-assumptions`.

The temporal distinction between retarded and Euclidean kernels is important here. A therapeutic or physiological response must be retarded: causes precede effects, and kernels should vanish for the wrong temporal ordering. A Euclidean kernel may be useful for energy landscapes, equilibrium analogies, or reconstruction arguments, but it is not a causal response until analytically continued or otherwise related to real time. The programme's P10 temporal-dynamics direction is therefore not optional technical polish; it is required if memory and trauma are to be modelled as physics rather than as static pictures `open-hypothesis`.

{{Visualize | lean:TemporalDynamics.retardedDecayFactor_isCausal | convolution:wave | input="exp(-((t-1)/0.05)^2)/(0.05*sqrt(pi)) + 0.6*exp(-((t-5)/0.05)^2)/(0.05*sqrt(pi))"; kernel="exp(-0.3*t)*sin(3*t)"; x=[0,14]; input_label="input: two kicks"; kernel_label="retarded kernel $G$"; output_label="response $y = G * u$"; label=fig:physics-retarded-response; height=40% }} A retarded response. Each kick starts a delayed copy of the kernel $G$, which is zero before its kick; the response is the sum of the copies. That the decay factor vanishes for the wrong time order is proved in Lean (`retardedDecayFactor_isCausal`); the kernel shape here is an illustration.

For physicists, a good future version of the model would infer $K(\tau)$ from time-series data and compare candidate kernel families. Does the decay require one timescale or many? Are there oscillatory components? Are the kernels state-dependent? Does a perturbation shift a pole, change a residue, or alter noise temperature? These are response-function questions in the ordinary sense. They turn psychological words into measurable hypotheses without pretending that the measurements already exist. The chapter "Memory Near a Transition" answers one of them for the programme's own damped equation: how the memory time depends on the mass and the damping.

## Ledger

| Claim | Label | Source |
|---|---|---|
| Retarded, Euclidean, Feynman, and Helmholtz propagators have different admissibility conditions. | `interpretive` | Standard field theory reading |
| OSforGFF supports a free Gaussian-field OS result. | `kernel-verified` | `USF_OSAxioms.lean` |
| USF = GFF is a physical interpretation, not supplied by OSforGFF. | `interpretive` | zUSF and proof boundary |
| $M_{11}=M_4\times P_3\times L_1\times C_3$ is formally encoded as products. | `kernel-verified` | `MTheoryIsomorphism.lean` |
| Compact $G_2$ holonomy and physical KK spectra are open. | `open-hypothesis` | USF, zUSF, G2 papers |
| SHO-as-response is derived inside the field-equation setup. | `derived-under-assumptions` | USF and MTheory proof files |

# Cosmological Limit and Dark-Sector Accounting

The cosmology papers are the most vulnerable to over-reading because their numbers are memorable. Seven compact dimensions give $7/11$; three non-compact spatial dimensions give $3/11$; half of the time block gives $1/22$. The resulting present-day comparisons to dark energy, dark matter, and baryons are close enough to be interesting. They are also easy to oversell. A physicist should first ask what the calculation is, what is held fixed, and what observable would distinguish it from fitted cosmology `derived-under-assumptions`.

P21 reframes the cosmological constant problem by refusing the usual zero-point-energy sum up to a high cutoff. Instead of treating $\Lambda$ as the naive sum of oscillator vacuum energies, it identifies it with a classical background amplitude of the Universal Somatic Field trace:
$$\Lambda\equiv \frac{k_{\mathrm{cosm}}^2\langle\mathrm{tr}\,\Phi\rangle_0^2}{M_{\mathrm{Pl}}^2c^2},\qquad k_{\mathrm{cosm}}=\frac{H_0}{c}.$$

{{Visualize | cosmological-limit-and-dark-sector-accounting | log-scale:cosmic | items="naive mode sum (Planck cutoff)=1e69, observed=1.1e-52, USF amplitude=1.0e-52"; unit="m^-2" }} The cosmological constant on a powers-of-ten line: a naive sum of vacuum modes up to the Planck scale overshoots the observed value by about 120 orders of magnitude; the programme's vacuum amplitude lands near the observed one by construction of the model (derived under assumptions).
This is not a derivation from established quantum gravity. It is a model choice designed to make the vacuum amplitude, rather than a divergent mode sum, the relevant object `derived-under-assumptions`.

The current numerical statement is precise. With $H_0=67.36\,\mathrm{km\,s^{-1}\,Mpc^{-1}}$ and $\Omega_\Lambda=0.6847$ from the Planck 2018 TT,TE,EE+lowE+lensing baseline, the observed value is
$$\Lambda_{\mathrm{obs}}=\frac{3\Omega_\Lambda H_0^2}{c^2}\approx1.09\times10^{-52}\,\mathrm{m}^{-2}.$$

{{Visualize | cosmological-limit-and-dark-sector-accounting | function-plot:cosmic | f="3*x*k0"; k0=5.30664e-53; x=[0.3,1]; value_at=0.6847; expect_value=1.09e-52; xlabel="$\Omega_\Lambda$"; ylabel="$\Lambda_{\mathrm{obs}}$ (m$^{-2}$)" }} The equation above as a linear relationship in $\Omega_\Lambda$, with $k_0=(H_0/c)^2$ calibrated from the quoted $H_0$ so that the curve passes through the quoted value at the Planck $\Omega_\Lambda=0.6847$. The program checked $\Lambda_{\mathrm{obs}}(0.6847)\approx1.09\times10^{-52}\,\mathrm{m}^{-2}$.

The model's compact-sector estimate is

$$\Lambda_{\mathrm{USF}}=\frac{21}{11}\frac{H_0^2}{c^2}\approx1.01\times10^{-52}\,\mathrm{m}^{-2},$$

{{Visualize | cosmological-limit-and-dark-sector-accounting | function-plot:cosmic | f="(x/11)/0.6847"; x=[4,9]; value_at=7; expect_value=0.93; xlabel="compact dimension count (illustrative)"; ylabel="$\Lambda_{\mathrm{USF}}/\Lambda_{\mathrm{obs}}$" }} The ratio in the sentence below as a function of the compact-sector dimension count: at the programme's stated 7 compact dimensions, the ratio is the quoted 0.93. The program checked this value; the curve itself is a bookkeeping sensitivity check, not a physical sweep over dimension.

so $\Lambda_{\mathrm{USF}}/\Lambda_{\mathrm{obs}}=(7/11)/0.6847\approx0.93$ [@planck2018cosmology] `derived-under-assumptions`. It is a leading-order term, 7.1 per cent low, which against Planck's $0.6847\pm0.0073$ is $6.6\sigma$: as it stands it does not fit, and its correction is open. In the Lean, the static $\Omega_\Lambda = 7/11$ is the theorem `LocalGR.g2_implies_omega_lambda_static`. It rests on two of the programme's own axioms, assumed, not proved: `LocalGR.g2_holonomy_implies_rigid_attractor` and `LocalGR.rigidAttractor_freezes_omega_lambda`. It is a comparison, not a precision cosmological fit.

The distinction between $\Lambda$ and $\Omega_\Lambda(z)$ is essential. $\Lambda$ is constant in the model. The density parameter $\Omega_\Lambda(z)$ is a ratio to the critical density and therefore changes as the background cosmology changes. Saying that $7/11$ is the compact-sector partition is not the same as saying the observed dark-energy density parameter is $7/11$ at all epochs. The model predicts a constant dark-energy equation of state, $w=-1$, only under the LocalGR/static-moduli assumptions used in the proof surface `derived-under-assumptions`.

The Lean file `CosmologicalConstant.lean` is useful because it separates arithmetic from physics. The theorems `omega_lambda_fraction` and `omega_lambda_discrepancy_small` are arithmetic over the chosen constants. `usf_equation_of_state` now routes through `LocalGR.g2_implies_omega_lambda_static`. `cosmological_constant_identification` supplies a positive $\Phi_0$ witness in the formal file. These statements clarify dependencies, but the physical load remains: moduli geometry, the vacuum-amplitude interpretation, GR coupling, and the correction that moves simple dimension counting to observed cosmology `derived-under-assumptions`.

P22 extends the same bookkeeping to dark matter. The spatial block $\langle\Phi_{ij}\rangle_0$ is assigned
$$\Omega_{\mathrm{DM}}^{\mathrm{USF}}=\frac{3}{11}\approx0.2727,$$

{{Visualize | cosmological-limit-and-dark-sector-accounting | log-scale:cosmic | items="$\Omega_\text{DM}^\text{USF}$=0.2727, $\Omega_\text{DM}^\text{Planck}$=0.2645"; unit="dimensionless fraction" }} The equation above's model fraction and the Planck value on the same log scale: close, with the model about 3.1 per cent high. The agreement is a comparison under the stated compactification and local-geometry assumptions, not independent confirmation.

compared with the Planck 2018 TT,TE,EE+lowE+lensing value $0.2645$ [@planck2018cosmology]. In prose this is a 3.1 per cent high discrepancy. Measured with the physical densities' own errors (chapter "The Sky's Verdict"), it is more than five standard deviations high. The model then has to explain why this spatial vacuum gravitates, clusters, has no Standard Model gauge charge, and behaves as cold pressureless matter with $w\simeq0$. The file supplies formal claims such as `spatial_vacuum_em_neutral` and `spatial_vacuum_pressure_zero`, but those depend on the programme's local-geometry assumptions `derived-under-assumptions`.

The dark-matter paper's best feature is that it lists falsifiers. If the component has pressure inconsistent with cold dark matter, couples electromagnetically, fails to cluster, or produces no distinguishable structure from standard CDM, the spatial-vacuum reading loses force. A further challenge is degeneracy: a model that reproduces only the background density fraction can be observationally indistinguishable from many dark-sector parametrisations. To become physics rather than numerology, the USF dark-sector proposal needs perturbation theory, lensing predictions, structure-growth signatures, and a clear treatment of baryons and radiation `open-hypothesis`.

The same caution applies to "zero free parameters." The integer partition has no adjustable continuous parameter at the point where the fractions are written down. But the selection of the compactification structure, the identification of sectors, the decision to assign half the time block to baryons, and the moduli corrections are theoretical choices. Zero free parameters in a leading arithmetic estimate is not zero assumptions in the physical model. The appropriate phrase is "model-derived, low-parameter comparison under stated compactification assumptions" `derived-under-assumptions`.

None of this makes the cosmology uninteresting. On the contrary, it is interesting because it is rigid enough to fail. The programme says $\Lambda$ is constant, not a rolling scalar with arbitrary $w(z)$. It says the compact block and spatial block should behave differently under clustering. It says the dark matter density should trace the three non-compact spatial dimensions, not a new particle species. If the model can be extended to perturbations and still match CMB, BAO, lensing, and structure growth without ad hoc correction functions, it would deserve attention. Until then, it is a compact, falsifiable extrapolation from the USF bookkeeping `open-hypothesis`.

The relevant attitude for physicists is neither dismissal by taste nor acceptance by coincidence. Ask for the stress-energy tensor. Ask for gauge couplings. Ask for perturbations. Ask for the moduli metric. Ask whether the 7 per cent correction has the sign and magnitude predicted by an actual $X_7$ calculation. Ask whether the ratio $0.93$ survives updated $H_0$ choices, and whether the theory treats the Hubble tension as input sensitivity or as a physical diagnostic. The papers open these questions; they do not close them.

## How a Physicist Should Read the Evidence

The strongest habit this volume asks of its reader is localism about evidence. A formal theorem is local to its definitions. A simulation is local to its Hamiltonian, initial state, schedule, and numerical method. A cosmological comparison is local to its background parameters and assumption set. An analogy is local to the structure it preserves. This is not a defensive manoeuvre; it is how physics normally protects itself. Maxwellian electrodynamics did not become true because fields were a beautiful way to speak. It became unavoidable because it organised known phenomena, predicted new ones, and survived precision attack. [T]-Theory has not reached that status. It is a proposed extension written in the syntax of field theory, with a proof ledger and simulations that make some of its assumptions inspectable `interpretive`.

This means that a reader should resist two equal and opposite temptations. The first is to reject the programme because some of its vocabulary is psychologically or clinically motivated. Effective field theories often begin with phenomenological variables before a microscopic derivation is available. Hydrodynamics knew pressure and viscosity before quantum chromodynamics explained hadrons; Landau theory knew order parameters before microscopic many-body calculations could derive every coefficient. It is not illegitimate for SFT to begin with $\mathbf{e}(t)$, $W$, $T_{\mathrm{eff}}$, and a memory kernel. The illegitimacy would be to forget that these are effective variables and to pretend they already have detector-calibrated microscopic definitions `derived-under-assumptions`.

The second temptation is to accept the programme because known mathematical structures appear in it. Green functions, Hopfield energies, $G_2$ language, Kaluza--Klein reduction, and OS axioms are not talismans. They are exact tools with domains of validity. A Green function requires a specified operator; a Hopfield theorem requires symmetry or another convergence argument; a $G_2$ compactification requires geometry, not merely the number seven; an OS theorem requires Euclidean fields satisfying the relevant axioms. The book therefore treats every impressive word as a liability until the object beneath it is named `interpretive`.

The programme's own method, mathematical co-identification, is useful here. A co-identification is stronger than analogy but weaker than identity. It says that two domains share a type signature sufficient to transfer some theorem or modelling habit under stated assumptions. A physicist might co-identify the heat equation and diffusion of probability because the same parabolic operator appears, while still refusing to say heat literally is probability. In this volume, the response kernel is the shared type signature. That permits controlled theorem transfer only when units, symmetry, boundary conditions, and source terms match `derived-under-assumptions`.

The right question for every chapter is therefore: what is invariant under the mapping? If the invariant is only "there is a curve" or "there is a barrier", the mapping is weak. If the invariant is an operator class, spectral property, energy functional, or reconstruction theorem, the mapping is stronger. The Soma-Field model is strongest when it proposes a concrete energy landscape and weakest when it uses topology as a general word for difficulty. The cosmological papers are strongest where they state exact density fractions and weakest where they postpone perturbations. The $G_2$ paper is strongest where it proves tracelessness and weakest where it gestures at holonomy. This gradient of strength is the book's organising principle.

A second organising principle is scale humility. The zUSF architecture speaks across Planck, neural, organismic, social, geological, and cosmological scales. Physicists know that scale changes can preserve form while destroying ontology. The renormalisation group was powerful precisely because it explained why very different microscopic systems share critical exponents [@wilson1971rg; @stanley1971phase]. It did not imply that magnets and fluids are the same substance. Anderson's warning that "more is different" remains relevant [@anderson1972more]. A scale-invariant response grammar may be real even if the substrates are irreducibly different `interpretive`.

That is why this book does not require the reader to believe that emotion, dark matter, and strings are "the same thing." It asks whether a response formalism can be written so that each domain is a scale-specific instantiation with its own boundary conditions. If the answer is no, the programme fails as physics. If the answer is yes, the reward is not mystical unity but a disciplined dictionary: which observables correspond, which equations survive, which parameters flow, and where the dictionary breaks.

## What Would Count as Progress

Progress would first be formal. The proof surface should separate theorem, axiom, placeholder, and `sorry` so clearly that no prose can accidentally promote one status into another. A revised `FieldAxioms.lean` could be renamed or annotated as a conjecture and assumption registry. QUANT-EXP-1 could encode its empirical counts or probability inequalities rather than relying on an axiom `quant_exp_1`. The interacting Hopfield field could state precisely which OS axioms survive and which fail. The $G_2$ files could distinguish algebraic octonionic decomposition from metric holonomy throughout `open-hypothesis`.

Progress would next be computational. The simulation suite should include baseline sensitivity, schedule dependence, noise robustness, finite-size scaling, and alternative classical methods. A physicist will not be persuaded by a comparison to one cold Langevin baseline if simulated annealing, cluster updates, nonlocal proposals, or path-sampling methods cross the barrier. That would not necessarily destroy the topological story, but it would change its target from "classical cannot" to "this local low-noise classical dynamic does not." The narrower claim is often the more valuable one `simulated`. This book has now run the two simplest of these checks, matched starts and finite-size scaling, and both went against the claim: started alike, the cold classical dynamic does not fail where the anneal succeeds, at the paper's size or at any size tested ("The Quantum Contrast, Re-run"; "QUANT-EXP-1 at Scale"). The topological story, if it is to return, needs a landscape and a protocol on which it survives those two checks first.

Progress would then be experimental. On the biological side, an instrument would need to infer state variables and couplings with known error bars. On the quantum side, hardware tests would need to show that an annealer or gate model reproduces the statevector pattern after calibration and noise analysis. On the cosmological side, perturbation observables would need to be computed. On the compactification side, the claimed moduli correction would need a sign and magnitude from geometry. Each route has a null result that should be welcomed: a failed detector, a failed hardware reproduction, an inconsistent perturbation spectrum, or a wrong correction sign would localise the error `open-hypothesis`.

The volume's strongest claim, then, is not that [T]-Theory is already a new physics. It is that the programme has reached the point where several of its claims can be made locally accountable. That is the threshold this book tries to enforce.

## Ledger

| Claim | Label | Source |
|---|---|---|
| P21 identifies $\Lambda$ with a vacuum amplitude, not a ZPE cutoff sum. | `derived-under-assumptions` | Cosmological-constant paper |
| Current P21 uses $H_0=67.36$ and gives $\Lambda_{\mathrm{USF}}\approx1.01\times10^{-52}\,\mathrm{m}^{-2}$. | `derived-under-assumptions` | Cosmological-constant paper |
| $\Lambda$ is constant; $\Omega_\Lambda(z)$ is not. | `derived-under-assumptions` | P21 model reading |
| $\Omega_{\mathrm{DM}}=3/11$ is arithmetic from sector counting. | `kernel-verified` | `CosmologicalConstant.lean` |
| Spatial-vacuum pressurelessness and neutrality depend on local-geometry assumptions. | `derived-under-assumptions` | Dark Matter paper; `LocalGeometry.lean` |
| Perturbation-level cosmological predictions remain open. | `open-hypothesis` | P21/P22 falsification sections |

# The Sky's Verdict: The Eleven's Partition Against ACT and DESI

The previous chapter read the cosmology papers' numbers as comparisons, not fits, and ended on their virtue: they are rigid enough to fail. This chapter holds them to the newest data. It is the physics book's counterpart of the geophysics book's registered tests: the comparisons, the datasets and the criterion were written down first (ISSUES.md, ISS-176, commit `31acb570`), and every verdict is decided in Lean (`TTLib.Books.Physics.SkyJudge`), not in prose.

One difference from a seismic test has to be said at the start. A seismogram is fetched after the registration, so the registration is made in ignorance of the outcome. Cosmological parameters are published in abstracts. The values used here were read while the datasets were chosen, so what the registration fixes is the choice: each paper's headline flat-$\Lambda$CDM combination, not the one that suits the programme best, and the criterion already in use for Planck since 9 December, agreement within two standard deviations of the dataset's own error. The theory carries no error of its own: its fractions are exact.

## The datasets

Three measurements of the present-day universe now constrain the matter density at the level of a per cent or better.

- **Planck 2018** (TT,TE,EE+lowE+lensing), the comparison every paper of the programme already makes: $\Omega_m = 0.3153 \pm 0.0073$, $\Omega_\Lambda = 0.6847 \pm 0.0073$ [@planck2018cosmology].
- **P-ACT**, the Atacama Cosmology Telescope's sixth data release combined with Planck's larger-scale power spectra, the cosmic microwave background alone: $\Omega_m = 0.312 \pm 0.007$ [@louis2025act].
- **DESI DR2 with the CMB**, the Dark Energy Spectroscopic Instrument's baryon acoustic oscillations from more than fourteen million galaxies and quasars, combined with the CMB: $\Omega_m = 0.3027 \pm 0.0036$ [@desi2025dr2].

A fourth, P-ACT-LB2 (ACT and Planck with CMB lensing and DESI DR2's BAO, $\Omega_m = 0.3003 \pm 0.0035$), is reported beside them but not counted as independent: it shares DESI's BAO. In a flat universe the dark-energy share is $1 - \Omega_m$ with the same error; radiation, about $10^{-4}$, is below every error here `sourced`.

## What the partition predicts

The {{Val dimensions | form=word}} dimensions are counted out as seven compact, three spatial and one of time. P21 gives the compact block to dark energy, $\Omega_\Lambda = 7/11 \approx 0.636$; P22 gives the spatial block to dark matter, $\Omega_{\mathrm{DM}} = 3/11 \approx 0.273$, and half the time block to baryons, $\Omega_b = 1/22 \approx 0.045$. The matter share is therefore $3/11 + 1/22 = 7/22 \approx 0.318$. The three shares sum to $21/22$, not one; P22 says so, and its Lean model proves that the missing twenty-second cannot be curvature, which Planck excludes. A flat reading in which the missing share is dark energy, $\Omega_\Lambda = 15/22$ and $\Omega_m = 7/22$, was found after the fact on 27 November and recorded then as a prediction for the next surveys. Both readings give the same matter share, so the matter share is the sharpest single number the partition offers `kernel-verified`.

The registered tests were four.

- **P1.** The matter share $7/22$ lies within $2\sigma$ of $\Omega_m$ in P-ACT and in DESI DR2 with the CMB.
- **P2.** $\Omega_\Lambda = 7/11$ lies within $2\sigma$ of $1 - \Omega_m$ in both.
- **P3.** From P-ACT-LB's physical densities ($\Omega_b h^2 = 0.0226 \pm 0.0001$, $\Omega_c h^2 = 0.118 \pm 0.001$, $H_0 = 68.22 \pm 0.36\,\mathrm{km\,s^{-1}\,Mpc^{-1}}$), $\Omega_{\mathrm{DM}} = 3/11$ and $\Omega_b = 1/22$ each lie within $2\sigma$ of $\omega/h^2$, the error carried to first order with the inputs taken as independent.
- **P4.** P21's $w = -1$ exactly, against DESI DR2's preference for evolving dark energy: **P4a**, P21's own falsifier, no combination reaches $5\sigma$; **P4b**, the conventional line of evidence, no combination reaches $3\sigma$.

## The matter share

| Dataset | $\Omega_m$ | $7/22$ from it |
|---|---|---|
| Planck 2018 | $0.3153 \pm 0.0073$ | $0.4\sigma$ |
| P-ACT (CMB alone) | $0.312 \pm 0.007$ | $0.9\sigma$ |
| DESI DR2 + CMB | $0.3027 \pm 0.0036$ | $4.3\sigma$ |
| P-ACT-LB2 (reported) | $0.3003 \pm 0.0035$ | $5.1\sigma$ |

**P1 holds on the CMB and fails with DESI.** The microwave background alone, from either telescope, puts the matter density where the partition does. Adding DESI's acoustic scale halves the error and moves the value down, and the partition's $7/22$ is then more than four standard deviations high `empirical-result`. The direction is DESI's: its BAO alone prefer a lower matter density, $0.2975 \pm 0.0086$, and in $\Lambda$CDM the CMB and DESI already disagree mildly, at $2.3\sigma$ [@desi2025dr2]. That tension is not the programme's to resolve, but the verdict depends on it: if the BAO-CMB discrepancy is a systematic error, the matter share may recover; if it is the first sign of dark energy that evolves, the background in which $7/22$ is compared is not $\Lambda$CDM at all.

## The dark-energy share

**P2 fails on every dataset.** In a flat universe $1 - \Omega_m$ is $0.688 \pm 0.007$ for P-ACT and $0.6973 \pm 0.0036$ for DESI with the CMB; $7/11$ is $7.4\sigma$ and $16.9\sigma$ below them. Against Planck it was already $6.6\sigma$ `empirical-result`. P21 has always presented $7/11$ as a leading-order term with an open correction of about seven per cent, and the book read it so in the previous chapter. The newer data sharpen the point: the correction is not a refinement but the whole of the agreement, and without it the compact-sector count does not describe the sky.

The two results together say something the partition's arithmetic hides. Because $7/11 + 7/22 = 21/22$, no flat dataset can agree with both the dark-energy share and the matter share unless its error is larger than about $0.011$; every dataset here has a smaller one. The partition as stated cannot fit a flat universe at this precision. The flat reading $15/22$ fits the CMB-only matter share, and with DESI it fails with the matter share.

## The dark sector's split

P3 asks the partition's finer question: not the total matter, but its division into dark matter and baryons. Planck quotes no error for the dark-matter fraction alone, so the programme's comparisons until now borrowed $\Omega_m$'s, $0.0073$, and found $3/11$ within $1.1\sigma$ of $0.2645$. ACT's abstract quotes the physical densities themselves, from which the fractions follow as $\omega/h^2$ with $h = H_0/100$.

| Fraction | From P-ACT-LB | Error, first order | Partition | Distance |
|---|---|---|---|---|
| $\Omega_c = \omega_c/h^2$ | $0.2535$ | $0.0034$ | $3/11 \approx 0.2727$ | $5.6\sigma$ |
| $\Omega_b = \omega_b/h^2$ | $0.0486$ | $0.0006$ | $1/22 \approx 0.0455$ | $5.6\sigma$ |

**P3 fails, for both.** The dark-matter fraction is too high and the baryon fraction too low, each by more than five standard deviations `empirical-result`. The first-order error treats $\omega_c$ and $H_0$ as independent, and in a CMB fit they are not. As a check on that error, not registered, take instead the same combination's own error on the total matter density, $0.005$: half as large again as the first-order one, and a fair guide to the dark-matter fraction's, since the baryons are measured far more precisely than the total. With it, $3/11$ is still more than $3.5\sigma$ from $\Omega_c$ `empirical-result`. The earlier agreement within about one standard deviation came from the borrowed error, not from the data.

## The equation of state

P21 says the dark energy is a classical condensate in its regulated vacuum with $w = p/\rho = -1$ exactly: a cosmological constant. Its stated falsifier is a detection of $w \neq -1$ at five standard deviations. DESI's second release, fitted with an equation of state that may change with time, $w(a) = w_0 + w_a(1-a)$, prefers $w_0 > -1$ and $w_a < 0$ over a constant:

| Combination | Preference over $\Lambda$CDM |
|---|---|
| DESI DR2 BAO + CMB | $3.1\sigma$ |
| + Pantheon+ supernovae | $2.8\sigma$ |
| + Union3 supernovae | $3.8\sigma$ |
| + DESY5 supernovae | $4.2\sigma$ |

**P4a holds; P4b fails.** No combination reaches P21's five standard deviations, so the paper's own falsifier is not met `empirical-result`. Three of the four cross three, the line at which a physicist begins to call a result evidence `empirical-result`. A constant $\Lambda$ is the default of cosmology, not a speciality of the programme, so this verdict is shared with $\Lambda$CDM: if DESI's preference grows to five standard deviations with the next release, P21's condensate falls with the cosmological constant. That is what rigidity buys. Unlike a model with a free $w(z)$, the programme cannot absorb the result.

## Yukawa's range: a check

The book's thesis is that the response grammar is physics' Green's function. The cleanest place to see the claim do work outside cosmology is the static master equation with a mass, $(-\nabla^2 + m^2)G = \delta$, whose Green's function in three dimensions is Yukawa's $e^{-mr}/r$ [@yukawa1935interaction]. Lean computes its first and second derivatives and proves that off the origin it solves the radial equation

$$G'' + \frac{2}{r}G' = m^2 G,$$

and that its exponential falls by a factor $e$ over the distance $1/m$: the force's range `kernel-verified`. With the charged pion's mass, $139.57039\,\mathrm{MeV}$, and $\hbar c = 197.3269804\,\mathrm{MeV\,fm}$ [@pdg2024], the range $\hbar c/m_\pi c^2$ is $1.41\,\mathrm{fm}$, the reach of the nuclear force `sourced`. This is a check, not a test. Yukawa wrote the form to fit that range, so it cannot fail. It is included because it shows what the grammar is for: the same propagator with a different mass is a different force, and the mass is read off from the range. That is the sense in which the programme's propagator is one form at every scale, the form fixed and the level's operator its own, as the geophysics book found for the crust.

## What the sky says

The partition's matter share agrees with the microwave background, from Planck and from ACT, and fails once DESI's acoustic scale is added; its dark-energy share fails everywhere, and its split of the matter into dark matter and baryons fails when the split is measured with its own errors. Its equation of state survives the paper's own falsifier but not the line of evidence, in company with the cosmological constant itself. None of the verdicts depends on prose: each is a theorem about the published numbers, and a reader who doubts one can change a number in `TTLib.Observations.Cosmology` and watch the proof break.

The honest summary for a physicist is short. As stated, the eleven's partition does not describe the present-day universe at the precision now available. The correction that P21 and P22 leave open, a geometry of the compact dimensions that moves the simple counts, is not a detail but the whole remaining burden. Until it is computed with a sign and a size, the fractions are the programme's most memorable numbers and its least supported.

## Ledger

| Claim | Label | Source |
|---|---|---|
| Off the origin $e^{-mr}/r$ solves $G'' + (2/r)G' = m^2 G$ and falls by $e$ over $1/m$. | `kernel-verified` | `SkyJudge.lean` |
| With the charged pion's mass the range is $1.41\,\mathrm{fm}$. | `sourced` | PDG 2024; `SkyJudge.lean` |
| P1: $7/22$ lies within $2\sigma$ of P-ACT's $\Omega_m$; it misses DESI DR2 + CMB ($4.3\sigma$). | `empirical-result` | ACT DR6, DESI DR2; `SkyJudge.lean` |
| P2: $7/11$ misses $1 - \Omega_m$ in every dataset ($7\sigma$ and more). | `empirical-result` | ACT DR6, DESI DR2; `SkyJudge.lean` |
| P3: $3/11$ and $1/22$ each miss P-ACT-LB's fractions by more than $5.5\sigma$ ($3.5\sigma$ with $\Omega_m$'s error). | `empirical-result` | ACT DR6; `SkyJudge.lean` |
| P4: $w = -1$ survives P21's $5\sigma$ falsifier; three of four DESI DR2 combinations pass $3\sigma$. | `empirical-result` | DESI DR2; `SkyJudge.lean` |

# The Zoom: Is the Ladder Geometric?

The zoomable field is the programme's boldest structural claim in physics. One field is read at every scale, and a single operator, the Zoom, carries it from one level to the next. P21 states the operator as a law, not a picture: the wavenumber at step $\sigma$ is

$$k(\sigma) = \frac{k_P}{\Lambda_Z^{\sigma}},\qquad \Lambda_Z = 10^{3.047},$$

so that {{Val steps | form=word}} steps carry the Planck wavenumber $k_P$ down to the Hubble wavenumber $H_0/c$, {{Val decades | form=word}} decades. The geometric flow behind it is kernel-checked in the programme's Lean as a statement about these functions (`geometricFlow_waveEquation`) `kernel-verified`. Whether the world's levels sit on it is a different question, and the programme has the data to ask it: TTLib holds each level of the dial with its own length, translated once from the level registry and checked against it on every build (`TTLib.Levels.extents`). This chapter holds the zoom to the dial. The test was registered before its verdicts were computed (ISS-176, commit `86f8f543`), and it is decided in Lean (`TTLib.Books.Physics.ZoomJudge`).

## What the law predicts

If every step is the same factor, the level at step $\sigma$ has length $\ell_P\,\Lambda_Z^{\sigma}$, or in decades

$$\log_{10} L(\sigma) = -34.79 + 3.0465\,\sigma,$$

a straight line on a logarithmic axis, from the Planck length at the quantum foam to the Hubble length at the top. Three things were registered. **Z1**: every level's length lies within two decades of the line, which allows half a step and the rounding of lengths recorded as powers of ten. **Z2**: the least-squares slope of the levels' log lengths against their step lies within ten per cent of 3.0465. **Z3**, the weakest: at least two thirds of the levels, fourteen of twenty-one, lie within the two decades.

One property of the line has to be stated before any data are read, because it limits what agreement could mean. A ladder of twenty equal steps between fixed ends has its step fixed by the ends; Lean proves the one line of algebra (`cForced`) `kernel-verified`. With the Planck length and the Hubble length given, the step carries no information beyond $H_0$, as P21 itself says. The first and last levels therefore lie on the line by construction. The test is in the middle.

## What the dial says

| Level | Step | Its length | The line | Off by |
|---|---|---|---|---|
| Quantum foam | {{Level quantum-foam}} | $10^{-35}$ m | $10^{-34.8}$ | on it |
| String boundary | {{Level string-boundary}} | $10^{-32}$ m | $10^{-31.7}$ | on it |
| Nuclear | {{Level nuclear}} | $10^{-15}$ m | $10^{-28.7}$ | 13.7 decades |
| Atomic | {{Level atomic}} | $10^{-10}$ m | $10^{-25.7}$ | 15.7 decades |
| Whole brain | {{Level whole-brain-cemi}} | $10^{-1}$ m | $10^{-16.5}$ | 15.5 decades |
| Planetary | {{Level planetary}} | $10^{6}$ m | $10^{-1.3}$ | 7.3 decades |
| Compact object | {{Level compact-object}} | $10^{3}$–$10^{10}$ m | $10^{7.9}$ | inside its range |
| Galactic disc | {{Level galactic-disc}} | $10^{20}$ m | $10^{10.9}$ | 9.1 decades |
| Observable universe | {{Level observable-universe}} | $10^{26}$ m | $10^{23.1}$ | 2.9 decades |
| Cosmic web | {{Level cosmic-web}} | $10^{26}$ m | $10^{26.1}$ | on it |

**Z1 fails**, by a wide margin: the atomic level lies 15.7 decades from the line. **Z3 fails**: four levels of twenty-one lie within two decades, the two ends that are on it by construction, the string boundary one step from the first, and the compact objects, whose recorded range spans seven decades `kernel-verified`. **Z2 fails narrowly.** The dial's lengths do rise with its step, at $1038/385 \approx 2.70$ decades per step, 11.5 per cent below the zoom's 3.05 `kernel-verified`. (The figures were $2073/770$ and 11.6 per cent until 15 December, when the cosmos book's check found the orbital and stellar levels' lengths inconsistent with their own physics and they were corrected; the verdicts did not change.) The average climb is close to the law's; the climb itself is not even.

The shape of the failure is the finding. Between the string boundary and the nucleus the dial jumps seventeen decades in one step; from the nucleus to the stars it climbs twenty-six decades in eleven steps, about two and a half each; and the compact objects, a branch beside the stars, step back down. A geometric ladder has none of these features. The dial is a list of the places where physics has found structure, and physics has found it unevenly. Between $10^{-32}$ and $10^{-15}$ metres, the range particle physicists call the desert, nothing is known to live at all.

## Why physics' scales are not a ladder

The reason is old and well understood. A physical scale is not a power of a fixed ratio; it is a combination of constants with a coupling in it. The atom's size is the Bohr radius,

$$a_0 = \frac{\hbar c}{m_e c^2\,\alpha} \approx 5.29\times10^{-11}\,\mathrm{m},$$

which Lean computes from the CODATA constants as 52,917 femtometres (`cBohr`) `kernel-verified`. It is set by the electron's mass and by the fine-structure constant, $1/137$: a weaker electromagnetic coupling would make atoms larger in proportion. The nucleus is set by the strong interaction's scale, about a femtometre, where its coupling becomes large; a star by the balance of gravity, the weakest coupling of all, against pressure. The levels' separations are ratios of couplings and masses, and those ratios are not powers of one number. Renormalisation explains why each level can be described on its own terms, with its own effective variables [@wilson1971rg]; it does not predict that the levels are evenly spaced, and in the world they are not.

This matters for the programme in two ways. First, the zoom as stated is a statement about functions, true in Lean and false as a description of the dial: the geometric flow is a kernel-checked theorem about $k(\sigma)$, and the dial's lengths refute the reading of $\sigma$ as the world's levels. Second, the repair is clear, and it is physics' own. A zoom with a step that depends on the level, $\Lambda_Z(\sigma)$, is a flow with a beta function: what moves the field from one level to the next is the running of the couplings that set each level's scale. That is a much larger claim to compute and a much better one to make. It also changes P21's arithmetic. If the steps are not equal, the cosmic wavenumber does not follow from $k_P$ and a count of steps, and it was in any case an input, $H_0$, by the algebra above.

## What survives

The dial's span survives. Its two ends are the Planck length and the Hubble length, {{Val decades | form=word}} decades apart, and the programme's levels fill the span in order, but for the compact objects' branch, rising on average at a rate within twelve per cent of the zoom's. The response grammar survives too: each level, as the geophysics book found for the crust and the previous chapter for the nucleus, has a propagator of the same form with its own operator and its own mass. What does not survive is the single ratio. The zoom is a ladder with rungs where physics put them, not where a step size would.

## Ledger

| Claim | Label | Source |
|---|---|---|
| Twenty equal steps between fixed ends have their step fixed by the ends: $\Lambda_Z$ carries nothing beyond $H_0$. | `kernel-verified` | `ZoomJudge.lean` |
| Z1, Z3 fail: four of the dial's levels lie within two decades of the zoom ladder; the atomic level 15.7 decades from it. | `kernel-verified` | `TTLib.Levels`; `ZoomJudge.lean` |
| Z2 fails narrowly: the dial's log lengths rise at 2.70 decades per step, 11.5 per cent below 3.05. | `kernel-verified` | `TTLib.Levels`; `ZoomJudge.lean` |
| The Bohr radius $\hbar c/(m_e c^2 \alpha)$ is $5.29\times10^{-11}$ m: a scale set by a coupling. | `kernel-verified` | CODATA 2018; `ZoomJudge.lean` |

# The Zoom Physics Already Has: The Running of $\alpha$

The Zoom chapter ended on a repair. Equal steps from the Planck length to the Hubble length are refuted by the dial's own lengths; what moves the description of nature from one level to the next, in physics as it is, is a flow whose step depends on the level, written as a beta function. This chapter shows that flow in its best-measured case, because it is the clearest picture of what the programme's zoom would have to become.

## A coupling that runs

The fine-structure constant, $\alpha \approx 1/137$, is the strength of the electromagnetic interaction measured at long distances, where an electron is seen from far away. Seen from closer, at higher energy, it is stronger. The vacuum around a charge is filled with virtual pairs of charged particles that partly screen it, and a probe that comes closer sees less of the screen. Quantum electrodynamics computes how $\alpha$ changes with the energy scale $\mu$ of the probe. At one loop,

$$\frac{d\alpha}{d\ln\mu} = b\,\alpha^2,\qquad b = \frac{2}{3\pi}\sum_f N_f Q_f^2,$$

where the sum runs over the charged particles lighter than $\mu$, each with its charge $Q_f$ and its number of colours $N_f$. The solution is

$$\frac{1}{\alpha(\mu)} = \frac{1}{\alpha(\mu_0)} - b \ln\frac{\mu}{\mu_0},$$

and Lean proves that it solves the flow (`TTLib.Books.Physics.Running`, `cFlow`) `kernel-verified`. The inverse coupling falls linearly in the logarithm of the scale, a straight line on the same kind of axis the dial uses. But the slope $b$ is not fixed: it counts the particles lighter than the scale, so it changes each time the scale passes a particle's mass. The line is a broken line, with a kink at each threshold.

## The measured flow

At long distances $1/\alpha = 137.036$; at the mass of the Z boson, 91 GeV, it is 127.951 [@pdg2024]. The three charged leptons account for a computable part of the fall. Between its own mass and the Z each lepton adds $2/(3\pi)$ to the slope, so their leading-logarithm share is $(2/3\pi)\ln\big(M_Z^3/(m_e m_\mu m_\tau)\big)$. With the masses from the Particle Data Group, Lean bounds it between 4.7 and 4.9 (`cLeptons`) `kernel-verified`: about half of the fall of 9.1. The other half comes from the quarks, whose contribution at low energy cannot be computed in perturbation theory because the strong force binds them into hadrons there. It is measured instead, from the rate at which electrons and positrons annihilate into hadrons, and fed into the same flow. The running of $\alpha$ is a calculation where the physics is simple and a measurement where it is not.

## What the programme's zoom would need

Set beside the Zoom chapter's ladder, the running of $\alpha$ shows three things a physical zoom has and an equal-step one lacks.

1. **Steps set by content.** The slope changes at each particle's mass. The levels where something switches on are where the flow bends, and between them it is straight. The dial's uneven spacing, seventeen decades with nothing in one step and two and a half decades a step from the nucleus to the stars, is what such a flow looks like when read as a list of levels.
2. **Logarithms, not powers.** The coupling changes by a fixed amount per decade of scale, not by a fixed factor per level. A zoom built on the flow would step in the logarithm of the scale with a slope that depends on the level.
3. **Measurement where computation stops.** Where the theory is strongly coupled, as the quarks are at low energy, the flow is fed with data. A programme that wants a zoom across the levels of the body or of society would need the same: a computed flow where the level's own theory allows one, and measured input where it does not.

None of this is new physics; that is the point. The programme's zoom, as written, is a single ratio; physics' zoom is a flow with a beta function, and its steps are set by what lives at each level. The chapter "The Grammar, Checked" asks what it would take to move the programme's zoom from the first to the second.

## Ledger

| Claim | Label | Source |
|---|---|---|
| The one-loop running $\alpha(L) = 1/(1/\alpha_0 - bL)$ solves $d\alpha/dL = b\alpha^2$: the inverse coupling falls linearly in the log of the scale, its slope set by the charged particles lighter than the scale. | `kernel-verified` | `Running.lean` |
| The charged leptons' leading-log share of $1/\alpha$'s fall to the Z lies between 4.7 and 4.9, about half of it. | `kernel-verified` | PDG; `Running.lean` |

# Memory Near a Transition: Critical Slowing Down

The programme's memory time has a formula. The cheatsheet and P14 write it as $\tau_m = 1/(kv)$: the field's mass $k$, its speed $v$, and the time over which a disturbance is remembered, all in one line. The chapter "Green Functions and Memory" asked what a memory kernel is in physics. This chapter asks when the formula is right, and finds that it is right in one case and that the general case is more interesting: near a transition, memory lengthens as the square of the distance over which the field is correlated. That is critical slowing down, one of the best-established phenomena in physics, and the programme's own equation contains it once the equation is allowed to forget.

## The equation that forgets

The master equation as first written, the Klein–Gordon form, does not forget. Sherlock's reading of the cheatsheet proved that its modes ring for ever, that the memory kernel $e^{-t/\tau_m}$ is not one of its solutions, and that the kernel is instead the field's correlation in imaginary time: right as a Euclidean statement, wrong as a real-time memory (`Fishing.KleinGordon`) `kernel-verified`. Real memory needs damping. On 9 December the author decided that both readings stand: the Euclidean one for the field theory, the damped one for the body's real-time memory. A mode at rest of the damped equation obeys

$$\ddot x + \gamma\,\dot x + m^2 x = 0,\qquad m = kv,$$

the equation of every damped oscillator in physics. Its behaviour has three regimes, set by the damping $\gamma$ against twice the mass.

**Underdamped** ($m > \gamma/2$), the mode rings inside a decaying envelope $e^{-\gamma t/2}$, and the memory time is $2/\gamma$ whatever the mass: the damping alone decides how long the system remembers (`Fishing.KleinGordon.damped_envelope`) `kernel-verified`.

**Critically damped** ($m = \gamma/2$), the mode decays without ringing as fast as it can, at rate $m$. Lean proves that here the slow rate equals the mass exactly (`TTLib.Books.Physics.Slowing`, `cCritical`), so the memory time is $1/m = 1/(kv)$: the cheatsheet's formula `kernel-verified`. The formula is therefore not a law of the field but a property of one boundary between two regimes.

**Overdamped** ($m < \gamma/2$), the mode creeps back without ringing, and its slow part decays at

$$r = \frac{\gamma}{2} - \sqrt{\frac{\gamma^2}{4} - m^2},$$

a root of the characteristic polynomial $r^2 - \gamma r + m^2$ (`cRoot`) `kernel-verified`. Lean bounds it: $m^2/\gamma \le r \le 2m^2/\gamma$, so the memory time $1/r$ lies between $\gamma/(2m^2)$ and $\gamma/m^2$ (`cBounds`) `kernel-verified`. In this regime the memory time grows as the mass falls, and grows fast.

## Critical slowing down

A field's mass is the inverse of its correlation length, $\xi = 1/k$: a heavy field forgets its neighbours within a short distance, a light one is correlated far. In statistical physics the mass is the distance from a critical point. As a system approaches a continuous transition, its correlation length diverges and its mass vanishes. Lean proves what the damped master equation then does to memory: as $m \to 0$,

$$\frac{r}{m^2} \to \frac{1}{\gamma},\qquad\text{so}\qquad \tau = \frac{1}{r} \approx \frac{\gamma}{m^2} = \frac{\gamma\,\xi^2}{v^2}$$

(`cSlowing`) `kernel-verified`. The memory time grows as the square of the correlation length. Physicists write this $\tau \propto \xi^z$ and call $z$ the dynamic exponent; the damped master equation has $z = 2$. That is van Hove's value, the mean-field dynamic exponent of a non-conserved order parameter, model A in Hohenberg and Halperin's classification [@hohenberg1977dynamic]. The programme's damped field is, near its transitions, a mean-field model A.

The identification is exact and it is a constraint. Fluctuations correct mean-field exponents, and in three dimensions model A's dynamic exponent is close to, but above, two. Systems whose order parameter is conserved, a binary alloy separating by diffusion, are model B, with $z = 4$ in mean field; fluids, whose order parameter couples to flow, are model H. A level of the programme that claims the damped master equation must therefore also claim the dynamics of model A at that level's transitions, and the claim can be wrong: if a level's order parameter is conserved, or coupled to a flow, its memory slows down differently `derived-under-assumptions`.

## Why this matters beyond physics

Critical slowing down is the physical basis of the early-warning signals studied across ecology, climate and medicine [@scheffer2009early]. A system approaching a tipping point recovers more slowly from small perturbations, so its fluctuations become more autocorrelated and larger before the transition. The programme speaks often of thresholds: the consciousness threshold, the trauma basin, the phase transition above $\kappa_c$ that P15 described and its Lean refuted. The damped master equation gives those words a measurable consequence. If a person's affective state is a damped field near a threshold, its memory time should lengthen, its autocorrelation rise, before the threshold is crossed, as the square of the field's correlation length `open-hypothesis`. That is a prediction for the clinical and psychiatric books to register against time-series data, not a result of this one. It is the kind of prediction a physics of response should make: not that experience is a field, but that if it is modelled as this field, a named quantity must change in a named way before a named event.

The chapter's lesson for the programme is a small correction with a large consequence. $\tau_m = 1/(kv)$ holds at critical damping and nowhere else. In general the memory time depends on the damping, and near a transition it depends on the distance to the transition, squared. The formula should be written as the special case it is, and the general one used where thresholds are claimed.

## Ledger

| Claim | Label | Source |
|---|---|---|
| Overdamped, the slow rate $r = \gamma/2 - \sqrt{\gamma^2/4 - m^2}$ is a root of $r^2 - \gamma r + m^2$. | `kernel-verified` | `Slowing.lean` |
| Overdamped, the memory time $1/r$ lies between $\gamma/(2m^2)$ and $\gamma/m^2$. | `kernel-verified` | `Slowing.lean` |
| At critical damping the memory time is $1/(kv)$: the cheatsheet's $\tau_m$ is this special case. | `kernel-verified` | `Slowing.lean` |
| As the mass vanishes, $r/m^2 \to 1/\gamma$: memory time $\propto \xi^2$, dynamic exponent $z = 2$ (mean-field model A). | `kernel-verified` | `Slowing.lean`; Hohenberg and Halperin |

# The Interacting Field at Its Critical Coupling

The programme's field theory has a boundary, and the book has located it paper by paper. P14 imports a theorem: the Gaussian free field of every positive mass satisfies the five Osterwalder–Schrader axioms, from which a relativistic quantum field theory can be reconstructed [@osterwalder1973]. The programme's free field inherits them only through an identification, the master equation's propagator with the free field's covariance, which the Lean model keeps as an explicit assumption: kernel-verified in that context, not outright `derived-under-assumptions`. P15 then couples the modes through the Hopfield matrix and asks what survives. For a single component the coupling is quadratic, and its effect is a shift of the mass,

$$k_{\mathrm{eff}}^2 = k^2 - \kappa W,$$

so below the critical coupling $\kappa_c = k^2/W$ the interacting field is a free field with a smaller mass, and the axioms follow from P14's, again in a context: that the interacting measure is that free field (`TTLib.Papers.P15`, `Reduction`) `derived-under-assumptions`. Above $\kappa_c$ the squared mass is negative and the action has no minimum; P15's claim that the field there "settles into an attractor" is refuted in its Lean model, because there is nothing to settle into `kernel-verified`.

This chapter looks at the critical coupling itself, where the two regimes meet. It is the place the programme cares about most: its thresholds, its trauma basin, its phase transition all live there. It is also, as the proofs show, exactly where its proofs stop.

## The approach to the critical coupling

The squared mass closes linearly in the distance to the critical coupling,

$$k^2 - \kappa W = W(\kappa_c - \kappa),$$

which Lean proves (`TTLib.Books.Physics.Critical`, `cGap`) `kernel-verified`. The correlation length, $\xi = 1/k_{\mathrm{eff}}$, therefore grows as $(\kappa_c - \kappa)^{-1/2}$: the correlation-length exponent is $\nu = 1/2$, the mean-field value. The previous chapter showed that the damped field's memory time grows as the square of the correlation length. Joined, the two give the memory time's divergence at the critical coupling, and Lean proves it directly: with damping $\gamma$ and speed $v$,

$$\lim_{\kappa\to\kappa_c^-} (\kappa_c - \kappa)\,\tau(\kappa) = \frac{\gamma}{W v^2},$$

so the memory time diverges as $(\kappa_c - \kappa)^{-1}$ (`cMemory`) `kernel-verified`. In the language of critical phenomena, $z\nu = 2 \cdot \tfrac12 = 1$. As the coupling approaches its critical value, the field remembers longer without bound, and it does so at a rate fixed by three named quantities: the damping, the coupling's strength and the field's speed.

## Where the proofs stop

The free-field theorem that P14 imports holds for every positive mass. Its Lean statement carries the hypothesis as an instance, $0 < k_{\mathrm{eff}}$, and P15's reduction passes it on. At $\kappa_c$ the hypothesis fails: the mass is zero, the exponential clustering that the fifth axiom describes has rate zero, and the correlation length is infinite. Nothing in the programme's proof surface speaks about the field at its critical coupling or beyond it. This is not a gap in the proofs. It is their content: the reduction says that below threshold the interacting field is a free field in disguise, and a free field has no threshold behaviour except the approach to it computed above `derived-under-assumptions`.

So the programme's field theory, as proved, contains the approach to a transition and not the transition. To go further it needs a term that the single-component model lacks. Above $\kappa_c$ the quadratic action is unbounded below; physics stabilises it with a quartic term, $\lambda\phi^4$, and then the critical point is that of the $\phi^4$ theory. That changes the exponents. Mean-field values hold above four dimensions; in three, fluctuations move them to the Wilson–Fisher fixed point, with a correlation-length exponent near 0.63, not one half [@wilson1971rg]. And it changes the mathematics. The $\phi^4$ theory has been constructed rigorously, satisfying the Osterwalder–Schrader axioms, in two and three Euclidean dimensions [@glimm1987quantum]; in four it is trivial at its critical point, its scaling limit a free field [@aizenman2021marginal]. P15's ultraviolet and infinite-volume obligations are therefore not open problems of a new kind. They are the constructive field theory programme itself, solved below four dimensions and closed, negatively, at four.

## What this means for the programme

Three consequences follow, each sharper than the paper's own statement.

First, the programme's thresholds are, in its proved form, mean-field thresholds. The exponents $\nu = 1/2$ and $z = 2$ are what the equation gives; a level whose measured transitions show other exponents is not described by this equation without fluctuations or a quartic term `derived-under-assumptions`.

Second, the regime the programme calls the trauma basin requires the quartic term. Without it there is no basin, only an instability; with it there are two minima for a single component, and the basin is the broken-symmetry phase of $\phi^4$. That is a well-defined model with known physics: domain walls, hysteresis, nucleation. Its use for trauma is a modelling hypothesis, and it is a better one than a quadratic action can support `open-hypothesis`.

Third, the critical point is where the programme's measurable predictions are strongest. The memory time's divergence as $(\kappa_c - \kappa)^{-1}$ is a prediction about time series: as a system approaches its threshold, its recovery from small perturbations slows in proportion to the inverse distance. This is the early-warning signal of the previous chapter with its exponent named. It is the natural test for the clinical books, and for this one a reason to say plainly that the interesting physics is at the boundary of what has been proved.

## Ledger

| Claim | Label | Source |
|---|---|---|
| Below $\kappa_c$ the squared mass closes linearly, $k^2 - \kappa W = W(\kappa_c - \kappa)$: $\xi \propto (\kappa_c - \kappa)^{-1/2}$. | `kernel-verified` | `Critical.lean` |
| With damping, $(\kappa_c - \kappa)\,\tau \to \gamma/(Wv^2)$: the memory time diverges as $(\kappa_c - \kappa)^{-1}$. | `kernel-verified` | `Critical.lean` |

# What G₂ Says About the Coupling Matrix

The $G_2$ paper offers the programme's cleanest bridge between its eight emotional mechanisms and the seven compact dimensions: write the BRECVEMA coupling matrix as a symmetric ideal plus a remainder,

$$W_8 = \tfrac{6}{5} I_8 + \delta W,\qquad \operatorname{tr}\delta W = 0,$$

call the ideal $G_2$-invariant and the remainder $G_2$-breaking, and measure the breaking: $\|\delta W\|_F / \|W_8\|_F = 0.484$. The Lean model of the paper checks the split, its uniqueness and its norms exactly `kernel-verified`. It also records what fails: the holonomy axiom's hypotheses (a traceless matrix) do not hold for the model's own matrix, whose trace is $48/5$, and the claim that each coupling "relaxes toward 6/5" mistakes the ideal's diagonal for its couplings (`TTLib.Papers.P24`). This chapter asks the question the paper leaves to Lie theory: what does $G_2$ add?

## The invariant part, computed

$G_2$ is the automorphism group of the octonions. It fixes the real unit and acts on the seven imaginary units, so under $G_2$ the eight-dimensional space splits as $\mathbb{R}^1 \oplus \mathbb{R}^7$. By Schur's lemma, which the paper states, a $G_2$-invariant matrix is a combination $\lambda_0 P_0 + \lambda_1 P_1$ of the projections onto the two pieces. That gives an invariant family with two parameters, not one, so the paper's $\tfrac65 I_8$ is a special case, $\lambda_0 = \lambda_1$, and the question is whether the special case is the right one.

The closest invariant matrix to $W_8$ has $\lambda_0 = e^\top W_8 e$, the matrix's entry along the real unit $e$, and $\lambda_1 = (\operatorname{tr} W_8 - e^\top W_8 e)/7$, the average over the other seven. The paper does not say which mechanism is the real unit. It does not need to: every diagonal entry of $W_8$ is $6/5$, so whichever mechanism is chosen, both coefficients are $6/5$ (`TTLib.Books.Physics.G2Reading`, `cSplit`) `kernel-verified`. The paper's ideal is the $G_2$-invariant part, and its split is right.

## What the breaking measures

The same fact has a second consequence, and it is the more important one. Because the diagonal is constant, subtracting $\tfrac65 I_8$ removes the diagonal and nothing else: $\delta W$ is exactly the off-diagonal part of $W_8$, zero on the diagonal and equal to $W_8$ off it (`cOffDiagonal`) `kernel-verified`. The 48.4 per cent "symmetry broken" is the share of the matrix's norm carried by the couplings between mechanisms. It would be the same number with $G_2$ replaced by the full orthogonal group $O(8)$, or by no group at all: any matrix with a constant diagonal splits this way, and the size of the remainder says only how strongly its components are coupled.

So the $G_2$ language adds nothing to this number. It does not make it wrong: the arithmetic is exact, and the invariant part is what the paper says it is. But the bridge it promises, between eight mechanisms and seven compact dimensions, is not carried by the decomposition. A matrix with a constant diagonal has the same split under every group that fixes the identity. What would carry it is a reason why one mechanism plays the octonions' real unit and the other seven its imaginary units: a structure in the couplings that $G_2$ preserves and a smaller symmetry would not. The constant diagonal is the one structure the matrix has, and it is the one that every group preserves.

## What would make $G_2$ do work

Three things would turn the language into a claim.

1. **A distinguished mechanism.** If one mechanism's self-coupling differed from the others', $\lambda_0 \ne \lambda_1$, the invariant part would be genuinely $G_2$'s and not $O(8)$'s, and which mechanism it is would be a finding.
2. **The octonion multiplication.** $G_2$ preserves a specific three-form on the seven imaginary units, the octonions' multiplication table. A test of $G_2$ would ask whether the couplings among the seven respect that three-form better than chance: whether the coupled triples are the octonions' associative triples.
3. **Holonomy, honestly.** A $G_2$-holonomy manifold is a seven-dimensional geometry, not an eight-by-eight matrix. The paper's holonomy axiom needs a traceless matrix, which the model's is not. Either the axiom's statement or its use must change.

Each is a computation the programme can do in Lean on its own table. Until one is done, the honest reading of the $G_2$ paper is an exact decomposition of a matrix with a constant diagonal, named after a group that adds no information to it.

## Ledger

| Claim | Label | Source |
|---|---|---|
| Whichever mechanism is the real unit, the closest $G_2$-invariant matrix to $W_8$ is $\tfrac65 I_8$: the paper's split is right. | `kernel-verified` | `G2Reading.lean`; G2 paper |
| $\delta W$ is exactly $W_8$'s off-diagonal part: its 48.4 per cent is the couplings' share of the norm, under any group. | `kernel-verified` | `G2Reading.lean`; G2 paper |

# The Quantum Contrast, Re-run

The quantum paper's headline is a contrast. Across three barrier strengths, low-noise classical Langevin dynamics reached the Awe basin in none of its runs, while an exact eight-qubit transverse-field anneal reached "Awe-dominant" occupancy of about 0.41 every time. The paper reads this as a reachability effect: quantum dynamics reaches a basin that cold classical dynamics cannot. A stress test in October, reusing the paper's own code, already narrowed the reading: the anneal starts in the uniform superposition, which has Awe-dominant probability 0.25 before anything happens; it is a fast sweep, of total time 1; the Awe state itself ends with probability below 0.01; and simulated annealing, the obvious classical rival, was not part of the comparison. The paper now states all of this in its limitations, and its Lean model records it (`TTLib.Papers.P2`) `simulated`.

This chapter asks the remaining question, the one a physicist would ask first: is the comparison like with like? It was registered before anything was run (ISS-176, commit `57033f60`), uses the paper's code unchanged but for the starting state and the anneal's duration (`books/T-Theory/physics/q_contrast.py`), and is decided in Lean (`TTLib.Books.Physics.Landscape`, `QuantumJudge`).

## Two different starts

The two runs do not begin in the same place. The classical runs start in the Fear state, inside the Fear basin, and must cross the barrier to count. The quantum run starts in the uniform superposition over all 256 states, which is outside every basin and partly inside Awe's already. Lean counts it exactly: 64 of the 256 states have Awe on and Fear off, so the quantum criterion, an Awe-dominant probability of at least 0.2, is met by the starting state, at $64/256 = 1/4$ (`cStart`) `kernel-verified`.

The fair classical counterpart of the uniform superposition is the state one gets by measuring it: a uniformly random bitstring. **Q1** asked whether the contrast survives that start: whether cold classical runs from a random bitstring still reach Awe in fewer than a fifth of cases. It does not. From a random start, 46 of 64 runs reach Awe; from the Fear state, as the paper found, none do `simulated`. The contrast was between two starting points, not between two kinds of dynamics. Cold classical dynamics cannot leave the Fear basin; started elsewhere, it mostly finds Awe on its own.

## The landscape, exactly

The script says that Awe is the global minimum. Lean enumerates all 256 states and finds otherwise. The lowest energy, $-2.3$, is held by 24 states, every one of them with Awe and Grief on and Fear off: the Awe–Grief coupling of 0.3 lowers the energy when Grief joins, and the modes with no bias and no coupling (or only a mutual one, as Language and Preverbal have) can take either value at no cost. The Awe state alone sits at $-2.0$, and Fear's at $-1.0$ (`cGround`) `kernel-verified`. The "Awe basin" is a 24-fold degenerate ground space, and the Awe state is not in it. That is why its probability ends near zero however the anneal is run.

The degeneracy also explains a number the paper reads as physics. Its spectral gap narrows to about 0.009 late in the anneal, at $s \approx 0.999$, which the paper calls "the tunnelling bottleneck". But at $s = 1$ the Hamiltonian is the classical energy, whose lowest level is 24-fold degenerate, so the gap between the two lowest levels must close to zero there whatever the barrier. A gap of 0.009 just before the end is the degeneracy opening up, not a barrier being tunnelled `derived-under-assumptions`.

## A slower anneal

**Q2** ran the same anneal for longer. At the paper's total time, 1, the final probability of the ground space is 0.17, well below a half: the sweep is far from adiabatic, as registered (Q2a) `simulated`. At total time 100 it is 0.83, short of the registered 0.9 (Q2b fails) `simulated`. But the Awe-dominant probability tells the other half of the story:

| Total time | Ground space | Awe-dominant | Awe state |
|---|---|---|---|
| 1 | 0.17 | 0.41 | 0.007 |
| 10 | 0.46 | 0.88 | 0.014 |
| 100 | 0.83 | 0.9999 | 0.008 |

A slow anneal ends in the Awe basin with certainty; what it does not quite do in time 100 is settle among the 24 near-equal states inside it. The barrier between Fear and Awe is not what slows it. The quantum dynamics does reach Awe, and reliably when given time `simulated`. So, from a random start, does the classical dynamics, most of the time.

## What the experiment shows

Read with matched starts, QUANT-EXP-1 shows three ordinary things, each worth knowing. A landscape with a strong barrier traps cold local dynamics in whichever basin it starts in. A transverse-field anneal, which starts spread over every state, is never trapped, because it never starts in a basin. And a slow anneal finds the lowest basin, as the adiabatic theorem says it must. None of these is a reachability advantage of quantum over classical dynamics: the comparison that showed one compared a trapped start with a spread one.

What would show one is the comparison the paper's own limitations name: the anneal against classical simulated annealing, or against Langevin dynamics from the same spread of starts, at equal cost, on landscapes of growing size. That is the finite-size scaling the chapter "What Would Count as Progress" asked for; the next chapter runs it. Until it is done, the quantum paper's result is a property of its starting states, and the paper says so (its limitations, item 6, corrected with this chapter's numbers).

## Ledger

| Claim | Label | Source |
|---|---|---|
| The anneal's uniform start already has Awe-dominant probability $64/256 = 1/4$, above the 0.2 success line. | `kernel-verified` | `Landscape.lean` |
| The minimum energy $-2.3$ is held by 24 states with Awe and Grief on; the Awe state alone is at $-2.0$. | `kernel-verified` | `Landscape.lean` |
| From a random bitstring, cold classical runs reach Awe in 46 of 64 seeds; from Fear, in none. | `simulated` | `QuantumJudge.lean` |
| At the paper's total time the anneal ends in the ground space with probability 0.17; at 100, in the Awe basin with 0.9999. | `simulated` | `QuantumJudge.lean` |

# QUANT-EXP-1 at Scale

The previous chapter ended on the comparison the quantum paper's own limitations name and do not make: the anneal against classical dynamics started alike, on landscapes of growing size. Eight qubits are one instance; a claim about reachability is a claim about how it scales. This chapter makes that comparison. It was registered before anything was run (ISS-176, commit `c5869f58`) and is decided in Lean (`TTLib.Books.Physics.ScalingJudge`).

## The protocol

The landscapes are random Hopfield instances, the same kind of energy function as the paper's: $n$ modes, couplings drawn uniformly between $-1$ and $1$, biases between 0 and 1, six landscapes at each of $n = 6$, $8$ and $10$. On each, two dynamics are run with the paper's own methods. The anneal starts in the uniform superposition and moves the Hamiltonian from the transverse field to the landscape over a total time of 10; its score $P_Q$ is the final probability of the ground state. The classical runs are the paper's low-noise Langevin dynamics, started from 64 random bitstrings, which is what the anneal's starting state gives when measured; their score $P_C$ is the fraction that end in the ground state. Two predictions were registered. **F1**: the anneal's advantage, the mean of $P_Q - P_C$, is positive at every size and grows from six modes to ten. **F2**: at ten modes the anneal wins on at least half the landscapes.

## What the runs found

| Modes | Anneal, mean $P_Q$ | Classical, mean $P_C$ | Landscapes the anneal wins |
|---|---|---|---|
| 6 | 0.30 | 0.86 | 0 of 6 |
| 8 | 0.31 | 0.68 | 0 of 6 |
| 10 | 0.25 | 0.86 | 0 of 6 |

**F1 fails and F2 fails.** On every one of the eighteen landscapes, the classical runs end in the ground state more often than the anneal, and the anneal's advantage is negative at every size, with no trend towards zero (`cClassical`) `simulated`. A cold, local, classical dynamics started at random finds the lowest basin of a random Hopfield landscape most of the time; an anneal of this duration finds it a third of the time or less.

## What the result means

Two readings must be kept apart. The first is about quantum annealing in general, and this chapter says nothing about it: a longer anneal, a better schedule or a different driver can do much better, and the literature on quantum annealing is a literature about exactly those choices. The second is about the programme's claim, which is specific: that the anneal *reaches basins that cold classical dynamics cannot*. With the two dynamics started alike, at the paper's settings, on landscapes of the paper's kind, the reverse holds at every size tested. The previous chapter found the contrast to belong to the starting states on the paper's own landscape; this one finds that on random landscapes, started alike, classical dynamics is the more reliable of the two.

So the quantum chapter of the programme should be rewritten around what remains true: an exact simulation of a small transverse-field anneal on an affective energy landscape, a teaching instrument for the idea of tunnelling, and no evidence of an advantage. The quantum paper's limitations now say so, with these numbers.

## Ledger

| Claim | Label | Source |
|---|---|---|
| On 18 random landscapes of 6, 8 and 10 modes, cold classical runs from random starts end in the ground state more often than the anneal on every one; its advantage is negative at every size. | `simulated` | `ScalingJudge.lean` |

# Scale Time: One Shape at Every Floor?

The programme's dial runs from the Planck length to the Hubble length, and each level has a response time of its own: a millisecond for a cell, seconds for a body, an hour for the Earth's slowest ringing, billions of years for a galaxy. The application shows it on the dial as "now", the time in which that level answers. In the chats of 1 December the idea was taken one step further. If each floor's response has a common shape $g$, stretched by its own time $\tau$, so that $G_\tau(t) = g(t/\tau)/\tau$, then measured in scale time, $s = t/\tau$, every floor responds identically: slow for us, fast for them. A reviewer reading this book called that idea its golden nugget, the result a physicist would remember. This chapter tests it. The test was registered before anything was computed (ISS-176, commit `7759f5f7`) and is decided in Lean (`TTLib.Books.Physics.ScaleTime`).

## What one shape would mean

Stretching a response in time changes its timescale and nothing else. Every property of the shape that does not depend on the timescale survives the stretch, and so must be the same at every floor if the shape is. The plainest such property is the quality factor $Q$: the frequency of a response divided by the rate at which it fades, or, roughly, how many times it rings before it falls silent. A bell has a high $Q$; a door closing on a damper has a $Q$ below one half and does not ring at all. One shape stretched across the floors means one $Q$ across the floors. That turns an elegant claim into a test that published measurements can decide.

## The floors

The registration took one floor from each regime where the response has been measured and cited, read in each case from the source:

- **Atomic.** Hydrogen's first excited state decays to the ground state at $A = 6.2648 \times 10^8$ per second, emitting at 121.567 nanometres [@nistasd]. Its $Q$ is the light's angular frequency over the decay rate, $2\pi\nu/A$.
- **Nuclear.** Lead-208's giant dipole resonance, the whole nucleus's protons oscillating against its neutrons, sits at 13.5 MeV with a width of 4 MeV [@berman1975giant]. Its $Q$ is the energy over the width.
- **Planetary.** The Earth's gravest football-shaped oscillation, ${}_0S_2$, rings with a period of 54 minutes and $Q = 501.7$, measured on superconducting gravimeters [@roult2006q].
- **Compact object.** A black hole rings down after a merger; for a non-rotating hole the fundamental mode has $M\omega = 0.3737 - 0.0890\,i$, so $Q$ is the real part over twice the imaginary one [@berti2009quasinormal].
- **Cellular.** The passive membrane of a neuron is a resistor and capacitor in parallel [@hodgkin1952quantitative]. It answers a pulse by relaxing, first order, without ringing: $Q$ at most one half.

**S1**, the claim: the floors' $Q$ lie within a factor ten of each other. **S2**, a weaker form for the floors that ring: the four of them within a factor one hundred.

## What the floors say

| Floor | Quality factor |
|---|---|
| Cellular, the passive membrane | at most $1/2$ (no ringing) |
| Compact object, a black hole's ringdown | about 2.1 |
| Nuclear, lead-208's giant resonance | 3.4 |
| Planetary, the Earth's ${}_0S_2$ | 502 |
| Atomic, hydrogen's 2p line | more than ten million |

**S1 fails, and S2 fails** `empirical-result`. Lean proves hydrogen's $Q$ exceeds $10^7$, the black hole's is below 2.1, and the membrane's is at most one half; the floors that ring differ by more than six orders of magnitude, and with the membrane, which does not ring, by more than seven (`cSpan`). There is no common shape. A hydrogen atom rings ten million times before it falls silent; a black hole twice; a neuron's membrane not at all.

## What the result means

The failure is informative because it says exactly what differs from floor to floor. $Q$ is set by how strongly a system's oscillation couples to whatever carries its energy away. The atom's excited electron couples to the electromagnetic field only through the fine-structure constant, weakly, so it rings for a long time. The black hole's ringing is carried off by the very gravitational waves that make it, so it dies in a cycle or two. The nucleus shares its collective motion among many internal states and damps fast; the Earth loses its ringing slowly to friction in the mantle. These are four different damping mechanisms, and the quality factors are their fingerprints.

The grammar survives this, as it has elsewhere in the book. Each floor's response is a propagator of the same family: a pole in the complex frequency plane, whose real part is the frequency and whose imaginary part is the decay. What the floors do not share is where the pole sits, and in particular the ratio of its two parts, which is $Q$. Scale time removes the real part, the floor's own clock. It cannot remove the ratio, and that ratio is most of what makes a floor itself. The chapter "Memory Near a Transition" found the same from the other side: the memory time is $1/(kv)$ only at one particular damping, and the damping is a property of the floor, not of the field.

So the idea in its strong form is refuted: the floors do not respond alike in scale time. A weaker form remains, and is worth keeping: each floor's response is described by the same two numbers, a clock and a quality factor, and a floor can be placed on the dial by both. The application's "now" shows the first. Adding the second would show what the dial cannot otherwise show: how long each level remembers.

## Ledger

| Claim | Label | Source |
|---|---|---|
| The floors' quality factors run from at most $1/2$ (the membrane) through 2 (a black hole), 3.4 (a nucleus) and 502 (the Earth) to more than $10^7$ (hydrogen): no common shape in scale time. | `empirical-result` | NIST; Berman and Fultz; Roult et al.; Berti et al.; `ScaleTime.lean` |

# Gravity in the Grammar

The programme reaches from the body to the cosmos, and at the cosmic end its levels are held together by gravity. Yet none of its papers derives gravity, and the cheatsheet says why: the step from the field's biological coupling to the linearised Einstein equation is assumed, an axiom of the formal files. This chapter asks what the grammar itself says about gravity, and tests the one place where the programme's own structure makes a claim about it: the zoom's mass at each level.

## Newton as the massless limit

The master equation's static response to a point source with mass $k$ is Yukawa's $e^{-kr}/r$. With no mass it is $1/r$, Newton's potential, and Lean proves that it solves the radial Laplace equation away from the source (`TTLib.Books.Physics.GravityJudge`, `cNewton`) `kernel-verified`. Sherlock's reading of the cheatsheet (`Fishing.Gravity`) went further and found what the grammar does not supply: the equation is linear, so any multiple of a solution is one, and Newton's constant $G$, how strongly a mass pulls, is an input, as Planck's constant was for Einstein in 1905; nor does the grammar say that the field's static amplitude is the gravitational potential, or that the force attracts. Read in the grammar, gravity is the static response to a mass with $k = 0$, with its strength and its sign taken from measurement `derived-under-assumptions`.

The dynamical theory is a different matter. General relativity's weak-field limit is a massless wave equation for a spin-two field, the same grammar with a tensor in place of a scalar; the full theory is not linear and is not a Green's function. It is also not the programme's to write. General relativity is being formalised in Physlib, the physics library this book's Lean model imports, and the programme's GR rows will cite it there when it lands (ISS-178). This book takes gravity as physics has it and asks only how it sits in the programme's structure.

## The zoom as gravity's mass?

The programme's zoom assigns each level a wavenumber, $k(\sigma) = k_P/\Lambda_Z^{\sigma}$, falling by a factor $10^{3.047}$ a step from the Planck scale to the Hubble scale. If that $k$ were the mass of the field at each level, gravity included, its Yukawa range at level $\sigma$ would be the zoom's length there, and Newton's law would hold only within it. That reading is not forced by the papers, which leave the question open; but it is the natural one for a programme that says one field with one scale law runs through every level, and it is testable. It was registered before the verdicts were computed (ISS-176, commit `6f2b82af`).

- **G1.** At the orbital-system level, where the planets move and Newton's inverse square is verified to high precision [@will2014confrontation], the range reaches one astronomical unit.
- **G2.** At every level where gravity is measured, from the planets to the cosmic web, the range exceeds the bound that gravitational waves set on a graviton's mass. The third catalogue of LIGO, Virgo and KAGRA finds $m_g \le 2.42 \times 10^{-23}\,\mathrm{eV}/c^2$ [@abbott2021gwtc3tgr], a range $\hbar c/(m_g c^2)$ of more than $8 \times 10^{15}$ metres, about a light-year.

## What the test found

**G1 fails**, by more than nine orders of magnitude. The zoom's length at the orbital-system level is $10^{1.77}$ metres, about sixty metres; a field that massive would not reach from the Sun to the Earth. **G2 fails** at every level from the planets to the galactic halo, where the zoom's range is below the graviton bound; it is satisfied only from the galaxy clusters up, where the zoom's lengths reach $10^{17}$ metres and beyond (`cMassless`) `empirical-result`.

The result says something exact about the programme's structure. Where gravity is measured it is the grammar's massless member: its $k$ is zero, not the level's. The zoom's $k(\sigma)$ therefore cannot be one field's mass at every level for every interaction. At most it is a scale attached to each level, a wavelength of that level's own responses, as the Zoom chapter found the dial's lengths to be, and gravity is the one interaction that does not take it. At the top of the dial the zoom's length becomes the Hubble length, and there it agrees with cosmology, by construction: the ladder was fitted to end there.

## What the programme should say

Three statements are left, each sharper than the cheatsheet's axiom.

1. **Gravity is massless in the grammar.** Newton's law is the master equation's response with $k = 0$, proved; its strength $G$ and its sign are inputs.
2. **The zoom is not a mass.** A level's $k(\sigma)$ may label the level; it cannot be the mass of the field that carries gravity there, or the planets would not orbit.
3. **General relativity is borrowed, not derived.** The weak-field limit is the massless grammar with a tensor; the rest is Einstein's, and will be cited from Physlib, not rebuilt.

That is a modest place for gravity in a programme that reaches the cosmos, and an honest one. It also shows where the programme's levels are joined by more than a dial: at the cosmic end the joint is gravity, and gravity is the one field on the dial whose mass is known to be zero.

## Ledger

| Claim | Label | Source |
|---|---|---|
| With no mass the master equation's static response is Newton's $1/r$, solving the radial Laplace equation off the origin. | `kernel-verified` | `GravityJudge.lean` |
| With the zoom's $k(\sigma)$ as gravity's mass, its range at the orbital level would be about 60 m and below the graviton bound up to the galactic halo: where gravity is measured, its $k$ is zero, not the zoom's. | `empirical-result` | Will 2014; GWTC-3; `GravityJudge.lean` |

# Response and Fluctuation: What Physics Already Knows About Response

A theory whose central object is a response function walks into a field that has studied response functions for a century, and a physicist reading this book would expect two of that century's theorems to be here. They were not. Both bear directly on the programme's claims, one as a constraint the programme satisfies and one as a constraint it does not, and the second turns out to say something about life.

## Causality puts the poles below the axis

The first is the shape causality gives a response. A system cannot answer before it is pushed. Written in frequencies, that simple fact has a strong consequence: the response function $\chi(\omega)$ is analytic, free of poles, everywhere in the upper half of the complex frequency plane. Kronig and Kramers drew the consequence in 1926 and 1927: the real and imaginary parts of a causal response are not independent, each fixed by the other across all frequencies, which is why a material's absorption determines its refraction [@kronig1926theory]. For the programme the theorem has a plainer meaning. Its percepts are poles of a propagator, and a pole's position has two parts: its real part is the frequency at which the response rings, its imaginary part the rate at which the ringing dies. A pole on the real axis would ring forever; a pole above it would grow without being pushed.

The programme's own damped mode passes this test, and Lean proves it. Driven at a frequency $\omega$, the damped master equation of the chapter on memory near a transition responds as $\chi(\omega) = 1/(m^2 - \omega^2 - i\gamma\omega)$; with any damping $\gamma > 0$ and any mass $m \neq 0$, every pole has a negative imaginary part (`Physics.Response.cCausal`) `kernel-verified`. So the soma-field paper's reading of a percept's mass as its inverse decay time is not decoration: a causal response's poles must decay, and the rate at which a percept's pole decays is the imaginary part the theorem forces to be negative `derived-under-assumptions`.

## Fluctuation and dissipation are one function, at equilibrium

The second theorem is stronger and the programme does not satisfy it, for a reason worth stating. A system at rest is not still: its parts jitter, and the jitter has a spectrum. A system pushed responds, and its response has a dissipative part, the energy it absorbs. Callen and Welton proved, and Kubo generalised, that at thermal equilibrium these are the same function: the spectrum of spontaneous fluctuations at a frequency equals the temperature times the dissipative part of the response at that frequency, divided by the frequency [@callen1951irreversibility; @kubo1966fluctuation]. Measure how a resistor absorbs and you know how it hisses; measure how a pendulum in a gas is damped and you know how it trembles. Noise and damping are not two parameters but one.

The programme's affective model has two. Its Langevin dynamics, $\dot e = -\nabla H + \eta$, set a damping through the landscape and a noise temperature through $\eta$, and choose them separately: QUANT-EXP-1's classical runs, for instance, fixed the noise at a temperature of 0.02 whatever the landscape's curvature. At equilibrium the theorem forbids that freedom. The model is therefore either wrong as an equilibrium model or right as something else: a system held away from equilibrium by a supply of energy, in which noise and damping can differ because something is pumping the noise `derived-under-assumptions`. For a body, the second reading is the natural one. But it should be said, because it changes what the model's temperature means: not the temperature of anything, but an effective temperature, a measure of how hard the system is being driven.

## The theorem's failure is a signature of life

That is where the theorem becomes useful rather than embarrassing. Because the fluctuation-dissipation theorem holds for every passive system at equilibrium, its failure is a measurable mark of activity, and biophysics has used it so. Martin, Hudspeth and Jülicher measured both halves of the relation in the hair bundles of the inner ear, the cells' mechanical antennas for sound: the bundles' spontaneous motion and their response to a calibrated push. The two did not match as equilibrium requires; the bundles' fluctuations were far from what their dissipation predicts, and the mismatch exposed the active process by which the ear amplifies faint sounds [@martin2001comparison]. Mizuno and colleagues did the same for networks of actin and myosin, the cell's own muscle: at low frequencies the network trembles far more than its passive response allows, because motors are pulling [@mizuno2007nonequilibrium]. Turlier and colleagues showed that the flicker of a red blood cell's membrane, long taken for thermal noise, breaks the theorem too, and that its excess is driven by the cell's metabolism [@turlier2016equilibrium] `empirical-result`.

In each case the measurement is the same: record the system's spontaneous fluctuations, push it and record its response, and compute their ratio as an effective temperature. Where the ratio equals the ambient temperature, the system is passive; where it departs, the departure measures the energy being spent `empirical-result`.

## What it gives the programme

This is the most direct physical test of the programme's somatic claim that this book can name. The soma-field model says the body is a driven field, not a passive one: its affective noise is pumped, its basins held by expenditure. The fluctuation-dissipation theorem turns that into a measurement. A body's spontaneous fluctuations, of posture, of heart rhythm, of muscle tone, can be set against its response to a known small push, and the effective temperature read off, frequency by frequency. If the programme is right, the somatic field breaks the theorem in a band where it is actively regulated, and the size of the break is how hard it is working there; a body at its trait baseline and a body in distress would differ not only in their states but in their effective temperatures `open-hypothesis`. That is a prediction a physiology laboratory could test without any of the programme's other machinery, which is exactly what makes it worth registering when the clinical books come to it.

It also adds a line to the physics book's ledger of what the programme already shares with physics. Its propagator is causal, as Kramers and Kronig require; its noise is not tied to its damping, as Callen, Welton and Kubo would require of a passive system; and the place where it parts from equilibrium physics is the place where living matter does `interpretive`.

# Quantum, Biological, and Symmetry-Broken Regimes

At organism scale, the USF programme is not primarily a cosmology. It is a dynamical model of body--brain affect, using a field vocabulary to represent sub-perceptual persistence and thresholded awareness. The finite model is Hopfield-like: the system has a state vector, a coupling matrix, an energy landscape, and attractor basins. That vocabulary is familiar to physicists because it resembles spin-glass and associative-memory models. The novelty is the interpretation of the state components as affective and somatic modes `derived-under-assumptions`.

The model should be read as a coarse-grained effective theory. No one observes $W$ directly in a clinic. A future instrument might infer effective couplings from physiological, behavioural, and report data; until then $W$ is a modelling object. The same is true of the threshold $T_i$ for conscious emotion and $T_c=\sqrt2$ in the formal USF file. `UniversalSomaticField.consciousness_dichotomy` proves that a real amplitude is either below $\sqrt2$ or at/above it. That is arithmetic `kernel-verified`. The claim that human consciousness is a phase transition at a calibrated limbic amplitude is an empirical and philosophical hypothesis `open-hypothesis`.

QUANT-EXP-1 is best understood in this effective-theory setting. It takes an 8-mode Hopfield landscape with a strong Fear--Awe barrier and studies classical low-noise dynamics versus transverse-field quantum annealing. The quantum Hamiltonian is the standard transverse-field Ising form

{{Eq quantum-hopfield | where=none; punct=.}}

{{Visualize | quantum-biological-and-symmetry-broken-regimes | energy-landscape:quantum | U="-exp(-(x+1.5)^2/0.3) - 0.5*exp(-x^2/0.3) - 0.85*exp(-(x-1.5)^2/0.2)"; x=[-3,3]; barrier=true; xlabel="basin coordinate (illustrative, classical $\Gamma=0$ limit)"; ylabel="$H$" }} The classical $\Gamma=0$ limit of the Hamiltonian above, illustrated as a 1D landscape with a barrier between basins: this is the picture the cold classical dynamics fails to cross. The transverse-field term at $\Gamma>0$ permits quantum tunnelling-like transitions that this classical reduction cannot show.

At $\Gamma=0$ it reduces to the classical problem Hamiltonian; at nonzero $\Gamma$ it permits tunnelling-like transitions across barriers in the model landscape `simulated`.

The exact status matters. The calculation is a dense statevector simulation on $2^8=256$ states. The hardened results report cold classical $0/200$ escapes for B8, B10, and B12, Wilson interval $[0,0.019]$, and quantum peak Awe-dominant occupancy $0.408$--$0.410$ across the same barriers `simulated`. That occupancy is the probability of a quarter of the states, so the starting superposition already gives $0.25$; the Awe state itself ends below $0.01$, and classical simulated annealing, which the experiment does not test, is the stronger rival. Earlier summaries used 3/3 barrier cases versus 0/48 cold classical trajectories; the hardened table is the safer statement for this book. No quantum processor was used. The simulation is therefore evidence about a model class, not about hardware speed-up or human therapy.

The Penrose connection should also be narrowed. Penrose argued that classical computation misses something essential about consciousness [@penrose1971]. QUANT-EXP-1 does not vindicate Orch-OR, quantum gravity in microtubules, or non-computability. It identifies a smaller gap: a classical local dynamic tested in the simulation does not cross a constructed topological barrier, while a transverse-field simulation produces nonzero occupancy of the target basin. This is a useful mathematical contrast, not a proof that minds require quantum mechanics `interpretive`.

At the biological symmetry level, P24 studies an 8D BRECVEMA coupling matrix. It decomposes
$$W_8=W_{G_2}+\delta W,\qquad W_{G_2}=\frac65 I_8,$$

{{Visualize | quantum-biological-and-symmetry-broken-regimes | matrix-heatmap:soma | matrix="[[1.2,0,0,0],[0,1.2,0,0],[0,0,1.2,0],[0,0,0,1.2]]"; matrix2="[[1.2,0.1,-0.05,0],[0.1,1.2,0.05,-0.1],[-0.05,0.05,1.2,0.1],[0,-0.1,0.1,1.2]]"; titles="$W_{G_2}$, $W_8$"; diff=true; diff_title="$\delta W$"; expect_sum=4.8 }} An illustrative 4x4 reduction of the 8x8 decomposition above (the real matrices are 8x8): the symmetric $G_2$-ideal part $W_{G_2}=\tfrac65 I$, an illustrative perturbed coupling $W_8$, and their traceless difference $\delta W$. The program checked that the $W_{G_2}$ panel sums to $4\times1.2=4.8$. The perturbation shown is illustrative and is not calibrated to reproduce the quoted 48.4 per cent Frobenius ratio.

with $\delta W$ traceless and $\|\delta W\|_F/\|W_8\|_F=0.484$. The exact rational tracelessness is a matrix identity; the interpretation that the biological emotional system is 48.4 per cent symmetry-broken from a $G_2$ ideal is a model reading. The paper is careful that it resolves an algebraic $8\to7$ compatibility question but does not derive a compact $G_2$-holonomy metric for $X_7$ `derived-under-assumptions`.

That distinction is not pedantry. $G_2$ is a specific exceptional holonomy group with stringent geometric meaning. An 8D real vector space decomposing as $\mathbb{R}\oplus\mathbb{R}^7$ is compatible with octonionic language, but compatibility is weaker than holonomy. The Lean facts in `BRECVEMAVariational.lean` include exact matrix definitions and some arithmetic results; the file also contains open variational and moduli-space statements. The result is a promising algebraic bridge, not a completed compactification theorem `open-hypothesis`.

The clinical-sounding consequences of P24 should therefore be stated as model hypotheses. A reduction in $\|\delta W\|_F$ can be used as a formal picture of movement toward balanced coupling; it is not a measured therapeutic invariant. Tracelessness means the algebraic sum of symmetry-breaking eigenvalues is zero. It does not automatically imply conservation of clinical "symmetry-breaking energy" in a patient. If that conservation law is intended physically, it needs a defined observable and longitudinal data `open-hypothesis`.

The physics payoff of the organism-scale material is not that it gives physicists a new treatment manual. It gives them a set of effective operators to criticise. Is $W$ symmetric or asymmetric? Does asymmetry destroy standard Hopfield convergence? What noise model is appropriate for autonomic regulation? Can a retarded memory kernel be inferred from time-series data? Does a threshold model predict hysteresis, critical slowing, or spectral signatures? These questions are mathematical and experimental. They are where a field theory of affect could become falsifiable `open-hypothesis`.

The strongest cross-scale point is methodological. At every scale, the programme tries to say: choose a substrate, define its state space, identify the operator, compute the response kernel, state the correspondence limit, and label the unproved identifications. That is good physics practice. The danger is to let a successful calculation at one scale license ontology at another. A statevector simulation licenses only a statement about that simulation. A type isomorphism licenses only a statement about those types. A close cosmological fraction licenses only a comparison under that model. The discipline of this volume is to keep those permissions local.

## The Operator Dictionary

The operator dictionary implicit in the programme can be made explicit. At the electromagnetic scale, $L$ may be a Maxwell operator in a gauge-fixed representation, and the propagator transmits charge-current disturbances. At the elastic or seismic scale, $L$ is an elasticity operator with Lamé parameters and boundary geometry. At the neural electromagnetic scale, $L$ is neither fundamental QED nor a mere metaphor; it is an effective operator for macroscopic tissue fields, with conductivity, permittivity, synaptic currents, geometry, and dissipation. At the Hopfield scale, $L$ is closer to the Hessian or transition generator around an attractor. At the cosmological scale, $L$ is the linearised Einstein operator or a scalar/tensor perturbation operator on a chosen background `derived-under-assumptions`.

This dictionary shows why the same notation cannot carry the same meaning everywhere. A pole in a relativistic propagator may correspond to a particle excitation. A pole in a linear response function of a damped biological system may correspond to a resonance, instability, or persistent mode. A near-zero mode in a memory kernel may model slow decay without implying a new particle. When the Soma-Field paper writes that emotional percepts and particles are both poles in propagators, the safe statement is structural: both are singled out by response singularities or resonances in their respective operators. The unsafe statement would be ontological equality `interpretive`.

The same care applies to sources. In QFT, a source term may be an external current coupled to a field in the generating functional. In the Soma-Field model, $J(t)$ may stand for sensory input, interoceptive forcing, therapeutic perturbation, music, social contact, or regulatory effort. Unless those sources are measured and assigned units, they are placeholders. This is acceptable at the stage of effective modelling, but it means that parameter-fitting and identifiability matter. A model with enough unmeasured source channels can explain anything after the fact. A good physics programme must specify which perturbations are allowed before the response is observed `open-hypothesis`.

Boundary conditions are equally decisive. The same differential operator can yield different spectra on a line, a circle, a bounded domain, a curved manifold, or a dissipative medium. The programme's "limbic axis" language often treats $L_1$ as an interval with attractor-like endpoints. That can be a useful effective coordinate; it is not automatically a Hořava--Witten orbifold. If the interval boundary conditions are used to import intuition from branes or tunnelling, the boundary problem must be stated. Which variable lives on the interval? What is continuous at the boundary? What is reflected, absorbed, or transmitted? `derived-under-assumptions`.

The result is a simple audit table a physicist can apply to any proposed scale: identify $L_\sigma$, state the signature, state the domain, state the source class, state the boundary conditions, state the observable, and state the correspondence limit to an accepted theory. Claims that cannot fill this table may still be philosophical or heuristic, but they are not yet field physics. Claims that can fill it become vulnerable in the right way.

## Renormalisation, Coarse-Graining, and the Status of Scale Invariance

Scale invariance is one of the programme's most attractive and most dangerous words. In statistical physics, scale invariance near a critical point is not a general permission to map any large thing to any small thing. It is a precise statement about correlation functions, coarse-graining transformations, and fixed points. The zUSF paper gestures toward this by using a Zoom Operator and scale-indexed types. To become physical, the operator must do more than relabel scales; it must say how parameters flow `open-hypothesis`.

For the organism model, the relevant coarse-graining might run from cellular electrophysiology to neural populations, from neural populations to autonomic variables, and from those to affective state coordinates. Couplings in $W$ would then be renormalised summaries of many lower-level interactions. This is plausible, but it raises familiar questions. Which variables are relevant, irrelevant, or marginal? Does the threshold $T_c$ survive coarse-graining, or is it a normalisation convention? Are there universality classes of affective dynamics, or only individual fits? Without answers, "scale invariant" means only "reusing a form" `open-hypothesis`.

For cosmology, the issue is sharper. The model moves from Planck-scale compactification language to Hubble-scale vacuum amplitude. If a background field amplitude remains pinned across scales, one needs a reason why it does not run like an ordinary quantum fluctuation. P21 states such a reason in terms of a regulated attractor and boundary condition. A physicist will want the RG equation, fixed point, stability analysis, and correction terms. The stated $\mathcal{O}(\alpha')$ correction cannot remain an explanatory bucket for a 7.1 per cent discrepancy; it must become a calculation `derived-under-assumptions`.

For QUANT-EXP-1, finite-size scaling is the analogous demand. Eight qubits are transparent and exact. They are not enough to establish how barrier traversal behaves as the number of modes grows. Does the spectral gap close exponentially? Does the target occupancy persist? Do classical nonlocal methods erase the contrast? Does decoherence in hardware destroy the effect? A scale claim about quantum reachability needs a sequence of instances, not only one clean toy landscape `simulated`.

The programme can accommodate these demands. Indeed, its emphasis on response kernels almost invites a renormalisation treatment: the object that flows under coarse-graining is the effective propagator. But until those flows are computed, scale invariance remains an architectural hypothesis, not an established law. The chapter "The Zoom: Is the Ladder Geometric?" holds the one flow the programme states exactly, P21's equal steps, to the dial's own lengths, and it fails there.

## Ledger

| Claim | Label | Source |
|---|---|---|
| The affective Hopfield model is an effective coarse-grained dynamics. | `derived-under-assumptions` | Soma-Field paper |
| `consciousness_dichotomy` is arithmetic on $\sqrt2$. | `kernel-verified` | `UniversalSomaticField.lean` |
| Consciousness as calibrated threshold crossing is open. | `open-hypothesis` | USF/zUSF papers |
| QUANT-EXP-1 is an exact 8-qubit statevector simulation. | `simulated` | Quantum Soma paper |
| Penrose relevance is attractor-topology analogy, not Orch-OR confirmation. | `interpretive` | Quantum Soma paper; Penrose reference |
| $W_8=W_{G_2}+\delta W$ is algebraic; compact $G_2$ holonomy remains open. | `derived-under-assumptions` | G2 paper; `BRECVEMAVariational.lean` |

# The Grammar, Checked

This book began with a thesis: the response grammar of [T]-Theory, a response equal to a source convolved with a kernel, is physics' Green's function. Every chapter since has held some part of that sentence to a proof or to data. This chapter collects the verdicts, says what the thesis now means, and states it once as a claim the Lean model checks.

## What was held to what

| The grammar's claim | Held to | Verdict | Chapter |
|---|---|---|---|
| The static response with a mass is Yukawa's $e^{-mr}/r$; its range is $1/m$ | Lean; the pion's mass | proved; 1.41 fm, the nuclear force's | The Sky's Verdict |
| The eleven's partition sets today's universe | ACT DR6, DESI DR2 | the matter share holds on the CMB alone; the rest fails | The Sky's Verdict |
| One zoom, equal steps from Planck to Hubble | the dial's own lengths | fails: four of the levels on the ladder | The Zoom |
| The memory time is $1/(kv)$ | Lean, the damped equation | only at critical damping; near a transition it grows as $\xi^2$ | Memory Near a Transition |
| The interacting field's threshold | Lean, P15's reduction | the approach proved; the proofs stop at the threshold | The Interacting Field |
| $G_2$ breaks the coupling matrix's symmetry | Lean, the matrix | the split is right; its measure is the couplings' share under any group | What $G_2$ Says |
| Quantum dynamics reaches what classical cannot | the paper's code, matched starts | the contrast was the starting states | The Quantum Contrast, Re-run |
| One response shape at every floor | published quality factors | fails: from below one half to above ten million | Scale Time |

Read down the verdict column and a pattern appears. Where a claim is about the *form* of a response, a propagator with a mass, a damped mode, a pole whose real part is a frequency and whose imaginary part a decay, it holds, and Lean proves it. Where a claim is about a *single* object across levels, one ladder, one memory time, one shape, one set of fractions, it fails, and the data say how. The geophysics book found the same in the crust: the noise between two stations gives the Green's function between them, exactly as the grammar says, and the crust's dispersion runs the other way from the master equation's, because the crust's operator is its own.

## The thesis, restated

The thesis survives in a narrower and stronger form. Every level's linear response is a retarded Green's function of its own operator, and every such response is described by the same few objects: a source, a kernel, and the kernel's poles, each pole a frequency and a decay. That is the grammar. It is physics' own, and it is shared by every level on the dial, because it is what linear response means. What the programme adds is the decision to read every level in it: to ask of a nucleus, a planet, a body and a mind the same questions, where the poles are, what moves them, what the memory time is.

What the thesis cannot claim is a single operator, a single ratio or a single shape. The levels differ in exactly the numbers the grammar names: the mass that sets a range, the damping that sets a memory, the quality factor that says how long a level rings. Those numbers are not consequences of the grammar; they are the physics of each level, and finding them is the work.

The part of the thesis that is proved is stated once in the Lean model (`TTLib.Books.Physics.Thesis`): the master equation's static Green's function with a mass is Yukawa's; its damped mode forgets at the mass's rate exactly at critical damping, and ever more slowly as the mass vanishes, as $1/m^2$; an interacting field's squared mass closes linearly at its critical coupling `kernel-verified`. Each of these is a statement about the grammar's form. None is a statement about the world until a level's own numbers are put into it, which is what the registered tests did.

## What would strengthen it

Three things would move the thesis from a vocabulary to a theory.

1. **A level's numbers predicted, not fitted.** The grammar names the mass, the damping and the quality factor. A theory would predict one of them at some level from something measured elsewhere. None of the programme's papers does yet; the cosmology papers tried, with the eleven's fractions, and the sky refused them.
2. **A flow between levels.** The zoom as equal steps failed. A zoom with a step that depends on the level, a beta function, is what physics already uses between its own levels; the chapter "The Zoom Physics Already Has" shows its best-measured example.
3. **A threshold crossed in the proofs.** The interacting field's proofs stop at the critical coupling, where the programme's most interesting claims live. A quartic term, and the constructive field theory that handles it, would carry them across.

The grammar is correct, and it is common to all of physics. The programme's claim on it is that it is enough to read everything, from atoms to minds. This book has shown where that reading is exact and where it is only a way of asking. Both are worth having. The difference between them is the difference between a language and a law.

## Ledger

| Claim | Label | Source |
|---|---|---|
| The thesis as far as it is proved: the Yukawa form; memory $1/m$ at critical damping, growing as $1/m^2$; the gap closing linearly at the critical coupling. | `kernel-verified` | `Thesis.lean` |

# What the Papers Contribute

The nine papers behind this book are printed after it, as published, each in its own voice. This chapter reads them as a physicist would: what each contributes, where its claims are strong, and which chapter of this book now tests them. The papers stand as written; where the book has found an error, the paper is corrected at its source.

## The Soma-Field

The Soma-Field paper should be read as the effective-field-theory entry point rather than as the final physics. Its central move is to replace discrete emotion labels with a persistent body--brain field whose thresholded excitations become conscious emotional reports. The useful physics object is the Hopfield energy landscape: attractor basins correspond to stable affective regimes, couplings encode co-activation and inhibition, and noise or forcing terms drive transitions `derived-under-assumptions`.

For physicists, the most productive reading is to ask what would make the model measurable. What are the components of $\mathbf{e}(t)$? How is $W$ inferred? Which physiological variables couple to the field, and with what units? How does the model treat asymmetric couplings, non-equilibrium driving, memory, and hysteresis? The paper is strongest when it states these as formal modelling commitments and weakest when clinical language appears to carry more evidence than the mathematics supplies. Its clinical implications are hypotheses and testimony-sensitive interpretations, not efficacy claims `open-hypothesis`.

The paper also introduces a useful cross-language discipline. A claim can be written in QFT notation, categorical language, Lean sketches, and clinical prose. Agreement across notations is not proof, but disagreement exposes where the model is under-specified. Read the appendices in that spirit: the `sorry` markers and proof obligations are not embarrassments to hide; they are the map of the remaining physics.

What the paper should claim now is narrower and more useful. Its thresholds are mean-field thresholds: the chapter "Memory Near a Transition" proves that the damped field remembers longer near a threshold, as the square of its correlation length, and "The Interacting Field at Its Critical Coupling" that the memory time diverges as the inverse distance to the critical coupling. Those are measurable consequences: if a person's affective state is modelled as this field, its autocorrelation time should lengthen before a threshold is crossed, with a named exponent. That prediction belongs to the clinical books to register against time series; it is the paper's best route from a vocabulary to a test `derived-under-assumptions`.

## Quantum Topology and Trauma

The quantum paper should be read as a controlled simulation study. Its 8-qubit Ising/Hopfield instance has analytic ground truth, a deliberately difficult Fear--Awe barrier, and a transparent transverse-field annealing schedule. The reported contrast is not between human therapy and a quantum computer; it is between a tested low-noise classical dynamics and an exact statevector transverse-field evolution on the same model landscape `simulated`.

The paper's Penrose framing is provocative but should not distract from the narrower result. Penrose's large claim concerned classical computation and consciousness; this paper identifies a specific attractor-topology limitation in one model. It therefore gives physicists something cleaner than a metaphysical argument: a Hamiltonian, a Hilbert space of 256 states, a schedule, baseline dynamics, controls, and reproducible counts. The hardened version reports cold classical $0/200$ at B8/B10/B12 and quantum peak Awe-dominant occupancy near $0.41$ `simulated`; the two chapters of this book that rerun it change how those numbers should be read.

The correct next physics questions are obvious. Does the result persist under alternative schedules, noise models, and larger landscapes? Can hardware reproduce the statevector behaviour? Is there a rigorous probabilistic theorem connecting barrier topology to escape rates in this class? Until then, the result is model-class reachability evidence and an invitation to formal analysis, not proof of a quantum mechanism in brains.

Those questions have now been asked. "The Quantum Contrast, Re-run" starts the classical runs where the anneal effectively starts, at random states, and they reach Awe in 46 of 64 cases: the contrast belonged to the starting states, not the dynamics. It also finds, exactly, that the landscape's minimum is not the Awe state but 24 states with Awe and Grief, which is why the Awe state's own probability ends near zero. "QUANT-EXP-1 at Scale" runs both dynamics, started alike, on eighteen random landscapes of six to ten modes, and the classical runs find the ground state more often on every one. What remains is an exact, transparent simulation of a small transverse-field anneal on an affective landscape: a good teaching instrument for tunnelling, and no evidence of an advantage `simulated`.

## The Universal Somatic Field

The USF paper is the architectural centre of this volume. It states the eleven-dimensional decomposition, the scale-invariant Green-function idea, the threshold model of consciousness, and the type-level relationship to M-theory bookkeeping. It is also where many readers will be tempted to accept too much too quickly. The right reading is layered: the formal type decomposition is one layer, the compactification analogy another, and the physical identification of a somatic field another still `derived-under-assumptions`.

The paper's most useful contribution for physics is its insistence that the response function is primary. A system is characterised by how it answers a perturbation; the SHO appears as a response mode rather than as a small object vibrating in an ontological void. This is a fruitful idea, especially where it is tied to explicit operators. But claims that the universe satisfies structural requirements for consciousness, or that a limbic threshold solves the hard problem, must be read as open hypotheses, with formal predicates separated from empirical calibration `open-hypothesis`.

Lean names should be read precisely. `somaField_iso_mtheory` checks a product isomorphism. `consciousness_dichotomy` checks an order split around $\sqrt2$. Imported OS results apply to a Gaussian free-field object. None of these makes the biological or cosmological interpretation automatic. The paper is best treated as a map of a research programme, not as a completed unification.

Three of its central objects have been held to proof or data in this book. The memory time $\tau_m = 1/(kv)$ is the critically damped special case of the damped field ("Memory Near a Transition"). The scale-invariant architecture, read as one response shape at every level, fails against the levels' measured quality factors ("Scale Time"). And its consciousness threshold, read as a critical coupling, is exactly where the programme's field-theoretic proofs stop ("The Interacting Field at Its Critical Coupling"). What survives is the response grammar itself, proved in its forms and stated once as the book's thesis ("The Grammar, Checked") `kernel-verified`.

## The Zoomable Universal Somatic Field

The zoomable paper generalises the architecture across scales. It is the place to look for the programme's scale discipline: each scale $\sigma$ has a substrate, characteristic $k(\sigma)$, boundary conditions, and a version of the response equation. The best physicist's reading is not "the same equation proves all systems are one thing," but "the same response grammar is instantiated under different operators and constraints" `interpretive`.

Its treatment of existing theories is also valuable. McFadden's CEMI field appears as a neural-scale restriction [@mcfadden2002a]; Hopfield dynamics appears as a finite associative-memory limit; cosmology appears as a boundary-condition limit. These reductions must preserve the original theories where they are already successful. A claimed unification that fails its correspondence limits is not a unification.

The paper's proof-status table should be read with the current ledger in mind. It contains strong formal objects and explicit axioms, but project-wide "no sorry" rhetoric is no longer accurate. Its cosmological fractions, consciousness threshold, and $G_2$ language should be brought forward with the evidence labels used here: arithmetic or type facts where checked, model-derived comparisons where assumptions enter, and open hypotheses where physical calibration is absent.

The paper's one quantitative scale law, equal steps of $10^{3.047}$, is tested in "The Zoom: Is the Ladder Geometric?" against the dial's own lengths, and fails: four levels lie on the ladder. "Gravity in the Grammar" adds a second refutation from the other side: if the zoom's $k(\sigma)$ were the field's mass at each level, gravity could not hold the planets in their orbits. The repair the book proposes is physics' own, a step that depends on the level, of which the running of $\alpha$ is the best-measured example ("The Zoom Physics Already Has"). The paper should keep its scale discipline, each level with its own substrate and operator, and drop the single ratio `empirical-result`.

## The Cosmological Constant as Vacuum Amplitude

This paper is the volume's most direct challenge to standard cosmological intuition. It proposes that the cosmological constant is not the naive zero-point-energy sum but a vacuum amplitude of the USF tensor trace. The current numerical result is specific: $\Lambda_{\mathrm{USF}}=(21/11)H_0^2/c^2\approx1.01\times10^{-52}\,\mathrm{m}^{-2}$ for $H_0=67.36$, compared with $\Lambda_{\mathrm{obs}}\approx1.09\times10^{-52}\,\mathrm{m}^{-2}$, ratio $0.93$ `derived-under-assumptions`.

Read the derivation as a model-derived comparison. It does not solve the cosmological constant problem in the sense of deriving the observed value from accepted quantum gravity. It changes the object being calculated. That may be a legitimate research move, but it transfers the burden to compactification geometry, vacuum-amplitude dynamics, GR coupling, and observational predictions.

The paper's most important clarification is that $\Lambda$ is constant. The fraction $7/11$ is used for a present-day density comparison under the model; it is not a claim that $\Omega_\Lambda(z)$ is constant. Any future development must therefore confront expansion history, perturbations, and dark-energy constraints with that distinction explicit.

"The Sky's Verdict" holds $7/11$ and $w=-1$ to ACT DR6 and DESI DR2. The fraction misses every dataset, by more than seven standard deviations; the equation of state survives the paper's own falsifier, a five-sigma detection, but three of four DESI combinations pass three sigma. The paper's leading-order framing, $7/11$ as a zeroth-order term awaiting a correction, is the right one, and the data show what it costs: the correction is not a refinement but the whole of the agreement. Until it is computed from the geometry of the compact dimensions, with a sign and a size, the fraction is a conjecture about that geometry, not a result about the sky `empirical-result`.

## Dark Matter as the Spatial Vacuum

The dark-matter paper extends dimensional bookkeeping from the compact sector to the three non-compact spatial directions. Its headline value, $\Omega_{\mathrm{DM}}=3/11\approx0.2727$, lies close to the Planck 2018 TT,TE,EE+lowE+lensing dark-matter fraction $0.2645$ [@planck2018cosmology]. The paper then argues that the spatial block should cluster gravitationally, carry no electromagnetic charge, and behave as pressureless matter `derived-under-assumptions`.

The density fraction is the easy part. The physical behaviour is the hard part. Cold dark matter is constrained not only by an integrated energy budget but by lensing, CMB peaks, matter power spectra, halo formation, Bullet-Cluster-like systems, and direct limits on non-gravitational coupling. A spatial-vacuum model must reproduce these phenomena while making at least one distinctive prediction.

The paper is useful because it states the needed properties clearly: clustering, neutrality, and $w\simeq0$. Treat its Lean-backed arithmetic as arithmetic; treat its local-geometry neutrality and pressure claims as assumptions or derived consequences of assumptions. The research path is perturbative cosmology, not further numerological comparison.

"The Sky's Verdict" measures $3/11$ against ACT's physical densities with their own errors, and it is more than five standard deviations high; $1/22$ for the baryons is as far low. The matter share the paper implies, $3/11 + 1/22 = 7/22$, agrees with the microwave background alone and fails once DESI's acoustic scale is added. The paper's earlier closeness came from comparing with the total matter density's larger error. Its physical programme, clustering, neutrality and pressurelessness, is untouched by this and remains the more interesting part `empirical-result`.

## G₂ Symmetry Breaking

The G2 paper is narrower and, for that reason, cleaner. It asks how an 8D BRECVEMA emotional mechanism space can relate to a 7D compact-sector story. Its answer is algebraic: decompose $W_8$ into a symmetric ideal $(6/5)I_8$ and a traceless perturbation $\delta W$. The ratio $\|\delta W\|_F/\|W_8\|_F=0.484$ quantifies the symmetry breaking in the chosen coupling matrix `derived-under-assumptions`.

Physicists should appreciate both the usefulness and the limit. Traceless decomposition is a real matrix operation. It can be checked exactly for rational entries. It supplies a bridge between an 8-component biological interface and a 7-dimensional traceless sector. But it does not prove that the compact sector has $G_2$ holonomy, nor that therapeutic change is motion toward a $G_2$ attractor. Those are model interpretations `open-hypothesis`.

Read this paper as an algebraic compatibility result. It strengthens the programme by replacing a vague 8-to-7 handwave with a concrete decomposition. It also sharpens the remaining obligation: to derive or reject the geometric $G_2$ compactification, rather than borrowing its prestige from the notation.

"What $G_2$ Says About the Coupling Matrix" computes the invariant part. Because every self-coupling is $6/5$, the paper's split is the $G_2$-invariant one whichever mechanism plays the octonions' real unit, and its 48.4 per cent is simply the share of the norm carried by the couplings between mechanisms, the same under any group. The paper now says so. What would make $G_2$ do work is a distinguished mechanism, or couplings that respect the octonions' three-form: both computable on the paper's own table `kernel-verified`.

## The Universal Somatic Field as a Euclidean Quantum Field Theory

This paper places the free field in constructive quantum field theory. Its argument is short: the USF propagator in momentum space, $G(p)=1/(p^2+k^2)$, has the form of the massive Gaussian free field propagator with mass $m=k$; the Gaussian free field is known to satisfy the five Osterwalder–Schrader axioms; so under that identification the free USF inherits them, including reflection positivity, the condition that allows a physical Hilbert space and Wick rotation to Minkowski signature `derived-under-assumptions`.

The formal part is strong and imported. The Osterwalder–Schrader results for the Gaussian free field were proved in Lean 4 by Douglas, Hoback, Mei and Nissim, and the programme's file applies them by name to the free field at mass $k$; those applications are kernel-checked `kernel-verified`. The physical claim is the identification itself, $m \leftrightarrow k$, which is a modelling step, not a theorem. A physicist should read the paper as showing that the free model is a well-posed Euclidean field theory, not that the somatic field is one.

"The Interacting Field at Its Critical Coupling" shows where the imported theorem's hypothesis, a positive mass, gives out: at the critical coupling the mass vanishes and the clustering the fifth axiom describes has rate zero. The paper's identification of the clustering rate with the memory time, $k = 1/\tau_m$, holds for the Euclidean correlation and, in real time, only at critical damping ("Memory Near a Transition"). Both are now stated in the paper's "Tested Since" section `kernel-verified`.

## Osterwalder–Schrader Axioms for the Interacting Universal Somatic Field

This paper is a proof programme, not a result. It asks what it would take to keep the Osterwalder–Schrader axioms once the field modes are coupled through a Hopfield matrix, and lists the obligations: a lower bound on the Euclidean action, stability of reflection positivity under the coupling (in the Glimm–Jaffe framework), an ultraviolet regularisation compatible with the coupling matrix, and the thermodynamic limit `open-hypothesis`.

Provisional reductions are given for the first two; the last two, and the multi-component interacting theory, are open. Read it as a precise statement of where constructive field theory would have to be extended for the programme's interacting model to be a quantum field theory, and as an invitation to the people who could do it `open-hypothesis`.

"The Interacting Field at Its Critical Coupling" computes the approach to the critical coupling: the squared mass closes linearly, so the correlation length grows as the inverse square root of the distance and, with damping, the memory time as its inverse. It also shows why the paper's later obligations matter: above the critical coupling a basin needs a quartic term, and with it the problem becomes the $\phi^4$ theory's, constructed in two and three dimensions and trivial in four. The paper's open obligations are therefore constructive field theory's own, partly solved, and the right people to ask are named `open-hypothesis`.

# Conclusion: What a Physics of Response Would Require

The physics volume makes one proposal in many dialects: start from response. A field is known by the way it answers perturbation. A Green function is the concentrated form of that answer. If there is to be a physics of felt organismic state, it must have an operator, a source, a state space, a kernel, a coupling to known matter, and observables. Without those, "field" is only an honorific. With them, the proposal can be tested by the ordinary cruelty of physics `interpretive`.

The programme's virtues are real. It writes equations where psychology often writes metaphors. It distinguishes sub-threshold state from reportable percept. It uses Hopfield energy landscapes rather than loose "stuckness" language. It gives QUANT-EXP-1 as code and numbers rather than as an anecdote. It moves cosmology claims into formulas with ratios that can be checked. It exposes proof obligations in Lean. It has enough structure to be criticised precisely `derived-under-assumptions`.

Its risks are equally real. Type isomorphism can be mistaken for physical derivation. Arithmetic fractions can be mistaken for cosmological explanation. A statevector simulation can be mistaken for hardware evidence. A Gaussian free-field OS theorem can be mistaken for an interacting theory of experience. A traceless matrix can be mistaken for a clinical conservation law. The programme's survival depends on refusing those mistakes, especially when the resulting prose is less dramatic `interpretive`.

The next physics tasks are concrete. First, define the somatic tensor as a field with units, transformation rules, action, stress tensor, and couplings. Second, separate the free Euclidean field, the interacting Hopfield-coupled field, and the dissipative organism-scale model. Third, compute compactification data rather than relying on type-level dimensional agreement. Fourth, extend P21/P22 from background fractions to perturbations and structure formation. Fifth, reproduce QUANT-EXP-1 on hardware only after the simulation theorem and scaling analysis are clear. Sixth, propose instruments that could couple to the predicted field or decisively show that no such coupling exists `open-hypothesis`.

The status of the hard problem should remain modest in this physics book. A field theory can model reportability, integration, thresholds, and attractors. It can suggest when an organism-scale system becomes globally ordered. It cannot, by formalism alone, establish that the inside of such an ordered mode is experience. That claim belongs partly to philosophy and partly to future measurement. The physics contribution is to make the structural side exact enough that philosophers, neuroscientists, and experimentalists are not arguing over a fog `open-hypothesis`.

If the programme fails, it may still leave useful tools: a labelled claim ledger, a correspondence-principle method for cross-domain theorem transfer, a warning about proof-versus-world slippage, and a set of simulations that make affective landscapes computationally explicit. If it succeeds, it will not be because the words "M-theory" or "$G_2$" were placed near "emotion." It will be because a response kernel, defined with the precision physicists demand, predicted something that existing models did not and survived an attempt to destroy it.

This is therefore not a book asking physicists for belief. It asks for calculation. Compute the moduli correction. Write the interacting OS problem or show why it fails. Derive the perturbation spectra. Build the null experiment. Tighten the Lean statements so theorem, axiom, and placeholder cannot be rhetorically exchanged. The equations are not the end of the matter; they are the beginning of accountability.

## What This Book Tested

This volume did not only read the programme; it tested it, in the way the geophysics book tested the crust. Each test was registered in the project's issue log before it was computed, with its data, its method and its criterion, and each verdict is a theorem in the book's Lean model, not a sentence in its prose.

The verdicts divide cleanly. Where a claim is about the form of a response, it holds and is proved: Yukawa's static Green's function and its range, Newton's law as its massless limit, the damped mode's memory and its critical slowing down, the approach to the interacting field's critical coupling, the running of a coupling with the scale. Where a claim is about a single object across the levels, it fails, and the data say by how much: the eleven's partition misses the microwave background and DESI's galaxies; the equal-step zoom misses the dial's own lengths and cannot be gravity's mass; no single response shape spans quality factors from below one half to above ten million; and the quantum contrast belonged to its starting states, and on random landscapes started alike classical dynamics does better at every size tested. The papers have been corrected where the tests found them wrong, each in a section that records what was tested since.

That is not a small outcome for a programme. It has a proved core, a list of refuted extensions with their numbers, and a short list of the computations that would turn the rest into physics.

## Future Work

The next tests, each chosen because it could come out against the programme, and each to be registered before it is
run:

- **The compact geometry's correction.** The cosmology papers' fractions need a correction from the geometry of the
  compact dimensions. A computed correction, with a sign and a size, can be held to ACT and DESI exactly as the raw
  fractions were. Without it the fractions are conjectures about that geometry.
- **A stronger classical rival, and a longer anneal.** Parallel tempering and simulated annealing from the same random
  starts at matched cost, and anneals slow enough to approach the adiabatic regime, on the same random landscapes as
  "QUANT-EXP-1 at Scale". If an advantage exists anywhere in the programme's model class, this is where it would show.
- **$G_2$ with a distinguished mechanism.** A coupling matrix measured rather than chosen, in which one mechanism's
  self-coupling differs from the others', would give $G_2$'s two-parameter invariant part something to fit; a symmetric
  coupling among the other seven breaks $G_2$ entirely, since $G_2$ acts irreducibly on them.
- **The early-warning hand-off.** The prediction "Memory Near a Transition" and "The Interacting Field at Its Critical
  Coupling" derive, that autocorrelation lengthens before a threshold with a named exponent, to be registered in the
  Complex Systems book on climate and ecological records, and in the clinical books on affective time series.
- **A zoom with a beta function.** For one span of the dial where the levels' own theories allow it, from nuclei to
  atoms, a computed flow of the relevant coupling between the levels, compared with the dial's spacing there.
- **The interacting field beyond its threshold.** The single-component theory with a quartic term in two and three
  dimensions, where constructive field theory has the tools, as the formal home of the programme's basins.

## A Minimal Falsification Programme

A compact way to test the volume is to ask for one falsifier at each layer. At the formal layer, a claimed theorem may fail to compile, depend on an axiom not advertised in prose, or prove only a trivial statement such as `True`. That is not a scientific falsifier of the world, but it is a falsifier of the book's proof rhetoric. The immediate formal programme is therefore mechanical: rebuild the Lean surface, list all axioms and `sorry`s, classify theorem content, and forbid any paper sentence from exceeding that classification `kernel-verified`.

At the effective organism layer, the falsifier is predictive failure under perturbation. If $W$ and $K(\tau)$ can be inferred from baseline data, the model should predict response to a controlled stimulus better than lower-dimensional alternatives. A music perturbation, interoceptive perturbation, breathing intervention, or startle-like input should shift state along a predicted direction in the inferred landscape. If the model fits retrospectively but cannot predict perturbative response, the field language has not earned its complexity `open-hypothesis`.

At the threshold layer, the falsifier is miscalibration. A threshold theory should predict hysteresis, critical slowing, discontinuity, or at least a measurable change in integration near $T_c$. If reportability, physiological integration, and neural synchrony vary smoothly without any useful threshold or if different putative thresholds have to be chosen for every task, the sharp phase-transition language should be retired in favour of a graded model. The Lean dichotomy would remain true as arithmetic, but the biological interpretation would fail `open-hypothesis`.

At the quantum-simulation layer, the falsifier is algorithmic and scaling robustness. If straightforward classical methods cross the same barriers with comparable cost once allowed the same nonlocal information, QUANT-EXP-1 becomes a statement about one baseline rather than a topological gap. If the quantum peak collapses under larger instances, altered schedules, or hardware noise, the simulation remains a useful toy but loses its broader force. Conversely, if finite-size scaling and hardware reproduce the separation, the result becomes more interesting without becoming clinical evidence `simulated`.

At the compactification layer, the falsifier is geometric specificity. A real compactification programme should compute the moduli correction invoked in P21, derive the low-energy field content, and show why the somatic tensor is not merely an arbitrary label. If no geometry can yield the required correction, coupling, or sector behaviour, the physical M-theory reading fails even if the type isomorphism remains intact. The book should then fall back to a scale-indexed effective-field architecture, not pretend the compactification survived `open-hypothesis`.

At the cosmological layer, the falsifier is observational degeneracy or contradiction. The dark-energy sector must remain consistent with $w=-1$ and precision expansion data. The spatial-vacuum dark-matter sector must match structure formation, lensing, CMB anisotropies, and halo phenomenology. If it is indistinguishable from CDM in all observables, it may be a reinterpretation rather than a new theory. If it differs, the differences must match data. A close background fraction is not enough `derived-under-assumptions`.

At the $G_2$ layer, the falsifier is overextension from algebra to geometry. The traceless decomposition can be right while the holonomy story is wrong. If no compact $G_2$ metric or representation-theoretic derivation links the biological $\delta W$ sector to $X_7$, the result should be presented as a useful algebraic compression of BRECVEMA couplings. That would still be valuable, but it would no longer support compactification rhetoric `derived-under-assumptions`.

This layered falsification programme has a virtue: it lets partial success matter. A failed cosmology would not erase the organism-scale field model. A failed threshold interpretation would not erase the Hopfield landscape. A failed physical compactification would not erase the type-isomorphism exercise. The price of such resilience is honesty about labels. Only a programme that knows where it can fail can know what it has established.

## What Would Make the Volume Worth Returning To

The decisive future document would not be another manifesto. It would be a table of operators. For each scale it would list $L_\sigma$, domain, signature, source, boundary condition, response kernel, observable, proof status, and falsifier. Beside it would be a dependency graph: which cosmological claims require compactification, which organism claims require only effective dynamics, which formal claims require axioms, and which simulations require particular baselines. Such a document would make [T]-Theory easier to attack, and therefore more credible `interpretive`.

The second decisive document would be a null-results ledger. If an instrument fails to detect a predicted coupling, write it down. If a classical algorithm crosses the QUANT barrier, write it down. If an updated cosmological parameter worsens the ratio, write it down. If a Lean theorem proves less than the prose implied, write it down. A theory of response should itself respond to failed perturbations. Otherwise the field language becomes immunising rather than scientific `open-hypothesis`.

The third decisive document would be a measured perturbation experiment at organism scale. It need not mention M-theory. It could simply infer a low-dimensional affective landscape, perturb it, and test whether the Green-kernel/Hopfield model predicts the resulting trajectory. If that experiment worked, the physics of the book would have a foothold independent of the speculative high-energy and cosmological extensions. If it failed cleanly, the programme would learn where its first effective variable choice went wrong `open-hypothesis`.

## Ledger

| Claim | Label | Source |
|---|---|---|
| A physics of felt state needs operators, couplings, sources, and observables. | `interpretive` | Physics-volume argument |
| The programme currently has useful formal scaffolding and simulations. | `derived-under-assumptions` | Embedded papers |
| Type/product facts do not establish physical compactification. | `interpretive` | `MTheoryIsomorphism.lean` and M-theory caveats |
| Cosmological fractions require perturbation-level development. | `open-hypothesis` | P21/P22 |
| QUANT-EXP-1 should be scaled and hardware-tested only with simulation boundaries intact. | `simulated` | Quantum Soma paper |
| Experience-as-intrinsic-field remains outside what physics formalism alone establishes. | `open-hypothesis` | Philosophy boundary |

# Evidence Ledger

| Claim | Label | Source |
|---|---|---|
| The master equation used throughout the volume is a Green-function response form, not a single identical physical medium. | `interpretive` | USF and zUSF papers |
| The affective finite model uses Hopfield energy {{Eq hopfield-energy}}. | `kernel-verified` | Soma-Field paper |
| `somaField_iso_mtheory` proves a Lean product/type round-trip. | `kernel-verified` | `MTheoryIsomorphism.lean` |
| The product/type isomorphism is not a physical M-theory compactification. | `interpretive` | `MTheoryIsomorphism.lean` and M-theory caveats |
| The product sector is formal; compact $G_2$ holonomy is an open physical hypothesis. | `open-hypothesis` | MTheory and G2 papers |
| OS results are imported OSforGFF theorem applications to the Gaussian free field. | `kernel-verified` | `USF_OSAxioms.lean` |
| Identifying that Gaussian free field with the physical USF is an interpretive model step. | `interpretive` | OS proof boundary |
| `consciousness_dichotomy` proves an order split around $\sqrt2$. | `kernel-verified` | `UniversalSomaticField.lean` |
| Consciousness as a calibrated limbic phase transition remains unmeasured. | `open-hypothesis` | USF/zUSF papers |
| QUANT-EXP-1 is an exact 8-qubit statevector simulation. | `simulated` | Quantum Soma paper |
| QUANT-EXP-1 does not provide hardware evidence, therapy evidence, or runtime advantage. | `simulated` | Quantum Soma limitations |
| P21 identifies $\Lambda$ with a vacuum amplitude, not a naive ZPE sum. | `interpretive` | Cosmological-constant paper |
| With $H_0=67.36$, P21 gives $\Lambda_{\mathrm{USF}}\approx1.01\times10^{-52}\,\mathrm{m}^{-2}$ versus $\Lambda_{\mathrm{obs}}\approx1.09\times10^{-52}\,\mathrm{m}^{-2}$. | `kernel-verified` | Cosmological-constant paper |
| $\Lambda$ is constant in the model; $\Omega_\Lambda(z)$ is a changing density ratio. | `kernel-verified` | P21 model reading |
| $\Omega_{\mathrm{DM}}=3/11$ is an arithmetic sector-counting result. | `kernel-verified` | `CosmologicalConstant.lean` |
| Dark-matter clustering, neutrality, and pressurelessness depend on local-geometry and KK assumptions. | `open-hypothesis` | Dark Matter paper |
| $W_8=(6/5)I_8+\delta W$ with traceless $\delta W$ is an algebraic decomposition. | `kernel-verified` | G2 paper; `BRECVEMAVariational.lean` |
| The 48.4 per cent symmetry-breaking number is model-specific to the chosen BRECVEMA matrix. | `kernel-verified` | G2 paper |
| No real `sorry` remains in the programme's own Lean (five were closed in {{When no-real-sorry}}); axioms remain. | `empirical-result` | Lean proof-file audit |
| `FieldAxioms.lean` is an axiom registry, not a theorem file about the world. | `derived-under-assumptions` | `FieldAxioms.lean` |
| Direct detection of a somatic tensor remains an undeveloped experimental problem. | `open-hypothesis` | Conclusion and paper limitations |
| Perturbative cosmology for P21/P22 remains to be done. | `open-hypothesis` | P21/P22 falsification sections |
| Off the origin Yukawa's $e^{-mr}/r$ solves the radial equation $G'' + (2/r)G' = m^2 G$ and falls by $e$ over $1/m$. | `kernel-verified` | `SkyJudge.lean` |
| With the charged pion's mass the Yukawa range $\hbar c/m_\pi c^2$ is $1.41\,\mathrm{fm}$. | `sourced` | PDG 2024; `SkyJudge.lean` |
| The matter share $7/22$ lies within $2\sigma$ of P-ACT's $\Omega_m$. | `empirical-result` | ACT DR6; `SkyJudge.lean` |
| No DESI DR2 combination prefers evolving dark energy at P21's $5\sigma$. | `empirical-result` | DESI DR2; `SkyJudge.lean` |
| With P-ACT-LB's $\Omega_m$ error, $3/11$ is still more than $3.5\sigma$ from $\Omega_c$ (not registered). | `empirical-result` | ACT DR6; `SkyJudge.lean` |
| The partition against the sky: $7/22$ agrees with the CMB alone and misses with DESI; $7/11$, $3/11$ and $1/22$ miss; $w=-1$ passes $5\sigma$, not $3\sigma$. | `empirical-result` | ACT DR6, DESI DR2; `SkyJudge.lean` |
| Twenty equal steps between fixed ends have their step fixed by the ends: $\Lambda_Z$ carries nothing beyond $H_0$. | `kernel-verified` | `ZoomJudge.lean` |
| The zoom against the dial: four levels within two decades of the ladder; the slope 2.70 decades per step, 11.5 per cent below 3.05. | `kernel-verified` | `TTLib.Levels`; `ZoomJudge.lean` |
| The Bohr radius $\hbar c/(m_e c^2 \alpha)$ is $5.29\times10^{-11}$ m: a scale set by a coupling. | `kernel-verified` | CODATA 2018; `ZoomJudge.lean` |
| The one-loop running of $\alpha$ solves its flow: the inverse coupling falls linearly in the log of the scale, its slope set by the particles lighter than the scale. | `kernel-verified` | `Running.lean` |
| The charged leptons' leading-log share of $1/\alpha$'s fall to the Z lies between 4.7 and 4.9, about half of it. | `kernel-verified` | PDG; `Running.lean` |
| Overdamped, the slow rate $r = \gamma/2 - \sqrt{\gamma^2/4 - m^2}$ is a root of $r^2 - \gamma r + m^2$. | `kernel-verified` | `Slowing.lean` |
| Overdamped, the memory time $1/r$ lies between $\gamma/(2m^2)$ and $\gamma/m^2$. | `kernel-verified` | `Slowing.lean` |
| At critical damping the memory time is $1/(kv)$: the cheatsheet's $\tau_m$ is this special case. | `kernel-verified` | `Slowing.lean` |
| As the mass vanishes, memory time grows as $\xi^2$: dynamic exponent $z = 2$ (mean-field model A). | `kernel-verified` | `Slowing.lean`; Hohenberg and Halperin |
| Below $\kappa_c$ the squared mass closes linearly, $k^2 - \kappa W = W(\kappa_c - \kappa)$. | `kernel-verified` | `Critical.lean` |
| With damping, the memory time diverges as $(\kappa_c - \kappa)^{-1}$ at the critical coupling. | `kernel-verified` | `Critical.lean` |
| Whichever mechanism is the real unit, the closest $G_2$-invariant matrix to $W_8$ is $\tfrac65 I_8$. | `kernel-verified` | `G2Reading.lean` |
| $\delta W$ is exactly $W_8$'s off-diagonal part: its 48.4 per cent is the couplings' share of the norm. | `kernel-verified` | `G2Reading.lean` |
| The anneal's uniform start already has Awe-dominant probability $1/4$, above the 0.2 success line. | `kernel-verified` | `Landscape.lean` |
| The minimum energy is held by 24 states with Awe and Grief on; the Awe state alone is not a minimum. | `kernel-verified` | `Landscape.lean` |
| At the paper's total time the anneal ends in the ground space with probability below one half: it is not adiabatic. | `simulated` | `QuantumJudge.lean` |
| A slower anneal ends more in the Awe basin (0.41, 0.88, 0.9999 at total times 1, 10, 100); from a random bitstring, cold classical runs reach Awe in 46 of 64 seeds. | `simulated` | `QuantumJudge.lean` |
| From the Fear state no cold classical run reaches Awe, as the paper found. | `simulated` | `QuantumJudge.lean` |
| On 18 random landscapes of 6-10 modes, classical runs from random starts beat the anneal on every one. | `simulated` | `ScalingJudge.lean` |
| The floors' quality factors span more than six orders of magnitude: no common response shape in scale time. | `empirical-result` | `ScaleTime.lean` |
| The thesis as far as it is proved: the Yukawa form; memory $1/m$ at critical damping, growing as $1/m^2$; the gap closing linearly at the critical coupling. | `kernel-verified` | `Thesis.lean` |
| With no mass the master equation's static response is Newton's $1/r$. | `kernel-verified` | `GravityJudge.lean` |
| With the zoom's $k(\sigma)$ as gravity's mass, the planets could not orbit and the graviton bound fails up to the galactic halo: gravity's $k$ is zero, not the zoom's. | `empirical-result` | Will 2014; GWTC-3; `GravityJudge.lean` |
| Causality: with damping and a mass, every pole of the damped mode's response lies below the real axis, the premise of Kramers-Kronig; a pole's imaginary part is its decay rate. | `kernel-verified` | Response and Fluctuation; `Physics.Response` |

## The ledger against the model {.unnumbered}

Each row of the Evidence Ledger: its labels against the state the Lean model computes for it (`TTLib.Books.Physics`; the verdicts as in the verification report, `docs/VERIFICATION.md`). Generated when the book is built: nothing in this table is typed.

::: {.model-ledger ledger="TTLib.Books.Physics.ledger"}
:::

::: {.book-papers}
\appendix

# The Papers {.unnumbered}

The nine papers the chapter "What the Papers Contribute" introduces, as published, each in its own voice. Their claims are read through this book's evidence labels and its ledger.

{{AddPaper ../../paper/soma/soma-field-paper/soma-field-paper.md}}

{{AddPaper ../../paper/soma/quantum-soma-penrose/quantum-soma-penrose.md}}

{{AddPaper ../../paper/soma/universal-somatic-field/universal-somatic-field.md}}

{{AddPaper ../../paper/soma/zoomable-somatic-field/zoomable-somatic-field.md}}

{{AddPaper ../../paper/soma/cosmological-constant-derivation/cosmological-constant-derivation.md}}

{{AddPaper ../../paper/soma/dark-matter-spatial-vacuum/dark-matter-spatial-vacuum.md}}

{{AddPaper ../../paper/soma/g2-symmetry-breaking/g2-symmetry-breaking.md}}

{{AddPaper ../../paper/soma/usf-euclidean-qft/usf-euclidean-qft.md}}

{{AddPaper ../../paper/soma/usf-interacting-qft/usf-interacting-qft.md}}

:::

# [T]-Theory Cheatsheet

The cheatsheet gives the compact version of the field vocabulary used in this book: propagators, scale levels, evidence labels, and the distinction between formal theorem, model assumption, simulation, and empirical result. Read it as a map of claims, not as a substitute for the boundary conditions and caveats in the chapters above.

{{AddBooklet ../bld/booklet-physics.pdf recto}}
