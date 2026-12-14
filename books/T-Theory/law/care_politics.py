"""The politics of care (ISS-176, Law and Psychiatry, I1-I4; registered in commit 5dd60b1d before any score was read).

The Economist Intelligence Unit's Mental Health Integration Index (2014, 30 European countries; the full whitepaper,
Appendix I, page 35, from the Wayback Machine's 2014 snapshot of mentalhealthintegration.com): overall and domain
scores (Environment, Access, Opportunities, Governance). GE: World Bank Government Effectiveness estimate, 2013 (WGI,
CC BY 4.0, bld/data/wgi). HE: current health expenditure per capita, PPP, 2012 (World Bank WDI SH.XPD.CHEX.PP.CD,
CC BY 4.0; 2013 if 2012 is missing). Spearman correlations (average ranks for ties) over the 30 countries, and the
partial rank correlation of overall with GE given HE. Writes TTLib/Books/Law/CarePolitics.lean (judged in
CarePoliticsJudge.lean). Moves data and computes the coefficients; the comparisons are decided in Lean.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import json
import math
import re
import urllib.request
from pathlib import Path

import openpyxl
from pypdf import PdfReader

U = Path(__file__).resolve().parents[3]
PDF = U / "bld" / "data" / "eiu" / "EIU-Janssen_Mental_Health.pdf"
XLSX = U / "bld" / "data" / "wgi" / "wgidataset-2026.xlsx"
HEJ = U / "bld" / "data" / "eiu" / "wdi-health-expenditure.json"
OUT = U / "TTLib" / "Books" / "Law" / "CarePolitics.lean"
ISO = {"Austria": "AUT", "Belgium": "BEL", "Bulgaria": "BGR", "Croatia": "HRV", "Cyprus": "CYP",
       "Czech Republic": "CZE", "Denmark": "DNK", "Estonia": "EST", "Finland": "FIN", "France": "FRA",
       "Germany": "DEU", "Greece": "GRC", "Hungary": "HUN", "Ireland": "IRL", "Italy": "ITA", "Latvia": "LVA",
       "Lithuania": "LTU", "Luxembourg": "LUX", "Malta": "MLT", "Netherlands": "NLD", "Norway": "NOR", "Poland": "POL",
       "Portugal": "PRT", "Romania": "ROU", "Slovakia": "SVK", "Slovenia": "SVN", "Spain": "ESP", "Sweden": "SWE",
       "Switzerland": "CHE", "United Kingdom": "GBR"}
DOMAINS = ["overall", "environment", "access", "opportunities", "governance"]


def table():
    t = PdfReader(PDF).pages[35].extract_text()
    t = re.sub(r"(\d) \.(\d)", r"\1.\2", t)
    names = sorted(ISO, key=len, reverse=True)
    pat = re.compile(r"=?\d+ (" + "|".join(re.escape(n) for n in names) + r") (\d+(?:\.\d)?)")
    out = {d: {} for d in DOMAINS}
    for line in t.splitlines():
        hits = pat.findall(line)
        if len(hits) == 5:
            for d, (c, s) in zip(DOMAINS, hits):
                out[d][c] = float(s)
    for d in DOMAINS:
        assert len(out[d]) == 30, (d, len(out[d]))
    return out


def wgi_ge():
    ws = openpyxl.load_workbook(XLSX, read_only=True)["ge"]
    head = next(ws.iter_rows(max_row=1, values_only=True))
    ci, cy, ce = head.index("Economy (code)"), head.index("Year"), head.index("Governance estimate (approx. -2.5 to +2.5)")
    out = {}
    for row in ws.iter_rows(min_row=2, values_only=True):
        if row[cy] is not None and int(row[cy]) == 2013 and isinstance(row[ce], (int, float)):
            out[row[ci]] = float(row[ce])
    return out


def health():
    if not HEJ.exists():
        url = ("https://api.worldbank.org/v2/country/" + ";".join(ISO.values()) +
               "/indicator/SH.XPD.CHEX.PP.CD?date=2012:2013&format=json&per_page=200")
        HEJ.write_bytes(urllib.request.urlopen(url, timeout=60).read())
    rows = json.loads(HEJ.read_text(encoding="utf-8"))[1]
    v = {}
    for r in rows:
        if r["value"] is not None:
            v.setdefault(r["countryiso3code"], {})[int(r["date"])] = float(r["value"])
    return {c: (y.get(2012) if 2012 in y else y[2013]) for c, y in v.items()}


def ranks(xs):
    s = sorted(range(len(xs)), key=lambda i: xs[i])
    r = [0.0] * len(xs)
    i = 0
    while i < len(s):
        j = i
        while j + 1 < len(s) and xs[s[j + 1]] == xs[s[i]]:
            j += 1
        for k in range(i, j + 1):
            r[s[k]] = (i + j) / 2 + 1
        i = j + 1
    return r


def rho(a, b):
    ra, rb = ranks(a), ranks(b)
    ma, mb = sum(ra) / len(ra), sum(rb) / len(rb)
    cov = sum((x - ma) * (y - mb) for x, y in zip(ra, rb))
    return cov / math.sqrt(sum((x - ma) ** 2 for x in ra) * sum((y - mb) ** 2 for y in rb))


def main():
    tab = table()
    ge, he = wgi_ge(), health()
    cs = sorted(ISO)
    assert all(ISO[c] in ge and ISO[c] in he for c in cs), [c for c in cs if ISO[c] not in ge or ISO[c] not in he]
    col = {d: [tab[d][c] for c in cs] for d in DOMAINS}
    g = [ge[ISO[c]] for c in cs]
    h = [he[ISO[c]] for c in cs]
    r_og, r_oh, r_gh = rho(col["overall"], g), rho(col["overall"], h), rho(g, h)
    partial = (r_og - r_oh * r_gh) / math.sqrt((1 - r_oh ** 2) * (1 - r_gh ** 2))
    r_govopp, r_accopp = rho(col["governance"], col["opportunities"]), rho(col["access"], col["opportunities"])
    dr = {d: dict(zip(cs, ranks([-x for x in col[d]]))) for d in DOMAINS[1:]}
    ch = [dr[d]["Switzerland"] for d in DOMAINS[1:]]
    print(f"I1: rho(overall, GE) {r_og:.3f} vs rho(overall, HE) {r_oh:.3f} | rho(GE, HE) {r_gh:.3f}")
    print(f"I2: partial rho(overall, GE | HE) {partial:.3f}")
    print(f"I3: rho(Governance, Opportunities) {r_govopp:.3f} vs rho(Access, Opportunities) {r_accopp:.3f}")
    print(f"I4: Switzerland's domain ranks (average for ties) {ch}: spread {max(ch) - min(ch)}")
    m = lambda x: round(1000 * x)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law and Psychiatry: the politics of care, the record (ISS-176), written by books/T-Theory/law/care_politics.py on
{datetime.date.today()}

The EIU's Mental Health Integration Index (2014), 30 European countries, against the World Bank's Government
Effectiveness (2013) and health expenditure per capita, PPP (2012). Spearman coefficients in thousandths, computed by
the script (a Lean rank correlation is still to be written); Switzerland's domain ranks in halves (ties averaged).
Registered in commit 5dd60b1d; judged in `CarePoliticsJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Law.CarePolitics

def rhoOverallGE : Int := {m(r_og)}
def rhoOverallHE : Int := {m(r_oh)}
def rhoGEHE : Int := {m(r_gh)}
def partialOverallGE : Int := {m(partial)}
def rhoGovOpp : Int := {m(r_govopp)}
def rhoAccOpp : Int := {m(r_accopp)}
/-- Switzerland's ranks in Environment, Access, Opportunities, Governance, doubled (ties averaged). -/
def swissRanks2 : List Nat := [{", ".join(str(round(2 * x)) for x in ch)}]

end TTLib.Books.Law.CarePolitics
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
