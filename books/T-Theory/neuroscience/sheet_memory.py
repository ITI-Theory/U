"""The working model, steps 2b and 3: the nonlinear sheet with its memory layer (ISS-180; registered in commit 9c0ec44a
before any code).

Step 2's sheet (the median set, 32 x 32, RK4 0.5 ms) with the cortical source entering the wave as tanh(u), and the
memory layer: 8 x 8 parcels, Hebbian W over M stored patterns, kappa * W applied to the parcels' mean phi_e. kappa is
calibrated once on one stored pattern without noise; the noise is scaled by the limbic temperature T = T0 (1 + 2 Phi).
W6 (M = 6, cold) and W7 (M = 9, cold against hot). Writes TTLib/Books/Neuroscience/MemoryRun.lean (judged in
MemoryJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import sheet_flat as sf  # noqa: E402

# the readout: "phi" (step 3, the parcels' mean wave field) or "u" (step 3b, the parcels' mean cortical source)
MODE = sys.argv[1] if len(sys.argv) > 1 else "phi"
NAME = {"phi": "MemoryRun", "u": "MemoryRunU", "h": "MemoryRunH", "m": "MemoryRunM", "n": "MemoryRunN", "e": "EIRun", "g": "MemoryRunG", "f": "MemoryRunF"}[MODE]
# step 3g (g): the memory wired to the local firing S(u); every earlier mode reads the wave field phi_e
# step 3h (f): as g, on 16 x 16 parcels of 2 x 2 patches
COUPLE = "u" if MODE in ("g", "f") else "phi"
OUT = sf.U / "TTLib" / "Books" / "Neuroscience" / f"{NAME}.lean"
N, P, B = sf.N, (16 if MODE == "f" else 8), (2 if MODE == "f" else 4)  # patches a side, parcels a side, patches per parcel a side
DT, GAMMA, RE = sf.DT, sf.GAMMA, sf.RE
# step 3c (h): Hopfield's normalisation by the parcels, the grid a factor N_p up
ELECTRODE = sf.electrode()
# the geometry, a setting (step 4b, sheet_fold_memory.py, sets a folded cortex; the grid is the default)
SHAPE, LAP, EVERY = (N, N), sf.lap, sf.EVERY
KAPPAS = {"h": [8, 16, 32, 64, 128, 256], "m": [64, 96, 128, 192, 256, 384, 512], "e": [64, 96, 128, 192, 256, 384, 512], "g": [2, 4, 8, 16, 32, 64], "f": [2, 4, 8, 16, 32, 64]}.get(MODE, [0.5, 1, 2, 4, 8, 16])


def parcels(x):
    return x.reshape(P, B, P, B).mean(axis=(1, 3)).ravel()


def to_patches(v):
    return np.kron(v.reshape(P, P), np.ones((B, B)))


def hebb(patterns):
    W = patterns.T @ patterns / (P * P if MODE in ("h", "m", "e", "g", "f") else len(patterns))
    np.fill_diagonal(W, 0)
    return W


def run(p, seconds, W=None, kappa=0.0, start=None, noise=0.0, linear=False, seed=0, sample_every=20, eeg_out=None,
        couple=None):
    """Integrate the sheet; return the parcel means of phi_e every `sample_every` steps (and u's patch values)."""
    rng = np.random.default_rng(seed)
    a, b = p["alpha"], p["beta"]
    D = max(1, int(round(p["t0"] / 2 / DT)))
    g = dict(ee=p["gee"], ei=p["gei"], es=1.0, se=p["gese"], sr=-1.0, re=-p["gesre"], rs=-p["gsrs"], sn=1.0)
    S = (lambda u: u) if linear else np.tanh
    shape = SHAPE
    y = np.zeros((8,) + shape)
    if start is not None:
        y[0] = to_patches(start)
        y[2] = to_patches(start)
    hist_e = np.zeros((D + 2,) + shape)
    hist_s = np.zeros((D + 2,) + shape)
    steps = int(round(seconds / DT))
    traj, us = [], []

    def deriv(y, de, ds, n):
        pe, pe1, u, u1, s, s1, r, r1 = y
        # the memory's coupling reads the wave field phi_e (the registered memory-layer) or the local firing S(u)
        src = pe if (couple or COUPLE) == "phi" else S(u)
        mem = to_patches(W @ parcels(src)) * kappa if W is not None and kappa else 0.0
        f = np.empty_like(y)
        f[0] = pe1
        f[1] = GAMMA ** 2 * (S(u) - pe + RE ** 2 * LAP(pe)) - 2 * GAMMA * pe1
        f[2] = u1
        f[3] = a * b * (g["ee"] * pe + g["ei"] * S(u) + g["es"] * ds + mem - u) - (a + b) * u1
        f[4] = s1
        f[5] = a * b * (g["se"] * de + g["sr"] * r + g["sn"] * n - s) - (a + b) * s1
        f[6] = r1
        f[7] = a * b * (g["re"] * de + g["rs"] * s - r) - (a + b) * r1
        return f

    for k in range(steps):
        e0, e1 = hist_e[(k - D) % (D + 2)], hist_e[(k - D + 1) % (D + 2)]
        s0, s1 = hist_s[(k - D) % (D + 2)], hist_s[(k - D + 1) % (D + 2)]
        n = rng.standard_normal(shape) * (noise / math.sqrt(DT)) if noise else 0.0
        k1 = deriv(y, e0, s0, n)
        k2 = deriv(y + DT / 2 * k1, (e0 + e1) / 2, (s0 + s1) / 2, n)
        k3 = deriv(y + DT / 2 * k2, (e0 + e1) / 2, (s0 + s1) / 2, n)
        k4 = deriv(y + DT * k3, e1, s1, n)
        y = y + DT / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
        hist_e[(k + 1) % (D + 2)] = y[0]
        hist_s[(k + 1) % (D + 2)] = y[4]
        if not np.isfinite(y[0].flat[0]):
            return None, None
        if eeg_out is not None and k % EVERY == 0:
            eeg_out.append(float(np.sum(ELECTRODE * y[0])))
        if k % sample_every == 0:
            traj.append(parcels(y[0]) if MODE == "phi" else parcels(y[2]))
            us.append(y[2].copy())
    return np.array(traj), np.array(us)


def overlap(xi, pmeans):
    return float(np.mean(xi * np.sign(pmeans)))


def coexistence(p, kappa, T0, memory=True, eyes=True):
    """Rhythm and memory at once: six patterns stored, from rest, cold noise, 65 s; W1-W3, W5 and W4' (mode m)."""
    import re
    from scipy.signal import welch
    import eeg_corticothalamic as ct
    import memory_dfa as md
    if memory and kappa == 0.0:
        return (0, 0, 0, 999999, 0, 0)
    W = hebb(np.random.default_rng(303).choice([-1.0, 1.0], size=(6, P * P))) if memory else None
    fs, skip = sf.FS, int(5 * sf.FS)
    eeg = []
    traj, _ = run(p, 65.0, W=W, kappa=kappa, noise=T0, seed=404, eeg_out=eeg)
    if traj is None:
        return (0, 0, 0, 999999, 0, 0)
    x = np.array(eeg[skip:])
    f, pw = welch(x, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
    has = sf.peak_rule(f, pw)
    f0, fwhm = ct.measured(f, pw)
    chi = sf.chi_simple(f, pw)
    sizes = np.unique(np.round(np.geomspace(2 * fs, 10 * fs, 8)).astype(int))
    dfa = md.dfa(md.envelope(x, fs, f0), sizes)
    if not eyes:
        print(f"coexistence: peak rule {has} f0 {f0:.2f} Hz tau {1000 / (math.pi * fwhm):.0f} ms chi {chi:.3f} dfa {dfa:.3f}", flush=True)
        return (round(1000 * f0) if has else 0, round(1000 / (math.pi * fwhm)) if has else 0, round(1000 * chi), 999999,
                round(1000 * dfa), 0)
    txt = (sf.U / "TTLib" / "Books" / "Neuroscience" / "OpenFit.lean").read_text(encoding="utf-8")
    setting = [int(v) / 1000 for v in re.search(r"def setting : List Int := \[([^\]]+)\]", txt).group(1).split(",")]
    keys = ["gee", "gei", "gese", "gesre", "gsrs", "alpha", "beta", "t0"]
    po_ = {k: p[k] * r for k, r in zip(keys, setting)}
    eo = []
    t2, _ = run(po_, 65.0, W=W, kappa=kappa, noise=T0, seed=405, eeg_out=eo)
    ratio = 999999.0
    if t2 is not None:
        fo, po = welch(np.array(eo[skip:]), fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
        sel = (f >= f0 - 1) & (f <= f0 + 1)
        ratio = float(po[sel].sum() / pw[sel].sum())
    print(f"coexistence: peak rule {has} f0 {f0:.2f} Hz tau {1000 / (math.pi * fwhm):.0f} ms chi {chi:.3f} "
          f"dfa {dfa:.3f} eyes-open ratio {ratio:.3f}", flush=True)
    return (round(1000 * f0) if has else 0, round(1000 / (math.pi * fwhm)) if has else 0, round(1000 * chi),
            round(1000 * ratio), round(1000 * dfa), 0)


def calibrate(p, T0):
    """3d's margin rule: the least kappa of the grid that holds one pattern 2 s through the cold noise, 5 of 5."""
    one = np.random.default_rng(0).choice([-1.0, 1.0], size=(1, P * P))
    for kap in KAPPAS:
        ok = True
        for sd in range(5):
            traj, _ = run(p, 2.0, W=hebb(one), kappa=kap, start=0.5 * one[0], noise=T0, seed=1000 + sd)
            ok = ok and traj is not None and min(overlap(one[0], t) for t in traj[1:]) >= 0.9
            if not ok:
                break
        if ok:
            return kap
    return 0.0


def recall(p, kappa, T0, M, phi, n, seed):
    """W6's trials: cues with 30% of signs flipped; recalled if the last 0.5 s overlap is at least 0.9."""
    r = np.random.default_rng(seed)
    pats = r.choice([-1.0, 1.0], size=(M, P * P))
    W = hebb(pats)
    plan = [(r.integers(M), r.random(P * P) < 0.3, int(r.integers(1 << 30))) for _ in range(n)]
    hits = 0
    for mu, flip, sd in plan:
        cue = np.where(flip, -pats[mu], pats[mu])
        traj, _ = run(p, 1.5, W=W, kappa=kappa, start=0.5 * cue, noise=T0 * (1 + 2 * phi), seed=sd)
        if traj is not None:
            hits += overlap(pats[mu], traj[-int(0.5 / (20 * DT)):].mean(axis=0)) >= 0.9
    return hits


def dial(p, T0):
    """Step 3f (mode e): the cortical inhibition G_ei scaled; at each level kappa, recall (M = 6) and the rhythms."""
    rows = []
    for factor in (1.0, 0.75, 0.5, 0.25):
        pf = dict(p)
        pf["gei"] = p["gei"] * factor
        kap = calibrate(pf, T0)
        hits = recall(pf, kap, T0, 6, 0.0, 100, 101) if kap else 0
        sheet = coexistence(pf, kap, T0, eyes=False) if kap else (0, 0, 0, 999999, 0, 0)
        print(f"G_ei x {factor}: kappa {kap}, recall {hits}/100, sheet {sheet}", flush=True)
        rows.append((round(1000 * factor), round(1000 * kap), hits, sheet))
    body = ",\n".join(f"   ⟨{f}, {k}, {h}, ⟨{', '.join(str(v) for v in sh)}⟩⟩" for f, k, h, sh in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 3f: the excitation-inhibition dial (ISS-180), written by books/T-Theory/neuroscience/sheet_memory.py on {datetime.date.today()}

Step 3d's sheet with the cortical inhibition G_ei scaled by 1, 0.75, 0.5, 0.25 (T0 {T0:.4g}). Per level: the factor
(thousandths), kappa by 3d's margin rule (thousandths; 0: none held a pattern), recall of 100 cues among six patterns
(cold), and the coexistence run's Sheet (no eyes-open part: its ratio 999999; the spectrum's error not measured: 0).
Registered after step 3d and because of it (ISSUES.md, ISS-180, commit c2e74e7e); judged in `EIJudge`. Generated: do
not edit.
-/

namespace TTLib.Books.Neuroscience.EIRun

/-- One level of the dial. -/
structure Level where
  factor : Nat
  kappa : Nat
  recall : Nat
  sheet : WorkingModel.Sheet
  deriving Repr, Inhabited

def levels : List Level :=
  [{body.lstrip()}]

end TTLib.Books.Neuroscience.EIRun
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


def write_n(sheet, T0):
    """Step 3e: the nonlinear sheet without memory, 3d's coexistence run otherwise (mode n)."""
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 3e: the nonlinear sheet without memory (ISS-180), written by books/T-Theory/neuroscience/sheet_memory.py on {datetime.date.today()}

Step 3d's coexistence run with no memory stored (kappa 0): the nonlinear sheet (tanh), the median set, cold noise
(T0 {T0:.4g}), seeds 404 and 405, the data's eyes-open setting. Registered after step 3d and because of it (ISSUES.md,
ISS-180, commit a869a255); judged in `NonlinJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.MemoryRunN

/-- The alpha peak, its memory, the background, the eyes-open ratio, the DFA exponent; the spectrum's error not
    measured here (0). -/
def sheet : WorkingModel.Sheet := ⟨{', '.join(str(v) for v in sheet)}⟩

end TTLib.Books.Neuroscience.MemoryRunN
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


def main():
    p = sf.median_params()
    rng = np.random.default_rng(0)
    # T0: the linear sheet's rest fluctuation of u to an RMS of 0.1
    _, us = run(p, 7.0, noise=1.0, linear=True, seed=11)
    rms1 = float(np.sqrt(np.mean(us[len(us) * 2 // 7:] ** 2)))
    T0 = 0.1 / rms1
    print(f"T0 {T0:.4g} (unit-noise RMS of u {rms1:.4g})", flush=True)
    if MODE == "n":
        write_n(coexistence(p, 0.0, T0, memory=False), T0)
        return
    if MODE == "e":
        dial(p, T0)
        return
    # kappa: the smallest at which one stored pattern persists 2 s without noise
    one = rng.choice([-1.0, 1.0], size=(1, P * P))
    kappa = 0.0
    for kap in KAPPAS:
        if MODE in ("m", "g", "f"):
            ok = True
            for sd in range(5):
                traj, _ = run(p, 2.0, W=hebb(one), kappa=kap, start=0.5 * one[0], noise=T0, seed=1000 + sd)
                ok = ok and traj is not None and min(overlap(one[0], t) for t in traj[1:]) >= 0.9
        else:
            traj, _ = run(p, 2.0, W=hebb(one), kappa=kap, start=0.5 * one[0])
            ok = traj is not None and min(overlap(one[0], t) for t in traj[1:]) >= 0.9
        print(f"kappa {kap}: persists {ok}", flush=True)
        if ok:
            kappa = kap
            break

    def trials(M, phi, n, seed):
        r = np.random.default_rng(seed)
        pats = r.choice([-1.0, 1.0], size=(M, P * P))
        W = hebb(pats)
        plan = [(r.integers(M), r.random(P * P) < 0.3, int(r.integers(1 << 30))) for _ in range(n)]
        hits = 0
        for i, (mu, flip, s) in enumerate(plan):
            cue = np.where(flip, -pats[mu], pats[mu])
            traj, _ = run(p, 1.5, W=W, kappa=kappa, start=0.5 * cue, noise=T0 * (1 + 2 * phi), seed=s)
            if traj is not None:
                last = traj[-int(0.5 / (20 * DT)):].mean(axis=0)
                hits += overlap(pats[mu], last) >= 0.9
        return hits

    if kappa == 0.0:
        low = cold = hot = 0
    else:
        low = trials(6, 0.0, 100, 101)
        print(f"W6: M = 6 cold, recalled {low}/100", flush=True)
        cold = trials(9, 0.0, 100, 202)
        hot = trials(9, 1.0, 100, 202)
        print(f"W7: M = 9 cold {cold}/100, hot {hot}/100", flush=True)
    sheet = None
    if MODE in ("m", "g", "f"):
        sheet = coexistence(p, kappa, T0)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, steps 2b and 3: the nonlinear sheet's memory, read through {'the wave field phi_e' if MODE == 'phi' else 'the cortical source u'}{', the memory wired to the local firing' if MODE in ('g', 'f') else ''}{', on finer parcels' if MODE == 'f' else ''} (ISS-180), written by books/T-Theory/neuroscience/sheet_memory.py on {datetime.date.today()}

Step 2's sheet with the cortical source through tanh, and the memory layer over {P} x {P} parcels (Hebbian W, kappa times
W on the parcels' mean {'S(u), the local firing' if COUPLE == 'u' else 'phi_e'}). kappa {kappa} (the smallest of {KAPPAS} at which one stored pattern persists 2 s
{'with the cold noise in 5 of 5 seeded runs' if MODE in ('m', 'g', 'f') else 'without noise'}; 0: none did); T0 {T0:.4g} (the linear sheet's rest RMS of u to 0.1). Recall of 100 cues (30% of signs flipped):
M = 6 cold; M = 9 cold and hot (T = 3 T0). Registered (ISSUES.md, ISS-180, commit
{ {'phi': '9c0ec44a, before any code', 'u': 'b6bac890, after step 3 and because of it', 'h': '23f407dc, after steps 3 and 3b and because of them', 'm': '0db1b2b5, after step 3c and because of it', 'g': 'e4dab838, after step 3f and because of it', 'f': '12e847f7, after step 3g and because of it'}[MODE] }); judged in `{ {'phi': 'MemoryJudge', 'u': 'MemoryUJudge', 'h': 'MemoryHJudge', 'm': 'MemoryMJudge', 'g': 'MemoryGJudge', 'f': 'MemoryFJudge'}[MODE] }`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.{NAME}

/-- kappa, in thousandths. -/
def kappa : Nat := {round(1000 * kappa)}

def memory : WorkingModel.Memory := ⟨{low}, {cold}, {hot}⟩
{'' if sheet is None else f'''
/-- Rhythm and memory at once (mode {MODE}): the alpha peak, its memory, the background, the eyes-open ratio, the DFA
    exponent; the spectrum's error is not measured here (0). -/
def sheet : WorkingModel.Sheet := ⟨''' + ', '.join(str(v) for v in sheet) + '''⟩
'''}
end TTLib.Books.Neuroscience.{NAME}
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
