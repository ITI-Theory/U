#!/usr/bin/env python3
"""e_dispersion.py (ISS-176, chapter E): the Earth's operator by its dispersion, MUTEZ to PANIX at 10-20 s.

Moves and computes data; Lean decides (TTLib/Books/Geophysics/Dispersion.lean, written here, judged by
TTLib/Books/Geophysics/EJudge.lean, which also proves the Klein-Gordon form's dispersion). Registered before it was
computed (ISSUES.md, ISS-176, commit c9f06b24): chapter N's records and processing (noise_ncf.py) unchanged but for the
band, 0.05-0.1 Hz. E1: the 31-day stack's causal side has an arrival in the 2.0-4.0 km/s window with SNR above 5. E2:
its group velocity, the distance over the envelope peak's lag, exceeds N's at 0.1-0.2 Hz.

Usage: python books/T-Theory/geophysics/e_dispersion.py   (reads the records cached by noise_ncf.py)
"""
from datetime import datetime, timezone

import numpy as np

import noise_ncf as ncf

OUT_LEAN = ncf.U / "TTLib" / "Books" / "Geophysics" / "Dispersion.lean"


def stack_band(fmin, fmax):
    ncf.FMIN, ncf.FMAX = fmin, fmax
    days, stack = 0, np.zeros(2 * ncf.MAXLAG + 1)
    for day in range(ncf.DAYS):
        a, b = ncf.day_record(ncf.A[0], day), ncf.day_record(ncf.B[0], day)
        if a is None or b is None:
            continue
        stack += ncf.xcorr(a, b)
        days += 1
    return days, ncf.measure(stack, ncf.distance_km())


def q(x, k=10000):
    return f"({round(x * k)} / {k} : ℚ)"


def main():
    d = ncf.distance_km()
    rows = []
    for name, (fmin, fmax) in (("short", (0.1, 0.2)), ("long", (0.05, 0.1))):
        days, m = stack_band(fmin, fmax)
        c = m["causal"]
        u = d / c["win_lag"]
        rows.append((name, fmin, fmax, days, c, u))
        print(f"{name:5} {fmin}-{fmax} Hz: {days} days; causal arrival {c['win_lag']} s, SNR {c['snr']:.1f}, "
              f"U {u:.3f} km/s")
    stamp = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    body = "\n".join(f"  ⟨\"{n}\", {q(fmin, 100)}, {q(fmax, 100)}, {days}, {c['win_lag']}, {q(c['snr'], 100)}⟩,"
                     for n, fmin, fmax, days, c, _ in rows).rstrip(",")
    lean = f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs

/-!
# Geophysics: chapter E's record (ISS-176), written by books/T-Theory/geophysics/e_dispersion.py on {stamp}

Chapter N's noise correlation between CH.MUTEZ and CH.PANIX (January 2023) in two bands: N's, 0.1-0.2 Hz (5-10 s),
and E's, 0.05-0.1 Hz (10-20 s): each band's causal arrival (lag in seconds, inside the 2.0-4.0 km/s window) and its
SNR. The distance is N's. Registered before it was computed (ISSUES.md, ISS-176, commit c9f06b24); judged in `EJudge`.
Generated: do not edit.
-/

namespace TTLib.Books.Geophysics.Dispersion

/-- A band's causal arrival. -/
structure Band where
  name : String
  fmin : ℚ
  fmax : ℚ
  days : ℕ
  lag : ℕ
  snr : ℚ
  deriving Repr

/-- The station distance, km (chapter N's). -/
def distance : ℚ := {q(d, 1000)}

def bands : List Band := [
{body}]

end TTLib.Books.Geophysics.Dispersion
"""
    OUT_LEAN.write_text(lean, encoding="utf-8", newline="\n")
    print(f"-> {OUT_LEAN.relative_to(ncf.U)}")


if __name__ == "__main__":
    main()
