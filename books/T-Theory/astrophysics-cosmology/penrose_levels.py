"""The two bathtubs (Astrophysics and Cosmology, ISS-114): the Penrose catalogue's chapters as Lean data.

Reads registry/catalogues/penrose-road-to-reality.yaml: for each chapter, its number, the count of its key equations
and the ids of the levels it is indexed against (our catalogue's assignment, not Penrose's). Writes
TTLib/Books/AstrophysicsCosmology/Penrose.lean; Lean decides which ids are the Atlas's and computes the densities
(Bathtubs.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import json
from pathlib import Path

import yaml

U = Path(__file__).resolve().parents[3]
CAT = U / "registry" / "catalogues" / "penrose-road-to-reality.yaml"
OUT = U / "TTLib" / "Books" / "AstrophysicsCosmology" / "Penrose.lean"


def main():
    cat = yaml.safe_load(CAT.read_text(encoding="utf-8"))
    rows = []
    for ch in cat["chapters"]:
        eqs = len(ch.get("key_equations") or [])
        ids = [lv["id"] if isinstance(lv, dict) else str(lv) for lv in (ch.get("levels") or [])]
        rows.append(f"({ch['chapter']}, {eqs}, [{', '.join(json.dumps(i) for i in ids)}])")
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The Penrose catalogue's chapters, written by books/T-Theory/astrophysics-cosmology/penrose_levels.py on
{datetime.date.today()}

(chapter, key equations, level ids) from registry/catalogues/penrose-road-to-reality.yaml; the levels are the
catalogue's assignment, not Penrose's. Generated: do not edit.
-/

namespace TTLib.Books.AstrophysicsCosmology.Penrose

def chapters : List (Nat × Nat × List String) :=
  [{",\n   ".join(rows)}]

end TTLib.Books.AstrophysicsCosmology.Penrose
""", encoding="utf-8", newline="\n")
    print(len(rows), "chapters;", sum(int(r.split(", ")[1]) for r in rows), "key equations")


if __name__ == "__main__":
    main()
