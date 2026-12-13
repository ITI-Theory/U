"""The working model, step 4c': the cortex's modes for the browser (ISS-180; registered in commit 3fab4015 before any
code).

Reads the mesh step 4c wrote (the app's public/anatomy/cortex.json and .bin), recomputes its cotangent Laplacian and
lumped mass, and writes the 200 lowest modes (M-orthonormal) to public/anatomy/cortex-modes.json and .bin: the
eigenvalues and the electrode's weights in float32, the modes' values at the vertices in int8 with a scale per mode
(display only), vertex by vertex. Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import json
import sys
from pathlib import Path

import numpy as np
import scipy.sparse as sp
from scipy.sparse.linalg import eigsh

sys.argv = sys.argv[:1] + ["mni"]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import sheet_fold as sfo  # noqa: E402
import sheet_flat as sf  # noqa: E402

APP = sf.U / "apps" / "instrument" / "visuals" / "soma-field-operator" / "public" / "anatomy"
K, DT = 200, 0.0005


def main():
    meta = json.loads((APP / "cortex.json").read_text(encoding="utf-8"))
    blob = (APP / "cortex.bin").read_bytes()

    def arr(name, dtype):
        lay = meta["layout"][name]
        return np.frombuffer(blob, dtype=dtype, count=lay["length"], offset=lay["offset"])

    V = arr("positions", np.float32).reshape(-1, 3).astype(float)
    F = arr("faces", np.uint32).reshape(-1, 3).astype(int)
    elec = arr("electrode", np.float32).astype(float)
    L, area = sfo.cotangent(V, F)
    lam, psi = eigsh(L.tocsc(), k=K, M=sp.diags(area).tocsc(), sigma=-1e-3, which="LM")
    order = np.argsort(lam)
    lam, psi = np.maximum(lam[order], 0.0), psi[:, order]
    w = psi.T @ elec
    scale = np.abs(psi).max(axis=0) / 127.0
    q = np.round(psi / scale).astype(np.int8)
    stable = sf.GAMMA * DT * np.sqrt(1 + sf.RE ** 2 * lam[-1])
    arrays = {"lambda": lam.astype(np.float32), "weights": w.astype(np.float32), "scale": scale.astype(np.float32),
              "modes": q.ravel()}
    out, layout, at = bytearray(), {}, 0
    for k, a in arrays.items():
        b = a.tobytes()
        layout[k] = {"offset": at, "length": int(a.size), "type": {"float32": "f32", "int8": "i8"}[str(a.dtype)]}
        out += b
        at += len(b)
    (APP / "cortex-modes.bin").write_bytes(bytes(out))
    m = {k: meta[k] for k in ("source", "licence", "notice", "vertices", "alpha", "beta", "gamma", "re", "gains", "fs")}
    m.update({"generated_by": "books/T-Theory/neuroscience/modes_export.py (ISS-180, step 4c')", "modes": K, "dt": DT,
              "delaySteps": max(1, int(round(sf.median_params()["t0"] / 2 / DT))), "layout": layout})
    (APP / "cortex-modes.json").write_text(json.dumps(m, indent=1) + "\n", encoding="utf-8", newline="\n")
    print(f"modes: {K} of {len(V)} vertices, lambda {lam[1]:.0f} ... {lam[-1]:.0f}, RK4 at {DT * 1e3} ms "
          f"(gamma dt sqrt(1 + re^2 lambda_max) = {stable:.2f}), {len(out) / 1e6:.1f} MB")


if __name__ == "__main__":
    main()
