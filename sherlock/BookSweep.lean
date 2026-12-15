/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Chat
import Chats

/-!
# The chats against a book (ISS-114, dev-done point 7; ISS-176)

Before a book goes to the author's reading, the chats are asked what they hold for it that is not done: every thread
that touches the book, by its topic tags or by a word in its topic, and whose disposition is neither implemented nor
discarded (queued, parked, untriaged). Each is then triaged by hand: into the book, its Future Work, or declined with
the reason. The author, 12 Dec 2026, on his helicopter orchestra, found in a June chat and in no book: "how could you
have found that without me ... and then apply that logic, to the books as we do them".

Run by `make -C sherlock book-sweep`. The chats are private: this file names them by time stamp and thread id only;
the threads' topics are printed to the console, never written into U.
-/
namespace BookSweep

open Chat

/-- A book's reach into the chats: its topic tags, and the words that mark its matter in a thread's topic. -/
structure Spec where
  book : String
  tags : List String
  words : List String

def lower (s : String) : String := s.map Char.toLower

/-- Whether `w` occurs in `s`, ignoring case. -/
def hasWord (s w : String) : Bool := ((lower s).splitOn (lower w)).length > 1

/-- A thread not yet done: neither implemented nor discarded. -/
def pending (t : Thread) : Bool :=
  match t.disposition with
  | .implemented _ => false
  | .discarded _ => false
  | _ => true

def touches (s : Spec) (t : Thread) : Bool :=
  t.topics.any (s.tags.contains ·) || s.words.any (hasWord t.topic ·)

/-- The pending threads that touch a book, as (date, chat file, thread id). -/
def sweep (cs : List Chat) (s : Spec) : List (String × String × String) :=
  cs.flatMap fun c => ((c.threads.filter fun t => pending t && touches s t).map fun t => (c.date, c.file, t.id))

/-- The same, with each thread's topic, for the console. -/
def sweepTopics (cs : List Chat) (s : Spec) : List (String × String × String) :=
  cs.flatMap fun c => ((c.threads.filter fun t => pending t && touches s t).map fun t => (c.date, t.id, t.topic))

def geophysics : Spec :=
  ⟨"Geophysics", [], ["earthquake", "seism", "geolog", "rock", "crust", "volcan", "glacier", "Glarus", "Alps",
    "alpine", "mountain", "landscape", "terrain", "geophys", "tectonic"]⟩

def physics : Spec :=
  ⟨"Physics", ["Physics", "Einstein", "EinsteinBacktest"], ["quantum", "gravity", "cosmolog", "M-theory",
    "string theory", "Penrose", "propagator", "Green's function", "dark matter", "dark energy"]⟩

def philosophy : Spec :=
  ⟨"Philosophy", ["Philosophy", "History", "EpistemicGrades"], ["Russell", "conscious", "qualia", "Nagel",
    "Chalmers", "metaphys", "ontolog", "Plato", "Kant", "Spinoza", "phenomen", "free will"]⟩

def complexSystems : Spec :=
  ⟨"Complex Systems", ["CombineModels"], ["swarm", "flock", "murmuration", "emergen", "critical", "tipping",
    "phase transition", "network", "scale-free", "self-organ", "collective", "parakeet", "helicopter"]⟩

def musicArts : Spec :=
  ⟨"Music and Arts", ["Music"], ["music", "orchestra", "song", "Ableton", "art", "painting", "film", "helicopter"]⟩

def formalMathematics : Spec :=
  ⟨"Formal Mathematics", ["LeanModelOfDocument", "Equations", "OpenCycInLean", "Lake", "EpistemicGrades"],
    ["Lean", "proof", "theorem", "axiom", "sorry", "type theory", "HoTT", "category", "Mathlib", "kernel",
    "dependent type", "topolog", "homotop", "isomorph", "formalis", "formaliz"]⟩

def computerScience : Spec :=
  ⟨"Computer Science", ["VSCodePlugin", "Lake", "Engineering"], ["algorithm", "compiler", "automat", "Turing",
    "lambda", "type theory", "DSL", "neural net", "quantum comput", "qubit", "circuit", "logic gate", "complexity",
    "machine learning", "transformer", "string diagram", "process calcul", "state machine", "Hopfield"]⟩

def neuroscience : Spec :=
  ⟨"Neuroscience", [], ["neuro", "brain", "cortex", "limbic", "amygdala", "thalamus", "interocept", "vagus", "vagal",
    "EEG", "fMRI", "neuron", "synap", "dopamin", "Hopfield", "predictive", "Friston", "Damasio", "heart rate", "HRV",
    "prefrontal", "insula", "hippocamp"]⟩

def astrophysicsCosmology : Spec :=
  ⟨"Astrophysics and Cosmology", ["Einstein", "EinsteinBacktest"], ["cosmos", "cosmic", "universe", "galax", "stellar",
    "black hole", "LIGO", "gravitational wave", "gravity", "dark matter", "dark energy", "Big Bang", "rubber ball",
    "planet", "orbit", "Hubble", "pulsar", "NANOGrav", "SpaceEngine", "observatory", "telescope", "nebula",
    "supernova", "astro", "expansion", "redshift", "inflation", "Lambda", "galaxy", "first second",
    "Planck epoch", "symmetry breaking", "cosmic string", "monopole", "CMB", "nucleosynthesis", "Penrose", "Weyl",
    "entropy", "arrow of time", "time zero"]⟩

def books : List Spec :=
  [geophysics, physics, philosophy, complexSystems, musicArts, formalMathematics, computerScience, neuroscience,
   astrophysicsCosmology]

/-- The acceptance test: the author's helicopter orchestra (5 Jun 2026), queued and in no book, is found for the music
    book without being looked for. -/
def found (s : Spec) (stamp id : String) : Bool :=
  (sweep Chats.all s).any fun (_, f, i) => f.startsWith stamp && i == id

end BookSweep
