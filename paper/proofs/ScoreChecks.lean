/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import RiverFilmYaml
import Fis2021Yaml

/-!
# Every score against itself (ISS-156: "the same fact sheet for the 2021 film")

What a score in registry/scores says (translated by `sherlock/film_yaml.py`), checked for consistency: the keyframes
run from 0 to 1 in order, a value for every mode, each within 0 to 1; the phases begin at 0 and follow in order; every
threshold is where a phase begins; every threshold's condition holds in the score at its time (the keyframe at or
before it; `rising`: the next keyframe is not lower). And whose the numbers are: the River Film's are attested by
the author (his paper's appendix), the 2021 film's are Copilot's estimate from his private notes, not attested until
he corrects them (ISS-115); pinned, so attesting it shows here. Consistency is all this proves: an estimate can be
consistent and still wrong.
-/

namespace ScoreChecks

structure Score where
  title : String
  attested : Bool
  modes : List String
  keyframes : List (Nat × List Nat)
  thresholds : List (String × Nat)
  conditions : List (String × List (String × String × Nat))
  phases : List (String × Nat)

def riverFilm : Score := ⟨RiverFilmYaml.title, RiverFilmYaml.attested, RiverFilmYaml.modes, RiverFilmYaml.keyframes,
  RiverFilmYaml.thresholds, RiverFilmYaml.conditions, RiverFilmYaml.phases⟩
def film2021 : Score := ⟨Fis2021Yaml.title, Fis2021Yaml.attested, Fis2021Yaml.modes, Fis2021Yaml.keyframes,
  Fis2021Yaml.thresholds, Fis2021Yaml.conditions, Fis2021Yaml.phases⟩
def scores : List Score := [riverFilm, film2021]

def increasing : List Nat → Bool
  | a :: b :: rest => a < b && increasing (b :: rest)
  | _ => true

/-- The keyframe at or before a time, and the one after it. -/
def frameAt (s : Score) (t : Nat) : Option (List Nat) := ((s.keyframes.filter (·.1 ≤ t)).getLast?).map (·.2)
def frameAfter (s : Score) (t : Nat) : Option (List Nat) := ((s.keyframes.filter (·.1 > t)).head?).map (·.2)

def valueIn (s : Score) (row : List Nat) (m : String) : Option Nat := (s.modes.idxOf? m).bind (row[·]?)

def clauseHolds (s : Score) (t : Nat) : String × String × Nat → Bool
  | (m, "gt", x) => ((frameAt s t).bind (valueIn s · m)).any (· > x)
  | (m, "lt", x) => ((frameAt s t).bind (valueIn s · m)).any (· < x)
  | (m, "rising", _) => match (frameAt s t).bind (valueIn s · m), (frameAfter s t).bind (valueIn s · m) with
    | some a, some b => b ≥ a
    | _, _ => false
  | _ => false

def keyframesWellFormed (s : Score) : Bool :=
  (s.keyframes.head?.map (·.1) == some 0) && (s.keyframes.getLast?.map (·.1) == some 100) &&
  increasing (s.keyframes.map (·.1)) && s.keyframes.all (fun (_, vs) => vs.length == s.modes.length && vs.all (· ≤ 100))

def phasesInOrder (s : Score) : Bool :=
  (s.phases.head?.map (·.2) == some 0) && increasing (s.phases.map (·.2)) && s.phases.all (·.2 < 100)

def thresholdsAtPhases (s : Score) : Bool := s.thresholds.all (fun (_, t) => s.phases.any (·.2 == t))

def conditionsHold (s : Score) : Bool :=
  s.thresholds.all (fun (id, t) => ((s.conditions.lookup id).getD []).all (clauseHolds s t))

theorem keyframes_well_formed : scores.all keyframesWellFormed = true := by decide
theorem phases_in_order : scores.all phasesInOrder = true := by decide
theorem thresholds_at_phases : scores.all thresholdsAtPhases = true := by decide
/-- The conditions that do not hold in their own score: one, pinned. The River Film's copies (this YAML and
Movie.lean) state Threshold 1 as Fear above 0.70; the prose says at least 7 (MovieFacts, `threshold₁`), and the
score's Fear at t = 0.5 is exactly 0.70: so the copies' strict `>` never holds at the keyframe. With the copies'
drift, the author's call (ISS-156): the prose's "at least", or the copies'. Every other condition holds. -/
def failing : List (String × String × (String × String × Nat)) :=
  scores.flatMap (fun s => s.thresholds.flatMap (fun (id, t) =>
    (((s.conditions.lookup id).getD []).filter (fun c => !clauseHolds s t c)).map (fun c => (s.title, id, c))))

theorem conditions_hold_but_one : failing = [("The River Film", "T1", ("F", "gt", 70))] := by decide

/-- Whose the numbers are: the River Film's attested, the 2021 film's an estimate (pinned). -/
theorem attestation_pinned : riverFilm.attested = true ∧ film2021.attested = false := by decide

end ScoreChecks
