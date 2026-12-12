# [T]-Theory Fractal Thesis build

This book set follows the repository build standard: Make orchestrates, pandoc converts from Markdown, defaults files hold pandoc options, and Lua filters perform document assembly/layout.

## Build targets

Run from the repository root (`make -C books/T-Theory help` lists them all):

```sh
make -C books/T-Theory all              # every book and booklet
make -C books/T-Theory book-geophysics  # one book: book-<folder>
make -C books/T-Theory booklets         # the four-page cheat sheets
make -C books/T-Theory vol1             # vol2, vol3: the volumes; fractal-thesis, omnibus: all three
make -C books/T-Theory evolution        # Book 0; background: the course's companion
make -C books/T-Theory html             # html-all: every book's HTML edition
make -C books/T-Theory check
```

Outputs are written to `bld/books/` at the repository root.

## Which books

The series is TTLib's, not this README's: Book 0 to Book 15, their folders, PDF names, volumes and cheat sheets are
`TTLib/Books/Series.lean` (exported to `TTLib/data/books.json`); the other books (the Atlas, the course, Background,
the Gallery) are `TTLib/Books/Works.lean`. A book's PDF is `book-<pdf>.pdf`, its cheat sheet `booklet-<folder>.pdf`;
the volumes are `ttheory-vol1.pdf` to `ttheory-vol3.pdf` and `ttheory-omnibus.pdf`. Counts in prose cite TTLib
(`{{Val thesis-books}}`, `{{Val domain-books}}`), never a typed number.

## Papers in the books and the volumes

The author, 12 Dec 2026: on a bookshelf a reader has one book, so each book stands on its own; the volumes collect the
books; the papers' omnibus collects the papers. So:

- **A book** prints in full the papers it rests on, each pulled in from the paper's own source at build time by
  `{{AddPaper path}}` (`lib/format/include.lua`); never a copy. Geophysics gathers them at its end as an appendix, in a
  `::: {.book-papers}` division; the other books print each after the chapter that introduces it.
- **A volume** (`vol1`-`vol3`, `fractal-thesis`, `omnibus`) prints the books without their papers: each
  `{{AddPaper}}` and each `book-papers` division becomes a one-line pointer to the book's edition and the papers'
  omnibus (`filters/ttheory-assemble.lua`).
- **The papers' omnibus** (`paper/omnibus.md`, built by `paper/Makefile`) prints every paper once.

`defaults/fractal-manifest.yaml` lists each book's papers (`c:` canonical, under `paper/soma/`; `f:` a book's own, in
this folder, such as `soma-geophysics/`).

## Before a book is built

A book's affidavit (`<folder>/book-<folder>.aff`) is re-frozen after every edit (docs/agent/HOWTO.md `book-changed`);
`hud-fresh` stops a cheat-sheet build while an affidavit is newer than `bld/sherlock/hud.json` (run
`make -C sherlock aff`). The Gateway's doors (`{{Doors}}`) and every `{{Eq}}`, `{{Val}}` and `{{Book}}` come from
`TTLib/data/` (`make ttlib`).

## Build files

- `defaults/*.yaml` contains pandoc defaults and the `fractal-manifest.yaml` assembly metadata.
- `filters/ttheory-direct.lua` rewrites legacy booklet insert paths to root `bld/books/` outputs.
- `filters/ttheory-assemble.lua` assembles Vol I, Vol II, Vol III, and the omnibus directly inside pandoc, including local book TOCs, print inserts, the gateway noir page, and per-volume paper de-duplication.

No Python script is used to generate Markdown, LaTeX, or HTML for these books.

## Book architecture

- Reader-facing book content is source-owned Markdown under
  `books/T-Theory/<domain>/`.
- Makefiles own the build graph; `lib/format/include.lua` (first: what a document pulls in) and
  `lib/format/macros.lua` own reusable Pandoc directives. Lua transforms source into presentation and is not a content
  store.
- A booklet is front matter plus the `{{Booklet...}}` macros. Its text comes
  from its book's cheat sheet in TTLib (`TTLib/Books/Series.lean`, exported to
  `TTLib/data/books.json`; the booklet's folder names the book), its HUD from
  the book's affidavit, and the shared `books/T-Theory/booklet/booklet_body.md`.
- The Gateway is exceptional: its noir page precedes the local TOC
  (`books/T-Theory/format/gateway-template.tex`).
- PDF-only inserts use `{{AddPDF ...}}` or `{{AddBooklet ...}}`.
