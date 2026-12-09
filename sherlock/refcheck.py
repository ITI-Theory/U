"""refcheck.py: every bibliography entry against its Crossref record, as Lean data (ISS-130: every reference exists).

    python sherlock/refcheck.py            # fetch what is not cached, then write bld/sherlock/lean/RefCheckData.lean
    python sherlock/refcheck.py --offline  # only what is cached

A translator only. For each entry of paper/bibliography.bib it copies our title, first author's surname and year, and
the record Crossref returns: by the DOI where the entry has one, else the top hit of a title-and-author search. Both
sides are normalised the same way (lower case, accents and LaTeX removed, punctuation to spaces). Lean
(sherlock/RefCheck.lean) decides which entries match, which DOIs point at another work, and which were not found.
The records are cached in bld/sherlock/crossref/ (one JSON a key), so a run resumes and the check can run offline.
"""
from __future__ import annotations

import json
import re
import sys
import time
import unicodedata
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

U = Path(__file__).resolve().parents[1]
BIB = U / "paper" / "bibliography.bib"
CACHE = U / "bld" / "sherlock" / "crossref"
OUT = U / "bld" / "sherlock" / "lean" / "RefCheckData.lean"
UA = "ITI-Theory Sherlock refcheck (https://t-theory.org)"


def norm(s: str) -> str:
    s = (s or "").replace("{", "").replace("}", "")
    s = re.sub(r"\\[a-zA-Z]+\s*", "", s)
    s = re.sub(r"\\.", "", s)
    s = "".join(c for c in unicodedata.normalize("NFKD", s) if not unicodedata.combining(c))
    s = re.sub(r"<[^>]+>", " ", s)
    return " ".join(re.sub(r"[^a-z0-9]+", " ", s.lower()).split())


def entries() -> list[dict]:
    t = BIB.read_text(encoding="utf-8")
    out = []
    for m in re.finditer(r"(?ms)^@(\w+)\{([^,\s]+),(.*?)^\}", t):
        typ, key, body = m.group(1).lower(), m.group(2), m.group(3)
        f = {}
        for fm in re.finditer(r"(?ms)^\s*(\w+)\s*=\s*(\{(?:[^{}]|\{(?:[^{}]|\{[^{}]*\})*\})*\}|\"[^\"]*\"|\d+)\s*,?\s*$", body):
            f[fm.group(1).lower()] = fm.group(2).strip()[1:-1] if fm.group(2)[0] in "{\"" else fm.group(2)
        first = (f.get("author") or f.get("editor") or "").split(" and ")[0]
        sur = first.split(",")[0] if "," in first else (first.split()[-1] if first.split() else "")
        out.append({"key": key, "type": typ, "title": f.get("title", ""), "author": sur, "year": f.get("year", ""),
                    "doi": (f.get("doi") or "").strip()})
    return out


def fetch(url: str) -> dict | None:
    for attempt in range(5):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            return json.load(urllib.request.urlopen(req, timeout=40))
        except urllib.error.HTTPError as e:
            if e.code == 404:
                return {"status": "not-found"}
            time.sleep(4 * (attempt + 1))
        except Exception:
            time.sleep(4 * (attempt + 1))
    return None


def record(e: dict, offline: bool) -> dict | None:
    c = CACHE / (re.sub(r"[^\w.-]", "_", e["key"]) + ".json")
    if c.exists():
        return json.loads(c.read_text(encoding="utf-8"))
    if offline:
        return None
    if e["doi"]:
        r = fetch("https://api.crossref.org/works/" + urllib.parse.quote(e["doi"]))
        how = "doi"
    else:
        q = urllib.parse.quote(f"{e['title']} {e['author']}")
        r = fetch(f"https://api.crossref.org/works?rows=1&query.bibliographic={q}")
        how = "search"
    if r is None:
        return None
    msg = r.get("message", {})
    if how == "search":
        items = msg.get("items") or []
        msg = items[0] if items else {}
    if how == "doi" and not msg.get("title"):
        h = fetch("https://doi.org/api/handles/" + urllib.parse.quote(e["doi"]))   # DataCite (Zenodo), arXiv, OSF ...
        msg = {"DOI": "doi.org:" + ("ok" if (h or {}).get("responseCode") == 1 else "none")}
    rec = {"how": how, "found": bool(msg), "title": (msg.get("title") or [""])[0],
           "author": ((msg.get("author") or [{}])[0].get("family") or "") if msg else "",
           "year": str(((msg.get("issued") or {}).get("date-parts") or [[""]])[0][0] or ""), "doi": msg.get("DOI", "")}
    CACHE.mkdir(parents=True, exist_ok=True)
    c.write_text(json.dumps(rec, ensure_ascii=False), encoding="utf-8")
    time.sleep(1.0)
    return rec


def lstr(s: str) -> str:
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'


def main() -> None:
    offline = "--offline" in sys.argv
    rows, missing = [], 0
    es = entries()
    for i, e in enumerate(es):
        r = record(e, offline)
        if r is None:
            missing += 1
            continue
        rows.append(f"  ({lstr(e['key'])}, {lstr(e['type'])}, {lstr(r['how'])}, {lstr(norm(e['title']))}, "
                    f"{lstr(norm(e['author']))}, {lstr(e['year'])}, {lstr(norm(r['title']))}, {lstr(norm(r['author']))}, "
                    f"{lstr(r['year'])}, {lstr(r['doi'].lower())})")
        if (i + 1) % 50 == 0:
            print(f"  {i + 1}/{len(es)}", flush=True)
    out = ["/-", "This file is generated by sherlock/refcheck.py from paper/bibliography.bib and Crossref. Do not edit:",
           "run `make -C sherlock refcheck`.", "-/", "", "set_option maxRecDepth 100000", "", "namespace RefCheckData", "",
           "/-- An entry: key, type, how it was looked up (doi or search), our title, first author and year, then",
           "    Crossref's title, first author, year and DOI (titles and names normalised alike). -/",
           "abbrev Entry := String × String × String × String × String × String × String × String × String × String", ""]
    for k in range(0, len(rows), 60):
        out += [f"def part{k // 60} : List Entry := [", ",\n".join(rows[k:k + 60]), "]", ""]
    out += ["def entries : List Entry := " + " ++ ".join(f"part{k // 60}" for k in range(0, len(rows), 60)), "",
            "end RefCheckData", ""]
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_bytes("\n".join(out).encode("utf-8"))
    print(f"refcheck.py: {len(rows)} of {len(es)} entries with a record ({missing} not fetched) -> {OUT}")


if __name__ == "__main__":
    main()
