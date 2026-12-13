"""The threshold as a pole (ISS-176, Complex Systems; registered in commit 2759377a before the data were read).

SNAP's ca-GrQc (the arXiv General Relativity collaboration network; Leskovec, Kleinberg and Faloutsos 2007), undirected,
self-loops and duplicates dropped, its largest connected component. lambda_A, the adjacency's spectral radius;
lambda_B, the non-backtracking matrix's, from [[A, I - D], [I, 0]]. Bond percolation at T = 0.005 ... 0.400, 100
realisations each (seed 0); chi(T) the mean of the summed squared sizes of all clusters but the largest, over N; T_sim
its maximum's T.

Writes TTLib/Books/ComplexSystems/Pole.lean (judged in PoleJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import gzip
import sys
import urllib.request
from pathlib import Path

import numpy as np
import scipy.sparse as sp
from scipy.sparse.csgraph import connected_components
from scipy.sparse.linalg import eigs, eigsh

U = Path(__file__).resolve().parents[3]
# the network: ca-GrQc (default; registered 12 Dec), p2p-Gnutella08 (argument gnutella; registered 13 Dec, ff39faf1) or
# oregon1_010331 (argument oregon; registered 13 Dec, fd61e226)
NET = sys.argv[1] if len(sys.argv) > 1 else "grqc"
FILE = {"grqc": "ca-GrQc.txt.gz", "gnutella": "p2p-Gnutella08.txt.gz", "oregon": "oregon1_010331.txt.gz"}[NET]
NAME = {"grqc": "Pole", "gnutella": "PoleGnutella", "oregon": "PoleOregon"}[NET]
DATA = U / "bld" / "complex" / FILE
URL = f"https://snap.stanford.edu/data/{FILE}"
OUT = U / "TTLib" / "Books" / "ComplexSystems" / f"{NAME}.lean"
TS = [round(0.005 * i, 3) for i in range(1, 81)]
REALISATIONS = 100


def load():
    if not DATA.exists():
        urllib.request.urlretrieve(URL, DATA)
    edges = set()
    with gzip.open(DATA, "rt") as f:
        for line in f:
            if line.startswith("#"):
                continue
            a, b = map(int, line.split()[:2])
            if a != b:
                edges.add((min(a, b), max(a, b)))
    nodes = sorted({x for e in edges for x in e})
    idx = {v: i for i, v in enumerate(nodes)}
    e = np.array([(idx[a], idx[b]) for a, b in edges])
    n = len(nodes)
    a = sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)).tocsr()
    a = a + a.T
    _, labels = connected_components(a, directed=False)
    big = np.argmax(np.bincount(labels))
    keep = np.flatnonzero(labels == big)
    a = a[keep][:, keep].tocsr()
    return a


def spectra(a):
    n = a.shape[0]
    la = float(eigsh(a.astype(float), k=1, which="LA")[0][0])
    d = sp.diags(np.asarray(a.sum(axis=1)).ravel())
    i = sp.identity(n, format="csr")
    m = sp.bmat([[a, i - d], [i, None]], format="csr").astype(float)
    vals = eigs(m, k=1, which="LR")[0]
    lb = float(np.real(vals[0]))
    return la, lb


def clustering(a):
    k = np.asarray(a.sum(axis=1)).ravel()
    tri = np.asarray((a @ a).multiply(a).sum(axis=1)).ravel() / 2
    c = np.zeros_like(k, dtype=float)
    ok = k >= 2
    c[ok] = 2 * tri[ok] / (k[ok] * (k[ok] - 1))
    return float(c.mean()), k


def percolation(a, rng):
    up = sp.triu(a, k=1).tocoo()
    rows, cols = up.row, up.col
    n = a.shape[0]
    chi, giant = [], []
    for t in TS:
        cs, gs = 0.0, 0.0
        for _ in range(REALISATIONS):
            keep = rng.random(len(rows)) < t
            g = sp.coo_matrix((np.ones(keep.sum()), (rows[keep], cols[keep])), shape=(n, n))
            _, lab = connected_components(g, directed=False)
            sizes = np.bincount(lab).astype(float)
            big = sizes.max()
            cs += (np.sum(sizes ** 2) - big ** 2) / n
            gs += big / n
        chi.append(cs / REALISATIONS)
        giant.append(gs / REALISATIONS)
    return np.array(chi), np.array(giant)


def main():
    a = load()
    n = a.shape[0]
    m = int(a.nnz // 2)
    la, lb = spectra(a)
    c, k = clustering(a)
    kmean = float(k.mean())
    config = kmean / (float((k ** 2).mean()) - kmean)
    chi, giant = percolation(a, np.random.default_rng(0))
    i = int(np.argmax(chi))
    tsim = TS[i]
    j = min(len(TS) - 1, TS.index(round(min(2 * tsim, TS[-1]), 3)))
    print(f"N {n}, edges {m}, <k> {kmean:.3f}, clustering {c:.3f}")
    print(f"1/lambda_A {1 / la:.4f}, 1/lambda_B {1 / lb:.4f}, 1/<k> {1 / kmean:.4f}, config {config:.4f}")
    print(f"T_sim {tsim}, giant there {giant[i]:.3f}, at 2 T_sim {giant[j]:.3f}")

    q = lambda x, s=10000: round(x * s)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the threshold as a pole, its record (ISS-176), written by books/T-Theory/complex-systems/pole_network.py on {datetime.date.today()}

SNAP's { {'grqc': 'ca-GrQc', 'gnutella': 'p2p-Gnutella08 (links undirected)', 'oregon': 'oregon1_010331 (links undirected)'}[NET] }, its largest connected component; bond percolation at T = 0.005 to 0.400, {REALISATIONS} realisations
each. Registered before the data were read (ISSUES.md, ISS-176, commit { {'grqc': '2759377a', 'gnutella': 'ff39faf1', 'oregon': 'fd61e226'}[NET] }); judged in `{NAME}Judge`. Thresholds and
shares in ten-thousandths, degrees and clustering in thousandths. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.{NAME}

def nodes : Nat := {n}
def edges : Nat := {m}
/-- Mean degree and the clustering coefficient, thousandths. -/
def meanDegree : Nat := {q(kmean, 1000)}
def clusteringCoeff : Nat := {q(c, 1000)}
/-- 1/lambda_B (the non-backtracking propagator's pole), 1/lambda_A, 1/<k>, the configuration model's threshold. -/
def invLambdaB : Nat := {q(1 / lb)}
def invLambdaA : Nat := {q(1 / la)}
def invMeanDegree : Nat := {q(1 / kmean)}
def configThreshold : Nat := {q(config)}
/-- The simulated threshold: the T of the susceptibility's maximum. -/
def tSim : Nat := {q(tsim)}
/-- The largest cluster's share at T_sim and at twice it. -/
def giantAt : Nat := {q(float(giant[i]))}
def giantAtTwice : Nat := {q(float(giant[j]))}

end TTLib.Books.ComplexSystems.{NAME}
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
