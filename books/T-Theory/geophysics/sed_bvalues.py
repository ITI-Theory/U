#!/usr/bin/env python3
"""sed_bvalues.py (ISS-176, the Geophysics pilot): the Swiss Seismological Service's catalogue, its b-values.

Moves and computes data; Lean decides (TTLib/Books/Geophysics/Catalogue.lean, written here, judged by
TTLib/Books/Geophysics/Data.lean). The method and the predictions were pre-registered before any data was fetched
(ISSUES.md, ISS-176, commit ef2fa814):

  catalogue   arclink.ethz.ch fdsnws/event, earthquakes, 45.7-47.9 N, 5.8-10.6 E, 2010-01-01 to 2025-01-01, ML
  Mc          maximum curvature + 0.2 (Woessner and Wiemer 2005), magnitudes in 0.1 bins
  b           Aki (1965) and Utsu's maximum likelihood with the bin correction: b = log10(e) / (mean(M) - (Mc - 0.05))
  interval    1000 bootstrap resamples, 2.5 and 97.5 percentiles (seed fixed)
  regions     Switzerland; the Valais 45.9-46.5 N, 6.8-8.4 E; the northern foreland 47.2-47.9 N, 7.0-9.6 E;
              Glarus 46.8-47.2 N, 8.8-9.4 E (described, not predicted)

Usage: python books/T-Theory/geophysics/sed_bvalues.py   (the raw catalogue cached in bld/geophysics/)
"""
import json
import math
import random
import urllib.request
from pathlib import Path

U = Path(__file__).resolve().parents[3]
CACHE = U / "bld" / "geophysics"
OUT_LEAN = U / "TTLib" / "Books" / "Geophysics" / "Catalogue.lean"
URL = ("http://arclink.ethz.ch/fdsnws/event/1/query?starttime={y}-01-01&endtime={y1}-01-01&minlatitude=45.7"
       "&maxlatitude=47.9&minlongitude=5.8&maxlongitude=10.6&eventtype=earthquake&format=text")
REGIONS = {
    "switzerland": (45.7, 47.9, 5.8, 10.6),
    "valais": (45.9, 46.5, 6.8, 8.4),
    "foreland": (47.2, 47.9, 7.0, 9.6),
    "glarus": (46.8, 47.2, 8.8, 9.4),
}
BIN = 0.1


def fetch() -> list[dict]:
    CACHE.mkdir(parents=True, exist_ok=True)
    events = []
    for y in range(2010, 2025):
        f = CACHE / f"sed-{y}.txt"
        if not f.exists():
            with urllib.request.urlopen(URL.format(y=y, y1=y + 1), timeout=180) as r:
                f.write_bytes(r.read())
        for line in f.read_text(encoding="utf-8").splitlines():
            if line.startswith("#") or not line.strip():
                continue
            c = line.split("|")
            if len(c) < 14 or c[13].strip() != "earthquake" or not c[9].upper().startswith("ML") or not c[10]:
                continue
            events.append({"lat": float(c[2]), "lon": float(c[3]), "mag": round(round(float(c[10]) / BIN) * BIN, 1)})
    return events


def mc_maxc(mags: list[float]) -> float:
    counts: dict[float, int] = {}
    for m in mags:
        counts[m] = counts.get(m, 0) + 1
    mode = max(counts, key=lambda k: (counts[k], -k))
    return round(mode + 0.2, 1)


def b_mle(mags: list[float], mc: float) -> tuple[float, int, float]:
    above = [m for m in mags if m >= mc - 1e-9]
    mean = sum(above) / len(above)
    return math.log10(math.e) / (mean - (mc - BIN / 2)), len(above), mean


def main() -> None:
    events = fetch()
    rng = random.Random(20261211)
    rows = []
    for name, (la0, la1, lo0, lo1) in REGIONS.items():
        mags = [e["mag"] for e in events if la0 <= e["lat"] <= la1 and lo0 <= e["lon"] <= lo1]
        mc = mc_maxc(mags)
        b, n, mean = b_mle(mags, mc)
        above = [m for m in mags if m >= mc - 1e-9]
        boots = sorted(b_mle([rng.choice(above) for _ in above], mc)[0] for _ in range(1000))
        lo, hi = boots[24], boots[974]
        rows.append({"region": name, "events": len(mags), "mc": mc, "n": n, "mean": round(mean, 6), "b": round(b, 4),
                     "lo": round(lo, 4), "hi": round(hi, 4)})
        print(f"{name:12} events {len(mags):6}  Mc {mc:.1f}  n {n:5}  mean {mean:.4f}  b {b:.3f}  95% [{lo:.3f}, {hi:.3f}]")
    q = lambda x: f"({round(x * 10000)} / 10000 : ℚ)"
    lines = [
        "/-",
        "Copyright (c) 2026 Alistair Johnson. All rights reserved.",
        "Released under Apache 2.0 license as described in the file LICENSE-APACHE.",
        "Authors: Alistair Johnson",
        "-/",
        "import Mathlib",
        "",
        "/-! The Swiss Seismological Service's catalogue, summarised (2010 to 2024, local magnitude): written by",
        "books/T-Theory/geophysics/sed_bvalues.py from the data; do not edit. Judged in `Data.lean`. -/",
        "",
        "namespace TTLib.Books.Geophysics.Catalogue",
        "",
        "/-- A region's summary: its events, its completeness magnitude, the events at or above it and their mean",
        "    magnitude, the maximum-likelihood b and its 95% bootstrap interval (each to four places). -/",
        "structure Region where",
        "  name : String",
        "  events : ℕ",
        "  mc : ℚ",
        "  n : ℕ",
        "  mean : ℚ",
        "  b : ℚ",
        "  lo : ℚ",
        "  hi : ℚ",
        "  deriving Inhabited",
        "",
    ]
    for r in rows:
        lines += [f"def {r['region']} : Region := ⟨\"{r['region']}\", {r['events']}, {q(r['mc'])}, {r['n']}, {q(r['mean'])}, "
                  f"{q(r['b'])}, {q(r['lo'])}, {q(r['hi'])}⟩", ""]
    lines += [f"def regions : List Region := [{', '.join(r['region'] for r in rows)}]"]
    lines += ["", "end TTLib.Books.Geophysics.Catalogue", ""]
    OUT_LEAN.write_text("\n".join(lines), encoding="utf-8", newline="\n")
    (CACHE / "summary.json").write_text(json.dumps(rows, indent=1) + "\n", encoding="utf-8", newline="\n")
    print(f"-> {OUT_LEAN.relative_to(U)}")


if __name__ == "__main__":
    main()
