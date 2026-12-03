/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import GeoTimeData

/-!
# The geological time scale: the checks (ISS-155)

The International Chronostratigraphic Chart (ICS, CC BY 4.0), as `sherlock/geotime.py` translated it
(`GeoTimeData`): eons › eras › periods › epochs › ages, ages in hundreds of years before present. What the TIME axis
relies on, checked: every unit begins before it ends; every parent is a unit; a unit lies inside its parent and is
of a finer rank; a unit's children tile it, with no gap and no overlap, oldest first. The spans by the kernel
(`decide`, numbers only); the rest compares names, by compiled code (`native_decide`, as the Any map's counts).
-/

open GeoTimeData

namespace GeoTime

def _root_.GeoTimeData.Rank.depth : Rank → Nat
  | .superEon => 0 | .eon => 1 | .era => 2 | .period => 3 | .subPeriod => 4 | .epoch => 5 | .subEpoch => 6 | .age => 7

/-- The published chart's slips, found by `tiles` below (pinned in `published_slips`), and their corrections, named:
* Ludlow ends at 422.7 Ma, where its own two ages end and Pridoli begins (and the printed chart has it so); the RDF
  has 419.62 Ma, the Silurian's end, which overlaps Pridoli;
* the Aquitanian begins at 23.04 Ma, with the Miocene it opens: the Neogene's base was revised from 23.03 to 23.04
  (the Miocene and the Chattian have it), the Aquitanian kept 23.03, a gap of ten thousand years.
Each: the unit, a corrected beginning, a corrected end. -/
def corrections : List (String × Option Nat × Option Nat) := [("Ludlow", none, some 4227000), ("Aquitanian", some 230400, none)]

/-- The chart the TIME axis uses: the published units with the corrections applied. -/
def chart : List GUnit := units.map (fun u => match corrections.lookup u.id with
  | some (b, e) => { u with begin := b.getD u.begin, stop := e.getD u.stop }
  | none => u)

def parentIn (us : List GUnit) (u : GUnit) : Option GUnit := us.find? (·.id == u.parent)

def childrenIn (us : List GUnit) (id : String) : List GUnit := us.filter (·.parent == id)

/-- The children in order, oldest first, each ending where the next begins. -/
def chained : List GUnit → Bool
  | a :: b :: rest => a.stop == b.begin && chained (b :: rest)
  | _ => true

def tiledIn (us : List GUnit) (p : GUnit) : Bool :=
  let cs := (childrenIn us p.id).mergeSort (fun a b => a.begin ≥ b.begin)
  match cs.head?, cs.getLast? with
  | some f, some l => f.begin == p.begin && l.stop == p.stop && chained cs
  | _, _ => true

/-- Every unit begins before it ends. -/
theorem spans : chart.all (fun u => u.stop < u.begin) = true := by decide

/-- Every parent named is a unit of the chart, and only the top units have none. -/
theorem parents_exist : chart.all (fun u => u.parent == "" || (parentIn chart u).isSome) = true := by native_decide

/-- Every unit lies inside its parent, and is of a finer rank. -/
theorem nested : chart.all (fun u => match parentIn chart u with
    | some p => p.stop ≤ u.stop && u.begin ≤ p.begin && p.rank.depth < u.rank.depth
    | none => true) = true := by native_decide

/-- Every unit's children tile it: from its beginning to its end, oldest first, no gap, no overlap. -/
theorem tiles : chart.all (tiledIn chart) = true := by native_decide

/-- The published chart, as it is: exactly Ludlow (and so the Silurian) and the Miocene fail to tile (pinned: a new
slip, or the chart's fix, shows here first). -/
theorem published_slips : ((units.filter (fun u => !tiledIn units u)).map (·.id)) = ["Ludlow", "Silurian", "Miocene"] := by
  native_decide

#eval s!"{chart.length} units; {(chart.filter (·.rank == .period)).length} periods, {(chart.filter (·.rank == .epoch)).length} epochs, {(chart.filter (·.rank == .age)).length} ages"

end GeoTime
