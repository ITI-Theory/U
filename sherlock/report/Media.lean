/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Media

/-!
# The media, checked: every code carries what TTLib says (11 Dec 2026)

`sherlock/presence.py` decodes each asset TTLib.Media lists (OpenCV, then ZXing for white on black) and writes what it
carries to bld/sherlock/media.json; it decides nothing. This report decides, against TTLib: an asset with a place
carries that place's address (the scheme, `www.` and a final `/` aside); an asset without one carries no code; every
asset is decoded. Printed codes are listed: their addresses must keep working for good. A failure stops the run.
`make -C sherlock media` (from U's root `lake env lean sherlock/report/Media.lean`, after presence.py).
-/

open Lean TTLib.Media

namespace MediaCheck

/-- An address without its scheme, `www.` and final `/`, in lower case. -/
def norm (u : String) : String :=
  let s := (((u.replace "https://" "").replace "http://" "").replace "www." "").toLower
  if s.endsWith "/" then String.mk (s.toList.dropLast) else s

/-- An asset's verdict, given what it carries (`none`: not decoded). -/
def verdict (a : Asset) (carries : Option String) : Except String String :=
  match carries, a.place with
  | none, _ => .error s!"{a.id}: not decoded ({a.file})"
  | some got, some p =>
    if norm got == norm p.address then .ok s!"{a.id}: {got}"
    else .error s!"{a.id}: carries {if got.isEmpty then "nothing readable" else got}, its place {p.id} is {p.address}"
  | some got, none => if got.isEmpty then .ok s!"{a.id}: no code, as listed" else .error s!"{a.id}: carries {got}, listed without a code"

#guard norm web.address == "t-theory.org"

#eval show IO Unit from do
  let raw ← IO.FS.readFile "bld/sherlock/media.json"
  let json ← IO.ofExcept (Json.parse raw)
  let rows ← IO.ofExcept json.getArr?
  let mut got : List (String × Option String) := []
  for r in rows do
    let id ← IO.ofExcept (r.getObjValAs? String "id")
    let carries := (r.getObjValAs? String "carries").toOption
    got := (id, carries) :: got
  let mut fails : List String := []
  let mut oks := 0
  for a in assets do
    match got.find? (·.1 == a.id) with
    | none => fails := s!"{a.id}: not in bld/sherlock/media.json (run presence.py)" :: fails
    | some (_, c) =>
      match verdict a c with
      | .ok _ => oks := oks + 1
      | .error e => fails := e :: fails
  for a in assets.filter (·.status == .printed) do
    if let some p := a.place then IO.println s!"printed: {a.id} carries {p.address}: it must keep working for good"
  IO.println s!"media: {oks} of {assets.length} assets carry what TTLib says; {fails.length} failures"
  unless fails.isEmpty do
    throw <| IO.userError ("media:\n" ++ "\n".intercalate fails.reverse)

end MediaCheck
