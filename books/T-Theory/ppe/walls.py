"""PPE: walls before the index (ISS-176, W1-W3), the record. Registered in commit f84b5803 before the walls data were
downloaded. V-Dem via Our World in Data (bld/data/vdem/): the electoral democracy index, judicial and legislative
constraints on the executive, best estimates x1000, each year 2004-2024. Countries only (ISO3) with the index in every
year; a walls value missing in a year is `none`. Lean computes the groups and the crossings. Writes
TTLib/Books/PPE/Walls.lean; prints counts only (blind).
"""
import csv
import datetime
import json
import pathlib

U = pathlib.Path(__file__).resolve().parents[3]
D = U / "bld" / "data" / "vdem"
YEARS = range(2004, 2025)
SERIES = [("electoral-democracy-index", "electdem_vdem__estimate_best"),
          ("judicial-constraints-on-the-executive-index", "judicial_constr_vdem__estimate_best"),
          ("legislative-constraints-on-the-executive-index", "legis_constr_vdem__estimate_best")]
OUT = U / "TTLib" / "Books" / "PPE" / "Walls.lean"
CHUNK = 20


def load(slug, col):
    out = {}
    with (D / f"{slug}.csv").open(encoding="utf-8") as f:
        for r in csv.DictReader(f):
            c, y = r["code"], int(r["year"])
            if c and len(c) == 3 and not c.startswith("OWID_") and y in YEARS and r[col]:
                out.setdefault(c, {})[y] = round(float(r[col]) * 1000)
    return out


def main():
    edi, jud, leg = (load(s, c) for s, c in SERIES)
    codes = sorted(c for c, v in edi.items() if all(y in v for y in YEARS))
    def opt(d, c):
        return "[" + ", ".join(f"some {d[c][y]}" if y in d.get(c, {}) else "none" for y in YEARS) + "]"
    rows = [f"({json.dumps(c)}, [{', '.join(str(edi[c][y]) for y in YEARS)}],\n    {opt(jud, c)},\n    {opt(leg, c)})"
            for c in codes]
    chunks = [rows[i:i + CHUNK] for i in range(0, len(rows), CHUNK)]
    defs = "\n".join(f"def part{k} : List Row :=\n  [" + ",\n   ".join(ch) + "]\n" for k, ch in enumerate(chunks))
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: walls before the index, the record (ISS-176, W1-W3), written by books/T-Theory/ppe/walls.py on
{datetime.date.today().isoformat()}

V-Dem via Our World in Data, 2004-2024, x1000: (ISO3, electoral democracy index, judicial constraints on the
executive, legislative constraints on the executive). Registered in commit f84b5803. Generated: do not edit.
-/

namespace TTLib.Books.PPE.Walls

abbrev Row := String × List Nat × List (Option Nat) × List (Option Nat)

{defs}
def countries : List Row := {" ++ ".join(f"part{k}" for k in range(len(chunks)))}

end TTLib.Books.PPE.Walls
""", encoding="utf-8", newline="\n")
    print(f"{len(codes)} countries with the index in every year 2004-2024 (of {len(edi)})")


if __name__ == "__main__":
    main()
