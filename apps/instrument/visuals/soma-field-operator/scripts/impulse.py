"""impulse.py (ISS-142, the philosophy ideas, (9) "the book as an impulse: the text a source J(t), scrolling is
time"): the book's chapters for the Soma Machine's BOOK setting, paragraph by paragraph. Each paragraph keeps its
evidence labels (the backticked labels, as chips) and becomes an impulse whose strength is its labels' mean
(a kernel-verified paragraph pushes hardest, an open hypothesis least: what a paragraph can bear), and the levels
it names (a level's label or id said in it), so the scene can open the paragraph that claims where it is.

    python scripts/impulse.py            writes public/model/impulse.json (run by `npm run generate`)
"""
from __future__ import annotations

import json
import re
from pathlib import Path

import yaml

APP = Path(__file__).resolve().parents[1]
U = APP.parents[3]
BOOK = U / "books" / "T-Theory" / "philosophy" / "book-philosophy.md"
# Chapter 4 reads a philosopher as an impulse J(t) into society; chapter 19 reads the book itself so.
CHAPTERS = ["4", "19"]
OUT = APP / "public" / "model" / "impulse.json"

STRENGTH = {"kernel-verified": 1.0, "derived-under-assumptions": 0.8, "empirical-result": 0.7, "sourced": 0.7,
            "simulated": 0.6, "interpretive": 0.45, "open-hypothesis": 0.35}
LABEL = re.compile(r"\s*`(" + "|".join(map(re.escape, STRENGTH)) + r")`")
TEX = [(r"\phi", "φ"), (r"\int", "∫"), (r"\,", " "), (r"\to", "→"), (r"\infty", "∞"), (r"\ast", "*"), (r"\cdot", "·"),
       (r"\sum", "Σ"), (r"\kappa", "κ"), (r"\tau", "τ"), (r"\omega", "ω"), (r"\lambda", "λ"), (r"\Phi", "Φ")]


def plain(text: str) -> str:
    text = re.sub(r"\s*\[@[^\]]+\]", "", text)                    # citations
    text = re.sub(r"\$([^$]+)\$", lambda m: tex(m[1]), text)       # inline maths, readable
    text = re.sub(r"\*\*([^*]+)\*\*|\*([^*]+)\*", lambda m: m[1] or m[2], text)
    text = re.sub(r"`([^`]+)`", r"\1", text)
    return re.sub(r"\s+", " ", text).strip()


def tex(s: str) -> str:
    for a, b in TEX:
        s = s.replace(a, b)
    return re.sub(r"[{}\\]", "", s)


def levels() -> list[tuple[str, re.Pattern]]:
    out = []
    for p in sorted((U / "registry" / "levels").glob("*.yaml")):
        y = yaml.safe_load(p.read_text(encoding="utf-8")) or {}
        lid, label = y.get("id", p.stem), str(y.get("label", "")).strip()
        # a compound label ("Society / City") names the level by each of its parts, singular or plural
        names = {part.strip().lower() for part in label.split("/")} | {lid.replace("-", " ").lower()}
        names = {n for n in names if len(n) > 3}
        out.append((lid, re.compile(r"\b(" + "|".join(re.escape(n) for n in sorted(names, key=len, reverse=True)) + r")s?\b", re.I)))
    return out


def chapters() -> list[dict]:
    lines = BOOK.read_text(encoding="utf-8").splitlines()
    found, lvls = [], levels()
    for n in CHAPTERS:
        start = next(i for i, l in enumerate(lines) if re.match(rf"^# {n}\. ", l))
        end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith("# ")), len(lines))
        title = lines[start][2:].strip()
        heading, paras, block = title, [], []

        def flush():
            raw = " ".join(block).strip()
            block.clear()
            if not raw or raw.startswith(("|", "```", ":::", "<!--")):
                return
            labels = LABEL.findall(raw)
            strength = round(sum(STRENGTH[l] for l in labels) / len(labels), 2) if labels else 0.3
            text = plain(LABEL.sub("", raw))
            if len(text) < 30:
                return
            paras.append({"heading": heading, "text": text, "labels": sorted(set(labels)), "strength": strength,
                          "levels": [lid for lid, rx in lvls if rx.search(text)]})

        for line in lines[start + 1:end]:
            if line.startswith("## "):
                flush()
                heading = re.sub(r"\s*\{[^}]*\}\s*$", "", line[3:]).strip()
                if heading.lower() == "ledger":
                    break
                continue
            if not line.strip():
                flush()
            else:
                block.append(line.strip())
        flush()
        found.append({"chapter": n, "title": title, "paragraphs": paras})
    return found


def main() -> int:
    chs = chapters()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps({"generated": "by scripts/impulse.py from books/T-Theory/philosophy/book-philosophy.md; do not edit",
                               "source": "[T]-Theory: Philosophy", "chapters": chs}, ensure_ascii=False, indent=1) + "\n",
                   encoding="utf-8", newline="\n")
    n = sum(len(c["paragraphs"]) for c in chs)
    placed = sum(1 for c in chs for p in c["paragraphs"] if p["levels"])
    print(f"impulse: {len(chs)} chapters, {n} paragraphs, {placed} naming a level -> {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
