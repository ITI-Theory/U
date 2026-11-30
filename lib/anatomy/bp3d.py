"""bp3d.py: the body's real shapes from BodyParts3D (ISS-146), for the Soma Machine.

BodyParts3D, © The Database Center for Life Science licensed under CC Attribution 4.0 International (release 4.0,
PART-OF tree, polygon reduction 99%; https://dbarchive.biosciencedbc.jp/en/bodyparts3d/, the licence checked 30 Nov
2026 at lic.html, updated 2025-02-27). Only the DBCLS archive's files are used: not Z-Anatomy's or other mirrors'
derivatives (CC BY-SA). The raw download stays in bld/anatomy/bp3d (not committed).

What it does: picks the organs the app uses (SELECT), merges each one's element meshes, turns BodyParts3D's
millimetres into the voyage's frame (voyage-body.js: metres, y up from the soles, x to the body's left, z forward;
the axes found from the data itself: the brain is up, the left kidney is left, the heart is forward of the spine),
and writes one GLB (positions and indices; each mesh named, its FMA id and group in `extras`) and a manifest.

    python lib/anatomy/bp3d.py            # -> bld/anatomy/body-raw.glb, and public/anatomy/body.json, ATTRIBUTION.txt
    make anatomy                          # then welded, simplified (8%), quantized and meshopt-compressed (gltf-transform)
                                          # -> apps/instrument/visuals/soma-field-operator/public/anatomy/body.glb
"""
from __future__ import annotations

import json
import struct
import sys
import urllib.request
import zipfile
from datetime import date
from pathlib import Path

U = Path(__file__).resolve().parents[2]
RAW = U / "bld" / "anatomy" / "bp3d"
OUT = U / "apps" / "instrument" / "visuals" / "soma-field-operator" / "public" / "anatomy"
BASE = "https://dbarchive.biosciencedbc.jp/data/bodyparts3d/LATEST/"
FILES = ["partof_BP3D_4.0_obj_99.zip", "partof_element_parts.txt", "partof_parts_list_e.txt", "README_e.html"]
CREDIT = "BodyParts3D, © The Database Center for Life Science licensed under CC Attribution 4.0 International"

# (FMA id, our name, group): what the app draws
SELECT = [
    ("FMA7163", "skin", "body"),
    ("FMA23881", "skeleton", "skeleton"),
    ("FMA7088", "heart", "organ"), ("FMA7309", "right lung", "organ"), ("FMA7310", "left lung", "organ"),
    ("FMA7197", "liver", "organ"), ("FMA7148", "stomach", "organ"), ("FMA7200", "small intestine", "organ"),
    ("FMA7201", "large intestine", "organ"), ("FMA7204", "right kidney", "organ"), ("FMA7205", "left kidney", "organ"),
    ("FMA15900", "urinary bladder", "organ"),
    ("FMA50801", "brain", "brain"), ("FMA67944", "cerebellum", "brain"), ("FMA79876", "brainstem", "brain"),
    ("FMA7647", "spinal cord", "brain"),
    ("FMA72665", "right postcentral gyrus", "brain"), ("FMA72666", "left postcentral gyrus", "brain"),
    ("FMA72661", "right precentral gyrus", "brain"), ("FMA72662", "left precentral gyrus", "brain"),
    ("FMA72713", "right hippocampus", "brain"), ("FMA72714", "left hippocampus", "brain"),
    ("FMA3734", "aorta", "vessel"), ("FMA3941", "right common carotid artery", "vessel"),
    ("FMA4058", "left common carotid artery", "vessel"), ("FMA70249", "right femoral artery", "vessel"),
    ("FMA70250", "left femoral artery", "vessel"),
    ("FMA24474", "right femur", "bone"), ("FMA24475", "left femur", "bone"), ("FMA24477", "right tibia", "bone"),
    ("FMA24478", "left tibia", "bone"),
]


def fetch() -> None:
    RAW.mkdir(parents=True, exist_ok=True)
    for f in FILES:
        if not (RAW / f).exists():
            print(f"downloading {f}")
            urllib.request.urlretrieve(BASE + f, RAW / f)


def elements() -> dict[str, list[str]]:
    out: dict[str, list[str]] = {}
    for line in (RAW / "partof_element_parts.txt").read_text(encoding="utf-8").splitlines()[1:]:
        parts = line.split("\t")
        if len(parts) >= 3:
            out.setdefault(parts[0], []).append(parts[2].strip())
    return out


def read_obj(text: str) -> tuple[list[tuple[float, float, float]], list[tuple[int, int, int]]]:
    vs, fs = [], []
    for line in text.splitlines():
        if line.startswith("v "):
            _, x, y, z = line.split()[:4]
            vs.append((float(x), float(y), float(z)))
        elif line.startswith("f "):
            idx = [int(p.split("/")[0]) - 1 for p in line.split()[1:]]
            for k in range(1, len(idx) - 1):
                fs.append((idx[0], idx[k], idx[k + 1]))
    return vs, fs


def centroid(vs):
    n = len(vs) or 1
    return tuple(sum(v[k] for v in vs) / n for k in range(3))


def main() -> int:
    fetch()
    elems = elements()
    zf = zipfile.ZipFile(RAW / "partof_BP3D_4.0_obj_99.zip")
    by_stem = {Path(n).stem: n for n in zf.namelist() if n.lower().endswith(".obj")}
    meshes = []
    for fma, name, group in SELECT:
        vs, fs = [], []
        for e in elems.get(fma, []):
            if e not in by_stem:
                continue
            v, f = read_obj(zf.read(by_stem[e]).decode("utf-8", "replace"))
            off = len(vs)
            vs += v
            fs += [(a + off, b + off, c + off) for a, b, c in f]
        if not vs:
            print(f"  {name}: no elements found ({fma})")
            continue
        meshes.append({"fma": fma, "name": name, "group": group, "v": vs, "f": fs})
        print(f"  {name}: {len(vs)} vertices, {len(fs)} triangles")

    # the axes, from the data: up towards the brain, left towards the left kidney, forward from the spine to the heart
    get = lambda n: next(m for m in meshes if m["name"] == n)
    skin = get("skin")["v"]
    lo = [min(v[k] for v in skin) for k in range(3)]
    hi = [max(v[k] for v in skin) for k in range(3)]
    c_brain, c_skin = centroid(get("brain")["v"]), centroid(skin)
    up = max(range(3), key=lambda k: hi[k] - lo[k])
    up_sign = 1 if c_brain[up] > c_skin[up] else -1
    c_l, c_r = centroid(get("left kidney")["v"]), centroid(get("right kidney")["v"])
    left = max((k for k in range(3) if k != up), key=lambda k: abs(c_l[k] - c_r[k]))
    left_sign = 1 if c_l[left] > c_r[left] else -1
    fwd = 3 - up - left
    c_heart, c_spine = centroid(get("heart")["v"]), centroid(get("spinal cord")["v"])
    fwd_sign = 1 if c_heart[fwd] > c_spine[fwd] else -1
    sole = lo[up] if up_sign == 1 else hi[up]
    mid_l, mid_f = c_skin[left], c_skin[fwd]

    def tr(v):
        return ((v[left] - mid_l) * left_sign / 1000, (v[up] - sole) * up_sign / 1000, (v[fwd] - mid_f) * fwd_sign / 1000)

    # the GLB: one buffer, a mesh per organ
    blob = bytearray()
    accessors, views, gmeshes, nodes = [], [], [], []

    def add_view(data: bytes, target: int) -> int:
        while len(blob) % 4:
            blob.append(0)
        views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": len(data), "target": target})
        blob.extend(data)
        return len(views) - 1

    manifest = []
    for m in meshes:
        pts = [tr(v) for v in m["v"]]
        mn = [min(p[k] for p in pts) for k in range(3)]
        mx = [max(p[k] for p in pts) for k in range(3)]
        pv = add_view(struct.pack(f"<{len(pts) * 3}f", *[c for p in pts for c in p]), 34962)
        accessors.append({"bufferView": pv, "componentType": 5126, "count": len(pts), "type": "VEC3", "min": mn, "max": mx})
        pa = len(accessors) - 1
        flat = [i for f in m["f"] for i in f]
        big = len(pts) > 65535
        iv = add_view(struct.pack(f"<{len(flat)}{'I' if big else 'H'}", *flat), 34963)
        accessors.append({"bufferView": iv, "componentType": 5125 if big else 5123, "count": len(flat), "type": "SCALAR"})
        gmeshes.append({"name": m["name"], "primitives": [{"attributes": {"POSITION": pa}, "indices": len(accessors) - 1}],
                        "extras": {"fma": m["fma"], "group": m["group"]}})
        nodes.append({"name": m["name"], "mesh": len(gmeshes) - 1, "extras": {"fma": m["fma"], "group": m["group"]}})
        manifest.append({"name": m["name"], "fma": m["fma"], "group": m["group"], "triangles": len(m["f"]),
                         "min": [round(x, 4) for x in mn], "max": [round(x, 4) for x in mx]})
    while len(blob) % 4:
        blob.append(0)
    gltf = {"asset": {"version": "2.0", "generator": "lib/anatomy/bp3d.py", "copyright": CREDIT},
            "scene": 0, "scenes": [{"nodes": list(range(len(nodes)))}], "nodes": nodes, "meshes": gmeshes,
            "accessors": accessors, "bufferViews": views, "buffers": [{"byteLength": len(blob)}]}
    js = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
    js += b" " * (-len(js) % 4)
    glb = struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(blob)) + struct.pack("<II", len(js), 0x4E4F534A) + js \
        + struct.pack("<II", len(blob), 0x004E4942) + bytes(blob)
    OUT.mkdir(parents=True, exist_ok=True)
    RAW.parent.joinpath("body-raw.glb").write_bytes(glb)   # simplified and compressed by `make anatomy` (gltf-transform)
    (OUT / "body.json").write_text(json.dumps({
        "generated_by": "lib/anatomy/bp3d.py (make anatomy)", "credit": CREDIT, "licence": "CC BY 4.0",
        "source": "BodyParts3D 4.0, PART-OF tree, polygon reduction 99% (DBCLS archive)", "built": date.today().isoformat(),
        "frame": "metres; y up from the soles, x to the body's left, z forward (the voyage's, voyage-body.js)",
        "axes_from_data": {"up": up, "up_sign": up_sign, "left": left, "left_sign": left_sign, "forward": fwd, "forward_sign": fwd_sign},
        "height_m": round((hi[up] - lo[up]) / 1000, 3), "meshes": manifest}, indent=1), encoding="utf-8", newline="\n")
    (OUT / "ATTRIBUTION.txt").write_text(f"{CREDIT}\nhttps://dbarchive.biosciencedbc.jp/en/bodyparts3d/\n"
                                         "Modified: organs merged and selected, coordinates converted to metres (lib/anatomy/bp3d.py).\n",
                                         encoding="utf-8", newline="\n")
    print(f"body-raw.glb: {len(glb) / 1e6:.1f} MB, {len(meshes)} meshes, the body {(hi[up] - lo[up]) / 1000:.2f} m tall")
    return 0


if __name__ == "__main__":
    sys.exit(main())
