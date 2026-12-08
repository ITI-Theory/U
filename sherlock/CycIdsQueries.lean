/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import CycIdsData

/-!
# The thought concepts by ID (ISS-161 CYC BY ID; ISS-162)

A thought, in the Soma Machine, is a chain of concepts (thought-paths.js): the Any map's concepts, joined by the
kind-of links of their NextKB paths. Here the chains meet OpenCyc's permanent release, where a concept is an opaque,
language-neutral ID and its words are annotations: every concept on the paths has an ID, no two share one, and every
link a thought can take but one is a subClassOf link between IDs (the one is pinned: a difference between NextKB and
the 2012 release). So a thought chain is a chain of IDs: no step of it needs a word. Data: `CycIdsData` (sherlock/cycids.py, copied); compiled (`native_decide`).
-/

open CycIdsData

namespace CycIds

def idOf (c : String) : String := (ids.lookup c).getD ""

/-- The IDs one subClassOf link above `i`, among the copied ones. -/
def above (i : String) : List String := (edges.filter (·.1 == i)).map (·.2)

/-- `j` is reached from `i` going up subClassOf links, within `fuel` steps. -/
def reaches : Nat → String → String → Bool
  | 0, i, j => i == j
  | fuel + 1, i, j => i == j || (above i).any (fun k => reaches fuel k j)

/-- A NextKB kind-of link is a single ID link. -/
def direct (l : String × String) : Bool := edges.contains (idOf l.1, idOf l.2)

/-- A NextKB kind-of link is a path of ID links (up to 6). -/
def byPath (l : String × String) : Bool := reaches 6 (idOf l.1) (idOf l.2)

/-- Every concept on the thought paths has a permanent ID. -/
theorem every_concept_has_an_id : (ids.all (·.2 != "")) = true := by native_decide

/-- No two concepts share an ID: the names are a renaming here too. -/
theorem ids_distinct : (ids.map (·.2)).eraseDups.length = ids.length := by native_decide

/-- Every thought concept (where a thought can start or end) is on the paths. -/
theorem concepts_on_paths : (concepts.all (fun c => idOf c != "")) = true := by native_decide

/-- Of the 160 kind-of links the thought chains can take, 159 are single subClassOf links between IDs in the permanent
release. -/
theorem links_by_id : (links.length, (links.filter direct).length) = (160, 159) := by native_decide

/-- The one that is not: NextKB (2019) puts Desert directly under GeographicalRegion; OpenCyc's 2012 release has no
such link, nor a path through these concepts' own IDs (only those links were copied, so a longer way round through
other concepts is not ruled out). Pinned by name, as a difference between the two releases, not fixed quietly. -/
theorem one_link_not_by_id : links.filter (fun l => !byPath l) = [("Desert", "GeographicalRegion")] := by native_decide

end CycIds
