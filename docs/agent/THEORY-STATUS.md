# Theory Status Ledger

Use these labels in all proposals and drafts. A label describes the evidence
state; it is not a rhetorical flourish.

| Label | Meaning |
|---|---|
| `kernel-verified` | A named Lean theorem compiles without `sorry` in the named proof surface. |
| `derived-under-assumptions` | A mathematical result follows from explicitly stated assumptions, axioms, or model choices. |
| `simulated` | A computational model or numerical experiment produced the stated output. |
| `empirical-result` | A documented measurement or experiment produced the stated result. |
| `interpretive` | A conceptual mapping, explanatory reading, or philosophical position. |
| `open-hypothesis` | A proposed claim with a stated path to formal or empirical discrimination. |

Visual Operator badges map onto these labels: `FORMAL` means
`kernel-verified` with a named file and theorem; `SOURCED` means a named paper,
cheat sheet, or citation; `INTERPRETIVE` means `interpretive` or
`open-hypothesis`.

## What a Lean Theorem Establishes

The kernel checks a formal statement against its definitions and axioms. It
does not check that the definitions mean what the prose says. The standard
example is `UniversalSomaticField.lean`:

```lean
noncomputable def consciousnessThreshold : ℝ := Real.sqrt 2
def isConscious (φ : LimbicAmplitude) : Prop := consciousnessThreshold ≤ φ
theorem consciousness_dichotomy (φ) : isPreconscious φ ∨ isConscious φ :=
  lt_or_ge φ consciousnessThreshold
```

This is `kernel-verified` as a statement about real numbers. That consciousness
is a threshold crossing of a limbic amplitude is `open-hypothesis`: it needs an
operational measure and empirical calibration of the threshold.

## Proof Surface Facts (checked in source, 2026-10-01; not rebuilt)

- Toolchain `leanprover/lean4:v4.33.0`; direct dependencies are Mathlib and
  Physlib (v4.33.0) and OSforGFF (upstream commit plus the one-line patch in
  `lean/patches/v4.33/`, upstream PR mrdouglasny/OSforGFF#22). Aesop arrives
  transitively through Mathlib. `lake build` builds all 25 proof libraries.
- `paper/FieldAxioms.lean` is an axiom registry (20 axioms), for example
  percept-as-propagator-pole and attractor-as-Hopfield-minimum. Results that
  depend on it are `derived-under-assumptions`, not `kernel-verified` facts
  about the world.
- No real `sorry` in the programme's own Lean (the five in
  `BRECVEMAVariational.lean`, `DyadicField.lean` and `SomaNetwork.lean` were
  closed in October 2026), no theorem of `True`, and nothing resting on
  `sorryAx`: ScaleUniverse used physlib's `Cosmology.FLRW`, still a `sorry`
  placeholder, and now uses its own `FLRWData` instead. Axioms remain: "everything is proved" is still wrong.
- Many theorems are true by definition, `rfl`, `decide`, or arithmetic. Label
  them as such when they are cited in prose.
- `MTheoryIsomorphism.somaField_iso_mtheory` is a type/product isomorphism,
  not a physical M-theory derivation.
- The Osterwalder-Schrader results apply imported OSforGFF theorems to the
  Gaussian free field; identifying that field with the USF is interpretive.

## Core Evidence Boundaries

- QUANT-EXP-1 is an exact 8-qubit (256-state) statevector simulation; no
  quantum hardware was used. It shows model-class reachability, not runtime
  advantage, therapy, or consciousness.
- Cosmological numbers ($\Omega_\Lambda = 7/11$, $\Omega_{DM} = 3/11$) are
  model-derived comparisons that depend on named compactification and GR
  axioms. They are not independent confirmation.
- M-theory compactification, the Universal Somatic Field, and cross-scale
  mappings keep their stated assumptions. Distinguish analogy,
  mathematical co-identification, and identity.
- Clinical, trauma, and lived-experience language (including the author's N=1
  case) is testimony and hypothesis, not established medical mechanism.
- Chat and notebook material is research history. AI-generated hashes,
  certificates, citations, and "verified" or "production" claims are discarded
  unless confirmed in the repository.

## Outside Evidence Cited by the Programme

- Ansell and Kovács, Communications Physics 7, 184 (2024), `ansell2024universal`:
  `empirical-result`. Cellular brain anatomy (human, mouse, fruit fly; volumetric
  reconstructions) shows signatures of **structural** criticality, with critical
  exponents consistent between organisms (γ/ν ≈ 1.25, η ≈ 0.7, τ ≈ 2.2; neurons'
  fractal dimension typically 1.1 to 1.9). What it does **not** show: dynamical
  criticality, a threshold of consciousness, or anything about the Universal
  Somatic Field. Reading it as support for the programme's threshold (T_c = √2)
  and its thought avalanches (slope about −3/2, `check:explorer`) is
  `interpretive`: structure near a phase transition, and our model's dynamics at
  one, are different claims. The Soma Machine uses its exponents to tune the
  BRANCHING generator (ISS-159); that the generator matches them is checked in
  Lean (`sherlock/Generators.lean`) as arithmetic on the published means.
- Murray, PNAS 12, 207 (1926), `murray1926physiological`: `empirical-result` with a
  derivation. A vessel tree that moves blood for the least work (pumping against
  friction, plus the cost of the blood's volume) has, at every fork, the parent's
  radius cubed equal to the children's summed; measured trees follow it closely
  in the smaller arteries. The Soma Machine's TUBES generator (ISS-159) builds its
  arteries and its mantle plumes by it; that the generator holds it is checked
  (`murray_symmetric` in `sherlock/Generators.lean`, and each world measures its
  own forks). That mantle plumes obey the same law is **not** claimed: the plumes
  borrow the shape (`interpretive`, a picture of the same rule at the other end).

## Current Open Extension

`ISS-035` proposes path-sensitive transition dynamics. It extends, rather than
replaces, the energy-landscape account:

- A local barrier describes the cost of a state change at a point in state space.
- A path-sensitive account asks whether cumulative action or coordination cost
  across many constrained micro-transitions limits the transition.
- Candidate formalisms include minimum-action and stochastic-path models; a
  literal Feynman path integral is not assumed.
- This is an `open-hypothesis` until its state space, action functional,
  predictions, and discriminating evidence are defined.

## Required Wording Discipline

Every new book section, app explanation, Atlas panel, or agent report must
distinguish:

1. what the source explicitly proves or measures;
2. what follows under stated assumptions;
3. what is an interpretation;
4. what remains an open research proposal.