"""se-catalog.py: THE WORLDS as a SpaceEngine catalogue (ISS-148 phase 4; ISS-112: the author's own copy of
SpaceEngine). Writes registry/worlds.yaml's made-up bodies as SpaceEngine scripts, in the format its manual gives
(spaceengine.org/manual/making-addons/creating-a-star and creating-a-planet, read 1 Dec 2026):

    bld/spaceengine/addons/catalogs/stars/TTheoryWorlds.sc    the stars (Star, StarBarycenter): RA h, Dec °, Dist pc
    bld/spaceengine/addons/catalogs/planets/TTheoryWorlds.sc  T-0's bodies (Planet, Moon, Asteroid, Comet: Mass in
                                                              Earth masses, Radius km, Orbit in AU and years) and the
                                                              binary's two stars round their barycentre

Copy bld/spaceengine/addons/ over SpaceEngine's addons/ folder and restart it; then F3 and a name (T-2, D-7 ...). The
positions in the sky are made up (ours), as everything here is; the parameters not given SpaceEngine generates. Not
exported: the clusters, nebulae and galaxies (d8 to d18): the manual's pages for them were not found, so their format
is not written from a guess. Two guesses remain, named: the gas giant's band colours as colorLayer0-7 (the spec's
names) and the rings' radii in km; SpaceEngine generates what it does not read.

    python scripts/se-catalog.py
"""
from __future__ import annotations

import math
from pathlib import Path

import yaml

APP = Path(__file__).resolve().parents[1]
U = APP.parents[3]
OUT = U / "bld" / "spaceengine" / "addons" / "catalogs"
WORLDS = U / "registry" / "worlds.yaml"

# Made-up places in the sky (RA hours, Dec degrees, distance parsecs): ours, none a real star's.
PLACES = {"t0": ("03 47 12", "+71 18 00", 41.7), "d1": ("05 12 40", "+38 02 10", 640.0), "d2": ("11 03 55", "+12 44 31", 6.9),
          "d3": ("16 21 08", "-08 15 47", 180.0), "d4": ("20 41 30", "+44 09 12", 22.5), "d5": ("01 58 02", "+05 31 18", 31.0),
          "d6": ("08 35 21", "-45 10 59", 410.0), "d7": ("19 02 44", "+33 50 06", 1900.0)}
KIND = {"Planet": "Planet", "Moon": "Moon", "Asteroid": "Asteroid", "Comet": "Comet"}


def colour(c, a=0.0):
    return f"({c[0]:.3f}, {c[1]:.3f}, {c[2]:.3f}, {a:.3f})"


def block(tag: str, name: str, lines: list[str]) -> str:
    return f'{tag} "{name}"\n{{\n' + "".join(f"    {x}\n" for x in lines) + "}\n"


def sub(tag: str, lines: list[str]) -> list[str]:
    return [tag, "{"] + [f"    {x}" for x in lines] + ["}"]


def orbit(o: dict) -> list[str]:
    keys = ["SemiMajorAxis", "Period", "Eccentricity", "Inclination", "AscendingNode", "ArgOfPericenter", "MeanAnomaly"]
    return sub("Orbit", ['RefPlane        "Ecliptic"'] + [f"{k:<16}{o[k]}" for k in keys if k in o])


def body(w: dict) -> str:
    kind = KIND[w["kind"]]
    cls = "Asteroid" if w["kind"] == "Asteroid" else w["class"]
    lines = [f'ParentBody      "{w["ParentBody"]}"', f'Class           "{cls}"', f"Radius          {w['radius_km']}"]
    if "mass_earth" in w:
        lines.append(f"Mass            {w['mass_earth']}")
    for k in ("RotationPeriod", "Obliquity"):
        if k in w:
            lines.append(f"{k:<16}{w[k]}")
    s = w.get("surface") or {}
    surf = []
    for k, v in s.items():
        if k.startswith("color"):
            if k == "colorMare" or k == "colorIce":
                continue   # ours, not SpaceEngine's
            surf.append(f"{k:<16}{colour(v)}")
        elif k == "Randomize":
            surf.append(f"Randomize       ({(v % 997) / 997 * 2 - 1:.3f}, {(v % 991) / 991 * 2 - 1:.3f}, {(v % 983) / 983 * 2 - 1:.3f})")
        elif k in ("lumpMagn",):
            continue
        else:
            surf.append(f"{k:<16}{v}")
    if surf:
        lines += sub("Surface", surf)
    if "clouds" in w:
        c = w["clouds"]
        # the spec's cloud speed is km/s; SpaceEngine's example planet has Velocity 117 for Earth-like winds: km/h
        lines += sub("Clouds", [f"Height          {c['Height']}", f"Velocity        {c['Velocity'] * 3600:.1f}",
                                f"Coverage        {c['Coverage']}", f"mainFreq        {c['mainFreq']}"])
    if "atmosphere" in w:
        lines += sub("Atmosphere", ['Model           "Earth"', f"Height          {w['atmosphere']['Height']}"])
    elif w["kind"] in ("Moon", "Asteroid"):
        lines.append("NoAtmosphere    true")
    if "rings" in w:
        r = w["rings"]
        lines += sub("Rings", [f"InnerRadius     {r['InnerRadius'] * w['radius_km']:.0f}", f"OuterRadius     {r['OuterRadius'] * w['radius_km']:.0f}"])
    else:
        lines.append("NoRings         true")
    if w["kind"] != "Comet":
        lines.append("NoCometTail     true")
    lines.append("NoLife          true")
    lines += orbit(w["orbit"])
    return block(kind, w["name"], lines)


def star_lines(s: dict) -> list[str]:
    out = [f'Class           "{s["class"].replace(" ", "")}"']
    for k, sk in (("Teff", "Teff"), ("MassSol", "MassSol"), ("RadSol", "RadSol"), ("Luminosity", "Lum")):
        if k in s:
            out.append(f"{sk:<16}{s[k]}")
    return out


def main() -> int:
    worlds = yaml.safe_load(WORLDS.read_text(encoding="utf-8"))["worlds"]
    by = {w["id"]: w for w in worlds}
    head = "// THE WORLDS (the Soma Machine, ISS-148): made-up bodies from registry/worlds.yaml, written by\n" \
           "// apps/instrument/visuals/soma-field-operator/scripts/se-catalog.py. None is a real object; the places are made up.\n\n"
    stars, planets = [head], [head]
    # T-0 and the deep sky's stars, solitary; the binary as a barycentre whose two stars are in the planets file
    for wid in ("t0", "d1", "d2", "d3", "d5", "d6", "d7"):
        w = by[wid]
        ra, dec, dist = PLACES[wid]
        lines = [f"RA              {ra}", f"Dec             {dec}", f"Dist            {dist}"]
        if w["kind"] == "NeutronStar":
            lines += ['Class           "Q"', f"MassSol         {w['MassSol']}", f"RadSol          {w['radius_km'] / 696000:.8f}"]
        elif w["kind"] == "BlackHole":
            lines += ['Class           "X"', f"MassSol         {w['MassSol']}"]
        else:
            lines += star_lines(w)
        if wid == "t0":
            lines.append("NoPlanets       true   // only its made-up bodies (the planets file)")
        stars.append(block("Star", w["name"], lines))
    d4 = by["d4"]
    ra, dec, dist = PLACES["d4"]
    stars.append(block("StarBarycenter", d4["name"], [f"RA              {ra}", f"Dec             {dec}", f"Dist            {dist}"]))
    (a, b), sep = d4["components"], d4["separation_AU"]
    M = a["MassSol"] + b["MassSol"]
    P = math.sqrt(sep ** 3 / M)
    for comp, other, letter, arg in ((a, b, "A", 0), (b, a, "B", 180)):
        planets.append(block("Star", f"{d4['name']} {letter}", [f'ParentBody      "{d4["name"]}"'] + star_lines(comp)
                             + orbit({"SemiMajorAxis": round(sep * other["MassSol"] / M, 4), "Period": round(P, 3), "Eccentricity": 0,
                                      "ArgOfPericenter": arg})))
    # T-0's bodies, the planets before their moons
    order = [w for w in worlds if w.get("ParentBody") == "T-0"] + [w for w in worlds if w.get("ParentBody") not in (None, "T-0")]
    for w in order:
        planets.append(body(w))
    for name, parts in (("stars", stars), ("planets", planets)):
        path = OUT / name / "TTheoryWorlds.sc"
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text("\n".join(parts), encoding="utf-8", newline="\r\n")   # SpaceEngine is a Windows program
    text = "".join(stars + planets)
    assert text.count("{") == text.count("}"), "unbalanced braces"
    print(f"se-catalog: {len(stars) - 1} stars and barycentres, {len(planets) - 1} bodies -> {OUT.relative_to(U).as_posix()}/")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
