"""The cosmic eras, the record (Astrophysics and Cosmology, the first second): copied from registry/eras.yaml.

Per era of the cosmic band, in the registry's order: (id, the time after the big bang as mantissa x 10^6 and power of
ten, the dial level the registry assigns). Writes TTLib/Books/AstrophysicsCosmology/EraData.lean. Prints counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import yaml

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "AstrophysicsCosmology" / "EraData.lean"


def main():
    eras = [e for e in yaml.safe_load((U / "registry" / "eras.yaml").read_text(encoding="utf-8"))["eras"]
            if e.get("band") == "cosmic"]
    rows = []
    for e in eras:
        mant, exp = f"{float(e['time']['seconds_after_big_bang']):.6e}".split("e")
        rows.append(f'("{e["id"]}", {int(round(float(mant) * 10**6))}, {int(exp)}, "{e["level"]}")')
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The cosmic eras, the record (Astrophysics and Cosmology, the first second), written by
books/T-Theory/astrophysics-cosmology/eras.py on {datetime.date.today()}

From registry/eras.yaml's cosmic band, in its order: (id, time after the big bang as mantissa x 10^6 and a power of
ten, in seconds; the dial level the registry assigns). Generated: do not edit.
-/

namespace TTLib.Books.AstrophysicsCosmology.EraData

def eras : List (String × Nat × Int × String) :=
  [{(",\n   ").join(rows)}]

end TTLib.Books.AstrophysicsCosmology.EraData
""", encoding="utf-8", newline="\n")
    print(f"{len(rows)} cosmic eras")


if __name__ == "__main__":
    main()