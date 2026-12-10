/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Each level's profile: its languages, and whether it talks to itself about itself (ISS-163)

The 31 levels' profiles, read by each philosophy's test (`TTLib.Chapters.Subjects`): the interactions that dominate
a level's structure (its physical language), its sign code if any (its sign language), whether it holds a self-model
(a sign standing for its own state, read by it to steer: feedback alone, a thermostat's or a planet's chemistry, is
not one), how integrated its parts are, whether it has a workspace its whole can use, whether the books claim their
threshold there, whether it keeps an autonomous self (a Markov blanket kept up by acting; Kirchhoff et al. 2018),
and its horizon. Every value is interpretive (its `label`): a reading of the level's own mind row and the sources its
`note` names. Lean data read by Lean (the author, 10 Dec: "lean and lean makes more sense"): written here once,
on 10 Dec 2026, from the `profile:` each level's YAML held (registry/levels), which no longer holds it.
-/

namespace TTLib.Profiles

/-- A yes, no, partly or unknown. -/
inductive Tri where
  | yes | partly | no | unknown
  deriving DecidableEq, Repr

/-- How tightly a level's parts constrain its whole. -/
inductive Grade where
  | low | medium | high
  deriving DecidableEq, Repr

/-- The interactions that dominate a level's structure. -/
inductive Force where
  | planck | strong | weak | em | gravity
  deriving DecidableEq, Repr

/-- A level's profile. -/
structure Profile where
  id : String
  code : String
  name : String
  forces : List Force
  signs : String
  selfTalk : Tri
  integration : Grade
  workspace : Tri
  threshold : Tri
  blanket : Tri
  horizon : String
  label : String
  note : String

/-- The levels' profiles, smallest to largest. -/
def all : List Profile := [
  { id := "quantum-foam", code := "QF", name := "Quantum Foam",
    forces := [.planck], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "quantum gravity's regime; no structure to carry a sign" },
  { id := "string-boundary", code := "SB", name := "String / Planck Boundary",
    forces := [.planck], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "mode bookkeeping only (its mind row)" },
  { id := "nuclear", code := "NU", name := "Nuclear",
    forces := [.strong, .weak], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "bound by the strong force; scattering is not signalling" },
  { id := "atomic", code := "AT", name := "Atomic",
    forces := [.em], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "electromagnetism and quantum mechanics: the chemistry's language begins here" },
  { id := "molecular", code := "MO", name := "Molecular",
    forces := [.em], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "the genetic code is written in molecules but read by cells: the code is the cell's" },
  { id := "cellular-synaptic", code := "CS", name := "Cellular / Synaptic",
    forces := [.em], signs := "molecular and bioelectric (cell signalling, the genetic code, synapses)",
    selfTalk := .partly, integration := .medium, workspace := .no,
    threshold := .no, blanket := .yes, horizon := "the cell's chemical surroundings, seconds to hours",
    label := "interpretive",
    note := "the first codes (biosemiotics); a cell senses and regulates its own state, a minimal self-model at most (Levin's minimal agency)" },
  { id := "local-circuit", code := "LC", name := "Local Circuit",
    forces := [.em], signs := "neural (spikes and their timing)",
    selfTalk := .no, integration := .medium, workspace := .no,
    threshold := .no, blanket := .no, horizon := "milliseconds to seconds",
    label := "interpretive",
    note := "routing and integration, no model of the circuit itself (its mind row: not reportable awareness)" },
  { id := "whole-brain-cemi", code := "WB", name := "Whole Brain / CEMI",
    forces := [.em], signs := "neural, and the field's own (the books' CEMI reading)",
    selfTalk := .yes, integration := .high, workspace := .yes,
    threshold := .yes, blanket := .yes, horizon := "a lifetime of memory and plans",
    label := "interpretive",
    note := "the self-model and the global workspace live here; the books' threshold is claimed here, an open hypothesis" },
  { id := "animal-swarm", code := "AS", name := "Animal Swarm",
    forces := [.em, .gravity], signs := "cues (alarm calls, pheromones, motion)",
    selfTalk := .no, integration := .medium, workspace := .no,
    threshold := .no, blanket := .partly, horizon := "seconds to a migration",
    label := "interpretive",
    note := "scale-free correlations without a group self-model (its mind row: no group subject)" },
  { id := "bird", code := "BD", name := "Bird",
    forces := [.em, .gravity], signs := "song, calls and display",
    selfTalk := .yes, integration := .high, workspace := .yes,
    threshold := .unknown, blanket := .yes, horizon := "a season, a route",
    label := "interpretive",
    note := "a body schema and self-monitoring; birds among the animals the 2024 New York Declaration on Animal Consciousness names; the books neither claim nor deny their threshold (its mind row: not a claim about human-like mind)" },
  { id := "flock", code := "FL", name := "Flock",
    forces := [.em, .gravity], signs := "cues (seven neighbours)",
    selfTalk := .no, integration := .medium, workspace := .no,
    threshold := .no, blanket := .partly, horizon := "seconds to a roost",
    label := "interpretive",
    note := "alignment without a flock self-model (its mind row)" },
  { id := "human-vertebrate", code := "HV", name := "Human / Vertebrate",
    forces := [.em, .gravity], signs := "language, gesture, and the other four modes of inner experience",
    selfTalk := .yes, integration := .high, workspace := .yes,
    threshold := .yes, blanket := .yes, horizon := "a lifetime and beyond (plans, writing)",
    label := "interpretive",
    note := "the person: speech to others and to itself; the books' threshold claimed (open hypothesis)" },
  { id := "dyad", code := "DY", name := "Dyad",
    forces := [.em], signs := "language and gesture between two",
    selfTalk := .partly, integration := .medium, workspace := .no,
    threshold := .no, blanket := .partly, horizon := "a relationship's span",
    label := "interpretive",
    note := "a couple talks about itself, but the books do not merge two persons into one subject (its mind row; the Philosophy book)" },
  { id := "human-group", code := "HG", name := "Small Group / Crowd / Assembly",
    forces := [.em], signs := "language, ritual and roles",
    selfTalk := .partly, integration := .medium, workspace := .partly,
    threshold := .no, blanket := .partly, horizon := "a meeting to a tradition",
    label := "interpretive",
    note := "a group reviews itself; each person feels, the group coordinates (its mind row)" },
  { id := "colony-roost", code := "CR", name := "Colony / Roost",
    forces := [.em, .gravity], signs := "cues and calls",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .partly, horizon := "a season, site fidelity",
    label := "interpretive",
    note := "colony memory is routine, not a self-model (its mind row)" },
  { id := "compact-object", code := "CO", name := "Compact Object",
    forces := [.gravity, .strong], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "horizon bookkeeping only" },
  { id := "society-city", code := "SC", name := "Society / City",
    forces := [.em], signs := "symbolic and institutional (language, media, money, law)",
    selfTalk := .yes, integration := .medium, workspace := .partly,
    threshold := .no, blanket := .partly, horizon := "decades to centuries",
    label := "interpretive",
    note := "a city keeps statistics and news about itself and steers by them: it talks to itself about itself, yet its parts are loosely integrated and the books claim no city mind" },
  { id := "regional-institutional", code := "RI", name := "Regional / Institutional",
    forces := [.em], signs := "institutional (law, writing, records, audits)",
    selfTalk := .yes, integration := .medium, workspace := .partly,
    threshold := .no, blanket := .partly, horizon := "generations",
    label := "interpretive",
    note := "institutions report on and audit themselves; institutional memory is not feeling (its mind row)" },
  { id := "geological", code := "GE", name := "Geological",
    forces := [.gravity, .em], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "stress stored and released: memory, not a sign" },
  { id := "civilisational-solar", code := "CV", name := "Civilisational / Solar",
    forces := [.em, .gravity], signs := "technological (global communication, science, records)",
    selfTalk := .partly, integration := .low, workspace := .partly,
    threshold := .no, blanket := .partly, horizon := "centuries, and the first plans beyond a planet",
    label := "interpretive",
    note := "a level of two substrates (civilisations, orbital systems); the technosphere's record of itself is the candidate planetary self-model (Frank, Grinspoon and Walker 2022)" },
  { id := "planetary", code := "PL", name := "Planetary",
    forces := [.gravity, .em], signs := "none known (the biosphere's chemistry couples; it does not signal)",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .partly, horizon := "none",
    label := "interpretive",
    note := "living by feedback (Gaia: self-regulation) but no self-model: the biologist's 'living' without 'conscious'; the self-model it may grow is the technosphere's (the civilisational level)" },
  { id := "orbital-system", code := "OS", name := "Orbital System",
    forces := [.gravity], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "resonance history, not cognition (its mind row)" },
  { id := "species-stellar", code := "SP", name := "Species / Stellar",
    forces := [.gravity, .em], signs := "the genetic code across generations (a lineage); none for a stellar neighbourhood",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "evolutionary time",
    label := "interpretive",
    note := "a level of two substrates; a lineage remembers but does not model itself" },
  { id := "stellar", code := "ST", name := "Stellar",
    forces := [.gravity, .strong, .em], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "fusion held by gravity; mode memory, no subject" },
  { id := "stellar-cluster", code := "SL", name := "Stellar / Cluster",
    forces := [.gravity], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "orbital memory (its mind row)" },
  { id := "galactic-disc", code := "GD", name := "Galactic Disc",
    forces := [.gravity, .em], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "density waves: an attractor, not a sign" },
  { id := "galactic-halo", code := "GH", name := "Galactic Halo",
    forces := [.gravity], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "inferred mass distribution" },
  { id := "galaxy-cluster", code := "GC", name := "Galaxy Cluster",
    forces := [.gravity], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "merger history: memory, not awareness" },
  { id := "cosmic-filaments", code := "CF", name := "Cosmic Filaments",
    forces := [.gravity], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "the cosmic web's threads resemble neural networks in structure (Vazza and Feletti 2020), but a signal along one takes hundreds of millions of years" },
  { id := "cosmic-web", code := "CW", name := "Cosmic Web",
    forces := [.gravity], signs := "none",
    selfTalk := .no, integration := .low, workspace := .no,
    threshold := .no, blanket := .no, horizon := "none",
    label := "interpretive",
    note := "topology preserved from the first perturbations" },
  { id := "observable-universe", code := "OU", name := "Observable Universe",
    forces := [.gravity], signs := "none known",
    selfTalk := .unknown, integration := .low, workspace := .no,
    threshold := .unknown, blanket := .no, horizon := "the age of the universe",
    label := "interpretive",
    note := "gravity is its physical language; no sign code is known, and none has been looked for: the books keep a self-aware cosmos an open hypothesis (its mind row)" }
]

theorem every_level : all.length = 31 := by decide

end TTLib.Profiles
