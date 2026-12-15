"""Black-hole ringdowns, the record (Astrophysics and Cosmology, R1-R2).
Registered in commit 47f2cc9f before the table was downloaded.

The LVK GWTC-3 tests of general relativity (arXiv 2112.06861), from its source: the single damped-sinusoid (DS) fit
of the fundamental mode, which leaves frequency and damping time free (tab_rin_freq_tau_results.tex), and the IMR
remnant spin (tab_rin_pyring_results.tex). Per event: (name, f, f+, f- in Hz; tau, tau+, tau- in tenths of a ms;
the IMR spin in hundredths), the tables' digits as integers. Writes TTLib/Books/AstrophysicsCosmology/Ringdown.lean.
Prints counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import re
import tarfile
import urllib.request
from pathlib import Path

U = Path(__file__).resolve().parents[3]
D = U / "bld" / "data" / "ringdown"
OUT = U / "TTLib" / "Books" / "AstrophysicsCosmology" / "Ringdown.lean"
SRC = "https://arxiv.org/e-print/2112.06861"
NUM = r"\$\s*([0-9.]+)\s*\^\{\+\s*([0-9.]+)\s*\}_\{-\s*([0-9.]+)\s*\}\s*\$"


def member(name):
    D.mkdir(parents=True, exist_ok=True)
    src = D / "tgr.src"
    if not src.exists():
        req = urllib.request.Request(SRC, headers={"User-Agent": "Mozilla/5.0"})
        src.write_bytes(urllib.request.urlopen(req, timeout=180).read())
    with tarfile.open(src) as t:
        return t.extractfile(name).read().decode("utf-8")


def records(tex):
    body = tex[tex.index(r"\midrule") + len(r"\midrule"): tex.index(r"\bottomrule")]
    out = {}
    for rec in body.split(r"\\[0.075cm]"):
        cells = [c.strip() for c in rec.split("&")]
        if len(cells) < 2:
            continue
        out[cells[0].replace("\\_", "_")] = cells[1:]
    return out


def triple(cell, scale):
    m = re.fullmatch(NUM, cell.replace(" ", ""))
    return tuple(int(round(float(x) * scale)) for x in m.groups())


def main():
    ft = records(member("tab_rin_freq_tau_results.tex"))
    py = records(member("tab_rin_pyring_results.tex"))
    rows = []
    for name, c in ft.items():
        cells = [x for x in c if "hphantom" not in x]
        f = triple(cells[1], 1)
        tau = triple(cells[3], 10)
        spin = [x for x in py[name] if "hphantom" not in x][4]
        a = int(round(float(re.match(r"\$\s*([0-9.]+)", spin).group(1)) * 100))
        rows.append(f'("{name}", {f[0]}, {f[1]}, {f[2]}, {tau[0]}, {tau[1]}, {tau[2]}, {a})')
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Black-hole ringdowns, the record (Astrophysics and Cosmology, R1-R2), written by
books/T-Theory/astrophysics-cosmology/ringdown.py on {datetime.date.today()}

LVK GWTC-3 tests of general relativity, as registered (commit 47f2cc9f): the damped-sinusoid fit of the fundamental
mode, (event, f, f+, f- Hz; tau, tau+, tau- in tenths of a ms; the IMR remnant spin in hundredths), redshifted, 90%
credible bounds. Generated: do not edit.
-/

namespace TTLib.Books.AstrophysicsCosmology.Ringdown

def events : List (String × Nat × Nat × Nat × Nat × Nat × Nat × Nat) :=
  [{(",\n   ").join(rows)}]

end TTLib.Books.AstrophysicsCosmology.Ringdown
""", encoding="utf-8", newline="\n")
    print(f"{len(rows)} events")


if __name__ == "__main__":
    main()
