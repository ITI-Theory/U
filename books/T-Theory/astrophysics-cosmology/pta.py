"""The gravitational-wave background's slope, the record (Astrophysics and Cosmology, G1-G2).
Registered in commit 2e05d433 before the papers' results were read.

From the papers' arXiv sources, the free-slope fit of the Hellings-Downs-correlated background, P(f) ~ f^-gamma:
NANOGrav 15-year (2306.16213, macros.tex: the 90% region), EPTA DR2new (2306.16214: the 90% region), PPTA DR3
(2306.16215: median and 68% half-width, doubled as registered). Per array: (name, median, lower, upper bound) in
hundredths. Writes TTLib/Books/AstrophysicsCosmology/Background.lean. Prints counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import re
import tarfile
import urllib.request
from pathlib import Path

U = Path(__file__).resolve().parents[3]
D = U / "bld" / "data" / "pta"
OUT = U / "TTLib" / "Books" / "AstrophysicsCosmology" / "Background.lean"


def member(arxiv, name):
    D.mkdir(parents=True, exist_ok=True)
    src = D / f"{arxiv}.src"
    if not src.exists():
        req = urllib.request.Request(f"https://arxiv.org/e-print/{arxiv}", headers={"User-Agent": "Mozilla/5.0"})
        src.write_bytes(urllib.request.urlopen(req, timeout=180).read())
    with tarfile.open(src) as t:
        return t.extractfile(name).read().decode("utf-8")


def h(x):
    return int(round(float(x) * 100))


def main():
    rows = []
    ng = member("2306.16213", "macros.tex")
    m = re.search(r"\\gammagwVariableGammaNinetyPercentConfidence\}\[0\]\{([0-9.]+)_\{-([0-9.]+)\}\^\{\+([0-9.]+)\}\}", ng)
    rows.append(("NANOGrav 15-year", h(m[1]), h(m[1]) - h(m[2]), h(m[1]) + h(m[3])))
    ep = member("2306.16214", "eptadr2_gwb_25psr.tex")
    m = re.search(r"DR2new\} are logarithmic amplitude .*?spectral index \$\\gamma = ([0-9.]+)_\{-([0-9.]+)\}\^\{\+([0-9.]+)\}\$ \(90", ep)
    rows.append(("EPTA DR2new", h(m[1]), h(m[1]) - h(m[2]), h(m[1]) + h(m[3])))
    pp = member("2306.16215", "ppta_sgwb_arxiv.tex")
    m = re.search(r"Hellings--Downs spatial correlations.*?recovering \$\\gamma = ([0-9.]+) \\pm ([0-9.]+)\$", pp, re.S)
    rows.append(("PPTA DR3", h(m[1]), h(m[1]) - 2 * h(m[2]), h(m[1]) + 2 * h(m[2])))
    body = ",\n   ".join(f'("{n}", {a}, {b}, {c})' for n, a, b, c in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The gravitational-wave background's slope, the record (Astrophysics and Cosmology, G1-G2), written by
books/T-Theory/astrophysics-cosmology/pta.py on {datetime.date.today()}

As registered (commit 2e05d433): the Hellings-Downs-correlated power law's spectral index per array, (array, median,
lower, upper) in hundredths; NANOGrav and EPTA's 90% regions, PPTA's 68% half-width doubled. Generated: do not edit.
-/

namespace TTLib.Books.AstrophysicsCosmology.Background

def arrays : List (String × Nat × Nat × Nat) :=
  [{body}]

end TTLib.Books.AstrophysicsCosmology.Background
""", encoding="utf-8", newline="\n")
    print(f"{len(rows)} arrays")


if __name__ == "__main__":
    main()
