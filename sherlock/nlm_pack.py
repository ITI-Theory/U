#!/usr/bin/env python3
"""A NotebookLM pack: one Markdown source with a USC manifest and an open agenda.

NotebookLM reads Markdown best (not PDF, N3 or Lean), and a notebook holds at most 50 sources, so a pack is one
file: the manifest (each file at its commit and SHA-256, the claims the model places in it and their states), the
files themselves, and the agenda (what is still open: the claims, and the ISSUES boxes that name the files).
The packs are in registry/nlm-packs.yaml; the pack goes to bld/nlm/<pack>.md, loaded like any source by
Me/notebooklm/load.py (a sources.yaml entry with path U/bld/nlm/<pack>.md).

    python sherlock/nlm_pack.py [PACK ...]     (all packs when none is named)
"""
from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

import yaml

U = Path(__file__).resolve().parents[1]
SPEC = U / "registry/nlm-packs.yaml"
CLAIMS = U / "apps/instrument/visuals/soma-field-operator/public/model/claims.json"
OUT = U / "bld/nlm"
WORD_LIMIT = 500_000  # NotebookLM reads at most this many words of one source
FENCE = {".lean": "lean", ".py": "python", ".yaml": "yaml", ".json": "json"}


def git(*args: str) -> str:
    return subprocess.run(["git", "-C", str(U), *args], capture_output=True, text=True, encoding="utf-8").stdout.strip()


def commit_of(rel: str) -> str:
    """The last commit to touch the file, marked dirty when the working tree differs from it."""
    head = git("log", "-1", "--format=%h", "--", rel) or "untracked"
    return head + ("-dirty" if git("status", "--porcelain", "--", rel) else "")


def open_boxes(names: list[str]) -> list[tuple[str, int, str]]:
    """ISSUES.md's open boxes that name any of the files (by path or stem): (issue, line, text)."""
    lines = (U / "ISSUES.md").read_text(encoding="utf-8").splitlines()
    keys = [re.compile(r"\b" + re.escape(n) + r"\b") for n in names]
    found, issue, i = [], "", 0
    while i < len(lines):
        line = lines[i]
        if line.startswith("## ISS-"):
            issue = line[3:].split(":")[0]
        if line.startswith("- [ ]"):
            start, body = i + 1, [line[5:].strip()]
            while i + 1 < len(lines) and lines[i + 1].startswith("      "):
                i += 1
                body.append(lines[i].strip())
            text = " ".join(body)
            if any(k.search(text) for k in keys):
                found.append((issue, start, text))
        i += 1
    return found


def build(name: str, pack: dict, claims: list[dict]) -> Path:
    files = pack["files"]
    by_file: dict[str, list[dict]] = {}
    for c in claims:
        by_file.setdefault((c.get("at") or "").split(":")[0], []).append(c)
    rows, bodies, agenda_claims = [], [], []
    for rel in files:
        text = (U / rel).read_text(encoding="utf-8")
        here = by_file.get(rel, [])
        states: dict[str, int] = {}
        for c in here:
            state = c["state"].split(" ")[0] if c["state"].startswith("kernel-verified") else c["state"].split(":")[0]
            states[state] = states.get(state, 0) + 1
            if not c["state"].startswith(("kernel-verified", "refuted")):
                agenda_claims.append(c)
        summary = ", ".join(f"{n} {s}" for s, n in sorted(states.items())) or "no claims"
        sha = hashlib.sha256(text.encode("utf-8")).hexdigest()
        rows.append(f"| `{rel}` | {commit_of(rel)} | `{sha[:16]}` | {text.count(chr(10)) + 1} | {summary} |")
        fence = FENCE.get(Path(rel).suffix, "")
        body = text if not fence else f"```{fence}\n{text.rstrip()}\n```"
        bodies.append(f"\n## File: {rel}\n\n{body}\n")
    stems = sorted({Path(f).stem for f in files} | set(files))
    boxes = open_boxes(stems)
    out = [f"# {pack['title']}\n",
           f"\nA USC pack for NotebookLM ({name}; U {git('rev-parse', '--short', 'HEAD')}). {pack.get('about', '').strip()}\n",
           "\n## The manifest\n",
           "\nEach file at its last commit, its SHA-256 (first 16 hex digits) and the claims the Lean model places in it, "
           "with the states the kernel gives them (kernel-verified, derived under assumptions, open, refuted).\n",
           "\n| File | Commit | SHA-256 | Lines | Claims |\n|---|---|---|---|---|\n", "\n".join(rows) + "\n",
           "\n## The open agenda\n",
           "\nWhat these files leave open: their claims not yet verified or refuted, and the open boxes in ISSUES.md "
           "that name them. A reader's answer is most useful here.\n"]
    out.append("\n### Open claims\n\n")
    out += [f"- `{c['id']}` ({c['state']}; {c['at']}): {c['text']}\n" for c in agenda_claims] or ["- none\n"]
    out.append("\n### Open boxes in ISSUES.md\n\n")
    out += [f"- {issue}, ISSUES.md:{line}: {text}\n" for issue, line, text in boxes] or ["- none\n"]
    out.append("\n## The files\n")
    out += bodies
    OUT.mkdir(parents=True, exist_ok=True)
    path = OUT / f"{name}.md"
    path.write_text("".join(out), encoding="utf-8", newline="\n")
    words = len(path.read_text(encoding="utf-8").split())
    flag = "" if words <= WORD_LIMIT else f"  OVER NotebookLM's {WORD_LIMIT} words: split the pack"
    print(f"{name}: {len(files)} files, {len(agenda_claims)} open claims, {len(boxes)} open boxes, {words} words "
          f"-> {path.relative_to(U).as_posix()}{flag}")
    return path


def main(argv: list[str]) -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    packs = yaml.safe_load(SPEC.read_text(encoding="utf-8"))["packs"]
    claims = json.loads(CLAIMS.read_text(encoding="utf-8"))["claims"]
    names = argv or list(packs)
    unknown = [n for n in names if n not in packs]
    if unknown:
        print(f"no pack {unknown} in {SPEC.relative_to(U).as_posix()}; packs: {', '.join(packs)}")
        return 1
    missing = [f for n in names for f in packs[n]["files"] if not (U / f).is_file()]
    if missing:
        print(f"missing files: {missing}")
        return 1
    for n in names:
        build(n, packs[n], claims)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
