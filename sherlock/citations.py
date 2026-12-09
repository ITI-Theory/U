"""citations.py: every paper's reference list and its citations, as Lean data (ISS-130: references listed, never cited).

    python sherlock/citations.py      # -> bld/sherlock/lean/CitationsData.lean; decided by sherlock/Citations.lean

A translator only. For each paper (paper/**/*.md with a References or Bibliography section) it copies:
  * the entries: the first author's surname, the year (with its letter, 2026a), the pandoc key it would have
    (johnson2026a), the entry's opening words;
  * the citations in the body, in the three forms the papers use: author and year (each year in the text with the
    words just before it, back to the sentence or bracket it sits in), pandoc keys ([@ho1998]), and the capitalised
    words of the text (a name alone: "Popp argues").
Lean decides which entry is cited, named only, or never cited.
"""
from __future__ import annotations

import re
import unicodedata
from pathlib import Path

U = Path(__file__).resolve().parents[1]
OUT = U / "bld" / "sherlock" / "lean" / "CitationsData.lean"

HEAD = re.compile(r"(?m)^#{1,3}\s*(References|Bibliography|Literatur|Bibliographie|Bibliografia|Riferimenti)\b.*$")
YEAR = re.compile(r"(?<![\d.])(1[5-9]\d\d|20\d\d)([a-z])?(?![\d])")
KEY = re.compile(r"@([A-Za-z][\w:-]*\d{4}[a-z]?)")
CAP = re.compile(r"\b([A-ZÀ-Ý][\w'’\-]+)")


def fold(s: str) -> str:
    return "".join(c for c in unicodedata.normalize("NFKD", s) if not unicodedata.combining(c)).lower()


def lstr(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ") + '"'


def llist(xs) -> str:
    return "[" + ", ".join(lstr(x) for x in xs) + "]"


def entries(refs: str) -> list[str]:
    lines = refs.split("\n")
    if sum(1 for l in lines if re.match(r"^\s*(?:[-*]|\d+\.|\[\d+\])\s+\S", l)) >= 3:
        out, cur = [], []
        for l in lines:
            if re.match(r"^\s*(?:[-*]|\d+\.|\[\d+\])\s+\S", l):
                if cur:
                    out.append(" ".join(cur))
                cur = [re.sub(r"^\s*(?:[-*]|\d+\.|\[\d+\])\s+", "", l)]
            elif l.strip() and cur:
                cur.append(l.strip())
            elif not l.strip() and cur:
                out.append(" ".join(cur))
                cur = []
        if cur:
            out.append(" ".join(cur))
        return out
    return [re.sub(r"\s+", " ", e).strip() for e in re.split(r"\n\s*\n", refs) if e.strip()]


def parse_entry(e: str):
    e = re.sub(r"^\*+|\*+$", "", e).strip()
    m = re.match(r"^((?:(?:van|von|der|den|de|da|di|du|le|la|del)\s+)*[A-ZÀ-Ý][\w'’\-]*(?:\s+[A-ZÀ-Ý][\w'’\-]*)?)\s*,", e)
    if not m:
        return None
    surname = m.group(1)
    y = YEAR.search(e[m.end():])
    if not y:
        return None
    year = y.group(1) + (y.group(2) or "")
    key = re.sub(r"[^a-z]", "", fold(surname.split()[-1] if surname.split()[0][0].isupper() else surname)) + year
    return surname, year, key, e[:110]


NOCITE = re.compile(r"(?ms)^nocite:\s*\|?\s*\n(.*?)(?=^\S|^---|\Z)|^nocite:\s*(\[[^\]]*\]|\S.*)$")


def paper(f: Path):
    t = f.read_text(encoding="utf-8", errors="replace")
    heads = list(HEAD.finditer(t))
    nocite = set()
    for m in NOCITE.finditer(t):
        nocite |= {k.lower() for k in re.findall(r"@([\w:-]+)", m.group(1) or m.group(2) or "")}
    if not heads and not nocite:
        return None
    body = t[: heads[0].start()] if heads else t
    body = NOCITE.sub("", body)    # a nocite list is not a citation; the rest of the front matter (the abstract) is text
    es = []
    for i, m in enumerate(heads):
        refs = t[m.end(): heads[i + 1].start() if i + 1 < len(heads) else len(t)]
        nxt = re.search(r"(?m)^#{1,3}\s+\S", refs)
        if nxt:
            refs = refs[: nxt.start()]
        es += [p for p in (parse_entry(e) for e in entries(refs)) if p]
    es += [("", re.search(r"\d{4}[a-z]?", k).group(0) if re.search(r"\d{4}", k) else "", k, "nocite") for k in sorted(nocite)]
    if not es:
        return None
    windows = []
    for y in YEAR.finditer(body):
        w = body[max(0, y.start() - 140): y.start()].replace("et al.", "et al")
        cut = max(w.rfind(". "), w.rfind("\n\n"), w.rfind(")"), w.rfind("]"))
        w = w[cut + 1:] if cut >= 0 else w
        windows.append((y.group(1) + (y.group(2) or ""), " ".join(fold(w).split())))
        rng = re.match(r"[–-]([a-z])\b", body[y.end(): y.end() + 3]) if y.group(2) else None
        for c in range(ord(y.group(2) or "a") + 1, ord(rng.group(1)) + 1 if rng else 0):
            windows.append((y.group(1) + chr(c), " ".join(fold(w).split())))   # a range, 2026a–k: each letter
    keys = sorted({k.lower() for k in KEY.findall(body)} | {k.lower() for k in re.findall(r"@([A-Za-z][\w:-]*)", body)})
    caps = sorted({fold(c) for c in CAP.findall(body)})
    return es, windows, keys, caps


def main() -> None:
    rows, papers = [], 0
    for f in sorted((U / "paper").rglob("*.md")):
        rel = f.relative_to(U).as_posix()
        if "OBSOLETE" in rel or "/drafts/" in rel:
            continue
        p = paper(f)
        if not p:
            continue
        papers += 1
        es, windows, keys, caps = p
        ents = ", ".join(f"({lstr(fold(s))}, {lstr(y)}, {lstr(k)}, {lstr(x)})" for s, y, k, x in es)
        wins = ", ".join(f"({lstr(y)}, {lstr(w)})" for y, w in windows)
        rows.append(f"def p{papers} : Paper :=\n  {{ file := {lstr(rel)},\n    entries := [{ents}],\n    windows := [{wins}],\n"
                    f"    keys := {llist(keys)},\n    names := {llist(caps)} }}\n")
    out = [
        "/-",
        "This file is generated by sherlock/citations.py from the papers. Do not edit: run `make -C sherlock citations`.",
        "-/",
        "",
        "namespace CitationsData",
        "",
        "/-- A paper: its file; its reference entries (the first author's surname, the year, the pandoc key it would have,",
        "    the entry's opening words); each year in its text with the words before it; its pandoc keys; its capitalised",
        "    words (all lower case, accents folded). -/",
        "structure Paper where",
        "  file : String",
        "  entries : List (String × String × String × String)",
        "  windows : List (String × String)",
        "  keys : List String",
        "  names : List String",
        "",
        "set_option maxRecDepth 100000",
        "",
        "\n".join(rows),
        "def papers : List Paper := [" + ", ".join(f"p{i + 1}" for i in range(len(rows))) + "]",
        "",
        "end CitationsData",
        "",
    ]
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_bytes("\n".join(out).encode("utf-8"))
    print(f"citations.py: {papers} papers -> {OUT}")


if __name__ == "__main__":
    main()
