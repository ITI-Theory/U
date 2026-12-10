#!/usr/bin/env python3
"""Where each modelled row is in its document (ISS-136): the text spans for every viewer.

    python sherlock/spans.py     # bld/usc/model.json -> bld/usc/spans.json, and a summary

The Lean model (`make -C sherlock export`) knows each ledger row's claim, labels and verdict, not where
the row is written. This finds it, by the document's own structure, never by a guess that could pass
silently:

* a book's Evidence Ledger: the table under the first "Evidence Ledger" heading, row by row in the
  ledger's order (the rows a book checks in a module of its own are skipped by their numbers);
* Philosophy: Appendix A's numbered table;
* Background: the "method's verdict" paragraph of the entry the claim's id names;
* the course and the Atlas: the sentence or table row, found by its words (each row there is the
  document's own claim, with its words, even where it chains to a claim the books share).

A row that cannot be placed is reported, not dropped. Output: {"spans": [{"ledger", "row", "claim",
"id", "file", "line"}], "unplaced": [...]}, lines 1-based.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MODEL = ROOT / "bld" / "usc" / "model.json"
OUT = ROOT / "bld" / "usc" / "spans.json"

BOOKS = {"Gateway": "gateway", "Physics": "physics", "FormalMathematics": "formal-mathematics",
         "Neuroscience": "neuroscience", "ComputerScience": "computer-science",
         "Economics": "economics", "PPE": "ppe", "Geophysics": "geophysics", "Law": "law",
         "MusicArts": "music-arts", "ClinicalPsychology": "clinical-psychology",
         "ComplexSystems": "complex-systems", "PsychiatryASD": "psychiatry-asd",
         "SocialScience": "social-science", "Philosophy": "philosophy", "Background": "background"}
# Rows a book checks in a module of its own (Physlib, DyadicField): not in its ledger, still in its table.
APART = {"FormalMathematics": {1, 2, 3, 4, 5}, "SocialScience": {5}, "Philosophy": {36, 37}}
# Background: an id's first word -> the entry's section id.
BG = {"usf": "usf", "zoom": "zoom", "televator": "televator", "green": "green", "kg": "kg", "kk": "kk",
      "budget": "budget", "wkb": "wkb", "kramers": "kramers", "einstein": "einstein", "adler": "adler",
      "clinical": "dwell", "fiedler": "fiedler", "nash": "nash", "gutenberg": "gr",
      "abduction": "abduction", "falsification": "falsification", "structure": "structure",
      "brecvema": "brecvema", "proof": "proof", "cyc": "cyc", "qp": "qp"}
# Background's rows that are the books' shared claims: the entry each stands for.
BG_SHARED = {"Books.lean": "proof"}
COURSE = ROOT / "Part2" / "book" / "field-atlas-textbook"
ATLAS = ROOT / "Part2" / "book" / "field-atlas"


def rel(p):
    return p.relative_to(ROOT).as_posix()


def table_rows(lines, start):
    """The data rows (1-based line numbers) of the first table at or after `start`."""
    k = start
    while k < len(lines) and not lines[k].startswith("|"):
        k += 1
    rows = []
    while k < len(lines) and lines[k].startswith("|"):
        if not re.match(r"^\|\s*:?-", lines[k]):
            rows.append(k + 1)
        k += 1
    return rows[1:]  # the header row is not a claim


def book_spans(doc, ledger):
    path = ROOT / "books" / "T-Theory" / BOOKS[doc] / f"book-{BOOKS[doc]}.md"
    lines = path.read_text(encoding="utf-8").split("\n")
    out = []
    if doc == "Philosophy":
        numbered = {int(m.group(1)): i + 1 for i, l in enumerate(lines)
                    if (m := re.match(r"^\|\s*(\d+)\s*\|", l))}
        numbers = [n for n in sorted(numbered) if n not in APART["Philosophy"]]
        for i, r in enumerate(ledger["rows"]):
            m = re.search(r"ledger-(\d+)$", r["id"])
            n = int(m.group(1)) if m else (numbers[i] if i < len(numbers) else None)
            out.append((i, r, rel(path), numbered.get(n)))
        return out
    if doc == "Background":
        heads = {m.group(1): i for i, l in enumerate(lines) if (m := re.search(r"\{#sec:bg-([\w-]+)\}", l))}
        for i, r in enumerate(ledger["rows"]):
            sec = BG_SHARED.get(r["id"]) or BG.get(r["id"].split(".", 1)[1].split("-")[0])
            line = None
            if sec in heads:
                for k in range(heads[sec] + 1, len(lines)):
                    if lines[k].startswith("#"):
                        break
                    if lines[k].startswith("**The method's verdict.**"):
                        line = k + 1
                        break
            out.append((i, r, rel(path), line))
        return out
    h = next(i for i, l in enumerate(lines) if re.match(r"^#+ .*Evidence Ledger", l))
    rows = table_rows(lines, h + 1)
    apart = APART.get(doc, set())
    numbers = [n for n in range(1, len(rows) + 1) if n not in apart]
    for i, r in enumerate(ledger["rows"]):
        m = re.search(r"ledger-(\d+)$", r["id"])
        n = int(m.group(1)) if m else (numbers[i] if i < len(numbers) else None)
        out.append((i, r, rel(path), rows[n - 1] if n and n <= len(rows) else None))
    return out


def plain(s):
    s = re.sub(r"`[^`]*`", " ", s)
    s = re.sub(r"\[@[^\]]*\]|\{[^}]*\}|[*_|:]", " ", s)
    return re.sub(r"\s+", " ", s).strip().lower()


def text_spans(ledger, root, subs):
    # The files in the order the rows were taken from them; each row is looked for from the last
    # placed row onwards (a title in the credits must not catch a sentence of a chapter), then anywhere.
    files = [p for sub in subs for p in sorted((root / sub).glob("*.md"))]
    corpus = [(p, i + 1, plain(l)) for p in files
              for i, l in enumerate(p.read_text(encoding="utf-8").split("\n"))]
    out, cursor = [], 0
    for i, r in enumerate(ledger["rows"]):
        words = plain(r.get("text") or "").split()
        hit = None
        for n in (8, 5, 3, 2):
            probe = " ".join(words[:n])
            if not probe:
                break
            at = next((k for k in range(cursor, len(corpus)) if probe in corpus[k][2]), None)
            if at is None:
                at = next((k for k in range(len(corpus)) if probe in corpus[k][2]), None)
            if at is not None:
                hit = corpus[at][:2]
                cursor = at
                break
        out.append([i, r, hit[0] if hit else None, hit[1] if hit else None])
    return [(i, r, rel(p) if p else None, ln) for i, r, p, ln in out]


def main():
    model = json.loads(MODEL.read_text(encoding="utf-8"))
    text = {c["name"]: c["text"] for c in model["claims"]}
    spans, unplaced = [], []
    for l in model["ledgers"]:
        for r in l["rows"]:
            r["text"] = text.get(r["claim"], "")
        name = l["name"]
        if name.startswith("TTLib.Books."):
            got = book_spans(name.split(".")[2], l)
        elif name == "TTLib.Course.ledger":
            got = text_spans(l, COURSE, ["chapters", "parts", "appendices", "."])
        elif name == "TTLib.Machine.Atlas.ledger":
            got = text_spans(l, ATLAS, ["front", "theory", "voyage", "sectors", "back", "figures", "."])
        else:
            continue
        for i, r, f, line in got:
            item = {"ledger": name, "row": i + 1, "claim": r["claim"], "id": r["id"], "file": f, "line": line}
            (spans if f and line else unplaced).append(item)
    OUT.write_text(json.dumps({"spans": spans, "unplaced": unplaced}, indent=1, ensure_ascii=False) + "\n",
                   encoding="utf-8", newline="\n")
    print(f"{rel(OUT)}: {len(spans)} rows placed, {len(unplaced)} not")
    for u in unplaced:
        print(f"  not placed: {u['ledger']} row {u['row']} ({u['id']})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
