/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import UsmModelData
import AudioModelData

/-!
# The audio model: a leg's audio in tabs (ISS-164, as ISS-160 for the visuals)

registry/audio.yaml, copied by `sherlock/audio.py` into `AudioModelData`; the legs are the USM's journeys
(`UsmModelData.journeys`, each pair of stops), so the audio follows the tours. Decided here:

* every journey and leg the audio names is the USM's; a movement's legs are its journey's, a leg in one movement;
* a direction's words are the record's styles; THE DIRECTION a leg plays to is its own, else its movement's, else its
  journey's (the author, 8 Dec: "per leg, and ideally an overall direction ... by movement or whatever");
* THE PRINCIPLE ("I don't just sing crap and hand it over to an AI"): no tab is made without a direction;
* the tabs in order: tab 1 first, tab 2 only once tab 1's gate has passed (the author's verdict), 3 after 2, 4 after 3;
  a voice is the author, H-AL or MOTHER; a tab has at most four versions and the one picked is one of them;
* every leg of every journey with its state, or its first gap, named.

Compiled (`native_decide`: names compared, as UsmModel's checks).
-/

open AudioModelData

namespace AudioModel

/-! ## The legs: the USM's journeys, pair by pair -/

def pairs : List String → List (String × String)
  | a :: b :: rest => (a, b) :: pairs (b :: rest)
  | _ => []

/-- Every leg of every USM journey: (journey, from, to). -/
def usmLegs : List (String × String × String) :=
  UsmModelData.journeys.flatMap fun (j, _, stops) => (pairs stops).map fun (a, b) => (j, a, b)

def isLeg (j a b : String) : Bool := usmLegs.contains (j, a, b)

/-- What the audio names that the USM does not have: a journey, a leg, a movement's leg. -/
def strays : List String :=
  (overall.filterMap fun (j, _) =>
      if UsmModelData.journeys.any (·.1 == j) then none else some s!"journey {j}") ++
  (legs.filterMap fun l => if isLeg l.journey l.src l.dst then none else some s!"{l.journey}: {l.src}>{l.dst}") ++
  (movements.flatMap fun m => m.legs.filterMap fun (a, b) =>
      if isLeg m.journey a b then none else some s!"{m.journey}/{m.id}: {a}>{b}")

theorem no_strays : strays = [] := by native_decide

/-- A leg in two movements. -/
def twice : List String := usmLegs.filterMap fun (j, a, b) =>
  if (movements.filter fun m => m.journey == j && m.legs.contains (a, b)).length > 1 then some s!"{j}: {a}>{b}"
  else none

theorem one_movement_a_leg : twice = [] := by native_decide

/-! ## The direction -/

/-- The words of every direction not in the record's styles. -/
def unknownStyles : List String :=
  ((overall.flatMap (·.2)) ++ (movements.flatMap (·.direction)) ++ (legs.flatMap (·.direction))).filter
    (!styles.contains ·)

theorem styles_known : unknownStyles = [] := by native_decide

/-- THE DIRECTION a leg plays to: its own, else its movement's, else its journey's; [] if none is set. -/
def directionIn (ov : List (String × List String)) (mv : List Movement) (lg : List Leg) (j a b : String) :
    List String :=
  let own := ((lg.find? fun l => l.journey == j && l.src == a && l.dst == b).map (·.direction)).getD []
  let mov := ((mv.find? fun m => m.journey == j && m.legs.contains (a, b)).map (·.direction)).getD []
  let all := ((ov.find? (·.1 == j)).map (·.2)).getD []
  if !own.isEmpty then own else if !mov.isEmpty then mov else all

def direction (j a b : String) : List String := directionIn overall movements legs j a b

/-- Where a leg's direction comes from: "leg", "movement", "journey", or "none". -/
def directionFrom (j a b : String) : String :=
  let own := ((legs.find? fun l => l.journey == j && l.src == a && l.dst == b).map (·.direction)).getD []
  let mov := ((movements.find? fun m => m.journey == j && m.legs.contains (a, b)).map (·.direction)).getD []
  let all := ((overall.find? (·.1 == j)).map (·.2)).getD []
  if !own.isEmpty then "leg" else if !mov.isEmpty then "movement" else if !all.isEmpty then "journey" else "none"

def movementOf (j a b : String) : String :=
  ((movements.find? fun m => m.journey == j && m.legs.contains (a, b)).map (·.id)).getD ""

/-! ## The tabs' rules -/

def tabOf (ts : List Tab) (n : Nat) : Option Tab := ts.find? (·.n == n)

/-- What is wrong with a leg's tabs, given its direction: each rule broken, named. -/
def tabFaults (dir : List String) (ts : List Tab) : List String :=
  (if !ts.isEmpty && dir.isEmpty then ["a tab made without a direction"] else []) ++
  (if (ts.map (·.n)).eraseDups.length != ts.length then ["a tab twice"] else []) ++
  ts.flatMap fun t =>
    (if t.n < 1 || t.n > 4 then [s!"tab {t.n}: no such tab"] else []) ++
    (if t.n > 1 && (tabOf ts (t.n - 1)).isNone then [s!"tab {t.n} before tab {t.n - 1}"] else []) ++
    (if t.n == 2 && ((tabOf ts 1).map (·.gate)) != some "pass" then ["tab 2 before tab 1's gate passed"] else []) ++
    (if t.n == 1 && !voices.contains t.voice then [s!"tab 1: voice '{t.voice}' unknown"] else []) ++
    (if !["none", "redo", "pass"].contains t.gate then [s!"tab {t.n}: gate '{t.gate}' unknown"] else []) ++
    (if t.versions > maxVersions then [s!"tab {t.n}: {t.versions} versions"] else []) ++
    (if t.picked > t.versions then [s!"tab {t.n}: version {t.picked} picked of {t.versions}"] else [])

def faults : List (String × String) :=
  legs.flatMap fun l => (tabFaults (direction l.journey l.src l.dst) l.tabs).map (s!"{l.journey}: {l.src}>{l.dst}", ·)

theorem rules_kept : faults = [] := by native_decide

/-! ## Each leg's state: how far it has come, or its first gap -/

def stateOf (dir : List String) (text : String) (ts : List Tab) : String :=
  if dir.isEmpty then "no direction"
  else if text == "" then "no text"
  else match tabOf ts 1 with
    | none => "tab 1 not taken"
    | some t1 =>
      if t1.gate != "pass" then (if t1.gate == "redo" then "tab 1: take it again" else "tab 1: the gate to hear")
      else match tabOf ts 2 with
        | none => "tab 2 to make"
        | some t2 => if t2.picked == 0 then "tab 2: a version to pick" else s!"sung (tab {(ts.map (·.n)).foldl max 0})"

def state (j a b : String) : String :=
  let l := legs.find? fun l => l.journey == j && l.src == a && l.dst == b
  stateOf (direction j a b) ((l.map (·.text)).getD "") ((l.map (·.tabs)).getD [])

def report : List (String × String × String × String) := usmLegs.map fun (j, a, b) => (j, a, b, state j a b)

/-- Found (8 Dec, the model's first day): every leg of both expeditions, 14, is waiting for a direction; the author
gives the first ones (ISS-164's last box), then the texts. -/
theorem all_await_direction : report.length = 14 ∧ (report.map (·.2.2.2)).eraseDups = ["no direction"] := by
  native_decide

/-! ## The rules on worked examples (the registry is empty today) -/

private def mv0 : List Movement := [{ journey := "j", id := "m", legs := [("A", "B")], direction := ["surf"] }]
private def lg0 : List Leg := [{ journey := "j", src := "B", dst := "C", direction := ["hymn"], text := "", tabs := [] }]

/-- Inheritance: a leg in a movement takes the movement's direction; a leg with its own keeps it; any other leg
takes the overall. -/
example : directionIn [("j", ["spoken-rock"])] mv0 lg0 "j" "A" "B" = ["surf"] := by native_decide
example : directionIn [("j", ["spoken-rock"])] mv0 lg0 "j" "B" "C" = ["hymn"] := by native_decide
example : directionIn [("j", ["spoken-rock"])] mv0 lg0 "j" "C" "D" = ["spoken-rock"] := by native_decide

private def t1 (g : String) : Tab := { n := 1, voice := "author", gate := g, versions := 0, picked := 0 }
private def t2 : Tab := { n := 2, voice := "", gate := "none", versions := 4, picked := 2 }

/-- The principle and the order: no tab without a direction; tab 2 not before tab 1's gate passed. -/
example : tabFaults [] [t1 "none"] = ["a tab made without a direction"] := by native_decide
example : tabFaults ["surf"] [t1 "redo", t2] = ["tab 2 before tab 1's gate passed"] := by native_decide
example : tabFaults ["surf"] [t1 "pass", t2] = [] := by native_decide
example : stateOf ["surf"] "text.md" [t1 "redo"] = "tab 1: take it again" := by native_decide
example : stateOf ["surf"] "text.md" [t1 "pass", t2] = "sung (tab 2)" := by native_decide

#eval s!"{usmLegs.length} legs in {UsmModelData.journeys.length} journeys; {legs.length} with audio; {styles.length} styles"
#eval report

end AudioModel
