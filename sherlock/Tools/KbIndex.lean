/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Tools.KbData

/-!
# The KB index, read in Lean (ISS-155)

`lake exe kbindex [NEXTKB_DIR] [OUT]` (run from `sherlock/`; defaults `../bld/sherlock/raw/nextkb`,
`../bld/sherlock/kb-index-lean.json`). The port of `semtrans.py`'s `build_kb`: what the reading validator needs to
check a reading against OpenCyc. From every ground triple in NextKB's KRF files: the constants; `isa` and `genls`;
each predicate's `arity` and argument types (`arg1Isa` … `arg5Isa`); `genlPreds`; `disjointWith`, both ways, and as
written. Written in `build_kb`'s shape, so `kbindex_compare.py` can hold the two to each other. The reading itself
is Tools/KbData.lean, shared with `lake exe vocabcheck`.
-/

namespace KbIndexTool

def main (args : List String) : IO UInt32 := do
  let root : System.FilePath := args.headD "../bld/sherlock/raw/nextkb"
  let out : System.FilePath := (args.drop 1).headD "../bld/sherlock/kb-index-lean.json"
  let k ← read root
  let consts := k.names
  let arityJ := "{" ++ ", ".intercalate ((k.arity.toList.toArray.qsort (fun a b => a.1 < b.1)).toList.map fun (n, v) => jstr n ++ ": " ++ toString v) ++ "}"
  let argJ := "{" ++ ", ".intercalate ((k.argIsa.toList.toArray.qsort (fun a b => a.1 < b.1)).toList.map fun (p, v) =>
    jstr p ++ ": {" ++ ", ".intercalate ((v.toList.toArray.qsort (fun a b => a.1 < b.1)).toList.map fun (n, t) => jstr n ++ ": " ++ jstr t) ++ "}") ++ "}"
  IO.FS.writeFile out ("{\"constants\": " ++ jarr (consts.map jstr) ++ ", \"isa\": " ++ mapJson k.isa ++ ", \"genls\": " ++ mapJson k.genls
    ++ ", \"arity\": " ++ arityJ ++ ", \"argIsa\": " ++ argJ ++ ", \"genlPreds\": " ++ mapJson k.genlPreds
    ++ ", \"disjointWith\": " ++ mapJson k.disjoint ++ ", \"disjointOrig\": " ++ jarr ((sortedArr k.disjointOrig).map jstr) ++ "}\n")
  IO.println s!"wrote {out}: {consts.length} constants, {k.arity.size} predicates with an arity, {k.argIsa.size} with argument types, from {k.files} files"
  return 0

end KbIndexTool

def main := KbIndexTool.main
