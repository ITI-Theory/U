/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Concepts.Levels
import TTLib.Equations

/-!
# The series: Book 0 to Book 16, its volumes, each book's cheat sheet

The fractal thesis as a hierarchy: the series holds its books in order (Book 0, The Evolution, then the sixteen
domain books); a book belongs to one of the three volumes (or none); a domain book has its cheat sheet, the
booklet's field notes and its "why". Each sheet places its book on the dial by TTLib's level ids, never by a typed
number: the author, 10 Dec ("bye bye yaml, hello lean"), after the sheets were found on an older 20-step ladder
("Scale 12: National Institutional Field"; on the dial, society is level 9). Each book's levels are its placement
of 13 Oct (ISS-083, the fractal manifest's, on the Atlas's 31 levels; the author, 11 Dec: that placement wins). Its equation is the catalogue's,
or a one-line tagline where the book's identity is a law, not an equation (9 Dec).

Translated once (11 Dec) from Dist/PAPERS.yaml (green_id, audience, hud_*), books/T-Theory/books.yaml (why,
field_notes) and the fractal manifest (volumes), which said the same things three times; TTLib holds them now:
`make ttlib` writes TTLib/data/books.json, the cheat sheets print from it, and `make ttlib-check` holds the three
files to it (TTLib/Tools/BooksCheck.lean) until they are generated from it. Dist keeps the publishing facts.
-/

namespace TTLib.Books.Series

open TTLib

/-- A domain book's cheat sheet: who it is for, where on the dial it works, its equation and its field notes, and in
four books a one-line remark (the booklets' historical observation). -/
structure Sheet where
  reader : String
  gid : String
  levels : List String
  scope : String
  equation : Option String
  line : Option String
  operator : String
  invariant : String
  observable : String
  status : String
  prose : String
  gap : String
  solution : String
  remark : Option String := none
  deriving Repr

/-- A level's name: its profile's on the dial, else the Atlas's. -/
def levelName (id : String) : String :=
  match Profiles.all.find? (·.id == id) with
  | some p => p.name
  | none => ((Levels.atlasOnly.find? (·.id == id)).map (·.name)).getD id

/-- A level's smallest length (a power of ten in metres), to order a book's levels by size. -/
def lengthOf (id : String) : Int :=
  match Levels.extent id with
  | some e => e.lengthLo
  | none => ((Levels.atlasOnly.find? (·.id == id)).map (·.extent.lengthLo)).getD 0

/-- A level in words: "level 9 Society / City" on the dial, its name alone off it. -/
def levelText (id : String) : String :=
  match Levels.coordinate id with
  | some n => s!"level {n} {levelName id}"
  | none => levelName id

/-- The first letter in capitals. -/
def capitalised (t : String) : String :=
  match t.toList with
  | c :: rest => String.ofList (c.toUpper :: rest)
  | [] => t

/-- "a", "a and b", "a, b and c". -/
def joined : List String → String
  | [] => ""
  | [a] => a
  | [a, b] => s!"{a} and {b}"
  | a :: rest => s!"{a}, {joined rest}"

/-- Where a sheet works, in words, written here (the books' zoom notes cite it mid-sentence,
`{{Book folder | form=placement}}`): its levels from the smallest to the largest (up to three named; more as a run),
the whole dial, or off it (a book about code, not a size). -/
def Sheet.placement (s : Sheet) : String :=
  let sorted := s.levels.mergeSort fun a b => decide (lengthOf a ≤ lengthOf b)
  if s.levels.isEmpty then "off the dial"
  else if s.levels == Levels.atlas then s!"all {Levels.atlas.length} levels of the Atlas"
  else if s.levels == Levels.order then "levels 0 to 20, the whole dial"
  else if sorted.length ≤ 3 then joined (sorted.map levelText)
  else s!"{sorted.length} levels, from {levelText (sorted.headD "")} to {levelText (sorted.getLast?.getD "")}"

/-- A G-ID's name and its term, either side of its dash ("The Social Propagator", "Gᵢⱼ as the interaction kernel
between agents"): the sheets' headings cite the name, their lines the term (`{{Book folder | form=gid_name}}`). -/
def Sheet.gidName (s : Sheet) : String := (s.gid.splitOn " — ").headD s.gid
def Sheet.gidTerm (s : Sheet) : String := " — ".intercalate ((s.gid.splitOn " — ").drop 1)

/-- The placement with the book's own scope (the cheat sheets' SCALE and Dist's `hud_scale` print it). -/
def Sheet.scale (s : Sheet) : String := s!"{capitalised s.placement} ({s.scope})"

/-- A book of the series. `folder` is its source under books/T-Theory; `pdf` its build's name. -/
structure Book where
  number : Nat
  id : String
  folder : String
  pdf : String
  title : String
  spine : String
  volume : Option Nat
  sheet : Option Sheet
  deriving Repr

/-- A volume of the fractal thesis. -/
structure Volume where
  number : Nat
  title : String
  subtitle : String
  deriving Repr

def volumes : List Volume := [
  ⟨1, "[T]-Theory: The Fractal Thesis — Volume I: Cosmos and Matter", "Gateway · Physics · Mathematics · Computing · Complex Systems · Geophysics · Cosmos"⟩,
  ⟨2, "[T]-Theory: The Fractal Thesis — Volume II: Mind and Body", "Neuroscience · Philosophy · Trauma · Rewiring"⟩,
  ⟨3, "[T]-Theory: The Fractal Thesis — Volume III: Culture and Society", "Music and the Arts · Society · Economics · Law · PPE"⟩
]

/-- Book 0 (the author, 10 Dec: "phase dot compressed is naturally book 0"): the chats condensed, how it came about.
Not yet in Dist (ISS-141 box 9); no volume, no cheat sheet. -/
def evolution : Book where
  number := 0
  id := "C2-book-00"
  folder := "evolution"
  pdf := "book-evolution"
  title := "[T]-Theory: The Evolution"
  spine := "EVOLUTION"
  volume := none
  sheet := none

/-- Book 1. -/
def gateway : Book where
  number := 1
  id := "C2-book-01"
  folder := "gateway"
  pdf := "book-gateway"
  title := "[T]-Theory: A Universal Field Theory of Mind, Body, and Cosmos"
  spine := "GATEWAY"
  volume := some 1
  sheet := some {
    reader := "The Generalist"
    gid := "The Universal Propagator — G(x,x’) at the Hubble scale"
    levels := Levels.atlas
    scope := "from the quantum foam to the cosmological horizon"
    equation := some "master-helmholtz"
    line := none
    operator := "Universal Green Propagator"
    invariant := "One response grammar across physical, somatic, and collective scales"
    observable := "Cross-scale response and correlation structure"
    status := "Programme map; cross-domain identifications remain hypotheses."
    prose := "The same question links a guitar string, a felt emotion, a social encounter, and the night sky: if something happens here, what is felt there? [T]-Theory treats that question as a field problem and gives a reader one equation from which to enter the whole programme."
    gap := "Traditional AI and psychology often model valuation and limbic dynamics separately from field response."
    solution := "Frame the Universal Somatic Field as an 11-dimensional modelling scaffold, built bottom up, that implements heterotic M-theory's bosonic structure (a Lean instance), not a physical identity."
    remark := some "They saw a guitar string. I heard the music." }

/-- Book 2. -/
def physics : Book where
  number := 2
  id := "C2-book-02"
  folder := "physics"
  pdf := "book-physics"
  title := "[T]-Theory: Physics"
  spine := "PHYSICS"
  volume := some 1
  sheet := some {
    reader := "Astrophysicist"
    gid := "The Master Green’s Function — L_σ G_σ = δ as a response convention"
    levels := ["quantum-foam", "string-boundary", "nuclear", "atomic", "stellar", "galactic-disc", "galactic-halo", "galaxy-cluster", "cosmic-filaments", "cosmic-web", "observable-universe"]
    scope := "from the Planck scale to the cosmological"
    equation := some "master-helmholtz"
    line := none
    operator := "Relativistic Green function"
    invariant := "Propagator form under stated scale-map assumptions"
    observable := "Mode spectrum, correlation length, and model-derived density comparisons"
    status := "Formal model structure checks; physical identification needs measurement."
    prose := "A Green's function is not just a technical solution; it is the most direct account of how a disturbance becomes an effect. [T]-Theory uses that common response law to connect field theory, compactification, and the cosmological questions of dark energy and dark matter."
    gap := "Standard physics does not treat first-person experience as an operationally measured field variable."
    solution := "Use the somatic tensor Phi as a proposed modelling field with Lagrangian, propagator, and symmetry terms whose physical interpretation remains open." }

/-- Book 5. -/
def complexSystems : Book where
  number := 5
  id := "C2-book-05"
  folder := "complex-systems"
  pdf := "book-complex-systems"
  title := "[T]-Theory: Complex Systems"
  spine := "COMPLEX"
  volume := some 1
  sheet := some {
    reader := "Network Researcher"
    gid := "Scale-Invariant Propagator — G invariant under RG flow: a declared response form kept under coarse-graining, not an identity across substrates"
    levels := ["animal-swarm", "flock", "colony-roost", "human-group", "society-city", "regional-institutional", "geological", "planetary"]
    scope := "swarms, flocks and colonies, crowds, cities and regions, the Earth and the planet"
    equation := none
    line := some "Gs approximately Gs+1 near a renormalisation fixed point"
    operator := "Functorial Green transformation"
    invariant := "Typed proofs preserve declared field constraints"
    observable := "Kernel-checked theorems, coordination accuracy, and collective criticality"
    status := "Kernel checks model structure; universality remains empirical."
    prose := "Complex systems become more legible when many local interactions are read through response kernels. [T]-Theory treats emergence, criticality, and long-range coordination as a proposed shared grammar, not as a proved universal law."
    gap := "Complex systems science has many recurring patterns but no settled law tying every case to one field."
    solution := "Use the Zoom Operator and renormalisation flow as a scale-map framework derived within the model assumptions." }

/-- Book 3. -/
def formalMathematics : Book where
  number := 3
  id := "C2-book-03"
  folder := "formal-mathematics"
  pdf := "book-formal-mathematics"
  title := "[T]-Theory: Mathematics"
  spine := "MATH"
  volume := some 1
  sheet := some {
    reader := "Type Theorist"
    gid := "Functorial Green’s Function — category-theoretic propagator between field spaces"
    levels := Levels.atlas
    scope := "field configurations and the type hierarchy of the levels"
    equation := none
    line := some "F : Cs -> Cs+1"
    operator := "Functorial Green transformation"
    invariant := "Structure-preserving maps between scale-indexed field spaces"
    observable := "Lean proof dependencies and transition-map coherence"
    status := "Typed structures check under stated axioms; readings remain interpretive."
    prose := "A good formal system does more than describe an idea: it makes invalid moves impossible. [T]-Theory uses dependent types, proofs, and field geometry to ask which claims about propagation survive machine checking."
    gap := "Standard formalisms rarely type experience-like claims by scale, substrate, and response rule."
    solution := "Represent proposed field layers as scale-indexed typed objects, then separate checked structure from interpretive readings of experience." }

/-- Book 8. -/
def neuroscience : Book where
  number := 8
  id := "C2-book-08"
  folder := "neuroscience"
  pdf := "book-neuroscience"
  title := "[T]-Theory: Neuroscience"
  spine := "NEURO"
  volume := some 2
  sheet := some {
    reader := "Neuroscientist"
    gid := "The Cortical EMF Propagator — macroscopic field from synchronised neural firing"
    levels := ["molecular", "cellular-synaptic", "local-circuit", "whole-brain-cemi"]
    scope := "the local circuit and the whole brain"
    equation := some "scale-length"
    line := none
    operator := "Cortical electromagnetic field propagator"
    invariant := "Synchronized local activity can be modelled as a shared macroscopic field"
    observable := "EEG coherence, phase locking, and correlation length"
    status := "CEMI/Hopfield bridge is a testable neurophysiology hypothesis."
    prose := "Neural activity is not only a collection of neurons firing; it is also a field that integrates activity across tissue and time. [T]-Theory treats the cortical electromagnetic field as a testable bridge between local signals, global coordination, and felt state."
    gap := "Neuro-instruments measure correlates of experience, not experience as a calibrated field variable."
    solution := "Model limbic dynamics as a Field-Modulated Hopfield Network that couples CEMI-like fields to attractor dynamics as a testable hypothesis." }

/-- Book 9. -/
def consciousness : Book where
  number := 9
  id := "C2-book-09"
  folder := "philosophy"
  pdf := "book-consciousness"
  title := "[T]-Theory: Philosophy"
  spine := "MIND"
  volume := some 2
  sheet := some {
    reader := "Philosopher"
    gid := "Conscious Percept Propagator Pole — threshold Tc (formal predicate kernel-verified; physical threshold open-hypothesis)"
    levels := ["cellular-synaptic", "local-circuit", "whole-brain-cemi", "human-vertebrate"]
    scope := "the whole brain; the time axis from the Big Bang to the history of philosophy"
    equation := some "memory-convolution"
    line := none
    operator := "Time-invariant response kernel K(t - t')"
    invariant := "One response grammar across eras: the parameters drift, the form of the kernel does not"
    observable := "Threshold crossing, reportable integration, and the social reception of ideas"
    status := "Formal threshold is arithmetic; consciousness reading remains open."
    prose := "Russell wrote the history of philosophy as a history of effects: what philosophers did to the societies that received them. [T]-Theory is a theory of response rather than of the push. This book reads the whole programme, and the history of philosophy with it, through one time-invariant response grammar."
    gap := "Physical description gives structure; it is silent on what that structure is like from the inside, and on when a system has a unified point of view."
    solution := "Separate one question into three: the formal threshold (checked in Lean), the physical threshold (open to measurement), and the intrinsic nature of the field (a Russellian, neutral-monist reading)."
    remark := some "Russell read philosophers as effects of their societies and causes of later ones." }

/-- Book 4. -/
def computerScience : Book where
  number := 4
  id := "C2-book-04"
  folder := "computer-science"
  pdf := "book-computer-science"
  title := "[T]-Theory: Computing"
  spine := "CS"
  volume := some 1
  sheet := some {
    reader := "Lean 4 Engineer"
    gid := "Affective State Propagator — computational kernel for agent field dynamics"
    levels := ["cellular-synaptic", "local-circuit", "animal-swarm", "flock", "human-group"]
    scope := "proof kernels, software agents, and multi-agent networks"
    equation := some "linear-update"
    line := none
    operator := "Verified affective-state transition kernel"
    invariant := "Typed proofs preserve declared constraints inside the model"
    observable := "Kernel-checked theorems, runtime cost, and coordination accuracy"
    status := "Lean checks formal kernels; agent-alignment claims remain empirical."
    prose := "Software, proof, and coordination all depend on how information moves through a structured system. [T]-Theory treats propagators as computational objects: they can be verified in Lean, tested in networks, and used to reason about collective action."
    gap := "Artificial intelligence lacks a settled formal account of valuation and motivation, which leaves alignment partly under-specified."
    solution := "Use Lean-checked kernels and simulations to formalise proposed affective-state transitions while keeping motivation claims empirical."
    remark := some "AI has had a brain since 1943. Now it has a body." }

/-- Book 12. -/
def musicArts : Book where
  number := 12
  id := "C2-book-12"
  folder := "music-arts"
  pdf := "book-music-arts"
  title := "[T]-Theory: Music and the Arts"
  spine := "MUSIC"
  volume := some 3
  sheet := some {
    reader := "The Musicologist"
    gid := "Aesthetic Field Perturbation — BRECVEMA impulse response to musical stimulus"
    levels := ["whole-brain-cemi", "human-vertebrate", "dyad", "human-group"]
    scope := "auditory stimulus, bodily response, memory, and affect"
    equation := some "affect-response"
    line := none
    operator := "BRECVEMA impulse-response propagator"
    invariant := "A stimulus couples through multiple affective pathways"
    observable := "Timing, bodily entrainment, and physiological response"
    status := "Affect dynamics model; replication and calibration remain pending."
    prose := "Music makes a field audible: rhythm, expectation, memory, and bodily response become one moving pattern. [T]-Theory treats art as an instrument for exploring affective propagation, not as decoration added after the science."
    gap := "Music psychology often classifies affect more easily than it models transitions through time."
    solution := "Model music as a somatic field perturbation where BRECVEMA mechanisms serve as candidate forcing functions." }

/-- Book 10. -/
def clinicalPsychology : Book where
  number := 10
  id := "C2-book-10"
  folder := "clinical-psychology"
  pdf := "book-clinical-psychology"
  title := "[T]-Theory: Trauma"
  spine := "TRAUMA"
  volume := some 2
  sheet := some {
    reader := "Clinical Therapist"
    gid := "Trauma-Well Resolution — escape probability from a somatic attractor basin"
    levels := ["whole-brain-cemi", "human-vertebrate", "dyad"]
    scope := "the person, the nervous system, and therapeutic time"
    equation := some "escape-probability"
    line := none
    operator := "Trauma-well escape propagator"
    invariant := "The person is not identical with the attractor landscape they traverse"
    observable := "Recovery trajectory, basin-depth proxies, and intervention response"
    status := "Clinical geometry is interpretive; care claims require validation."
    prose := "A person is not their trauma; trauma can be modelled as a constrained path through an energy landscape. [T]-Theory asks how field temperature, memory, and safe intervention change the chances of leaving a deep attractor."
    gap := "Clinical trauma models often use stuckness as a metaphor without a shared mathematical account of constrained transition."
    solution := "Treat trauma wells and winding numbers as candidate models for constrained recovery paths, not as established clinical mechanisms." }

/-- Book 11. -/
def psychiatryASD : Book where
  number := 11
  id := "C2-book-11"
  folder := "psychiatry-asd"
  pdf := "book-psychiatry-asd"
  title := "[T]-Theory: Rewiring"
  spine := "PSYCH"
  volume := some 2
  sheet := some {
    reader := "Psychiatrist"
    gid := "The Pre-Verbal Manifold — structural encoding of early life experience"
    levels := ["cellular-synaptic", "whole-brain-cemi", "human-vertebrate", "dyad"]
    scope := "the pre-verbal sensitive window and the adult phenotype"
    equation := some "developmental-weight"
    line := none
    operator := "Neurodivergent operator stack"
    invariant := "Structural modifications may be persistent yet transformable"
    observable := "Sensory thresholds (T_k), noise levels (T_eff), and trauma winding numbers"
    status := "Research lens, not diagnosis; clinical claims require validation."
    prose := "Neurodivergence and trauma need not be read only as failures of function; they can be modelled as changes in response grammar. [T]-Theory proposes operator modifications for ASC, ADHD, and C-PTSD as hypotheses, not diagnoses."
    gap := "Clinical psychiatry uses categories that can miss early developmental structure and individual response dynamics."
    solution := "Model condition-specific operator modifications to test a path from pathology language toward measurable dynamics." }

/-- Book 13. -/
def socialScience : Book where
  number := 13
  id := "C2-book-13"
  folder := "social-science"
  pdf := "book-social-science"
  title := "[T]-Theory: Society"
  spine := "SOC"
  volume := some 3
  sheet := some {
    reader := "The Sociologist"
    gid := "The Social Propagator — Gᵢⱼ as the interaction kernel between agents"
    levels := ["dyad", "human-group", "society-city", "regional-institutional"]
    scope := "community trust networks and regional identity"
    equation := some "stochastic-update"
    line := none
    operator := "Social Hopfield propagator"
    invariant := "Rapport structure may persist across group sizes"
    observable := "Synchronization rates, SQ (Social Intelligence) spectral gap, and cultural propagation speed"
    status := "Social field model; agency/history remain necessary parameters."
    prose := "Social dynamics can be modelled with propagation language when individual responses couple into group patterns. [T]-Theory treats team coordination and dialect spread as candidate societal attractors, not as settled laws."
    gap := "Sociology has rich bridges between affect and collective emergence, but no single accepted field formalism for them."
    solution := "Use scale-invariant Green-function language for social interaction kernels to test rapport, trust, and propagation as measurable analogues."
    remark := some "The radio reached forty million people. The field reached them all at once." }

/-- Book 6. -/
def geophysics : Book where
  number := 6
  id := "C2-book-06"
  folder := "geophysics"
  pdf := "book-geophysics"
  title := "[T]-Theory: Geophysics"
  spine := "GEO"
  volume := some 1
  sheet := some {
    reader := "Geophysicist"
    gid := "Tectonic Memory Propagator — fault zone memory as field pattern"
    levels := ["geological", "planetary", "orbital-system"]
    scope := "geological tectonic soma and rock strata memory"
    equation := none
    line := some "Gutenberg-Richter b measured, not derived: Switzerland 0.80 to 0.94 by protocol"
    operator := "Elastodynamic Green’s tensor (the observed law, Gutenberg-Richter, is a constraint, not derived)"
    invariant := "Fault geometry can be modelled as storing past rupture constraints"
    observable := "Seismic shock distributions and rock-strata correlations"
    status := "Geological soma is an analogy unless predictions discriminate."
    prose := "Tectonic memory can be read as a field configuration that conditions future rupture. [T]-Theory uses rock strata and seismic zones as high-scale analogues of stored patterns, not as proven somatic subjects."
    gap := "Geophysics models rupture and memory, but the proposed bridge to somatic field language remains untested."
    solution := "Read the elastodynamic Green's tensor as the programme's propagator, test its claims on public catalogues under pre-registration, and treat barrier crossing as a model of when faults fail, not of how large." }

/-- Book 7. -/
def astrophysicsCosmology : Book where
  number := 7
  id := "C2-book-07"
  folder := "astrophysics-cosmology"
  pdf := "book-astrophysics-cosmology"
  title := "[T]-Theory: Astrophysics and Cosmology"
  spine := "COSMOS"
  volume := some 1
  sheet := some {
    reader := "Astrophysicist or cosmologist"
    gid := "Cosmic Response Propagator — gravity's static and ringing response, borrowed and checked level by level"
    levels := ["planetary", "orbital-system", "stellar", "compact-object", "galactic-disc", "galactic-halo",
      "galaxy-cluster", "cosmic-filaments", "observable-universe", "cosmic-web"]
    scope := "planets, stars, black holes, galaxies, clusters and the cosmic web"
    equation := some "astro-hubble-friction"
    line := none
    operator := "The damped master equation with Hubble friction; gravity's Green's function borrowed from general relativity"
    invariant := "A mode's shape (its quality factor, its slope) is fixed by the physics; its rate is the world's"
    observable := "Rotation curves, cluster masses, ringdowns, the gravitational-wave background, the dial's own extents"
    status := "Gravity borrowed; native where physics is already a response problem; the scale from the Hubble rate held on galaxies and failed on clusters."
    prose := "The levels above the planet, where physics is strongest and the programme had said least. The book sets each level's standard law beside the grammar, checks the dial's own data, and runs registered tests on public data."
    gap := "The programme claims a dark sector of its own but states no mass for its field and no reason why its budget holds now."
    solution := "Treat each law as a plug in one socket, judge every plug on the same data under pre-registration, and let the clusters and the galaxies choose." }

/-- Book 15. -/
def law : Book where
  number := 15
  id := "C2-book-15"
  folder := "law"
  pdf := "book-law"
  title := "[T]-Theory: Law"
  spine := "LAW"
  volume := some 3
  sheet := some {
    reader := "Legal Scholar"
    gid := "The Rights Invariant — topological stability of the legal landscape"
    levels := ["society-city", "regional-institutional", "civilisational-solar"]
    scope := "the national institutional field"
    equation := some "winding-number"
    line := none
    operator := "Juridical holonomy operator (a count of turns round a loop of change)"
    invariant := "Rights are read as intended invariants under institutional deformation"
    observable := "Rule-of-law access, institutional blockage, and persistence of constraints"
    status := "Topological rights model is interpretive; legal force is institutional."
    prose := "Justice is discussed through morals, rules, and institutions; it can also be modelled as constraints on reachable social states. [T]-Theory reads rights as proposed invariants of a legal landscape, not as mathematical facts about law."
    gap := "Legal theory has many accounts of rights and power, but not a settled topological model of their stability."
    solution := "Use topological invariants and winding-number language as an interpretive model for legal constraints and institutional failure." }

/-- Book 16. -/
def ppe : Book where
  number := 16
  id := "C2-book-16"
  folder := "ppe"
  pdf := "book-ppe"
  title := "[T]-Theory: PPE"
  spine := "PPE"
  volume := some 3
  sheet := some {
    reader := "PPE Researcher"
    gid := "The Unified Mandate Propagator — cross-scale institutional coupling"
    levels := ["human-group", "society-city", "regional-institutional", "civilisational-solar"]
    scope := "from the mind to the market"
    equation := some "master-helmholtz"
    line := none
    operator := "Scale-invariant USF operator"
    invariant := "One proposed response grammar across the three pillars of PPE"
    observable := "Institutional stability, agent alignment, and cross-scale correlation"
    status := "Shared vocabulary only; normative and institutional claims need argument."
    prose := "Philosophy, politics, and economics can be read as different resolutions on coupled valuation and constraint. [T]-Theory offers PPE a shared response vocabulary without claiming the three fields are literally identical."
    gap := "PPE lacks a single formal bridge connecting subjective well-being, market signals, and institutional rules."
    solution := "Use the Zoom Operator to compare field configurations across individual, dyadic, and national scales as a modelling scaffold." }

/-- Book 14. -/
def economics : Book where
  number := 14
  id := "C2-book-14"
  folder := "economics"
  pdf := "book-economics"
  title := "[T]-Theory: Economics"
  spine := "ECON"
  volume := some 3
  sheet := some {
    reader := "Quantitative Economist"
    gid := "The Market Propagator — G as the transmission of valuation"
    levels := ["human-group", "society-city", "regional-institutional", "civilisational-solar"]
    scope := "the civilisational economic landscape"
    equation := none
    line := some "Nash(G) corresponds to argmin H(e) only for potential games"
    operator := "Economic attractor operator"
    invariant := "Valuation signals may preserve structure across trades"
    observable := "Systemic risk proximity (xi -> infinity), volatility clusters, and attractor dwell times"
    status := "Potential-game link is assumption-bound; market claims remain testable."
    prose := "Markets exchange goods, signals, and affective expectations. [T]-Theory models economic systems as high-scale fields where prices propagate valuation and stability can be studied as attractor residence."
    gap := "Some economic models idealize rational agency and under-model panic, exuberance, and herd behavior."
    solution := "Compare potential-game Nash equilibria with Hopfield minima and treat crashes as candidate critical transitions under stated assumptions." }

/-- The series in order. -/
def books : List Book :=
  [evolution, gateway, physics, formalMathematics, computerScience, complexSystems, geophysics, astrophysicsCosmology,
   neuroscience, consciousness, clinicalPsychology, psychiatryASD, musicArts, socialScience, economics, law, ppe]

/-- The counts the documents cite (`{{Val domain-books}}`, `{{Val volumes}}`, `{{Val atlas-levels}}`), computed here. -/
def values : List Value := [
  ⟨"domain-books", (books.filter (·.sheet.isSome)).length, "the fractal thesis's domain books, Book 1 to Book 16"⟩,
  ⟨"volumes", volumes.length, "the fractal thesis's volumes"⟩,
  ⟨"atlas-levels", Levels.atlas.length, "the Field Atlas's levels: the dial's and the ten off it"⟩]

#guard values.map (·.value) == [16, 3, 31]

#guard law.sheet.map (·.scale) == some
  "Level 9 Society / City, Regional / Institutional and Civilisational / Solar (the national institutional field)"

-- Every G-ID is a name and a term, one dash between them.
#guard books.all (fun b => b.sheet.all fun s => (s.gid.splitOn " — ").length == 2)

theorem books_numbered : books.map (·.number) = List.range 17 := by decide

theorem spines_distinct : (books.map (·.spine)).Nodup := by decide

theorem ids_distinct : (books.map (·.id)).Nodup := by decide

/-- Every book's volume is one of the three. -/
theorem volumes_exist : books.all (fun b => b.volume.all fun v => volumes.any (·.number == v)) = true := by decide

/-- Every sheet's levels are the Atlas's (the dial's 21 and ten more). -/
theorem levels_in_atlas :
    books.all (fun b => b.sheet.all fun s => s.levels.all (Levels.atlas.contains ·)) = true := by decide

/-- Every sheet's equation is in the catalogue. -/
theorem equations_catalogued :
    books.all (fun b => b.sheet.all fun s => s.equation.all fun e => catalogue.any (·.id == e)) = true := by
  decide

/-- A sheet has its equation or its tagline, not both. -/
theorem equation_or_line :
    books.all (fun b => b.sheet.all fun s => s.equation.isSome != s.line.isSome) = true := by decide

open Lean in
/-- What `books.json` holds: each book, its volume, and its sheet with its levels resolved (position and name). -/
def toJson : Json :=
  let str := fun (o : Option String) => (o.map Json.str).getD Json.null
  Json.arr (books.map fun b => Json.mkObj [("number", Json.num b.number), ("id", Json.str b.id),
    ("folder", Json.str b.folder), ("pdf", Json.str b.pdf), ("title", Json.str b.title), ("spine", Json.str b.spine),
    ("volume", (b.volume.map fun v => Json.num v).getD Json.null),
    ("sheet", (b.sheet.map fun s => Json.mkObj [("reader", Json.str s.reader), ("gid", Json.str s.gid),
      ("gid_name", Json.str s.gidName), ("gid_term", Json.str s.gidTerm),
      ("levels", Json.arr (s.levels.map Json.str).toArray), ("scope", Json.str s.scope),
      ("placement", Json.str s.placement), ("scale", Json.str s.scale),
      ("equation", str s.equation), ("line", str s.line), ("operator", Json.str s.operator),
      ("invariant", Json.str s.invariant), ("observable", Json.str s.observable), ("status", Json.str s.status),
      ("prose", Json.str s.prose), ("gap", Json.str s.gap), ("solution", Json.str s.solution),
      ("remark", str s.remark)]).getD Json.null)]).toArray

end TTLib.Books.Series
