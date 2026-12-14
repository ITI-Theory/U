"""The Sentencing Council's guidelines for England and Wales against von Hirsch's rank-ordering (ISS-176, Law; registered
in commit ada4c240, the parsing clarified in the next commit; the grids were seen before the verdicts).

Six offence guidelines (OGL v3.0), fetched from sentencingcouncil.org.uk and cached in bld/data/ukgl: each page's text,
the line after each "Starting point" label, the first rows x columns of them in document order (rows the harm
categories from the most harmful, columns culpability from the highest or the leading role). Severity: discharge 0;
fine bands A-F 1-6; community orders low, medium, high 10, 11, 12; custody 100 + weeks. Writes
TTLib/Books/Law/UkGuidelines.lean (judged in UkGuidelinesJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import re
import subprocess
from pathlib import Path

from bs4 import BeautifulSoup

U = Path(__file__).resolve().parents[3]
CACHE = U / "bld" / "data" / "ukgl"
OUT = U / "TTLib" / "Books" / "Law" / "UkGuidelines.lean"
BASE = "https://sentencingcouncil.org.uk/guidelines/{}/"
GRIDS = [("theft-general", "Theft (general)", 4, 3),
         ("domestic-burglary", "Domestic burglary", 3, 3),
         ("assault-occasioning-actual-bodily-harm-racially-or-religiously-aggravated-abh", "Assault occasioning ABH", 3, 3),
         ("fraud", "Fraud", 5, 3),
         ("robbery-street-and-less-sophisticated-commercial", "Robbery (street)", 3, 3),
         ("supplying-or-offering-to-supply-a-controlled-drug-possession-of-a-controlled-drug-with-intent-to-supply-it-to-another",
          "Supplying a class A drug", 4, 3)]


def severity(s):
    s = s.lower().replace("\xa0", " ")
    if "discharge" in s:
        return 0
    m = re.search(r"band ([a-f]) fine|fine band ([a-f])", s)
    if m:
        return " abcdef".index((m.group(1) or m.group(2)))
    for word, v in (("low level community", 10), ("medium level community", 11), ("high level community", 12)):
        if word in s:
            return v
    if "custody" in s:
        y = re.search(r"(\d+)\s*years?", s)
        mo = re.search(r"(\d+)\s*months?", s)
        w = re.search(r"(\d+)\s*weeks?", s)
        weeks = (int(y.group(1)) * 52 if y else 0) + (round(int(mo.group(1)) * 52 / 12) if mo else 0) + (int(w.group(1)) if w else 0)
        return 100 + weeks
    raise ValueError(f"unknown sanction: {s!r}")


def cells(slug):
    path = CACHE / f"{slug}.html"
    if not path.exists():
        CACHE.mkdir(parents=True, exist_ok=True)
        subprocess.run(["curl", "-s", "-L", "-o", str(path), BASE.format(slug)], check=True)
    lines = [l.strip() for l in BeautifulSoup(path.read_bytes(), "html.parser").get_text("\n").splitlines() if l.strip()]
    return [lines[i + 1] for i, l in enumerate(lines[:-1]) if l.rstrip(":") == "Starting point"]


def main():
    out = []
    for slug, name, rows, cols in GRIDS:
        c = cells(slug)
        if len(c) < rows * cols:
            print(f"{name}: {len(c)} starting points, fewer than {rows} x {cols}: left out")
            continue
        g = [[severity(c[r * cols + k]) for k in range(cols)] for r in range(rows)]
        print(f"{name} ({len(c)} on the page): {g}")
        out.append((name, g))
    body = ",\n   ".join("⟨\"" + n + "\", [" + ", ".join("[" + ", ".join(map(str, row)) + "]" for row in g) + "]⟩" for n, g in out)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: the Sentencing Council's grids, the record (ISS-176), written by books/T-Theory/law/uk_guidelines.py on
{datetime.date.today()}

Six offence guidelines for England and Wales (Sentencing Council, OGL v3.0): each main grid's starting points as
severities (discharge 0; fine bands A-F 1-6; community orders 10-12; custody 100 + weeks), rows harm from the most
harmful, columns culpability from the highest. Registered in commit ada4c240; judged in `UkGuidelinesJudge`.
Generated: do not edit.
-/

namespace TTLib.Books.Law.UkGuidelines

structure Grid where
  name : String
  rows : List (List Nat)
  deriving Repr

def grids : List Grid :=
  [{body}]

end TTLib.Books.Law.UkGuidelines
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
