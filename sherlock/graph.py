#!/usr/bin/env python3
"""The model's claim graphs (ISS-136 (d)): DOT from the export, rendered to SVG by Graphviz (wasm).

    python sherlock/graph.py     # bld/usc/model.json -> bld/usc/graph/*.dot

* reach.dot: every refuted or inconsistent claim and every claim, in any document, that rests on it
  (transitively): how far a wrong statement or an inconsistent axiom reaches.
* <document>.dot: a document's ledger rows and the claims they rest on, one level down.

A node is a claim, coloured by its computed state (the export's k); an edge runs from a claim to a claim
it rests on. `make -C sherlock graph` renders every .dot to .svg (npx @hpcc-js/wasm-graphviz-cli: Graphviz
compiled to WebAssembly, no install).
"""
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MODEL = ROOT / "bld" / "usc" / "model.json"
OUT = ROOT / "bld" / "usc" / "graph"

# Fill colours by state: kernel-verified, derived, frontier, open, refuted, inconsistent.
FILL = ["#c8ecc8", "#c8dcf4", "#f4e0c0", "#e8e8e8", "#f4c4c4", "#f0c4f0"]
STATE = ["kernel-verified", "derived", "frontier", "open", "refuted", "inconsistent"]


def q(s):
    s = str(s).replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")
    return '"' + s + '"'


def node(c):
    k = c.get("k", 3)
    return (f"  {q(c['name'])} [label={q(c['id'])}, tooltip={q(c['text'][:300])}, "
            f"fillcolor={q(FILL[k])}];")


def header(title):
    return [f"digraph {q(title)} {{", "  graph [rankdir=LR, fontname=Helvetica, fontsize=11, "
            f"label={q(title)}, labelloc=t];",
            "  node [shape=box, style=\"rounded,filled\", fontname=Helvetica, fontsize=9];",
            "  edge [color=\"#888888\", arrowsize=0.6];"]


def legend():
    out = ["  subgraph cluster_legend { label=\"state\"; fontsize=9;"]
    for i, s in enumerate(STATE):
        out.append(f"    {q('legend-' + s)} [label={q(s)}, fillcolor={q(FILL[i])}];")
    out.append("  }")
    return out


def write(name, lines):
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / f"{name}.dot").write_text("\n".join(lines) + "\n}\n", encoding="utf-8", newline="\n")


PIPELINE = ["export", "spans", "side", "graph", "contract", "verification", "usm", "issues", "chats"]


def pipeline():
    """The targets of sherlock/Makefile that make the model's outputs, their prerequisites (parsed, not
    typed) and each one's line of `make -C sherlock help`."""
    import re
    mk = (ROOT / "sherlock" / "Makefile").read_text(encoding="utf-8")
    helps = {m.group(1): m.group(2).strip() for m in re.finditer(r"\$\(info\s+(\S+)\s+(.*?)\)\s*$", mk, re.M)}
    deps = {}
    for m in re.finditer(r"^([\w-]+):([^=\n]*)$", mk, re.M):
        if m.group(1) in PIPELINE:
            deps[m.group(1)] = [d for d in m.group(2).split() if d in PIPELINE]
    lines = header("USC's pipeline: make -C sherlock <target>")
    lines.insert(len(lines), "  node [shape=box, style=\"rounded,filled\", fillcolor=\"#e8eef8\"];")
    for t in PIPELINE:
        if t in deps:
            import textwrap
            help_ = "\n".join(textwrap.wrap(re.sub(r"\s*\(.*$", "", helps.get(t, "")), 42))
            lines.append(f"  {q(t)} [label={q(t + chr(10) + help_)}];")
    lines.append("  \"TTLib\" [label=\"lake build TTLib\\n(the model: every publication, the core)\", fillcolor=\"#c8ecc8\"];")
    lines.append("  \"TTLib\" -> \"export\";")
    for t, ds in deps.items():
        for d in ds:
            lines.append(f"  {q(d)} -> {q(t)};")
    return lines


def main():
    model = json.loads(MODEL.read_text(encoding="utf-8"))
    claims = {c["name"]: c for c in model["claims"]}
    users = defaultdict(set)
    for c in model["claims"]:
        for r in c["rests_on"]:
            users[r].add(c["name"])

    # How far the refuted and the inconsistent reach.
    bad = [c["name"] for c in model["claims"] if c["k"] >= 4]
    seen, todo, edges = set(bad), list(bad), set()
    while todo:
        n = todo.pop()
        for u in users.get(n, ()):
            edges.add((u, n))
            if u not in seen:
                seen.add(u)
                todo.append(u)
    lines = header("What rests on a refuted or inconsistent claim")
    linked = {x for e in edges for x in e}
    lines += [node(claims[n]) for n in sorted(linked) if n in claims]
    lines += [f"  {q(a)} -> {q(b)};" for a, b in sorted(edges)]
    alone = sorted(claims[n]["id"] for n in seen - linked if n in claims)
    if alone:
        text = f"{len(alone)} more, nothing rests on them:\n" + "\n".join(alone)
        lines.append(f"  {q('alone')} [label={q(text)}, fillcolor={q(FILL[4])}, shape=note];")
    write("reach", lines + legend())
    reached = len(seen) - len(bad)
    # A refuted claim may itself rest on another (a book's row chained to a paper's): inherited.
    inherited = sum(1 for n in bad
                    if any(t in claims and claims[t]["k"] >= 4 for t in claims[n]["rests_on"]))

    # Each document's ledger and what its rows rest on.
    docs = 0
    for l in model["ledgers"]:
        doc = re.sub(r"^TTLib\.(Books\.|Papers\.|Chapters\.|Machine\.)?", "", l["name"]).replace(".ledger", "")
        names, edges = [], set()
        for r in l["rows"]:
            n = r["claim"]
            if n not in claims:
                continue
            names.append(n)
            for t in claims[n]["rests_on"]:
                if t in claims:
                    names.append(t)
                    edges.add((n, t))
        lines = header(f"{doc}: its ledger against the model")
        lines += [node(claims[n]) for n in dict.fromkeys(names)]
        lines += [f"  {q(a)} -> {q(b)};" for a, b in sorted(edges)]
        write(doc, lines + legend())
        docs += 1
    # The model's structures and classes, each with its fields, grouped: the claims, the method, the core and
    # the chapters' contexts (the classes a claim may rest on).
    lines = header("The model's structures and classes")
    lines[1] = lines[1].replace("rankdir=LR", "rankdir=TB")
    groups = {"claims": [], "method": [], "core": [], "contexts": []}
    for st in model.get("structures", []):
        n = st["name"]
        g = ("method" if ".Method." in n else "core" if ".Core." in n
             else "claims" if n.count(".") == 1 else "contexts")
        groups[g].append(st)
    titles = {"claims": "claims", "method": "the method (P3)", "core": "the core",
              "contexts": "the chapters' contexts"}
    for g, sts in groups.items():
        lines.append(f"  subgraph {q('cluster_' + g)} {{ label={q(titles[g])}; fontsize=10;")
        for st in sts:
            safe = lambda x: (x.replace("\\", "/").replace('"', "'").replace("|", "/").replace("{", "(")
                              .replace("}", ")").replace("<", "‹").replace(">", "›"))
            # DOT's record syntax: a left-justified line ends in \l; written out, not through q()
            fields = "".join(safe(f"{f['name']} : {f['type'][:48]}") + "\\l" for f in st["fields"])
            kind = "class " if st["class"] else ""
            label = "{" + safe(kind + re.sub(r"^TTLib\.(Papers\.|Chapters\.|Machine\.)?", "", st["name"])) + "|" + fields + "}"
            fill = "#e8e0f4" if st["class"] else "#f4f4e8"
            lines.append(f"    {q(st['name'])} [shape=record, style=filled, fillcolor={q(fill)}, label=\"{label}\"];")
        # a grid: rows of three, held by invisible edges
        for i in range(len(sts) - 3):
            lines.append(f"    {q(sts[i]['name'])} -> {q(sts[i + 3]['name'])} [style=invis];")
        lines.append("  }")
    write("classes", lines)

    # USC's own pipeline: the targets of sherlock/Makefile that make the model's outputs, and what each needs.
    write("pipeline", pipeline())

    print(f"{OUT.relative_to(ROOT).as_posix()}: reach.dot ({len(bad)} refuted or inconsistent, {inherited} of "
          f"them inherited from another; {reached} other claims resting on them) and {docs} documents")
    return 0


if __name__ == "__main__":
    sys.exit(main())
