"""The linker: the models put together (USC; ISS-126; the 23 Nov design, "directly", as a union).

  python sherlock/links.py      bld/sherlock/lean/Links.lean (private: the chats' edges)

Nodes: the papers (Dist/PAPERS.yaml), U's issues (ISSUES.md), the chats (Me/chats/Inbox and Phase Dot's, Me/chats/phase-dot), the method's rows
(sherlock/Fishing, backtests), and (ISS-139) the Make targets with the product each serves, the files each makes (Make's database) and the front-door
documents. Edges are only what the sources say: an issue that names a paper, another issue
or a chat; a chat thread routed to an issue (its affidavit); a tag's ref; a row that names an issue or a paper.
Lean checks that every edge lands (LinkQueries.lean) and lists what nothing links to.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

import yaml

U = Path(__file__).resolve().parents[1]
ME = U.parent.parent / "Me"
S = U / "sherlock"
OUT = U / "bld" / "sherlock" / "lean"
STAMP = re.compile(r"\b(20\d{6}_\d{6})\b")


def s(x) -> str:
    return '"' + str(x).replace("\\", "\\\\").replace('"', '\\"') + '"'


def build() -> tuple[list[tuple[str, str]], set[tuple[str, str, str]]]:
    """The graph: (kind, id) nodes and (from, to, how) edges, as the sources state them."""
    papers = yaml.safe_load((U.parent / "Dist" / "PAPERS.yaml").read_text(encoding="utf-8"))["canonical_papers"]
    slugs = {p["slug"]: p["id"] for p in papers if p.get("slug")}
    pids = {p["id"] for p in papers}
    import chats as chatmod  # the chats and Phase Dot's conversations, by their stamps (ISS-133)
    chats = {chatmod.stamp_of(f.stem) for f in chatmod.chat_files([])}
    nodes = [("paper", p) for p in sorted(pids)] + [("chat", c) for c in sorted(chats)]
    edges = set()
    text = (U / "ISSUES.md").read_text(encoding="utf-8")
    parts = re.split(r"(?m)^## (ISS-\d+): ", text)
    for k in range(1, len(parts) - 1, 2):
        iid, body = parts[k], parts[k + 1]
        nodes.append(("issue", iid))
        for r in set(re.findall(r"\bISS-\d+\b", body)) - {iid}:
            edges.add((iid, r, "names"))
        for pid in set(re.findall(r"\b(P\d+|SH1)\b", body)) & pids:
            edges.add((iid, pid, "names"))
        for slug, pid in slugs.items():
            if f"/{slug}/" in body or f"{slug}.md" in body:
                edges.add((iid, pid, "names"))
        for st in set(STAMP.findall(body)) & chats:
            edges.add((iid, st, "names"))
    for a in chatmod.all_affs():
        aff = yaml.safe_load(a.read_text(encoding="utf-8")) or {}
        for t in aff.get("threads") or []:
            for r in re.findall(r"\bISS-\d+\b", str(t.get("ref", ""))):
                edges.add((chatmod.stamp_of(a.stem), r, t.get("disposition", "routed")))
    for f in sorted((S / "Fishing").glob("*.lean")) + sorted((S / "backtests").glob("*.lean")):
        body = f.read_text(encoding="utf-8")
        for rid in re.findall(r'id := "(COID-[\w-]+)"', body):
            nodes.append(("row", rid))
            for r in set(re.findall(r"\bISS-\d+\b", body)):
                edges.add((rid, r, "cites"))
            for pid in set(re.findall(r"\b(P\d+|SH1)\b", body)) & pids:
                edges.add((rid, pid, "cites"))
    # Make targets as nodes (ISS-139): each target with the product it serves; an issue or a front-door document that
    # names a target (`make [-C DIR] TARGET`) links to it. Only defined targets: a promised one that is not is usc's error.
    import usc
    product = {"": "U", "sherlock": "USC", "paper": "USF", "books/T-Theory": "USF", "Part2/book/field-atlas-textbook": "USF",
               "Part2/book/field-atlas": "USF"}
    defined = {d: {x for x in usc._targets(d) if not x.startswith(".")} for d in usc.MAKE_DIRS}
    tid = lambda d, x: f"make -C {d} {x}" if d else f"make {x}"
    nodes += [("product", q) for q in sorted(set(product.values()))]
    for d, ts in defined.items():
        for x in sorted(ts):
            nodes.append(("target", tid(d, x)))
            edges.add((tid(d, x), product[d], "part-of"))
    # each target's outputs: the files it depends on, from Make's own database (`make -pRrq`, nothing built)
    import subprocess
    for d, ts in defined.items():
        r = subprocess.run(["make", "-C", str(U / d) if d else str(U), "-pRrq", ":"], capture_output=True, text=True,
                           encoding="utf-8", errors="replace")
        for m in re.finditer(r"(?m)^([\w./-]+):(?![=:])[ \t]*(.*)$", r.stdout):
            if m[1] not in ts:
                continue
            for dep in m[2].split():
                dep = dep.replace("\\", "/")
                if dep in ts or not re.search(r"[./]", dep) or "%" in dep:
                    continue
                path = Path(dep) if Path(dep).is_absolute() else (U / d / dep)
                try:
                    rel = path.resolve().relative_to(U).as_posix()
                except ValueError:
                    continue
                if ("output", rel) not in nodes:
                    nodes.append(("output", rel))
                edges.add((tid(d, m[1]), rel, "makes"))
    MAKE = re.compile(r"make(?:\s+-C\s+([\w./-]+))?\s+([a-z][\w.-]*)")
    def named_targets(body: str) -> set[str]:
        out = set()
        for m in MAKE.finditer(body):
            d, x = (m[1] or "").rstrip("/"), m[2]
            if d in defined and x in defined[d]:
                out.add(tid(d, x))
        return out
    for k in range(1, len(parts) - 1, 2):
        for target in named_targets(parts[k + 1]):
            edges.add((parts[k], target, "names"))
    docs = [U / "README.md"] + sorted((U / "docs").glob("*.md")) + [U / "apps" / "vscode" / "README.md", U / "apps" / "nvim" / "README.md",
            U / "apps" / "instrument" / "visuals" / "soma-field-operator" / "README.md"]
    for f in docs:
        if f.exists():
            rel = f.relative_to(U).as_posix()
            nodes.append(("document", rel))
            for target in named_targets(f.read_text(encoding="utf-8")):
                edges.add((rel, target, "names"))
    tags = OUT / "Tags.lean"
    if tags.exists():
        for file, ref in re.findall(r'file := "chats/Inbox/(20\d{6}_\d{6})[^"]*".*?ref := "(ISS-\d+)"', tags.read_text(encoding="utf-8")):
            edges.add((file, ref, "tag"))
    return nodes, edges


def main() -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    nodes, edges = build()
    L = ["/-! Generated by sherlock/links.py: the models' nodes and edges (private: the chats'). -/", "", "namespace Links", "",
         "def nodes : List (String × String) := [\n" + ",\n".join(f"  ({s(k)}, {s(i)})" for k, i in nodes) + "\n]", "",
         "def edges : List (String × String × String) := [\n" + ",\n".join(f"  ({s(a)}, {s(b)}, {s(h)})" for a, b, h in sorted(edges)) + "\n]", "",
         "end Links", ""]
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "Links.lean").write_text("\n".join(L), encoding="utf-8", newline="\n")
    print(f"links: {len(nodes)} nodes, {len(edges)} edges -> {OUT / 'Links.lean'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
