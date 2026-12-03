# usc.nvim

Sherlock, USC (the Universal Semantic Compiler) and the Soma Machine in Neovim: the sibling of the VS
Code extension in `apps/vscode`. Its findings appear as diagnostics; it tags lines where things were said;
it opens a file's view in the Soma Machine; it shows the Lean model beside the text (each modelled line in its
claim's state colour, `:UscLean` to its Lean, `:UscBack` back). Help: `:help usc`.

It needs a clone of [ITI-Theory/U](https://github.com/ITI-Theory/U) (the commands run its `sherlock/`
tools) and Neovim 0.10 or later. No AI model is involved.

## Install

From the clone, with any plugin manager:

```lua
-- lazy.nvim
{ dir = "~/prj/git/ITI-Theory/U/apps/nvim", name = "usc.nvim" }
```

```vim
" vim-plug, straight from GitHub
Plug 'ITI-Theory/U', { 'rtp': 'apps/nvim' }
```

Or with no plugin manager, in `init.lua`:

```lua
vim.opt.runtimepath:append(vim.fn.expand("~/prj/git/ITI-Theory/U/apps/nvim"))
```

New to Neovim: [docs/NEOVIM.md](../../docs/NEOVIM.md), the keys this work needs on one page.

Then `:UscCheck` in any file of the clone. Set `$USC_U` to the clone to use the commands on files
outside it (the chats).

`:UscLayout v(chat*2,h(ideas,term))` lays out the tab in the Soma Machine's layout language; a tiles-page
tile `app:nvim{v(chat*2,h(ideas,term))}` starts Neovide so (ISS-143). Its check, from the clone:
`nvim --headless --clean -l apps/nvim/tests/layout_check.lua`.

In the Soma Machine's shell (MOTHER's `/shell`, the Neovim profile) Neovim starts at home: `require('usc').home()`,
the model's marks on, the current work open, the models one key away (`<leader>um`, `ul`, `ub`, ...; `:help usc`).
Its check: `nvim --headless --clean -l apps/nvim/tests/home_check.lua`.

`:UscSide` opens a document beside its Lean facts, linked: the River Film's prose on the left,
`paper/proofs/MovieFacts.lean` on the right, each `-- prose: "words"` anchor tying facts to a passage, so the
cursor in either pane moves the other (ISS-156; `<leader>us`; the SHELL's "side" profile).
Its check: `nvim --headless --clean -l apps/nvim/tests/side_check.lua`.

`:UscIssues [view]` shows the issues as an outline beside ISSUES.md, sliced by a view in `docs/agent/views/`
(a filter, a grouping, a sort and an order of its own, for a task such as UAT or a wrap-up; `author` is what needs
the author); `<CR>` goes to the box, `v`, `g`, `s`, `f` change the view, `e` edits its order. Its check:
`nvim --headless --clean -l apps/nvim/tests/issues_check.lua`.

`:UscBoard` (`<leader>uk`, `HAL usc board`) is the board: the kanban of the issues, a few cards at a time (NEXT and
IN PROGRESS with their limits, ON HOLD, UAT; the backlog folded), each card with its open boxes, what needs the author
(DEV, UAT or RELEASE, from the author view) and its chats' threads. `m` moves a card (docs/agent/board.md changes,
ISSUES.md never), `o` opens the same board in the browser (the app's board.html), paired through MOTHER's bridge: the
card under the cursor, or the issue the cursor is in ISSUES.md, is lit there, and a click there opens the issue here.
Its checks: `nvim --headless --clean -l apps/nvim/tests/board_check.lua` and `npm run check:board`.

`:UscChat` opens the chat being written (the newest in `Me/chats/Inbox`) with a live outline beside it: the branches
not taken (the offers the answers made that no later prompt took, newest first: `chats.py outline`), its threads
and what became of each, every prompt with its time, following the file as it is saved. Its check:
`nvim --headless --clean -l apps/nvim/tests/chat_check.lua`.

A prompt for the coding agent can be written in Neovim: `:UscDraft` opens a dated draft in `Me/chats/drafts`
(spelling on, en_GB), `<leader>ui` in it tags a line as an IDEA, and `:UscSend` sends it to VS Code's chat (or,
with `send_to = "terminal"`, the Copilot CLI in a split); the draft records when and where it went. Its check:
`nvim --headless --clean -l apps/nvim/tests/draft_check.lua`.

## Credits

The set-up builds OpenCyc in Lean from NextKB (`docs/LEAN.md`, Headers). As NextKB's licence asks:

> This work includes data from NextKB, which was compiled by the Qualitative Reasoning Group at Northwestern University. NextKB is freely available under the Creative Commons Attribution 4.0 license from http://qrg.northwestern.edu/nextkb/index.html. The included data was created by contributors to the Qualitative Reasoning Group, contributors to Cycorp's OpenCyc, University of California at Berkeley's FrameNet project, the VerbNet project, and Princeton University's WordNet project. For details of attributions, please see http://www.qrg.northwestern.edu/nextkb/license.html

© Alistair Johnson. Code Apache-2.0.
