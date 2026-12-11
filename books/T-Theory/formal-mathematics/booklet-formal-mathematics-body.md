::: claim-panel
::: proved
**What Lean checks here**

- `FieldLayerType`, a genuine dependent family over `ScaleStep`; `ScaleLevel := Fin 21`
- `somaField_iso_mtheory`: an encoded product round-trip, not a compactification
- `consciousness_dichotomy`: below $\sqrt2$ or at least $\sqrt2$, by `lt_or_ge`
- `W8ℝ_isHermitian`, so `somaticPropagatorPoles` are real eigenvalues
- `greens_fn_is_SHO`: the classical SHO Green identity (two branches, continuity, the unit slope jump)
- OSforGFF's five OS axioms for `mu_GFF k`; `propagator_beats_classical`: $N\cdot N < N\cdot K$ when $N < K$
- No real `sorry` since {{When no-real-sorry}}
:::

::: numerical-hits
**What is not proved**

- RG scale invariance: today it is inhabitation and interface coherence
- A compact $G_2$-holonomy $X_7$: the local geometry is axioms
- The distributional Green-to-SHO identity for the record's own $G$
- Consciousness as a biological or phenomenal threshold
- General Hopfield convergence for the affective model
- `AesopImplementsCoIdentification`: an axiom, not a theorem about Aesop

*Many advertised claims are credible proof targets, not finished results* `open-hypothesis`*.*
:::
:::

# I · The One Field Equation

Every sheet of the series carries the same equation, in the same place; this one reads it for mathematics. The
full sheet is the Gateway's (Book 1).

{{Eq master-helmholtz | where=none}}

Analytically a Green function is an inverse or fundamental solution; in the current source, `FieldEquation n` is a
designed interface. The research programme: replace prose identifications by structures whose fields state the laws.

# II · {{Book formal-mathematics | form=gid_name}}

**G-ID:** {{Book formal-mathematics | form=gid_term}} `open-hypothesis`. *Propagator* has two readings that
must not be conflated: an analytic kernel, and a functor between scale-indexed field categories. The zoom note runs
from the proof surface to the scale-indexed field surface: `ScaleLevel := Fin 21` and the `ScaleStep` constructors
from the Planck foam to the cosmic web, the whole Atlas as types.

# III · Four Levels of Every Declaration

Begin neither with cosmological numerology nor clinical vocabulary: ask what the objects are, and in which file.

1. **Definitions:** `ScaleLevel := Fin 21`; `consciousnessThreshold : Real := Real.sqrt 2`
2. **Theorems from definitions,** by `rfl` and `decide`: valuable when the definition is the object discussed
3. **Imported theorems:** Physlib's oscillator and wave equation, OSforGFF's Gaussian free field: real content
4. **Axioms:** named, typed, with a dependency surface; `FieldAxioms.lean` is a registry, not a theorem file

Lean makes the seam visible where prose slides from definition to theorem to physical conclusion. HoTT and
univalence do not license an immediate ontology of feeling: equivalent somatic structures are not thereby identical
feelings.

# IV · The Proof Surface

- **`EmotionOntology.lean`:** a final-tagless algebra `EmotionLang (r : Type)` with primitives, `blend`, `dampen`,
  `evoke`; `awe` is one syntax with several interpreters `kernel-verified`
- **`MTheoryIsomorphism.lean`:** a `SomaticOscillator` over Physlib's harmonic oscillator; `SomaField11D` a record
  of spacetime, propagator, limbic and cortex; `X7_is_7D_product`: `Module.finrank ℝ CompactX7 = 7`, flat
- **`USF_OSAxioms.lean`:** `USF_mass_identification k := k`; the OS axioms from `OSforGFF.OS.Master`; USF = GFF is
  the modelling bridge `derived-under-assumptions`
- **`Hopfield.lean` and `SomaField.lean`:** patterns `Fin D → Real`, Hebbian storage, a synchronous step; the
  eight-dimensional BRECVEMA field, `W8`, `energy8`, `fieldForce8`
- **`LimbicTunnel.lean`:** $V(x) = W(x^2-1)^2$, wells at $\pm1$, the barrier at zero, `wkbAmp`; the calculus is
  proved, the probability comparison is not
- **`SwarmPropagator.lean`:** the crossover $N\cdot N < N\cdot K$; global minimum-energy coordination rests on a
  named hypothesis, `GreenMinimises`
- **Placeholders, named:** `greens_fn_is_SHO` proved only `True` until {{When no-true-theorem}};
  `nineteen_scales_have_real_types` is `rfl` on a constant defined to be 19: audit points, not scandals

# V · Scale, Product, Threshold

Three recurrent forms, each legitimate, each easy to overread.

- **Scale:** `ScaleStep` is an inductive type whose constructors constrain pattern matching; `FieldLayerType`
  gives each step its own type. A dependent product of scale-specific modelling choices: a formal atlas, not a
  theorem of scale invariance in the renormalisation sense
- **Product:** finite function types over index sets; the "isomorphism" states one composite, and a mathematician
  expects both, or an equivalence with inverse laws
- **Threshold:** no biology; a real number is below $\sqrt2$ or at least $\sqrt2$. Easy, and it matters: a phase
  transition needs an order parameter and a threshold before hysteresis, noise and finite-size effects can be stated

# VI · Co-identification as Typed Abduction

Find the known object with the same type signature as the unknown one, then import the theorems that depend only on
that signature. Its strongest contribution is the failure protocol: units, domain and codomain, pole structure,
symmetries, variational principles, conservation laws, assumptions, predictions.

- Lean enforces transfer only for encoded hypotheses: a theorem needing `Matrix.IsHermitian` demands the proof, and
  `SomaField.lean` supplies it for `W8ℝ`
- **As a fibration:** a base of signatures, a fibre of models realising each; the method maps a phenomenon to a
  signature, then chooses a fibre and transports theorems along it
- **Graded strength:** the Hopfield import is model-supported; the M-theory import is product-level; the OSforGFF
  import is formal for the free field, its semantics a modelling step
- **The future:** a typed registry, each row a source structure, target, morphism, theorem class, hypotheses used,
  and what is left unproved

# VII · Seven Worked Objects

1. **The finite affect field:** `N8 := 8`, BRECVEMA indices, an exact rational `W8`; deterministic `step8`
2. **The emotion-language algebra:** syntax separated from interpretation
3. **The organism architecture:** `Organism4D`, `Organism7D` and the eleven-dimensional record
4. **The limbic tunnel:** the quartic double well and its WKB tunnelling probability
5. **The field-modulated Hopfield network:** at zero field it reduces to the classical network
6. **The swarm propagator:** a complexity model, message passing $N\cdot K$ against one step $N\cdot N$
7. **The OS surface:** the free-field USF as the GFF under the mass identification

**Where a mathematician can contribute:** a finite-matrix specialist can extend the spectral results; a category
theorist can replace typeclass sketches by laws; an analyst can state the distributional Green identity; a geometer
can say what a compact $G_2$ structure would require.

# VIII · Proof Status as Mathematical Content

One English phrase names at least five proof situations; the status is content, not administration.

1. **By definition:** true because the structure was encoded that way (`awe_is_universal`, the lens laws)
2. **Elementary, not definitional:** the real order (`consciousness_dichotomy`), square-root positivity, natural
   arithmetic (`propagator_beats_classical`)
3. **Imported substance:** Physlib's oscillator and wave equation, Mathlib's Hermitian eigenvalues, OSforGFF
4. **Axioms:** not illegitimate, but not evidence that the proposition holds
5. **Unfinished:** none now; five until {{When no-real-sorry}} (BRECVEMA and $G_2$, the dyadic transfer, a network
   comparison)

and a quasi-sixth, **theorem-shaped documentation**: a theorem of `True` reserves a name and locates a claim, and is
dangerous if read as proof. **The reading protocol:** the exact proposition, not the name; the proof term (`rfl`,
`simp`, `ring`, `linarith`, an import, an axiom); the axioms it rests on (`#print axioms`).

# IX · What the Checker Found

Sherlock, the programme's checker, read the books against the Lean while they were finished ({{When sherlock-built}}):

- **Prose about proofs goes stale within hours:** when the last five sorries closed, about twenty documents still
  said five remained `empirical-result`
- **"No `sorry` in my files" is not "nothing rests on `sorry`":** physlib's `Cosmology.FLRW` reached seventeen
  declarations through an import `kernel-verified`
- **Theorems of `True` look proved:** the export now flags them, and both offenders state their content
- **A check never attacked has not passed:** Moriarty plants faults one at a time and counts what is caught

A formal programme has two artefacts, the proofs and the text about them; only the first is checked by the kernel.
The second needs its own checker, and that checker its own adversary `interpretive`.

# X · Universe Levels and Self-Models

The instrument nests worlds: a mind explorer in the universe, a palace in the mind, thought bubbles in the palace.
Lean has the same hierarchy: `Type : Type` is rejected (Girard). `SomaPhilosophy.lean` states the nesting in core
Lean: `no_complete_self_model` is Cantor's diagonal argument, with no axioms; `level_up_represents` and
`nest_maps_not_territory`: each floor represents the one below injectively, and none maps onto the next
`kernel-verified`. Each floor is a map, never the territory.

# XI · Seven Open Routes

1. **Finite exact computation:** a computable rational BRECVEMA matrix beside the real one, with transfer proved
2. **Typed Green analysis:** a structure with domain, operator, function space, boundary, a distributional delta,
   and a proof that $G$ is a fundamental solution
3. **Categorical scale theory:** `ZoomStep` with laws beyond composition: does a zoom preserve solutions?
4. **Geometric honesty:** a tower from a seven-dimensional product to a compact $G_2$-holonomy manifold
5. **A formal claim ledger:** prose linked to declarations, status, dependencies, papers and falsifiers
6. **Probabilistic dynamics:** QUANT-EXP-1's state space, Hamiltonian, schedule and measurement, formally
7. **Semantics for names:** identifiers say awe, trauma, consciousness; their content is often algebra

**The axiom registry:** `PerceptIsPropagatorPole` and `AttractorIsHopfieldMinimum` are tracked propositions;
`TherapyIsRGFlow` and its kin need structures not yet built. A generated appendix would list every theorem, axiom
and proof category, and mark every conclusion that is `True`. The Lean source is authoritative; the appendix an
index.

**Theorem names are not evidence labels:** `consciousness_dichotomy` proves an order split;
`universe_is_11D_organism` constructs a record.

# XII · Notation Discipline

Around 820 al-Khwarizmi's treatise on completion and balancing gave algebra its name and its first systematic
method; notation is a historical achievement, and here it does extra work across mathematics, physics, computation
and phenomenology.

- **`USF`** the programme; **`SFT`** the finite soma-field engine; **`Field8`** the eight-component BRECVEMA field
- **Identity** means definitional or propositional equality in Lean, today, reproducibly
- **Isomorphism** means an explicit pair of maps with round-trip laws, or the weaker named round-trip, said so
- **Co-identification** means a shared type signature with the theorems that depend on it, and no more
- **Field** means a declared function on a declared domain, not an atmosphere

# XIII · The Papers Behind It

- **Mathematical Co-identification:** the method, and its failure protocol
- **The Soma-Field paper:** the affective field the files encode
- **The Universal Somatic Field** and **the Zoomable USF:** the scale index and its families
- **The Lean proofs appendix:** the map into the files; rebuild, and read theorem names in the source

# XIV · The Claims, Labelled

- Lean verifies terms against definitions, imports and axioms, not empirical adequacy: `kernel-verified`
- The scale surface has {{Val levels | form=word}} indexed positions: `kernel-verified`
- The final-tagless results by `rfl` and `decide`: `kernel-verified`
- Physlib supplies real theorem content: `kernel-verified`
- USF = GFF is the modelling bridge: `derived-under-assumptions`
- Scale invariance as inhabitation, not RG: `derived-under-assumptions`
- Full $G_2$ compactification: `open-hypothesis`
- Co-identification is useful only when assumptions transfer: `interpretive`
- QUANT-EXP-1 is simulation evidence, not a Lean proof: `simulated`
