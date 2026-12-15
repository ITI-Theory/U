"""Plug F, the oscillating field's cored halo (Astrophysics and Cosmology, F0-F3), the model's output.
Registered in commit 182c360e before any core was computed.

Plug C's NFW halo (plug_c.py's relations) with its centre replaced by the ground-state soliton of Schive, Chiueh and
Broadhurst 2014, rho = 1.9e7 m22^-2 (rc/kpc)^-4 (1 + 0.091 (r/rc)^2)^-8 M_sun/kpc^3, the core radius from the
core-halo relation rc = 1.6 m22^-1 (M200 / 1e9 M_sun)^-1/3 kpc, glued at 3 rc with the enclosed mass continuous.
For each SPARC point the record (sparc.py) keeps: (R, Vobs) so Lean can check the pairing, the galaxy's position in
the record (even TRAIN, odd TEST), and the halo's acceleration for each mass of the registered grid, in the judge's
internal units, rounded. A computed model output; Lean selects the mass and judges. Prints counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
from pathlib import Path

import plug_c as C

OUT = C.U / "TTLib" / "Books" / "AstrophysicsCosmology" / "PlugF.lean"
GRID = [0.1, 0.3, 1, 3, 10, 30, 100, 300]


def shape(x, n=400):
    """The integral of y^2 (1 + 0.091 y^2)^-8 from 0 to x, by Simpson's rule."""
    if x <= 0:
        return 0.0
    x = min(x, 40.0)  # beyond 40 the integrand is below 1e-14 of its peak
    h = x / n
    f = lambda y: y * y * (1 + 0.091 * y * y) ** -8
    s = f(0) + f(x) + sum((4 if i % 2 else 2) * f(i * h) for i in range(1, n))
    return s * h / 3


def m_soliton(r_kpc, m22, rc):
    rho0 = 1.9e7 / (m22 ** 2 * rc ** 4)
    return 4 * math.pi * rho0 * rc ** 3 * shape(r_kpc / rc)


def m_nfw(r_kpc, m200):
    c = 10 ** (0.905 - 0.101 * math.log10(m200 * C.h / 1e12))
    r200 = (3 * m200 * C.MSUN / (4 * math.pi * 200 * C.RHO_C)) ** (1 / 3) / C.KPC
    mu = lambda y: math.log(1 + y) - y / (1 + y)
    return m200 * mu(c * r_kpc / r200) / mu(c), r200


def halo_g(r_kpc, m200, m22):
    rc = 1.6 / m22 * (m200 / 1e9) ** (-1 / 3)
    rt = 3 * rc
    _, r200 = m_nfw(r_kpc, m200)
    if r_kpc <= rt or rt > r200:
        m = m_soliton(r_kpc, m22, rc)
    else:
        m = m_soliton(rt, m22, rc) + m_nfw(r_kpc, m200)[0] - m_nfw(rt, m200)[0]
    return C.G * m * C.MSUN / (r_kpc * C.KPC) ** 2


def main():
    tab = C.table()
    rows, gal = [], -1
    for f in sorted((C.D / "rotmod").rglob("*_rotmod.dat")):
        name = f.name[: -len("_rotmod.dat")]
        if name not in tab:
            continue
        inc, q, lum = tab[name]
        if q >= 3 or inc < 30:
            continue
        m200 = C.stellar_to_halo(0.5 * lum * 1e9)
        pts = []
        for line in f.read_text(encoding="utf-8").splitlines():
            if line.startswith("#") or not line.strip():
                continue
            c = line.split()
            r, v, e = float(c[0]), float(c[1]), float(c[2])
            if not e < 0.1 * v:
                continue
            gs = [int(round(halo_g(r, m200, m) * C.KPC / 1e4)) for m in GRID]
            pts.append((r, v, gs))
        if not pts:
            continue
        gal += 1
        for r, v, gs in pts:
            rows.append(f"({int(round(r * 100))}, {int(round(v * 100))}, {gal}, [{', '.join(map(str, gs))}])")
    parts = [rows[i:i + 50] for i in range(0, len(rows), 50)]
    defs = "\n\n".join(f"def halo{k} : List (Nat × Nat × Nat × List Nat) :=\n  [" + ",\n   ".join(p) + "]"
                       for k, p in enumerate(parts))
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Plug F's cored halo accelerations, the model's output (Astrophysics and Cosmology, F0-F3), written by
books/T-Theory/astrophysics-cosmology/plug_f.py on {datetime.date.today()}

Per SPARC point, in the record's order: (R, Vobs in hundredths; the galaxy's position in the record, even TRAIN, odd
TEST; the cored halo's acceleration in the judge's internal units, rounded, for m22 = {', '.join(map(str, GRID))}).
Registered in commit 182c360e. A computed model output: Lean checks the pairing, selects the mass and judges.
Generated: do not edit.
-/

namespace TTLib.Books.AstrophysicsCosmology.PlugF

{defs}

def halo : List (Nat × Nat × Nat × List Nat) :=
  {" ++ ".join(f"halo{k}" for k in range(len(parts)))}

end TTLib.Books.AstrophysicsCosmology.PlugF
""", encoding="utf-8", newline="\n")
    print(f"{gal + 1} galaxies, {len(rows)} points, {len(GRID)} masses")


if __name__ == "__main__":
    main()
