/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Movie
import RiverFilmYaml

/-!
# The River Film, as facts (ISS-156)

The author, 3 Dec: "describe it, alongside the text we have, in Lean, not necessarily as a DSL ... `Film myMovie` or
`myMovie ∈ Film`, the old formal or type-theoretic style ... a human-readable version of the natural-language text,
even though it is in Lean ... more like N-Triples, but native Lean". Both styles, as asked:

* §1 TYPED: the film, its phases, its thresholds, its containers and its score as Lean values of plain types, read
  from the prose (paper/soma/the-tensor/the-tensor.md: Score Parameters, the Emotional Trajectory table, the Phase
  Descriptions, the Trilogy of Containers). The prose is the source.
* §2 FACTS: the same, one statement a line, in symbols (`∊` is a, `⊑` part of, `≻` follows, `⏱` at, `⇝` opens,
  `⊨` realises), for reading aloud and for the Stream Deck. Optional: §1 stands without it.
* §3 CHECKS: the prose agrees with itself (the phases tile the film; the thresholds sit where the table says), the
  facts agree with the typed layer, and the two machine copies are held to the prose: paper/proofs/Movie.lean (the
  render server's `theRiverFilm`) and registry/scores/river-film.yaml (the app's score.js). Where a copy has drifted,
  the drift is pinned as a theorem, so it shows and any further drift breaks the build. Story-time and activations are
  in hundredths (Nat), so the kernel decides the prose; the Float copies are compared by `native_decide`.
-/

-- source: paper/soma/the-tensor/the-tensor.md  (`:UscSide` in usc.nvim: the prose left, this right, each `prose:` anchor a link)
namespace RiverFilm

/-! ## §1 Typed -/

structure Film where
  title : String
  minutes : Nat
  deriving Repr

/-- The named things the film speaks of: one vocabulary for both styles. -/
inductive Thing where
  | RiverFilm | Film | Phase | Threshold | Container | Mode
  | Departure | Descent | DeepRiver | Return | Threshold₁ | Threshold₂
  | River | Body | Session
  | Safety | Fear | Curiosity | Awe | Grief | Language | Preverbal
  deriving DecidableEq, Repr

/-- A phase: its span of story-time (hundredths) and the river container's line for it. -/
structure Phase where
  id : Thing
  start : Nat
  stop : Nat
  line : String
  deriving Repr

/-- A threshold: when, the condition as the prose states it (0 to 9 scale), and the mode it opens. -/
structure Threshold where
  id : Thing
  time : Nat
  below : List (Thing × Nat)
  atLeast : List (Thing × Nat)
  opens : Thing
  deriving Repr

-- prose: "Score Parameters"
def theFilm : Film := ⟨"The River Film", 90⟩

-- prose: "Phase 1: Departure"
def departure : Phase := ⟨.Departure, 0, 25, "The boat leaves the last town. The last road disappears behind the tree line. The journey has begun."⟩
-- prose: "Phase 2: Descent"
def descent : Phase := ⟨.Descent, 25, 52, "The river narrows. Something navigable is becoming something that navigates you."⟩
-- prose: "Phase 3: The Deep River"
def deepRiver : Phase := ⟨.DeepRiver, 52, 71, "It does not speak in sentences. It does not need to."⟩
-- prose: "Phase 4: Return"
def «return» : Phase := ⟨.Return, 71, 100, "The river widens. Light returns. The world has not changed. You have."⟩
def phases : List Phase := [departure, descent, deepRiver, «return»]

-- prose: "THRESHOLD 1 at t"
def threshold₁ : Threshold := ⟨.Threshold₁, 52, [(.Safety, 2)], [(.Fear, 7)], .Awe⟩
-- prose: "THRESHOLD 2 at t"
def threshold₂ : Threshold := ⟨.Threshold₂, 71, [(.Language, 1)], [(.Preverbal, 9)], .Grief⟩
def thresholds : List Threshold := [threshold₁, threshold₂]

/-- The Trilogy of Containers: three settings, one score. -/
-- prose: "The Trilogy of Containers"
def containers : List Thing := [.River, .Body, .Session]

/-- The Emotional Trajectory, as printed: each mode at t = 0.0, 0.1, ... 1.0, on 0 (silent) to 9 (full). -/
-- prose: "EMOTIONAL SCORE: THE RIVER FILM"
def score : List (Thing × List Nat) := [
  (.Safety,    [9, 8, 7, 5, 3, 2, 1, 2, 4, 7, 9]),
  (.Fear,      [1, 1, 2, 3, 5, 7, 4, 2, 2, 1, 1]),
  (.Curiosity, [3, 5, 7, 8, 7, 5, 3, 2, 4, 6, 5]),
  (.Awe,       [1, 1, 1, 2, 3, 4, 6, 9, 7, 4, 2]),
  (.Grief,     [1, 1, 1, 1, 2, 3, 4, 4, 6, 4, 2]),
  (.Language,  [9, 9, 8, 7, 5, 3, 1, 1, 3, 7, 9]),
  (.Preverbal, [1, 1, 1, 2, 3, 5, 7, 9, 6, 3, 1])
]

/-- A mode's printed value at a tenth of story-time. -/
def value (m : Thing) (tenth : Nat) : Nat := ((score.lookup m).getD []).getD tenth 0

/-- The couplings, as printed (W*: the first mode drives the second), in hundredths. -/
-- prose: "COUPLINGS: THE RIVER FILM"
def couplings : List (Thing × Thing × Int) := [
  (.Fear, .Awe, 40), (.Awe, .Grief, 30), (.Language, .Preverbal, -60), (.Preverbal, .Language, -60),
  (.Safety, .Fear, -50), (.Fear, .Safety, -50)
]

/-! ## §2 Facts (optional notation) -/

inductive Fact where
  | isa (x k : Thing)
  | partOf (x whole : Thing)
  | follows (x y : Thing)
  | time (x : Thing) (t : Nat)
  | opens (x m : Thing)
  | realises (c film : Thing)
  deriving DecidableEq, Repr

scoped infix:50 " ∊ " => Fact.isa
scoped infix:50 " ⊑ " => Fact.partOf
scoped infix:50 " ≻ " => Fact.follows
scoped infix:50 " ⏱ " => Fact.time
scoped infix:50 " ⇝ " => Fact.opens
scoped infix:50 " ⊨ " => Fact.realises

open Thing in
/-- The River Film in one statement a line. -/
def facts : List Fact := [
  -- prose: "TITLE:"
  RiverFilm ∊ .Film,
  -- prose: "Phase 1: Departure"
  Departure ∊ .Phase,   Departure ⊑ RiverFilm,   Departure ⏱ 0,
  -- prose: "Phase 2: Descent"
  Descent ∊ .Phase,     Descent ⊑ RiverFilm,     Descent ⏱ 25,     Descent ≻ Departure,
  -- prose: "Threshold 1"
  Threshold₁ ∊ .Threshold, Threshold₁ ⊑ RiverFilm, Threshold₁ ⏱ 52, Threshold₁ ⇝ Awe,
  -- prose: "Phase 3: The Deep River"
  DeepRiver ∊ .Phase,   DeepRiver ⊑ RiverFilm,   DeepRiver ⏱ 52,   DeepRiver ≻ Descent,
  -- prose: "Threshold 2"
  Threshold₂ ∊ .Threshold, Threshold₂ ⊑ RiverFilm, Threshold₂ ⏱ 71, Threshold₂ ⇝ Grief,
  -- prose: "Phase 4: Return"
  Return ∊ .Phase,      Return ⊑ RiverFilm,      Return ⏱ 71,      Return ≻ DeepRiver,
  -- prose: "**River**"
  River ∊ .Container,   River ⊨ RiverFilm,
  -- prose: "**Body**"
  Body ∊ .Container,    Body ⊨ RiverFilm,
  -- prose: "**Session**"
  Session ∊ .Container, Session ⊨ RiverFilm,
  -- prose: "PRIMARY MODES:"
  Safety ∊ .Mode, Fear ∊ .Mode, Curiosity ∊ .Mode, Awe ∊ .Mode, Grief ∊ .Mode, Language ∊ .Mode, Preverbal ∊ .Mode
]

/-! ## §3 Checks -/

/-- The phases tile the film: the first starts at 0, each starts where the one before stops, the last stops at 1. -/
-- prose: "Phase 1: Departure"
theorem phases_tile :
    (phases.head?.map (·.start) = some 0) ∧ (phases.getLast?.map (·.stop) = some 100) ∧
    (phases.zip phases.tail).all (fun (a, b) => a.stop == b.start) = true := by decide

/-- The thresholds sit at the ends of the phases they close: Descent's and the Deep River's. -/
theorem thresholds_close_phases : threshold₁.time = descent.stop ∧ threshold₂.time = deepRiver.stop := by decide

/-- The prose agrees with its own table: at the tenth before each threshold the conditions hold (Safety 2, Fear 7 at
t = 0.5; Language 1, Pre-verbal 9 at t = 0.7), and the mode each opens rises across it. -/
-- prose: "THRESHOLD 1 at t"
theorem thresholds_hold_in_score :
    thresholds.all (fun th =>
      let k := th.time / 10
      th.below.all (fun (m, v) => value m k ≤ v) && th.atLeast.all (fun (m, v) => value m k ≥ v) &&
      decide (value th.opens (k + 1) ≥ value th.opens k)) = true := by decide

/-- The facts say what the typed layer says: every phase is a phase of the film, at its start, after the one before. -/
theorem facts_match_phases :
    phases.all (fun p => facts.contains (.isa p.id .Phase) && facts.contains (.time p.id p.start) &&
      facts.contains (.partOf p.id .RiverFilm)) = true ∧
    (phases.zip phases.tail).all (fun (a, b) => facts.contains (.follows b.id a.id)) = true := by decide

/-- ... and every threshold is at its time and opens its mode; every container realises the film. -/
theorem facts_match_thresholds :
    thresholds.all (fun th => facts.contains (.time th.id th.time) && facts.contains (.opens th.id th.opens)) = true ∧
    containers.all (fun c => facts.contains (.realises c .RiverFilm)) = true := by decide

/-! ### The machine copies against the prose -/

/-- The modes in Movie.lean's order (MovieMode.dim) and the YAML's. -/
def order : List Thing := [.Safety, .Fear, .Curiosity, .Awe, .Grief, .Language, .Preverbal]

/-- A printed value (0 to 9, 9 full activation) in hundredths of 1: `v/9`, rounded. -/
def ninths (v : Nat) : Nat := (v * 200 + 9) / 18

/-- Where a copy's keyframes differ from the printed table: (mode, tenth, the prose /9, the copy), in hundredths. -/
def driftOf (copy : List (Nat × List Nat)) : List (Thing × Nat × Nat × Nat) :=
  (List.range 11).flatMap fun k =>
    let row := ((copy.find? (·.1 == k * 10)).map (·.2)).getD []
    (order.zip (List.range 7)).filterMap fun (m, i) =>
      let p := ninths (value m k)
      let c := row.getD i 0
      if p == c then none else some (m, k, p, c)

def hundredths (x : Float) : Nat := (x * 100).round.toUInt64.toNat

def movieKeyframes : List (Nat × List Nat) :=
  theRiverFilm.keyframes.toList.map fun kf => (hundredths kf.t, (kf.e.toList.take 7).map hundredths)

/-- Movie.lean has the prose's title and its two thresholds at the prose's times. -/
theorem movie_title_thresholds :
    theRiverFilm.title == theFilm.title &&
    (theRiverFilm.thresholds.toList.map (hundredths ·.storyTime)) == thresholds.map (·.time) := by native_decide

/-- The YAML has the prose's title, length and threshold times; its phases start where the prose's do (the two after a
threshold one hundredth later, so the cue falls after the hold). -/
theorem yaml_title_thresholds :
    RiverFilmYaml.title == theFilm.title && RiverFilmYaml.minutes == theFilm.minutes &&
    RiverFilmYaml.thresholds.map (·.2) == thresholds.map (·.time) := by native_decide

/-- The copies agree with the prose at every tenth. Until 9 Dec they had drifted in eleven places from t = 0.7 on
(pinned as `drift_pinned`, 3 Dec), and read the table as tenths (0.9 for 9). The author, 9 Dec: P8 is the score; the
copies are generated from it (sherlock/film_from_prose.py), its 0 to 9 read as ninths (9 is full activation). -/
theorem no_drift : driftOf movieKeyframes = [] ∧ driftOf RiverFilmYaml.keyframes = [] := by native_decide

/-- A weight in hundredths, signed. -/
def centi (x : Float) : Int :=
  if x < 0 then -(((-x) * 100).round.toUInt64.toNat : Int) else ((x * 100).round.toUInt64.toNat : Int)

/-- The YAML's names for the modes. -/
def yamlId : Thing → String
  | .Safety => "S" | .Fear => "F" | .Curiosity => "C" | .Awe => "A" | .Grief => "G" | .Language => "L"
  | .Preverbal => "PV" | _ => ""

/-- The couplings: the prose's six (written in on 9 Dec, the author's call: all six), and both copies have them, in
the prose's order and weights. -/
theorem couplings_agree :
    RiverFilmYaml.coupling == couplings.map (fun (a, b, w) => (yamlId a, yamlId b, w)) &&
    (theRiverFilm.coupling.toList.map (centi ·.weight)) == couplings.map (·.2.2) := by native_decide

end RiverFilm
