"""wm_linux.py (ISS-143): the TILING renderer on Linux, for the Linux mini PC. The same layout tree as on Windows
(layout-tree.js), handed to the tiling manager that is running:

  * i3: natively tiled. The tree becomes i3's own layout (append_layout JSON: splith/splitv containers with their
    percents, each leaf a placeholder that swallows its window by title, `USM · <tile>` or the app's), so i3 does
    the splitting and keeps tiling afterwards;
  * sway, Hyprland: no append_layout, so each window is placed where its tile is (floating, exact pixels);
  * anything else: the plan only (dry).

Pure functions first (tested on any OS by scripts/wm-check.mjs): parse, local_leaves, i3_layout, place_commands.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import tempfile
import time

NAME = re.compile(r"[a-z0-9][a-z0-9:-]*")
DEVICE = re.compile(r"@([a-z0-9][a-z0-9-]{0,23})")


def parse(text: str) -> dict:
    """The tree string as layout-tree.js parses it: {split, kids, w} or {view, inside?, device?, w}."""
    s = re.sub(r"\s+", "", str(text))
    i = 0

    def fail(what: str):
        raise ValueError(f"layout: {what} at {i} in {s!r}")

    def weight() -> float:
        nonlocal i
        if i >= len(s) or s[i] != "*":
            return 1.0
        m = re.match(r"\d+(\.\d+)?", s[i + 1:])
        if not m or float(m.group(0)) <= 0:
            fail("a positive weight after *")
        i += 1 + len(m.group(0))
        return float(m.group(0))

    def node() -> dict:
        nonlocal i
        m = NAME.match(s, i)
        if not m:
            fail("a view or h( or v(")
        if m.group(0) in ("h", "v") and s[i + 1:i + 2] == "(":
            split, kids = m.group(0), []
            i += 2
            while True:
                kid = node()
                kid["w"] = weight()
                kids.append(kid)
                if s[i:i + 1] == ",":
                    i += 1
                    continue
                if s[i:i + 1] == ")":
                    i += 1
                    break
                fail(", or )")
            return {"split": split, "kids": kids}
        i = m.end()
        leaf = {"view": m.group(0)}
        if s[i:i + 1] == "{":
            i += 1
            leaf["inside"] = node()
            leaf["inside"]["w"] = weight()
            if s[i:i + 1] != "}":
                fail("}")
            i += 1
        d = DEVICE.match(s, i)
        if d:
            i = d.end()
            leaf["device"] = d.group(1)
        return leaf

    root = node()
    root["w"] = weight()
    if i != len(s):
        fail("the end")
    return root


def local_leaves(tree: dict) -> list[dict]:
    """The leaves this machine shows, in order (a leaf on another device goes through the relay)."""
    if "view" in tree:
        return [] if tree.get("device") else [tree]
    return [x for k in tree["kids"] for x in local_leaves(k)]


def _prune(tree: dict) -> dict | None:
    """The tree without other devices' leaves (a split left with one child becomes that child)."""
    if "view" in tree:
        return None if tree.get("device") else tree
    kids = [k for k in (_prune(k) for k in tree["kids"]) if k]
    if not kids:
        return None
    if len(kids) == 1:
        return {**kids[0], "w": tree.get("w", 1.0)}
    return {**tree, "kids": kids}


def i3_layout(tree: dict, swallow: list[dict]) -> dict:
    """i3's append_layout container for the tree; `swallow` gives each local leaf, in order, its criteria
    ({"title": "^USM · cockpit$"})."""
    pruned = _prune(tree)
    if pruned is None:
        raise ValueError("no leaf on this machine")
    it = iter(swallow)

    def con(node: dict, percent: float | None) -> dict:
        out: dict = {"type": "con"}
        if percent is not None:
            out["percent"] = round(percent, 4)
        if "view" in node:
            crit = next(it)
            return {**out, "name": crit.get("title", node["view"]), "swallows": [crit]}
        total = sum(k.get("w", 1.0) for k in node["kids"])
        out["layout"] = "splith" if node["split"] == "h" else "splitv"
        out["nodes"] = [con(k, k.get("w", 1.0) / total) for k in node["kids"]]
        return out

    return con(pruned, None)


def place_commands(wm: str, title: str, r: dict) -> list[str]:
    """The commands that place one window (`title` a regex) at r = {x, y, w, h} in pixels (sway or Hyprland)."""
    x, y, w, h = (int(round(r[k])) for k in ("x", "y", "w", "h"))
    if wm == "sway":
        crit = '[title="' + title.replace('"', '\\"') + '"]'
        return [f"{crit} floating enable, move position {x} px {y} px, resize set {w} px {h} px"]
    if wm == "hyprland":
        sel = f"title:{title}"
        return [f"dispatch setfloating {sel}", f"dispatch resizewindowpixel exact {w} {h},{sel}",
                f"dispatch movewindowpixel exact {x} {y},{sel}"]
    raise ValueError(f"no placement for {wm!r}")


def detect() -> str | None:
    if os.environ.get("HYPRLAND_INSTANCE_SIGNATURE"):
        return "hyprland"
    if os.environ.get("SWAYSOCK"):
        return "sway"
    if os.environ.get("I3SOCK") or shutil.which("i3-msg") and subprocess.run(["i3-msg", "-t", "get_version"], capture_output=True).returncode == 0:
        return "i3"
    return None


def _area(wm: str) -> dict:
    """The focused output's rectangle, in pixels."""
    if wm == "hyprland":
        mons = json.loads(subprocess.run(["hyprctl", "monitors", "-j"], capture_output=True, text=True).stdout or "[]")
        m = next((m for m in mons if m.get("focused")), mons[0] if mons else None)
        return {"x": m["x"], "y": m["y"], "w": m["width"], "h": m["height"]} if m else {"x": 0, "y": 0, "w": 1920, "h": 1080}
    outs = json.loads(subprocess.run(["swaymsg" if wm == "sway" else "i3-msg", "-t", "get_outputs"], capture_output=True, text=True).stdout or "[]")
    o = next((o for o in outs if o.get("focused") or o.get("active")), None)
    r = (o or {}).get("rect") or {"x": 0, "y": 0, "width": 1920, "height": 1080}
    return {"x": r["x"], "y": r["y"], "w": r["width"], "h": r["height"]}


def arrange(tiles: list[dict], tree_text: str | None, titles: dict[str, str], launch_cmds: dict[str, list[str]],
            dry: bool = False, wm: str | None = None, area: dict | None = None) -> dict:
    """Lay the tiles out with the running manager. `titles` maps a tile id to its window's title regex,
    `launch_cmds` a tile id to the command that opens it (when it is not open)."""
    wm = wm or detect()
    local = [t for t in tiles if not t.get("device")]
    if wm == "i3":
        if not tree_text:
            raise ValueError("i3 lays out the tree: send it (`tree`)")
        layout = i3_layout(parse(tree_text), [{"title": titles[t["id"]]} for t in local])
        if dry:
            return {"wm": wm, "layout": layout}
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf-8") as f:
            json.dump(layout, f)
        subprocess.run(["i3-msg", f"append_layout {f.name}"], capture_output=True)
        for t in local:
            if t["id"] in launch_cmds:
                subprocess.Popen(launch_cmds[t["id"]])
        return {"wm": wm, "placed": [t["id"] for t in local], "started": list(launch_cmds)}
    if wm in ("sway", "hyprland"):
        a = area or _area(wm)
        cmds = [c for t in local for c in place_commands(wm, titles[t["id"]], {
            "x": a["x"] + t["x"] * a["w"], "y": a["y"] + t["y"] * a["h"], "w": t["w"] * a["w"], "h": t["h"] * a["h"]})]
        if dry:
            return {"wm": wm, "commands": cmds}
        for t in local:
            if t["id"] in launch_cmds:
                subprocess.Popen(launch_cmds[t["id"]])
        time.sleep(2.0 if launch_cmds else 0)
        if wm == "sway":
            for c in cmds:
                subprocess.run(["swaymsg", c], capture_output=True)
        else:
            subprocess.run(["hyprctl", "--batch", " ; ".join(cmds)], capture_output=True)
        return {"wm": wm, "placed": [t["id"] for t in local], "started": list(launch_cmds)}
    return {"wm": None, "notes": ["no i3, sway or Hyprland running: nothing placed"], "placed": []}
