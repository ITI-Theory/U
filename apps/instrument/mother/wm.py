"""wm.py (ISS-143): the TILING renderer. The layout tree's tiles (layout-tree.js, as fractions of a monitor)
become real windows on this machine, placed with Win32 (no tiling manager to install): a Soma Machine view
opens as a browser app window titled `USM · <tile>`, an outside app (Ableton Live, OBS, ...) as itself; a
window already open is found by its title and moved, not opened twice.

Only what the bridge allows: views from a local address (127.0.0.1 or localhost), outside apps from the list
below (or `apps` in mother.local.json: {"ableton": {"exe": "...", "title": "Ableton Live"}}), nothing else.

On Linux the same request goes to wm_linux.py: i3 tiles the tree itself, sway and Hyprland have each window placed.

    python wm.py monitors                  the monitors' work areas
    python wm.py plan '<tiles json>'       where each tile would go, nothing opened or moved
"""
from __future__ import annotations

import ctypes
import glob
import json
import os
import re
import shutil
import subprocess
import sys
import time
from ctypes import wintypes
from pathlib import Path

HERE = Path(__file__).resolve().parent
LOCAL_URL = re.compile(r"^http://(127\.0\.0\.1|localhost)(:\d+)?/")
SAFE_ID = re.compile(r"^[\w:-]{1,40}$")


def _first(*patterns: str) -> str | None:
    for p in patterns:
        hits = sorted(glob.glob(os.path.expandvars(p)))
        if hits:
            return hits[-1]
    return None


def apps() -> dict[str, dict]:
    """The outside apps a tile may name: how to start each and how to know its window (a title regex)."""
    known = {
        "ableton": {"exe": _first(r"C:\ProgramData\Ableton\Live*\Program\Ableton Live*.exe"), "title": r"Ableton Live"},
        "obs": {"exe": _first(r"C:\Program Files\obs-studio\bin\64bit\obs64.exe"), "title": r"^OBS "},
        "spaceengine": {"exe": _first(r"C:\Program Files*\Steam\steamapps\common\SpaceEngine\system\SpaceEngine.exe",
                                      r"C:\SpaceEngine\system\SpaceEngine.exe"), "title": r"SpaceEngine"},
        # a tile's inside (`app:nvim{v(chat,ideas)}`) starts Neovim laid out so (usc.nvim :UscLayout)
        "nvim": {"exe": shutil.which("neovide"), "title": r"Neovide|nvim", "inside": ["--", "-c", "UscLayout {inside}"]},
    }
    try:
        local = json.loads((HERE / "mother.local.json").read_text(encoding="utf-8-sig")).get("apps") or {}
    except (OSError, ValueError):
        local = {}
    for name, cfg in local.items():
        if isinstance(cfg, dict):
            known[name] = {**known.get(name, {}), **{k: v for k, v in cfg.items() if k in ("exe", "title", "args", "inside")}}
    return known


# a tile's inside: the layout language only (layout-tree.js), so it is safe as one argument
INSIDE = re.compile(r"^[a-z0-9:(),*.{}@-]{1,200}$")


def launch_command(cfg: dict, t: dict) -> list[str]:
    """How the bridge starts an outside app's tile: its exe and args, and its inside if it reads one."""
    cmd = [cfg["exe"], *cfg.get("args", [])]
    inside = t.get("inside")
    if inside and cfg.get("inside"):
        cmd += [a.replace("{inside}", inside) for a in cfg["inside"]]
    return cmd


def browser() -> str | None:
    if sys.platform != "win32":
        return next((shutil.which(b) for b in ("chromium", "chromium-browser", "google-chrome", "microsoft-edge") if shutil.which(b)), None)
    return _first(r"C:\Program Files\Google\Chrome\Application\chrome.exe",
                  r"C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
                  r"%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe",
                  r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe")


# --- Win32 -----------------------------------------------------------------------------------------------

user32 = ctypes.WinDLL("user32", use_last_error=True) if sys.platform == "win32" else None
dwmapi = ctypes.WinDLL("dwmapi") if sys.platform == "win32" else None

if user32:
    # handles are pointer-sized: declare them, or ctypes squeezes them into 32-bit ints
    for name, args, res in [
        ("SetWindowPos", [wintypes.HWND, wintypes.HWND, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_int, wintypes.UINT], wintypes.BOOL),
        ("ShowWindow", [wintypes.HWND, ctypes.c_int], wintypes.BOOL),
        ("GetWindowRect", [wintypes.HWND, ctypes.POINTER(wintypes.RECT)], wintypes.BOOL),
        ("IsWindowVisible", [wintypes.HWND], wintypes.BOOL),
        ("GetWindowTextLengthW", [wintypes.HWND], ctypes.c_int),
        ("GetWindowTextW", [wintypes.HWND, wintypes.LPWSTR, ctypes.c_int], ctypes.c_int),
        ("GetMonitorInfoW", [wintypes.HMONITOR, ctypes.c_void_p], wintypes.BOOL),
        ("MonitorFromPoint", [wintypes.POINT, wintypes.DWORD], wintypes.HMONITOR),
    ]:
        fn = getattr(user32, name)
        fn.argtypes, fn.restype = args, res
    dwmapi.DwmGetWindowAttribute.argtypes = [wintypes.HWND, wintypes.DWORD, ctypes.c_void_p, wintypes.DWORD]
    dwmapi.DwmGetWindowAttribute.restype = ctypes.c_long


class MONITORINFO(ctypes.Structure):
    _fields_ = [("cbSize", wintypes.DWORD), ("rcMonitor", wintypes.RECT), ("rcWork", wintypes.RECT), ("dwFlags", wintypes.DWORD)]


def _dpi_aware() -> None:
    # physical pixels on every monitor (PER_MONITOR_AWARE_V2), for this thread only
    try:
        user32.SetThreadDpiAwarenessContext(ctypes.c_void_p(-4))
    except (AttributeError, OSError):
        pass


def _work(hmon) -> dict:
    info = MONITORINFO()
    info.cbSize = ctypes.sizeof(MONITORINFO)
    user32.GetMonitorInfoW(hmon, ctypes.byref(info))
    r = info.rcWork
    return {"x": r.left, "y": r.top, "w": r.right - r.left, "h": r.bottom - r.top, "primary": bool(info.dwFlags & 1)}


def monitors() -> list[dict]:
    _dpi_aware()
    out: list[dict] = []
    proc = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HMONITOR, wintypes.HDC, ctypes.POINTER(wintypes.RECT), wintypes.LPARAM)
    user32.EnumDisplayMonitors(None, None, proc(lambda h, _dc, _r, _l: out.append(_work(h)) or True), 0)
    return out


def monitor_at(x: int, y: int) -> dict:
    _dpi_aware()
    return _work(user32.MonitorFromPoint(wintypes.POINT(int(x), int(y)), 2))  # 2: the nearest


def windows() -> list[tuple[int, str]]:
    out: list[tuple[int, str]] = []

    def each(hwnd, _l):
        if user32.IsWindowVisible(hwnd):
            n = user32.GetWindowTextLengthW(hwnd)
            if n:
                buf = ctypes.create_unicode_buffer(n + 1)
                user32.GetWindowTextW(hwnd, buf, n + 1)
                out.append((hwnd, buf.value))
        return True

    proc = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)
    user32.EnumWindows(proc(each), 0)
    return out


def find(title: str) -> int | None:
    rx = re.compile(title)
    return next((h for h, t in windows() if rx.search(t)), None)


def frame_margins(hwnd: int) -> tuple[int, int, int, int]:
    """The invisible resize borders Windows 10/11 add around a window: the gap between its rectangle and
    what is drawn (DWM's extended frame bounds), so tiles meet edge to edge."""
    outer, drawn = wintypes.RECT(), wintypes.RECT()
    user32.GetWindowRect(hwnd, ctypes.byref(outer))
    if dwmapi.DwmGetWindowAttribute(hwnd, 9, ctypes.byref(drawn), ctypes.sizeof(drawn)) != 0:
        return 0, 0, 0, 0
    return drawn.left - outer.left, drawn.top - outer.top, outer.right - drawn.right, outer.bottom - drawn.bottom


def place(hwnd: int, r: dict) -> None:
    _dpi_aware()
    user32.ShowWindow(hwnd, 9)  # SW_RESTORE: out of maximised or minimised
    ml, mt, mr, mb = frame_margins(hwnd)
    user32.SetWindowPos(hwnd, None, r["x"] - ml, r["y"] - mt, r["w"] + ml + mr, r["h"] + mt + mb, 0x0014)  # NOZORDER|NOACTIVATE


def drawn_rect(hwnd: int) -> dict:
    _dpi_aware()
    d = wintypes.RECT()
    if dwmapi.DwmGetWindowAttribute(hwnd, 9, ctypes.byref(d), ctypes.sizeof(d)) != 0:
        user32.GetWindowRect(hwnd, ctypes.byref(d))
    return {"x": d.left, "y": d.top, "w": d.right - d.left, "h": d.bottom - d.top}


# --- the layout ------------------------------------------------------------------------------------------

def plan(tiles: list[dict], area: dict) -> list[dict]:
    """Each tile's rectangle in pixels on the monitor's work area; edges rounded once so tiles meet."""
    out = []
    for t in tiles:
        if not SAFE_ID.match(str(t.get("id", ""))):
            raise ValueError(f"a tile id: {t.get('id')!r}")
        x0 = area["x"] + round(float(t["x"]) * area["w"])
        y0 = area["y"] + round(float(t["y"]) * area["h"])
        x1 = area["x"] + round((float(t["x"]) + float(t["w"])) * area["w"])
        y1 = area["y"] + round((float(t["y"]) + float(t["h"])) * area["h"])
        out.append({"id": t["id"], "x": x0, "y": y0, "w": x1 - x0, "h": y1 - y0})
    return out


def title_of(t: dict, known: dict) -> str:
    if t.get("app"):
        return known[t["app"]]["title"]
    return "^" + re.escape(f"USM · {t['id']}") + r"(?:$|\s)"


TREE = re.compile(r"^[a-z0-9:(),*.{}@-]{1,400}$")


def arrange(tiles: list[dict], point: dict | None = None, monitor: int | None = None,
            launch: bool = True, wait: float = 20.0, dry: bool = False, tree: str | None = None) -> dict:
    known = apps()
    if tree is not None and not TREE.match(str(tree)):
        raise ValueError(f"a tree in the layout language only: {tree!r}")
    for t in tiles:
        if t.get("app"):
            if t["app"] not in known:
                raise ValueError(f"not an app this bridge starts: {t['app']!r}")
        elif not LOCAL_URL.match(str(t.get("url") or "")):
            raise ValueError(f"a view from a local address only: {t.get('url')!r}")
        if t.get("inside") is not None and not INSIDE.match(str(t["inside"])):
            raise ValueError(f"an inside is a layout tree: {t['inside']!r}")
    if sys.platform.startswith("linux"):
        # the Linux mini PC: i3 tiles the tree itself, sway and Hyprland place each window (wm_linux.py)
        import wm_linux
        exe = browser()
        titles = {t["id"]: title_of(t, known) for t in tiles}
        cmds = {}
        for t in tiles:
            if not launch or t.get("device"):
                continue
            if t.get("app") and known[t["app"]].get("exe"):
                cmds[t["id"]] = launch_command(known[t["app"]], t)
            elif not t.get("app") and exe:
                cmds[t["id"]] = [exe, f"--app={t['url']}", "--new-window"]
        return wm_linux.arrange(tiles, tree, titles, cmds, dry=dry)
    if monitor is not None:
        area = monitors()[int(monitor)]
    elif point:
        area = monitor_at(point.get("x", 0), point.get("y", 0))
    else:
        area = next(m for m in monitors() if m["primary"])
    rects = {r["id"]: r for r in plan(tiles, area)}
    if dry:
        commands = {t["id"]: launch_command(known[t["app"]], t) for t in tiles if t.get("app") and known[t["app"]].get("exe")}
        return {"monitor": area, "plan": list(rects.values()), "commands": commands}
    started, notes = [], []
    if launch:
        exe = browser()
        for t in tiles:
            if find(title_of(t, known)):
                continue
            if t.get("app"):
                cfg = known[t["app"]]
                if not cfg.get("exe"):
                    notes.append(f"{t['app']}: not installed here (set apps.{t['app']}.exe in mother.local.json)")
                    continue
                subprocess.Popen(launch_command(cfg, t), cwd=str(Path(cfg["exe"]).parent))
            elif exe:
                subprocess.Popen([exe, f"--app={t['url']}", "--new-window"])
            else:
                notes.append("no Chrome or Edge found")
                continue
            started.append(t["id"])
    placed, missing = [], []
    deadline = time.monotonic() + (wait if started else 0)
    todo = list(tiles)
    while True:
        for t in list(todo):
            h = find(title_of(t, known))
            if h:
                place(h, rects[t["id"]])
                placed.append(t["id"])
                todo.remove(t)
        if not todo or time.monotonic() >= deadline:
            break
        time.sleep(0.5)
    missing = [t["id"] for t in todo]
    # a window that was still drawing itself may have moved: place once more
    for t in tiles:
        if t["id"] in placed:
            h = find(title_of(t, known))
            if h:
                place(h, rects[t["id"]])
    return {"monitor": area, "placed": placed, "started": started, "missing": missing, "notes": notes}


def main(argv: list[str]) -> int:
    if argv[:1] == ["monitors"]:
        print(json.dumps(monitors(), indent=1))
        return 0
    if argv[:1] == ["plan"] and len(argv) == 2:
        print(json.dumps(arrange(json.loads(argv[1]), dry=True), indent=1))
        return 0
    print(__doc__)
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
