/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import UscTargets

/-!
# How USC works, as Lean (ISS-126)

A readable model of the Universal Semantic Compiler itself (the 20 Nov chat, readable-model): what it reads, what
each step makes from it and for whom, in the order a build runs them. It is not a picture of the Makefile (that is
`make -C sherlock graph`'s pipeline.svg); it is the account a reader needs, and Lean holds it to the code twice over:

* every step reads only sources or what an earlier step wrote (`steps_ordered`), so the account has no gaps;
* every step's make target exists in sherlock/Makefile (`targets_exist`, against `UscTargets.all`, generated from
  the Makefile by `python sherlock/usc.py how`), so a renamed target breaks this build, not a reader's trust.

    make -C sherlock how
-/

namespace UscHow

/-- Where a step stands in the compiler: reading sources, modelling them in Lean, judging documents against the
model, reporting, or showing the result in the app and the editors. -/
inductive Stage where
  | model | judge | report | show_
  deriving Repr, DecidableEq

/-- One step of USC: what it does in words, its stage, its make target (`make -C sherlock <target>`), and the files
or sources it reads and writes. -/
structure Step where
  name : String
  does : String
  stage : Stage
  target : String
  reads : List String
  writes : List String
  deriving Repr

/-- What USC starts from: the author's and the programme's own files, never written by USC. -/
def sources : List String :=
  ["TTheory/ (the Lean model)", "the papers and books (Markdown)", "ISSUES.md", "Me/chats and their affidavits",
   "the app's code (apps/instrument/visuals/soma-field-operator)", "the {{usc:...}} tags", "the fishing (sherlock/Fishing)"]

/-- The steps, in the order a build runs them. -/
def steps : List Step := [
  { name := "issues", does := "ISSUES.md as Lean: every issue, its status and its boxes", stage := .model,
    target := "issues", reads := ["ISSUES.md"], writes := ["Issues.lean"] },
  { name := "export", does := "the [T]-Theory model as JSON: every claim's state as the kernel computed it, every ledger's verdicts",
    stage := .model, target := "export", reads := ["TTheory/ (the Lean model)"], writes := ["bld/usc/model.json"] },
  { name := "spans", does := "where each labelled row stands in its document", stage := .model, target := "spans",
    reads := ["bld/usc/model.json", "the papers and books (Markdown)"], writes := ["bld/usc/spans.json"] },
  { name := "ledger", does := "each document's labels against the model, the cited Lean names judged by Lean",
    stage := .judge, target := "ledger", reads := ["the papers and books (Markdown)", "TTheory/ (the Lean model)"],
    writes := ["bld/sherlock/ledger.txt"] },
  { name := "cite", does := "a document's claims against the model, at their lines (the affidavits' successor)",
    stage := .judge, target := "cite", reads := ["bld/usc/model.json", "bld/usc/spans.json"], writes := ["bld/sherlock/cite.txt"] },
  { name := "equations", does := "each master equation in a normal form against the model's sign", stage := .judge,
    target := "equations-match", reads := ["the papers and books (Markdown)", "TTheory/ (the Lean model)"],
    writes := ["bld/sherlock/equations-match.txt"] },
  { name := "check", does := "the fast findings for every editor: tags, the fishing's open assumptions, coverage",
    stage := .judge, target := "usc", reads := ["the {{usc:...}} tags", "the fishing (sherlock/Fishing)", "ISSUES.md"],
    writes := ["bld/sherlock/usc.txt"] },
  { name := "chats", does := "every chat and its affidavit as Lean: the threads and what became of each", stage := .model,
    target := "chats", reads := ["Me/chats and their affidavits", "Issues.lean"], writes := ["Chats.lean"] },
  { name := "links", does := "papers, issues, chats, Make targets and the method's rows in one graph", stage := .model,
    target := "links", reads := ["Issues.lean", "Me/chats and their affidavits", "the papers and books (Markdown)"],
    writes := ["Links.lean"] },
  { name := "side", does := "each document beside the model, row by row, in HTML", stage := .report, target := "side",
    reads := ["bld/usc/model.json", "bld/usc/spans.json"], writes := ["bld/usc/side/"] },
  { name := "graph", does := "the claim graphs: what rests on a refuted claim, each ledger, the classes, the pipeline",
    stage := .report, target := "graph", reads := ["bld/usc/model.json"], writes := ["bld/usc/graph/"] },
  { name := "chat pages", does := "the chats as a reference: a page per chat, its threads and their fates",
    stage := .report, target := "chat-pages", reads := ["Me/chats and their affidavits", "ISSUES.md"], writes := ["bld/usc/chats/"] },
  { name := "usm", does := "the Soma Machine as a model: its settings and choices, under the display theorem",
    stage := .model, target := "usm", reads := ["the app's code (apps/instrument/visuals/soma-field-operator)"],
    writes := ["UsmData.lean"] },
  { name := "usm data", does := "the app's data from the model: W8, the hall's doors, USC's state and every claim for the USC screen",
    stage := .show_, target := "usm-data",
    reads := ["bld/usc/model.json", "bld/sherlock/usc.txt", "bld/sherlock/ledger.txt", "bld/sherlock/cite.txt"],
    writes := ["public/model/core.json", "public/model/usc.json", "public/model/claims.json"] },
  { name := "editors", does := "one language server, two thin clients: the findings at their lines in VS Code and Neovim",
    stage := .show_, target := "usc-lsp",
    reads := ["bld/sherlock/usc.txt", "bld/sherlock/ledger.txt", "bld/sherlock/cite.txt", "bld/sherlock/equations-match.txt"],
    writes := ["the editors' diagnostics"] }
]

/-- Every step reads only sources or what an earlier step wrote. -/
def ordered : List String → List Step → Bool
  | _, [] => true
  | known, s :: rest => s.reads.all (fun r => sources.contains r || known.contains r) && ordered (known ++ s.writes) rest

theorem steps_ordered : ordered [] steps = true := by decide

/-- Every step's make target is one sherlock/Makefile defines. -/
theorem targets_exist : steps.all (fun s => UscTargets.all.contains s.target) = true := by decide

/-- What the editors show, and which steps feed it: the findings files the language server reads. -/
def feeds (out : String) : List String :=
  (steps.filter (fun s => s.writes.contains out)).map (·.name)

end UscHow
