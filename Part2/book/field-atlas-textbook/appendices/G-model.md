# The course against the model {#app:model}

Every chapter of this course labels its claims (@ch:evidence-proof). The programme models them in Lean 4: each labelled claim is a claim of the model (`TTheory.Course`), chained to the paper that carries it, and its state is computed from a witness or a refutation, never set by hand. The table gives each claim's labels against that state, with the verdict: *agrees*; *understated*, when the model proves more than the label says; *unrecorded*, a measured or sourced result the model does not hold; *unbacked*, a label stronger than the model's state; *contradicted*, a claim the model refutes. It is generated when the book is built: nothing in it is typed. The whole programme's report is `docs/VERIFICATION.md`.

::: {.model-ledger ledger="TTheory.Course.ledger"}
:::