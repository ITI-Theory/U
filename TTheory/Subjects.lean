/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import LevelProfilesData

/-!
# When is a level a subject? Each philosophy's test over the levels' profiles (ISS-163)

The author, 8 Dec: what is the language of each level, and when is a level a subject rather than an aggregate:
"a thing must talk to itself about itself ... I can go with that ... supposing my choice was wrong? ... can't we have
a pluggable philosophy object?". Each of the 31 levels has a profile (`registry/levels/<id>.yaml`, `profile:`,
read by `sherlock/subjects.py` into `LevelProfilesData`): the interactions that dominate its structure (its physical
language), its sign code if any (its sign language), whether it holds a self-model (a sign standing for its own state,
read by it to steer: feedback alone, a thermostat's or a planet's chemistry, is not one), how integrated its parts
are, whether it has a workspace its whole can use, and whether the books claim their threshold there. Every value is
interpretive: a reading of the level's own mind row and the sources its note names.

A **plug** is a philosophy's test, three-valued (a subject, an aggregate, open), stated precisely enough to compute.
Like a microtheory, each is a context: inside one the verdicts are consistent; two plugs that disagree are two
contexts, not a contradiction. The default is the author's (self-talk). Where serious plugs disagree is the research
map: the levels a theory of consciousness has to argue about. Run with `make -C sherlock subjects`
(`lake env lean TTheory/Subjects.lean` after `lake build LevelProfilesData`); not imported by `TTheory`, since its data
is generated. Compiled (`native_decide`).
-/

namespace TTheory.Subjects

open LevelProfilesData

/-- A yes, no, partly (the profile's "partial") or unknown, as a profile says it. -/
inductive Tri where
  | yes | partly | no | unknown
  deriving DecidableEq, Repr

/-- How tightly a level's parts constrain its whole. -/
inductive Grade where
  | low | medium | high
  deriving DecidableEq, Repr

/-- A plug's verdict on a level. -/
inductive Verdict where
  | subject | aggregate | «open»
  deriving DecidableEq, Repr

def Tri.read : String → Option Tri
  | "yes" => some .yes | "partial" => some .partly | "no" => some .no | "unknown" => some .unknown | _ => none

def Grade.read : String → Option Grade
  | "low" => some .low | "medium" => some .medium | "high" => some .high | _ => none

/-- A level's profile, read. -/
structure Profile where
  id : String
  code : String
  forces : List String
  signs : String
  selfTalk : Tri
  integration : Grade
  workspace : Tri
  threshold : Tri
  blanket : Tri

/-- A row read into a profile, or nothing if a value is not one of the words. -/
def Profile.read (r : Row) : Option Profile := do
  pure ⟨r.id, r.code, r.forces, r.signs, ← Tri.read r.selfTalk, ← Grade.read r.integration,
    ← Tri.read r.workspace, ← Tri.read r.threshold, ← Tri.read r.blanket⟩

/-- The levels' profiles, smallest to largest. -/
def profiles : List Profile := rows.filterMap Profile.read

/-- The forces a profile may name. -/
def forceWords : List String := ["planck", "strong", "weak", "em", "gravity"]

/-- Every level has a profile, every value one of the words, every force a known one. -/
theorem every_level_read :
    (rows.length, profiles.length, rows.all (·.forces.all forceWords.contains)) = (31, 31, true) := by
  native_decide

def Tri.verdict : Tri → Verdict
  | .yes => .subject | .no => .aggregate | _ => .open

/-- A philosophy's test. -/
structure Plug where
  name : String
  says : String
  test : Profile → Verdict

/-- The author's default: a subject talks to itself about itself (a self-model). -/
def selfTalk : Plug := ⟨"self-talk", "a self-model: a sign standing for its own state, read by it to steer",
  fun p => p.selfTalk.verdict⟩

/-- Self-talk, and parts integrated enough to be one: both, or neither. -/
def selfTalkIntegrated : Plug := ⟨"self-talk + integration", "a self-model in a tightly integrated whole",
  fun p => match p.selfTalk, p.integration with
    | .yes, .high => .subject
    | .no, _ => .aggregate
    | _, .low => .aggregate
    | _, _ => .open⟩

/-- The books' own: an integrated field mode above threshold (the Philosophy book, the Soma-Field paper). -/
def threshold : Plug := ⟨"threshold (the books')", "an ordered field mode above threshold", fun p => p.threshold.verdict⟩

/-- Integrated Information Theory, as far as integration can be read: high a subject, low an aggregate. -/
def iit : Plug := ⟨"IIT", "integrated information above a cut-off", fun p => match p.integration with
  | .high => .subject | .medium => .open | .low => .aggregate⟩

/-- Global workspace theory: a broadcast its whole can use. -/
def workspace : Plug := ⟨"global workspace", "a broadcast the whole system can use", fun p => p.workspace.verdict⟩

/-- A self, not necessarily a conscious one: a Markov blanket kept up by acting, far from equilibrium (Friston 2013;
Kirchhoff et al. 2018). Living levels yes; collectives of the living, and the planet's biosphere, open. -/
def markovBlanket : Plug := ⟨"Markov blanket (a self)", "an autonomous self: a blanket kept up by acting",
  fun p => p.blanket.verdict⟩

/-- Panpsychism: everything has an experiential aspect, however small. -/
def panpsychism : Plug := ⟨"panpsychism", "every level, a little", fun _ => .subject⟩

/-- Cosmopsychism: one subject, the whole; every part an aspect of it, not a subject of its own. -/
def cosmopsychism : Plug := ⟨"cosmopsychism", "only the whole", fun p =>
  if p.id == "observable-universe" then .subject else .aggregate⟩

/-- Illusionism: no level has what introspection says it has. -/
def illusionism : Plug := ⟨"illusionism", "none, as described", fun _ => .aggregate⟩

/-- The plugs, the author's first. -/
def plugs : List Plug :=
  [selfTalk, selfTalkIntegrated, threshold, iit, workspace, markovBlanket, panpsychism, cosmopsychism, illusionism]

/-- The plugs that test a profile for consciousness (the blanket tests for a self; the others say the same of
every level). -/
def serious : List Plug := [selfTalk, selfTalkIntegrated, threshold, iit, workspace]

def under (pl : Plug) (v : Verdict) : List String := (profiles.filter (pl.test · == v)).map (·.code)

/-- The levels on which the serious plugs do not all agree. -/
def disputed : List String :=
  (profiles.filter fun p => !(serious.all fun pl => pl.test p == selfTalk.test p)).map (·.code)

/-- The books' own test reproduces the atlas's mind rows: the brain and the person, and open where the books neither
claim nor deny (the bird; the cosmos, whose self-awareness the atlas keeps an open hypothesis). -/
theorem books_threshold : (under threshold .subject, under threshold .open) = (["WB", "HV"], ["BD", "OU"]) := by
  native_decide

/-- The author's test alone admits a city and its institutions: they keep a record of themselves and steer by it. -/
theorem self_talk_subjects : under selfTalk .subject = ["WB", "BD", "HV", "SC", "RI"] := by native_decide

/-- With integration, those two become open: talking to itself about itself is not enough without being one. -/
theorem self_talk_integrated_subjects :
    (under selfTalkIntegrated .subject, under selfTalkIntegrated .open) =
      (["WB", "BD", "HV"], ["CS", "DY", "HG", "SC", "RI"]) := by native_decide

/-- The person is a subject under every test that tests anything. -/
theorem person_everywhere : serious.all (fun pl => (profiles.find? (·.code == "HV")).map pl.test == some .subject) = true := by
  native_decide

/-- The planet is living by feedback, not a subject: an aggregate under every test that tests anything (only
panpsychism and cosmopsychism, which test nothing of it, say otherwise). The biologist's "living" without "conscious". -/
theorem planet_aggregate : serious.all (fun pl => (profiles.find? (·.code == "PL")).map pl.test == some .aggregate) = true := by
  native_decide

/-- The research map: the eleven levels the tests do not agree on, from the cell to the cosmos. Everything below the
cell and between the planet and the cosmic web is an aggregate under all of them. -/
theorem disputed_levels :
    disputed = ["CS", "LC", "AS", "BD", "FL", "DY", "HG", "SC", "RI", "CV", "OU"] := by native_decide

/-- The blanket's selves: the cell, the brain, the bird, the person; every collective of the living, and the planet,
open. A self is not yet a subject: the cell is one, and the consciousness tests leave it open. -/
theorem blanket_selves :
    (under markovBlanket .subject, under markovBlanket .open) =
      (["CS", "WB", "BD", "HV"], ["AS", "FL", "DY", "HG", "CR", "SC", "RI", "CV", "PL"]) := by native_decide

-- the whole table: each plug, the levels it calls subjects, and those it leaves open
#eval plugs.map fun pl => (pl.name, under pl .subject, under pl .open)

end TTheory.Subjects
