"""The working model, step 4b: memory on the folded sheet (ISS-180; registered in commit 4dcdd480 before any code).

4a''s MNI mid-thickness cortex remeshed as 4c's (ACVD, slivers collapsed) to 2,048 vertices; 256 parcels, ACVD's 256
clusters of that mesh (both saved to bld/workingmodel/fold-memory.npz). Step 3h exactly (sheet_memory.py mode g: tanh,
the memory wired to the parcels' mean of S(u), Hebb's W over the 256 parcels, kappa by 3d's margin rule on 2 ... 64),
with sheet_memory's geometry set to the mesh: the cotangent Laplacian and lumped mass, the electrode as 4a', the RK4
step the largest 0.5 ms / 2^k with gamma dt sqrt(1 + r_e^2 lambda_max) <= 2.5. W6, W7, the coexistence and W4'.

Writes TTLib/Books/Neuroscience/MemoryRunFold.lean (judged in MemoryFoldJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np
import scipy.sparse as sp
from scipy.sparse.linalg import eigsh

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.argv = sys.argv[:1] + ["g"]
import sheet_memory as sm  # noqa: E402
import sheet_flat as sf  # noqa: E402
sys.argv = sys.argv[:1] + ["mni"]  # sheet_fold reads its surface from the arguments
import sheet_fold as sfo  # noqa: E402
import cortex_export as ce  # noqa: E402

U = sf.U
SAVE = U / "bld" / "workingmodel" / "fold-memory.npz"
OUT = U / "TTLib" / "Books" / "Neuroscience" / "MemoryRunFold.lean"
VERTS, PARCELS = 2048, 256


def geometry():
    if SAVE.exists():
        z = np.load(SAVE)
        return z["V"], z["F"], z["labels"]
    import pyacvd
    import pyvista as pv
    V, F = ce.mesh(1)
    c = pyacvd.Clustering(pv.PolyData(V, np.c_[np.full(len(F), 3), F].ravel()))
    c.subdivide(2)
    c.cluster(VERTS)
    r = c.create_mesh().clean()
    V, F, _ = ce.collapse(np.asarray(r.points), np.asarray(r.faces).reshape(-1, 4)[:, 1:])
    c2 = pyacvd.Clustering(pv.PolyData(V, np.c_[np.full(len(F), 3), F].ravel()))
    c2.cluster(PARCELS)
    labels = np.asarray(c2.clusters)
    SAVE.parent.mkdir(parents=True, exist_ok=True)
    np.savez(SAVE, V=V, F=F, labels=labels)
    return V, F, labels


def install():
    V, F, labels = geometry()
    n = len(V)
    L, area = sfo.cotangent(V, F)
    lmax = float(eigsh(L.tocsc(), k=1, M=sp.diags(area).tocsc(), which="LA", return_eigenvectors=False)[0])
    dt = 0.0005
    while sf.GAMMA * dt * np.sqrt(1 + sf.RE ** 2 * lmax) > 2.5:
        dt /= 2
    Lr = (sp.diags(1.0 / area) @ L).tocsr()
    counts = np.bincount(labels, minlength=PARCELS).astype(float)
    pole = int(np.argmin(V[:, 1]))
    elec = area * np.exp(-((V - V[pole]) ** 2).sum(axis=1) * sf.K0 ** 2 / 2)
    sm.SHAPE = (n,)
    sm.LAP = lambda x: -(Lr @ x)
    sm.parcels = lambda x: np.bincount(labels, weights=x, minlength=PARCELS) / counts
    sm.to_patches = lambda v: np.asarray(v)[labels]
    sm.ELECTRODE = elec / elec.sum()
    sm.DT = dt
    sm.EVERY = int(round(1 / (sf.FS * dt)))
    sm.P = 16
    print(f"fold: {n} vertices, {len(F)} faces, {PARCELS} parcels ({int(counts.min())}-{int(counts.max())} vertices), "
          f"lambda_max {lmax:.3g}, dt {dt * 1e3:g} ms", flush=True)
    return n, len(F), lmax, dt, counts


def main():
    n, nf, lmax, dt, counts = install()
    p = sf.median_params()
    _, us = sm.run(p, 7.0, noise=1.0, linear=True, seed=11)
    rms1 = float(np.sqrt(np.mean(us[len(us) * 2 // 7:] ** 2)))
    T0 = 0.1 / rms1
    print(f"T0 {T0:.4g}", flush=True)
    one = np.random.default_rng(0).choice([-1.0, 1.0], size=(1, PARCELS))
    kappa = 0.0
    for kap in sm.KAPPAS:
        ok = True
        for sd in range(5):
            traj, _ = sm.run(p, 2.0, W=sm.hebb(one), kappa=kap, start=0.5 * one[0], noise=T0, seed=1000 + sd)
            ok = ok and traj is not None and min(sm.overlap(one[0], t) for t in traj[1:]) >= 0.9
        print(f"kappa {kap}: persists {ok}", flush=True)
        if ok:
            kappa = kap
            break

    def trials(M, phi, count, seed):
        r = np.random.default_rng(seed)
        pats = r.choice([-1.0, 1.0], size=(M, PARCELS))
        W = sm.hebb(pats)
        plan = [(r.integers(M), r.random(PARCELS) < 0.3, int(r.integers(1 << 30))) for _ in range(count)]
        hits = 0
        for mu, flip, s in plan:
            cue = np.where(flip, -pats[mu], pats[mu])
            traj, _ = sm.run(p, 1.5, W=W, kappa=kappa, start=0.5 * cue, noise=T0 * (1 + 2 * phi), seed=s)
            if traj is not None:
                hits += sm.overlap(pats[mu], traj[-int(0.5 / (20 * dt)):].mean(axis=0)) >= 0.9
        return hits

    if kappa == 0.0:
        low = cold = hot = 0
        sheet = (0, 0, 0, 999999, 0, 0)
    else:
        low = trials(6, 0.0, 100, 101)
        print(f"W6: M = 6 cold, recalled {low}/100", flush=True)
        cold = trials(9, 0.0, 100, 202)
        hot = trials(9, 1.0, 100, 202)
        print(f"W7: M = 9 cold {cold}/100, hot {hot}/100", flush=True)
        sheet = sm.coexistence(p, kappa, T0)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 4b: memory on the folded sheet, the record (ISS-180), written by books/T-Theory/neuroscience/sheet_fold_memory.py on {datetime.date.today()}

The MNI template's left mid-thickness cortex (the MNI notice in public/anatomy/ATTRIBUTION.txt) remeshed to {n} vertices
({nf} faces; lambda_max {lmax:.3g} per m^2, RK4 at {dt * 1e3:g} ms), {PARCELS} parcels of {int(counts.min())} to
{int(counts.max())} vertices. Step 3h's model (tanh; the memory wired to the parcels' mean of S(u); Hebb over the
parcels). kappa {kappa} (the smallest of {sm.KAPPAS} holding one pattern 2 s through the cold noise in 5 of 5 runs; 0: none
did); T0 {T0:.4g}. Recall of 100 cues (30% of signs flipped): M = 6 cold; M = 9 cold and hot (T = 3 T0). Registered
(ISSUES.md, ISS-180, commit 4dcdd480); judged in `MemoryFoldJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.MemoryRunFold

/-- kappa, in thousandths. -/
def kappa : Nat := {round(1000 * kappa)}

def memory : WorkingModel.Memory := ⟨{low}, {cold}, {hot}⟩

/-- Rhythm and memory at once: the alpha peak, its memory, the background, the eyes-open ratio, the DFA exponent; the
    spectrum's error is not measured here (0). -/
def sheet : WorkingModel.Sheet := ⟨{", ".join(str(v) for v in sheet)}⟩

end TTLib.Books.Neuroscience.MemoryRunFold
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
