#!/usr/bin/env python3
"""The products' names, checked (the author, 1 Dec: "when do we use Soma and when is it Somatic ... is this checked?").

The field is the Universal *Somatic* Field (USF: every published title says so); the machine is the *Soma* Machine
(USM). A tracked text file in U, Dist or T.Ops that says "Universal Soma Field" or "Somatic Machine" fails, with its
line. The rule is T.Ops docs/standards/naming.md's.

    python sherlock/names.py        # exit 1 on a wrong form
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REPOS = ["U", "Dist", "T.Ops"]
WRONG = r"Universal Soma Field|Universal Soma-Field|Somatic Machine"
SELF = "sherlock/names.py"


def main() -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    found = []
    for repo in REPOS:
        if not (ROOT / repo / ".git").exists():
            continue
        out = subprocess.run(["git", "-C", str(ROOT / repo), "grep", "-n", "-I", "-i", "-E", WRONG],
                             capture_output=True, text=True, encoding="utf-8").stdout
        for line in out.splitlines():
            path = line.split(":", 1)[0]
            if repo == "U" and path == SELF:
                continue
            found.append(f"{repo}/{line[:200]}")
    for f in found:
        print(f"  FAIL {f}")
    print(f"names: {'0 wrong forms' if not found else f'{len(found)} wrong forms'} (USF the Universal Somatic Field, "
          f"USM the Soma Machine)")
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
