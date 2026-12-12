#!/usr/bin/env python3
"""w_hv.py (ISS-176, chapter W): basin response in the Linth and Seez valleys, H/V from ambient noise.

Moves and computes data; Lean decides (TTLib/Books/Geophysics/Basins.lean, written here, judged by
TTLib/Books/Geophysics/WJudge.lean, which also proves the quarter-wavelength resonance). Registered before any waveform
was fetched (ISSUES.md, ISS-176, commit c2fab7a5):

  stations    valley floor CH.SLTM2 (Linthal), CH.SGLK (Glarus), CH.SWAS (Walenstadt); rock CH.LLS (Linth-Limmern);
              EpiSensor accelerometers, channels HGE, HGN, HGZ
  period      5-7 March 2024, 08:00-12:00 UTC each day, eida.ethz.ch fdsnws/dataselect
  H/V         60 s windows, demeaned, detrended, 5% taper; amplitude spectra smoothed by Konno-Ohmachi (b = 40); H the
              quadratic mean of the horizontals; H/V per window, geometric mean over windows; a window dropped if its
              RMS on any component exceeds three times that component's median window RMS
  peak        the largest H/V in 0.5-10 Hz: f0, A0
  W1          A0 > 2 at each valley-floor station;  W2  A0 <= 2 on rock;  W3  f0(SLTM2) > f0(SGLK) > f0(SWAS)

Usage: python books/T-Theory/geophysics/w_hv.py   (waveforms cached in bld/geophysics/hv/)
"""
import io
import urllib.request
from datetime import datetime, timezone

import numpy as np
from obspy import Stream, UTCDateTime, read

import sed_bvalues as pilot

U = pilot.U
CACHE = U / "bld" / "geophysics" / "hv"
OUT_LEAN = U / "TTLib" / "Books" / "Geophysics" / "Basins.lean"
URL = ("https://eida.ethz.ch/fdsnws/dataselect/1/query?network=CH&station={sta}&channel={cha}"
       "&starttime={t0}&endtime={t1}")
STATIONS = [("SLTM2", "Linthal", "valley"), ("SGLK", "Glarus", "valley"), ("SWAS", "Walenstadt", "valley"),
            ("LLS", "Linth-Limmern", "rock")]
DAYS = ["2024-03-05", "2024-03-06", "2024-03-07"]
WIN, B_KO, FMIN, FMAX = 60.0, 40.0, 0.5, 10.0
FC = np.logspace(np.log10(0.3), np.log10(20.0), 300)


def fetch(sta, cha, day):
    CACHE.mkdir(parents=True, exist_ok=True)
    f = CACHE / f"{sta}-{day}-{cha}.mseed"
    if not f.exists():
        t0 = UTCDateTime(f"{day}T08:00:00")
        with urllib.request.urlopen(URL.format(sta=sta, cha=cha, t0=t0.isoformat(), t1=(t0 + 4 * 3600).isoformat()),
                                    timeout=600) as r:
            f.write_bytes(r.read())
    if f.stat().st_size == 0:
        return None
    st = read(str(f))
    st.merge(fill_value=0)
    return st[0]


_KO = {}


def ko_matrix(freqs):
    """Konno-Ohmachi weights (b = 40) of every FFT bin for every centre frequency, normalised by row; computed once."""
    key = len(freqs)
    if key not in _KO:
        lf = np.log10(np.maximum(freqs, 1e-12))[None, :]
        x = B_KO * (lf - np.log10(FC)[:, None])
        with np.errstate(divide="ignore", invalid="ignore"):
            w = (np.sin(x) / x) ** 4
        w[np.abs(x) < 1e-9] = 1.0
        w[np.abs(x) > np.pi * 5] = 0.0
        w[:, freqs <= 0] = 0.0
        _KO[key] = w / w.sum(axis=1, keepdims=True)
    return _KO[key]


def ko_smooth(freqs, amp):
    return ko_matrix(freqs) @ amp


def windows(tr_e, tr_n, tr_z):
    t0 = max(tr.stats.starttime for tr in (tr_e, tr_n, tr_z))
    t1 = min(tr.stats.endtime for tr in (tr_e, tr_n, tr_z))
    fs = tr_z.stats.sampling_rate
    n = int(WIN * fs)
    data = [tr.slice(t0, t1).data.astype(float) for tr in (tr_e, tr_n, tr_z)]
    m = min(len(d) for d in data) // n
    return [np.stack([d[k * n:(k + 1) * n] for d in data]) for k in range(m)], fs


def taper(n, frac=0.05):
    w = np.ones(n)
    k = int(frac * n / 2)
    ramp = 0.5 * (1 - np.cos(np.pi * np.arange(k) / k))
    w[:k], w[-k:] = ramp, ramp[::-1]
    return w


def hv_station(sta):
    wins, fs = [], None
    for day in DAYS:
        tr = [fetch(sta, c, day) for c in ("HGE", "HGN", "HGZ")]
        if any(t is None for t in tr):
            continue
        w, fs = windows(*tr)
        wins += w
    rms = np.array([[np.sqrt(np.mean((w[c] - w[c].mean()) ** 2)) for c in range(3)] for w in wins])
    med = np.median(rms, axis=0)
    keep = [w for w, r in zip(wins, rms) if np.all(r <= 3 * med) and np.all(r > 0)]
    n = keep[0].shape[1]
    tp = taper(n)
    freqs = np.fft.rfftfreq(n, 1 / fs)
    t = np.arange(n)
    logs = []
    for w in keep:
        spec = []
        for c in range(3):
            x = w[c] - w[c].mean()
            x = x - np.polyval(np.polyfit(t, x, 1), t)
            spec.append(ko_smooth(freqs, np.abs(np.fft.rfft(x * tp))))
        h = np.sqrt((spec[0] ** 2 + spec[1] ** 2) / 2)
        logs.append(np.log(h / spec[2]))
    hv = np.exp(np.nanmean(np.array(logs), axis=0))
    band = (FC >= FMIN) & (FC <= FMAX)
    i = np.flatnonzero(band)[np.nanargmax(hv[band])]
    return {"f0": float(FC[i]), "a0": float(hv[i]), "windows": len(keep), "of": len(wins), "curve": hv}


def q(x, d=3):
    return f"({round(x * 10 ** d)} / {10 ** d} : ℚ)"


def main():
    rows = []
    for sta, place, kind in STATIONS:
        r = hv_station(sta)
        rows.append((sta, place, kind, r))
        print(f"{sta:6} {place:14} {kind:6} f0 {r['f0']:.2f} Hz  A0 {r['a0']:.2f}  windows {r['windows']}/{r['of']}")
    np.savez(CACHE / "hv-curves.npz", fc=FC, **{sta: r["curve"] for sta, _, _, r in rows})
    stamp = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    body = "\n".join(f"  ⟨\"{sta}\", \"{place}\", {'true' if kind == 'rock' else 'false'}, {q(r['f0'])}, {q(r['a0'])}, "
                     f"{r['windows']}⟩," for sta, place, kind, r in rows).rstrip(",")
    lean = f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Geophysics: chapter W's record (ISS-176), written by books/T-Theory/geophysics/w_hv.py on {stamp}

H/V spectral ratios from ambient noise (5-7 March 2024, 08:00-12:00 UTC) at three valley-floor stations of the Linth
and Seez valleys and one rock station: each station's peak in 0.5-10 Hz, its frequency f0 (Hz) and amplitude A0, and
the 60 s windows kept. Registered before any waveform was fetched (ISSUES.md, ISS-176, commit c2fab7a5); judged in
`WJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Geophysics.Basins

/-- A station's H/V peak. -/
structure Site where
  code : String
  place : String
  rock : Bool
  f0 : ℚ
  a0 : ℚ
  windows : ℕ
  deriving Repr

def sites : List Site := [
{body}]

end TTLib.Books.Geophysics.Basins
"""
    OUT_LEAN.write_text(lean, encoding="utf-8", newline="\n")
    print(f"-> {OUT_LEAN.relative_to(U)}")


if __name__ == "__main__":
    main()
