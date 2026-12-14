"""Two ways to keep order (ISS-176, Law, W1-W3; registered in commit c24b4190 before the prison data were downloaded).

World Prison Brief (Institute for Crime & Justice Policy Research, prisonstudies.org), the highest-to-lowest table of
the prison population rate per 100,000, as downloaded on the day (bld/data/wpb); World Bank WGI 2026 Rule of Law, each
economy's latest year (bld/data/wgi). Matched by name, normalised (a trailing parenthesis or "formerly" dropped, each part
of a "/" name tried), with an alias list for spellings; the United Kingdom's rate is England and Wales's (disclosed: not
a spelling; most of its population); the unmatched are printed and left out. Writes TTLib/Books/Law/PrisonOrder.lean (judged in PrisonOrderJudge.lean). Moves data; decides nothing.
BLIND: prints counts and unmatched names only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import re
import sys
import unicodedata
from pathlib import Path

import openpyxl
from bs4 import BeautifulSoup

U = Path(__file__).resolve().parents[3]
HTML = U / "bld" / "data" / "wpb" / "highest-to-lowest.html"
XLSX = U / "bld" / "data" / "wgi" / "wgidataset-2026.xlsx"
OUT = U / "TTLib" / "Books" / "Law" / "PrisonOrder.lean"
ALIAS = {"united states of america": "united states", "united kingdom england and wales": "united kingdom",
         "virgin islands usa": "virgin islands u s", "puerto rico usa": "puerto rico u s", "congo republic of": "congo rep",
         "democratic republic of congo": "congo dem rep", "guinea republic of": "guinea", "cyprus republic of": "cyprus",
         "somalia federal republic of": "federal republic of somalia", "ireland republic of": "ireland",
         "micronesia federated states of": "micronesia fed sts", "korea republic of south korea": "korea rep",
         "republic of south korea": "korea rep", "slovakia": "slovak republic", "kyrgyzstan": "kyrgyz republic",
         "iran": "iran islamic rep", "egypt": "egypt arab rep", "venezuela": "venezuela rb", "yemen": "yemen rep",
         "laos": "lao pdr", "vietnam": "viet nam", "gambia": "gambia the", "bahamas": "bahamas the",
         "syria": "syrian arab republic", "hong kong china": "hong kong sar china", "macau china": "macao sar china",
         "cape verde cabo verde": "cabo verde", "cape verde": "cabo verde", "turkey": "turkiye", "taiwan": "taiwan china"}


def norm(s):
    s = s.replace("'", "").replace("\u2019", "")
    s = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode().lower()
    s = re.sub(r"[^a-z ]", " ", s)
    return re.sub(r"\s+", " ", s).strip()


def prisons():
    h = BeautifulSoup(HTML.read_bytes(), "html.parser")
    out = {}
    for row in h.select("div.country-row"):
        name = row.select_one("span.country-name").get_text(strip=True)
        dt = next((d for d in row.find_all("dt") if d.get_text(strip=True).startswith("Prison population rate")), None)
        if dt is None:
            continue
        v = dt.find_next_sibling("dd").get_text(strip=True).replace(",", "")
        if v.isdigit():
            out[name] = int(v)
    return out


def ruleoflaw():
    ws = openpyxl.load_workbook(XLSX, read_only=True)["rl"]
    head = next(ws.iter_rows(max_row=1, values_only=True))
    cn, cy, ce = head.index("Economy (name)"), head.index("Year"), head.index("Governance estimate (approx. -2.5 to +2.5)")
    best = {}
    for r in ws.iter_rows(min_row=2, values_only=True):
        n, y, e = r[cn], r[cy], r[ce]
        if n is None or y is None or e is None or isinstance(e, str):
            continue
        if n not in best or int(y) > best[n][0]:
            best[n] = (int(y), round(float(e) * 100))
    return {norm(n): v[1] for n, v in best.items()}


def main():
    p, w = prisons(), ruleoflaw()
    pairs, missing = [], []
    for name, rate in sorted(p.items()):
        full = norm(name)
        base = re.sub(r"\s*\((formerly [^)]*|[^)]*)\)\s*$", "", name)
        tries = [full, norm(base)] + [norm(part) for part in base.split("/")]
        k = next((ALIAS.get(c, c) for c in tries if ALIAS.get(c, c) in w), None)
        if k is not None:
            pairs.append((name, w[k], rate))
        else:
            missing.append(name)
    print(len(p), "prison rates;", len(pairs), "matched;", len(missing), "unmatched:", "; ".join(missing))
    body = ",\n   ".join(f"(\"{n}\", {rl + 300}, {r})" for n, rl, r in pairs)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: two ways to keep order, the record (ISS-176, W1-W3), written by books/T-Theory/law/prison_order.py on
{datetime.date.today()}

Per country matched by name: (name, WGI 2026 Rule of Law in its latest year in hundredths, offset by 300 to keep it a
natural number, World Prison Brief prison population rate per 100,000). Registered in commit c24b4190. Generated: do
not edit.
-/

namespace TTLib.Books.Law.PrisonOrder

def countries : List (String × Nat × Nat) :=
  [{body}]

end TTLib.Books.Law.PrisonOrder
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
