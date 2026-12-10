---
title: "[T]-Theory under its own compiler"
subtitle: "The verification report: every publication as a Lean model"
author: "Alistair Johnson"
lang: en-GB
model-data: bld/usc/model.json
---

Every publication of the programme is modelled in Lean 4 (`TTLib.lean`, ISS-141): the papers
(P1–P26 and the Sherlock paper, SH1), the books, the course and the Field Atlas. A claim is a
proposition. Its state is computed, never set: *kernel-verified* when a witness proves it on
Lean's standard axioms alone, *derived under assumptions* when the witness rests on a further
axiom, *open* when there is neither witness nor refutation, *refuted* when a refutation proves it
false, and *inconsistent* when both exist, which no consistent model allows. The books, the course
and the Atlas carry their own evidence labels; each label is checked against the state of the claim
it labels.

Every number below is the export's (`make -C sherlock export`), laid out by `lib/format/model.lua`.
Nothing here is typed.

# The papers

::: {.model-totals modules="TTLib.P,TTLib.Papers.SH1"}
:::

## What the model refutes

Each of these is an ISS-130 box ("found by the Lean model"), with the place in the paper and the
repair. None is a measurement: they are slips of arithmetic, statements stronger than their proofs,
and an axiom that proves False.

::: {.model-refuted modules="TTLib.P,TTLib.Papers.SH1"}
:::

# The labels

Each document's evidence labels against the model. A label *agrees* with the state it names;
*understated* means the model proves more than the label says; *unrecorded*, a measured or sourced
result the model does not hold; *unbacked*, a label stronger than the model's state (add the Lean,
or weaken the label); *contradicted*, a claim the model refutes.

::: {.model-labels}
:::

# Reproducing it

```
lake build TTLib                 # the model (module by module after a change to Claims or Labels)
lake env lean TTLib/Tools/Census.lean  # the papers' states, claim by claim
lake env lean TTLib/Tools/Export.lean  # bld/usc/model.json, which this report is laid out from
make -C sherlock verification      # this report
```
