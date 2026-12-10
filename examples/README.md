# Examples

One good example of each of the programme's formal languages, each the real thing or written from it by Lean,
never by hand. `make examples` writes the generated ones; `make examples-check` fails if they are stale.

## An affidavit (`.aff`): a document's claims, checked

Sherlock's evidence about one frozen version of a document: each claim the document's own words, the finding,
the verdict and its proof, and for a claim about the world what would falsify it. Lean checks it as it reads
it (the language: [sherlock/Affidavits/DSL.lean](../sherlock/Affidavits/DSL.lean)).

- In words: [paper/soma/the-tensor/the-tensor.aff](../paper/soma/the-tensor/the-tensor.aff), beside the paper
  it is about (P8, The Tensor). The real file, checked by `make -C sherlock aff`.
- In symbols: [the-tensor.symbolic.aff](the-tensor.symbolic.aff), the same affidavit as Lean writes it from its
  record (`❝quote❞ ¶ lines ⟨kind⟩`, `∵ finding`, `✓ ⊢ proof [K]`). It is a `.aff` too, and it checks to the same
  record: the symbols are sugar for the words.

## A book's ledger: its claims, chained to the papers

A book restates the papers. Each row of its ledger is the book's own sentence, its evidence labels and what it
states: a proposition the book writes and proves, the same proposition as a paper's claim, or, for now, words
only (a contract written first, its Lean to come). The verdicts are computed, never written.

- The Lean: [TTLib/Books/FormalMathematics.lean](../TTLib/Books/FormalMathematics.lean), chosen because it has
  every kind of row.
- In symbols: [formal-mathematics.ledger.txt](formal-mathematics.ledger.txt), written by `#symbolic`
  ([TTLib/Core/Symbolic.lean](../TTLib/Core/Symbolic.lean)) from [Examples.lean](Examples.lean): `⊨ □` words only,
  `⊨ ≡ P1.cPoleNostalgia ⇐` a paper's claim, `⊨ [p] ✓ ⊢ awe_is_universal` stated and proved here.
