#!/usr/bin/env python3
"""noise_ncf.py (ISS-176, chapter N): the Green's function between two Swiss stations, from their noise.

Moves and computes data; Lean decides (TTLib/Books/Geophysics/Noise.lean, written here, judged by
TTLib/Books/Geophysics/NoiseJudge.lean). Registered before any waveform was fetched (ISSUES.md, ISS-176, commit
37cf3bf6):

  stations    CH.MUTEZ (47.50647 N, 7.64884 E) and CH.PANIX (46.825743 N, 9.111708 E), channel LHZ (1 sample/s)
  period      1 to 31 January 2023, eida.ethz.ch fdsnws/dataselect
  processing  Bensen et al. (2007): per day demean, detrend, band-pass 0.1-0.2 Hz, one-bit normalisation, spectral
              whitening over the band; C(tau) = <u_MUTEZ(t) u_PANIX(t + tau)>, lags +-200 s, stacked over days
  windows     signal: apparent velocity d/|tau| 2.0-4.0 km/s; noise: the stack's RMS at |tau| 150-200 s
  SNR         the envelope's peak in a side's signal window over the noise RMS
  causal      positive lags: waves travelling from MUTEZ to PANIX (from the north-west)

Usage: python books/T-Theory/geophysics/noise_ncf.py   (the records cached in bld/geophysics/noise/)
"""
import math
import urllib.request
from pathlib import Path

import numpy as np
from obspy import UTCDateTime, read
from scipy.signal import hilbert

U = Path(__file__).resolve().parents[3]
CACHE = U / "bld" / "geophysics" / "noise"
OUT_LEAN = U / "TTLib" / "Books" / "Geophysics" / "Noise.lean"
OUT_CSV = CACHE / "stack.csv"
URL = ("https://eida.ethz.ch/fdsnws/dataselect/1/query?network=CH&station={sta}&channel=LHZ"
       "&starttime={t0}&endtime={t1}")
A, B = ("MUTEZ", 47.50647, 7.64884), ("PANIX", 46.825743, 9.111708)
DAYS = 31
FMIN, FMAX = 0.1, 0.2
MAXLAG = 200
VMIN, VMAX = 2.0, 4.0
NOISE = (150, 200)


def distance_km() -> float:
    la1, lo1, la2, lo2 = map(math.radians, (A[1], A[2], B[1], B[2]))
    h = math.sin((la2 - la1) / 2) ** 2 + math.cos(la1) * math.cos(la2) * math.sin((lo2 - lo1) / 2) ** 2
    return 2 * 6371.0 * math.asin(math.sqrt(h))


def day_record(sta: str, day: int) -> np.ndarray | None:
    CACHE.mkdir(parents=True, exist_ok=True)
    t0 = UTCDateTime(2023, 1, 1) + 86400 * day
    f = CACHE / f"{sta}-2023-01-{day + 1:02d}.mseed"
    if not f.exists():
        try:
            with urllib.request.urlopen(URL.format(sta=sta, t0=t0.isoformat(), t1=(t0 + 86400).isoformat()),
                                        timeout=300) as r:
                f.write_bytes(r.read())
        except Exception as e:
            print(f"  {sta} day {day + 1}: {e}")
            return None
    if f.stat().st_size == 0:
        return None
    st = read(str(f))
    st.merge(fill_value=0)
    tr = st[0]
    tr.trim(t0, t0 + 86400 - 1, pad=True, fill_value=0)
    if abs(tr.stats.sampling_rate - 1.0) > 1e-6 or tr.stats.npts != 86400:
        print(f"  {sta} day {day + 1}: {tr.stats.sampling_rate} Hz, {tr.stats.npts} samples; skipped")
        return None
    tr.detrend("demean")
    tr.detrend("linear")
    tr.filter("bandpass", freqmin=FMIN, freqmax=FMAX, corners=4, zerophase=True)
    x = np.sign(tr.data.astype(float))
    spec = np.fft.rfft(x)
    freqs = np.fft.rfftfreq(x.size, d=1.0)
    taper = np.zeros_like(freqs)
    band = (freqs >= FMIN) & (freqs <= FMAX)
    taper[band] = 1.0
    for lo, hi in ((FMIN - 0.02, FMIN), (FMAX, FMAX + 0.02)):
        ramp = (freqs > lo) & (freqs < hi)
        phase = (freqs[ramp] - lo) / (hi - lo)
        taper[ramp] = 0.5 - 0.5 * np.cos(np.pi * (phase if hi == FMIN else 1 - phase))
    white = np.exp(1j * np.angle(spec)) * taper
    return np.fft.irfft(white, n=x.size)


def xcorr(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    n = a.size + b.size
    c = np.fft.irfft(np.conj(np.fft.rfft(a, n)) * np.fft.rfft(b, n), n)
    c = np.concatenate([c[-MAXLAG:], c[:MAXLAG + 1]])
    return c / (np.linalg.norm(a) * np.linalg.norm(b))


def measure(stack: np.ndarray, d: float) -> dict:
    lags = np.arange(-MAXLAG, MAXLAG + 1)
    env = np.abs(hilbert(stack))
    noise = np.sqrt(np.mean(stack[(np.abs(lags) >= NOISE[0]) & (np.abs(lags) <= NOISE[1])] ** 2))
    lo, hi = d / VMAX, d / VMIN
    out = {"noise": noise}
    for side, sgn in (("causal", 1), ("acausal", -1)):
        half = (sgn * lags >= 1)
        k = np.argmax(np.where(half, env, -1))
        win = half & (np.abs(lags) >= lo) & (np.abs(lags) <= hi)
        kw = np.argmax(np.where(win, env, -1))
        out[side] = {"peak_lag": int(abs(lags[k])), "peak": float(env[k]), "win_lag": int(abs(lags[kw])),
                     "win_peak": float(env[kw]), "snr": float(env[kw] / noise)}
    return out


def main() -> None:
    d = distance_km()
    days, days5, stack, stack5 = 0, 0, np.zeros(2 * MAXLAG + 1), np.zeros(2 * MAXLAG + 1)
    for day in range(DAYS):
        a, b = day_record(A[0], day), day_record(B[0], day)
        if a is None or b is None:
            continue
        c = xcorr(a, b)
        stack += c
        if day < 5:
            stack5 += c
            days5 += 1
        days += 1
    full, first = measure(stack, d), measure(stack5, d)
    print(f"distance {d:.1f} km; {days} days stacked; signal window {d / VMAX:.1f}-{d / VMIN:.1f} s")
    for name, m in (("31 days", full), ("5 days", first)):
        for side in ("causal", "acausal"):
            s = m[side]
            print(f"{name:8} {side:8} side peak at {s['peak_lag']:4} s ({s['peak']:.4f}); in window at {s['win_lag']:3} s "
                  f"({s['win_peak']:.4f}), SNR {s['snr']:.1f}")
    lags = np.arange(-MAXLAG, MAXLAG + 1)
    OUT_CSV.write_text("lag_s,stack,envelope\n" + "".join(
        f"{l},{v:.6e},{e:.6e}\n" for l, v, e in zip(lags, stack / days, np.abs(hilbert(stack / days)))),
        encoding="utf-8", newline="\n")
    q = lambda x, k=10000: f"({round(x * k)} / {k} : ℚ)"
    side = lambda s: (f"⟨{s['peak_lag']}, {q(s['peak'], 1000000)}, {s['win_lag']}, {q(s['win_peak'], 1000000)}, "
                      f"{q(s['snr'], 100)}⟩")
    lines = [
        "/-",
        "Copyright (c) 2026 Alistair Johnson. All rights reserved.",
        "Released under Apache 2.0 license as described in the file LICENSE-APACHE.",
        "Authors: Alistair Johnson",
        "-/",
        "import Mathlib",
        "",
        "/-! Ambient noise between CH.MUTEZ and CH.PANIX, January 2023, summarised: written by",
        "    books/T-Theory/geophysics/noise_ncf.py from the records; do not edit. Judged in `NoiseJudge.lean`. -/",
        "",
        "namespace TTLib.Books.Geophysics.Noise",
        "",
        "/-- One side of a stacked cross-correlation: the lag (s) and size of its envelope's largest value over lags",
        "    1-200 s, the lag and size of its largest value inside the signal window, and that value over the noise RMS. -/",
        "structure Side where",
        "  peakLag : ℕ",
        "  peak : ℚ",
        "  winLag : ℕ",
        "  winPeak : ℚ",
        "  snr : ℚ",
        "  deriving Inhabited",
        "",
        "/-- A stack: its days, the stations' distance (km), and its two sides (causal: MUTEZ to PANIX). -/",
        "structure Stack where",
        "  days : ℕ",
        "  distance : ℚ",
        "  causal : Side",
        "  acausal : Side",
        "  deriving Inhabited",
        "",
        f"def month : Stack := ⟨{days}, {q(d, 10)}, {side(full['causal'])}, {side(full['acausal'])}⟩",
        "",
        f"def firstFive : Stack := ⟨{days5}, {q(d, 10)}, {side(first['causal'])}, {side(first['acausal'])}⟩",
        "",
        "end TTLib.Books.Geophysics.Noise",
        "",
    ]
    OUT_LEAN.write_text("\n".join(lines), encoding="utf-8", newline="\n")
    print(f"-> {OUT_LEAN.relative_to(U)}; {OUT_CSV.relative_to(U)}")


if __name__ == "__main__":
    main()
