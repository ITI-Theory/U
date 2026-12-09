#!/usr/bin/env python3
"""cover_letter.py (ISS-137): a paper's cover letter, drafted from its affidavit and its Lean model.

    python sherlock/cover_letter.py SLUG [JOURNAL]   bld/sherlock/cover-letters/SLUG.md
    python sherlock/cover_letter.py --all            every paper with an affidavit and a model

What the paper claims, what is proved, what is open and what the model found wrong come from the model's export
(bld/usc/model.json: each claim's state, computed by the kernel), the title and DOI from the affidavit and
Dist/PAPERS.yaml. The letter states nothing the model does not: a claim's words are the paper's, its state the
kernel's. What only the author can say is left marked: [AUTHOR: ...] (the journal, why it fits, the AI-use
declaration until the paper has one: make -C sherlock ai-use).
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

import yaml

U = Path(__file__).resolve().parents[1]
OUT = U / "bld" / "sherlock" / "cover-letters"
MODEL = U / "bld" / "usc" / "model.json"
PAPERS = U.parent / "Dist" / "PAPERS.yaml"


def affidavits() -> dict[str, dict]:
    out = {}
    for p in sorted((U / "registry" / "affidavits").glob("*.yaml")):
        a = yaml.safe_load(p.read_text(encoding="utf-8")) or {}
        if a.get("id") and a.get("document"):
            out[a["id"]] = a
    return out


def paper_record(slug: str) -> dict:
    if not PAPERS.exists():
        return {}
    data = yaml.safe_load(PAPERS.read_text(encoding="utf-8")) or {}
    items = data.get("canonical_papers", []) if isinstance(data, dict) else data
    return next((p for p in items or [] if isinstance(p, dict) and p.get("slug") == slug), {})


def ai_use(path: Path) -> str | None:
    """The paper's own AI-use declaration (front matter `ai-use:`), if it has one."""
    text = path.read_text(encoding="utf-8") if path.exists() else ""
    m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    fm = yaml.safe_load(m.group(1)) if m else {}
    v = (fm or {}).get("ai-use")
    if not v:
        return None
    draft = str((fm or {}).get("ai-use-status") or "") == "draft"
    return ("[AUTHOR: approve Copilot's draft (ai-use-status: draft, ISS-137):] " if draft else "") + " ".join(str(v).split())


def one_line(s: str, n: int = 220) -> str:
    s = re.sub(r"\s+", " ", s).strip()
    return s if len(s) <= n else s[: n - 1].rsplit(" ", 1)[0] + " …"


def letter(aff: dict, claims: list[dict], journal: str) -> str:
    doc, slug = aff["document"], aff["id"]
    rec = paper_record(slug)
    title = rec.get("source_title") or rec.get("title") or aff.get("title", slug)
    mine = [c for c in claims if c["id"].split(".")[0] == doc]
    by = lambda *states: [c for c in mine if str(c.get("state", "")).startswith(states)]
    proved, derived, opened, refuted = by("kernel-verified"), by("derived"), by("open", "frontier"), by("refuted", "inconsistent")
    source = U / aff.get("source", {}).get("file", "")
    declared = ai_use(source)
    L = [f"# Cover letter: {title}", "",
         f"Drafted by `sherlock/cover_letter.py` from the affidavit `registry/affidavits/{slug}.yaml` and the Lean model "
         f"(`TTheory/{doc}.lean`); every state below is computed by the kernel. Marked [AUTHOR: ...]: only the author can say it.",
         "", "---", "", f"Dear Editor{f' of {journal}' if journal else ''},", "",
         f"I submit *{title}*" + (f" (preprint: https://doi.org/{rec['doi']})" if rec.get("doi") else "")
         + f" for consideration{f' in {journal}' if journal else ''}. [AUTHOR: why this journal, in a sentence.]", "",
         f"Every claim of the paper is stated in Lean 4 (the module `TTheory.{doc}`, in the public repository ITI-Theory/U), "
         f"and its status is computed by Lean's kernel rather than asserted: of its {len(mine)} modelled claims, "
         f"{len(proved)} are proved, {len(derived)} derived under stated assumptions, {len(opened)} open, and {len(refuted)} "
         "refuted by the model itself.", ""]
    if proved:
        L += ["**What is proved** (kernel-verified, on Lean's standard axioms only):", ""]
        L += [f"- {one_line(c['text'])}" for c in proved] + [""]
    if derived:
        L += ["**What is derived under stated assumptions:**", ""] + [f"- {one_line(c['text'])} ({c['state']})" for c in derived] + [""]
    if opened:
        L += ["**What is open** (stated exactly, not yet proved):", ""] + [f"- {one_line(c['text'])}" for c in opened] + [""]
    if refuted:
        L += ["**What the model found wrong** (a proof of the denial; the repair, where one is made, beside it):", ""]
        L += [f"- {one_line(c['text'])}" for c in refuted] + [""]
    L += ["**The use of AI.** " + (declared if declared else
          "[AUTHOR: the paper's AI-use declaration, in the journal's words; `make -C sherlock ai-use` lists the commits "
          "co-authored by an AI it is written from.]"), "",
          "The manuscript is not under consideration elsewhere. [AUTHOR: confirm; conflicts of interest; suggested reviewers.]", "",
          "Yours sincerely,", "", "Alistair Johnson", ""]
    return "\n".join(L)


def main(argv: list[str]) -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    if not argv:
        print(__doc__)
        return 2
    if not MODEL.exists():
        print("cover letter: the model is not exported (make -C sherlock export)")
        return 1
    claims = json.loads(MODEL.read_text(encoding="utf-8"))["claims"]
    affs = affidavits()
    modelled = {c["id"].split(".")[0] for c in claims}
    slugs = [s for s, a in affs.items() if a["document"] in modelled] if argv[0] == "--all" else [argv[0]]
    journal = argv[1] if len(argv) > 1 and argv[0] != "--all" else ""
    OUT.mkdir(parents=True, exist_ok=True)
    for slug in slugs:
        if slug not in affs:
            print(f"cover letter: no affidavit {slug!r} (registry/affidavits/)")
            return 1
        out = OUT / f"{slug}.md"
        out.write_text(letter(affs[slug], claims, journal), encoding="utf-8", newline="\n")
        print(f"cover letter: {slug} ({affs[slug]['document']}) -> {out.relative_to(U).as_posix()}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
