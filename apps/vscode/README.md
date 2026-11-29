# [T]-Theory Explorer (preview)

All of [T]-Theory in one package, in three parts:

- **The theory** (USF): the programme's papers and books, each opening its DOI.
- **The Soma Machine** (USM): the programme's instrument, a mind–body explorer
  from the whole person down to the synapse and out to the cosmos, in 3D, in an
  editor tab.
- **The compiler** (USC, the Universal Semantic Compiler, with **Sherlock**): it
  checks what documents claim, and its findings appear as compiler errors.

![The stone in the ureter: pain as waves](media/ureter.png)

## What it does

- **Soma Machine: Open** shows the explorer in a tab: fourteen stops
  (HUMAN, BODY, WAY IN, BRAIN, LIMBIC, THOUGHT, NEURON, MEMORY, LANDSCAPE, DYAD,
  PATH, URETER, FLY, SCORE). **Soma Machine: Go to a Stop…** jumps straight to one.
- **View in Soma Machine** (a lens at the top of a file, or in the editor's
  context menu):
  - a Lean file opens its tower in the *city of code*: every declaration,
    marked ✓ theorem, = definition, ◆ axiom, ✗ resting on `sorry`;
  - a document opens the stop its text (or your selection) is about.
- **Sherlock's findings** appear in Problems as errors and warnings, wherever
  the workspace has Sherlock's ledger (`bld/sherlock/ledger.txt`, one
  `file:line: error|warning: message` per line). They reload when the ledger
  changes. **Sherlock: Check** runs the ledger again. A finding that names a
  Lean declaration offers a quick fix: *View in Soma Machine*.

![A Lean module as a tower in the city of code](media/tower.png)

- **[T]-Theory: Open a Paper or Book…** lists the programme's papers, datasets
  and books and opens the one you pick at its DOI.
- **USC's findings** appear in Problems too (`bld/sherlock/usc.txt`): tags that
  break the grammar, tags not yet triaged, and the method's open assumptions at
  their lines in the Lean. **USC: Check** refreshes them in seconds, without Lean.
- **USC: Tag the Selection…** marks lines as an idea, a loose end, a decision or
  a question where they were said; **USC: Open the Ideas List** shows what the
  programme's conversations leave open.
- Affidavits (`.aff`) open as their own language, and `{{usc:...}}` tags are
  highlighted in Markdown.

- **The model beside the text**: in a book, the course or the Atlas, each line a claim of the Lean model
  covers has a bar in its state's colour and its label's verdict after it (agrees, understated, unrecorded,
  UNBACKED, CONTRADICTED); hover for the claim. **USC: Lean to the Side** and **USC: Back to the Text** jump
  between a claim's text and its Lean (`make -C sherlock spans` builds what they read).

## Neovim

The same commands are in Neovim: `usc.nvim`, in the repository at `apps/nvim`
(`:help usc`). A Vim user who prefers VS Code can add the vscode-neovim
extension; this extension works beside it.

## What it needs

Nothing for the Soma Machine: it is bundled (a few MB) and runs offline,
apart from the maths and display fonts, which load from the web. No AI model
is involved.

Sherlock's findings come from the [T]-Theory repository
([ITI-Theory/U](https://github.com/ITI-Theory/U)), where Python extracts the
claims and Lean decides them. The extension reads the results.

**Sherlock: Set up** builds Sherlock in a clone of that repository: Mathlib's
prebuilt cache for Lean (several GB), NextKB, the OpenCyc knowledge base (about
20 MB, checked against its SHA-256), OpenCyc in Lean, the affidavits and the
ledger. It needs Lean (elan) and make, asks before it starts, and can take an
hour or more. It does not install Lean.

## Settings

- `sherlock.ledgerFile`: where the findings are (default `bld/sherlock/ledger.txt`).
- `sherlock.checkCommand`: what **Sherlock: Check** runs (default `python sherlock/ledger.py report`).
- `sherlock.setupCommand`: what **Sherlock: Set up** runs (default `make sherlock-setup`).
- `sherlock.codeLens`: show the *View in Soma Machine* lens (default on).
- `usc.findingsFile`, `usc.checkCommand`, `usc.ideasFile`: where USC's findings
  are, what **USC: Check** runs, and where the ideas list is.
- `usc.findingsFrom`: `server` (default): Problems gets the findings from USC's
  language server (`sherlock/usc_lsp.py`, the one Neovim's usc.nvim uses), every
  file's, open or not; `files`: read the findings files here. Without Python the
  files are read. `usc.python`: the Python that runs the server.

## Note

The Soma Machine is a research and teaching instrument. Its body and mind
views (pain, C-PTSD, ADHD, the stone) are models and illustrations, **not
medical advice**.

## Credits

The set-up builds OpenCyc in Lean from NextKB (`docs/LEAN.md`, Headers). As NextKB's licence asks:

> This work includes data from NextKB, which was compiled by the Qualitative Reasoning Group at Northwestern University. NextKB is freely available under the Creative Commons Attribution 4.0 license from http://qrg.northwestern.edu/nextkb/index.html. The included data was created by contributors to the Qualitative Reasoning Group, contributors to Cycorp's OpenCyc, University of California at Berkeley's FrameNet project, the VerbNet project, and Princeton University's WordNet project. For details of attributions, please see http://www.qrg.northwestern.edu/nextkb/license.html

© Alistair Johnson. Code Apache-2.0; text and figures CC BY 4.0 (LICENSE.md).
