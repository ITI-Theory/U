/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Tools.CycParse
import AnyMap.Scenes

/-!
# The words of Any: NextKB's lexicon, read in Lean (ISS-155)

`lake exe lexicon [NEXTKB_DIR] [OUT_DIR]` (run from `sherlock/`; defaults `../bld/sherlock/raw/nextkb`,
`../bld/sherlock`). Sherlock read only the words as written ("moon" did not find `MoonOfAPlanet`); this reads
the English that NextKB gives its classes, with the native parser (`Tools.CycParse`):

* FrameNet's semantic translations, `(FNNounSemtrans (TheList) Moon-TheWord (and (isa :NOUN MoonOfAPlanet)) …)`
  (and the verb and adjective ones): the word's sense, as a class;
* the canonical names, `(prettyString-Canonical MoonOfAPlanet "moon")`.

It keeps the words whose classes lie in the Any map's domain (below `SpatialThing-Localized` or
`GeographicalThing`), and writes

* `words.json`: every such word with its classes, and each class with its parent and the nearest kind of it the
  Soma Machine shows (the class itself, or the first one up its path), with that kind's scenes (about 5 MB: for
  the bridge, ASK SHERLOCK LIVE);
* `words-shown.json`: the app's, small: only the words with a class the machine shows, itself or as a kind;
  each class as `[parent, kind]` (the kind's scenes are in anymap.json).

ASK SHERLOCK reads them, with no model. NextKB is CC BY 4.0 (Northwestern QRG).
-/

open OpenCycGen AnyMap

namespace LexiconTool

def jstr (s : String) : String :=
  "\"" ++ (s.replace "\\" "\\\\" |>.replace "\"" "\\\"") ++ "\""

def jarr (xs : List String) : String := "[" ++ ", ".intercalate xs ++ "]"

/-- Every class a semantic translation's body names with `(isa :ROLE Class)`. -/
partial def isaClasses : SExpr → List String
  | .list xs =>
    match (xs[0]? : Option SExpr), (xs[1]? : Option SExpr), (xs[2]? : Option SExpr) with
    | some (.atom "isa"), some (.atom r), some c =>
      if r.startsWith ":" then (const? c).toList else xs.toList.flatMap isaClasses
    | _, _, _ => xs.toList.flatMap isaClasses
  | _ => []

/-- `Moon-TheWord` → `moon`; a name that is not a word unit → none. -/
def wordOf (a : String) : Option String :=
  if a.endsWith "-TheWord" then some ((a.dropEnd "-TheWord".length).toString.toLower) else none

def main (args : List String) : IO UInt32 := do
  let root : System.FilePath := args.headD "../bld/sherlock/raw/nextkb"
  let out : System.FilePath := (args.drop 1).headD "../bld/sherlock"
  let files := (← root.walkDir).filter (·.extension == some "krf")
  let mut genls : Array (String × String) := #[]
  let mut seen : Std.HashSet (String × String) := {}
  let mut pairs : Array (String × String × String) := #[]   -- word, class, source
  for f in files do
    for e in parse (← IO.FS.readBinFile f) do
      match e with
      | .list xs =>
        match (xs[0]? : Option SExpr) with
        | some (.atom "genls") =>
          match (xs[1]? : Option SExpr) >>= const?, (xs[2]? : Option SExpr) >>= const? with
          | some a, some b => if !seen.contains (a, b) then seen := seen.insert (a, b); genls := genls.push (a, b)
          | _, _ => pure ()
        | some (.atom h) =>
          if h == "FNNounSemtrans" || h == "FNVerbSemtrans" || h == "FNAdjSemtrans" then
            match (xs[2]? : Option SExpr) with
            | some (.atom w) =>
              if let some word := wordOf w then
                for c in (xs.toList.drop 3).flatMap isaClasses do pairs := pairs.push (word, c, "framenet")
            | _ => pure ()
          else if h == "prettyString-Canonical" then
            match (xs[1]? : Option SExpr) >>= const?, (xs[2]? : Option SExpr) with
            | some c, some (.str s) => pairs := pairs.push (s.toLower, c, "name")
            | _, _ => pure ()
        | _ => pure ()
      | _ => pure ()
  let t := Taxonomy.ofGenls genls
  let domain := ((t.below physical).insert physical).fold (fun s k => s.insert k) ((t.below places).insert places)
  -- word → classes in the domain, FrameNet's senses first, each once
  let mut words : Std.HashMap String (Array String) := {}
  for (w, c, _) in pairs.qsort (fun a b => a.2.2 < b.2.2) do   -- "framenet" before "name"
    if domain.contains c then
      let cs := words.getD w #[]
      if !cs.contains c then words := words.insert w (cs.push c)
  let shown := shownClasses scenes
  let scenesOf (c : String) : List String := (scenes.filter (·.classes.contains c)).map (·.id)
  let classes := (words.fold (fun s _ cs => cs.foldl (fun s c => s.insert c) s) ({} : Std.HashSet String)).toList
  let classRows := classes.map (fun c =>
    let parent := ((t.up.getD c #[]).filter domain.contains)[0]?.getD ""
    let path := (t.pathTo c physical).getD ((t.pathTo c places).getD [c])
    let kind := (path.find? shown.contains).getD ""
    (c, parent, kind))
  let wordList := (words.toArray.qsort (fun a b => a.1 < b.1)).toList
  let json := "{\n\"source\": \"NextKB (CC BY 4.0, Northwestern QRG): FrameNet's semantic translations and the canonical names; read by sherlock/Tools/Lexicon.lean\",\n" ++
    s!"\"words\": " ++ "{" ++ ",\n".intercalate (wordList.map (fun (w, cs) => s!"{jstr w}: {jarr (cs.toList.map jstr)}")) ++ "},\n" ++
    s!"\"classes\": " ++ "{" ++ ",\n".intercalate (classRows.map (fun (c, p, k) =>
      s!"{jstr c}: " ++ "{" ++ s!"\"parent\": {jstr p}, \"kind\": {jstr k}, \"scenes\": {jarr ((scenesOf k).map jstr)}" ++ "}")) ++ "}\n}\n"
  IO.FS.writeFile (out / "words.json") json
  let kinds : Std.HashMap String (String × String) := classRows.foldl (fun m (c, p, k) => if k != "" then m.insert c (p, k) else m) {}
  let slim := wordList.filterMap (fun (w, cs) => let ks := cs.toList.filter kinds.contains; if ks.isEmpty then none else some (w, ks))
  let slimJson := "{\n\"source\": \"NextKB (CC BY 4.0, Northwestern QRG), read by sherlock/Tools/Lexicon.lean: the words whose class the Soma Machine shows, itself or as a kind\",\n" ++
    "\"words\": {" ++ ",\n".intercalate (slim.map (fun (w, cs) => s!"{jstr w}: {jarr (cs.map jstr)}")) ++ "},\n" ++
    "\"classes\": {" ++ ",\n".intercalate (kinds.toList.map (fun (c, p, k) => s!"{jstr c}: {jarr [jstr p, jstr k]}")) ++ "}\n}\n"
  IO.FS.writeFile (out / "words-shown.json") slimJson
  let direct := classRows.filter (fun (c, _, k) => c == k)
  IO.println s!"NextKB: {files.size} files, {pairs.size} word senses; in the Any map's domain: {wordList.length} words, {classes.length} classes"
  IO.println s!"of those classes, shown by a scene: {direct.length}; shown as a kind (an ancestor shown): {(classRows.filter (fun (_, _, k) => k != "")).length}"
  IO.println s!"the app's (words-shown.json): {slim.length} words, {kinds.size} classes"
  IO.println s!"wrote {out / "words.json"}, {out / "words-shown.json"}"
  return 0

end LexiconTool

def main (args : List String) : IO UInt32 := LexiconTool.main args
