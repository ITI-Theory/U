"""usm.py: the USM's model (registry/usm.yaml, registry/levels, registry/models) and the app's own lists, as Lean data
(ISS-160, the rebuild's stage A).

    python sherlock/usm.py      # -> bld/sherlock/lean/UsmModelData.lean; checked by sherlock/UsmModel.lean

A translator only. It reads the model (the levels and their codes, the places, the doors, the vessel's rooms, the
journeys) and, from the app, what exists there: the explorer's stops, the voyage's places, the generators' presets,
the cockpit's chambers, the pages, the made-up worlds and their levels. Each `views` address is parsed into a (kind,
key) pair (stop brain, voyage lung-l, preset bone, chamber brain-hall, page terrain.html, deep d10, world t1); Lean
decides whether it resolves, whether every place obeys the rules, and what of the app the model does not yet hold.
"""
from __future__ import annotations

import json
import re
import subprocess
from pathlib import Path
from urllib.parse import parse_qs, urlsplit

import yaml

U = Path(__file__).resolve().parents[1]
APP = U / "apps" / "instrument" / "visuals" / "soma-field-operator"
REG = U / "registry"
OUT = U / "bld" / "sherlock" / "lean" / "UsmModelData.lean"


def scale(s: str) -> tuple[int, int]:
    e = [int(x) for x in re.findall(r"10\^(-?\d+)", str(s))]
    return (e[0], e[-1]) if e else (0, 0)


def at(view) -> str:
    """A view's address: a plain address, or a door {at: address, name: its name} (the rooms' views)."""
    return view["at"] if isinstance(view, dict) else view


def parse(view) -> tuple[str, str]:
    """An address as (kind, key): what the app must have for it to open."""
    view = at(view)
    if view.startswith("cockpit:"):
        return ("chamber", view[len("cockpit:"):])
    if view.startswith("event:"):
        return ("event", view[len("event:"):])   # a room opened by an event (rooms.js, gallery.js)
    parts = urlsplit(view)
    page, q, h = parts.path, parse_qs(parts.query), parse_qs(parts.fragment)
    if page == "index.html" and "voyage" in h:
        return ("stop", h["voyage"][0])
    if page == "index.html" and "screen" in q:
        return ("role", q["screen"][0])
    if page == "voyage.html" and "to" in q:
        return ("voyage", q["to"][0])
    if page == "filaments.html" and "preset" in q:
        return ("preset", q["preset"][0])
    if page == "deep.html" and "obj" in q:
        return ("deep", q["obj"][0])
    if page in ("moon.html", "planet.html", "small.html") and "world" in q:
        return ("world", q["world"][0])
    if page == "system.html":
        return ("world", "t0")   # T-0, the made-up system
    return ("page", page)


def node(expr: str) -> object:
    out = subprocess.run(["node", "-e", expr], cwd=APP, capture_output=True, text=True, encoding="utf-8", check=True).stdout
    return json.loads(out)


def app_lists() -> dict[str, list[str]]:
    explorer = (APP / "explorer.js").read_text(encoding="utf-8")
    stops = re.findall(r"'([\w-]+)'", re.search(r"export const STOPS = \[([^\]]*)\]", explorer)[1])
    cockpit = (APP / "cockpit3d.js").read_text(encoding="utf-8")
    block = cockpit[cockpit.index("const CHAMBERS = {"):]
    block = block[:block.index("\n  };")]
    chambers = re.findall(r"^\s*'?([\w-]+)'?: async", block, re.M)
    voyage = node("import('./voyage-body.js').then(m => console.log(JSON.stringify(Object.entries(m.PLACES).filter(([, p]) => p.kind).map(([k]) => k))))")
    roles = re.findall(r"'([\w-]+)'", re.search(r"export const ROLES = \[([^\]]*)\]", (APP / "screens.js").read_text(encoding="utf-8"))[1])
    gens = json.loads((APP / "public" / "model" / "generators.json").read_text(encoding="utf-8"))
    presets = [p["name"] for g in gens["generators"] for p in g["presets"]]
    worlds = yaml.safe_load((REG / "worlds.yaml").read_text(encoding="utf-8"))["worlds"]
    pages = sorted(p.name for p in APP.glob("*.html"))
    # the rooms opened by an event: what rooms.js and gallery.js listen for
    events = sorted({e for f in ("rooms.js", "gallery.js") for e in re.findall(r"addEventListener\('(soma-[\w-]+)'", (APP / f).read_text(encoding="utf-8"))})
    return {"stop": stops, "chamber": chambers, "voyage": voyage, "role": roles, "preset": presets, "page": pages, "event": events,
            "deep": [w["id"] for w in worlds if re.fullmatch(r"d\d+", w["id"])],
            "world": [w["id"] for w in worlds if re.fullmatch(r"t\d+", w["id"])],
            "_floors": [(w["id"], w["floor"]) for w in worlds if w.get("floor")]}


def lstr(s: str) -> str:
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'


def llist(xs, f=lstr) -> str:
    return "[" + ", ".join(f(x) for x in xs) + "]"


def main() -> int:
    model = yaml.safe_load((REG / "usm.yaml").read_text(encoding="utf-8"))
    levels = []
    for f in sorted((REG / "levels").glob("*.yaml")):
        d = yaml.safe_load(f.read_text(encoding="utf-8"))
        lo, hi = scale(d.get("length_scale", ""))
        levels.append((d["id"], d.get("code", ""), d.get("sector", ""), lo, hi, d.get("label", d["id"])))
    viewed = set()
    for f in (REG / "models").glob("*.yaml"):
        for lv in yaml.safe_load(f.read_text(encoding="utf-8")).get("levels", []):
            if isinstance(lv, dict) and lv.get("level"):
                viewed.add(lv["level"])
    app = app_lists()
    floors = app.pop("_floors")

    def views(vs):
        return llist(vs, lambda v: "(" + lstr(parse(v)[0]) + ", " + lstr(parse(v)[1]) + ")")

    places = model["places"]
    all_views = [at(v) for sec in ("places", "later", "documents", "ways") for x in model.get(sec, []) for v in x["views"]]
    all_views += [at(v) for r in model["vessel"]["rooms"] for v in r["views"]] + model["vessel"].get("views", []) + model.get("usc", [])
    later = model.get("later", [])
    rooms = model["vessel"]["rooms"]
    lines = [
        "/-",
        "This file is generated by sherlock/usm.py from registry/usm.yaml, registry/levels, registry/models and the Soma",
        "Machine's files. Do not edit: run `make -C sherlock usm`.",
        "-/",
        "",
        "namespace UsmModelData",
        "",
        "/-- A registry level: id, code, sector, scale 10^lo to 10^hi m, whether a model shows it (its view, with the",
        "    [T]-Elevator: the televator), and its name (the registry's label). -/",
        "structure Level where",
        "  id : String",
        "  code : String",
        "  sector : String",
        "  lo : Int",
        "  hi : Int",
        "  view : Bool",
        "  name : String",
        "  deriving Repr",
        "",
        "/-- A place: its code, name, level, the generator preset it is (or \"\"), the app's views of it as (kind, key),",
        "    and the same views as the app's addresses (what HANGAR and the cockpit open). -/",
        "structure Place where",
        "  code : String",
        "  name : String",
        "  level : String",
        "  world : String",
        "  views : List (String × String)",
        "  addresses : List String",
        "  deriving Repr",
        "",
        "def levels : List Level := [",
        ",\n".join(f"  ⟨{lstr(i)}, {lstr(c)}, {lstr(s)}, {lo}, {hi}, {'true' if i in viewed else 'false'}, {lstr(n)}⟩" for i, c, s, lo, hi, n in levels),
        "]",
        "",
        "def places : List Place := [",
        ",\n".join(f"  ⟨{lstr(p['code'])}, {lstr(p['name'])}, {lstr(p['level'])}, {lstr(p.get('world', ''))}, {views(p['views'])}, {llist(p['views'])}⟩" for p in places),
        "]",
        "",
        "/-- The mind's places and the rest of the 7D to 11D aspects: modelled later (the author, 6 Dec). -/",
        "def later : List Place := [",
        ",\n".join(f"  ⟨{lstr(p.get('code', ''))}, {lstr(p['name'])}, {lstr(p.get('level', ''))}, \"\", {views(p['views'])}, {llist(p['views'])}⟩" for p in later),
        "]",
        "",
        f"def doors : List (String × String) := {llist(model.get('doors', []), lambda d: '(' + lstr(d[0]) + ', ' + lstr(d[1]) + ')')}",
        "",
        "/-- The vessel's rooms: id, name, its casual line (the main menu's), how it opens (an event, a screen, or \"\"),",
        "    views. -/",
        "def rooms : List (String × String × String × String × List (String × String)) := [",
        ",\n".join(f"  ({lstr(r['id'])}, {lstr(r['name'])}, {lstr(r.get('say', ''))}, {lstr(r.get('opens', ''))}, {views(r['views'])})" for r in rooms),
        "]",
        "",
        f"def vesselViews : List (String × String) := {views(model['vessel'].get('views', []))}",
        "",
        "/-- The journeys: id, name, the places in order. -/",
        "def journeys : List (String × String × List String) := [",
        ",\n".join(f"  ({lstr(j['id'])}, {lstr(j['name'])}, {llist(j['stops'])})" for j in model.get("journeys", [])),
        "]",
        "",
        "/-- Ways that are not places, the documents, USC's pages: their views. -/",
        f"def ways : List (String × List (String × String)) := {llist(model.get('ways', []), lambda w: '(' + lstr(w['name']) + ', ' + views(w['views']) + ')')}",
        f"def documents : List (String × List (String × String)) := {llist(model.get('documents', []), lambda w: '(' + lstr(w['name']) + ', ' + views(w['views']) + ')')}",
        f"def usc : List (String × String) := {views(model.get('usc', []))}",
        "",
        "/-- Every page the model's views open (its address without the query or the place in it). -/",
        f"def viewPages : List String := {llist(sorted(set(urlsplit(v).path for v in all_views if not v.startswith('cockpit:'))))}",
        "",
        "/-! The app: what exists there, by kind (read from its files). -/",
        "",
        "def app : List (String × List String) := [",
        ",\n".join(f"  ({lstr(k)}, {llist(sorted(set(v)))})" for k, v in app.items()),
        "]",
        "",
        "/-- The made-up deep-sky objects' levels (registry/worlds.yaml `floor`). -/",
        f"def deepLevels : List (String × String) := {llist(floors, lambda w: '(' + lstr(w[0]) + ', ' + lstr(w[1]) + ')')}",
        "",
        "end UsmModelData",
        "",
    ]
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(lines), encoding="utf-8", newline="\n")
    print(f"{OUT.relative_to(U).as_posix()}: {len(levels)} levels ({len(viewed)} with a view), {len(places)} places, "
          f"{len(model.get('doors', []))} doors, {len(rooms)} rooms, {len(model.get('journeys', []))} journeys, {len(later)} later")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
