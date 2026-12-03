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

end SiteMap
