"""Dist/MANIFEST.yaml (ISS-140): every released file, its sha256 and, for a PDF, the release and the
commit it says it was built from (its licence line, lib/format/licence.lua). Written at the end of
`make dist`; the release comes from registry/release.yaml.

    python paper/scripts/dist_manifest.py           # write Dist/MANIFEST.yaml
    python paper/scripts/dist_manifest.py --check   # every file matches the manifest
"""
from __future__ import annotations

import hashlib
import re
import subprocess
import sys
from pathlib import Path

import yaml

U = Path(__file__).resolve().parents[2]
DIST = U.parent / "Dist"
FOLDERS = ("papers", "zenodo", "lulu", "stuff", "nlm-min", "nlm-max", "nlm-uat", "interactive")
BUILT = re.compile(r"(Release [^,]+), built from commit ([0-9a-f]+(?:-dirty)?)")


def entry(path: Path) -> dict:
    e = {"file": path.relative_to(DIST).as_posix(), "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}
    if path.suffix == ".pdf":
        r = subprocess.run(["pdftotext", "-q", "-enc", "UTF-8", str(path), "-"], capture_output=True)
        m = BUILT.search(" ".join(r.stdout.decode("utf-8", "replace").split()))
        e["release"], e["commit"] = (m.group(1), m.group(2)) if m else (None, None)
    return e


def main() -> int:
    release = yaml.safe_load((U / "registry" / "release.yaml").read_text(encoding="utf-8"))
    files = [entry(p) for f in FOLDERS for p in sorted((DIST / f).rglob("*")) if p.is_file()]
    out = DIST / "MANIFEST.yaml"
    if "--check" in sys.argv:
        old = {e["file"]: e["sha256"] for e in yaml.safe_load(out.read_text(encoding="utf-8"))["files"]}
        bad = [e["file"] for e in files if old.get(e["file"]) != e["sha256"]] + sorted(set(old) - {e["file"] for e in files})
        for b in bad:
            print(f"FAIL  {b}: not as in Dist/MANIFEST.yaml")
        print(f"{'FAIL' if bad else 'PASS'}  manifest: {len(files)} files, {len(bad)} differ")
        return 1 if bad else 0
    head = (f"# Written by U/paper/scripts/dist_manifest.py at the end of `make dist` (ISS-140); do not edit.\n"
            f"# A PDF's release and commit are read from its own licence line.\n")
    body = {"release": release["name"], "id": release["id"], "tag": release["tag"], "files": files}
    out.write_text(head + yaml.safe_dump(body, sort_keys=False, allow_unicode=True), encoding="utf-8", newline="\n")
    stale = sum(1 for e in files if e.get("release") is None and e["file"].endswith(".pdf"))
    print(f"wrote {out}: {len(files)} files ({stale} PDFs without a release line: built before ISS-140)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
