# [T]-Theory, the research programme

## What this is

**[T]-Theory** is the research programme: everything below. Its parts, by kind of work, each defined once in TTLib
(the programme's Lean library), where their counts are computed, never typed here:

- **The papers** (`paper/soma/`; `TTLib/Papers/Registry.lean`): where it began, as three papers meant for a thesis,
  and still the canonical core, written for peer review.
- **The Fractal Thesis** (this directory; `TTLib/Books/Series.lean`): the thesis that grew and turned out to be
  fractal. Book 0 (The Evolution: how it came about), Book 1 (the Gateway) and the domain books, each taking the same
  field problem into its own discipline's language, gathered in three volumes. It is self-similar at every zoom: the
  Gateway, the volumes, the books, each book's four-page cheat sheet, each sheet's HUD.
- **The other books** (`TTLib/Books/Works.lean`): the Field Atlas, the course (the Field Atlas textbook), Background
  (the course's companion), the Gallery of Thoughts, and *[T]-Theory: A Cultural Field Phenomenon* (the art
  programme). Part of [T]-Theory, not of the Fractal Thesis.
- **TTLib** (the theory as a Lean library), **the Soma Machine** (USM, the theory made visible) and **Sherlock**
  (USC, the compiler that checks what the documents claim, in Lean).

By product the same whole reads: **USF** (the papers, the Fractal Thesis, the other books, TTLib), **USM** and **USC**.

The programme is not itself fractal; the thesis is. (Until 11 Dec 2026 the thesis was called "the Fractal Programme",
a name that ran the two together.)

## The Fractal Thesis's books

Their numbers, titles, readers, placements and volumes are TTLib's (`TTLib/data/books.json`, written by `make ttlib`);
the documents cite them by folder (the `Book` macro; `form=number` for its number). `make help` in this directory lists
the builds: each book, its cheat sheet, the volumes and the omnibus.

## What the domain books are NOT

- They are not a rewrite of the papers, nor a simplification or popularisation.
- Each is a **test case**: it takes the master equation into one domain and derives that domain's results from it,
  labelled by what they establish.
- The point is that you do not need to be a physicist to use the framework. The geophysicist gets geophysics results;
  the game theorist gets game theory results. The equation is the same.

---

## The Soma Waterfall (process)

The V-model is the standard systems-engineering lifecycle used by ESA and NATO
for safety-critical software: the left arm decomposes requirements down to
implementation; the right arm verifies back up to acceptance. Both arms are
real and populated — the right is not a rubber stamp.

This project uses an extended V with an additional pre-formal left arm above
the standard engineering entry point. That extension is documented below
because it exists in every serious project and is almost never written down.

```
 PRE-FORMAL                          │                        VALIDATION
 (not in methodology)                │                    (right-arm mirror)
                                     │
 The Monster ────────────────────────┼──────────────── The Monster test
  diverge, brainstorm,               │                  Can a non-specialist
  lateral thinking                   │                  understand it?
  the hardest audience               │                  → book-gateway.pdf
  to reach — if you can              │                  → NLM live notebook
  reach them, you've                 │                  If yes: PROBLEM NAILED
  nailed the problem                 │                          ▲
          │                          │                          │
 The Wizard ─────────────────────────┼─────────────── Omnibus + Fractal Thesis   
  serialise — AI chats as            │                  integrated, readable by
  Pensieve; capture structure        │                  15 specialist audiences
  before it evaporates               │                          ▲
          │                          │                          │
 Sherlock Holmes ────────────────────┼──────────────── 20 individual papers
  converge — abductive               │                  each verified against
  synthesis, extract the             │                  kernel, peer-readable
  minimal type signature             │                          ▲
          │                          │                          │
──────────┼──────── ENGINEERING ENTRY POINT ───────────────────┼──────────
          │                          │                          │
 Reichenbach ────────────────────────┴──────────────── Lean 4 proofs
  formal verification                                   USF_OSAxioms.lean
  Lean 4, zero sorries                                  0 sorries · 0 axioms
  scaffold comes down                                   machine-checked
          │                                                     │
          └──────────────── KERNEL (red) ────────────────────────
                      G(x,y) = e^{-k|x-y|} / 4πk|x-y|
                      the Helmholtz Green's function
                      the single invariant both arms serve
```

**Left arm:** Everything above the engineering entry point is real work. A
conversation with an AI assistant about whether a release is correct, whether
a file should be dropped, whether a claim holds — that is the Wizard stage
work. It is not engineering. It is the cognitive scaffolding that makes
engineering possible. The names are comical precisely to make this boundary
visible: no organisation documents this phase, which is why so many projects
go wrong during it.

**Right arm — The Monster test (top):** The hardest validation in the
whole V. The Monster is not a joke audience — they are Penny from The Big
Bang Theory: intelligent, curious, no specialist background, and with no
obligation to persist if you lose them. If the gateway book and the NLM
notebook can be understood by someone with no physics, no maths, and no
clinical training, the problem is solved at the hardest level. Every
specialist audience below that is easier. This test has a binary result:
either a non-specialist can follow the argument, or the theory has not yet
been translated — not simplified, translated.

**Right arm — formal outputs (below):** The individual papers are integration
tests — each must derive its results from the kernel alone. The omnibus and
the Fractal Thesis are system integration across its domains. Zenodo and Lulu
are deployment: the public, citable, printable record.

The V-model proper — the part that counts as methodology — begins at
Reichenbach and runs right. Everything to the left of the entry point
is prior art that made the kernel possible.
