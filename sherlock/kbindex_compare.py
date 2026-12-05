"""Hold the Lean port of the KB index (lake exe kbindex) to semtrans.py's build_kb, key by key (ISS-155)."""
import json, sys, zipfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import semtrans
U = Path(__file__).resolve().parents[1]
with zipfile.ZipFile(semtrans.ZIP) as z:
    py = semtrans.build_kb(z)
lean = json.loads((U / "bld" / "sherlock" / "kb-index-lean.json").read_text(encoding="utf-8"))
bad = 0
for k in py:
    a, b = py[k], lean.get(k)
    if a == b:
        print(f"{k}: identical ({len(a)})"); continue
    bad += 1
    if isinstance(a, list):
        sa, sb = set(a), set(b or [])
        print(f"{k}: python {len(a)}, lean {len(b or [])}; only python {sorted(sa - sb)[:6]}; only lean {sorted(sb - sa)[:6]}")
    else:
        ka = {x for x in a if a[x] != (b or {}).get(x)}; kb_ = {x for x in (b or {}) if x not in a}
        print(f"{k}: python {len(a)}, lean {len(b or {})}; differ {sorted(ka)[:4]} {[(x, a[x], (b or {}).get(x)) for x in sorted(ka)[:2]]}; only lean {sorted(kb_)[:4]}")
sys.exit(1 if bad else 0)
