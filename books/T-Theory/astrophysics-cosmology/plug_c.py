"""Plug C, a cold dark matter halo with no freedom per galaxy (Astrophysics and Cosmology), the model's output.
Registered in commit 31a48fb1 before any halo was computed.

For each SPARC point the record (sparc.py) keeps, the halo's acceleration from the registered relations: M* = 0.5
L[3.6]; M200 from Moster, Naab and White 2013 (z = 0); c200 from Dutton and Maccio 2014 (NFW, z = 0); R200 at 200
times the critical density, H0 = 67.4. Written in the judge's internal units (velocities in 0.01 km/s, radii in
0.01 kpc: g_internal = g_SI kpc / 1e4), rounded to integers, with each point's (R, Vobs) so Lean can check the pairing.
This is a computed model output, disclosed as such; Lean judges it against the data. Prints counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
from pathlib import Path

U = Path(__file__).resolve().parents[3]
D = U / "bld" / "data" / "sparc"
OUT = U / "TTLib" / "Books" / "AstrophysicsCosmology" / "PlugC.lean"
G, MSUN, KPC, MPC = 6.674e-11, 1.989e30, 3.0856775814913673e19, 3.0856775814913673e22
H0 = 67.4e3 / MPC
h = 0.674
RHO_C = 3 * H0 ** 2 / (8 * math.pi * G)
N, LOGM1, BETA, GAMMA = 0.0351, 11.590, 1.376, 0.608


def table():
    out = {}
    for line in (D / "SPARC_Lelli2016c.mrt").read_text(encoding="utf-8", errors="replace").splitlines():
        f = line.split()
        if len(f) != 19:
            continue
        try:
            out[f[0]] = (float(f[5]), int(f[17]), float(f[7]))
        except ValueError:
            continue
    return out


def stellar_to_halo(mstar):
    m1 = 10 ** LOGM1
    f = lambda mh: 2 * N * mh / ((mh / m1) ** -BETA + (mh / m1) ** GAMMA)
    lo, hi = 1e7, 1e16
    for _ in range(200):
        mid = math.sqrt(lo * hi)
        if f(mid) < mstar:
            lo = mid
        else:
            hi = mid
    return math.sqrt(lo * hi)


def halo_g(r_m, m200):
    c = 10 ** (0.905 - 0.101 * math.log10(m200 * h / 1e12))
    r200 = (3 * m200 * MSUN / (4 * math.pi * 200 * RHO_C)) ** (1 / 3)
    mu = lambda y: math.log(1 + y) - y / (1 + y)
    x = r_m / r200
    m_enc = m200 * MSUN * mu(c * x) / mu(c)
    return G * m_enc / r_m ** 2


def main():
    tab = table()
    rows, galaxies = [], set()
    for f in sorted((D / "rotmod").rglob("*_rotmod.dat")):
        name = f.name[: -len("_rotmod.dat")]
        if name not in tab:
            continue
        inc, q, lum = tab[name]
        if q >= 3 or inc < 30:
            continue
        m200 = stellar_to_halo(0.5 * lum * 1e9)
        for line in f.read_text(encoding="utf-8").splitlines():
            if line.startswith("#") or not line.strip():
                continue
            c = line.split()
            r, v, e = float(c[0]), float(c[1]), float(c[2])
            if not e < 0.1 * v:
                continue
            g_int = halo_g(r * KPC, m200) * KPC / 1e4
            rows.append(f"({int(round(r * 100))}, {int(round(v * 100))}, {int(round(g_int))})")
            galaxies.add(name)
    parts = [rows[i:i + 50] for i in range(0, len(rows), 50)]
    defs = "\n\n".join(f"def halo{k} : List (Nat × Nat × Nat) :=\n  [" + ",\n   ".join(p) + "]" for k, p in enumerate(parts))
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Plug C's halo accelerations, the model's output (Astrophysics and Cosmology, C1-C2), written by
books/T-Theory/astrophysics-cosmology/plug_c.py on {datetime.date.today()}

Per SPARC point, in the record's order: (R, Vobs in hundredths; the NFW halo's acceleration in the judge's internal
units, rounded). Registered in commit 31a48fb1. A computed model output: Lean checks the pairing and judges.
Generated: do not edit.
-/

namespace TTLib.Books.AstrophysicsCosmology.PlugC

{defs}

def halo : List (Nat × Nat × Nat) :=
  {" ++ ".join(f"halo{k}" for k in range(len(parts)))}

end TTLib.Books.AstrophysicsCosmology.PlugC
""", encoding="utf-8", newline="\n")
    print(f"{len(galaxies)} galaxies, {len(rows)} points")


if __name__ == "__main__":
    main()
