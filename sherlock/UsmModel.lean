/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import UsmModelData
import Generators

/-!
# The USM's model: levels, places, doors, the vessel, journeys, and THE RULES (ISS-160, the rebuild's stage A)

The model is registry/usm.yaml with the registry's levels and models; `sherlock/usm.py` translates it, and what the
app has, into `UsmModelData`. Here the rules that are about the model (the draft's 3.3 and 3.7) are decided:

* the level codes and the place codes are unique; a place's code begins with its level's two letters;
* every place's level is a registry level; a door joins two places on one level;
* every view resolves: what it opens exists in the app (a stop, a voyage place, a preset, a chamber, a page ...);
* a generator's world sits on its preset's level (`Generators`); a deep-sky object on its level (registry/worlds.yaml);
* a journey's stops are places, its legs a door (one level) or the televator (both levels have their view);
* THE MINIMUM: every level has its view and the televator (pinned: the levels no model shows yet);
* ONE MODEL: everything the app has is in the model (pinned: what it does not hold yet).

Compiled (`native_decide`: names compared, as the site map's checks). The coverage against the target, 20 places a
level (the author, 6 Dec), is printed.
-/

open UsmModelData

namespace UsmModel

def levelOf? (id : String) : Option Level := levels.find? (·.id == id)
def placeOf? (code : String) : Option Place := places.find? (·.code == code)
def appHas (kind key : String) : Bool := ((app.find? (·.1 == kind)).map (·.2.contains key)).getD false

/-! ## The codes -/

theorem level_codes_unique : (levels.map (·.code)).eraseDups.length = levels.length := by native_decide
theorem level_codes_two_letters : levels.all (fun l => l.code.length == 2 && l.code.all Char.isUpper) = true := by native_decide
theorem place_codes_unique : ((places ++ later.filter (·.code != "")).map (·.code)).eraseDups.length
    = (places ++ later.filter (·.code != "")).length := by native_decide

/-- A place is on a registry level, and its code is the level's two letters, a dash and three of its own. -/
def misplaced : List String := places.filterMap fun p =>
  match levelOf? p.level with
  | some l => if p.code.startsWith (l.code ++ "-") && p.code.length == 6 then none else some p.code
  | none => some p.code

theorem places_on_levels : misplaced = [] := by native_decide

/-! ## The views open something -/

def allViews : List (String × String × String) :=
  places.flatMap (fun p => p.views.map fun (k, v) => (p.code, k, v)) ++
  later.flatMap (fun p => p.views.map fun (k, v) => (p.name, k, v)) ++
  rooms.flatMap (fun (i, _, vs) => vs.map fun (k, v) => (i, k, v)) ++
  vesselViews.map (fun (k, v) => ("vessel", k, v)) ++
  ways.flatMap (fun (n, vs) => vs.map fun (k, v) => (n, k, v)) ++
  documents.flatMap (fun (n, vs) => vs.map fun (k, v) => (n, k, v)) ++
  usc.map (fun (k, v) => ("usc", k, v))

/-- A chamber `voyage:a>b` is the voyage between two of its places. -/
def opens (k v : String) : Bool :=
  if k == "chamber" && v.startsWith "voyage:" then
    match ((v.drop 7).toString.splitOn ">") with
    | [a, b] => appHas "voyage" a && appHas "voyage" b
    | _ => false
  else appHas k v

def unresolved : List (String × String × String) := allViews.filter (fun (_, k, v) => !opens k v)

theorem every_view_opens : unresolved = [] := by native_decide

/-! ## The doors, the worlds, the deep sky -/

def badDoors : List (String × String) := doors.filter fun (a, b) =>
  match placeOf? a, placeOf? b with
  | some p, some q => p.level != q.level
  | _, _ => true

theorem doors_on_one_level : badDoors = [] := by native_decide

/-- A generator's world on its preset's level (Generators.lean's table). -/
def worldsAstray : List String := places.filterMap fun p =>
  if p.world == "" then none else
  match (Generators.generators.flatMap (·.presets)).find? (·.name == p.world) with
  | some pr => if pr.floor == p.level then none else some p.code
  | none => some p.code

theorem worlds_on_their_levels : worldsAstray = [] := by native_decide

/-- A deep-sky object on the level registry/worlds.yaml gives it. -/
def deepAstray : List String := places.filterMap fun p =>
  match p.views.find? (·.1 == "deep") with
  | some (_, d) => if (deepLevels.find? (·.1 == d)).map (·.2) == some p.level then none else some p.code
  | none => none

theorem deep_on_their_levels : deepAstray = [] := by native_decide

/-! ## The journeys -/

def joined (a b : String) : Bool := doors.contains (a, b) || doors.contains (b, a)
def hasView (lv : String) : Bool := ((levelOf? lv).map (·.view)).getD false

/-- A leg's fault, if any: a stop not a place (4D), or one level without a door, or a level with no televator. -/
def legFault (a b : String) : Option String :=
  match placeOf? a, placeOf? b with
  | some p, some q =>
    if p.level == q.level then (if joined a b then none else some s!"{a}→{b}: no door")
    else if hasView p.level && hasView q.level then none else some s!"{a}→{b}: no televator"
  | none, _ => some s!"{a}: not a place (yet)"
  | _, none => some s!"{b}: not a place (yet)"

def legs : List String → List (String × String)
  | a :: b :: rest => (a, b) :: legs (b :: rest)
  | _ => []

def journeyFaults : List (String × String) :=
  journeys.flatMap fun (j, _, stops) => (legs stops).filterMap fun (a, b) => (legFault a b).map (j, ·)

/-- Found (6 Dec): THE MAGICAL TRIP passes through the mind's hall, a place of the mind (the 7D to 11D aspects,
modelled later); both its legs there are pinned until it is. THE GRAND TOUR is valid: every leg a level change by
the televator. -/
theorem journeys_pinned : journeyFaults =
    [("magic", "WB-MND: not a place (yet)"), ("magic", "WB-MND: not a place (yet)")] := by native_decide

/-- The cockpit's own addresses for its journeys (route-default.js) that open nothing in the app: the MAGICAL TRIP's
`voyage=mind`, `vessel`, `heart` and `lung` are no explorer stops (the cockpit flies them by its chambers' names).
Stage B: the cockpit reads its journeys from the model, and these go. -/
def routeDead : List (String × String) := routeViews.filterMap fun (j, lb, k, v) => if opens k v then none else some (j, lb)

theorem route_dead_pinned : routeDead = [("magic", "THE MIND'S HALL"), ("magic", "INTO THE BLOOD · AN ARTERY"),
    ("magic", "THE HEART'S HALL"), ("magic", "THE LUNGS · THE ALVEOLI")] := by native_decide

/-! ## THE MINIMUM: every level its view and the televator -/

def noView : List String := (levels.filter (!·.view)).map (·.id)

/-- Found (6 Dec): seven of the registry's 31 levels are in no model, so the app has no view of them and no televator
there: the Atlas's drill-downs at the human scale and the stellar cluster. Pinned until a model shows them. -/
theorem minimum_pinned : noView = ["civilisational-solar", "dyad", "human-group", "local-circuit",
    "regional-institutional", "species-stellar", "stellar-cluster"] := by native_decide

/-! ## ONE MODEL: everything the app has, held by the model -/

def heldKeys : List (String × String) := allViews.map (fun (_, k, v) => (k, v))

/-- What the app has that the model does not hold yet (a stop, a voyage place, a preset, a chamber, a page, a world). -/
def unheld : List (String × String) := app.flatMap fun (k, keys) =>
  (keys.filter fun key => !heldKeys.contains (k, key) && !(k == "page" && viewPages.contains key)).map (k, ·)

/-- Everything the app has is in the model: every stop, voyage place, preset, chamber, role, page and made-up world. -/
theorem one_model : unheld = [] := by native_decide

/-! ## The coverage, against 20 places a level -/

def target : Nat := 20
def count (lv : String) : Nat := (places.filter (·.level == lv)).length

/-- Every level with its places, largest first: code, id, places, the gap to the target. -/
def coverage : List (String × String × Nat × Nat) :=
  ((levels.toArray.qsort (fun a b => a.hi > b.hi || (a.hi == b.hi && a.lo > b.lo))).toList).map
    fun l => (l.code, l.id, count l.id, target - count l.id)

#eval s!"{levels.length} levels, {(levels.filter (·.view)).length} with a view; {places.length} places, {later.length} later; {doors.length} doors; {rooms.length} rooms; {journeys.length} journeys"
#eval s!"levels at the target ({target}): {(coverage.filter (·.2.2.2 == 0)).length} of {levels.length}; places still to make: {(coverage.map (·.2.2.2)).foldl (· + ·) 0}"
#eval coverage

end UsmModel
