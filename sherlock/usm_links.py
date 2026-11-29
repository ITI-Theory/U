#!/usr/bin/env python3
"""usm_links.py (ISS-127): every figure that points to the Soma Machine (`usm=<view>` in a {{Visualize}} macro) points
to a view the machine has, checked by the tour language's own rules (generate.py tour_view_errors: known keys, known
registry ids, fixed vocabularies), so a book's link never opens on nothing.

    python sherlock/usm_links.py      findings in compiler style (bld/sherlock/usm-links.txt); make -C sherlock usm-links
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

U = Path(__file__).resolve().parents[1]
APP = U / "apps" / "instrument" / "visuals" / "soma-field-operator"
OUT = U / "bld" / "sherlock" / "usm-links.txt"
MACRO = re.compile(r"\{\{\s*Visualize\b[^}]*?\busm\s*=\s*([^;}\s]+)", re.S)


def sources() -> list[Path]:
    fs = list((U / "paper" / "soma").glob("*/*.md")) + list((U / "books" / "T-Theory").glob("**/*.md")) + list((U / "Part2" / "book").glob("**/*.md"))
    return sorted(f for f in fs if "OBSOLETE" not in str(f))


def view_ids():
    sys.path.insert(0, str(APP / "scripts"))
    import generate as g  # the app's own loaders: the same ids a tour is checked against
    registry = g.load_registry()
    questions = g.load_questions(g.load_examples())
    root = g.REGISTRY_ROOT
    return {
        "level": {g.load_yaml(p).get("id") for p in (root / "levels").glob("*.yaml")},
        "path": {p.parent.name for p in (root / "paths").glob("*/path.yaml")},
        "model": {m.get("id") for m in registry[2]},
        "era": {e.get("id") for e in registry[3]},
        "q": {q.get("id") for q in questions},
        "kf": {g.load_yaml(p).get("id") for p in (root / "scores").glob("*.yaml")},
        "pv": {g.load_yaml(p).get("id") for p in (root / "viewers").glob("*.yaml")},
    }, g.tour_view_errors


def main() -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    ids, check = view_ids()
    found, n = [], 0
    for f in sources():
        text = f.read_text(encoding="utf-8", errors="replace")
        for m in MACRO.finditer(text):
            n += 1
            line = text[: m.start()].count("\n") + 1
            for problem in check(m.group(1).strip("\"'"), ids):
                found.append(f"{f.relative_to(U).as_posix()}:{line}: error: usm={m.group(1)}: {problem}")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(found) + ("\n" if found else ""), encoding="utf-8", newline="\n")
    for x in found:
        print(x)
    print(f"usm links: {n} figures point to the Soma Machine, {len(found)} errors -> {OUT.relative_to(U).as_posix()}")
    return 1 if found else 0


if __name__ == "__main__":
    raise SystemExit(main())
