/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Std.Data.HashMap
import Std.Data.HashSet

/-!
# The Any map: the model (ISS-155)

The author, 3 Dec: "[T]-Theory: T → Any, so it just is ... if we limit ourselves to just our Cyc KB +
extras + T-Theory, then at least we know EXACTLY just what part of Any we have covered ... scope hyper
explosion → controlled". Any, bounded: OpenCyc's classes of located things (NextKB's `genls`), with
the places nested inside them; what the Soma Machine shows, said in those classes (`AnyMap.Scenes`);
what it shows that Cyc has no class for, counted apart (`extra`).

A scene is a class × a dimension (4D, 8D, 11D): the possible scenes are the classes below a root
times three. Coverage is asked at every level of the hierarchy: a branch is touched if any class in it
is shown, and covered as the share of its classes shown.
-/

namespace AnyMap

/-- Where a scene is in the Soma Machine: a floor of the elevator, a place (or a room of one), a page. -/
inductive Kind where
  | floor | place | page
  deriving Repr, BEq, DecidableEq

def Kind.name : Kind → String
  | .floor => "floor" | .place => "place" | .page => "page"

/-- A scene: one view of the machine, the Cyc classes it shows, and what it shows that Cyc has no
class for (the programme's own, or a gap in Cyc). -/
structure Scene where
  id : String
  kind : Kind
  classes : List String
  extra : List String := []
  deriving Repr

/-- The two roots of Any (the author, 3 Dec: "both", the places inside the physical things):
anything with a location, and the geographical things among them. -/
def physical : String := "SpatialThing-Localized"
def places : String := "GeographicalThing"

/-- The dimensions a scene can be seen at (4D, 8D, 11D). -/
def dims : Nat := 3

/-- Cyc's `genls` read both ways: a class's subclasses and its superclasses. -/
structure Taxonomy where
  down : Std.HashMap String (Array String) := {}
  up : Std.HashMap String (Array String) := {}

def Taxonomy.ofGenls (g : Array (String × String)) : Taxonomy :=
  g.foldl (fun t (a, b) =>
    { down := t.down.insert b ((t.down.getD b #[]).push a),
      up := t.up.insert a ((t.up.getD a #[]).push b) }) {}

/-- A class Cyc knows: it has a superclass or a subclass. -/
def Taxonomy.knows (t : Taxonomy) (c : String) : Bool := t.down.contains c || t.up.contains c

/-- Everything below a class (the class itself not included), depth first; a class reached twice
(Cyc's hierarchy is a lattice, not a tree) is counted once. -/
def Taxonomy.below (t : Taxonomy) (r : String) : Std.HashSet String := Id.run do
  let mut seen : Std.HashSet String := {}
  let mut stack : Array String := #[r]
  let mut fuel := t.up.size + t.down.size + 1
  while fuel > 0 && !stack.isEmpty do
    fuel := fuel - 1
    let x := stack.back!
    stack := stack.pop
    for k in t.down.getD x #[] do
      if !seen.contains k then
        seen := seen.insert k
        stack := stack.push k
  return seen

/-- A shortest path from a class up to a root (the class first, the root last), if there is one. -/
def Taxonomy.pathTo (t : Taxonomy) (c root : String) : Option (List String) := Id.run do
  if c == root then return some [c]
  let mut prev : Std.HashMap String String := {}
  let mut queue : Array String := #[c]
  let mut i := 0
  let mut seen : Std.HashSet String := ({} : Std.HashSet String).insert c
  while i < queue.size do
    let x := queue[i]!
    i := i + 1
    for p in t.up.getD x #[] do
      if !seen.contains p then
        seen := seen.insert p
        prev := prev.insert p x
        queue := queue.push p
        if p == root then
          -- walk back from the root to the class: the list is built class first
          let mut out : List String := [root]
          let mut y := root
          let mut fuel := queue.size
          while y != c && fuel > 0 do
            fuel := fuel - 1
            y := prev.getD y c
            out := y :: out
          return some out
  return none

/-- A branch of the hierarchy: a class below a root, how many classes it holds (itself included), how
many of them the machine shows, and which scenes show them. -/
structure Branch where
  cls : String
  size : Nat
  shown : Nat
  scenes : List String
  /-- How far below the root it is (1: a child of the root). -/
  depth : Nat := 1
  deriving Repr

/-- The classes the scenes show. -/
def shownClasses (ss : List Scene) : Std.HashSet String :=
  ss.foldl (fun s sc => sc.classes.foldl (fun s c => s.insert c) s) {}

/-- The branches one level below a class, largest first. -/
def Taxonomy.branches (t : Taxonomy) (ss : List Scene) (r : String) : Array Branch := Id.run do
  let shown := shownClasses ss
  let mut out : Array Branch := #[]
  for k in t.down.getD r #[] do
    let inside := (t.below k).insert k
    let mine := ss.filter (fun sc => sc.classes.any inside.contains)
    out := out.push { cls := k, size := inside.size, shown := (shown.toList.filter inside.contains).length,
                      scenes := mine.map (·.id) }
  return out.qsort (fun a b => a.size > b.size)

/-- The higher levels, comparable: the branches below a root, a branch larger than `limit` classes opened
into its own branches (to `depth` levels), so one giant class (OpenCyc's `EnduringThing-Localized` holds
three quarters of the located things) does not hide the rest. A class reached by two ways is listed under
each. -/
def Taxonomy.levels (t : Taxonomy) (ss : List Scene) (r : String) (limit : Nat := 4000) (depth : Nat := 4) :
    Array Branch := Id.run do
  let mut out : Array Branch := #[]
  let mut todo : Array (String × Nat) := #[(r, 0)]
  let mut seen : Std.HashSet String := {}
  while !todo.isEmpty do
    let (x, d) := todo.back!
    todo := todo.pop
    for b in t.branches ss x do
      if seen.contains b.cls then continue
      seen := seen.insert b.cls
      if b.size > limit && d + 1 < depth then todo := todo.push (b.cls, d + 1)
      else out := out.push { b with depth := d + 1 }
  return out.qsort (fun a b => a.size > b.size)

/-- A path is a chain of the pairs given: every step `a, b` is in them (a below b). -/
def chain (edges : List (String × String)) : List String → Bool
  | a :: b :: rest => edges.contains (a, b) && chain edges (b :: rest)
  | _ => true

end AnyMap
