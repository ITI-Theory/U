"""Memory in time (ISS-176, Neuroscience; registered in commit bdaed63c before any code).

Detrended fluctuation analysis (Peng et al. 1995) of the alpha rhythm's amplitude in the alpha chapter's 30 eyes-closed
EEGs at Oz (against a phase-randomised copy of each signal, the same spectrum and no memory beyond it), and of the RR
intervals in Fantasia's 40 two-hour heart records. Writes TTLib/Books/Neuroscience/Dfa.lean (judged in DfaJudge.lean).
Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np
from scipy.signal import butter, filtfilt, hilbert, welch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eeg_corticothalamic as ct  # noqa: E402
import eeg_linewidth as el  # noqa: E402
import hrv_linewidth as hv  # noqa: E402

OUT = el.U / "TTLib" / "Books" / "Neuroscience" / "Dfa.lean"


def dfa(x, sizes):
    y = np.cumsum(x - np.mean(x))
    F = []
    for n in sizes:
        m = len(y) // n
        seg = y[:m * n].reshape(m, n)
        t = np.arange(n)
        A = np.vstack([t, np.ones(n)]).T
        coef, *_ = np.linalg.lstsq(A, seg.T, rcond=None)
        res = seg - (A @ coef).T
        F.append(np.sqrt(np.mean(res ** 2)))
    return float(np.polyfit(np.log(sizes), np.log(F), 1)[0])


def envelope(x, fs, f0):
    b, a = butter(4, [(f0 - 2) / (fs / 2), (f0 + 2) / (fs / 2)], btype="band")
    return np.abs(hilbert(filtfilt(b, a, x)))


def phase_randomised(x, rng):
    X = np.fft.rfft(x)
    ph = rng.uniform(0, 2 * np.pi, X.size)
    ph[0] = 0
    if x.size % 2 == 0:
        ph[-1] = 0
    return np.fft.irfft(np.abs(X) * np.exp(1j * ph), n=x.size)


def rr_series(rec):
    ann = hv.fetch(rec)
    t = ann.sample / ann.fs
    normal = np.array([s == "N" for s in ann.symbol])
    rr = np.diff(t)
    ok = normal[1:] & normal[:-1] & (rr >= 0.3) & (rr <= 2.0)
    med = np.array([np.median(rr[max(0, i - 5):i + 6]) for i in range(len(rr))])
    ok &= np.abs(rr - med) <= 0.2 * med
    return rr[ok]


def main():
    eeg = []
    for s in el.SUBJECTS:
        sigs, fs = el.read_edf(el.CACHE / f"S{s:03d}R02.edf")
        x = sigs["Oz" if "Oz" in sigs else "O1"]
        f, p = welch(x, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
        f0, _ = ct.measured(f, p)
        sizes = np.unique(np.round(np.geomspace(2 * fs, 10 * fs, 8)).astype(int))
        a = dfa(envelope(x, fs, f0), sizes)
        c = dfa(envelope(phase_randomised(x, np.random.default_rng(0)), fs, f0), sizes)
        eeg.append((s, round(1000 * a), round(1000 * c)))
        print(f"S{s:03d}: f0 {f0:.2f} Hz, alpha-amplitude DFA {a:.3f}, control {c:.3f}", flush=True)
    heart = []
    sizes = np.unique(np.round(np.geomspace(16, 64, 8)).astype(int))
    for n, rec in enumerate(hv.RECORDS, start=1):
        a = dfa(rr_series(rec), sizes)
        heart.append((n, 1 if rec[2] == "o" else 0, round(1000 * a)))
        print(f"{rec}: RR DFA (16-64 beats) {a:.3f}", flush=True)
    eb = ",\n".join(f"   ⟨{s}, {a}, {c}⟩" for s, a, c in eeg)
    hb = ",\n".join(f"   ⟨{n}, {o}, {a}⟩" for n, o, a in heart)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: memory in time, its record (ISS-176), written by books/T-Theory/neuroscience/memory_dfa.py on {datetime.date.today()}

Detrended fluctuation analysis exponents (thousandths; 500: no memory). EEG (PhysioNet EEGMMIDB, the 30 eyes-closed
minutes at Oz): per subject, the exponent of the alpha rhythm's amplitude (band f0 +- 2 Hz, Hilbert envelope, windows
2-10 s) and of the same from a phase-randomised copy (the control). Heart (PhysioNet Fantasia, 40 records, the twenty
young first): per record, elderly (1) or young (0), the RR intervals' exponent over 16-64 beats. Registered before any
code was written (ISSUES.md, ISS-176, commit bdaed63c); judged in `DfaJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.Dfa

/-- One EEG subject: its number, the alpha amplitude's exponent, its control's. -/
structure Eeg where
  id : Nat
  alpha : Nat
  control : Nat
  deriving Repr, Inhabited

/-- One heart record: its number, elderly or young, the RR exponent. -/
structure Heart where
  n : Nat
  elderly : Nat
  rr : Nat
  deriving Repr, Inhabited

def eeg : List Eeg :=
  [{eb.lstrip()}]

def heart : List Heart :=
  [{hb.lstrip()}]

end TTLib.Books.Neuroscience.Dfa
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
