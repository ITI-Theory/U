# Changelog

## 0.4.0 (preview)

- **Layers: your claims beside [T]-Theory's** (ISS-142). A `.usc` file is a small language of claims (layer, by,
  claim, rests-on, why), highlighted. **USC: Check this Layer** compiles it to Lean against the model and shows each
  claim's computed state at its line in Problems: resting on a model claim it stands or falls with it; with nothing
  to rest on it is your hypothesis, open. The layer reads the model; it never changes it. Example and how-to:
  `layers/` in the repository. The same as usc.nvim's `:UscLayer`.
- **One USC server, two thin clients** (ISS-129): Problems gets its findings from USC's language server
  (`sherlock/usc_lsp.py`), as Neovim does: every file's, open or not (`usc.findingsFrom`, default `server`; `files`
  reads the findings files as before, and is the fallback without Python). The equation match and the AI-use
  check's findings are in Problems too.
- A claim of your own may say what it states in Lean (`states:`) and prove it (`proof:`) or disprove it
  (`disproof:`): the kernel computes its state, and a Lean error shows at the line you wrote. The Lean lines are
  highlighted as Lean.
- The Soma Machine in the tab is the new one: the philosophy settings (DREAM, HALL, BOOK, SELF, READING), the
  window manager's tiles (`tiles.html`), the phone layout, and the practitioner's tour.
## 0.3.0 (preview)

- **The model beside the text** (ISS-136): every publication of the programme is a Lean model; in a book, the
  course or the Atlas, each modelled line has a bar in its claim's state colour (kernel-verified, derived, open,
  refuted, inconsistent) and the verdict of its evidence label after the line; the hover gives the claim and what
  it rests on. **USC: Lean to the Side** opens the claim's Lean beside the text; **USC: Back to the Text** goes from
  a claim's Lean to the lines that state it. From `bld/usc/model.json` and `spans.json` (`make -C sherlock spans`),
  reloaded when they change. The same as usc.nvim's `:UscModel`, `:UscLean`, `:UscBack`.

## 0.2.0 (preview)

- Renamed **[T]-Theory Explorer** (was Sherlock & the Soma Machine): the theory, the Soma Machine and the
  compiler in one package.
- USC, the Universal Semantic Compiler, beside Sherlock: its findings in Problems (tag errors, tags not yet
  triaged, the method's open assumptions), from `bld/sherlock/usc.txt`; **USC: Check** refreshes them in
  seconds, no Lean.
- **USC: Tag the Selection…**: mark lines as an idea, a loose end, a decision or a question where they were
  said (`{{usc:begin ...}}` and `{{usc:end ...}}` lines), the same as Neovim's `:UscIdea`.
- **USC: Open the Ideas List**.
- **[T]-Theory: Open a Paper or Book…**: the programme's papers, datasets and books (from its registry),
  each opening its DOI; one not yet on Zenodo opens its local PDF when there is one.
- The `.aff` language (affidavits, YAML with dispositions highlighted), and the `{{usc:...}}` tags
  highlighted in Markdown and affidavits.

## 0.1.0 (preview)

- The Soma Machine in an editor tab: fourteen stops, from the whole person to the synapse and
  out to the cosmos, in 3D; Go to a Stop.
- View in Soma Machine: a Lean file opens its tower in the city of code; a document opens the
  stop its text is about.
- Sherlock's findings as errors and warnings in Problems, reloaded when the ledger changes;
  Sherlock: Check; a quick fix to view a finding's declaration.
- Sherlock: Set up: the local build Sherlock's Lean checks need, after a warning.
