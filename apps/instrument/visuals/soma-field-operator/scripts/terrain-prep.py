"""terrain-prep.py: the wireframe terrain's heights (terrain.html; ISS-127, the chats' wireframe-terrain, 20261027_221653:
"3D wireframe of valleys and hills with geological features ... military sci-fi"). The Tectonic Arena Sardona (UNESCO,
the Glarus thrust) cut from the Copernicus DEM GLO-30 (free, with its credit: CREDITS.md), resampled to a grid of about
52 m and written as public/terrain/sardona.bin (uint16 metres, row 0 the north) and sardona.json (the box, the grid, the
labels). The labels are OpenStreetMap's (ODbL; the summits with a height, the Martinsloch, the Tschingelhörner, the
pass, the glacier; never a village), each kept only where the elevation data agrees with it.

    python scripts/terrain-prep.py      # downloads the tile into bld/terrain/ once (42 MB), then cuts it
"""
from __future__ import annotations

import json
import math
import urllib.parse
import urllib.request
from pathlib import Path

import numpy as np
import tifffile

APP = Path(__file__).resolve().parents[1]
U = APP.parents[3]
TILE = U / "bld" / "terrain" / "cop30_N46_E009.tif"
URL = "https://copernicus-dem-30m.s3.amazonaws.com/Copernicus_DSM_COG_10_N46_00_E009_00_DEM/Copernicus_DSM_COG_10_N46_00_E009_00_DEM.tif"
OUT = APP / "public" / "terrain"
# the box: south, north, west, east (degrees); the tile is lat 46..47, lon 9..10, row 0 at 47 N, 3600 x 3600
S, N, W, E = 46.84, 46.96, 9.12, 9.34
COLS, ROWS = 320, 256
OSM = U / "bld" / "terrain" / "osm-labels.json"
OVERPASS = "https://overpass-api.de/api/interpreter"
QUERY = (f'[out:json][timeout:60];(node["natural"="peak"]["name"]["ele"]({S},{W},{N},{E});'
         f'nwr["natural"~"^(arch|arete|saddle|glacier)$"]["name"]({S},{W},{N},{E}););out center tags;')
MAX_PEAKS, SPACING_M = 14, 1100


def main() -> int:
    if not TILE.exists():
        TILE.parent.mkdir(parents=True, exist_ok=True)
        print(f"downloading {URL}")
        urllib.request.urlretrieve(URL, TILE)
    dem = tifffile.imread(TILE).astype(np.float32)
    size = dem.shape[0]
    r0, r1 = (47 - N) * size, (47 - S) * size
    c0, c1 = (W - 9) * dem.shape[1], (E - 9) * dem.shape[1]
    # bilinear resample onto the grid
    rr = np.linspace(r0, r1 - 1, ROWS)
    cc = np.linspace(c0, c1 - 1, COLS)
    ri, ci = np.floor(rr).astype(int), np.floor(cc).astype(int)
    fr, fc = (rr - ri)[:, None], (cc - ci)[None, :]
    a = dem[np.ix_(ri, ci)]; b = dem[np.ix_(ri, ci + 1)]; c = dem[np.ix_(ri + 1, ci)]; d = dem[np.ix_(ri + 1, ci + 1)]
    grid = (a * (1 - fr) * (1 - fc) + b * (1 - fr) * fc + c * fr * (1 - fc) + d * fr * fc)
    grid = np.clip(np.round(grid), 0, 65535).astype("<u2")
    width_m = (E - W) * 111320 * math.cos(math.radians((S + N) / 2))
    height_m = (N - S) * 110570
    if not OSM.exists():
        req = urllib.request.Request(OVERPASS, data=urllib.parse.urlencode({"data": QUERY}).encode(),
                                     headers={"User-Agent": "ITI-Theory-terrain/1.0"})
        OSM.write_bytes(urllib.request.urlopen(req, timeout=90).read())
    elements = json.loads(OSM.read_text(encoding="utf-8"))["elements"]
    at = lambda lat, lon: (lat, lon, (lon - W) / (E - W) * width_m, (N - lat) / (N - S) * height_m)

    def summit(lat: float, lon: float, radius: float = 150) -> float:
        pr, pc = (47 - lat) * size, (lon - 9) * dem.shape[1]
        rr_, rc_ = radius / 110570 * size, radius / (111320 * math.cos(math.radians(lat))) * dem.shape[1]
        win = dem[int(pr - rr_):int(pr + rr_) + 1, int(pc - rc_):int(pc + rc_) + 1]
        return float(win.max()) if win.size else float("nan")

    peaks, features = [], []
    num = lambda s: float("".join(ch for ch in str(s) if ch.isdigit() or ch == ".") or "nan")
    for el in sorted(elements, key=lambda el: -num(el["tags"].get("ele", 0))):
        tags = el["tags"]; c = el.get("center", el)
        lat, lon, x, y = at(c["lat"], c["lon"])
        if tags.get("natural") == "peak":
            ele, top = num(tags.get("ele")), summit(lat, lon)
            if not abs(top - ele) <= 120:
                print(f"  {tags['name']}: OSM {ele:.0f} m, the data {top:.0f} m: not labelled")
                continue
            if len(peaks) >= MAX_PEAKS or any(math.hypot(x - p["x"], y - p["y"]) < SPACING_M for p in peaks):
                continue
            peaks.append({"name": tags["name"], "kind": "peak", "lat": round(lat, 5), "lon": round(lon, 5), "height": round(ele),
                          "x": round(x), "y": round(y)})
        else:
            features.append({"name": tags["name"], "kind": tags["natural"], "lat": round(lat, 5), "lon": round(lon, 5),
                             "height": round(summit(lat, lon, 60)), "x": round(x), "y": round(y)})
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "sardona.bin").write_bytes(grid.tobytes())
    meta = {"name": "Tectonic Arena Sardona", "box": {"south": S, "north": N, "west": W, "east": E},
            "cols": COLS, "rows": ROWS, "width_m": round(width_m), "height_m": round(height_m),
            "min": int(grid.min()), "max": int(grid.max()), "peaks": peaks, "features": features,
            "labels": "© OpenStreetMap contributors (ODbL)",
            "source": "Copernicus DEM GLO-30 (2021 release, via registry.opendata.aws/copernicus-dem)",
            "credit": "Produced using Copernicus WorldDEM-30 © DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH "
                      "2014-2018 provided under COPERNICUS by the European Union and ESA; all rights reserved."}
    (OUT / "sardona.json").write_text(json.dumps(meta, ensure_ascii=False, indent=1), encoding="utf-8", newline="\n")
    print(f"terrain: {COLS}x{ROWS}, {meta['width_m']} x {meta['height_m']} m, {meta['min']}..{meta['max']} m, "
          f"{len(peaks)} peaks, {len(features)} features -> {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
