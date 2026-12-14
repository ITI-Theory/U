"""The working model, step 4d: the memory band on the folded sheet (ISS-180; registered in commit 1aa0e94e after 4b and
its diagnostic, because of them).

The same fold, mesh, parcels, T0 and code as sheet_fold_memory.py (its install; its persistence rule; sm.coexistence,
eyes closed). kappa in {10, 12, 14}: whether one pattern persists (5 of 5 runs, overlap >= 0.9 for 2 s) and whether the
coexistence run (six patterns, 65 s) has an alpha peak by 3d's rule; at the smallest kappa with both, W6's recall (M = 6,
cold, 100 cues with 30% flipped, seed 101). Writes TTLib/Books/Neuroscience/MemoryFoldBand.lean (judged in
MemoryFoldBandJudge.lean). CPU only. Simulates; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys

AREA = "--area" in sys.argv  # read before the imports below, one of which rewrites sys.argv
FINE = "--fine" in sys.argv
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import sheet_fold_memory as fm  # noqa: E402

sm, sf = fm.sm, fm.sf
OUT = fm.U / "TTLib" / "Books" / "Neuroscience" / "MemoryFoldBand.lean"
KAPPAS = [10.0, 12.0, 14.0]


if AREA:
    OUT = fm.U / "TTLib" / "Books" / "Neuroscience" / "MemoryFoldArea.lean"
if FINE:
    # step 4f: the fold remeshed to 4,096 vertices, its own cache
    fm.VERTS = 4096
    fm.SAVE = fm.U / "bld" / "workingmodel" / "fold-memory-4096.npz"
    OUT = fm.U / "TTLib" / "Books" / "Neuroscience" / "MemoryFoldFine.lean"
    KAPPAS = [8.0, 10.0, 12.0, 14.0, 16.0]


def main():
    fm.install()
    if AREA:
        # step 4e: a parcel's value is the area-weighted mean of its vertices, not the vertex mean
        V, F, labels = fm.geometry()
        _, area = fm.sfo.cotangent(V, F)
        parea = np.bincount(labels, weights=area, minlength=fm.PARCELS)
        sm.parcels = lambda x: np.bincount(labels, weights=x * area, minlength=fm.PARCELS) / parea
        print(f"area-weighted parcels: parcel areas {parea.min():.3g}-{parea.max():.3g}", flush=True)
    p = sf.median_params()
    _, us = sm.run(p, 7.0, noise=1.0, linear=True, seed=11)
    rms1 = float(np.sqrt(np.mean(us[len(us) * 2 // 7:] ** 2)))
    T0 = 0.1 / rms1
    print(f"T0 {T0:.4g}", flush=True)
    one = np.random.default_rng(0).choice([-1.0, 1.0], size=(1, fm.PARCELS))
    rows = []
    for kap in KAPPAS:
        ok = True
        for sd in range(5):
            traj, _ = sm.run(p, 2.0, W=sm.hebb(one), kappa=kap, start=0.5 * one[0], noise=T0, seed=1000 + sd)
            ok = ok and traj is not None and min(sm.overlap(one[0], t) for t in traj[1:]) >= 0.9
        sheet = sm.coexistence(p, kap, T0, eyes=False)
        peak = sheet[0] > 0
        print(f"kappa {kap}: persists {ok}, alpha peak {peak} (f0 {sheet[0] / 1000:.2f} Hz)", flush=True)
        rows.append((kap, ok, peak, sheet[0]))
    recall = 0
    chosen = next((r[0] for r in rows if r[1] and r[2]), 0.0)
    if chosen:
        r = np.random.default_rng(101)
        pats = r.choice([-1.0, 1.0], size=(6, fm.PARCELS))
        W = sm.hebb(pats)
        plan = [(r.integers(6), r.random(fm.PARCELS) < 0.3, int(r.integers(1 << 30))) for _ in range(100)]
        for mu, flip, s in plan:
            cue = np.where(flip, -pats[mu], pats[mu])
            traj, _ = sm.run(p, 1.5, W=W, kappa=chosen, start=0.5 * cue, noise=T0, seed=s)
            if traj is not None:
                recall += sm.overlap(pats[mu], traj[-int(0.5 / (20 * sm.DT)):].mean(axis=0)) >= 0.9
        print(f"W6 at kappa {chosen}: {recall}/100", flush=True)
    body = ",\n   ".join(f"⟨{round(1000 * k)}, {str(o).lower()}, {str(pk).lower()}, {f0}⟩" for k, o, pk, f0 in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The working model, step 4d: the memory band on the folded sheet, the record (ISS-180), written by
books/T-Theory/neuroscience/sheet_fold_band.py on {datetime.date.today()}

Per kappa (thousandths): whether one pattern persists (5 of 5, overlap >= 0.9 for 2 s), whether the six-pattern
coexistence run has an alpha peak by 3d's rule, its f0 (mHz; 0 without a peak); W6's recall at the smallest kappa with
both (0 if none).{' Step 4f: the fold at 4,096 vertices, registered in commit 764b1e5d.' if FINE else ' Step 4e: parcels area-weighted, registered in commit 557ae079.' if AREA else ''} Registered in commit 1aa0e94e; judged in `MemoryFoldBandJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.{'MemoryFoldFine' if FINE else 'MemoryFoldArea' if AREA else 'MemoryFoldBand'}

structure Band where
  kappa : Nat
  persists : Bool
  peak : Bool
  f0 : Nat
  deriving Repr

def bands : List Band :=
  [{body}]

def recall : Nat := {int(recall)}

end TTLib.Books.Neuroscience.{'MemoryFoldFine' if FINE else 'MemoryFoldArea' if AREA else 'MemoryFoldBand'}
""", encoding="utf-8", newline="\n")
    print("wrote", OUT, flush=True)


if __name__ == "__main__":
    main()
