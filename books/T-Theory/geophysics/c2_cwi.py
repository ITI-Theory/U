"""c2_cwi.py: the crust's memory at 1-5 Hz, dv/v against rain at CH.WGT and Glarus (ISS-176, chapter C2; registered
ed653d7d).

As c_cwi.py but: HHZ/HHN/HHE (registered as 100 sps; WGT's are 200 sps, decimated to the same 20 sps), 00:00-04:00 UTC each day, 2021-2023; per hour and component demean, detrend, 5%
taper, band-pass 1-5 Hz, decimate to 20 sps, sign-bit; the three cross-component correlations of the four hours stacked
per day; the stretching stack for day d the mean of days d-2..d+2; the reference the mean of all days; dv/v by
stretching (+-1%, step 0.01%) of the coda, lags 4-20 s on both sides; a day kept if its best correlation is at least
0.5 in all three pairs. Models and C1-C4 as in C, AIC with n/5 effective days.

Writes TTLib/Books/Geophysics/Coda2.lean (judged in C2Judge.lean). Moves data; decides nothing.
"""
import math
import urllib.request
from datetime import date, timedelta
from pathlib import Path

import numpy as np
from obspy import UTCDateTime, read

import c_cwi as C

U = C.U
CACHE = U / "bld" / "geophysics" / "cwi2"
OUT = U / "TTLib" / "Books" / "Geophysics" / "Coda2.lean"
URL = ("https://eida.ethz.ch/fdsnws/dataselect/1/query?network=CH&station=WGT&channel={ch}"
       "&starttime={t0}&endtime={t1}")
FMIN, FMAX, SPS = 1.0, 5.0, 20
HOURS = 4
MAXLAG = 25 * SPS
CODA = (4, 20)
LAGS = np.arange(-MAXLAG, MAXLAG + 1) / SPS
MASK = (np.abs(LAGS) >= CODA[0]) & (np.abs(LAGS) <= CODA[1])
PAIRS = [("Z", "N"), ("Z", "E"), ("N", "E")]


def fetch(comp: str, d: date) -> Path | None:
    CACHE.mkdir(parents=True, exist_ok=True)
    f = CACHE / f"WGT-HH{comp}-{d.isoformat()}.mseed"
    if not f.exists():
        url = URL.format(ch=f"HH{comp}", t0=f"{d.isoformat()}T00:00:00", t1=f"{d.isoformat()}T{HOURS:02d}:00:00")
        try:
            with urllib.request.urlopen(url, timeout=300) as r:
                f.write_bytes(r.read())
        except Exception as e:
            print(f"  {comp} {d}: {e}", flush=True)
            f.write_bytes(b"")
    return f if f.stat().st_size > 0 else None


def hours(d: date) -> dict | None:
    """Per component, the four hours, each preprocessed as registered: a list of arrays (20 sps), or None."""
    out = {}
    t0 = UTCDateTime(d.year, d.month, d.day)
    for comp in "ZNE":
        f = fetch(comp, d)
        if f is None:
            return None
        st = read(str(f))
        st.merge(fill_value=0)
        tr = st[0]
        rate = tr.stats.sampling_rate
        if abs(rate / SPS - round(rate / SPS)) > 1e-6:
            return None
        factor = int(round(rate / SPS))
        segs = []
        for h in range(HOURS):
            x = tr.slice(t0 + 3600 * h, t0 + 3600 * (h + 1) - 0.01).copy()
            if x.stats.npts < 3600 * rate * 0.9:
                segs.append(None)
                continue
            x.detrend("demean")
            x.detrend("linear")
            x.taper(0.05)
            x.filter("bandpass", freqmin=FMIN, freqmax=FMAX, corners=4, zerophase=True)
            x.decimate(factor, no_filter=True)
            segs.append(np.sign(x.data[:3600 * SPS].astype(float)))
        out[comp] = segs
    return out


def ccf(a, b):
    n = 2 * len(a)
    c = np.fft.irfft(np.conj(np.fft.rfft(a, n)) * np.fft.rfft(b, n), n)
    return np.concatenate([c[-MAXLAG:], c[:MAXLAG + 1]])


def day_ccfs(h):
    res = []
    for a, b in PAIRS:
        acc = np.zeros(2 * MAXLAG + 1)
        k = 0
        for x, y in zip(h[a], h[b]):
            if x is None or y is None or len(x) != len(y) or not x.any() or not y.any():
                continue
            acc += ccf(x, y)
            k += 1
        if k == 0:
            return None
        res.append(acc / (np.linalg.norm(acc) or 1))
    return res


def stretch(ref, cur):
    t = LAGS[MASK]
    c = cur[MASK]
    c = (c - c.mean()) / (c.std() + 1e-30)
    best = (-2.0, 0.0)
    for e in C.EPS:
        r = np.interp(t * (1 + e), LAGS, ref)
        r = (r - r.mean()) / (r.std() + 1e-30)
        cc = float(np.mean(r * c))
        if cc > best[0]:
            best = (cc, float(e))
    return best[1], best[0]


def main():
    days = [C.D0 + timedelta(k) for k in range((C.D1 - C.D0).days + 1)]
    daily = {}
    for i, d in enumerate(days):
        h = hours(d)
        if h is not None:
            v = day_ccfs(h)
            if v is not None:
                daily[d] = v
        if i % 30 == 0:
            print(f"  {d}: {len(daily)} days with correlations", flush=True)
    print(f"days with data: {len(daily)} of {len(days)}", flush=True)
    stacks = {}
    for d in daily:
        win = [daily[d + timedelta(k)] for k in range(-2, 3) if d + timedelta(k) in daily]
        stacks[d] = [np.mean([w[i] for w in win], axis=0) for i in range(3)]
    refs = [np.mean([v[i] for v in stacks.values()], axis=0) for i in range(3)]
    dvv, kept = {}, []
    for d, v in stacks.items():
        res = [stretch(refs[i], v[i]) for i in range(3)]
        if all(cc >= C.CCMIN for _, cc in res):
            dvv[d] = float(np.mean([e for e, _ in res]))
            kept.append(d)
    kept.sort()
    print(f"kept: {len(kept)} of {len(days)}", flush=True)
    rain = C.rain_series()
    rdays = [C.SPIN + timedelta(k) for k in range((C.D1 - C.SPIN).days + 1)]
    P = np.array([rain.get(d, 0.0) for d in rdays])
    idx = {d: k for k, d in enumerate(rdays)}

    def design(sel, tau=None, same=False):
        t = np.array([(d - C.D0).days for d in sel], dtype=float)
        cols = [np.ones_like(t), np.cos(2 * np.pi * t / 365.25), np.sin(2 * np.pi * t / 365.25)]
        if tau is not None:
            conv = np.convolve(P, np.exp(-np.arange(len(rdays)) / tau))[:len(rdays)]
            cols.append(np.array([conv[idx[d]] for d in sel]))
        if same:
            cols.append(np.array([P[idx[d]] for d in sel]))
        return cols

    y = np.array([dvv[d] for d in kept])
    n_eff = len(y) / 5

    def aic(rss, p):
        return n_eff * math.log(rss / len(y)) + 2 * p

    _, r0 = C.fit(y, design(kept))
    best = None
    for tau in range(1, 201):
        b, r = C.fit(y, design(kept, tau=tau))
        if best is None or r < best[1]:
            best = (tau, r, float(b[3]))
    tau, r1, a = best
    _, r2 = C.fit(y, design(kept, same=True))
    aic0, aic1, aic2 = aic(r0, 3), aic(r1, 5), aic(r2, 4)
    print(f"AIC (n_eff {n_eff:.1f}): M0 {aic0:.2f}, M1 {aic1:.2f} (tau {tau} d, a {a:.3e}), M2 {aic2:.2f}", flush=True)
    train = [d for d in kept if d.year <= 2022]
    test = [d for d in kept if d.year == 2023]
    yt = np.array([dvv[d] for d in train])
    b0, _ = C.fit(yt, design(train))
    b1, _ = C.fit(yt, design(train, tau=tau))
    ytest = np.array([dvv[d] for d in test])
    rms0 = float(np.sqrt(np.mean((ytest - np.column_stack(design(test)) @ b0) ** 2))) if test else float("nan")
    rms1 = float(np.sqrt(np.mean((ytest - np.column_stack(design(test, tau=tau)) @ b1) ** 2))) if test else float("nan")
    print(f"out of sample 2023: RMS M0 {rms0:.3e}, M1 {rms1:.3e} ({len(test)} days)", flush=True)
    spread = float(np.std(y))

    def q(x, d=4):
        return f"({int(round(x * 10 ** d))} / {10 ** d} : ℚ)"

    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Geophysics: chapter C2's record (ISS-176), written by books/T-Theory/geophysics/c2_cwi.py on {date.today()}

dv/v at CH.WGT (HHZ/HHN/HHE, 1-5 Hz, nights 00:00-04:00 UTC, 5-day stacks, stretching of the 4-20 s coda) against
MeteoSwiss daily rain at Glarus, 2021-2023. Registered before the waveforms were fetched (ISSUES.md, ISS-176, commit
ed653d7d); judged in `C2Judge`. AIC with n/5 effective days; dv/v in parts per million. Generated: do not edit.
-/

namespace TTLib.Books.Geophysics.Coda2

def days : ℕ := {len(days)}
def kept : ℕ := {len(kept)}
def aicM0 : ℚ := {q(aic0, 2)}
def aicM1 : ℚ := {q(aic1, 2)}
def aicM2 : ℚ := {q(aic2, 2)}
def tau : ℕ := {tau}
/-- M1's rain coefficient, dv/v per mm, parts per billion. -/
def aRain : ℚ := {q(a * 1e9, 3)}
/-- Out of sample, 2023's {len(test)} kept days: RMS errors, parts per million. -/
def rmsM0 : ℚ := {q(rms0 * 1e6, 3)}
def rmsM1 : ℚ := {q(rms1 * 1e6, 3)}
/-- The spread of dv/v over the kept days, parts per million. -/
def spread : ℚ := {q(spread * 1e6, 3)}

end TTLib.Books.Geophysics.Coda2
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print(f"wrote {OUT}", flush=True)


if __name__ == "__main__":
    main()
