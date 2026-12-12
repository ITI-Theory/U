"""c_cwi.py: the crust's memory measured, dv/v against rain at CH.WGT and Glarus (ISS-176, chapter C; registered 4bd53660).

Passive image interferometry (Sens-Schoenfelder and Wegler 2006) at one station: per day and component, demean,
detrend, 5% taper, band-pass 0.1-0.4 Hz, sign-bit; the three cross-component correlations (Z-N, Z-E, N-E) of 1-hour
windows stacked per day; the reference the mean of all days; dv/v by stretching (+-1%, step 0.01%) of the coda, lags
10-60 s on both sides, the three pairs averaged; a day kept if its best stretching correlation is at least 0.5 in all
three pairs. Then least squares on the kept days, each model with a constant and an annual sinusoid: M0 no rain; M1 +
a (rain * e^(-t/tau)), tau on 1..200 days; M2 + a rain the same day. AIC = n ln(RSS/n) + 2p. Out of sample: fitted on
2021-2022, predicting 2023.

Not in the registration, needed to run it (stated in the record): the waveforms are fetched a month at a time and cut
into UTC days; the rain convolution starts on 2020-01-01, a year before the first day, so the kernel has its history.

Writes TTLib/Books/Geophysics/Coda.lean (judged in CJudge.lean). Moves data; decides nothing.
Usage: python books/T-Theory/geophysics/c_cwi.py   (waveforms cached in bld/geophysics/cwi/)
"""
import csv
import io
import math
import urllib.request
from datetime import date, timedelta
from pathlib import Path

import numpy as np
from obspy import UTCDateTime, read

U = Path(__file__).resolve().parents[3]
CACHE = U / "bld" / "geophysics" / "cwi"
OUT = U / "TTLib" / "Books" / "Geophysics" / "Coda.lean"
STA = "WGT"
URL = ("https://eida.ethz.ch/fdsnws/dataselect/1/query?network=CH&station=WGT&channel={ch}"
       "&starttime={t0}&endtime={t1}")
RAIN_URL = "https://data.geo.admin.ch/ch.meteoschweiz.ogd-smn/gla/ogd-smn_gla_d_historical.csv"
RAIN_RECENT = "https://data.geo.admin.ch/ch.meteoschweiz.ogd-smn/gla/ogd-smn_gla_d_recent.csv"
D0, D1 = date(2021, 1, 1), date(2023, 12, 31)
SPIN = date(2020, 1, 1)
FMIN, FMAX = 0.1, 0.4
WIN = 3600
MAXLAG = 70
CODA = (10, 60)
EPS = np.round(np.arange(-0.01, 0.01 + 1e-9, 0.0001), 6)
CCMIN = 0.5
PAIRS = [("Z", "N"), ("Z", "E"), ("N", "E")]


def month_starts():
    d = date(D0.year, D0.month, 1)
    while d <= D1:
        yield d
        d = date(d.year + (d.month == 12), d.month % 12 + 1, 1)


def fetch_month(ch: str, m: date) -> Path | None:
    CACHE.mkdir(parents=True, exist_ok=True)
    f = CACHE / f"{STA}-{ch}-{m:%Y-%m}.mseed"
    if not f.exists():
        nxt = date(m.year + (m.month == 12), m.month % 12 + 1, 1)
        url = URL.format(ch=ch, t0=f"{m.isoformat()}T00:00:00", t1=f"{nxt.isoformat()}T00:00:00")
        try:
            with urllib.request.urlopen(url, timeout=600) as r:
                f.write_bytes(r.read())
        except Exception as e:
            print(f"  {ch} {m:%Y-%m}: {e}")
            f.write_bytes(b"")
    return f if f.stat().st_size > 0 else None


def day_series(streams: dict, day: date) -> dict | None:
    """The three components for one UTC day, preprocessed as registered, or None."""
    t0 = UTCDateTime(day.year, day.month, day.day)
    out = {}
    for comp in "ZNE":
        st = streams.get((comp, day.year, day.month))
        if st is None:
            return None
        tr = st.slice(t0, t0 + 86400 - 1).copy()
        if len(tr) == 0:
            return None
        tr.merge(fill_value=0)
        tr = tr[0]
        tr.trim(t0, t0 + 86400 - 1, pad=True, fill_value=0)
        if abs(tr.stats.sampling_rate - 1.0) > 1e-6 or tr.stats.npts != 86400:
            return None
        tr.detrend("demean")
        tr.detrend("linear")
        tr.taper(0.05)
        tr.filter("bandpass", freqmin=FMIN, freqmax=FMAX, corners=4, zerophase=True)
        out[comp] = np.sign(tr.data.astype(float))
    return out


def day_ccf(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    """The 1-hour windows' cross-correlations, stacked: lags -MAXLAG..MAXLAG s."""
    acc = np.zeros(2 * MAXLAG + 1)
    n = 2 * WIN
    for k in range(0, 86400, WIN):
        x, y = a[k:k + WIN], b[k:k + WIN]
        if not x.any() or not y.any():
            continue
        c = np.fft.irfft(np.conj(np.fft.rfft(x, n)) * np.fft.rfft(y, n), n)
        acc += np.concatenate([c[-MAXLAG:], c[:MAXLAG + 1]])
    nrm = np.linalg.norm(acc)
    return acc / nrm if nrm > 0 else acc


LAGS = np.arange(-MAXLAG, MAXLAG + 1, dtype=float)
CODA_MASK = (np.abs(LAGS) >= CODA[0]) & (np.abs(LAGS) <= CODA[1])


def stretch(ref: np.ndarray, cur: np.ndarray) -> tuple[float, float]:
    """The stretching factor eps maximising the coda correlation of cur(t) with ref(t (1 + eps)): dv/v = eps."""
    t = LAGS[CODA_MASK]
    c = cur[CODA_MASK]
    c = (c - c.mean()) / (c.std() + 1e-30)
    best = (-2.0, 0.0)
    for e in EPS:
        r = np.interp(t * (1 + e), LAGS, ref)
        r = (r - r.mean()) / (r.std() + 1e-30)
        cc = float(np.mean(r * c))
        if cc > best[0]:
            best = (cc, float(e))
    return best[1], best[0]


def rain_series() -> dict:
    rain = {}
    for url in (RAIN_URL, RAIN_RECENT):
        txt = urllib.request.urlopen(url, timeout=300).read().decode("latin-1")
        rows = list(csv.DictReader(io.StringIO(txt), delimiter=";"))
        for r in rows:
            d = r["reference_timestamp"][:10]
            dd = date(int(d[6:10]), int(d[3:5]), int(d[0:2])) if "." in d else date.fromisoformat(d)
            v = r.get("rre150d0", "")
            if v not in ("", "-"):
                rain[dd] = float(v)
    return rain


def fit(y, cols):
    X = np.column_stack(cols)
    beta, *_ = np.linalg.lstsq(X, y, rcond=None)
    rss = float(np.sum((y - X @ beta) ** 2))
    return beta, rss


def aic(rss, n, p):
    return n * math.log(rss / n) + 2 * p


def main():
    days = [D0 + timedelta(k) for k in range((D1 - D0).days + 1)]
    streams = {}
    for m in month_starts():
        for comp in "ZNE":
            f = fetch_month(f"LH{comp}", m)
            if f is not None:
                st = read(str(f))
                streams[(comp, m.year, m.month)] = st
        print(f"  {m:%Y-%m} fetched")
    ccfs = {}
    for d in days:
        x = day_series(streams, d)
        if x is None:
            continue
        ccfs[d] = [day_ccf(x[a], x[b]) for a, b in PAIRS]
    print(f"days with data: {len(ccfs)} of {len(days)}")
    refs = [np.mean([v[i] for v in ccfs.values()], axis=0) for i in range(3)]
    dvv, kept = {}, []
    for d, v in ccfs.items():
        res = [stretch(refs[i], v[i]) for i in range(3)]
        if all(cc >= CCMIN for _, cc in res):
            dvv[d] = float(np.mean([e for e, _ in res]))
            kept.append(d)
    n_all, n_kept = len(days), len(kept)
    print(f"kept: {n_kept} of {n_all}")
    rain = rain_series()
    rdays = [SPIN + timedelta(k) for k in range((D1 - SPIN).days + 1)]
    P = np.array([rain.get(d, 0.0) for d in rdays])
    missing = sum(1 for d in rdays if d not in rain)
    idx = {d: k for k, d in enumerate(rdays)}

    def design(sel, tau=None, same=False):
        t = np.array([(d - D0).days for d in sel], dtype=float)
        cols = [np.ones_like(t), np.cos(2 * np.pi * t / 365.25), np.sin(2 * np.pi * t / 365.25)]
        if tau is not None:
            kern = np.exp(-np.arange(0, len(rdays)) / tau)
            conv = np.convolve(P, kern)[:len(rdays)]
            cols.append(np.array([conv[idx[d]] for d in sel]))
        if same:
            cols.append(np.array([P[idx[d]] for d in sel]))
        return cols

    def models(sel):
        y = np.array([dvv[d] for d in sel])
        _, r0 = fit(y, design(sel))
        best = None
        for tau in range(1, 201):
            b, r = fit(y, design(sel, tau=tau))
            if best is None or r < best[1]:
                best = (tau, r, float(b[3]))
        _, r2 = fit(y, design(sel, same=True))
        return y, r0, best, r2

    y, r0, (tau, r1, a), r2 = models(kept)
    n = len(y)
    aic0, aic1, aic2 = aic(r0, n, 3), aic(r1, n, 5), aic(r2, n, 4)
    print(f"AIC: M0 {aic0:.1f}, M1 {aic1:.1f} (tau {tau} d, a {a:.3e}), M2 {aic2:.1f}")
    train = [d for d in kept if d.year <= 2022]
    test = [d for d in kept if d.year == 2023]
    yt = np.array([dvv[d] for d in train])
    b0, _ = fit(yt, design(train))
    b1, _ = fit(yt, design(train, tau=tau))
    ytest = np.array([dvv[d] for d in test])
    rms0 = float(np.sqrt(np.mean((ytest - np.column_stack(design(test)) @ b0) ** 2)))
    rms1 = float(np.sqrt(np.mean((ytest - np.column_stack(design(test, tau=tau)) @ b1) ** 2)))
    print(f"out of sample 2023: RMS M0 {rms0:.3e}, M1 {rms1:.3e} ({len(test)} days)")
    amp = float(np.std(y))

    def q(x, d=4):
        return f"({int(round(x * 10 ** d))} / {10 ** d} : ℚ)"

    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Geophysics: chapter C's record (ISS-176), written by books/T-Theory/geophysics/c_cwi.py on {date.today()}

dv/v at CH.WGT (LHZ/LHN/LHE, 0.1-0.4 Hz, single-station cross-components, stretching of the 10-60 s coda) against
MeteoSwiss daily rain at Glarus (GLA), 2021-2023. Registered before any waveform was fetched (ISSUES.md, ISS-176,
commit 4bd53660); judged in `CJudge`. AIC values and RMS errors scaled as stated; dv/v in parts per million. Not in the
registration, stated: month-long fetches cut into UTC days; the rain convolution begun on 2020-01-01 ({missing} of its
days had no rain value and count as dry). Generated: do not edit.
-/

namespace TTLib.Books.Geophysics.Coda

/-- Days in 2021-2023, and the days kept (best stretching correlation at least 0.5 in all three pairs). -/
def days : ℕ := {n_all}
def kept : ℕ := {n_kept}

/-- AIC of the three models on the kept days: M0 no rain, M1 rain with an exponential memory, M2 rain the same day. -/
def aicM0 : ℚ := {q(aic0, 2)}
def aicM1 : ℚ := {q(aic1, 2)}
def aicM2 : ℚ := {q(aic2, 2)}

/-- M1's memory time (days, the grid's best) and its rain coefficient, dv/v per mm in parts per billion. -/
def tau : ℕ := {tau}
def aRain : ℚ := {q(a * 1e9, 3)}

/-- Out of sample (fitted 2021-2022, predicting 2023's {len(test)} kept days): RMS errors, dv/v in parts per million. -/
def rmsM0 : ℚ := {q(rms0 * 1e6, 3)}
def rmsM1 : ℚ := {q(rms1 * 1e6, 3)}

/-- The spread of dv/v over the kept days, parts per million. -/
def spread : ℚ := {q(amp * 1e6, 3)}

end TTLib.Books.Geophysics.Coda
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print(f"wrote {OUT}")


if __name__ == "__main__":
    main()
