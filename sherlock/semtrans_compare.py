"""Hold the Lean port of the senses (lake exe semtrans) to semtrans.py's own build, word by word (ISS-155)."""
import json, sys, zipfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import semtrans
U = Path(__file__).resolve().parents[1]
py = semtrans.build_semtrans(zipfile.ZipFile(semtrans.ZIP))
lean = json.loads((U / "bld" / "sherlock" / "semtrans-lean.json").read_text(encoding="utf-8"))
print("python:", py["senses"], "senses,", py["frames"], "frames,", len(py["words"]), "words")
print("lean:  ", lean["senses"], "senses,", lean["frames"], "frames,", len(lean["words"]), "words")
diff = [w for w in set(py["words"]) | set(lean["words"]) if py["words"].get(w) != lean["words"].get(w)]
print("words that differ:", len(diff))
for w in sorted(diff)[:5]:
    a, b = py["words"].get(w), lean["words"].get(w)
    if a and b:
        for i, (x, y) in enumerate(zip(a, b)):
            if x != y:
                print(w, i, {k: (x.get(k), y.get(k)) for k in x if x.get(k) != y.get(k)}); break
        if len(a) != len(b): print(w, "counts", len(a), len(b))
    else: print(w, "only in", "python" if a else "lean")
sys.exit(1 if diff else 0)
