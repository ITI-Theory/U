/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Papers.Registry

/-!
# The registry's mirrors, held to TTLib (ISS-141, box 9)

`make ttlib-check` reads Dist/PAPERS.yaml and registry/papers.yaml (as JSON in `TTLIB_PAPERS`, bld/ttlib/papers-*.json:
the Makefile converts, nothing else) and fails where either says of a paper what TTLib does not: its id, slug, title,
source title, discipline or level, in the registry's order. The publishing facts (DOI, status, files) are Dist's alone.
-/

open Lean TTLib.Papers

#eval show IO Unit from do
  -- Only `make ttlib-check` gives it the converted mirrors (TTLIB_PAPERS=bld/ttlib); built as a library module it says so
  let some dir ← IO.getEnv "TTLIB_PAPERS"
    | IO.println "papers: the mirrors are checked by `make ttlib-check` (it converts them first)"
  let mut errs : Array String := #[]
  for f in [s!"{dir}/papers-dist.json", s!"{dir}/papers-registry.json"] do
    let j ← IO.ofExcept (Json.parse (← IO.FS.readFile f))
    let arr ← IO.ofExcept ((← IO.ofExcept (j.getObjVal? "canonical_papers")).getArr?)
    if arr.size != registry.length then
      errs := errs.push s!"{f}: {arr.size} papers; TTLib has {registry.length}"
    for (p, q) in registry.zip arr.toList do
      let field := fun (k : String) => (q.getObjValAs? String k).toOption
      for (k, v) in [("id", some p.id), ("slug", some p.slug), ("title", some p.title),
          ("source_title", p.sourceTitle), ("discipline", some p.discipline), ("level", some p.level)] do
        unless field k == v do
          errs := errs.push s!"{f} {p.id}: {k} is {field k}; TTLib (TTLib/Papers/Registry.lean) says {v}"
  unless errs.isEmpty do throw <| IO.userError ("\n".intercalate errs.toList)
  IO.println s!"papers: Dist/PAPERS.yaml and registry/papers.yaml agree with TTLib ({registry.length} papers)"
