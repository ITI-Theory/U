#!/usr/bin/env python3
"""The books into the browser (ISS-141): each ledger row on a floor, and the app's layers.

    python sherlock/book_floors.py suggest   # registry/book-floors.yaml: Sherlock's floor for each row (the author corrects)
    python sherlock/book_floors.py app       # apps/.../public/model/layers.json: the DOMAINS panel's content

The browser's type (TTLib/Machine/Browser.lean) is Soma(D, σ) = Σ φ : Field σ, Π d ∈ D, Layer(d, σ, φ): a domain's layer at a
floor. Here a layer is the domain's book's ledger rows placed on that floor (their words and their states, from the
model's export, bld/usc/model.json). The floor is suggested from the row's words (registry/floor-words.yaml); a row whose
floor the author sets and marks `confirmed: true` keeps it on every rerun. A row matching no floor's words spans the
floors (`floor: null`): the panel shows it under ACROSS THE FLOORS.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

import yaml

U = Path(__file__).resolve().parents[1]
MODEL = U / "bld" / "usc" / "model.json"
WORDS = U / "registry" / "floor-words.yaml"
OUT = U / "registry" / "book-floors.yaml"
APP = U / "apps" / "instrument" / "visuals" / "soma-field-operator" / "public" / "model" / "layers.json"

# The ledgers' modules to the browser's domains (TTLib.Machine.Browser.Domain); T-Theory's own: the Gateway, the physics
# volume, Book 0, the Atlas and the Course.
DOMAIN = {
    "TTLib.Machine.Atlas": "tTheory", "TTLib.Course": "tTheory", "TTLib.Books.Background": "tTheory",
    "TTLib.Books.Gateway": "tTheory", "TTLib.Books.Physics": "tTheory",
    "TTLib.Books.FormalMathematics": "mathematics", "TTLib.Books.Neuroscience": "neuroscience",
    "TTLib.Books.ComputerScience": "computing", "TTLib.Books.ClinicalPsychology": "trauma",
    "TTLib.Books.Philosophy": "philosophy", "TTLib.Books.ComplexSystems": "complexSystems",
    "TTLib.Books.MusicArts": "musicArts", "TTLib.Books.Geophysics": "geophysics",
    "TTLib.Books.SocialScience": "society", "TTLib.Books.Economics": "economics", "TTLib.Books.Law": "law",
    "TTLib.Books.PPE": "ppe", "TTLib.Books.PsychiatryASD": "rewiring",
}
LABEL = {"tTheory": "T-THEORY", "mathematics": "MATHEMATICS", "neuroscience": "NEUROSCIENCE", "computing": "COMPUTING",
         "trauma": "TRAUMA", "philosophy": "PHILOSOPHY", "complexSystems": "COMPLEX SYSTEMS", "musicArts": "MUSIC AND ARTS",
         "geophysics": "GEOPHYSICS", "society": "SOCIETY", "economics": "ECONOMICS", "law": "LAW", "ppe": "PPE",
         "rewiring": "REWIRING", "mTheory": "M-THEORY"}
# Domains read from a chapter's claims rather than a book's ledger (no ledger: the claims are the content). M-theory's web
# and the compact space (TTLib/Chapters/MTheoryWeb.lean, CompactSpace.lean): the switch the author asked for (1 Dec, ISS-127).
CLAIM_DOMAIN = {"TTLib.Chapters.MTheoryWeb": "mTheory", "TTLib.Chapters.CompactSpace": "mTheory"}


def patterns() -> dict[str, list[re.Pattern]]:
    floors = yaml.safe_load(WORDS.read_text(encoding="utf-8"))["floors"]
    out = {}
    for floor, words in floors.items():
        out[floor] = [re.compile(r"(?<![\w-])" + re.escape(str(w).lower()) + (r"" if len(str(w)) >= 5 else r"s?(?![\w])"))
                      for w in words]
    return out


def rows() -> list[dict]:
    model = json.loads(MODEL.read_text(encoding="utf-8"))
    claims = {c["name"]: c for c in model["claims"]}
    out = []
    for ledger in model["ledgers"]:
        module = ledger["at"]["module"]
        domain = DOMAIN.get(module)
        if not domain:
            continue
        for r in ledger["rows"]:
            c = claims.get(r["claim"], {})
            out.append({"id": r["id"], "domain": domain, "module": module, "claim": r["claim"],
                        "text": " ".join(str(c.get("text", "")).split()), "state": c.get("state", ""),
                        "labels": r.get("labels", []), "verdict": r.get("verdict", "")})
    for c in model["claims"]:
        module = (c.get("at") or {}).get("module", "")
        if module in CLAIM_DOMAIN:
            out.append({"id": c["id"], "domain": CLAIM_DOMAIN[module], "module": module, "claim": c["name"],
                        "text": " ".join(str(c.get("text", "")).split()), "state": c.get("state", ""),
                        "labels": [], "verdict": ""})
    return out


def suggest() -> int:
    pats = patterns()
    homes = yaml.safe_load(WORDS.read_text(encoding="utf-8")).get("homes") or {}
    old = (yaml.safe_load(OUT.read_text(encoding="utf-8")) or {}).get("rows", {}) if OUT.exists() else {}
    table, placed, kept, homed = {}, 0, 0, 0
    for r in rows():
        prev = old.get(r["id"]) or {}
        if prev.get("confirmed"):
            table[r["id"]] = prev
            kept += 1
            continue
        # the row's words and its chapter's (the id's slug: Course.cosmology-60 -> "cosmology")
        slug = re.sub(r"-\d+$", "", r["id"].split(".", 1)[-1]).replace("-", " ")
        text = (r["text"] + " " + slug).lower()
        scores = {f: sum(len(p.findall(text)) for p in ps) for f, ps in pats.items()}
        best = max(scores.items(), key=lambda kv: kv[1])
        floor = best[0] if best[1] > 0 else None
        hits = [f for f, s in sorted(scores.items(), key=lambda kv: -kv[1]) if s > 0][:3]
        if floor is None and r["domain"] in homes:
            floor, hits = homes[r["domain"]], ["home"]
            homed += 1
        table[r["id"]] = {"domain": r["domain"], "floor": floor, "matched": hits, "confirmed": False}
        placed += floor is not None
    head = ("# Each ledger row's floor (ISS-141: the books into the browser), Sherlock's suggestion from its words\n"
            "# (registry/floor-words.yaml; `python sherlock/book_floors.py suggest`). The author corrects `floor` and sets\n"
            "# `confirmed: true`; a confirmed row is kept on every rerun. floor: null spans the floors.\n")
    OUT.write_text(head + yaml.safe_dump({"schema": 1, "rows": table}, sort_keys=False, allow_unicode=True, width=120),
                   encoding="utf-8", newline="\n")
    print(f"book-floors: {len(table)} rows, {placed + kept} on a floor ({kept} confirmed, {homed} at their domain's home), "
          f"{len(table) - placed - kept} across the floors -> {OUT.relative_to(U).as_posix()}")
    return 0


def app() -> int:
    table = (yaml.safe_load(OUT.read_text(encoding="utf-8")) or {}).get("rows", {})
    layers: dict[str, dict[str, list]] = {}
    across: dict[str, list] = {}
    common: dict[str, dict] = {}
    for r in rows():
        t = table.get(r["id"], {})
        item = {"id": r["id"], "text": r["text"][:400], "state": r["state"], "labels": r["labels"], "verdict": r["verdict"],
                "confirmed": bool(t.get("confirmed"))}
        if r["claim"].startswith("TTLib.Books.c"):    # the books' common claims (Books.Common): once, not per book
            common[r["id"]] = item
        elif t.get("floor"):
            layers.setdefault(t["floor"], {}).setdefault(r["domain"], []).append(item)
        else:
            across.setdefault(r["domain"], []).append(item)
    data = {"generated": "by `python sherlock/book_floors.py app` from the model's export and registry/book-floors.yaml; do not edit",
            "domains": [{"id": d, "label": LABEL[d]} for d in LABEL], "layers": layers, "across": across,
            "common": list(common.values())}
    APP.parent.mkdir(parents=True, exist_ok=True)
    APP.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8", newline="\n")
    n = sum(len(v) for f in layers.values() for v in f.values())
    print(f"book-floors app: {n} rows on {len(layers)} floors, {sum(len(v) for v in across.values())} across, "
          f"{len(common)} common to the books -> {APP.relative_to(U).as_posix()}")
    return 0


if __name__ == "__main__":
    sys.exit({"suggest": suggest, "app": app}[sys.argv[1] if len(sys.argv) > 1 else "suggest"]())
