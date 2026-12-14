"""The exchange law on unseen grids (ISS-176, Law, E1-E4; registered in commit 88c4a8c8 before any page was downloaded).

Thirteen of the fifteen Sentencing Council guidelines named in the registration were found (OGL v3.0); common assault
and possession of an offensive weapon were not, and are left out. Each page's first (main) grid: rows the harm
categories from the most harmful, columns culpability from the highest (or the leading role); its size read from the
page's own labels (harm "Category N"; culpability "Culpability A..", "A - High culpability".., or on the drug pages the
roles), never
from the starting points; the first rows x columns starting points in document order; severity as in uk_guidelines.py.
BLIND: prints sizes, counts and labels only; the grids are printed with --show, after the verdicts. Writes
TTLib/Books/Law/UkExchange.lean (judged in UkExchangeJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import re
import sys
from pathlib import Path

from bs4 import BeautifulSoup

sys.path.insert(0, str(Path(__file__).resolve().parent))
from uk_guidelines import CACHE, cells, severity  # noqa: E402

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "Law" / "UkExchange.lean"
PAGES = [("non-domestic-burglary", "Non-domestic burglary", False),
         ("aggravated-burglary", "Aggravated burglary", False),
         ("handling-stolen-goods", "Handling stolen goods", False),
         ("theft-from-a-shop-or-stall", "Theft from a shop or stall", False),
         ("robbery-dwelling", "Robbery (dwelling)", False),
         ("inflicting-grievous-bodily-harm-unlawful-wounding-racially-or-religiously-aggravated-gbh-unlawful-wounding",
          "Inflicting GBH / unlawful wounding (s20)", False),
         ("causing-grievous-bodily-harm-with-intent-to-do-grievous-bodily-harm-wounding-with-intent-to-do-gbh",
          "Causing GBH with intent (s18)", False),
         ("arson-criminal-damage-by-fire", "Arson", False),
         ("money-laundering", "Money laundering", False),
         ("blackmail", "Blackmail", False),
         ("harassment-fear-of-violence-stalking-fear-of-violence-or-serious-alarm-or-distress-racially-or-religiously-"
          "aggravated-harassment-fear-of-violence-stalking-fear-of-violence-or-serious-alarm-or-distress",
          "Harassment / stalking (fear of violence)", False),
         ("production-of-a-controlled-drug-cultivation-of-cannabis-plant", "Production of a controlled drug", True),
         ("fraudulent-evasion-of-a-prohibition-by-bringing-into-or-taking-out-of-the-uk-a-controlled-drug",
          "Importation of a controlled drug", True)]


def lines(slug):
    cells(slug)  # fetches and caches the page
    text = BeautifulSoup((CACHE / f"{slug}.html").read_bytes(), "html.parser").get_text("\n")
    return [l.strip() for l in text.splitlines() if l.strip()]


def size(ls, drug):
    harm = {int(m.group(1)) for l in ls if (m := re.match(r"^Category (\d)\b", l))}
    roles = {m.group(1) for l in ls if (m := re.match(r"^(Leading|Significant|Lesser) role\b", l))}
    letters = {m.group(1) for l in ls
               if (m := re.match(r"^Culpability ([A-E])\b", l) or re.match(r"^([A-E])\s*[-–]\s*\w", l))}
    culp = len(roles) if drug else len(letters)
    return (max(harm) if harm else 0), culp, sorted(harm), sorted(roles) or sorted(letters)


def main(show):
    out = []
    for slug, name, drug in PAGES:
        ls = lines(slug)
        m, n, hl, cl = size(ls, drug)
        c = cells(slug)
        print(f"{name}: harm labels {hl}, culpability labels {cl}: {m} x {n}; {len(c)} starting points on the page")
        if m < 2 or n < 2 or len(c) < m * n:
            print("  left out (size unreadable or too few starting points)")
            continue
        try:
            g = [[severity(re.sub(r"\s+", " ", c[r * n + k])) for k in range(n)] for r in range(m)]
        except ValueError as e:
            print("  left out:", str(e)[:60])
            continue
        if show:
            print("  ", g)
        out.append((name, drug, g))
    print(len(out), "grids included,", sum(d for _, d, _ in out), "of them drug grids")
    body = ",\n   ".join("⟨\"" + n + "\", " + ("true" if d else "false") + ", ["
                         + ", ".join("[" + ", ".join(map(str, row)) + "]" for row in g) + "]⟩" for n, d, g in out)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: the exchange law on unseen grids, the record (ISS-176, E1-E4), written by books/T-Theory/law/uk_exchange.py on
{datetime.date.today()}

Sentencing Council guidelines (OGL v3.0) named in the registration (commit 88c4a8c8): each main grid's starting points
as severities (discharge 0; fine bands A-F 1-6; community orders 10-12; custody 100 + weeks), rows harm from the most
harmful, columns culpability from the highest; `drug` marks the grids whose culpability is a role. Generated: do not
edit.
-/

namespace TTLib.Books.Law.UkExchange

structure Grid where
  name : String
  drug : Bool
  rows : List (List Nat)
  deriving Repr

def grids : List Grid :=
  [{body}]

end TTLib.Books.Law.UkExchange
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main("--show" in sys.argv)
