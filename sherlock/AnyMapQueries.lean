/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import AnyMap.Scenes
import AnyMap.Ingredients
import AnyMap.Areas
import AnyMapCert

/-!
# The Any map: the checks (ISS-155)

What `lake exe anymap` wrote (`AnyMapCert`, generated from NextKB) checked here. The author's choice
(3 Dec, "both"): the paths by the kernel (`decide`), the counts by compiled code (`native_decide`,
which trusts Lean's compiler as well as its kernel; said here and in the report).
-/

open AnyMap

namespace AnyMapQueries

/-- Every shown class's path starts at the class and ends at the physical root (the kernel). -/
theorem paths_end_at_root :
    AnyMapCert.paths.all (fun (c, p) => p.head? == some c && p.getLast? == some physical) = true := by
  decide

/-- Every path is a chain of the steps listed (the kernel). -/
theorem paths_are_chains : AnyMapCert.paths.all (fun (_, p) => chain AnyMapCert.pathEdges p) = true := by
  decide

/-- Every step is one of NextKB's genls pairs below the root (compiled). -/
theorem steps_are_genls : AnyMapCert.pathEdges.all (fun e => AnyMapCert.edges.contains e) = true := by
  native_decide

/-- The tool's count, recomputed in Lean from the pairs: the classes below the physical root, the root
included (compiled). -/
theorem physical_count :
    ((Taxonomy.ofGenls AnyMapCert.edges).below physical).size + 1 = AnyMapCert.physicalCount := by
  native_decide

/-- Every class counted as shown is one a scene names (compiled). -/
theorem shown_are_named : AnyMapCert.shown.all (fun c => scenes.any (·.classes.contains c)) = true := by
  native_decide

/-- Every recipe is made of ingredients the simulator has (the kernel). -/
theorem recipes_use_ingredients :
    recipes.all (fun r => r.parts.all (fun p => ingredients.any (·.id == p))) = true := by
  decide

/-- Every recipe has one ingredient of each part: a material, a shape, a flow and a light (the kernel). -/
theorem recipes_are_whole :
    recipes.all (fun r => [Part.material, Part.shape, Part.flow, Part.light].all (fun pt =>
      r.parts.any (fun p => ingredients.any (fun i => i.id == p && i.part == pt)))) = true := by
  decide

/-- Every scene a chapter is shown by is one of the machine's scenes (the kernel). -/
theorem shownBy_are_scenes :
    areas.all (fun a => a.chapters.all (fun ch => ch.shownBy.all (fun s => scenes.any (·.id == s)))) = true := by
  decide

-- How much of Any the machine shows: the classes, and the possible scenes (a class at 4D, 8D or 11D).
#eval s!"{AnyMapCert.shown.length} of {AnyMapCert.physicalCount} classes shown; \
  {AnyMapCert.shown.length * dims} of {AnyMapCert.physicalCount * dims} possible scenes"

end AnyMapQueries
