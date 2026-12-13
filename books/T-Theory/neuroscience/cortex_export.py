"""The working model, step 4c: the cortex for the browser (ISS-180; registered in commit e903fd40 before any code).

4a''s MNI mid-thickness surface remeshed by ACVD to 25,000 vertices and its slivers collapsed (amended); the cotangent
Laplacian (CSR), lumped masses, the electrode over the occipital pole; step 2's parameters; the RK4 step from the
largest eigenvalue. Writes the app's public/anatomy/cortex.json and cortex.bin (with the MNI notice), and the 200 lowest
modes for the physics check to bld/workingmodel/cortex-modes.npz. Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import json
import sys
from pathlib import Path

import numpy as np
import scipy.sparse as sp
from scipy.sparse.csgraph import connected_components
from scipy.sparse.linalg import eigsh

sys.argv = sys.argv[:1] + ["mni"]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import sheet_fold as sfo  # noqa: E402
import sheet_flat as sf  # noqa: E402

U = sf.U
APP = U / "apps" / "instrument" / "visuals" / "soma-field-operator" / "public" / "anatomy"
BLD = U / "bld" / "workingmodel"
MIN_VERTS, KMODES, CLUSTERS = 20000, 200, 25000
NOTICE = (U / "bld" / "anatomy" / "mni" / "LICENSE").read_text(encoding="utf-8").strip()


def mesh(step):
    import nibabel as nib
    from scipy.ndimage import gaussian_filter
    from skimage.measure import marching_cubes
    img = nib.load(sfo.MNI / "aseg.nii.gz")
    d = np.asarray(img.dataobj)
    ijk = np.indices(d.shape).reshape(3, -1).T
    x = (ijk @ img.affine[:3, :3].T + img.affine[:3, 3])[:, 0].reshape(d.shape)
    inner = np.isin(d, sfo.INNER) | (np.isin(d, [77, 251, 252, 253, 254, 255]) & (x < 0))
    outer = inner | (d == 3)
    mid = (gaussian_filter(inner.astype(float), 1.0) + gaussian_filter(outer.astype(float), 1.0)) / 2
    verts, F, _, _ = marching_cubes(mid, 0.5, step_size=step)
    V = verts @ img.affine[:3, :3].T + img.affine[:3, 3]
    tri = 0.5 * np.linalg.norm(np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]), axis=1)
    F = F[tri > 1e-6]
    used = np.zeros(len(V), bool)
    used[F.ravel()] = True
    remap = -np.ones(len(V), int)
    remap[used] = np.arange(used.sum())
    V, F = V[used], remap[F]
    n = len(V)
    e = np.r_[F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]
    _, comp = connected_components(sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)), directed=False)
    keep = comp == np.argmax(np.bincount(comp))
    idx = -np.ones(n, int)
    idx[keep] = np.arange(keep.sum())
    return V[keep] / 1000.0, idx[F[np.all(keep[F], axis=1)]]


def clean(V, F):
    F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
    used = np.zeros(len(V), bool)
    used[F.ravel()] = True
    rm = -np.ones(len(V), int)
    rm[used] = np.arange(used.sum())
    return V[used], rm[F]


def collapse(V, F, frac=0.1):
    """Collapse each vertex whose lumped mass is under frac of the median into its nearest neighbour, until none is."""
    for rounds in range(50):
        _, area = sfo.cotangent(V, F)
        bad = np.flatnonzero(area < frac * np.median(area))
        if len(bad) == 0:
            return V, F, rounds
        nb = {}
        for a, b in np.r_[F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]:
            nb.setdefault(a, []).append(b)
            nb.setdefault(b, []).append(a)
        tgt, done = np.arange(len(V)), np.zeros(len(V), bool)
        for v in bad:
            cand = [u for u in nb.get(v, []) if not done[u]]
            if done[v] or not cand:
                continue
            u = min(cand, key=lambda u: np.linalg.norm(V[u] - V[v]))
            tgt[v], done[v], done[u] = u, True, True
        V, F = clean(V, tgt[F])
    raise RuntimeError("slivers left after 50 rounds")


def main():
    import pyacvd
    import pyvista as pv
    # amended 13 Dec before any browser result: marching cubes' and decimation's slivers made lambda_max absurd
    V, F = mesh(1)
    c = pyacvd.Clustering(pv.PolyData(V, np.c_[np.full(len(F), 3), F].ravel()))
    c.subdivide(2)
    c.cluster(CLUSTERS)
    r = c.create_mesh().clean()
    V, F, rounds = collapse(np.asarray(r.points), np.asarray(r.faces).reshape(-1, 4)[:, 1:])
    step = f"ACVD {CLUSTERS}, {rounds} collapse rounds"
    n = len(V)
    assert n >= MIN_VERTS, n
    L, area = sfo.cotangent(V, F)
    M = sp.diags(area).tocsc()
    lmax = float(eigsh(L.tocsc(), k=1, M=M, which="LA", return_eigenvectors=False)[0])
    dt = 0.0005
    while sf.GAMMA * dt * np.sqrt(1 + sf.RE ** 2 * lmax) > 2.5:
        dt /= 2
    p = sf.median_params()
    D = max(1, int(round(p["t0"] / 2 / dt)))
    pole = int(np.argmin(V[:, 1]))
    elec = area * np.exp(-((V - V[pole]) ** 2).sum(axis=1) * sf.K0 ** 2 / 2)
    lam, psi = eigsh(L.tocsc(), k=KMODES, M=M, sigma=-1e-3, which="LM")
    order = np.argsort(lam)
    lam, psi = np.maximum(lam[order], 0.0), psi[:, order]
    BLD.mkdir(parents=True, exist_ok=True)
    np.savez(BLD / "cortex-modes.npz", lam=lam, w=psi.T @ elec, dt=dt, n=n)
    # the Laplacian as a Laplace-Beltrami operator: -M^-1 L, so each row's weights are divided by its mass
    Lr = sp.diags(1.0 / area) @ L
    Lr = Lr.tocsr()
    off = Lr.copy()
    off.setdiag(0)
    off.eliminate_zeros()
    off = (-off).tocsr()
    diag = -Lr.diagonal()
    arrays = {"positions": V.astype(np.float32).ravel(), "faces": F.astype(np.uint32).ravel(),
              "rowPtr": off.indptr.astype(np.uint32), "colIdx": off.indices.astype(np.uint32),
              "weights": off.data.astype(np.float32), "diag": diag.astype(np.float32),
              "electrode": (elec / elec.sum()).astype(np.float32)}
    blob, layout, at = bytearray(), {}, 0
    for k, a in arrays.items():
        b = a.tobytes()
        layout[k] = {"offset": at, "length": int(a.size), "type": "f32" if a.dtype == np.float32 else "u32"}
        blob += b
        at += len(b)
    APP.mkdir(parents=True, exist_ok=True)
    (APP / "cortex.bin").write_bytes(bytes(blob))
    g = dict(ee=p["gee"], ei=p["gei"], es=1.0, se=p["gese"], sr=-1.0, re=-p["gesre"], rs=-p["gsrs"], sn=1.0)
    meta = {"generated_by": "books/T-Theory/neuroscience/cortex_export.py (ISS-180, step 4c)",
            "source": "TemplateFlow tpl-MNI152NLin2009cAsym res-01 seg-aseg: the left mid-thickness surface",
            "licence": "MNI", "notice": NOTICE, "vertices": n, "faces": int(len(F)), "mesh": step,
            "lambdaMax": lmax, "dt": dt, "delaySteps": D, "alpha": p["alpha"], "beta": p["beta"], "gamma": sf.GAMMA,
            "re": sf.RE, "gains": g, "fs": sf.FS, "layout": layout}
    (APP / "cortex.json").write_text(json.dumps(meta, indent=1) + "\n", encoding="utf-8", newline="\n")
    print(f"cortex: {step}, {n} vertices, {len(F)} faces, lambda_max {lmax:.0f}, dt {dt * 1e3:.4f} ms, delay {D} "
          f"steps, {len(blob) / 1e6:.1f} MB")


if __name__ == "__main__":
    main()
