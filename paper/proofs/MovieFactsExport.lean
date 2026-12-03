/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import MovieFacts

/-!
# The River Film's facts, for the app (ISS-156)

`lake env lean --run paper/proofs/MovieFactsExport.lean [OUT]` (from U, after `lake build MovieFacts`; default
`bld/film/moviefacts.json`; run by Lean's interpreter, so nothing is linked; `make -C sherlock moviefacts`): what `MovieFacts` states and checks, as
JSON for ASK SHERLOCK and the keys: the film, its phases, thresholds, containers, the printed score, every fact as a
triple with its symbol, and the checks that hold (the module builds only if they do).
-/

open RiverFilm

namespace MovieFactsExport

/-- The checks the JSON names, referred to here so a renamed or removed one stops this from compiling. -/
example : True := by
  have := @RiverFilm.phases_tile; have := @RiverFilm.thresholds_close_phases; have := @RiverFilm.thresholds_hold_in_score
  have := @RiverFilm.facts_match_phases; have := @RiverFilm.facts_match_thresholds; have := @RiverFilm.movie_title_thresholds
  have := @RiverFilm.yaml_title_thresholds; have := @RiverFilm.drift_pinned; have := @RiverFilm.couplings_pinned
  trivial

def jstr (s : String) : String := "\"" ++ (s.replace "\\" "\\\\" |>.replace "\"" "\\\"") ++ "\""
def jarr (xs : List String) : String := "[" ++ ", ".intercalate xs ++ "]"

/-- A thing's name as the prose would say it. -/
def name : Thing → String
  | .RiverFilm => "The River Film" | .Film => "film" | .Phase => "phase" | .Threshold => "threshold"
  | .Container => "container" | .Mode => "mode" | .Departure => "Departure" | .Descent => "Descent"
  | .DeepRiver => "The Deep River" | .Return => "Return" | .Threshold₁ => "Threshold 1" | .Threshold₂ => "Threshold 2"
  | .River => "River" | .Body => "Body" | .Session => "Session" | .Safety => "Safety" | .Fear => "Fear"
  | .Curiosity => "Curiosity" | .Awe => "Awe" | .Grief => "Grief" | .Language => "Language" | .Preverbal => "Pre-verbal"

/-- A fact as subject, relation (its symbol and its words), object. -/
def triple : Fact → String × String × String × String
  | .isa x k => (name x, "∊", "is a", name k)
  | .partOf x w => (name x, "⊑", "is part of", name w)
  | .follows x y => (name x, "≻", "follows", name y)
  | .time x t => (name x, "⏱", "is at story-time", s!"0.{if t < 10 then "0" else ""}{t}")
  | .opens x m => (name x, "⇝", "opens", name m)
  | .realises c f => (name c, "⊨", "realises", name f)

def t100 (n : Nat) : String := if n == 100 then "1.00" else s!"0.{if n < 10 then "0" else ""}{n}"

def main (args : List String) : IO UInt32 := do
  let out : System.FilePath := args.headD "bld/film/moviefacts.json"
  let pair (p : Thing × Nat) := jarr [jstr (name p.1), toString p.2]
  let phase (p : Phase) := "{" ++ s!"\"id\": {jstr (name p.id)}, \"start\": {t100 p.start}, \"stop\": {t100 p.stop}, \"line\": {jstr p.line}" ++ "}"
  let thr (t : Threshold) := "{" ++ s!"\"id\": {jstr (name t.id)}, \"time\": {t100 t.time}, \"below\": {jarr (t.below.map pair)}, \"atLeast\": {jarr (t.atLeast.map pair)}, \"opens\": {jstr (name t.opens)}" ++ "}"
  let fact (f : Fact) := let (s, sym, w, o) := triple f
    "{" ++ s!"\"s\": {jstr s}, \"sym\": {jstr sym}, \"rel\": {jstr w}, \"o\": {jstr o}" ++ "}"
  let checks := ["phases_tile", "thresholds_close_phases", "thresholds_hold_in_score", "facts_match_phases",
    "facts_match_thresholds", "movie_title_thresholds", "yaml_title_thresholds", "drift_pinned", "couplings_pinned"]
  let json := "{\n" ++
    s!"\"source\": \"paper/soma/the-tensor/the-tensor.md, as stated in paper/proofs/MovieFacts.lean (checked)\",\n" ++
    s!"\"film\": " ++ "{" ++ s!"\"title\": {jstr theFilm.title}, \"minutes\": {theFilm.minutes}" ++ "},\n" ++
    s!"\"phases\": {jarr (phases.map phase)},\n" ++
    s!"\"thresholds\": {jarr (thresholds.map thr)},\n" ++
    s!"\"containers\": {jarr (containers.map (jstr ∘ name))},\n" ++
    s!"\"score\": " ++ "{" ++ ", ".intercalate (score.map (fun (m, vs) => s!"{jstr (name m)}: {jarr (vs.map toString)}")) ++ "},\n" ++
    s!"\"facts\": [\n{",\n".intercalate (facts.map fact)}\n],\n" ++
    s!"\"checks\": {jarr (checks.map jstr)}\n" ++ "}\n"
  if let some dir := out.parent then IO.FS.createDirAll dir
  IO.FS.writeFile out json
  IO.println s!"wrote {out}: {phases.length} phases, {thresholds.length} thresholds, {facts.length} facts"
  return 0

end MovieFactsExport

def main (args : List String) : IO UInt32 := MovieFactsExport.main args
