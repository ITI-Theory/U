"""sky-prep.py: the sky over Glarus (sky.html; ISS-148, the author, 1 Dec: "the sky over Glarus ... generate sky
ourselves"). For each observer in the Tectonic Arena Sardona, the real horizon: the mountains' elevation angle in every
direction out to 60 km, from the Copernicus DEM GLO-30 (four tiles round the arena, downloaded once into bld/terrain/),
with the Earth's curvature and the usual refraction (k = 0.13). And the lit towns within 100 km, by position and
population only (no names: the glow is Walker's law, I = 0.01 P d^-2.5, Walker 1977, PASP 89, 405). Writes
public/terrain/sky.json.

    python scripts/sky-prep.py
"""
from __future__ import annotations

import json
import math
import urllib.request
from pathlib import Path

import numpy as np
import tifffile

APP = Path(__file__).resolve().parents[1]
U = APP.parents[3]
TILES = U / "bld" / "terrain"
OUT = APP / "public" / "terrain" / "sky.json"
URL = "https://copernicus-dem-30m.s3.amazonaws.com/Copernicus_DSM_COG_10_N{lat:02d}_00_E{lon:03d}_00_DEM/Copernicus_DSM_COG_10_N{lat:02d}_00_E{lon:03d}_00_DEM.tif"
R_EARTH, K_REFRACT = 6_371_000.0, 0.13
MAX_KM, STEP_M = 60.0, 50.0

# The observers: two from the arena's OpenStreetMap labels (a pass and a summit), and the arena's lowest ground.
SITES = [("SEGNESPASS", 46.90198, 9.22455), ("PIZ SEGNAS", 46.9079, 9.23969), ("THE VALLEY FLOOR", None, None)]
# The towns within 100 km (lat, lon, population rounded; municipal, the largest city's agglomeration in its place):
# positions and sizes only, never named.
TOWNS = [(47.377, 8.541, 1_000_000), (47.500, 8.724, 117_000), (47.424, 9.377, 76_000), (47.050, 8.309, 82_000),
         (46.853, 9.530, 38_000), (47.166, 8.516, 31_000), (47.227, 8.822, 27_000), (47.040, 9.068, 12_500),
         (47.238, 9.598, 35_000), (47.414, 9.742, 51_000), (47.140, 9.520, 12_000), (47.168, 9.478, 13_000),
         (46.800, 9.836, 11_000), (47.461, 9.045, 24_000), (47.020, 8.650, 15_000), (46.774, 9.205, 4_900),
         (47.123, 9.312, 6_000)]


def tile(lat: int, lon: int) -> tuple[np.ndarray, int, int]:
    path = TILES / f"cop30_N{lat:02d}_E{lon:03d}.tif"
    if not path.exists():
        TILES.mkdir(parents=True, exist_ok=True)
        print(f"downloading {path.name} ...", flush=True)
        urllib.request.urlretrieve(URL.format(lat=lat, lon=lon), path)
    a = tifffile.imread(path).astype(np.float32)
    return a, lat, lon


def main() -> None:
    tiles = {(la, lo): tile(la, lo) for la in (46, 47) for lo in (8, 9)}

    def height(lat: np.ndarray, lon: np.ndarray) -> np.ndarray:
        out = np.full(lat.shape, np.nan, dtype=np.float32)
        for (la, lo), (a, _, _) in tiles.items():
            m = (lat >= la) & (lat < la + 1) & (lon >= lo) & (lon < lo + 1)
            if not m.any():
                continue
            rows, cols = a.shape
            r = np.clip(((la + 1 - lat[m]) * rows).astype(int), 0, rows - 1)   # row 0 at the north edge
            c = np.clip(((lon[m] - lo) * cols).astype(int), 0, cols - 1)
            out[m] = a[r, c]
        return out

    # the valley floor: the lowest ground in the arena's box
    meta = json.loads((APP / "public" / "terrain" / "sardona.json").read_text(encoding="utf-8"))
    b = meta["box"]
    la, lo = np.meshgrid(np.linspace(b["south"], b["north"], 240), np.linspace(b["west"], b["east"], 320), indexing="ij")
    h = height(la, lo)
    i = np.unravel_index(np.nanargmin(h), h.shape)
    sites = [(n, lat if lat else float(la[i]), lon if lon else float(lo[i])) for n, lat, lon in SITES]

    d = np.arange(150.0, MAX_KM * 1000 + STEP_M, STEP_M)   # from 150 m out: the observer's own spot is not a mountain
    out_sites = []
    for name, lat, lon in sites:
        # standing on the highest ground within 60 m, eyes 2 m above it
        g = np.linspace(-60, 60, 9)
        gn, ge = np.meshgrid(g, g)
        near = height(lat + gn.ravel() / 111_320.0, lon + ge.ravel() / (111_320.0 * math.cos(math.radians(lat))))
        h0 = float(np.nanmax(near)) + 2.0
        horizon = []
        for az in range(360):
            a = math.radians(az)
            dn, de = d * math.cos(a), d * math.sin(a)
            plat = lat + dn / 111_320.0
            plon = lon + de / (111_320.0 * math.cos(math.radians(lat)))
            hh = height(plat, plon)
            drop = d * d / (2 * R_EARTH) * (1 - K_REFRACT)
            ang = np.degrees(np.arctan2(np.nan_to_num(hh, nan=-1e4) - drop - h0, d))
            horizon.append(round(float(max(-4.0, ang.max())), 2))   # below level from a summit (the dip)
        # the share of the upper hemisphere's sky the mountains hide
        hid = sum(math.sin(math.radians(max(0.0, x))) for x in horizon) / 360
        out_sites.append({"name": name, "lat": round(lat, 5), "lon": round(lon, 5), "height": round(h0 - 2), "horizon": horizon,
                          "hidden": round(hid, 4)})
        print(f"{name}: {h0 - 2:.0f} m, horizon up to {max(horizon):.1f}°, {hid * 100:.1f}% of the sky hidden", flush=True)

    towns = []
    for tlat, tlon, pop in TOWNS:
        towns.append({"lat": tlat, "lon": tlon, "pop": pop})
    data = {"source": meta["source"], "credit": meta["credit"],
            "walker": "Walker 1977 (PASP 89, 405): the sky's rise over natural at 45 degrees towards a town, I = 0.01 P d^-2.5 (d in km)",
            "sites": out_sites, "towns": towns}
    OUT.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8", newline="\n")
    print(f"sky-prep: {len(out_sites)} sites, {len(towns)} towns -> {OUT.relative_to(APP).as_posix()}")


if __name__ == "__main__":
    main()
