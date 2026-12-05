/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Tools.SemtransData

/-!
# The senses of words, with their binding templates, read in Lean (ISS-155)

`lake exe semtrans [NEXTKB_DIR] [OUT]` (run from `sherlock/`; defaults `../bld/sherlock/raw/nextkb`,
`../bld/sherlock/semtrans-lean.json`). The port of `semtrans.py build`'s first half (the tool rule: the end tool is
Lean). Each FrameNet semantic translation in NextKB (`FNVerbSemtrans`, `FNNounSemtrans`, `FNAdjSemtrans`) says what a
word means in OpenCyc: the type of the thing it names (`(isa :ACTION IncreaseAction)`), its FrameNet frame, and its
BINDING TEMPLATE: which grammatical slot (`:SUBJECT`, `:OBJECT`, `:OBLIQUE-OBJECT` with its preposition ...) is bound
by which OpenCyc predicate. Those are the only readings a word may have.

Written in the shape `semtrans.py` writes (a word's senses numbered in the order NextKB gives them, its files read in
the zip's order: alphabetical, case aside), so the two can be compared entry for entry (`semtrans_compare.py`). The
programme's own vocabulary is checked by `lake exe vocabcheck` and merged by `semtrans.py build`. The reading itself is
Tools/SemtransData.lean.
-/

namespace SemtransTool

def main (args : List String) : IO UInt32 := do
  let root : System.FilePath := args.headD "../bld/sherlock/raw/nextkb"
  let out : System.FilePath := (args.drop 1).headD "../bld/sherlock/semtrans-lean.json"
  let (words, frames, n, nfiles) ← read root
  let keys := words.toList.map (·.1) |>.toArray.qsort (· < ·)
  let body := keys.toList.map fun k => jstr k ++ ": " ++ jarr (((words.getD k #[]).toList.zipIdx).map fun (s, i) => s.json i)
  IO.FS.writeFile out ("{\"source\": \"nextkb_files_20190107.zip\", \"senses\": " ++ toString n ++ ", \"frames\": "
    ++ toString frames.size ++ ", \"words\": {" ++ ", ".intercalate body ++ "}}\n")
  IO.println s!"wrote {out}: {n} senses, {frames.size} frames, {keys.size} words, from {nfiles} files"
  return 0

end SemtransTool

def main := SemtransTool.main
