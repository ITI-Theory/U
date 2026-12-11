# [T]-Theory: the Universal Somatic Field (U)

A research programme that models how something felt here responds to something done there, from a guitar
string to a feeling, a group and the night sky, as one field: formal models type-checked in Lean 4, read
across many domains, with every claim labelled by its evidence (a proof checks a model, not nature;
[docs/agent/THEORY-STATUS.md](docs/agent/THEORY-STATUS.md)).

**Author**: Alistair Johnson · Independent Researcher · Zurich, Switzerland
**ORCID**: [0009-0007-2194-0850](https://orcid.org/0009-0007-2194-0850)
**Org**: [ITI-Theory](https://github.com/ITI-Theory) · **Distribution**: [ITI-Theory/Dist](https://github.com/ITI-Theory/Dist) · **Web**: [t-theory.org](https://www.t-theory.org) (the Soma Machine)

**Three products, one package** (the release is in preparation, ISS-132):

| | What it is | Where |
|:--|:--|:--|
| **USF**, the theory | the papers and books | `paper/`, `books/`, `Part2/`; DOIs in [`Dist/PAPERS.yaml`](https://github.com/ITI-Theory/Dist/blob/main/PAPERS.yaml); the guide: [docs/USF.md](docs/USF.md) |
| **USM**, the Soma Machine | the theory made visible, from the whole person to the cosmos | [t-theory.org](https://www.t-theory.org); `apps/`; the guide: [docs/USM.md](docs/USM.md) |
| **USC**, the Universal Semantic Compiler | Sherlock and its tools: what documents claim, checked in Lean | `sherlock/`, [docs/SHERLOCK.md](docs/SHERLOCK.md); `apps/vscode` ([T]-Theory Explorer), `apps/nvim` (usc.nvim) |

**Where to start reading:** *[T]-Theory: The Evolution* (Book 0 of the series: how it came about; draft),
*[T]-Theory: A Course* (`make textbook`) with its companion *[T]-Theory: Background* (what to know first; draft). **Where to start
checking:** `make help`, then `make -C sherlock help`.

## Using it

Everything runs from Git Bash (or any bash); nothing needs a login. `HAL` is the front door for the commands
(installed from U.Dot and T.Dot; `HAL help`); without it, each line's own command is given.

| To | Start | Guide |
|:--|:--|:--|
| read the theory (USF) | the papers and books in [Dist](https://github.com/ITI-Theory/Dist) or on Zenodo; build one: `make textbook` | [docs/USF.md](docs/USF.md) |
| see it (USM, the Soma Machine) | [t-theory.org](https://www.t-theory.org), or here `make app-start`, then <http://127.0.0.1:5173> | [docs/USM.md](docs/USM.md) |
| check it (USC) in Neovim | `HAL usc issues` (the issues), `HAL usc chat` (a chat), `HAL usc` (the editor); new to Neovim: the cheatsheet | [docs/NEOVIM.md](docs/NEOVIM.md) |
| check it (USC) in VS Code | the [T]-Theory Explorer extension (`apps/vscode`) | [docs/SHERLOCK.md](docs/SHERLOCK.md) |
| try things without fear | `HAL usc sandbox`: a throwaway copy of U (`reset`, `remove`) | [docs/NEOVIM.md](docs/NEOVIM.md) |
| bring in chats | Copilot: `HAL copilot save`; Gemini, AI Mode, NotebookLM: Google Takeout, `make -C ../../Me/chats takeout Z=...` | `make -C ../../Me/chats help` |

Papers, DOIs and their publication status are kept in one place only:
[`Dist/PAPERS.yaml`](https://github.com/ITI-Theory/Dist/blob/main/PAPERS.yaml).

---

## Working on this repo

This section is for everyone who works here, people and AI alike.

**Start here, in this order:**

1. this README;
2. `make help`: every command this repo has;
3. [`docs/agent/CURRENT.md`](docs/agent/CURRENT.md): where the work is now and what comes next;
4. [`ISSUES.md`](ISSUES.md): everything open, decided or parked;
5. [`docs/agent/HOWTO.md`](docs/agent/HOWTO.md): how to do what a session does more than once (ask H-AL, use
   Sherlock, run the checks), each worked out once and written there.

**Commands.** The Makefile is the command handler: every repeatable action is a
Make target, and `make help` lists them. Across repos and devices, `HAL` is the
single address (`HAL help`; design in `T.Dot/DESIGN.md`): commands are noun then
verb, for example `HAL copilot start`, `HAL copilot save`, `HAL chat new <name>`.
AI sessions use the full form of every command.

**Name.** The persona is **H-AL** (Hologram Alistair) in all prose, tours, papers
and the app; `HAL` (no hyphen) only in command, file and code names, and
"HAL 9000" only for the film's computer.

**AI sessions.** Begin with `HAL copilot start`, which reads this README,
CURRENT.md, the end of the active chat (the author's last prompts and the last
full answer), USC's state, the procedures (`registry/procedures.yaml`) and the
rule files changed since the session began (`python sherlock/usc.py start`).
How to do each procedure is in `docs/agent/HOWTO.md`: read its section before doing one, and write down there
anything worked out anew (the start reports a procedure with no written section).
If `HAL` is not found, the device is
not set up yet: see T's README, "Working in these repos". Save often
(`HAL copilot save`); end with `HAL copilot wrapup`, which exports the chat to
`Me/chats/Inbox/` and rewrites CURRENT.md. A chat VS Code can no longer reload
is still on disk, in its folder under `~/.copilot/session-state/` (the folder
name is the session id): `make -C ../../Me/chats copilot T="<name>" S=<session-id>`
exports it.

**Autopilot mode** (optional, default off). When switched on, every change is
proposed first as a numbered list and waits for an answer: `next` or `y` does
the next step, `go all` or `A` does the whole list, `stop` or `n` halts.
Details in `T/AGENTS.md`.

**Rules that apply here** (full text in `T.Ops/docs/standards/naming.md`,
"Working rules", and [`docs/BUILD.md`](docs/BUILD.md)):

- point to a fact, don't copy it (paper status lives in `Dist/PAPERS.yaml`);
- `*.OBSOLETE` files and directories are kept for history only: do not read,
  build, cite or link them (naming one as where the history went is fine);
  when renaming something to `.OBSOLETE`, fix what referred to it
  (`bin/release-check` section 15 checks);
- an idea from a discussion that is not done on the spot becomes an issue in
  `ISSUES.md`;
- documents are built by Make, pandoc and Lua filters, never by scripts that
  write markup (BUILD.md).
- never present an interpretation, simulation or planned experiment as a
  proved or empirical result; label every claim (`docs/agent/THEORY-STATUS.md`);
  the quarantined claims in ISS-046 are never presented as results;
- published papers change only through new Zenodo versions: flag problems,
  do not edit a published paper in place;
- run `git status -sb` before every commit; never commit generated PDFs from
  the ignored build directories.

---

## What is in this repo

| Path | Contents |
|---|---|
| `paper/soma/` | canonical papers, source `.md` |
| `paper/proofs/` | Lean 4 formal proofs (`make lean`) |
| `Part2/fractal-programme/` | domain books of the Fractal Thesis |
| `books/T-Theory/` | the [T]-Theory volumes |
| `Part2/book/field-atlas/` | the Field Atlas, A3 and HTML (`make atlas`) |
| `Part2/book/field-atlas-textbook/` | [T]-Theory: A Course, A4 course book (`make textbook`) |
| `apps/instrument/visuals/soma-field-operator/` | the Soma Machine app (`make app`) |
| `apps/instrument/mother/` | MOTHER: the bridge from the app to the NotebookLM notebooks |
| `registry/` | levels, paths, tours and questions shared by the app, the Atlas and the course book |
| `lib/` | shared build machinery: pandoc defaults, Lua filters, Make includes |
| `docs/` | standards (BUILD.md, VISUALIZE.md, TOUR-LANGUAGE.md) and `docs/agent/` |
| `uat/` | release candidates and acceptance evidence |
| `bin/` | repo tools: `release-check`, `issues-check`, `zenodo-audit`, `zenodo-publish` |
| `bld/` | all build output (ignored by git; accepted artifacts are promoted to Dist) |
| `apps/facilities/` | gym and studio floor plans and equipment data |

## The science in one line

The master equation is the Helmholtz Green's function of a tensor field whose eleven dimensions, built bottom up,
implement heterotic M-theory's bosonic structure (a Lean instance, `MTheoryWeb.implements`; not a physical identity):
$$(\nabla^2 + k^2)\,G(x,x') = -\delta^3(x-x')$$
Everything else (trauma topology, quantum tunnelling in the limbic gate, swarm coordination,
music entrainment, tectonic criticality) follows from this single propagator.

## Formal verification

**Sherlocked.** Every publication of the programme (the papers, the books, the course and the Field Atlas)
is modelled in Lean 4 (`TTLib.lean`): each claim's state is computed from a witness or a refutation, never
set by hand, and each evidence label in the books is checked against it. The model also refutes some of the
programme's own statements; they are listed in [docs/VERIFICATION.md](docs/VERIFICATION.md) (generated:
`make -C sherlock verification`), and each one's place and repair is an ISS-130 box.

The Osterwalder–Schrader axioms are proved in `paper/proofs/USF_OSAxioms.lean` via the
[OSforGFF](https://github.com/mrdouglasny/OSforGFF) library. `make lean` builds all proofs
(about ten minutes cold, cached thereafter).

## Building and releasing

`make help` lists the build targets; outputs go to `bld/`. Requirements: pandoc,
pandoc-crossref, xelatex, Python 3 (see [`docs/BUILD.md`](docs/BUILD.md)).

The release runbook is [`Dist/README.md`](https://github.com/ITI-Theory/Dist/blob/main/README.md);
`bin/release-check` is the automated gate. Repository process and Zenodo steps: `PROCESS.md`.

## Issue metadata

`ISSUES.md` is the canonical cross-session issue register. Its YAML front
matter is the controlled vocabulary enforced by `bin/issues-check`:

- `tags:` is the complete allowed tag list. Add a tag there before using it in
	an issue's `{{Tags ...}}` macro.
- `fields:` is the complete allowed field list for `{{Fields ...}}` macros.
- A non-empty `epic=` field requires a reciprocal detail file at
	`prj/.adm/issues/<epic>.md` with `fields.issue=ISS-NNN`.
- A CLOSED issue keeps no empty box: each is `[x]` done or `[-]` not done
	(superseded, moved or won't do, as the closing note says).
- Issue tasks are dev tasks. The author's steps go on the desk (ISS-081,
	`bin/remind`); walks, reads and tests go in `uat/checklist.yaml` (`HAL uat`).

Validate changes with:

```bash
bin/issues-check
```

## Licence

Copyright 2026 Alistair Johnson (ORCID 0009-0007-2194-0850).

- **Text, papers, books, figures and data:** [Creative Commons Attribution 4.0
  International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/), full text in
  [LICENSE-CC-BY](LICENSE-CC-BY). You may share and adapt them, also commercially, if you
  credit the author and say what you changed.
- **Code (apps, scripts, build files, Lean proofs, Sherlock):** [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0),
  full text in [LICENSE-APACHE](LICENSE-APACHE) (Mathlib's licence).
- **Third-party material** keeps its own licence and is listed in the CREDITS files next to it.
- **Credit:** please attribute "Alistair Johnson, [T]-Theory, t-theory.org".
