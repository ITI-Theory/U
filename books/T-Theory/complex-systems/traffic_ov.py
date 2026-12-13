"""The phantom jam as a pole (ISS-176, Complex Systems; registered in commit c53e97c6 before any code was written).

Bando et al.'s optimal-velocity model on a ring, dimensionless: N = 50 cars, headway h = L/N, dv_n/dt = a (V(h_n) - v_n),
V(h) = tanh(h - 2) + tanh 2, a = 1. From uniform flow at V(h), one car is displaced towards the car ahead so that its
headway becomes 0.99 h (small kick) or 0.1 h (large kick: "its headway to the car ahead nearly closed", the
registration's stated effect; its word "back" was a slip, recorded with the verdicts). RK4, dt 0.05, t to 5000.
Recorded per run: h, the linear margin of ring mode 1, 2 V'(h) cos^2(pi/N) - a (unstable iff positive), the final speed
spread, and the smallest headway seen (an overtake would make it negative). Writes
TTLib/Books/ComplexSystems/Traffic.lean (judged in TrafficJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import numpy as np

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "ComplexSystems" / "Traffic.lean"
N, A, DT, T = 50, 1.0, 0.05, 5000.0
HS = [round(0.8 + 0.1 * i, 1) for i in range(27)]


def V(h):
    return np.tanh(h - 2) + np.tanh(2)


def run(h, kick):
    L = N * h
    x = np.arange(N) * h
    v = np.full(N, V(h))
    x[0] += h * kick
    minh = np.inf

    def deriv(x, v):
        hw = np.roll(x, -1) - x
        hw[-1] += L
        return v, A * (V(hw) - v), hw
    for _ in range(int(T / DT)):
        k1x, k1v, hw = deriv(x, v)
        minh = min(minh, hw.min())
        k2x, k2v, _ = deriv(x + DT / 2 * k1x, v + DT / 2 * k1v)
        k3x, k3v, _ = deriv(x + DT / 2 * k2x, v + DT / 2 * k2v)
        k4x, k4v, _ = deriv(x + DT * k3x, v + DT * k3v)
        x = x + DT / 6 * (k1x + 2 * k2x + 2 * k3x + k4x)
        v = v + DT / 6 * (k1v + 2 * k2v + 2 * k3v + k4v)
    return float(v.std()), float(minh)


def main():
    rows = []
    for kick, name in ((0.01, 0), (0.9, 1)):
        for h in HS:
            margin = 2 / np.cosh(h - 2) ** 2 * np.cos(np.pi / N) ** 2 - A
            spread, minh = run(h, kick)
            rows.append((name, round(100 * h), round(1e6 * margin), round(1e4 * spread), round(1e4 * minh)))
            print(f"kick {name} h {h:.1f} margin {margin:+.4f} spread {spread:.4f} minh {minh:.4f}", flush=True)
    body = ",\n".join(f"   ⟨{k}, {h}, {m}, {s}, {mh}⟩" for k, h, m, s, mh in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the phantom jam as a pole, its record (ISS-176), written by books/T-Theory/complex-systems/traffic_ov.py on {datetime.date.today()}

Bando's optimal-velocity model on a ring of {N} cars, V(h) = tanh(h - 2) + tanh 2, a = 1, h = 0.8 ... 3.4; one car's
headway set to 0.99 h (kick 0) or 0.1 h (kick 1); RK4 to t = 5000. Per run: the kick, h (hundredths), mode 1's linear
margin 2 V'(h) cos^2(pi/N) - a (millionths; unstable iff positive), the final speed spread (ten-thousandths), the
smallest headway seen (ten-thousandths). Registered before any code was written (ISSUES.md, ISS-176, commit c53e97c6);
judged in `TrafficJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.Traffic

/-- One run: the kick (0 small, 1 large), h, the linear margin, the final speed spread, the smallest headway. -/
structure Run where
  kick : Nat
  h : Nat
  margin : Int
  spread : Nat
  minHeadway : Int
  deriving Repr, Inhabited

def runs : List Run :=
  [{body.lstrip()}]

end TTLib.Books.ComplexSystems.Traffic
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
