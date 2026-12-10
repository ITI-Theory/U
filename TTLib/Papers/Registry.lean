/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Concepts.Scale

/-!
# The papers, defined (ISS-141, box 9)

The author, 9 Dec: "maybe paper.yaml should be generated from lean model ttlib? ... yes pls". What a paper is (its
id, its slug, its title and the title inside it, its discipline, its level) is defined here, once; where and how it
is published (its DOI, its Zenodo status, its PDF, its NotebookLM pack) is Dist's record. `make ttlib` writes
`TTLib/data/papers.json`; `make ttlib-check` holds both mirrors of the registry (Dist/PAPERS.yaml,
registry/papers.yaml) to it. How many papers there are is computed here, not typed: `{{Val papers}}`,
`{{Val programme-papers}}` (the numbered ones; SH1 is the checker's).
-/

namespace TTLib.Papers

open Lean

/-- A paper, as the theory knows it. -/
structure Paper where
  id : String
  slug : String
  title : String
  sourceTitle : Option String := none
  discipline : String
  level : String

/-- The programme's papers, in the registry's order. -/
def registry : List Paper := [
  { id := "P1", slug := "soma-field-paper",
    title := "The Soma-Field: A Wave-Based Model of Emotional Dynamics", sourceTitle := some "The Soma-Field: A Wave-Based Model of Emotional Dynamics and Its Clinical Implications",
    discipline := "Computational / theoretical psychology", level := "masters" },
  { id := "P2", slug := "quantum-soma-penrose",
    title := "Quantum Topology and Trauma: From The Emperor's New Mind to a Testable Model of Attractor Reachability",
    discipline := "Computational physics; quantum annealing simulation", level := "masters" },
  { id := "P3", slug := "mathematical-co-identification",
    title := "Mathematical Co-identification: A Method for Structural Import Across Scientific Domains", sourceTitle := some "Mathematical Co-identification: A Method for Structural Import Across Scientific Domains",
    discipline := "Philosophy of science; methodology", level := "masters" },
  { id := "P4", slug := "soma-field-synthesis",
    title := "The Soma-Field Research Programme: Method, Model, and Computational Test",
    discipline := "Programme overview", level := "masters" },
  { id := "P5", slug := "soma-physical-substrate",
    title := "The Physical Substrate of the Soma-Field",
    discipline := "Psychophysiology; interoception", level := "masters" },
  { id := "P6", slug := "soma-field-book",
    title := "A Voyage into Trauma: The Soma-Field as Lived Experience", sourceTitle := some "A Voyage into Trauma",
    discipline := "Autoethnography; trauma studies", level := "undergraduate" },
  { id := "P7", slug := "soma-field-patient-pov",
    title := "Field Notes from the Inside: A Patient Perspective on the Soma-Field", sourceTitle := some "Field Notes from the Inside: A Patient-Constructed Model of Emotional Dynamics",
    discipline := "Lived-experience research; autoethnography", level := "masters" },
  { id := "P8", slug := "the-tensor",
    title := "The Tensor: Formal Structure of the Universal Somatic Field", sourceTitle := some "The Tensor",
    discipline := "Art theory; mathematical aesthetics", level := "undergraduate-masters" },
  { id := "P9", slug := "music-affect-dynamics",
    title := "Music-Induced Affect Dynamics: A Soma-Field Model of the BRECVEMA Mechanisms", sourceTitle := some "A Dynamical Field Model of Music-Induced Affect: Beyond the Valence–Arousal Circumplex",
    discipline := "Music psychology; affective modelling", level := "masters" },
  { id := "P10", slug := "soma-temporal-dynamics",
    title := "Temporal Dynamics of the Universal Somatic Field: Retarded Propagators, Transition Rates, and the Memory of Feeling",
    discipline := "Dynamical systems; mathematical psychology", level := "masters" },
  { id := "P11", slug := "zoomable-somatic-field",
    title := "The Zoomable Universal Somatic Field: A Scale-Invariant Green's Function Architecture", sourceTitle := some "The Zoomable Universal Somatic Field: A Scale-Invariant Green's Function Architecture Unifying Quantum, Biological, and Cosmological Dynamics",
    discipline := "Theoretical physics; complex systems", level := "masters-phd-proposal" },
  { id := "P12", slug := "experimental-validation",
    title := "Experimental Benchmarks for the Universal Somatic Field Framework",
    discipline := "Experimental design; computational benchmarking", level := "masters" },
  { id := "P13", slug := "missing-limbic-layer",
    title := "The Missing Limbic Layer: A Somatic Field Extension of Hopfield Networks via the Correspondence Principle",
    discipline := "Machine learning; neural networks", level := "masters" },
  { id := "P14", slug := "usf-euclidean-qft",
    title := "The Universal Somatic Field as a Euclidean Quantum Field Theory: Osterwalder–Schrader Axiom Verification via Lean 4",
    discipline := "Mathematical physics", level := "masters" },
  { id := "P15", slug := "usf-interacting-qft",
    title := "Towards the Osterwalder–Schrader Axioms for the Interacting Universal Somatic Field: A Proof Programme under Hopfield Coupling",
    discipline := "Mathematical physics", level := "phd-programme" },
  { id := "P16", slug := "geographic-somatic-field",
    title := "The Geographic Somatic Field: Scale-Invariant Wave Propagation in Human Landscapes",
    discipline := "Human geography; social physics", level := "undergraduate-masters" },
  { id := "P17", slug := "gestalt-field-dynamics",
    title := "The Mathematical Foundations of Gestalt Field Dynamics: Formalising the Soma-Field via Russellian Neutral Monism",
    discipline := "Psychotherapy theory; philosophy", level := "masters" },
  { id := "P18", slug := "preverbal-manifold",
    title := "The Pre-Verbal Manifold: A Soma-Field Case Study of Acquired Neurodevelopmental Phenotypes", sourceTitle := some "The Pre-Verbal Manifold",
    discipline := "Developmental psychology; N=1 case study", level := "masters" },
  { id := "P19", slug := "swarm-propagator",
    title := "Single-Step Multi-Agent Coordination via Green's Function Propagators: A Macroscopic Brane Projection Framework",
    discipline := "Distributed systems; swarm robotics", level := "undergraduate-masters" },
  { id := "P20", slug := "universal-somatic-field",
    title := "The Universal Somatic Field: Green's Functions as Scale-Invariant Oscillators across the Twenty-One Levels of the Universal Catalogue",
    discipline := "Theoretical physics; consciousness studies", level := "masters-phd-proposal" },
  { id := "P21", slug := "cosmological-constant-derivation",
    title := "The Cosmological Constant as the Vacuum Amplitude of the Universal Somatic Field",
    discipline := "Cosmology (speculative)", level := "masters" },
  { id := "P22", slug := "dark-matter-spatial-vacuum",
    title := "Dark Matter as the Spatial Vacuum of the Universal Somatic Field: Ω_DM = 3/11",
    discipline := "Cosmology (speculative)", level := "masters" },
  { id := "P23", slug := "ttheory-phenomena",
    title := "The [T]-Theory Phenomena: Self-Propagating Field Dynamics and the Cultural Programme",
    discipline := "Philosophy; cultural theory", level := "masters" },
  { id := "P24", slug := "g2-symmetry-breaking",
    title := "G₂ Symmetry Breaking in the Universal Somatic Field: The Biological Emotional Attractor and Geometric Ideal",
    discipline := "Algebra; mathematical physics", level := "masters" },
  { id := "P25", slug := "path-sensitive-transitions",
    title := "Path-Sensitive Transition Dynamics: From Local Barriers to Distributed Action Costs in [T]-Theory",
    discipline := "Dynamical systems; clinical theory", level := "masters" },
  { id := "SH1", slug := "sherlock-compiler",
    title := "Sherlock: A Neuro-Symbolic Compiler for Natural Language",
    discipline := "Knowledge representation; automated reasoning", level := "masters" },
  { id := "P26", slug := "compose-once-play-live",
    title := "Compose Once, Play Live: An Emotional Score Compiled to Picture and Sound",
    discipline := "Music and media arts; affective computing", level := "masters" }
]

theorem ids_unique : (registry.map (·.id)).Nodup := by decide

theorem slugs_unique : (registry.map (·.slug)).Nodup := by decide

/-- A numbered paper of the programme (`P1` … `P26`); SH1 is the checker's own paper. -/
def Paper.numbered (p : Paper) : Bool := p.id.startsWith "P" && (p.id.drop 1).all Char.isDigit

/-- The counts the documents cite. -/
def values : List Value := [
  ⟨"papers", registry.length, "the programme's papers in the registry, the checker's (SH1) among them"⟩,
  ⟨"programme-papers", (registry.filter (·.numbered)).length, "the numbered papers, P1 onwards"⟩]

#guard values.map (·.value) == [27, 26]

def Paper.toJson (p : Paper) : Json :=
  Json.mkObj ([("id", Json.str p.id), ("slug", Json.str p.slug), ("title", Json.str p.title)] ++
    (p.sourceTitle.map fun t => [("source_title", Json.str t)]).getD [] ++
    [("discipline", Json.str p.discipline), ("level", Json.str p.level)])

end TTLib.Papers
