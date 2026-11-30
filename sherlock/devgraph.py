#!/usr/bin/env python3
"""devgraph.py: the development graph of [T]-Theory, dead ends included (the author, 29 Nov: "the master t-theory
development graph, including dead ends").

    python sherlock/usc.py devgraph [USF|USM|USC]   # -> bld/sherlock/development.json and development*.dot
    make -C sherlock devgraph                       # the same, and each .dot drawn to .svg (Graphviz as WebAssembly)

What it shows, all read, nothing typed:
* every public idea the chats raised (the chronicle's threads, bld/sherlock/chronicle.json: personal threads and Ops
  left out, as in The Evolution), placed by the month it was first said, coloured by its fate: implemented (green),
  queued to an issue (blue), parked (grey), discarded (red: a dead end, its reason in the tooltip);
* what each became: the issue it is queued to, or the thing that implements it (a paper, a book, the Soma Machine,
  Sherlock, the Lean model, the registry, a commit);
* the issues' own lineage ("from ISS-n", "moved to ISS-n", "merged from ISS-n", an epic);
* the theory's dead ends: every claim the Lean model refutes (bld/usc/model.json, `make -C sherlock export`), under
  its document, with its repair where the model has one (`<id>-repaired`).

The JSON (nodes and edges) is the data any viewer can read (Cytoscape, Gephi); the .dot files are Graphviz's.
"""
from __future__ import annotations

import json
import re
import sys
from collections import Counter
from pathlib import Path

import yaml

import chats

U = Path(__file__).resolve().parents[1]
OUT = U / "bld" / "sherlock"
FATE = {"implemented": ("#2e7d32", "ellipse"), "queued": ("#1565c0", "ellipse"), "parked": ("#9e9e9e", "ellipse"),
        "discarded": ("#c62828", "octagon")}
MONTHS = ["202602", "202603", "202604", "202605", "202606", "202607", "202608", "202609", "202610", "202611", "202612"]
NAME = {m: n for m, n in zip(MONTHS, ["Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"])}


def artefact(ref: str, papers: dict[str, str]) -> tuple[str, str] | None:
    """What an implemented thread's witness is: a node id and its label (a paper by its id, else a kind of thing)."""
    m = re.search(r"paper/soma/([\w-]+)", ref)
    if m:
        return f"doc:{m.group(1)}", papers.get(m.group(1), m.group(1))
    for prefix, nid, label in [("books/T-Theory/", "art:books", "the books"), ("Part2/book/field-atlas-textbook", "art:course", "the course"),
                               ("Part2/book/field-atlas", "art:atlas", "the Field Atlas"), ("apps/instrument", "art:usm", "the Soma Machine"),
                               ("apps/nvim", "art:nvim", "usc.nvim"), ("apps/vscode", "art:vscode", "the VS Code extension"),
                               ("sherlock/", "art:sherlock", "Sherlock (USC)"), ("TTheory", "art:lean", "the Lean model"),
                               ("paper/proofs", "art:lean", "the Lean model"), ("registry/", "art:registry", "the registry"),
                               ("lib/", "art:lib", "the build (lib)"), ("docs/", "art:docs", "the docs"), ("web/", "art:web", "t-theory.org"),
                               ("Makefile", "art:build", "the build"), ("README", "art:docs", "the docs"), ("voice/", "art:me", "Me (private tools)"),
                               ("music/", "art:me", "Me (private tools)"), ("chats/", "art:me", "Me (private tools)")]:
        if prefix in ref:
            return nid, label
    if re.search(r"\b[0-9a-f]{7,40}\b", ref):
        return "art:commit", "a commit"
    return None


def build(only: str = "") -> dict:
    chron = json.loads((OUT / "chronicle.json").read_text(encoding="utf-8"))
    _, issues = chats.parse_issues()
    by_id = {f"ISS-{i['id']:03d}": i for i in issues}
    text = (U / "ISSUES.md").read_text(encoding="utf-8").split("\n")
    reg = {}
    for line in (U / "registry" / "papers.yaml").read_text(encoding="utf-8").split("\n"):
        m = re.match(r"\s*-?\s*id:\s*(\S+)", line)
        if m:
            pid = m.group(1)
        m = re.match(r"\s*slug:\s*(\S+)", line)
        if m:
            reg[m.group(1)] = pid
    nodes, edges = {}, []

    def node(nid, **kw):
        nodes.setdefault(nid, {"id": nid, **kw})

    # 1. the ideas, by the month first said (the first prompt's time when the chat keeps times)
    times = {}
    for a in chats.all_affs():
        f = chats.chat_for(a)
        if f.exists():
            times[chats.stamp_of(a.stem)] = [p.get("time") for p in chats.parse(f)["prompts"]]
    for mo in chron["months"]:
        for t in mo["threads"]:
            if only and t["product"] != only:
                continue
            first = (t.get("prompts") or [None])[0]
            when = (times.get(t["chat"]) or [])
            stamp = when[first - 1] if first and first <= len(when) and when[first - 1] else t["date"]
            month = str(stamp)[:7].replace("-", "")
            if month not in NAME:  # a date in words (Phase Dot's "1 May 2026"): the chat's stamp has the month
                month = t["chat"][:6]
            fate = t["disposition"] if t["disposition"] in FATE else "queued"
            nid = f"t:{t['chat']}:{t['thread']}"
            node(nid, kind="idea", label=t["thread"], title=t["topic"], product=t["product"], fate=fate, month=month,
                 chat=t["chat"], reason=t["ref"] if fate == "discarded" else "", concepts=t.get("concepts") or [])
            ref = str(t.get("ref") or "")
            if fate in ("queued", "parked"):
                for iid in re.findall(r"ISS-\d+", ref):
                    iid = f"ISS-{int(iid[4:]):03d}"
                    if iid in by_id:
                        edges.append({"from": nid, "to": iid, "kind": fate})
            elif fate == "implemented":
                iss = [f"ISS-{int(x[4:]):03d}" for x in re.findall(r"ISS-\d+", ref)]
                if iss and iss[0] in by_id:
                    edges.append({"from": nid, "to": iss[0], "kind": "implemented"})
                else:
                    art = artefact(ref, reg)
                    if art:
                        node(art[0], kind="artefact", label=art[1])
                        edges.append({"from": nid, "to": art[0], "kind": "implemented"})
    # 2. the issues the ideas reach, and their lineage
    reached = {e["to"] for e in edges if e["to"].startswith("ISS-")}

    def body(i):
        nxt = min((j["line"] for j in issues if j["line"] > i["line"]), default=len(text) + 1)
        return "\n".join(text[i["line"] - 1:nxt - 1])

    lineage = []
    for iid, i in by_id.items():
        b = body(i)
        for src in re.findall(r"\(from (ISS-\d+)\)|[Mm]erged [^.\n]{0,40}?from (ISS-\d+)", b):
            s = next(x for x in src if x)
            lineage.append((f"ISS-{int(s[4:]):03d}", iid))
        for dst in re.findall(r"moved to (ISS-\d+)", b):
            lineage.append((iid, f"ISS-{int(dst[4:]):03d}"))
        ep = re.match(r"ISS-(\d+)", i["fields"].get("epic", "") or "")
        if ep:
            lineage.append((iid, f"ISS-{int(ep.group(1)):03d}"))
    if only:
        lineage = [(a, b) for a, b in lineage if a in reached or b in reached]
    for a, b in set(lineage):
        if a in by_id and b in by_id and a != b:
            reached |= {a, b}
            edges.append({"from": a, "to": b, "kind": "lineage"})
    for iid in reached:
        i = by_id[iid]
        node(iid, kind="issue", label=iid, title=i["title"], status=i["status"].split()[0],
             month=(i["fields"].get("date.created") or "")[:7].replace("-", ""))
    # 3. the theory's dead ends: refuted claims under their documents, with their repairs
    model = OUT.parent / "usc" / "model.json"
    if model.exists() and only in ("", "USF"):
        claims = json.loads(model.read_text(encoding="utf-8"))["claims"]
        ids = {c["id"]: c for c in claims}
        for c in claims:
            if c.get("k") != 4:
                continue
            doc = c["id"].split(".")[0]
            dnode = f"model:{doc}"
            node(dnode, kind="document", label=doc)
            nid = f"c:{c['id']}"
            node(nid, kind="claim", label=c["id"], title=c["text"], fate="refuted")
            edges.append({"from": dnode, "to": nid, "kind": "refuted"})
            fix = ids.get(c["id"] + "-repaired")
            if fix:
                rid = f"c:{fix['id']}"
                node(rid, kind="claim", label=fix["id"], title=fix["text"], fate="repaired")
                edges.append({"from": nid, "to": rid, "kind": "repaired"})
    counts = Counter(n.get("fate") or n["kind"] for n in nodes.values())
    # the brain view's memory palace (graph.html?view=brain): the regions and where each concept goes; interpretive
    regions = yaml.safe_load((U / "registry" / "thought-regions.yaml").read_text(encoding="utf-8"))
    return {"generated_by": "python sherlock/usc.py devgraph", "only": only or "all", "counts": dict(counts),
            "nodes": list(nodes.values()), "edges": edges, "regions": regions}


def dot(g: dict) -> str:
    q = lambda s: '"' + str(s).replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ") + '"'
    out = ["digraph development {", "  rankdir=LR; newrank=true; ranksep=1.1; nodesep=0.08;",
           '  node [fontname=Helvetica, fontsize=9, style=filled, fontcolor=white, penwidth=0];',
           "  edge [color=gray55, arrowsize=0.5];"]
    used = sorted({n.get("month") for n in g["nodes"] if n.get("month") in NAME})
    for m in used:
        out.append(f'  {q("m" + m)} [label={q(NAME[m] + " " + m[:4])}, shape=box, fillcolor=black, fontsize=14];')
    for a, b in zip(used, used[1:]):
        out.append(f'  {q("m" + a)} -> {q("m" + b)} [penwidth=3, color=black];')
    for m in used:
        same = [n["id"] for n in g["nodes"] if n.get("month") == m and n["kind"] == "idea"]
        if same:
            out.append("  { rank=same; " + q("m" + m) + "; " + "; ".join(q(x) for x in same) + "; }")
    for n in g["nodes"]:
        if n["kind"] == "idea":
            col, shape = FATE[n["fate"]]
            tip = n["title"] + (f"  [dead end: {n['reason']}]" if n["fate"] == "discarded" else "") + f"  ({n['chat']})"
            out.append(f'  {q(n["id"])} [label={q(n["label"])}, tooltip={q(tip)}, fillcolor="{col}", shape={shape}];')
        elif n["kind"] == "issue":
            closed = n["status"] == "CLOSED"
            out.append(f'  {q(n["id"])} [label={q(n["id"] + chr(10) + n["title"][:38])}, tooltip={q(n["title"])}, shape=box, '
                       f'fillcolor="{"#455a64" if closed else "#ef6c00"}"];')
        elif n["kind"] == "artefact":
            out.append(f'  {q(n["id"])} [label={q(n["label"])}, shape=box3d, fillcolor="#6a1b9a", fontsize=12];')
        elif n["kind"] == "document":
            out.append(f'  {q(n["id"])} [label={q(n["label"])}, shape=note, fillcolor="#37474f", fontsize=11];')
        elif n["kind"] == "claim":
            red = n["fate"] == "refuted"
            out.append(f'  {q(n["id"])} [label={q(("✗ " if red else "✓ ") + n["label"])}, tooltip={q(n["title"])}, '
                       f'shape={"octagon" if red else "ellipse"}, fillcolor="{"#c62828" if red else "#2e7d32"}"];')
    style = {"lineage": "color=black, style=dashed", "refuted": "color=\"#c62828\"", "repaired": "color=\"#2e7d32\", penwidth=2",
             "parked": "style=dotted"}
    for e in g["edges"]:
        out.append(f'  {q(e["from"])} -> {q(e["to"])}' + (f' [{style[e["kind"]]}]' if e["kind"] in style else "") + ";")
    out.append("}")
    return "\n".join(out) + "\n"


def main(argv: list[str]) -> int:
    only = (argv[0].upper() if argv else "")
    if only and only not in ("USF", "USM", "USC"):
        print("usage: usc.py devgraph [USF|USM|USC]")
        return 2
    OUT.mkdir(parents=True, exist_ok=True)
    for part in ([only] if only else ["", "USF", "USM", "USC"]):
        g = build(part)
        stem = "development" + (f"-{part}" if part else "")
        if not part:
            (OUT / f"{stem}.json").write_text(json.dumps(g, ensure_ascii=False, indent=1), encoding="utf-8", newline="\n")
        (OUT / f"{stem}.dot").write_text(dot(g), encoding="utf-8", newline="\n")
        print(f"devgraph {part or 'all'}: {len(g['nodes'])} nodes, {len(g['edges'])} edges {g['counts']} -> bld/sherlock/{stem}.dot")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
