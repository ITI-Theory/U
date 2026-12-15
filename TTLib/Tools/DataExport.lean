/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Equations
import TTLib.Concepts
import TTLib.Observations
import TTLib.History
import TTLib.Papers.Registry
import TTLib.Books.Series
import TTLib.Books.Works
import TTLib.Books.Doors
import TTLib.Media
import TTLib.Programme
import TTLib.Books.AstrophysicsCosmology.Spine

/-!
# The library's published data

`lake env lean TTLib/Tools/DataExport.lean` writes TTLib's data into `TTLib/data/` (or the folder `$TTLIB_OUT`), the
files the papers, the books, the registry, the app and Sherlock read (never this repository's `bld/`):
`equations.json`, every equation of `TTLib.catalogue`; `modes.json`, the emotional modes;
`values.json`, the counts the prose cites (with their words); `observations.json`, the third-party data and the predictions against them (their σ distances computed here);
`history.json`, the programme's dated events (`TTLib.History`); `books.json`, the Fractal Thesis (`TTLib.Books.Series`); `works.json`, [T]-Theory's other books (`TTLib.Books.Works`); `gateway-doors.json`, the Gateway's promise and its doors onto the other domain books (`TTLib.Books.Doors`); `media.json`, the marks, the assets and their story (`TTLib.Media`); `programme.json`, what [T]-Theory is: the statement, the products, the key claims (`TTLib.Programme`); `spine.json`, the cosmos book's spine, gravity against the grammar level by level (`TTLib.Books.AstrophysicsCosmology.Spine`); `atlas-levels.json`, the Atlas's ten levels off the dial; `papers.json`, what each paper is
(`TTLib.Papers.registry`), whose counts join `values.json`. Committed;
`make ttlib-check` fails when they are stale.
-/

open Lean TTLib

#eval show IO Unit from do
  let dir : System.FilePath := (← IO.getEnv "TTLIB_OUT").getD "TTLib/data"
  IO.FS.createDirAll dir
  IO.FS.writeFile (dir / "equations.json")
    ((Json.arr (catalogue.map Equation.toJson).toArray).pretty ++ "\n")
  IO.FS.writeFile (dir / "modes.json") ((Json.arr (Mode.all.map Mode.toJson).toArray).pretty ++ "\n")
  IO.FS.writeFile (dir / "values.json")
    ((Json.arr ((values ++ Papers.values ++ Mode.values ++ Books.Series.values ++ Books.Works.values ++ Programme.values).map Value.toJson).toArray).pretty ++ "\n")
  IO.FS.writeFile (dir / "papers.json")
    ((Json.arr (Papers.registry.map Papers.Paper.toJson).toArray).pretty ++ "\n")
  IO.FS.writeFile (dir / "observations.json") (Observations.json.pretty ++ "\n")
  IO.FS.writeFile (dir / "vocabulary.json") (Vocabulary.toJson.pretty ++ "\n")
  IO.FS.writeFile (dir / "levels.json") (Levels.toJson.pretty ++ "\n")
  IO.FS.writeFile (dir / "atlas-levels.json") (Levels.atlasToJson.pretty ++ "\n")
  IO.FS.writeFile (dir / "books.json") (Books.Series.toJson.pretty ++ "\n")
  IO.FS.writeFile (dir / "works.json") (Books.Works.toJson.pretty ++ "\n")
  IO.FS.writeFile (dir / "gateway-doors.json") (Books.Doors.toJson.pretty ++ "\n")
  IO.FS.writeFile (dir / "media.json") (Media.toJson.pretty ++ "\n")
  IO.FS.writeFile (dir / "programme.json") (Programme.toJson.pretty ++ "\n")
  IO.FS.writeFile (dir / "spine.json") (Books.AstrophysicsCosmology.Spine.toJson.pretty ++ "\n")
  IO.FS.writeFile (dir / "history.json")
    ((Json.arr (History.events.map History.Event.toJson).toArray).pretty ++ "\n")
  IO.println s!"{dir}: {catalogue.length} equations, {Mode.all.length} modes, \
    {Observations.observations.length} observations, {Papers.registry.length} papers, {History.events.length} events, {Levels.order.length} levels, {Books.Series.books.length} books"
