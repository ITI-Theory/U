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

A book PDF cites the papers it rests on; it does not reprint them. A volume prints each book followed by its papers,
as `defaults/fractal-manifest.yaml` lists them (`c:` a canonical paper under `paper/soma/`, `f:` a paper in this
folder, such as `soma-geophysics/`, a volume's anchor paper); a paper printed earlier in the same volume is not
repeated (`filters/ttheory-assemble.lua`).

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
