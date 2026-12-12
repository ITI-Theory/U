/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Series

/-!
# The Gateway's frame: its promise and its doors (TTLib)

The author, 12 Dec 2026: the Gateway first ("thats the weird one ... its a gateway"), its frame now and its prose last
(once the rooms it opens onto are written). The frame is computed, never typed: the promise is the Gateway's own sheet
(`Series.gateway`), and each door is a domain book's sheet: its reader, its question (the first sentence of the
sheet's prose), its equation or its tagline, its scope. The walk goes volume by volume, Book 2 to Book 15. A sheet
changed is a door changed on the next `make ttlib`; the book prints them with `{{Doors}}` (lib/format/ttlib.lua, from
`gateway-doors.json`).
-/

namespace TTLib.Books.Doors

open Lean TTLib TTLib.Books.Series

/-- A door of the Gateway: a domain book, seen from the Gateway. -/
structure Door where
  number : Nat
  folder : String
  title : String
  volume : Nat
  reader : String
  question : String
  equation : Option String
  line : Option String
  scope : String
  deriving Repr

/-- The first sentence of a sheet's prose: the question its book answers. -/
def firstSentence (s : String) : String :=
  match s.splitOn ". " with
  | first :: _ :: _ => first ++ "."
  | _ => s

/-- The Gateway's promise: its own sheet's prose. -/
def promise : String := (gateway.sheet.map (·.prose)).getD ""

/-- Every domain book but the Gateway, as a door. -/
def doors : List Door := books.filterMap fun b =>
  if b.number ≤ 1 then none else
  match b.sheet, b.volume with
  | some s, some v => some ⟨b.number, b.folder, b.title, v, s.reader, firstSentence s.prose, s.equation, s.line,
      s.scope⟩
  | _, _ => none

/-- The walk: volume by volume, each in the books' order. -/
def walk : List Door := [1, 2, 3].flatMap fun v => doors.filter (·.volume == v)

-- The Gateway opens onto every other domain book, once.
#guard doors.length + 1 == (books.filter (·.sheet.isSome)).length
#guard walk.length == doors.length && (walk.map (·.folder)).Nodup
-- A door shows its book's equation or its tagline; a question ends as a sentence.
#guard doors.all fun d => d.equation.isSome || d.line.isSome
#guard doors.all fun d => d.question.endsWith "." || d.question.endsWith "?"
#guard promise != ""

def volumeTitle (v : Nat) : String := ((volumes.find? (·.number == v)).map (·.title)).getD ""

def Door.toJson (d : Door) : Json :=
  let str := fun (o : Option String) => (o.map Json.str).getD Json.null
  Json.mkObj [("number", d.number), ("folder", d.folder), ("title", d.title), ("volume", d.volume),
    ("volume_title", volumeTitle d.volume), ("reader", d.reader), ("question", d.question),
    ("equation", str d.equation), ("line", str d.line), ("scope", d.scope)]

/-- What `gateway-doors.json` holds: the promise, the Gateway's own equation, the walk. -/
def toJson : Json := Json.mkObj [
  ("source", "TTLib/Books/Doors.lean"),
  ("promise", promise),
  ("equation", ((gateway.sheet.bind (·.equation)).map Json.str).getD Json.null),
  ("walk", Json.arr (walk.map Door.toJson).toArray)]

end TTLib.Books.Doors
