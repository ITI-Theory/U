"""Rotation laws in one socket (Astrophysics and Cosmology, ISS-114/176, S1-S3), the record. Registered in commit
f5b6859d before any SPARC file was downloaded.

SPARC (Lelli, McGaugh and Schombert 2016; https://astroweb.case.edu/SPARC/): Rotmod_LTG (per radius: Rad kpc, Vobs,
errV, Vgas, Vdisk, Vbul km/s) and SPARC_Lelli2016c.mrt (Inc and Q, by field: the byte columns are offset). Selection as registered:
Q < 3, Inc >= 30 deg, errV < 0.1 Vobs. Each point as integers in hundredths: (R, Vobs, Vgas signed, Vdisk, Vbul).
Writes TTLib/Books/AstrophysicsCosmology/Sparc.lean; Lean computes the accelerations and judges. Prints counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

U = Path(__file__).resolve().parents[3]
D = U / "bld" / "data" / "sparc"
OUT = U / "TTLib" / "Books" / "AstrophysicsCosmology" / "Sparc.lean"
CHUNK = 50


def table():
    """Galaxy -> (Inc, Q). The file's byte columns are offset from its header's description; its 19 fields, split on
    whitespace, are in the documented order (Inc the 6th, Q the 18th)."""
    out = {}
    for line in (D / "SPARC_Lelli2016c.mrt").read_text(encoding="utf-8", errors="replace").splitlines():
        f = line.split()
        if len(f) != 19:
            continue
        try:
            out[f[0]] = (float(f[5]), int(f[17]))
        except ValueError:
            continue
    return out


def hundredths(x):
    return int(round(float(x) * 100))


def main():
    tab = table()
    pts, gal_used, gal_all, dropped_err = [], set(), 0, 0
    for f in sorted((D / "rotmod").rglob("*_rotmod.dat")):
        name = f.name[: -len("_rotmod.dat")]
        gal_all += 1
        if name not in tab:
            print("no table row:", name)
            continue
        inc, q = tab[name]
        if q >= 3 or inc < 30:
            continue
        for line in f.read_text(encoding="utf-8").splitlines():
            if line.startswith("#") or not line.strip():
                continue
            c = line.split()
            r, v, e, vg, vd, vb = (float(x) for x in c[:6])
            if not e < 0.1 * v:
                dropped_err += 1
                continue
            pts.append(f"({hundredths(r)}, {hundredths(v)}, {hundredths(vg)}, {hundredths(vd)}, {hundredths(vb)})")
            gal_used.add(name)
    parts = [pts[i:i + CHUNK] for i in range(0, len(pts), CHUNK)]
    defs = "\n\n".join(f"def points{k} : List (Nat × Nat × Int × Nat × Nat) :=\n  [" + ",\n   ".join(p) + "]"
                       for k, p in enumerate(parts))
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# SPARC's rotation curves, the record (Astrophysics and Cosmology, S1-S3), written by
books/T-Theory/astrophysics-cosmology/sparc.py on {datetime.date.today()}

Lelli, McGaugh and Schombert (2016), as registered (commit f5b6859d): Q < 3, inclination >= 30 degrees, velocity
error under 10%. Each point in hundredths: (R kpc, Vobs, Vgas signed, Vdisk, Vbul km/s). Generated: do not edit.
-/

namespace TTLib.Books.AstrophysicsCosmology.Sparc

{defs}

def points : List (Nat × Nat × Int × Nat × Nat) :=
  {" ++ ".join(f"points{k}" for k in range(len(parts)))}

end TTLib.Books.AstrophysicsCosmology.Sparc
""", encoding="utf-8", newline="\n")
    print(f"{gal_all} galaxies; {len(gal_used)} used; {len(pts)} points; {dropped_err} points over 10% error left out")


if __name__ == "__main__":
    main()
