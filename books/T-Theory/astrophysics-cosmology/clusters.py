"""Clusters of galaxies, the record (Astrophysics and Cosmology, X1-X3).
Registered in commit 10837434 before the table was downloaded.

Vikhlinin et al. 2006 (ApJ 640, 691), Table "Masses, Average Temperatures, Concentration parameter, Gas Fractions",
from the paper's arXiv source (astro-ph/0507092; VizieR does not hold it). Per cluster with r500, M500 and f_g,500
all tabulated: (r500 in kpc, M500 in 10^12 M_sun, f_g,500 in thousandths), the table's digits as integers. Writes
TTLib/Books/AstrophysicsCosmology/Clusters.lean. Prints counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import re
import tarfile
import urllib.request
from pathlib import Path

U = Path(__file__).resolve().parents[3]
D = U / "bld" / "data" / "clusters"
OUT = U / "TTLib" / "Books" / "AstrophysicsCosmology" / "Clusters.lean"
SRC = "https://arxiv.org/e-print/astro-ph/0507092"


def tex():
    D.mkdir(parents=True, exist_ok=True)
    src = D / "v06.src"
    if not src.exists():
        req = urllib.request.Request(SRC, headers={"User-Agent": "Mozilla/5.0"})
        src.write_bytes(urllib.request.urlopen(req, timeout=120).read())
    with tarfile.open(src) as t:
        return t.extractfile("mprof.tex").read().decode("utf-8")


def main():
    t = tex()
    body = t[t.index(r"\label{tab:masses}"):]
    body = body[body.index(r"\startdata") + len(r"\startdata"): body.index(r"\enddata")]
    rows, skipped = [], 0
    for rec in body.split(r"\\"):
        cells = [c.strip() for c in rec.split("&")]
        if len(cells) != 10:
            continue
        name = re.sub(r"\\dotfill|\\,|~", " ", cells[0]).split()
        name = " ".join(name)
        r500, m500, fg500 = cells[1], cells[6], cells[8]
        if any("nodata" in c for c in (r500, m500, fg500)):
            skipped += 1
            continue
        num = lambda c: re.match(r"\$\s*([0-9.]+)", c).group(1)
        r = int(num(r500))
        m = int(round(float(num(m500)) * 100))
        f = int(round(float(num(fg500)) * 1000))
        rows.append(f'("{name}", {r}, {m}, {f})')
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Clusters of galaxies, the record (Astrophysics and Cosmology, X1-X3), written by
books/T-Theory/astrophysics-cosmology/clusters.py on {datetime.date.today()}

Vikhlinin et al. 2006, the masses table, as registered (commit 10837434): (cluster, r500 kpc, M500 in 10^12 M_sun,
f_g,500 in thousandths), h = 0.72 as published; clusters lacking any of the three left out. Generated: do not edit.
-/

namespace TTLib.Books.AstrophysicsCosmology.Clusters

def clusters : List (String × Nat × Nat × Nat) :=
  [{(",\n   ").join(rows)}]

end TTLib.Books.AstrophysicsCosmology.Clusters
""", encoding="utf-8", newline="\n")
    print(f"{len(rows)} clusters, {skipped} left out")


if __name__ == "__main__":
    main()
