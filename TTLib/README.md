# TTLib: [T]-Theory as a Lean library

The theory's one place for every reusable fact: its claims and their proofs, the equations, the concepts, the
values (21 levels, 20 steps), the observations it is held against. The papers, the books, the registry, the
Soma Machine and Sherlock cite it (`{{Eq id}}`, `{{Val id}}`) and never retype it. The rules: docs/LEAN.md; the
plan: ISSUES.md, ISS-141.

| Folder | What is in it | Names |
|---|---|---|
| `Core/` | the machinery: what a claim is (`Claim`, `Witness`, `Refutation`, `#status`), the evidence labels, an equation, the contract, the claims in symbols (`#symbolic`, `#holes`) | short: `TTLib.Claim` |
| `Papers/` | one chapter per paper, read like the paper, its claims at the end (`Papers/P1/Cyc`, P1's OpenCyc grounding; P19's and P20's dials apart, as they import Physlib) | `TTLib.Papers.P11` |
| `Books/` | each book's ledger, its rows chained to the papers (`Books/Common`, the rows they share) | `TTLib.Books.Physics` |
| `Course/` | the course's chapters | `TTLib.Course` |
| `Chapters/` | the topics no one paper owns: the compact space, the M-theory web, scale and time, the reading by regime, subjects, the method | `TTLib.Chapters.Reading` |
| `Machine/` | the Soma Machine's models: the atlas, the browser, the hall | `TTLib.Machine.Atlas` |
| `Equations/` | every equation once, cited by id | `TTLib.Equations` |
| `Concepts/` | the modes; scale (`Level := Fin 21`, `Step := Fin 20`) | `TTLib.Concepts` |
| `Observations/` | third-party data, cosmology first (Planck 2018, DESI DR2), and the predictions held against it | `TTLib.Observations` |
| `Experiments/` | trials of a method before it joins the library | |
| `Tools/` | run, not imported: `Census` (every claim's state), `Closure` (what TTLib imports from outside), `Export` (the model as JSON), `DataExport` (`data/`) | |
| `data/` | the published data (`make ttlib`, committed; `make ttlib-check`) | |

Build it one module at a time: `make lean-seq` (`MODULES="TTLib.Papers.P11"` for one and what imports it), never
`lake build TTLib` (the modules build in parallel and the machine runs out of memory). The state of every claim:
`lake env lean TTLib/Tools/Census.lean`. A ledger in symbols: `#symbolic` (examples/README.md).

## Credits

TTLib grounds P1 in OpenCyc's terms (`Papers/P1/Cyc`), built in Lean from NextKB (docs/LEAN.md, Headers). As NextKB's licence asks:

> This work includes data from NextKB, which was compiled by the Qualitative Reasoning Group at Northwestern University. NextKB is freely available under the Creative Commons Attribution 4.0 license from http://qrg.northwestern.edu/nextkb/index.html. The included data was created by contributors to the Qualitative Reasoning Group, contributors to Cycorp's OpenCyc, University of California at Berkeley's FrameNet project, the VerbNet project, and Princeton University's WordNet project. For details of attributions, please see http://www.qrg.northwestern.edu/nextkb/license.html
