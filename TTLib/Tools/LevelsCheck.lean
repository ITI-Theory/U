/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Concepts.Levels

/-!
# The registry's level files, held to TTLib

`make ttlib-check` reads registry/levels/<id>.yaml for each of the Atlas's 31 levels (the dial's 21 and ten more) (as one JSON object in
`TTLIB_LEVELS`, bld/ttlib/levels-registry.json: the Makefile converts, nothing else) and fails where a file says of its
level what `TTLib.Levels.extents` does not: its length, response time or substrate, written as the registry writes them
(`10^5 m`, `10^0 to 10^2 m`, `10^13 s`).
-/

open Lean TTLib.Levels

/-- A power of ten as the registry writes it. -/
def power (n : ℤ) (unit : String) : String := s!"10^{n} {unit}"

/-- A length as the registry writes it: one power, or a range. -/
def lengthText (e : Extent) : String :=
  if e.lengthLo == e.lengthHi then power e.lengthLo "m" else s!"10^{e.lengthLo} to {power e.lengthHi "m"}"

/-- A response range as the registry writes it (`response_time_range`), for a level that records one. -/
def responseRange (e : Extent) : Option String :=
  if e.response == e.responseHi then none else some s!"10^{e.response} to {power e.responseHi "s"}"

#guard lengthText ⟨0, 2, 0, 0, "", ""⟩ == "10^0 to 10^2 m"
#guard power (-35) "m" == "10^-35 m"

#eval show IO Unit from do
  -- Only `make ttlib-check` gives it the converted files (TTLIB_LEVELS); built as a library module it says so
  let some f ← IO.getEnv "TTLIB_LEVELS"
    | IO.println "levels: registry/levels is checked by `make ttlib-check` (it converts the files first)"
  let j ← IO.ofExcept (Json.parse (← IO.FS.readFile f))
  let mut errs : Array String := #[]
  for (id, e) in extents do
    let some q := (j.getObjVal? id).toOption
      | errs := errs.push s!"registry/levels/{id}.yaml: missing"
    let field := fun (k : String) => (q.getObjValAs? String k).toOption
    for (k, v) in [("length_scale", lengthText e), ("response_time", power e.response "s"),
        ("substrate", e.substrate), ("response_time_basis", e.basis)] do
      unless field k == some v do
        errs := errs.push s!"registry/levels/{id}.yaml: {k} is {field k}; TTLib (TTLib/Concepts/Levels.lean) says {v}"
    unless field "response_time_range" == responseRange e do
      errs := errs.push s!"registry/levels/{id}.yaml: response_time_range is {field "response_time_range"}; TTLib says {responseRange e}"
  for l in atlasOnly do
    let some q := (j.getObjVal? l.id).toOption
      | errs := errs.push s!"registry/levels/{l.id}.yaml: missing"
    let field := fun (k : String) => (q.getObjValAs? String k).toOption
    for (k, v) in [("code", l.code), ("label", l.name), ("length_scale", lengthText l.extent),
        ("response_time", power l.extent.response "s"), ("substrate", l.extent.substrate),
        ("response_time_basis", l.extent.basis)] do
      unless field k == some v do
        errs := errs.push s!"registry/levels/{l.id}.yaml: {k} is {field k}; TTLib (TTLib/Concepts/Levels.lean) says {v}"
  unless errs.isEmpty do throw <| IO.userError ("\n".intercalate errs.toList)
  IO.println s!"levels: registry/levels agrees with TTLib ({extents.length} on the dial, {atlasOnly.length} more in the Atlas)"
