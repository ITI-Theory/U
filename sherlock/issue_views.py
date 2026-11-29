"""Views of the issues: the same boxes, sliced, grouped and ordered for a task, without touching ISSUES.md.

A view is a small Markdown file in docs/agent/views/NAME.md. Like a GitHub Projects view it is a filter, a grouping
and a sort over the same items; and it can keep a hand order of its own, for a process (UAT, a wrap-up, what needs
the author). Its front matter:

    title: What needs the author
    filter:                 # alternatives, any may match; each a space-separated AND of tokens
      - open author
      - open issue:ISS-081
    group: manual           # manual (the body's ## headings) | product | status | tag | issue
    sort: manual            # manual (the body's order) | issue | created | open (most open boxes first)

The body is read when the group or the sort is `manual`. `## Heading` starts a group; `- ISS-NNN` places that issue
(its boxes that pass the filter, else its open boxes); `- ISS-NNN: words` places the issue's box whose text holds the
words. Boxes the filter finds but the body does not place are listed last, under "Not yet placed".

Tokens: open, done, author (a box that starts with AUTHOR or Author, or whose note does), status:OPEN (or live: OPEN
and IN-PROGRESS), issue:ISS-NNN, tag:area.app, product:USF|USM|USC|Release, text:"a phrase" (anywhere in the
box), word:uat (a whole word: not inside "equation"); a `-`
before a token negates it. With no filter: `open status:live`.

    python sherlock/usc.py view [NAME] [--group G] [--sort S] [--filter "TOKENS"]   # JSON for usc.nvim's :UscIssues
    python sherlock/usc.py view --list                                             # the views
"""
from __future__ import annotations

import json
import re
import shlex
from pathlib import Path

import yaml

import chats

U = Path(__file__).resolve().parents[1]
VIEWS = U / "docs" / "agent" / "views"
GROUPS = ["manual", "product", "status", "tag", "issue"]
SORTS = ["manual", "issue", "created", "open"]
PRODUCT_OF_AREA = {"area.app": "USM", "area.instrument": "USM", "area.art": "USM", "area.visualize": "USM",
                   "area.sherlock": "USC", "area.ops": "USC", "area.hal": "USC", "area.papers": "USF",
                   "area.theory": "USF", "area.proofs": "USF", "area.books": "USF", "area.physics": "USF",
                   "area.clinical": "USF", "area.release": "Release", "area.uat": "Release", "area.build": "Release"}
LIVE = ("OPEN", "IN-PROGRESS")


def read_view(name: str) -> tuple[dict, str]:
    path = VIEWS / f"{name}.md"
    if not path.exists():
        return {"title": name}, ""
    text = path.read_text(encoding="utf-8")
    m = re.match(r"^---\n(.*?)\n---\n?(.*)$", text, re.S)
    return ((yaml.safe_load(m[1]) or {}), m[2]) if m else ({}, text)


def products(issue: dict) -> list[str]:
    out = []
    for t in issue["tags"]:
        p = PRODUCT_OF_AREA.get(t)
        if p and p not in out:
            out.append(p)
    return out or ["Other"]


def is_author(box: dict) -> bool:
    return bool(re.match(r"(AUTHOR\b|Author\b)", box["text"].lstrip()) or re.search(r"\bAUTHOR\b", box["note"]))


def token_holds(tok: str, issue: dict, box: dict) -> bool:
    if tok.startswith("-"):
        return not token_holds(tok[1:], issue, box)
    key, _, val = tok.partition(":")
    if tok == "open":
        return box["box"] == ".empty"
    if tok == "done":
        return box["box"] == ".done"
    if tok == "author":
        return is_author(box)
    if key == "status":
        return issue["status"] in LIVE if val.lower() == "live" else issue["status"].upper() == val.upper()
    if key == "issue":
        return f"ISS-{issue['id']:03d}" == val.upper()
    if key == "tag":
        return val in issue["tags"]
    if key == "product":
        return val.upper() in (p.upper() for p in products(issue))
    if key == "text":
        return val.lower() in f"{box['note']} {box['text']}".lower()
    if key == "word":
        return re.search(rf"\b{re.escape(val)}\b", f"{box['note']} {box['text']}", re.I) is not None
    raise ValueError(f"unknown token {tok!r}")


def passes(alternatives: list[list[str]], issue: dict, box: dict) -> bool:
    return any(all(token_holds(t, issue, box) for t in alt) for alt in alternatives)


def entries(body: str) -> list[tuple[str, str, str]]:
    """The body's placements, in order: (group heading, ISS-NNN, words or '')."""
    out, group = [], "Placed"
    for line in body.splitlines():
        if (h := re.match(r"^##\s+(.*?)\s*$", line)):
            group = h[1]
        elif (e := re.match(r"^\s*-\s+(ISS-\d+)\s*(?::\s*(.*?))?\s*(?://.*)?$", line)):
            out.append((group, f"ISS-{int(e[1][4:]):03d}", (e[2] or "").strip()))
    return out


def view(name: str = "author", group: str = "", sort: str = "", filt: str = "") -> dict:
    meta, body = read_view(name)
    group = group or meta.get("group", "product")
    sort = sort or meta.get("sort", "issue")
    raw = [filt] if filt else (meta.get("filter") or ["open status:live"])
    if isinstance(raw, str):
        raw = [raw]
    alternatives = [shlex.split(a) for a in raw]
    _, issues = chats.parse_issues()
    by_id = {f"ISS-{i['id']:03d}": i for i in issues}
    warnings = []
    found = {iid: [b for b in i["items"] if passes(alternatives, i, b)] for iid, i in by_id.items()}
    found = {k: v for k, v in found.items() if v}

    def row(iid: str, boxes: list[dict]) -> dict:
        i = by_id[iid]
        return {"iid": iid, "title": i["title"], "status": i["status"], "line": i["line"], "products": products(i),
                "created": i["fields"].get("date.created", ""),
                "boxes": [{"line": b["line"], "done": b["box"] == ".done", "author": is_author(b),
                           "text": (f"({b['note']}) " if b["note"] else "") + " ".join(b["text"].split())} for b in boxes]}

    placed: list[tuple[str, dict]] = []
    taken: set[int] = set()
    if group == "manual" or sort == "manual":
        for heading, iid, words in entries(body):
            if iid not in by_id:
                warnings.append(f"{iid} is not an issue")
                continue
            i = by_id[iid]
            if words:
                hit = [b for b in i["items"] if words.lower() in f"{b['note']} {b['text']}".lower() and b["line"] not in taken]
                hit.sort(key=lambda b: b not in found.get(iid, []))  # the boxes the filter finds first
                if not hit:
                    warnings.append(f"{iid}: no box holds {words!r}")
                    continue
                boxes = hit[:1]
            else:
                boxes = [b for b in found.get(iid, []) if b["line"] not in taken] or \
                        [b for b in i["items"] if b["box"] == ".empty" and b["line"] not in taken]
            if not boxes:
                warnings.append(f"{iid}: nothing left to place")
                continue
            taken.update(b["line"] for b in boxes)
            placed.append((heading, row(iid, boxes)))
    rest = [row(iid, [b for b in bs if b["line"] not in taken]) for iid, bs in found.items()]
    rest = [r for r in rest if r["boxes"]]
    order: dict[str, int] = {}
    for k, (_, r) in enumerate(placed):
        order.setdefault(r["iid"], k)

    def key(r: dict):
        if sort == "manual":
            return (order.get(r["iid"], len(order)), int(r["iid"][4:]))
        if sort == "created":
            return (r["created"] == "", "".join(chr(255 - ord(c)) for c in r["created"]), int(r["iid"][4:]))
        if sort == "open":
            return (-len(r["boxes"]), int(r["iid"][4:]))
        return (int(r["iid"][4:]),)

    groups: list[dict] = []

    def add(title: str, r: dict):
        g = next((g for g in groups if g["title"] == title), None)
        if g is None:
            g = {"title": title, "rows": []}
            groups.append(g)
        g["rows"].append(r)

    if group == "manual":
        for heading, r in placed:
            add(heading, r)
        for r in sorted(rest, key=key):
            add("Not yet placed", r)
        if sort != "manual":
            for g in groups:
                g["rows"].sort(key=key)
    else:
        merged: dict[str, dict] = {}
        for r in [r for _, r in placed] + rest:  # an issue placed in several of the body's groups is one row here
            m = merged.setdefault(r["iid"], {**r, "boxes": []})
            m["boxes"] += r["boxes"]
        label = {"product": lambda r: r["products"][0], "status": lambda r: r["status"], "issue": lambda r: "All",
                 "tag": lambda r: next((t for t in by_id[r["iid"]]["tags"] if t.startswith("area.")), "untagged")}[group]
        for r in sorted(merged.values(), key=key):
            add(label(r), r)
        if group in ("product", "status", "tag"):
            groups.sort(key=lambda g: g["title"])
    views = sorted(p.stem for p in VIEWS.glob("*.md")) if VIEWS.exists() else []
    return {"name": name, "title": meta.get("title", name), "file": (VIEWS / f"{name}.md").relative_to(U).as_posix(),
            "group": group, "sort": sort, "filter": raw, "groups": groups, "warnings": warnings,
            "views": views, "group_choices": GROUPS, "sort_choices": SORTS,
            "counts": {"issues": len({r["iid"] for g in groups for r in g["rows"]}),
                       "boxes": sum(len(r["boxes"]) for g in groups for r in g["rows"])}}


def main(args: list[str]) -> int:
    if args[:1] == ["--list"]:
        for p in sorted(VIEWS.glob("*.md")):
            print(f"{p.stem}: {read_view(p.stem)[0].get('title', p.stem)}")
        return 0
    name, opts, k = "author", {"group": "", "sort": "", "filt": ""}, 0
    while k < len(args):
        a = args[k]
        if a in ("--group", "--sort", "--filter") and k + 1 < len(args):
            opts["filt" if a == "--filter" else a[2:]] = args[k + 1]
            k += 2
            continue
        name = a
        k += 1
    print(json.dumps(view(name, **opts), ensure_ascii=False))
    return 0
