# Neovim in the Soma Machine: a cheatsheet

Neovim is the Soma Machine's editor (MOTHER's `/shell`) and USC's first face: the issues, the chats and the model's
marks, all from the keyboard. This page is for someone who has never used it, and only the keys this work needs; it
grows as they are needed (the last section). Inside Neovim, `:help usc` has every USC command in full.

## Start and stop

| To | Do |
|:--|:--|
| start, on the issues | in Git Bash: `HAL usc issues` (your `author` view) |
| start, on the newest chat | `HAL usc chat` |
| start, nothing open | `HAL usc` |
| quit everything | `:qa` then Enter (`:qa!` to quit without saving) |
| lost, or stuck | press `Esc` (twice if need be): back to normal mode, where everything below works |
| try things without fear | `HAL usc sandbox`: a throwaway copy of U (U-sandbox), Neovim says SANDBOX at the bottom; `HAL usc sandbox reset` puts it back, `remove` deletes it |

Paste into Git Bash with `Shift+Insert` or a right-click (in VS Code's terminal, `Ctrl+V`).

## The one idea: modes

Neovim's keys do different things in different modes.

| Mode | What it is for | Get in | Get out |
|:--|:--|:--|:--|
| normal | moving and commands (where you start) | `Esc` | |
| insert | typing text | `i` (before the cursor), `a` (after), `o` (a new line below) | `Esc` |
| command | the line at the bottom, after a colon | `:` | Enter runs it, `Esc` cancels |
| visual | selecting lines | `V` (whole lines), `v` (characters) | `Esc` |

## Moving

| Key | Moves |
|:--|:--|
| `h` `j` `k` `l` (or the arrows) | left, down, up, right |
| `w` / `b` | a word forward / back |
| `0` / `$` | the start / end of the line |
| `gg` / `G` | the top / bottom of the file |
| `Ctrl+d` / `Ctrl+u` | half a screen down / up |
| `/word` Enter, then `n` / `N` | search for a word, the next / previous match |
| `:4071` Enter | go to line 4071 |
| `Ctrl+o` | back to where you were |

## Finding things

| Key | Does |
|:--|:--|
| `Space h` | a heading in this file, by typing: in ISSUES.md type `081` for ISS-081 (Enter goes there) |
| `gO` | every heading of this file in a list beside it (Neovim's own outline; Enter goes there) |
| `Space e` | the files, as a tree from this file: `l` or Enter opens, `h` goes up, `q` closes. The list is editable (rename, new, delete), and only `=` then `y` applies an edit to disk; a delete goes to a trash folder |
| `Space f` | a file anywhere, by typing part of its name |
| `Space /` | text in every file (type; the matches update as you type) |
| `Space b` | the files you have open |
| `Space E` | a file tree on the left that stays (Neovim's own, netrw); `Space E` again closes it |
| `Space o` | the file in miniature on the right, its headings and git changes marked; click in it to jump |
| `gx` | the file or link under the cursor in its own program (a PDF in the PDF viewer, a page in the browser) |

In every picker: type to narrow, `Ctrl+n` / `Ctrl+p` (or the arrows) to move, Enter to choose, `Esc` to leave. Press
`Space` and wait a moment: a list of what can follow appears (and the same after `g`, `z`, `[`, `]`, `Ctrl+w`).

## Markdown and Lean

| Key | Does |
|:--|:--|
| `Space m` | Markdown drawn (headings, tables, boxes) or plain, to edit |
| `Space p`, `:UscPreview` | this Markdown file in the browser, as pandoc builds it (ISSUES.md: about 10 seconds) |
| a `.lean` file | lean.nvim: the infoview (the goals, the messages) beside it; `Space i` opens or closes it |
| `Space M` | save everything and run `make` in a window below (the project's own `makeprg`); `Ctrl+w q` closes it |

The open files are tabs along the top; lines git sees as changed are marked in the margin (the neovim-rice chat,
30 Nov). A project's own Neovim settings go in its `.nvim.lua` (Neovim asks once whether to trust it); what every
editor shares stays in its `.prj`. In USM's shell the icons need a Nerd Font on this machine (Symbols Nerd Font
Mono, installed for this user, not shipped: one of its icon sets has no licence).

## The Stream Decks (the glass cockpit)

Two Stream Deck XLs, as the neovim-rice chat designed them ("XEmacs meets a Garmin G1000"): the left deck a PFD that
never changes (the everyday keys, grouped by colour: green moving, yellow searching, orange copying, blue the files,
purple the panels), the right an MFD of four pages (BUILD AND GIT, LEAN LOGIC, LEAN TYPES, MARKDOWN) chosen by the four
keys down its right edge. `python U.Dot/streamdeck/usc_vim_decks.py` writes them to `U.Dot/streamdeck/build/`: double-
click each `.streamDeckProfile` to import it, give the PFD to the left deck and the MFD's four to the right;
`decks.png` shows every key. Every key sends a real usc-vim key; the symbols, tactics and snippets are typed as text,
so use those in insert mode. Extra keys for the decks: `Space w` saves, `Space ,` and `Space .` the tab left and
right, `Space x` closes the tab, `Esc` clears the search.

**On a tablet (THE KEYS).** The same decks as 32 big keys in the Soma Machine: `keys.html?deck=pfd` (or `mfd`), on any
screen, a tablet among them. A tap goes to the bridge, which sends that key into the running usc-vim through
Neovim's own remote channel (usc-vim listens on `\\.\pipe\usc-vim`; the first one started gets the keys), so the
key lands in Neovim whichever window has the focus. Only the decks' own keys can be sent, from local pages only.
Needs the bridge (`apps/instrument/mother`) and the decks (`python U.Dot/streamdeck/usc_vim_decks.py`).

**Beside it (THE CHART TABLE).** `chart.html`, the navigator's table for a tablet beside the big screen (as a pilot's
EFB): on the left the moving map, the 21 floors up the side against the 84 eras in order across (not to scale), the
machine's place lit and a tour's route drawn on it; on the right the documents for the floor: its card (HERE), its
papers and books with their DOIs from `Dist/PAPERS.yaml` and the course chapters (PAPERS), its eras, the routes (the
tours) and the reading. A tap looks a floor or an era up without moving the machine (PLANNING); GO sends the machine
there and the table follows it again. In the same browser it hears the machine on the screens' channel; on a tablet
of its own, open it once with `?relay=URL&token=T` (the relay, `apps/instrument/mother/relay.py`). Checked by
`npm run check:chart`.

## Windows

| Key | Does |
|:--|:--|
| `Ctrl+w` then `w` | to the next window (the outline, ISSUES.md) |
| `Ctrl+w` then `h` / `l` | to the window on the left / right |
| `Ctrl+w` then `q` | close this window |
| `za` | fold or unfold the group under the cursor (the outline) |

## Editing, a little

| Key | Does |
|:--|:--|
| `x` | delete the character under the cursor |
| `r` then a key | replace one character (`r` `x` on the space in `[ ]` ticks a box) |
| `dd` / `p` | cut the line / put it below the cursor (how a view's order is changed) |
| `u` / `Ctrl+r` | undo / redo |
| `:w` Enter | save |

## USC

The leader key is the space bar: `Space` `u` `o` means press them one after another.

| Key or command | Does |
|:--|:--|
| `Space u o`, `:UscIssues [view]` | the issues' outline beside ISSUES.md, sliced by a view (`docs/agent/views/`) |
| in the outline: Enter, `x`, `n`, `c` | go to the box in ISSUES.md; tick or untick it (saved); a dated note under it (type, `Esc`, `:w`); the chats that led to this issue (pick one: it opens where the thread starts) |
| in the outline: `v`, `g`, `s`, `f`, `e`, `R`, `q` | another view; group by; sort by; filter; edit the view's order; read again; close |
| `:UscIssue 81` | straight to ISS-081 in ISSUES.md |
| `Space u r`, `:UscRead 81`; `r` in the outline | ISS-081 read cleanly: its done boxes folded, one line per run ("✓ 12 done"); `zo` opens one, `zE` removes them |
| `Space u n`, `:UscNew [since]` | what changed since yesterday (or a date, `2026-11-28`, or a commit); Enter on an ISS number goes there |
| `Space u C`, `:UscChat` | the newest chat, its outline beside it, both following the file as it is saved; in the outline `i` on a thread opens the issue it went to (`→ ISS-NNN`) |
| `Space u d`, `:UscDraft` | a new prompt in a draft (spelling on); `:UscSend` sends it to Copilot |
| `Win+H` (in insert mode) | Windows voice typing: think aloud into a draft |
| `Space u i` | tag the line (or the selected lines) as an idea, where it was said |
| `Space u l` | the ideas list from the chats |
| `Space u c` | USC's checks as messages at their lines (`]d` / `[d` to the next / previous) |
| `:UscRecall words` | "didn't I think about ...?": every chat thread, best match first |
| `:UscBrowse` | "there was something else": pick by product, kind, then the thread |
| `:UscModel` | the Lean model's marks beside a book's lines (`:UscLean` to the claim's Lean, `:UscBack` back) |

## Where the servers fit

Nothing to start by hand. `HAL usc ...` starts Neovim in the terminal; the USC commands call `sherlock/usc.py` when
used. USC's language server (`sherlock/usc_lsp.py`, the same one VS Code uses) starts by itself for `.usc` files;
`:UscLsp` turns it on elsewhere. Later, a Neovim started with `--listen` can be told by the Soma Machine "open this
file at this line", and Neovide is a nicer window for the same Neovim.

## Learning more

`:Tutor` (Neovim's own lesson, about 30 minutes, inside Neovim); `:help usc`; `:help` anything.

## Learned on the way

Added as it comes up, dated.

- 29 Nov: barebones was the start, like Arch: plugins come as the work needs them. The first four (mini.nvim:
  files, pick, clue; render-markdown; lean.nvim and plenary) are installed by `usc-vim` itself the first time, pinned in
  U.Dot/nvim-usc/nvim-pack-lock.json; `:lua vim.pack.update()` updates them.
- 29 Nov: the file tree asked "pending file system actions ... Close without synchronization?": a key had edited
  the list. `y` closes and throws the edit away (nothing on disk changed); edits reach the disk only with `=` and a yes.

- 29 Nov: `usc-vim` was nowhere to be found; it is `HAL usc` now. A pasted line in Git Bash: `Shift+Insert`.
- 29 Nov: in VS Code, `Ctrl+Shift+O` in ISSUES.md and the issue's number finds any issue.
- 15 Dec: the terminal is WezTerm (installed with winget; config in U.Dot/wezterm/wezterm.lua, loaded by
  `~/.wezterm.lua`, which `HAL1 init` writes). It opens Git Bash in U; `Alt+Space` lists the USC starts (`HAL usc`,
  `issues`, `chat`), `Ctrl+Shift+U` opens usc-vim in a new tab; it shows images inside Neovim. Neovide stays a
  possible later window for the same Neovim.
