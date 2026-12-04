/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import SiteMapData

/-!
# The site map: what can be reached (ISS-150, ISS-155)

The Soma Machine's pages, screen roles and rooms, and the ways the app draws between them (`SiteMapData`, read from
its files by `sherlock/sitemap.py`): every one is reached from the front door (index.html); from every one there is
a way back to it (no dead end: on 3 Dec there were three, the overview, the tiles and the wormhole, with no strip;
given one); and every page a closed issue names still exists. Compiled (`native_decide`: names compared, as the Any
map's counts). The first step of the proved site map (ISS-155's end goal).
-/

open SiteMapData

namespace SiteMap

/-- Everything reachable from a node along the ways the app draws (breadth first; at most as many rounds as nodes). -/
def reachableFrom (start : String) : List String := go nodes.length [start] [start]
where
  go : Nat → List String → List String → List String
    | 0, seen, _ => seen
    | n + 1, seen, frontier =>
      let nxt := ((edges.filter (fun (a, b) => frontier.contains a && !seen.contains b)).map (·.2)).eraseDups
      if nxt.isEmpty then seen else go n (seen ++ nxt) nxt

def unreached : List String := nodes.filter (fun n => !(reachableFrom "index.html").contains n)
def deadEnds : List String := nodes.filter (fun n => !(reachableFrom n).contains "index.html")
def gone : List (String × String) := named.filter (fun (_, q) => !nodes.contains q)

/-- Every page, role and room is reached from the front door. -/
theorem all_reachable : unreached = [] := by native_decide

/-- From every page, role and room there is a way back to the front door. -/
theorem no_dead_ends : deadEnds = [] := by native_decide

/-- Every page a closed issue names still exists. -/
theorem named_exist : gone = [] := by native_decide

#eval s!"{nodes.length} pages, roles and rooms; {edges.length} ways; {named.length} pages named by closed issues"

/-! ## The fit (ISS-157): each section's scenes under the areas it belongs to

The author, 3 Dec: the map's sections held to what they show. A section (pages.js) expects its scenes in some areas of
the Any map (AnyMap.lean's count of what each book and life covers): BODY in life or neuroscience; MIND in the mind's
books; WORLDS in physics, geology or the gateway's floors. THE MACHINE and TOOLS are the instrument, not scenes: no
expectation. A scene the Any map counts but in none of its section's areas STRAYS; one it does not count at all is
UNCOUNTED (a page newer than the Any map's scenes). Both are findings, printed and pinned below. -/

def expected : List (String × List String) :=
  [("body", ["life", "book-neuroscience"]),
   ("mind", ["book-neuroscience", "book-philosophy", "book-trauma", "book-rewiring", "book-complex-systems", "life"]),
   ("worlds", ["book-physics", "book-geology", "book-gateway"])]

def areasOf (sec : String) : List String := ((expected.find? (·.1 == sec)).map (·.2)).getD []
def inAreas (as : List String) (sc : String) : Bool := areaScenes.any (fun (a, xs) => as.contains a && xs.contains sc)

/-- Scenes the Any map counts, outside every area their section expects: section, scene. -/
def strays : List (String × String) :=
  sections.flatMap (fun (sec, xs) => if areasOf sec = [] then [] else
    (xs.filter (fun x => scenes.contains x && !inAreas (areasOf sec) x)).map (sec, ·))

/-- Scenes of an expecting section the Any map does not count: section, scene. -/
def uncounted : List (String × String) :=
  sections.flatMap (fun (sec, xs) => if areasOf sec = [] then [] else (xs.filter (fun x => !scenes.contains x)).map (sec, ·))

#eval strays
#eval uncounted

/-- The strays on 5 Dec, pinned (findings for the author, ISS-157: a scene moved, or an area's roots widened, changes
this, and the kernel says so). -/
theorem strays_pinned : strays =
    [("body", "aura.html"), ("body", "changing.html"), ("body", "cymatics.html"), ("mind", "landscape"),
     ("mind", "landscape/golf"), ("worlds", "worlds"), ("worlds", "flight")] := by native_decide

/-- The uncounted on 5 Dec, pinned: the generators' pages (newer than the Any map's scenes), the mind chamber's rooms,
and three of MIND's pages (the graph and the board are tools). -/
theorem uncounted_pinned : uncounted.length = 13 := by native_decide


end SiteMap
