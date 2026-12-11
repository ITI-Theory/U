#!/usr/bin/env python3
"""sed_sensitivity.py (ISS-176, chapter S): how much the Swiss b-values depend on the protocol.

Moves and computes data; Lean decides (TTLib/Books/Geophysics/Sensitivity.lean, written here, judged by
TTLib/Books/Geophysics/Data.lean). Registered before it was computed (ISSUES.md, ISS-176, commit dff47425), after
Prediction 1 had failed, so it cannot reverse that verdict. The catalogue, regions, bins and estimator are the pilot's
(sed_bvalues.py); the variants:

  mbs     Mc by b-value stability (Cao and Gao 2002; Woessner and Wiemer 2005): the smallest Mc whose b lies within
          Shi and Bolt's (1982) uncertainty of the mean b over Mc to Mc + 0.5
  gft     Mc by goodness of fit (Wiemer and Wyss 2000): the smallest Mc whose residual R is at most 10%; where no
          Mc meets it the variant is undefined for that region (registered without a fallback, so none is added)
  decl    the pilot's Mc (maximum curvature + 0.2) on the catalogue declustered by Gardner and Knopoff's (1974)
          windows, in the fitted form of van Stiphout, Zhuang and Marsan (2012); a smaller event inside a larger
          one's window, after it, is removed

Usage: python books/T-Theory/geophysics/sed_sensitivity.py   (reads the catalogue cached by sed_bvalues.py)
"""
import bisect
import math
import random
from datetime import datetime
from pathlib import Path

import sed_bvalues as pilot

U = pilot.U
OUT_LEAN = U / "TTLib" / "Books" / "Geophysics" / "Sensitivity.lean"
BIN = pilot.BIN
MIN_N = 50


def events() -> list[dict]:
    pilot.fetch()
    out = []
    for y in range(2010, 2025):
        for line in (pilot.CACHE / f"sed-{y}.txt").read_text(encoding="utf-8").splitlines():
            if line.startswith("#") or not line.strip():
                continue
            c = line.split("|")
            if len(c) < 14 or c[13].strip() != "earthquake" or not c[9].upper().startswith("ML") or not c[10]:
                continue
            t = datetime.fromisoformat(c[1].strip().rstrip("Z")[:26])
            out.append({"t": t.timestamp() / 86400.0, "lat": float(c[2]), "lon": float(c[3]),
                        "mag": round(round(float(c[10]) / BIN) * BIN, 1)})
    return out


def shi_bolt(mags: list[float], b: float) -> float:
    n = len(mags)
    mean = sum(mags) / n
    return 2.3 * b * b * math.sqrt(sum((m - mean) ** 2 for m in mags) / (n * (n - 1)))


def above(mags, mc):
    return [m for m in mags if m >= mc - 1e-9]


def candidates(mags):
    lo, hi = min(mags), max(mags)
    k = round(lo, 1)
    while k <= hi:
        if len(above(mags, k)) >= MIN_N:
            yield round(k, 1)
        k = round(k + BIN, 1)


def mc_mbs(mags: list[float]) -> float:
    for mc in candidates(mags):
        window = [round(mc + i * BIN, 1) for i in range(6)]
        if any(len(above(mags, w)) < MIN_N for w in window):
            break
        bs = [pilot.b_mle(mags, w)[0] for w in window]
        b = bs[0]
        if abs(sum(bs) / len(bs) - b) <= shi_bolt(above(mags, mc), b):
            return mc
    raise ValueError("no stable Mc")


def mc_gft(mags: list[float]) -> float | None:
    for mc in candidates(mags):
        sel = above(mags, mc)
        b = pilot.b_mle(mags, mc)[0]
        n = len(sel)
        bins: dict[float, int] = {}
        for m in sel:
            bins[m] = bins.get(m, 0) + 1
        top = max(sel)
        resid, k = 0.0, mc
        while k <= top + 1e-9:
            expect = n * 10 ** (-b * (k - mc)) * (1 - 10 ** (-b * BIN))
            resid += abs(bins.get(round(k, 1), 0) - expect)
            k = round(k + BIN, 1)
        if 100 * resid / n <= 10:
            return mc
    return None  # the registered criterion is never met: no fallback, the variant is undefined here


def gk_window(m: float) -> tuple[float, float]:
    km = 10 ** (0.1238 * m + 0.983)
    days = 10 ** (0.032 * m + 2.7389) if m >= 6.5 else 10 ** (0.5409 * m - 0.547)
    return km, days


def dist_km(a, b) -> float:
    la1, lo1, la2, lo2 = map(math.radians, (a["lat"], a["lon"], b["lat"], b["lon"]))
    h = math.sin((la2 - la1) / 2) ** 2 + math.cos(la1) * math.cos(la2) * math.sin((lo2 - lo1) / 2) ** 2
    return 2 * 6371.0 * math.asin(math.sqrt(h))


def decluster(evs: list[dict]) -> list[dict]:
    by_t = sorted(range(len(evs)), key=lambda i: evs[i]["t"])
    times = [evs[i]["t"] for i in by_t]
    removed = [False] * len(evs)
    for i in sorted(range(len(evs)), key=lambda i: -evs[i]["mag"]):
        if removed[i]:
            continue
        km, days = gk_window(evs[i]["mag"])
        a = bisect.bisect_right(times, evs[i]["t"])
        z = bisect.bisect_right(times, evs[i]["t"] + days)
        for j in by_t[a:z]:
            if not removed[j] and evs[j]["mag"] <= evs[i]["mag"] and dist_km(evs[i], evs[j]) <= km:
                removed[j] = True
    return [e for e, r in zip(evs, removed) if not r]


def row(name, variant, mags, mc, rng):
    b, n, mean = pilot.b_mle(mags, mc)
    sel = above(mags, mc)
    boots = sorted(pilot.b_mle([rng.choice(sel) for _ in sel], mc)[0] for _ in range(1000))
    r = {"region": name, "variant": variant, "events": len(mags), "mc": mc, "n": n, "mean": round(mean, 6),
         "b": round(b, 4), "lo": round(boots[24], 4), "hi": round(boots[974], 4)}
    print(f"{variant:5} {name:12} events {len(mags):6}  Mc {mc:.1f}  n {n:5}  b {b:.3f}  95% [{r['lo']:.3f}, {r['hi']:.3f}]")
    return r


def main() -> None:
    evs = events()
    decl = decluster(evs)
    print(f"catalogue {len(evs)} events; declustered {len(decl)} ({len(evs) - len(decl)} removed)")
    rng = random.Random(20261211)
    rows, undefined = [], []
    for name, (la0, la1, lo0, lo1) in pilot.REGIONS.items():
        inside = lambda e: la0 <= e["lat"] <= la1 and lo0 <= e["lon"] <= lo1
        mags = [e["mag"] for e in evs if inside(e)]
        dmags = [e["mag"] for e in decl if inside(e)]
        rows.append(row(name, "mbs", mags, mc_mbs(mags), rng))
        mc = mc_gft(mags)
        if mc is None:
            undefined.append(f"gft-{name}")
            print(f"gft   {name:12} no Mc with R <= 10%: undefined")
        else:
            rows.append(row(name, "gft", mags, mc, rng))
        rows.append(row(name, "decl", dmags, pilot.mc_maxc(dmags), rng))
    q = lambda x: f"({round(x * 10000)} / 10000 : ℚ)"
    lines = [
        "/-",
        "Copyright (c) 2026 Alistair Johnson. All rights reserved.",
        "Released under Apache 2.0 license as described in the file LICENSE-APACHE.",
        "Authors: Alistair Johnson",
        "-/",
        "import TTLib.Books.Geophysics.Catalogue",
        "",
        "/-! The sensitivity study, summarised: the Swiss catalogue under three registered variants (Mc by b-value",
        "    stability, Mc by goodness of fit, the catalogue declustered); written by",
        "    books/T-Theory/geophysics/sed_sensitivity.py; do not edit. Judged in `Data.lean`. -/",
        "",
        "namespace TTLib.Books.Geophysics.Sensitivity",
        "",
        "open TTLib.Books.Geophysics.Catalogue",
        "",
        f"/-- The catalogue's events, and those left after declustering. -/",
        f"def catalogued : ℕ := {len(evs)}",
        f"def declustered : ℕ := {len(decl)}",
        "",
    ]
    for r in rows:
        lines += [f"def {r['variant']}_{r['region']} : Region := ⟨\"{r['variant']}-{r['region']}\", {r['events']}, "
                  f"{q(r['mc'])}, {r['n']}, {q(r['mean'])}, {q(r['b'])}, {q(r['lo'])}, {q(r['hi'])}⟩", ""]
    lines += ["/-- The variants whose registered criterion is never met in a region: no Mc, no b. -/",
              "def undefinedVariants : List String := [" + ", ".join(f'"{u}"' for u in undefined) + "]", ""]
    lines += ["end TTLib.Books.Geophysics.Sensitivity", ""]
    OUT_LEAN.write_text("\n".join(lines), encoding="utf-8", newline="\n")
    print(f"-> {OUT_LEAN.relative_to(U)}")


if __name__ == "__main__":
    main()
