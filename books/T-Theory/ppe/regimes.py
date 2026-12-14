"""PPE: regimes as basins (ISS-176, R1-R3), the record. Registered in commit b6875f9c before the data were downloaded.

V-Dem's electoral democracy index, best estimate, via Our World in Data's grapher
(bld/data/vdem/electoral-democracy-index.csv, from ourworldindata.org/grapher/electoral-democracy-index.csv, full CSV,
short column names). Countries only (an ISO3 code, no OWID_ aggregates) with a value in 2004 and in 2024, x1000.
Writes TTLib/Books/PPE/Regimes.lean; prints counts only (blind).
"""
import csv
import datetime
import json
import pathlib

U = pathlib.Path(__file__).resolve().parents[3]
CSV = U / "bld" / "data" / "vdem" / "electoral-democracy-index.csv"
OUT = U / "TTLib" / "Books" / "PPE" / "Regimes.lean"


def main():
    vals, years = {}, set()
    with CSV.open(encoding="utf-8") as f:
        for r in csv.DictReader(f):
            code, y = r["code"], int(r["year"])
            years.add(y)
            if not code or code.startswith("OWID_") or len(code) != 3 or y not in (2004, 2024):
                continue
            if r["electdem_vdem__estimate_best"]:
                vals.setdefault(code, {})[y] = round(float(r["electdem_vdem__estimate_best"]) * 1000)
    rows = sorted((c, v[2004], v[2024]) for c, v in vals.items() if 2004 in v and 2024 in v)
    body = ",\n   ".join(f"({json.dumps(c)}, {a}, {b})" for c, a, b in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: regimes as basins, the record (ISS-176, R1-R3), written by books/T-Theory/ppe/regimes.py on
{datetime.date.today().isoformat()}

V-Dem electoral democracy index via Our World in Data: (ISO3, 2004 x1000, 2024 x1000). Registered in commit b6875f9c.
Generated: do not edit.
-/

namespace TTLib.Books.PPE.Regimes

def countries : List (String × Nat × Nat) :=
  [{body}]

end TTLib.Books.PPE.Regimes
""", encoding="utf-8", newline="\n")
    print(f"years {min(years)}-{max(years)}; {len(rows)} countries with 2004 and 2024")


if __name__ == "__main__":
    main()
