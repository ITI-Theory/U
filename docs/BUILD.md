# Build Standard

Every document in this repository (papers, books, the Field Atlas, the
textbook edition) is built the same way:

**Make orchestrates. Pandoc converts. Lua filters lay out.**

## Rules

1. **Make is the only entry point.** Each project has a `Makefile` with the
   standard targets below; the root `Makefile` delegates to them. A build is
   reproducible from a clean clone with `make <target>`. This is one case of
   the general rule that the Makefile is the command handler for every
   repeatable action, not only builds (T.Ops `docs/standards/naming.md`,
   "Working rules"); `.OBSOLETE` files and directories are never build inputs.
2. **Pandoc options live in defaults files**, not on the command line:
   `<project>/defaults/<output>.yaml` (for example `a3.yaml`, `html.yaml`).
   Shared settings live in `lib/defaults/` and are pulled in with
   `defaults:` inheritance. Values that contain non-ASCII text (titles,
   dashes) go in defaults or metadata files, never in Make variables passed
   as arguments (Windows `make` mangles UTF-8 arguments).
3. **Layout is done by Lua filters**, working on pandoc's document tree:
   columns, full-page plates, callout keys, boxes (learning objectives,
   examples), figure placement, cross-references, registry includes. A
   filter emits format-specific markup only behind a format check
   (`FORMAT:match 'latex'`, `FORMAT:match 'html'`), so every source builds
   to PDF **and** HTML. Shared filters live in `lib/format/`; project-only
   filters live in `<project>/filters/`. A filter never flattens document
   text into a raw string (`pandoc.utils.stringify` + hand escaping): text
   such as captions stays pandoc inlines between raw opening and closing
   markup, so pandoc's writers do the escaping, sub/superscripts and maths.
4. **Sources are plain Pandoc Markdown.** Structure is expressed with fenced
   divs and attributes (`::: {.example}`, `![...](...){.plate}`), never with
   raw LaTeX or HTML in the source. Raw LaTeX belongs in templates and in
   format-guarded filter output only.
4a. **Programme papers are cited, never named by bare id.** Write `[@P21]`
   (or `[@P10; @P11]`), not "P21": a reader of any single document must be
   able to find the paper. `lib/format/programme-refs.lua` turns every
   record of `registry/papers.yaml` (a mirror of `Dist/PAPERS.yaml`,
   refreshed by `make generate`) into a reference-list entry and converts
   legacy bare ids; citeproc runs after it (`- type: citeproc` at the end of
   the filters list, with `citeproc: false`; the shared `lib/defaults/` files
   must not set `citeproc`, or the reference list is printed twice).
   `bin/release-check` fails on bare ids in built
   documents, on a stale mirror, and on project instructions that disagree
   with the registry.
4b. **Numbers are generated, never typed.** Chapters, sections, figures,
   tables, equations, examples and problems carry labels (`{#ch:atoms}`,
   `{#sec:atoms-hydrogen-spectrum}`, `::: {.example #ex:...}`); the text
   refers to them as `@ch:atoms`, `@sec:...`, `@ex:...`, `@pr:...`
   (`[-@ch:atoms]` for the bare number). In the course book,
   `filters/course-numbering.lua` numbers chapters (1, 2, ... or M1, M2, ...
   in the toolkit part), examples, problems and solutions, then
   **pandoc-crossref** numbers sections, figures, tables and equations
   (`- type: json` / `path: pandoc-crossref` in the filter list). An unknown
   label fails the build; `make check` fails on undefined LaTeX references.
   pandoc-crossref must be on `PATH` and built for the same pandoc minor
   version (`pandoc-crossref --version`); currently pandoc 3.10.2 with
   pandoc-crossref 0.3.25 (built on 3.10.1).
4c. **Figures are drawn from equations.** A course-book figure that
   illustrates maths is a `{{Visualize | context | primitive:concept |
   params}}` macro (docs/VISUALIZE.md): the context must label something
   earlier, the drawing is computed from the expression in the text, and
   `expect_*` parameters check quoted numbers. No hand-drawn or
   AI-generated physics figures.
4d. **Every book and paper states its licence, from the registry.**
   `lib/format/licence.lua`, the last filter of every book, paper, course
   and Atlas defaults file (after citeproc), writes the copyright and
   licence line from `registry/licences.yaml` (`documents.line`): into a
   `::: licence` placeholder where the document has one (the Atlas
   colophon), else at the end. Never type it per document; `licence: none`
   in the metadata opts out (cheat sheets, single art pages).
   Under it goes the release, `registry/release.yaml`'s `name`, and the
   commit the document was built from; the release `id` goes into the
   PDF's subject (ISS-140). `check_licences.py --pdfs` (release check 14c)
   fails on a built PDF without either line. `make dist` ends by writing
   Dist/MANIFEST.yaml (`paper/scripts/dist_manifest.py`: every released
   file, its sha256, the release and commit its own line states;
   `--check` compares Dist with it).
   A paper's declaration of AI use is its front matter's `ai-use:` (ISS-137),
   printed by `lib/format/ai-use.lua` as Elsevier's section just before the
   references; one still marked `ai-use-status: draft` (Copilot's draft) is
   not printed. `make -C sherlock ai-use` checks each against the commits it
   is written from.
5. **No build scripts that write markup.** Python (or any other language)
   must not generate Markdown, LaTeX or HTML for a document build. Allowed
   uses of Python: validators (`check_*.py`), figure generation (matplotlib
   images), data preparation for the Soma Machine app, and release tooling
   that copies or hashes finished files. Registry data reaches documents
   through pandoc (`--metadata-file`, or a Lua filter reading YAML via
   `pandoc.read`).
6. **All output goes to `bld/` at the repository root**, mirroring the
   source layout (`bld/papers/`, `bld/books/`, `bld/atlas/`,
   `bld/textbook/`). `bld/` is ignored by git; nothing under it is ever
   committed. `make clean` removes a project's subtree.
7. **Line endings are LF** everywhere (`.gitattributes`: `* text=auto
   eol=lf`); pandoc is run with `--eol=lf`.
8. **No machine-specific paths or fonts** in tracked files: no user names,
   drive letters, personal tool locations or OS-only fonts (use fonts that
   ship with TeX Live/MiKTeX). Tools are found on `PATH`; overrides go in an
   ignored `local.mk` (`-include local.mk`).
9. **Recipes are POSIX sh.** `lib/mk/paths.mk` makes `make` use Git for
   Windows' `sh` on Windows, so a recipe behaves the same from PowerShell,
   cmd, Git Bash, Linux and macOS. No `cmd.exe` built-ins (`if exist`,
   `xcopy`, `findstr`). Checks that test for absence use
   `if grep ...; then exit 1; fi`, not `! grep`.
10. **Secrets never enter the repository** (ignored `*.local*` files and
   environment variables only).

**The field equation's reading is an edition setting** (ISS-142). The programme reads it by regime (decided 9 Dec:
one equation, both readings, `TTLib.Chapters.Reading.regime`); `lib/format/fieldreading.lua` (in every paper's, book's, the
course's and the Atlas's defaults) tags each sentence that uses one reading, from `bld/sherlock/field-readings.json`
(`make -C sherlock field-readings`). The default edition (`field-reading: by-regime`) names each sentence's reading and
its regime (ω > kv oscillating, ω < kv screened); `undecided` names the reading only; `make -C books/T-Theory html PANDOC="pandoc -M field-reading=screened"`
(or `oscillating`) builds an edition that reads it one way and marks the sentences in the other.

**A count in prose comes from the build that made it** (ISS-131). `lib/format/counts.lua` (in every paper's and
book's defaults): `[349]{.count of="bld/…/file.json" at="chats.#"}` keeps the prose's number when the build agrees,
sets the build's and says so when not (`-M counts-strict=true`: the build stops), and names the file when it is
not built yet; `#` is a length. Its check: `make -C sherlock counts-check`.

**An equation comes from TTLib** (ISS-141). `lib/format/ttlib.lua` (first in every defaults file's filters, the
macro protected by visualize-reader.lua): `{{Eq id}}` prints the equation and its default text from
`TTLib/data/equations.json`, the library's published data (`make ttlib`; `make ttlib-check`); an unknown id or a
missing file stops the build. The registry's YAML cites the same way, resolved by generate.py and registry.lua.
How to add one: docs/agent/HOWTO.md#ttlib.

## Standard targets (every project Makefile)

| Target | Builds |
|---|---|
| `all` | the project's default outputs |
| `pdf` / `a3` / `a4` | print editions the project supports |
| `html` | the HTML edition (required: proves the source is portable) |
| `check` | validators (prose checks, link checks, float loss = 0) |
| `clean` | removes the project's `bld/` subtree |
| `help` | lists targets |

## Layout

```
lib/defaults/      shared pandoc defaults (fonts, engine; no citeproc)
lib/format/        shared Lua filters and LaTeX/HTML templates
lib/mk/            shared Make fragments (paths, tools, registry rules)
<project>/defaults/  project defaults files per output
<project>/filters/   project-only Lua filters
bld/               all outputs (ignored)
```
