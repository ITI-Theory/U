/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Tools.CycParse
import AnyMap.Ingredients
import AnyMap.Areas

/-!
# The Any map: the tool (ISS-155)

`lake exe anymap [NEXTKB_DIR] [OUT_DIR]` (run from `sherlock/`; defaults `../bld/sherlock/raw/nextkb`,
`../bld/sherlock`): reads NextKB's KRF files with the native parser (`Tools.CycParse`), takes Cyc's
`genls`, checks every class `AnyMap.scenes` names (an unknown one is listed with the nearest names Cyc
has), and writes

* `anymap.json`: the counts, the branches under both roots, the scenes, for the app and ASK SHERLOCK;
* `anymap.md`: the same, to read;
* `lean/AnyMapCert.lean`: the certificate, the `genls` pairs below the physical root and each shown
  class's path to it, for `AnyMapQueries` to check (the paths by `decide`, the counts by
  `native_decide`).

NextKB is CC BY 4.0 (Northwestern QRG); the certificate is its data and says so.
-/

open OpenCycGen AnyMap

namespace AnyMapTool

def jstr (s : String) : String :=
  "\"" ++ (s.replace "\\" "\\\\" |>.replace "\"" "\\\"") ++ "\""

def jarr (xs : List String) : String := "[" ++ ", ".intercalate xs ++ "]"

def lstr (s : String) : String := "\"" ++ (s.replace "\\" "\\\\" |>.replace "\"" "\\\"") ++ "\""

/-- The last word of a CamelCase name: `CerebralVentricle` → `Ventricle`. -/
def lastWord (s : String) : String := Id.run do
  let cs := s.toList
  let mut k := 0
  for i in [0:cs.length] do
    if cs[i]!.isUpper then k := i
  return String.ofList (cs.drop k)

/-- The nearest names Cyc has for one it does not: the same last word first (`…Ventricle`), then those
that contain the name; shortest first. -/
def nearest (known : Array String) (c : String) : List String :=
  let lc := c.toLower
  let w := (lastWord c).toLower
  let sameWord := known.filter (fun k => w.length > 2 && (k.toLower.endsWith w))
  let contains := known.filter (fun k => (k.toLower.splitOn lc).length > 1)
  let byLen (xs : Array String) := (xs.qsort (fun a b => a.length < b.length)).toList
  ((byLen contains).take 3 ++ (byLen sameWord).take 5).eraseDups.take 7

def branchJson (b : Branch) : String :=
  "{" ++ s!"\"class\": {jstr b.cls}, \"size\": {b.size}, \"shown\": {b.shown}, \"depth\": {b.depth}, \"scenes\": {jarr (b.scenes.map jstr)}" ++ "}"

def pct (a b : Nat) : String :=
  if b == 0 then "0" else
  let t := a * 10000 / b
  s!"{t / 100}.{if t % 100 < 10 then "0" else ""}{t % 100}"

def main (args : List String) : IO UInt32 := do
  let root : System.FilePath := args.headD "../bld/sherlock/raw/nextkb"
  let out : System.FilePath := (args.drop 1).headD "../bld/sherlock"
  let files := (← root.walkDir).filter (·.extension == some "krf")
  let mut seenPair : Std.HashSet (String × String) := {}
  let mut genls : Array (String × String) := #[]
  for f in files do
    for e in parse (← IO.FS.readBinFile f) do
      match e with
      | .list xs =>
        if let some (SExpr.atom "genls") := (xs[0]? : Option SExpr) then
          match (xs[1]? : Option SExpr) >>= const?, (xs[2]? : Option SExpr) >>= const? with
          | some a, some b =>
            if !seenPair.contains (a, b) then
              seenPair := seenPair.insert (a, b)
              genls := genls.push (a, b)
          | _, _ => pure ()
      | _ => pure ()
  let t := Taxonomy.ofGenls genls
  let known : Array String := (((t.down.toArray.map (·.1)) ++ (t.up.toArray.map (·.1))).foldl
    (fun s k => s.insert k) ({} : Std.HashSet String)).toArray
  -- the names the scenes use that Cyc does not know
  let named := (scenes.foldl (fun s sc => sc.classes.foldl (fun s c => s.insert c) s) ({} : Std.HashSet String)).toList
  -- the simulator's names too: the ingredients' classes and the recipes'
  let ingNames : List String := (ingredients.map (fun (i : Ingredient) => i.cls)).filter (· != "")
  let recNames : List String := recipes.foldl (fun (l : List String) (r : Recipe) => l ++ r.shows) [] ++
    areas.foldl (fun (l : List String) (a : Area) => l ++ a.roots ++ a.chapters.foldl (fun l (c : Chapter) => l ++ c.classes) []) []
  let simNames : Std.HashSet String := (ingNames ++ recNames).foldl (fun (s : Std.HashSet String) c => s.insert c) {}
  let unknown := (named ++ simNames.toList.filter (fun c => !named.contains c)).filter (fun c => !t.knows c)
  let phys := (t.below physical).insert physical
  let geo := (t.below places).insert places
  let shown := named.filter t.knows
  let shownPhys := shown.filter phys.contains
  let shownGeo := shown.filter geo.contains
  let outside := shown.filter (fun c => !phys.contains c)
  let extras := (scenes.foldl (fun s sc => sc.extra.foldl (fun s c => s.insert c) s) ({} : Std.HashSet String)).toList
  let bPhys := t.branches scenes physical
  let bGeo := t.branches scenes places
  let paths := shownPhys.filterMap (fun c => (t.pathTo c physical).map (c, ·))
  let lv := t.levels scenes physical
  -- the areas: the classes under each one's roots, how many the machine shows
  let shownSet : Std.HashSet String := shown.foldl (fun s c => s.insert c) {}
  let areaRows := areas.map (fun (a : Area) =>
    let inside : Std.HashSet String := (a.roots.filter t.knows).foldl (fun s r => (t.below r).fold (fun s k => s.insert k) (s.insert r)) {}
    -- and the scenes that show it: a class under its roots, or named by one of its chapters (the site map's check)
    let sc := (scenes.filter (fun sc => sc.classes.any inside.contains)).map (·.id) ++
      (a.chapters.foldl (fun (l : List String) (c : Chapter) => l ++ c.shownBy) []).filter (fun id => scenes.any (·.id == id))
    (a, inside.size, (inside.toList.filter shownSet.contains).length, sc.eraseDups))
  -- the grain: a chapter is covered when the machine shows one of its classes (or a scene names it)
  let showsAny (cs : List String) : Bool := cs.any (fun c => shownSet.contains c || scenes.any (·.classes.contains c))
  let chapterRows := areas.filter (fun (a : Area) => !a.chapters.isEmpty) |>.map (fun (a : Area) =>
    (a, a.chapters.map (fun (c : Chapter) => (c, showsAny c.classes || c.shownBy.any (fun id => scenes.any (·.id == id))))))
  -- the recipes: what each would show and open (its classes and everything below them), and the
  -- untouched branches (what next) it would reach
  let recipeRows := recipes.map (fun r =>
    let known := r.shows.filter t.knows
    let opens := known.foldl (fun s c => (t.below c).fold (fun s k => s.insert k) (s.insert c)) ({} : Std.HashSet String)
    let reaches := (lv.filter (fun b => b.shown == 0)).toList.filter (fun b => known.any (fun c => ((t.pathTo c physical).getD []).contains b.cls))
    (r, opens.size, reaches.map (·.cls)))
  -- what next: the largest untouched branches nearest the top, each with its largest subclasses (the candidates)
  let untouched := (lv.filter (fun b => b.shown == 0 && b.depth <= 3)).toList.take 15
  let next := untouched.map (fun b =>
    let kids := ((t.down.getD b.cls #[]).map (fun k => (k, ((t.below k).size + 1)))).qsort (fun x y => x.2 > y.2)
    (b, (kids.toList.take 5)))
  IO.println s!"NextKB: {files.size} files, {genls.size} genls pairs, {known.size} names"
  IO.println s!"physical ({physical}): {phys.size} classes, {phys.size * dims} possible scenes; shown {shownPhys.length} ({pct shownPhys.length phys.size} %)"
  IO.println s!"places ({places}): {geo.size} classes; shown {shownGeo.length} ({pct shownGeo.length geo.size} %)"
  IO.println s!"touched: {(bPhys.filter (·.shown > 0)).size} of {bPhys.size} branches under {physical}, {(bGeo.filter (·.shown > 0)).size} of {bGeo.size} under {places}"
  IO.println s!"the higher levels (a branch over 4,000 classes opened, to 4 levels): {(lv.filter (·.shown > 0)).size} of {lv.size} touched"
  IO.println s!"named classes Cyc does not know ({unknown.length}): {unknown}"
  IO.println s!"shown but outside the physical root ({outside.length}): {outside}"
  -- anymap.json
  let sceneJson := scenes.map (fun sc => "{" ++ s!"\"id\": {jstr sc.id}, \"kind\": {jstr sc.kind.name}, \"classes\": {jarr (sc.classes.map jstr)}, \"extra\": {jarr (sc.extra.map jstr)}, \"inPhysical\": {jarr ((sc.classes.filter phys.contains).map jstr)}, \"inPlaces\": {jarr ((sc.classes.filter geo.contains).map jstr)}" ++ "}")
  let unknownJson := unknown.map (fun c => "{" ++ s!"\"name\": {jstr c}, \"nearest\": {jarr ((nearest known c).map jstr)}" ++ "}")
  let json := "{\n" ++
    s!"  \"source\": \"NextKB 2019-01-07 (CC BY 4.0, Northwestern QRG), read by sherlock/Tools/AnyMap.lean\",\n" ++
    s!"  \"physical\": \{\"root\": {jstr physical}, \"classes\": {phys.size}, \"possibleScenes\": {phys.size * dims}, \"shown\": {shownPhys.length}},\n" ++
    s!"  \"places\": \{\"root\": {jstr places}, \"classes\": {geo.size}, \"possibleScenes\": {geo.size * dims}, \"shown\": {shownGeo.length}},\n" ++
    s!"  \"branchesPhysical\": {jarr (bPhys.toList.map branchJson)},\n" ++
    s!"  \"branchesPlaces\": {jarr (bGeo.toList.map branchJson)},\n" ++
    s!"  \"levelsPhysical\": {jarr (lv.toList.map branchJson)},\n" ++
    s!"  \"next\": {jarr (next.map (fun (b, ks) => "{" ++ s!"\"class\": {jstr b.cls}, \"size\": {b.size}, \"depth\": {b.depth}, \"candidates\": {jarr (ks.map (fun (k, n) => "{" ++ s!"\"class\": {jstr k}, \"size\": {n}" ++ "}"))}" ++ "}"))},\n" ++
    s!"  \"areas\": {jarr (areaRows.map (fun (a, n, k, sc) => "{" ++ s!"\"id\": {jstr a.id}, \"roots\": {jarr (a.roots.map jstr)}, \"authority\": {(a.authority.map (fun au => jstr s!"{au.title} · {au.licence}")).getD "null"}, \"classes\": {n}, \"shown\": {k}, \"chapters\": {a.chapters.length}, \"scenes\": {jarr (sc.map jstr)}" ++ "}"))},\n" ++
    s!"  \"chapters\": {jarr (chapterRows.map (fun (a, cs) => "{" ++ s!"\"area\": {jstr a.id}, \"covered\": {(cs.filter (·.2)).length}, \"total\": {cs.length}, \"list\": {jarr (cs.map (fun (c, ok) => "{" ++ s!"\"title\": {jstr c.title}, \"classes\": {jarr (c.classes.map jstr)}, \"shownBy\": {jarr (c.shownBy.map jstr)}, \"covered\": {ok}" ++ "}"))}" ++ "}"))},\n" ++
    s!"  \"recipes\": {jarr (recipeRows.map (fun (r, n, br) => "{" ++ s!"\"id\": {jstr r.id}, \"built\": {(r.built.map jstr).getD "null"}, \"parts\": {jarr (r.parts.map jstr)}, \"shows\": {jarr (r.shows.map jstr)}, \"opens\": {n}, \"reaches\": {jarr (br.map jstr)}" ++ "}"))},\n" ++
    s!"  \"paths\": \{{", ".intercalate (paths.map (fun (c, p) => s!"{jstr c}: {jarr (p.map jstr)}"))}},\n" ++
    s!"  \"scenes\": {jarr sceneJson},\n" ++
    s!"  \"extra\": {jarr (extras.map jstr)},\n" ++
    s!"  \"unknown\": {jarr unknownJson},\n" ++
    s!"  \"outside\": {jarr (outside.map jstr)}\n" ++ "}\n"
  IO.FS.writeFile (out / "anymap.json") json
  -- anymap.md
  let row (b : Branch) := s!"| {b.cls} | {b.size} | {b.shown} | {pct b.shown b.size} | {", ".intercalate b.scenes} |"
  let md := "\n".intercalate ([
    "# The Any map (ISS-155)", "",
    s!"Any, bounded: OpenCyc's classes (NextKB, CC BY 4.0) below `{physical}`, the places (`{places}`) inside them; a scene is a class at 4D, 8D or 11D. Written by `lake exe anymap` (sherlock/Tools/AnyMap.lean); checked by AnyMapQueries.", "",
    s!"- physical: {phys.size} classes, {phys.size * dims} possible scenes; the machine shows {shownPhys.length} classes ({pct shownPhys.length phys.size} %)",
    s!"- places: {geo.size} classes; shown {shownGeo.length} ({pct shownGeo.length geo.size} %)",
    s!"- branches touched: {(bPhys.filter (·.shown > 0)).size} of {bPhys.size} under {physical}; {(bGeo.filter (·.shown > 0)).size} of {bGeo.size} under {places}",
    s!"- what Cyc has no class for (counted apart): {", ".intercalate extras}",
    s!"- named but unknown to Cyc: {", ".intercalate (unknown.map (fun c => s!"{c} (nearest: {", ".intercalate (nearest known c)})"))}", "",
    "## The areas: the fifteen books and life, each its OpenCyc roots and open authority", "", "| area | roots | authority | classes | shown | % |", "|---|---|---|---:|---:|---:|"] ++
    areaRows.map (fun (a, n, k, _) => s!"| {a.id} | {", ".intercalate a.roots} | {(a.authority.map (fun au => s!"{au.title} ({au.licence})")).getD "none yet"} | {n} | {k} | {pct k n} |") ++ ["",
    "## The grain: the authorities' chapters, covered when the machine shows one of their classes", ""] ++
    chapterRows.foldl (fun l (a, cs) => l ++ [s!"### {a.id}: {(cs.filter (·.2)).length} of {cs.length} chapters", "", "| chapter | classes | covered |", "|---|---|---|"] ++
      cs.map (fun (c, ok) => s!"| {c.title} | {", ".intercalate (c.classes ++ c.shownBy.map (s!"scene {·}"))} | {if ok then "yes" else if c.classes.isEmpty && c.shownBy.isEmpty then "(not shown: no located thing)" else "no"} |") ++ [""]) [] ++ [
    "## The simulator's recipes: built, and what each new one would open", "", "| recipe | built | ingredients | shows | opens | untouched branches it reaches |", "|---|---|---|---|---:|---|"] ++
    recipeRows.map (fun (r, n, br) => s!"| {r.id} | {r.built.getD ""} | {" + ".intercalate r.parts} | {", ".intercalate r.shows} | {n} | {", ".intercalate br} |") ++ ["",
    "## What next: the largest untouched branches near the top, and their largest subclasses", "",
    "| branch | classes | level | candidates |", "|---|---:|---:|---|"] ++
    next.map (fun (b, ks) => s!"| {b.cls} | {b.size} | {b.depth} | {", ".intercalate (ks.map (fun (k, n) => s!"{k} ({n})"))} |") ++ ["",
    s!"## The higher levels: a branch over 4,000 classes opened, to four levels ({(lv.filter (·.shown > 0)).size} of {lv.size} touched)", "",
    "| branch | classes | shown | % | scenes |", "|---|---:|---:|---:|---|"] ++
    ((lv.toList.take 40) ++ (lv.toList.drop 40 |>.filter (·.shown > 0))).map row ++ ["",
    s!"## Under {physical}: the largest branches, and every touched one", "",
    "| branch | classes | shown | % | scenes |", "|---|---:|---:|---:|---|"] ++
    ((bPhys.toList.take 30) ++ (bPhys.toList.drop 30 |>.filter (·.shown > 0))).map row ++
    ["", s!"## Under {places}", "", "| branch | classes | shown | % | scenes |", "|---|---:|---:|---:|---|"] ++
    ((bGeo.toList.take 30) ++ (bGeo.toList.drop 30 |>.filter (·.shown > 0))).map row) ++ "\n"
  IO.FS.writeFile (out / "anymap.md") md
  -- lean/AnyMapCert.lean: the pairs below the physical root, in parts, and the paths
  let sub := genls.filter (fun (a, b) => phys.contains a && phys.contains b)
  let chunk := 2000
  let parts := (sub.size + chunk - 1) / chunk
  let mut lean := "/-\nThis file is generated by sherlock/Tools/AnyMap.lean (`lake exe anymap`) from NextKB and contains its\ndata, under the Creative Commons Attribution 4.0 licence (CC BY 4.0). NextKB was compiled by the\nQualitative Reasoning Group at Northwestern University (http://qrg.northwestern.edu/nextkb/), from\nCycorp's OpenCyc and other sources. Changes: the genls pairs below " ++ physical ++ ", as Lean data.\n-/\nimport AnyMap.Basic\n\nnamespace AnyMapCert\n\n"
  for j in [0:parts] do
    let xs := (sub.extract (j * chunk) ((j + 1) * chunk)).toList.map (fun (a, b) => s!"({lstr a}, {lstr b})")
    lean := lean ++ s!"def part{j} : Array (String × String) := #[\n  " ++ ",\n  ".intercalate xs ++ "]\n\n"
  lean := lean ++ "/-- The genls pairs below the physical root (both ends inside it). -/\ndef edges : Array (String × String) :=\n  " ++
    " ++ ".intercalate ((List.range parts).map (s!"part{·}")) ++ "\n\n"
  let pathEdges := (paths.foldl (fun s (_, p) => (p.zip p.tail).foldl (fun s e => s.insert e) s) ({} : Std.HashSet (String × String))).toList
  lean := lean ++ "/-- Each shown class's path up to the physical root, the class first. -/\ndef paths : List (String × List String) := [\n  " ++
    ",\n  ".intercalate (paths.map (fun (c, p) => s!"({lstr c}, [{", ".intercalate (p.map lstr)}])")) ++ "]\n\n" ++
    "/-- The steps the paths take. -/\ndef pathEdges : List (String × String) := [\n  " ++
    ",\n  ".intercalate (pathEdges.map (fun (a, b) => s!"({lstr a}, {lstr b})")) ++ "]\n\n" ++
    s!"/-- What the tool counted: the classes below the physical root, the root included. -/\ndef physicalCount : Nat := {phys.size}\n\n" ++
    s!"/-- The shown classes inside the physical root. -/\ndef shown : List String := [{", ".intercalate (shownPhys.map lstr)}]\n\nend AnyMapCert\n"
  IO.FS.createDirAll (out / "lean")
  IO.FS.writeFile (out / "lean" / "AnyMapCert.lean") lean
  IO.println s!"wrote {out / "anymap.json"}, {out / "anymap.md"}, {out / "lean" / "AnyMapCert.lean"} ({sub.size} pairs in {parts} parts, {paths.length} paths)"
  return 0

end AnyMapTool

def main (args : List String) : IO UInt32 := AnyMapTool.main args
