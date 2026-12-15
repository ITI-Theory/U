"""The books' ledger sizes as Lean data, for the two bathtubs (Astrophysics and Cosmology, ISS-114).

Reads the model's own export, bld/usc/model.json (`make -C sherlock export`), and writes each ledger's name and row
count to TTLib/Books/AstrophysicsCosmology/LedgerSizes.lean. A count read from the export, not the ledgers
themselves, so the bathtubs claim does not inherit the axioms the books' claims mention. Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import json
from pathlib import Path

U = Path(__file__).resolve().parents[3]
MODEL = U / "bld" / "usc" / "model.json"
OUT = U / "TTLib" / "Books" / "AstrophysicsCosmology" / "LedgerSizes.lean"


def main():
    ledgers = json.loads(MODEL.read_text(encoding="utf-8"))["ledgers"]
    rows = sorted((l["name"], len(l["rows"])) for l in ledgers)
    body = ",\n   ".join(f"({json.dumps(n)}, {k})" for n, k in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The ledgers' sizes, written by books/T-Theory/astrophysics-cosmology/ledger_sizes.py on {datetime.date.today()}

Each ledger's name and row count, from the model's export (bld/usc/model.json). Generated: do not edit.
-/

namespace TTLib.Books.AstrophysicsCosmology.LedgerSizes

def sizes : List (String × Nat) :=
  [{body}]

end TTLib.Books.AstrophysicsCosmology.LedgerSizes
""", encoding="utf-8", newline="\n")
    print(len(rows), "ledgers")


if __name__ == "__main__":
    main()
