"""The working model, step 4a: Robinson's corticothalamic field on the folded sheet (ISS-180; registered in commit
98c8629c before this code).

The left cerebral hemisphere of BodyParts3D 4.0 (DBCLS, CC BY 4.0), its 19 element meshes welded at 0.5 mm, the
largest component; the cotangent Laplacian and lumped mass; the 200 lowest eigenpairs, M-orthonormal. Step 2's model
(sheet_flat.py) written in these modes: each mode a delay equation with its own lambda, noise independent per mode.
The electrode a Gaussian of sd 1/K0 centred over the occipital pole. W1-W3, W5, W8 and W4' (OpenFit's eyes-open
setting) as before; G1, G2 the geometry's checks; F1 against the flat sheet's peak.

Writes TTLib/Books/Neuroscience/FoldRun.lean (judged in FoldJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
import re
import sys
import time
import zipfile
from pathlib import Path

import numpy as np
import scipy.sparse as sp
from scipy.signal import welch
from scipy.sparse.csgraph import connected_components
from scipy.sparse.linalg import eigsh
from scipy.spatial import cKDTree

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eeg_corticothalamic as ct  # noqa: E402
import memory_dfa as md  # noqa: E402
import sheet_flat as sf  # noqa: E402

U = sf.U
# the surface: BodyParts3D (default; step 4a, commit 98c8629c) or the MNI template (argument mni; step 4a', 4b0cdf3e)
SRC = sys.argv[1] if len(sys.argv) > 1 else "bp3d"
NAME = {"bp3d": "FoldRun", "mni": "FoldMniRun"}[SRC]
OUT = U / "TTLib" / "Books" / "Neuroscience" / f"{NAME}.lean"
MNI = U / "bld" / "anatomy" / "mni"
INNER = [2, 4, 5, 10, 11, 12, 13, 17, 18, 26, 28, 30, 31]
BP3D = U / "bld" / "anatomy" / "bp3d"
HEMI, SFG, WELD, KMODES = "FMA61819", "FMA72654", 0.5, 200
DT, FS, EVERY, RE, GAMMA, K0 = sf.DT, sf.FS, sf.EVERY, sf.RE, sf.GAMMA, sf.K0
HEADER = {"bp3d": f"BodyParts3D 4.0's left cerebral hemisphere (DBCLS, CC BY 4.0), welded at {WELD} mm, the largest component",
          "mni": "The ICBM 2009c template's left mid-thickness surface (TemplateFlow's seg-aseg; the MNI licence: Copyright (C)\n1993-2004 Louis Collins, McConnell Brain Imaging Centre, Montreal Neurological Institute, McGill University),\nthe largest component"}


def elements(fma):
    rows = [l.rstrip("\n").split("\t") for l in open(BP3D / "partof_element_parts.txt", encoding="utf-8")]
    return [r[2] for r in rows[1:] if len(r) == 3 and r[0] == fma]


def read(zf, names, eids):
    vs, fs, off = [], [], 0
    for e in eids:
        v, f = [], []
        for line in zf.read(names[e]).decode("utf-8", "replace").splitlines():
            if line.startswith("v "):
                v.append([float(x) for x in line.split()[1:4]])
            elif line.startswith("f "):
                f.append([int(x.split("/")[0]) - 1 for x in line.split()[1:4]])
        vs.append(np.array(v))
        fs.append(np.array(f) + off)
        off += len(v)
    return np.vstack(vs), np.vstack(fs)


def surface():
    zf = zipfile.ZipFile(BP3D / "partof_BP3D_4.0_obj_99.zip")
    names = {n.rsplit("/", 1)[-1].split(".")[0]: n for n in zf.namelist() if n.endswith(".obj")}
    V, F = read(zf, names, elements(HEMI))
    sfg, _ = read(zf, names, elements(SFG))
    n0 = len(V)
    pairs = cKDTree(V).query_pairs(WELD, output_type="ndarray")
    _, lab = connected_components(sp.coo_matrix((np.ones(len(pairs)), (pairs[:, 0], pairs[:, 1])), shape=(n0, n0)),
                                  directed=False)
    cnt = np.bincount(lab)
    V = np.stack([np.bincount(lab, weights=V[:, i]) / cnt for i in range(3)], axis=1)
    F = lab[F]
    F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
    F = np.unique(np.sort(F, axis=1), axis=0)
    n = len(V)
    e = np.r_[F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]
    _, comp = connected_components(sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)), directed=False)
    big = np.argmax(np.bincount(comp))
    keep = comp == big
    # the share of the original vertices whose welded vertex lies in the largest component
    share = float(np.sum(cnt[keep])) / n0
    idx = -np.ones(n, int)
    idx[keep] = np.arange(keep.sum())
    F = idx[F[np.all(keep[F], axis=1)]]
    V = V[keep] / 1000.0
    return V, F, n0, share, sfg.mean(axis=0) / 1000.0


def surface_mni():
    import nibabel as nib
    from scipy.ndimage import gaussian_filter
    from skimage.measure import marching_cubes
    img = nib.load(MNI / "aseg.nii.gz")
    d = np.asarray(img.dataobj)
    ijk = np.indices(d.shape).reshape(3, -1).T
    x = (ijk @ img.affine[:3, :3].T + img.affine[:3, 3])[:, 0].reshape(d.shape)
    inner = np.isin(d, INNER) | ((np.isin(d, [77, 251, 252, 253, 254, 255])) & (x < 0))
    outer = inner | (d == 3)
    mid = (gaussian_filter(inner.astype(float), 1.0) + gaussian_filter(outer.astype(float), 1.0)) / 2
    verts, F, _, _ = marching_cubes(mid, 0.5)
    V = verts @ img.affine[:3, :3].T + img.affine[:3, 3]
    n0 = len(V)
    # marching cubes leaves zero-area triangles; drop them, and the vertices no face uses (amended 13 Dec, before results)
    tri = 0.5 * np.linalg.norm(np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]), axis=1)
    F = F[tri > 1e-6]
    used = np.zeros(n0, bool)
    used[F.ravel()] = True
    remap = -np.ones(n0, int)
    remap[used] = np.arange(used.sum())
    V, F = V[used], remap[F]
    n = len(V)
    e = np.r_[F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]
    _, comp = connected_components(sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)), directed=False)
    keep = comp == np.argmax(np.bincount(comp))
    idx = -np.ones(n, int)
    idx[keep] = np.arange(keep.sum())
    F = idx[F[np.all(keep[F], axis=1)]]
    return V[keep] / 1000.0, F, n0, float(keep.sum()) / n0


def cotangent(V, F):
    n = len(V)
    rows, cols, vals = [], [], []
    area = np.zeros(n)
    for a, b, c in ((0, 1, 2), (1, 2, 0), (2, 0, 1)):
        u, w = V[F[:, b]] - V[F[:, a]], V[F[:, c]] - V[F[:, a]]
        cross = np.linalg.norm(np.cross(u, w), axis=1)
        cot = np.einsum("ij,ij->i", u, w) / np.maximum(cross, 1e-18)
        rows += [F[:, b], F[:, c]]
        cols += [F[:, c], F[:, b]]
        vals += [0.5 * cot, 0.5 * cot]
        if a == 0:
            tri = 0.5 * cross
    for k in range(3):
        area += np.bincount(F[:, k], weights=tri / 3, minlength=n)
    W = sp.coo_matrix((np.concatenate(vals), (np.concatenate(rows), np.concatenate(cols))), shape=(n, n)).tocsr()
    L = sp.diags(np.asarray(W.sum(axis=1)).ravel()) - W
    return L, area


def simulate(p, lam, w, seconds, seed):
    rng = np.random.default_rng(seed)
    a, b = p["alpha"], p["beta"]
    D = max(1, int(round(p["t0"] / 2 / DT)))
    g = dict(ee=p["gee"], ei=p["gei"], es=1.0, se=p["gese"], sr=-1.0, re=-p["gesre"], rs=-p["gsrs"], sn=1.0)
    K = len(lam)
    y = np.zeros((8, K))
    hist_e = np.zeros((D + 2, K))
    hist_s = np.zeros((D + 2, K))
    steps = int(round(seconds / DT))
    out = np.empty(steps // EVERY)

    def deriv(y, de, ds, n):
        pe, pe1, u, u1, s, s1, r, r1 = y
        f = np.empty_like(y)
        f[0] = pe1
        f[1] = GAMMA ** 2 * (u - pe - RE ** 2 * lam * pe) - 2 * GAMMA * pe1
        f[2] = u1
        f[3] = a * b * (g["ee"] * pe + g["ei"] * u + g["es"] * ds - u) - (a + b) * u1
        f[4] = s1
        f[5] = a * b * (g["se"] * de + g["sr"] * r + g["sn"] * n - s) - (a + b) * s1
        f[6] = r1
        f[7] = a * b * (g["re"] * de + g["rs"] * s - r) - (a + b) * r1
        return f

    for k in range(steps):
        e0, e1 = hist_e[(k - D) % (D + 2)], hist_e[(k - D + 1) % (D + 2)]
        s0, s1 = hist_s[(k - D) % (D + 2)], hist_s[(k - D + 1) % (D + 2)]
        n = rng.standard_normal(K) / math.sqrt(DT)
        k1 = deriv(y, e0, s0, n)
        k2 = deriv(y + DT / 2 * k1, (e0 + e1) / 2, (s0 + s1) / 2, n)
        k3 = deriv(y + DT / 2 * k2, (e0 + e1) / 2, (s0 + s1) / 2, n)
        k4 = deriv(y + DT * k3, e1, s1, n)
        y = y + DT / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
        hist_e[(k + 1) % (D + 2)] = y[0]
        hist_s[(k + 1) % (D + 2)] = y[4]
        if not np.isfinite(y[0, 0]) or abs(y[0]).max() > 1e8:
            return None
        if k % EVERY == 0 and k // EVERY < out.size:
            out[k // EVERY] = float(w @ y[0])
    return out


def analytic(f, p, lam, w):
    om = 2 * np.pi * f
    x = np.array([p["gee"], p["gei"], p["gese"], p["gesre"], p["gsrs"], p["alpha"], p["beta"] / p["alpha"], p["t0"]])
    q2, pre = ct.parts(om, x)
    return pre * ((w ** 2)[None, :] / np.abs(lam[None, :] * RE ** 2 + q2[:, None]) ** 2).sum(axis=1)


def main():
    t = time.time()
    if SRC == "mni":
        V, F, n0, share = surface_mni()
    else:
        V, F, n0, share, sfg = surface()
    L, area = cotangent(V, F)
    A = float(area.sum())
    lam, psi = eigsh(L.tocsc(), k=KMODES, M=sp.diags(area).tocsc(), sigma=-1e-3, which="LM")
    order = np.argsort(lam)
    lam, psi = np.maximum(lam[order], 0.0), psi[:, order]
    weyl = 4 * np.pi * KMODES / A
    print(f"surface: {n0} vertices, {len(V)} kept ({share:.4f}), {len(F)} faces, area {A * 1e4:.0f} cm^2; "
          f"lambda_1..3 {lam[:3].round(2)}, lambda_200 {lam[-1]:.0f} vs Weyl {weyl:.0f} ({time.time() - t:.0f} s)",
          flush=True)
    if SRC == "mni":
        pole = int(np.argmin(V[:, 1]))
    else:
        axis = V.mean(axis=0) - sfg
        pole = int(np.argmax((V - sfg) @ axis))
    d2 = ((V - V[pole]) ** 2).sum(axis=1)
    e = np.exp(-d2 * K0 ** 2 / 2)
    w = psi.T @ (area * e)
    p = sf.median_params()
    skip = int(5 * FS)
    eeg = simulate(p, lam, w, 5 + 180, 0)
    if eeg is None:
        sheet = (0, 0, 0, 999999, 0, 999999)
    else:
        x = eeg[skip:]
        f, pw = welch(x, fs=FS, window="hann", nperseg=int(4 * FS), noverlap=int(2 * FS))
        band = (f >= 2) & (f <= 40)
        r = np.log10(pw[band]) - np.log10(analytic(f[band], p, lam, w))
        spec_err = float(np.sqrt(np.mean((r - r.mean()) ** 2)))
        x60 = x[:int(60 * FS)]
        f6, p6 = welch(x60, fs=FS, window="hann", nperseg=int(4 * FS), noverlap=int(2 * FS))
        has = sf.peak_rule(f6, p6)
        f0, fwhm = ct.measured(f6, p6)
        chi = sf.chi_simple(f6, p6)
        sizes = np.unique(np.round(np.geomspace(2 * FS, 10 * FS, 8)).astype(int))
        dfa = md.dfa(md.envelope(x60, FS, f0), sizes)
        txt = (U / "TTLib" / "Books" / "Neuroscience" / "OpenFit.lean").read_text(encoding="utf-8")
        setting = [int(v) / 1000 for v in re.search(r"def setting : List Int := \[([^\]]+)\]", txt).group(1).split(",")]
        keys = ["gee", "gei", "gese", "gesre", "gsrs", "alpha", "beta", "t0"]
        eo = simulate({k: p[k] * s for k, s in zip(keys, setting)}, lam, w, 5 + 60, 1)
        ratio = 999999.0
        if eo is not None:
            fo, po = welch(eo[skip:], fs=FS, window="hann", nperseg=int(4 * FS), noverlap=int(2 * FS))
            sel = (f6 >= f0 - 1) & (f6 <= f0 + 1)
            ratio = float(po[sel].sum() / p6[sel].sum())
        print(f"W8 spec err {spec_err:.4f} dec | peak rule {has} f0 {f0:.2f} Hz tau {1000 / (math.pi * fwhm):.0f} ms "
              f"chi {chi:.3f} dfa {dfa:.3f} | eyes open ratio {ratio:.3f} ({time.time() - t:.0f} s)", flush=True)
        sheet = (round(1000 * f0) if has else 0, round(1000 / (math.pi * fwhm)) if has else 0, round(1000 * chi),
                 round(1000 * ratio), round(1000 * dfa), round(1000 * spec_err))
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step {"4a'" if SRC == "mni" else "4a"}: the field on the folded sheet (ISS-180), written by books/T-Theory/neuroscience/sheet_fold.py on {datetime.date.today()}

{HEADER[SRC]}; the cotangent Laplacian and lumped mass, the {KMODES} lowest eigenmodes; step 2's model in those modes;
the electrode over the occipital pole. Registered before this code (ISSUES.md, ISS-180, commit
{"4b0cdf3e" if SRC == "mni" else "98c8629c"}); judged in `{"FoldMniJudge" if SRC == "mni" else "FoldJudge"}`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.{NAME}

/-- The surface's vertices, and those in the largest component. -/
def vertices : Nat := {n0}
def keptVertices : Nat := {int(round(share * n0))}

/-- The surface's area (cm^2), the 200th eigenvalue and Weyl's estimate 4 pi 200 / area (per m^2). -/
def areaCm2 : Nat := {round(A * 1e4)}
def lambdaTop : Nat := {round(float(lam[-1]))}
def weylTop : Nat := {round(weyl)}

/-- The alpha peak, its memory, the background, the eyes-open ratio, the DFA exponent, W8's error. -/
def sheet : WorkingModel.Sheet := ⟨{", ".join(str(v) for v in sheet)}⟩

end TTLib.Books.Neuroscience.{NAME}
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
