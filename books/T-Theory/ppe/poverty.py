"""PPE: poverty as a basin (ISS-176, M1-M3), the record. Registered in commit 8e8dcf8d before the data were downloaded.

UNDP/OPHI 2025 global MPI, Table 1 (bld/data/mpi/2025_gMPI_Table1and2.xlsx, from
https://hdr.undp.org/content/2025-global-multidimensional-poverty-index-mpi): one row per country, its latest survey.
Headcount H, intensity A, share vulnerable V, share below PPP $3.00 a day I, each in percent x100. A country missing a
value is left out of the tests that need it. Writes TTLib/Books/PPE/Poverty.lean; prints counts only (blind).
"""
import datetime
import json
import pathlib

import openpyxl

U = pathlib.Path(__file__).resolve().parents[3]
XLSX = U / "bld" / "data" / "mpi" / "2025_gMPI_Table1and2.xlsx"
OUT = U / "TTLib" / "Books" / "PPE" / "Poverty.lean"
H, A, V, I = 5, 11, 17, 27


def num(x):
    return round(x * 100) if isinstance(x, (int, float)) else None


def main():
    ws = openpyxl.load_workbook(XLSX, read_only=True, data_only=True)["gMPI_Table1"]
    rows = []
    for row in ws.iter_rows(min_row=8, max_row=118, values_only=True):
        name = row[0]
        if not name or str(name).startswith("Estimates"):
            continue
        rows.append((str(name).strip(), num(row[H]), num(row[A]), num(row[V]), num(row[I])))
    def pairs(j):
        return [(r[0], r[1], r[j]) for r in rows if r[1] is not None and r[j] is not None]
    ha, hv, hi = pairs(2), pairs(3), pairs(4)
    def lean(name, ps):
        body = ",\n   ".join(f"({json.dumps(n, ensure_ascii=False)}, {x}, {y})" for n, x, y in ps)
        return f"def {name} : List (String × Nat × Nat) :=\n  [{body}]\n"
    text = f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: poverty as a basin, the record (ISS-176, M1-M3), written by books/T-Theory/ppe/poverty.py on
{datetime.date.today().isoformat()}

UNDP/OPHI 2025 global MPI, Table 1: (country, H, second column), percent x100; `ha` intensity A, `hv` share
vulnerable, `hi` share below PPP $3.00 a day. Registered in commit 8e8dcf8d. Generated: do not edit.
-/

namespace TTLib.Books.PPE.Poverty

{lean("ha", ha)}
{lean("hv", hv)}
{lean("hi", hi)}
end TTLib.Books.PPE.Poverty
"""
    OUT.write_text(text, encoding="utf-8", newline="\n")
    print(f"{len(rows)} countries; H&A {len(ha)}, H&V {len(hv)}, H&I {len(hi)}")


if __name__ == "__main__":
    main()
