"""sitemap.py: the Soma Machine's pages, screen roles and rooms, and the ways between them, as Lean data (ISS-150: "A
REACHABILITY CHECK (Sherlock, from the Engine Room's loss)"; ISS-155's end goal, the proved site map).

    python sherlock/sitemap.py      # -> bld/sherlock/lean/SiteMapData.lean; checked by sherlock/SiteMapQueries.lean

A translator only: what links to what, read from the app's files; Lean decides what is reachable. A link counts where
the app draws one:
  * a page's own modules (its <script> and what they import, pages.js left out) naming another page (`x.html`);
  * the main app's menus (explorer.js: PLACES ▾ and ROOMS ▾ from pages.js; the ROLE button, screens.js ROLES);
  * the strip on every page that loads pagenav.js (◂ THE SOMA MACHINE, PAGES ▾, ROOMS ▾, all from pages.js).
And the pages the closed issues name (ISSUES.md), which must still exist.
"""
from __future__ import annotations

import json
import re
import subprocess
from pathlib import Path

U = Path(__file__).resolve().parents[1]
APP = U / "apps" / "instrument" / "visuals" / "soma-field-operator"
OUT = U / "bld" / "sherlock" / "lean" / "SiteMapData.lean"
PAGE = re.compile(r"""(?<![\w/-])([a-z][\w-]*\.html)\b""")
IMPORT = re.compile(r"""(?:import\s[^'"]*?from\s*|import\s*\(\s*|import\s+)['"]\./([\w-]+\.js)['"]""")


def modules(start: list[str]) -> set[str]:
    seen, todo = set(), list(start)
    while todo:
        m = todo.pop()
        if m in seen or m == "pages.js" or not (APP / m).exists():
            continue
        seen.add(m)
        todo += IMPORT.findall((APP / m).read_text(encoding="utf-8", errors="replace"))
    return seen


def main() -> int:
    pages = sorted(p.name for p in APP.glob("*.html"))
    the_map = json.loads(subprocess.run(["node", "-e", "import('./pages.js').then(m => console.log(JSON.stringify({ MAP: m.MAP, ROOMS: m.ROOMS, THEMED: m.THEMED })))"],
                                        cwd=APP, capture_output=True, text=True, check=True).stdout)
    roles = re.search(r"export const ROLES = \[([^\]]*)\]", (APP / "screens.js").read_text(encoding="utf-8"))[1]
    roles = [f"index.html?screen={r}" for r in re.findall(r"'([\w-]+)'", roles)]
    rooms = [h for h, _, _ in the_map["ROOMS"]] + [h for r in the_map["THEMED"] for h, _ in r["doors"]]
    map_pages = [h for s in the_map["MAP"] for h, *_ in s["pages"]]
    nodes = sorted(set(pages) | set(roles) | set(rooms) | set(map_pages))
    edges: set[tuple[str, str]] = set()
    base = lambda h: h.split("?")[0].split("#")[0]
    menus = sorted(set(map_pages) | set(rooms))
    for p in pages:
        html = (APP / p).read_text(encoding="utf-8", errors="replace")
        mods = modules(re.findall(r'<script[^>]*src="\./?([\w-]+\.js)"', html))
        for m in mods:
            for q in PAGE.findall((APP / m).read_text(encoding="utf-8", errors="replace")):
                if q != p and q in pages:
                    edges.add((p, q))
        for q in PAGE.findall(html):
            if q != p and q in pages:
                edges.add((p, q))
        if "pagenav.js" in mods:                       # the strip: the machine, every page, every room
            edges |= {(p, "index.html")} | {(p, h) for h in menus if h != p}
        if "explorer.js" in mods:                      # the main app's PLACES ▾ and ROOMS ▾
            edges |= {(p, h) for h in menus if h != p}

    # the ROLE button (screens.js) turns the main app's window into the next role, in ROLES's order, round to the first;
    # the plain main app is the level role
    if "ROLE:" in (APP / "screens.js").read_text(encoding="utf-8"):
        cycle = ["index.html" if r.endswith("=level") else r for r in roles]
        edges |= {(cycle[i], cycle[(i + 1) % len(cycle)]) for i in range(len(cycle))}
        edges |= {("index.html?screen=level", "index.html"), ("index.html", "index.html?screen=level")}
    # a role, a room or a page with a query is that page, opened so: it leads where its page leads
    for n in nodes:
        if n != base(n):
            edges |= {(n, b) for a, b in list(edges) if a == base(n) and b != n}
    # the pages the closed issues name
    text = (U / "ISSUES.md").read_text(encoding="utf-8")
    named = []
    for head, body in re.findall(r"(?m)^## (ISS-\d+: .*?— CLOSED)\s*$\n(.*?)(?=^## ISS-|\Z)", text, re.S | re.M):
        for q in sorted(set(PAGE.findall(body))):
            if not q.startswith(("book-", "paper-")):
                named.append((head.split(":")[0], q))
    # THE FIT (ISS-157): each section's scenes (its stops, their rooms as stop/room, its pages) and each area's scenes
    # as the Any map counted them (public/model/anymap.json, written by AnyMap.lean): Lean checks one against the other
    sections = []
    for sec in the_map["MAP"]:
        sc = []
        for st in sec.get("stops", []):
            sc.append(st["stop"]); sc += [f"{st['stop']}/{r[0]}" for r in st.get("rooms", [])]
        sc += [h for h, *_ in sec.get("pages", [])]
        sections.append((sec["id"], sc))
    anymap = json.loads((APP / "public" / "model" / "anymap.json").read_text(encoding="utf-8"))
    area_scenes = [(a["id"], a["scenes"] if isinstance(a["scenes"], list) else []) for a in anymap["areas"]]
    scene_ids = [x["id"] for x in anymap["scenes"]]
    s = lambda x: '"' + x.replace("\\", "\\\\").replace('"', '\\"') + '"'
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(f"""/-
This file is generated by sherlock/sitemap.py from the Soma Machine's files (apps/instrument/visuals/soma-field-operator)
and ISSUES.md. Do not edit: run `make -C sherlock sitemap`.
-/

namespace SiteMapData

/-- Every page, screen role and room. -/
def nodes : List String := [{", ".join(s(n) for n in nodes)}]

/-- The ways the app draws between them. -/
def edges : List (String × String) := [
  {(", " + chr(10) + "  ").join(f"({s(a)}, {s(b)})" for a, b in sorted(edges))}]

/-- The map's sections and their scenes: its stops, their rooms (stop/room), its pages (pages.js). -/
def sections : List (String × List String) := [
  {(", " + chr(10) + "  ").join(f"({s(i)}, [{', '.join(s(x) for x in sc)}])" for i, sc in sections)}]

/-- Each area of the Any map and the scenes it holds (anymap.json, AnyMap.lean's own count). -/
def areaScenes : List (String × List String) := [
  {(", " + chr(10) + "  ").join(f"({s(i)}, [{', '.join(s(x) for x in sc)}])" for i, sc in area_scenes)}]

/-- Every scene the Any map knows (floors, places, pages). -/
def scenes : List String := [{", ".join(s(x) for x in scene_ids)}]

/-- The pages the closed issues name: the issue, the page. -/
def named : List (String × String) := [{", ".join(f"({s(i)}, {s(q)})" for i, q in named)}]

end SiteMapData
""", encoding="utf-8", newline="\n")
    print(f"{len(nodes)} nodes ({len(pages)} pages, {len(roles)} roles, {len(rooms)} rooms), {len(edges)} ways, "
          f"{len(named)} pages named by closed issues -> {OUT.relative_to(U)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
