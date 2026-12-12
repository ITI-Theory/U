/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Concepts.Scale
import TTLib.Concepts.Modes
import TTLib.Papers.Registry
import TTLib.Programme

/-!
# Typed counts, decided against TTLib (ISS-141 box 17)

`python sherlock/typed_counts.py` finds every number written before something the model counts (`bld/sherlock/
typed-counts.json`); this decides each against TTLib's own value: a total that disagrees is an **error** (the document
is wrong, unless the sentence names another model, such as the Field Atlas's thirty-one); a total that agrees is a
**warning** (right, but typed: cite `{{Val ...}}`). Counts that are not totals ("two levels") are left alone; nouns
TTLib has no value for yet are listed as candidates for it. Run: `make -C sherlock typed-counts`.
-/

open Lean TTLib

/-- TTLib's value for a noun, the value's id to cite, and the range of numbers that are a claim about the total (a
"400 steps" of a simulation or the "120 orders of magnitude" of the cosmological-constant problem are other
quantities). -/
def totals : List (List String × Nat × String × Nat × Nat) :=
  let v (id : String) := ((values ++ Papers.values ++ Programme.values).find? (·.id == id)).map (·.value) |>.getD 0
  [ (["level", "levels", "scale levels", "scale-levels", "scale level"], v "levels", "levels", 15, 25),
    (["step", "steps"], v "steps", "steps", 15, 24),
    (["decades", "orders of magnitude"], v "decades", "decades", 50, 70),
    (["papers"], v "programme-papers", "programme-papers", 20, 40),
    (["modes"], Mode.all.length, "the modes (TTLib/Concepts/Modes.lean)", 6, 9),
    (["dimensions"], v "dimensions", "dimensions", 9, 12) ]

/-- Other models' totals TTLib knows: the River Film's seven modes (`Mode.riverFilm`), the Field Atlas's thirty-one
levels (registry/models/atlas-31). A count equal to one of these is that model's, typed. -/
def otherModels : List (String × Nat × String) :=
  [("modes", Mode.riverFilm.length, "the River Film's modes (Mode.riverFilm)"),
   ("levels", 31, "the Field Atlas's levels (atlas-31)"), ("level", 31, "the Field Atlas's levels (atlas-31)"),
   ("dimensions", 10, "string theory's ten, eleven less the circle (Chapters.MTheoryWeb, `dim .heteroticE8`)")]

/-- Counts read and accepted (file, the typed words, why): another quantity than the model's. -/
def accepted : List (String × String × String) :=
  [("paper/soma/dark-matter-spatial-vacuum/dark-matter-spatial-vacuum.md", "60 orders of magnitude",
      "an energy ratio, E_cosm / m_φc² ~ 10^-60, not the levels' span"),
   ("paper/soma/dark-matter-spatial-vacuum/dark-matter-spatial-vacuum.md", "sixty orders of magnitude",
      "the same energy ratio"),
   ("paper/soma/sherlock-compiler/sherlock-compiler.md", "20 scale levels",
      "describes a finding: P19, P20, P21 counted 20, P11 and the Lean 21"),
   ("paper/soma/sherlock-compiler/sherlock-compiler.md", "24 papers",
      "SH1's run over the programme of 12 October 2026 (dated in its abstract and its size paragraph)"),
   ("Part2/book/field-atlas-textbook/chapters/13-eleven-dimensions.md", "Eleven Dimensions",
      "the chapter's title, the topic's name (its prose cites the values)"),
   ("Part2/book/field-atlas/theory/4-eleven-dimensions-m-theory.md", "Eleven dimensions",
      "the chapter's title, the topic's name (its prose cites the values)"),
   ("paper/soma/compose-once-play-live/compose-once-play-live.md", "thirteen movements",
      "the carving's result for one score, not a model's total"),
   ("paper/soma/dark-matter-spatial-vacuum/dark-matter-spatial-vacuum.md", "five sectors",
      "the observed energy budget's sectors, measured fractions side by side"),
   ("paper/soma/sherlock-compiler/sherlock-compiler.md", "15 domain books",
      "SH1's run over the programme of 12 October 2026 (dated in the sentence)"),
   ("books/T-Theory/formal-mathematics/book-formal-mathematics.md", "twenty-scale",
      "history: what the prose called it until 9 Dec (dated in the sentence)"),
   ("books/T-Theory/formal-mathematics/book-formal-mathematics.md", "Nineteen scale",
      "the count a theorem proves (field_layer types), not the dial's total"),
   ("Part2/book/field-atlas-textbook/chapters/13-eleven-dimensions.md", "eleven sectors",
      "the false syllogism the chapter quotes in order to refute it"),
   ("Part2/book/gallery-of-thoughts/rooms/08-fifteen-books.md", "fifteen domain books",
      "history: the books of 8 and 9 August 2026 (dated in the sentence)"),
   ("books/T-Theory/social-science/book-social-science.md", "23 papers",
      "Concepts in interaction, the Phil. Trans. B theme issue (Borghi et al. 2023), not the programme")]

/-- The words TTLib has no value for yet, when they are counted as totals: candidates. -/
def candidates : List (String × Nat) := [("books", 12), ("scales", 15), ("scale", 15), ("sectors", 4), ("movements", 10)]

#eval show IO Unit from do
  let top ← IO.Process.output { cmd := "git", args := #["rev-parse", "--show-toplevel"] }
  let root : System.FilePath := top.stdout.trimAscii.toString
  let j ← IO.ofExcept (Json.parse (← IO.FS.readFile (root / "bld/sherlock/typed-counts.json")))
  let arr ← IO.ofExcept j.getArr?
  let mut out : Array String := #[]
  let mut errs := 0
  let mut warns := 0
  let mut cands := 0
  for c in arr do
    let get (k : String) := (c.getObjValAs? String k).toOption.getD ""
    let n := (c.getObjValAs? Nat "number").toOption.getD 0
    let model := (c.getObjValAs? Bool "model").toOption.getD false
    let noun := get "noun"
    let dated := (c.getObjValAs? Bool "dated").toOption.getD false
    let at_ := s!"{get "file"}:{(c.getObjValAs? Nat "line").toOption.getD 0}"
    match totals.find? (fun (ns, _, _, _, _) => ns.contains noun) with
    | some (_, want, id, least, most) =>
      if n < least || n > most then continue
      if let some (_, _, which) := otherModels.find? (fun (w, k, _) => w == noun && k == n) then
        out := out.push s!"{at_}: info: \"{get "typed"}\" is {which}: name the model, cite it once TTLib holds it"
        continue
      -- an accepted reading first: a title's count is a name, right or not
      if accepted.any (fun (f, t, _) => f == get "file" && t == get "typed") then
        out := out.push s!"{at_}: info: \"{get "typed"}\" accepted (sherlock/report/TypedCounts.lean, `accepted`)"
        continue
      -- papers: the programme's 26, or 27 with the checker's own (SH1), are both TTLib's
      let ok := n == want || (id == "programme-papers" && n == want + 1)
      if ok then
        warns := warns + 1
        out := out.push s!"{at_}: warning: \"{get "typed"}\" is right but typed: cite TTLib ({id})"
      else if dated then
        out := out.push s!"{at_}: info: \"{get "typed"}\" in a dated sentence: that time's count (TTLib's today is {want})"
      else if model then
        out := out.push s!"{at_}: info: \"{get "typed"}\" (another model is named in the sentence; TTLib's own is {want})"
      else
        errs := errs + 1
        out := out.push s!"{at_}: error: \"{get "typed"}\": TTLib has {want} ({id})"
    | none =>
      if accepted.any (fun (f, t, _) => f == get "file" && t == get "typed") then
        out := out.push s!"{at_}: info: \"{get "typed"}\" accepted (sherlock/report/TypedCounts.lean, `accepted`)"
        continue
      if let some (_, least) := candidates.find? (·.1 == noun) then
        if n ≥ least then
          cands := cands + 1
          out := out.push s!"{at_}: info: \"{get "typed"}\": no TTLib value for {noun} yet (a candidate)"
  IO.FS.writeFile (root / "bld/sherlock/typed-counts.txt") ("\n".intercalate out.toList ++ "\n")
  for l in out do if (l.splitOn ": error:").length > 1 then IO.println l
  IO.println s!"typed counts: {errs} wrong, {warns} right but typed, {cands} candidates for TTLib; \
    bld/sherlock/typed-counts.txt"
