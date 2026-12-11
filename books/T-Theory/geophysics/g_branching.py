#!/usr/bin/env python3
"""g_branching.py (ISS-176, chapter G): Prediction 3 made testable, b against the branching operator's gap.

Moves and computes data; Lean decides (TTLib/Books/Geophysics/Branching.lean, written here, judged by
TTLib/Books/Geophysics/GapJudge.lean, which also recomputes Spearman's rho from the units' values). Registered before
it was computed (ISSUES.md, ISS-176, commit a0bd45ad):

  operator    the triggering operator of a branching (Hawkes, ETAS) model; spectral radius n (Hawkes 1971); gap 1 - n
  n           the fraction of clustered events by Zaliapin and Ben-Zion's (2013) nearest-neighbour proximity
              eta = t r^1.6 10^(-M_parent) (t years, r km), clustered where log10 eta is below the threshold at which a
              two-component Gaussian mixture on log10 eta, fitted once to the whole catalogue, crosses
  events      the pilot's catalogue at M >= 1.6; b by Aki-Utsu at Mc 1.6
  units       cells 0.5 deg lat x 0.75 deg lon from 45.7 N, 5.8 E with >= 80 events; the years 2010-2024
  test        Spearman's rho between b and 1 - n, one-sided permutation p (10,000 permutations, seed fixed)
  detail      epicentral distances are floored at 0.1 km (the catalogue's location precision), so that events at one
              epicentre do not give log10 eta = -infinity; fixed before any result was seen

Usage: python books/T-Theory/geophysics/g_branching.py   (reads the catalogue cached by sed_bvalues.py)
"""
import math
import random
from datetime import datetime, timezone

import numpy as np

import sed_bvalues as pilot
import sed_sensitivity as sens

U = pilot.U
OUT_LEAN = U / "TTLib" / "Books" / "Geophysics" / "Branching.lean"
MMIN, DF, BFIX, RMIN = 1.6, 1.6, 1.0, 0.1
LAT0, LON0, DLAT, DLON, MIN_EVENTS = 45.7, 5.8, 0.5, 0.75, 80
PERMS, SEED = 10000, 20261211


def proximity(evs):
    t = np.array([e["t"] for e in evs]) / 365.25
    la = np.radians([e["lat"] for e in evs])
    lo = np.radians([e["lon"] for e in evs])
    m = np.array([e["mag"] for e in evs])
    logeta = np.full(len(evs), np.nan)
    for j in range(1, len(evs)):
        dt = t[j] - t[:j]
        h = np.sin((la[j] - la[:j]) / 2) ** 2 + np.cos(la[j]) * np.cos(la[:j]) * np.sin((lo[j] - lo[:j]) / 2) ** 2
        r = np.maximum(2 * 6371.0 * np.arcsin(np.sqrt(h)), RMIN)
        ok = dt > 0
        if not ok.any():
            continue
        le = np.log10(dt[ok]) + DF * np.log10(r[ok]) - BFIX * m[:j][ok]
        logeta[j] = le.min()
    return logeta


def mixture_threshold(x):
    x = x[np.isfinite(x)]
    w, mu, sd = np.array([0.5, 0.5]), np.percentile(x, [25, 75]).astype(float), np.array([x.std(), x.std()])
    for _ in range(500):
        dens = w * np.exp(-0.5 * ((x[:, None] - mu) / sd) ** 2) / (sd * math.sqrt(2 * math.pi))
        g = dens / dens.sum(axis=1, keepdims=True)
        w = g.mean(axis=0)
        mu = (g * x[:, None]).sum(axis=0) / g.sum(axis=0)
        sd = np.sqrt((g * (x[:, None] - mu) ** 2).sum(axis=0) / g.sum(axis=0))
    lo, hi = sorted(range(2), key=lambda k: mu[k])
    grid = np.linspace(mu[lo], mu[hi], 20001)
    f = lambda k: w[k] * np.exp(-0.5 * ((grid - mu[k]) / sd[k]) ** 2) / sd[k]
    cross = grid[np.argmin(np.abs(f(lo) - f(hi)))]
    return float(cross), (mu[lo], sd[lo], w[lo]), (mu[hi], sd[hi], w[hi])


def b_at(mags):
    return pilot.b_mle(mags, MMIN)[0]


def ranks(v):
    order = sorted(range(len(v)), key=lambda i: v[i])
    r = [0] * len(v)
    for k, i in enumerate(order):
        r[i] = k + 1
    return r


def spearman(x, y):
    rx, ry = ranks(x), ranks(y)
    n = len(x)
    return 1 - 6 * sum((a - b) ** 2 for a, b in zip(rx, ry)) / (n * (n * n - 1))


def perm_p(x, y, rng):
    rho = spearman(x, y)
    hits = 0
    y = list(y)
    for _ in range(PERMS):
        rng.shuffle(y)
        if spearman(x, y) >= rho:
            hits += 1
    return rho, (hits + 1) / (PERMS + 1)


def main():
    evs = sorted((e for e in sens.events() if e["mag"] >= MMIN - 1e-9), key=lambda e: e["t"])
    logeta = proximity(evs)
    thr, comp_lo, comp_hi = mixture_threshold(logeta)
    clustered = [bool(np.isfinite(v) and v < thr) for v in logeta]
    print(f"{len(evs)} events at M >= {MMIN}; threshold log10 eta0 = {thr:.3f}; clustered {sum(clustered)} "
          f"({sum(clustered) / len(evs):.3f}); modes {comp_lo[0]:.2f} (w {comp_lo[2]:.2f}), {comp_hi[0]:.2f} (w {comp_hi[2]:.2f})")
    units = {"cell": {}, "year": {}}
    for e, c in zip(evs, clustered):
        i, j = int((e["lat"] - LAT0) // DLAT), int((e["lon"] - LON0) // DLON)
        units["cell"].setdefault(f"c{i}{j}", []).append((e["mag"], c))
        y = datetime.fromtimestamp(e["t"] * 86400, tz=timezone.utc).year
        units["year"].setdefault(f"y{y}", []).append((e["mag"], c))
    rng = random.Random(SEED)
    rows, tests = [], {}
    for kind in ("cell", "year"):
        kept = {k: v for k, v in sorted(units[kind].items()) if kind == "year" or len(v) >= MIN_EVENTS}
        bs, gaps = [], []
        for k, v in kept.items():
            b = b_at([m for m, _ in v])
            n = sum(c for _, c in v) / len(v)
            rows.append([kind, k, len(v), sum(c for _, c in v), round(b, 4)])
            bs.append(round(b, 4))
            gaps.append(1 - n)
            print(f"{kind} {k}: events {len(v):4}  clustered {sum(c for _, c in v):4}  n {n:.3f}  gap {1 - n:.3f}  b {b:.3f}")
        rho, p = perm_p(bs, gaps, rng)
        for row, rb, rg in zip([r for r in rows if r[0] == kind], ranks(bs), ranks(gaps)):
            row += [rb, rg]
        tests[kind] = (rho, p, len(kept))
        print(f"{kind}s: {len(kept)} units, Spearman rho {rho:.3f}, one-sided p {p:.4f}")
    q = lambda x, k=10000: f"({round(x * k)} / {k} : ℚ)"
    lines = [
        "/-",
        "Copyright (c) 2026 Alistair Johnson. All rights reserved.",
        "Released under Apache 2.0 license as described in the file LICENSE-APACHE.",
        "Authors: Alistair Johnson",
        "-/",
        "import Mathlib",
        "",
        "/-! Chapter G's record: the Swiss catalogue at M ≥ 1.6, each unit's events, clustered events and b, and the",
        "    permutation p-values; written by books/T-Theory/geophysics/g_branching.py; do not edit. Judged in",
        "    `GapJudge.lean`, which recomputes Spearman's rho from the units. -/",
        "",
        "namespace TTLib.Books.Geophysics.Branching",
        "",
        "/-- A unit (a cell or a year): its events, those clustered, its b, and its ranks among its kind by b and by the",
        "    gap 1 - clustered / events (checked against the values in `GapJudge`). -/",
        "structure Group where",
        "  name : String",
        "  events : ℕ",
        "  clustered : ℕ",
        "  b : ℚ",
        "  rb : ℕ",
        "  rg : ℕ",
        "  deriving Inhabited",
        "",
        f"/-- The events at M ≥ 1.6, those clustered, and the threshold log₁₀ η₀ the mixture gave. -/",
        f"def events : ℕ := {len(evs)}",
        f"def clusteredEvents : ℕ := {sum(clustered)}",
        f"def threshold : ℚ := {q(thr)}",
        "",
    ]
    for kind in ("cell", "year"):
        us = [r for r in rows if r[0] == kind]
        lines.append(f"def {kind}s : List Group := [")
        lines.append(",\n".join(f"  ⟨\"{k}\", {n}, {c}, {q(b)}, {rb}, {rg}⟩" for _, k, n, c, b, rb, rg in us) + "]")
        lines.append("")
        rho, p, _ = tests[kind]
        lines += [f"/-- The one-sided permutation p for the {kind}s (10,000 permutations, seed fixed). -/",
                  f"def {kind}P : ℚ := {q(p)}", ""]
    lines += ["end TTLib.Books.Geophysics.Branching", ""]
    OUT_LEAN.write_text("\n".join(lines), encoding="utf-8", newline="\n")
    print(f"-> {OUT_LEAN.relative_to(U)}")


if __name__ == "__main__":
    main()
