"""The forward-looking socket (ISS-176, Law, F1-F3; registered in commit ab851691 before the data were downloaded).

US Sentencing Commission, "Recidivism Among Federal Offenders: A Comprehensive Overview" (2016; a US government work,
public domain), the table of rearrest by Criminal History Category (page 40): for CHC I-VI, the offenders and those
rearrested within eight years of release in 2005. The PDF was saved by the author from a browser (the site refuses
scripted downloads) to bld/data/ussc/. Writes TTLib/Books/Law/Forward.lean (judged in ForwardJudge.lean). Moves data;
decides nothing. BLIND: prints nothing of the table.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import re
from pathlib import Path

import pypdf

U = Path(__file__).resolve().parents[3]
PDF = U / "bld" / "data" / "ussc" / "recidivism_overview.pdf"
OUT = U / "TTLib" / "Books" / "Law" / "Forward.lean"


def main():
    text = pypdf.PdfReader(PDF).pages[39].extract_text()
    rows = {}
    for l in text.splitlines():
        m = re.match(r"\s*CHC (I|II|III|IV|V|VI)\s+([\d,]+)\s+([\d,]+)\s+([\d.]+)%", l)
        if m:
            rows[m.group(1)] = (int(m.group(2).replace(",", "")), int(m.group(3).replace(",", "")))
    order = ["I", "II", "III", "IV", "V", "VI"]
    assert list(rows) == order, rows.keys()
    print(len(rows), "categories read")
    body = ", ".join(f"({n}, {r})" for n, r in (rows[k] for k in order))
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: federal rearrest by criminal history category, the record (ISS-176, F1-F3), written by
books/T-Theory/law/forward.py on {datetime.date.today()}

US Sentencing Commission (2016), offenders released in 2005, eight years: for CHC I-VI, (offenders, rearrested).
Registered in commit ab851691. Generated: do not edit.
-/

namespace TTLib.Books.Law.Forward

def rearrest : List (Nat × Nat) :=
  [{body}]

end TTLib.Books.Law.Forward
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
