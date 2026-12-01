# USF: the theory, and how to read it

USF, the Universal Somatic Field, is [T]-Theory itself: the papers, the books, the course and the Atlas. This page
says where each part lives and how to read a claim in it. It points; the facts live where it points.

## Where it is

| What | Where |
|---|---|
| The papers | `paper/soma/<slug>/<slug>.md`; titles, DOIs and status in [`Dist/PAPERS.yaml`](https://github.com/ITI-Theory/Dist/blob/main/PAPERS.yaml) |
| The books | `books/T-Theory/<book>/` (one per discipline, the Gateway, the booklet) |
| The course and the Field Atlas | `Part2/book/field-atlas-textbook/`, `Part2/book/field-atlas/` |
| Each publication's Lean model | `TTheory/` (`TTheory/P11.lean` for P11, `TTheory/Books/Physics.lean` for the physics book, ...) |
| The verification report | [docs/VERIFICATION.md](VERIFICATION.md) (`make -C sherlock verification`) |
| The axioms: what each assumes, what rests on it | [docs/AXIOMS.md](AXIOMS.md) (`make -C sherlock axioms`) |
| What a paper was checked for | its affidavit, `registry/affidavits/<slug>.yaml` ([docs/SHERLOCK.md](SHERLOCK.md)) |

## How to read a claim

1. **Its evidence label** says how far it stands: kernel-verified, derived under assumptions, simulated, empirical
   result, interpretive, open hypothesis. The labels and what each promises: [docs/agent/THEORY-STATUS.md](agent/THEORY-STATUS.md).
2. **Its state in the model** is computed, never set: every publication is modelled in Lean, and the kernel decides
   each claim's state (proved, derived under assumptions, open, refuted, inconsistent). Where the label and the
   state differ, the ledger says so (`make -C sherlock export`, the books' side-by-side pages, VS Code and Neovim's
   marks beside the text: usc.nvim `:UscModel`, the extension's USC: Model Beside the Text).
3. **A refuted claim stays refuted**: the model keeps the original and states the repair beside it (P11's source
   sign and catalogue, ISS-130). Where a repair is a choice, it is an option (the Soma Machine's USF MODEL) and the
   claims that rest on it hold in that reading, as a microtheory (`P11.CatalogueAsBranch`).
4. **The field equation's reading is undecided** (screened or oscillating): the edition setting
   `field-reading` (docs/BUILD.md) marks each sentence that chooses one.
5. **Equations are checked against the model**: `make -C sherlock equations-match` puts each form of the master
   equation in a normal form and holds it to the model's kernel-verified sign.

## Build and add

`make help` lists the builds ([docs/BUILD.md](BUILD.md)). Your own claims beside the theory's, computed by the same
kernel, are a layer: [layers/README.md](../layers/README.md).

The other two products: [USM](USM.md), the theory made visible; [USC](SHERLOCK.md), the compiler that checks it.
