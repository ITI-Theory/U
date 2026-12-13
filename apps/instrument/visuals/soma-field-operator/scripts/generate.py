#!/usr/bin/env python3
"""Generate the Soma Field Operator data module from U/registry."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from typing import Any

try:
    import yaml
except ModuleNotFoundError as exc:  # pragma: no cover - exercised by local setup
    raise SystemExit("PyYAML is required: install `PyYAML` in the project Python environment.") from exc


APP_ROOT = Path(__file__).resolve().parents[1]
REPO_ROOT = Path(__file__).resolve().parents[5]
DIST_ROOT = REPO_ROOT.parent / "Dist"
REGISTRY_ROOT = REPO_ROOT / "registry"
GENERATED_ROOT = APP_ROOT / "generated"
CLAIM_BADGES = {"FORMAL", "SOURCED", "INTERPRETIVE"}
EVIDENCE_LABELS = {"kernel-verified", "derived-under-assumptions", "simulated", "empirical-result", "interpretive", "open-hypothesis"}
ERA_BANDS = {"cosmic", "geological", "palaeontology", "human", "philosophy"}
ERA_THEMES = {
    "cosmic", "earth", "egypt", "babylon", "greece", "islamic-golden-age", "medieval",
    "renaissance", "enlightenment", "modern", "present", "expressionism", "constructivism",
    "bauhaus", "color-field", "pop-art", "street-art",
}
UNPUBLISHED_SOURCE_BASE_URL = "https://www.t-theory.org/atlas"
ZOOMABLE_SOURCE = REPO_ROOT / "paper" / "soma" / "zoomable-somatic-field" / "zoomable-somatic-field.md"
PLACEHOLDER_MIND_TEXT = "Information/organization row from source; interpretive unless specifically sourced."
DISALLOWED_EQUATION_PATTERNS = [
    r"(?<!\\)sqrt\(",
    r"(?<!\\)\bgrad\b",
    r"(?<!\\)\bnabla\b",
    r"(?<!\\)\bpartial_",
    r"(?<!\\)\bd_t\b",
    r"(?<!\\)\bBox\b",
    r"(?<!\\)\bdot\b",
    r"<x\s*\|",
    r"(?<!\\)\bpi\b",
    r"(?<!\\)\bdelta\b",
    r"\bproportional to\b",
]


# The registry cites TTLib's equations ('{{Eq id}}', '{{Eq id | case=c}}', ISS-141): each is resolved from TTLib's
# export (`make ttlib`) as the YAML is read, so the app's data holds the LaTeX and Lean is its one source.
TTLIB_EQUATIONS = REPO_ROOT / "TTLib" / "data" / "equations.json"
# The splash (ISS-175; the author, 12 Dec 2026: "ttlib pls for the splash"): what [T]-Theory is, from TTLib.Programme
# (`make ttlib`), each key claim with its state as the model computes it (bld/usc/model.json, `make -C sherlock export`).
TTLIB_PROGRAMME = REPO_ROOT / "TTLib" / "data" / "programme.json"
TTLIB_PENROSE_LEAN = REPO_ROOT / "TTLib" / "data" / "penrose-lean.json"
MODEL_EXPORT = REPO_ROOT / "bld" / "usc" / "model.json"
STATE_WORDS = [("kernel-verified", "proved in Lean"), ("derived", "derived under assumptions"), ("refuted", "refuted"),
               ("open", "open")]


def load_programme() -> dict[str, Any]:
    return json.loads(TTLIB_PROGRAMME.read_text(encoding="utf-8"))


def load_baseline_lean() -> dict[str, Any]:
    """The 4D baseline in Lean (TTLib/Penrose/InLean.lean, penrose-lean.json): each of Penrose's key equations with its
    grade (proved, held, ours, missing), grouped by the levels the catalogue maps it to, for the physics-baseline view."""
    if not TTLIB_PENROSE_LEAN.exists():
        raise SystemExit(f"{TTLIB_PENROSE_LEAN.relative_to(REPO_ROOT)} is missing; run `make ttlib`")
    data = json.loads(TTLIB_PENROSE_LEAN.read_text(encoding="utf-8"))
    by_level: dict[str, list[dict[str, Any]]] = {}
    for row in data["rows"]:
        eq = _ttlib[row["id"]]
        section = next((s["baseline"].rsplit(", ", 1)[-1] for s in eq.get("sources", []) if "baseline" in s), "")
        entry = {"id": row["id"], "name": eq["name"], "tex": eq["tex"], "section": section, "grade": row["grade"],
                 "library": row.get("library", ""), "decl": row.get("theorem") or row.get("decl") or "",
                 "note": row.get("note", "")}
        for level in eq.get("levels", []):
            by_level.setdefault(level, []).append(entry)
    return {"source": "TTLib/Penrose/InLean.lean", "counts": data["counts"], "byLevel": by_level}


def load_model_claims() -> dict[str, Any]:
    """THE MODEL (registry/model.yaml), each claim's `tested` ids resolved to the books' registered tests: the test's
    words and its verdict as Lean computes it (bld/usc/model.json). Fails on an id the model does not have."""
    path = REGISTRY_ROOT / "model.yaml"
    if not path.exists():
        return {}
    claims = (load_yaml(path) or {}).get("claims") or {}
    if not any(c.get("tested") for c in claims.values()):
        return claims
    if not MODEL_EXPORT.exists():
        raise SystemExit(f"{MODEL_EXPORT}: missing; run `make -C sherlock export` (registry/model.yaml's tests)")
    model = {c["id"]: c for c in json.loads(MODEL_EXPORT.read_text(encoding="utf-8"))["claims"]}
    out: dict[str, Any] = {}
    for cid, c in claims.items():
        c = dict(c)
        tested = []
        for tid in c.get("tested") or []:
            m = model.get(tid)
            if m is None:
                raise SystemExit(f"registry/model.yaml: {cid} names test {tid}, which {MODEL_EXPORT} does not have")
            state = m["state"]
            verdict = "refuted" if state.startswith("refuted") else "holds" if state.startswith("kernel-verified") else "open"
            tested.append({"id": tid, "text": m["text"], "verdict": verdict})
        if tested:
            c["tested"] = tested
        out[cid] = c
    return out


def splash_text(errors: list[str]) -> str:
    """The statement, then each key claim: its title, its words, its computed state and the reading beyond it."""
    if not TTLIB_PROGRAMME.exists():
        errors.append(f"{TTLIB_PROGRAMME}: missing; run `make ttlib`")
        return ""
    if not MODEL_EXPORT.exists():
        errors.append(f"{MODEL_EXPORT}: missing; run `make -C sherlock export` (the key claims' states)")
        return ""
    prog = load_programme()
    states = {c["id"]: c["state"] for c in json.loads(MODEL_EXPORT.read_text(encoding="utf-8"))["claims"]}
    paras = [prog["statement"]]
    for k in prog["keys"]:
        st = states.get(k["claim"])
        if st is None:
            errors.append(f"splash: key claim {k['id']} ({k['claim']}) has no state in {MODEL_EXPORT}")
            continue
        words = next((w for pre, w in STATE_WORDS if st.startswith(pre)), st)
        reading = f" Read: {k['reading']}." if k["reading"] else ""
        paras.append(f"{k['title']}. {k['text'].rstrip('.')} ({words}).{reading}")
    return "\n\n".join(paras)
EQ_CITE = re.compile(r"^\{\{\s*Eq\s+([\w.-]+)(?:\s*\|?\s*case\s*=\s*([\w-]+))?\s*\}\}$")
EQ_INLINE = re.compile(r"\{\{\s*Eq\s+[\w.-]+(?:\s*\|?\s*case\s*=\s*[\w-]+)?\s*\}\}")
_ttlib: dict[str, Any] | None = None


def ttlib_tex(value: Any) -> Any:
    global _ttlib
    if isinstance(value, dict):
        return {k: ttlib_tex(v) for k, v in value.items()}
    if isinstance(value, list):
        return [ttlib_tex(v) for v in value]
    if not isinstance(value, str) or not value.startswith("{{"):
        return value
    m = EQ_CITE.match(value.strip())
    if not m:
        raise ValueError(f"cannot read the TTLib citation {value!r}")
    if _ttlib is None:
        if not TTLIB_EQUATIONS.exists():
            raise SystemExit(f"{TTLIB_EQUATIONS.relative_to(REPO_ROOT)} is missing; run `make ttlib`")
        _ttlib = {e["id"]: e for e in json.loads(TTLIB_EQUATIONS.read_text(encoding="utf-8"))}
    e = _ttlib.get(m.group(1))
    if e is None:
        raise ValueError(f"no equation {m.group(1)!r} in TTLib")
    if m.group(2):
        cases = {c["id"]: c["tex"] for c in e["cases"]}
        if m.group(2) not in cases:
            raise ValueError(f"TTLib's {m.group(1)!r} has no case {m.group(2)!r}")
        return cases[m.group(2)]
    return e["tex"]


def load_yaml(path: Path) -> dict[str, Any]:
    with path.open("r", encoding="utf-8") as handle:
        data = yaml.safe_load(handle) or {}
    if not isinstance(data, dict):
        raise ValueError(f"{path}: expected a YAML mapping")
    return ttlib_tex(data)


def slugify(value: str) -> str:
    slug = re.sub(r"[^a-z0-9]+", "-", value.lower()).strip("-")
    return slug or "source"


def load_paper_registry() -> tuple[dict[str, dict[str, Any]], dict[str, list[dict[str, Any]]]]:
    papers_path = DIST_ROOT / "PAPERS.yaml"
    data = load_yaml(papers_path)
    records: dict[str, dict[str, Any]] = {}
    by_slug: dict[str, dict[str, Any]] = {}
    collections: list[dict[str, Any]] = []
    for section_name, section_value in data.items():
        if not isinstance(section_value, list):
            continue
        for entry in section_value:
            if not isinstance(entry, dict) or not isinstance(entry.get("id"), str):
                continue
            record = {
                "id": entry["id"],
                "slug": entry.get("slug") or slugify(entry["id"]),
                "title": entry.get("title") or entry.get("source_title") or entry["id"],
                "source_title": entry.get("source_title"),
                "doi": entry.get("doi"),
                "status": entry.get("status"),
                "section": section_name,
            }
            doi = record["doi"]
            if doi:
                record["url"] = f"https://doi.org/{doi}"
                record["publication_label"] = "published"
            else:
                record["url"] = f"{UNPUBLISHED_SOURCE_BASE_URL}/{record['slug']}"
                record["publication_label"] = "not yet published"
            records[record["id"]] = record
            by_slug[record["slug"]] = record
            if section_name == "collections":
                collections.append({**record, "members": entry.get("members", [])})

    related_collections: dict[str, list[dict[str, Any]]] = {}
    for collection in collections:
        for member in collection.get("members", []):
            if isinstance(member, dict):
                slug = member.get("slug")
            else:
                slug = member
            if not slug:
                continue
            member_record = by_slug.get(slug)
            if member_record:
                related_collections.setdefault(member_record["id"], []).append({
                    key: collection[key]
                    for key in ("id", "slug", "title", "doi", "status", "url", "publication_label")
                    if key in collection
                })
    return records, related_collections


def resolve_source_id(source_id: str, papers: dict[str, dict[str, Any]]) -> dict[str, Any]:
    if source_id in papers:
        return {**papers[source_id], "kind": "paper"}
    pathish = source_id.replace("\\", "/")
    name = Path(pathish).stem if "." in Path(pathish).name else pathish.split("/")[-1]
    slug = slugify(name)
    title = name.replace("-", " ").replace("_", " ").title()
    if "field-atlas" in pathish:
        title = f"Field Atlas — {title}"
        kind = "atlas"
    elif pathish.endswith(".lean"):
        title = f"Lean proof surface — {title}"
        kind = "proof"
    else:
        kind = "unpublished"
    return {
        "id": source_id,
        "slug": slug,
        "title": title,
        "doi": None,
        "status": "not-yet-published",
        "url": f"{UNPUBLISHED_SOURCE_BASE_URL}/{slug}",
        "publication_label": "not yet published",
        "kind": kind,
        "repo_path": source_id,
    }


def resolve_sources(source_ids: list[Any], papers: dict[str, dict[str, Any]]) -> list[dict[str, Any]]:
    resolved = []
    for source_id in source_ids:
        if isinstance(source_id, str):
            resolved.append(resolve_source_id(source_id, papers))
    return resolved


def extract_front_matter_field(path: Path, key: str) -> Any:
    text = path.read_text(encoding="utf-8")
    match = re.match(r"---\n(.*?)\n---\n?", text, re.S)
    if not match:
        return None
    data = yaml.safe_load(match.group(1)) or {}
    if not isinstance(data, dict):
        return None
    value = data.get(key)
    # an equation the prose cites from TTLib ({{Eq id}}), as the reader sees it: inline LaTeX
    if isinstance(value, str):
        value = EQ_INLINE.sub(lambda m: "$" + ttlib_tex(m.group(0)) + "$", value)
    return value


def validate_equation(value: Any, location: str, errors: list[str]) -> None:
    if not isinstance(value, str) or not value.strip():
        errors.append(f"{location}: equation must be a non-empty LaTeX string")
        return
    for pattern in DISALLOWED_EQUATION_PATTERNS:
        if re.search(pattern, value):
            errors.append(f"{location}: equation contains bare ASCII pattern {pattern!r}: {value!r}")


def validate_level_text(level: dict[str, Any], location: str, errors: list[str]) -> None:
    mind = level.get("atlas_rows", {}).get("mind")
    if mind == PLACEHOLDER_MIND_TEXT:
        errors.append(f"{location}: atlas_rows.mind still contains the placeholder text")
    explain = level.get("explain", {})
    for register in ("general", "specialist"):
        value = explain.get(register)
        text = value.get("text") if isinstance(value, dict) else value
        if not isinstance(text, str) or not text.strip():
            errors.append(f"{location}: explain.{register} must be a non-empty explanation")
        elif text.startswith("Migrated from"):
            errors.append(f"{location}: explain.{register} must be explanatory prose, not a migration note")


def parse_front_matter(path: Path) -> tuple[dict[str, Any], str]:
    text = path.read_text(encoding="utf-8")
    if not text.startswith("---\n"):
        return {}, text.strip()
    match = re.match(r"---\n(.*?)\n---\n?(.*)", text, re.S)
    if not match:
        raise ValueError(f"{path}: malformed front matter")
    data = yaml.safe_load(match.group(1)) or {}
    if not isinstance(data, dict):
        raise ValueError(f"{path}: edge front matter must be a mapping")
    return data, match.group(2).strip()


def validate_claims(container: dict[str, Any], location: str, errors: list[str]) -> None:
    claims = container.get("claims")
    if isinstance(claims, dict):
        for key, value in claims.items():
            if value not in CLAIM_BADGES:
                errors.append(f"{location}: claims.{key} must be one of {sorted(CLAIM_BADGES)}, got {value!r}")
    elif "claim" in container:
        if container["claim"] not in CLAIM_BADGES:
            errors.append(f"{location}: claim must be one of {sorted(CLAIM_BADGES)}, got {container['claim']!r}")
    else:
        errors.append(f"{location}: missing claim badge")


def bibliography_keys() -> set[str]:
    text = (REPO_ROOT / "paper" / "bibliography.bib").read_text(encoding="utf-8")
    return set(re.findall(r"@\w+\{([^,\s]+)", text))


def discover_renderers() -> set[str]:
    renderers_dir = APP_ROOT / "renderers"
    if not renderers_dir.exists():
        return set()
    return {path.stem for path in renderers_dir.glob("*.js") if path.stem != "index"}


def load_registry() -> tuple[list[dict[str, Any]], list[dict[str, Any]], list[dict[str, Any]], list[dict[str, Any]], dict[str, Any], dict[str, Any], str, dict[str, Any]]:
    errors: list[str] = []
    papers, related_collections = load_paper_registry()

    # One set of types (ISS-063): each level's OpenCyc class and Sherlock's verdicts on it
    # (registry/level-types.yaml, written by sherlock/level_types.py); the app's guard reads them.
    level_types = (load_yaml(REGISTRY_ROOT / "level-types.yaml") or {}).get("levels", {})
    levels = []
    for path in sorted((REGISTRY_ROOT / "levels").glob("*.yaml")):
        level = load_yaml(path)
        level_id = level.get("id")
        typed = level_types.get(level_id)
        if not typed or "person" not in typed:
            errors.append(f"{path.relative_to(REPO_ROOT)}: no type in registry/level-types.yaml (run python sherlock/level_types.py --write)")
        else:
            level["cyc_type"] = {key: typed.get(key) for key in ("cyc", "bears_feelings", "bears_feelings_why", "person")}
        if not isinstance(level_id, str):
            errors.append(f"{path}: missing string id")
        elif level_id != path.stem:
            errors.append(f"{path}: id {level_id!r} must match file name {path.stem!r}")
        validate_claims(level, str(path.relative_to(REPO_ROOT)), errors)
        validate_equation(level.get("equation"), f"{path.relative_to(REPO_ROOT)}: equation", errors)
        validate_equation(level.get("atlas_rows", {}).get("equation_setting"), f"{path.relative_to(REPO_ROOT)}: atlas_rows.equation_setting", errors)
        validate_level_text(level, str(path.relative_to(REPO_ROOT)), errors)
        rhyme = level.get("rhyme")
        if rhyme is not None:  # a visual rhyme (ISS-083): another level's motion, badged INTERPRETIVE
            known = {p.stem for p in (REGISTRY_ROOT / "levels").glob("*.yaml")}
            if not isinstance(rhyme, dict) or rhyme.get("motion") not in ("sliding-plates", "debris-ring") \
                    or rhyme.get("with") not in known or rhyme.get("with") == level_id or not rhyme.get("note"):
                errors.append(f"{path.relative_to(REPO_ROOT)}: rhyme needs motion (sliding-plates | debris-ring), with (another level id) and note")
        lean_tau = LEAN_RESPONSE.get(level_id)  # ISS-142: TTLib/Chapters/Reading.lean's floorResponseExp copies response_time
        rt = re.match(r"10\^(-?\d+) s$", str(level.get("response_time", "")))
        if lean_tau is not None and (not rt or int(rt.group(1)) != lean_tau):
            errors.append(f"{path.relative_to(REPO_ROOT)}: response_time {level.get('response_time')} differs from TTLib/Chapters/Reading.lean's floorResponseExp ({lean_tau})")
        if level.get("medium") not in MEDIA:  # ISS-158: the state of matter the vessel moves through at this level
            errors.append(f"{path.relative_to(REPO_ROOT)}: medium must be one of {', '.join(MEDIA)}")
        level["resolved_sources"] = resolve_sources(level.get("sources", []), papers)
        related = []
        for source in level["resolved_sources"]:
            related.extend(related_collections.get(source["id"], []))
        if related:
            seen = set()
            level["related_collections"] = [
                item for item in related
                if not (item["id"] in seen or seen.add(item["id"]))
            ]
        else:
            level["related_collections"] = []
        level["resolved_media"] = [
            resolve_source_id(item["path"], papers) | {"media_kind": item.get("kind")}
            for item in level.get("media", [])
            if isinstance(item, dict) and isinstance(item.get("path"), str)
        ]
        levels.append(level)

    level_ids = {level["id"] for level in levels if isinstance(level.get("id"), str)}

    bib_keys = bibliography_keys()
    era_root = load_yaml(REGISTRY_ROOT / "eras.yaml")
    eras = era_root.get("eras")
    if not isinstance(eras, list) or not eras:
        errors.append("registry/eras.yaml: eras must be a non-empty list")
        eras = []
    previous_time = -1.0
    era_ids: set[str] = set()
    for index, era in enumerate(eras):
        location = f"registry/eras.yaml:eras[{index}]"
        if not isinstance(era, dict):
            errors.append(f"{location}: expected mapping")
            continue
        era_id = era.get("id")
        if not isinstance(era_id, str) or not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", era_id):
            errors.append(f"{location}: id must be kebab-case")
        elif era_id in era_ids:
            errors.append(f"{location}: duplicate era id {era_id!r}")
        else:
            era_ids.add(era_id)
        if era.get("band") not in ERA_BANDS:
            errors.append(f"{location}: band must be one of {sorted(ERA_BANDS)}")
        if era.get("badge") not in CLAIM_BADGES:
            errors.append(f"{location}: badge must be one of {sorted(CLAIM_BADGES)}")
        if "theme" in era and era.get("theme") not in ERA_THEMES:
            errors.append(f"{location}: theme must be one of {sorted(ERA_THEMES)}")
        if era.get("level") not in level_ids:
            errors.append(f"{location}: dangling level {era.get('level')!r}")
        time = era.get("time")
        seconds = time.get("seconds_after_big_bang") if isinstance(time, dict) else None
        display = time.get("display") if isinstance(time, dict) else None
        if not isinstance(seconds, (int, float)) or seconds < 0:
            errors.append(f"{location}: time.seconds_after_big_bang must be a non-negative number")
        elif seconds < previous_time:
            errors.append(f"{location}: eras must be ordered by time.seconds_after_big_bang")
        else:
            previous_time = float(seconds)
        if not isinstance(display, str) or not display.strip():
            errors.append(f"{location}: time.display must be a non-empty string")
        if not isinstance(era.get("label"), str) or not era["label"].strip():
            errors.append(f"{location}: label must be non-empty")
        summary = era.get("summary")
        sentence_count = len([part for part in re.split(r"(?<=[.!?])\s+", summary.strip()) if part]) if isinstance(summary, str) else 0
        if sentence_count < 2:
            errors.append(f"{location}: summary must contain at least two sentences")
        if "equation" in era:
            validate_equation(era.get("equation"), f"{location}: equation", errors)
        resolved_sources = []
        for source in era.get("sources", []):
            if not isinstance(source, str):
                errors.append(f"{location}: sources must be strings")
            elif source in papers:
                resolved_sources.append(resolve_source_id(source, papers))
            elif source in bib_keys:
                resolved_sources.append({"id": source, "label": source, "kind": "reference"})
            else:
                errors.append(f"{location}: unknown source {source!r}")
        era["resolved_sources"] = resolved_sources

    paths = []
    for path_yaml in sorted((REGISTRY_ROOT / "paths").glob("*\\path.yaml")) + sorted((REGISTRY_ROOT / "paths").glob("*/path.yaml")):
        if not path_yaml.exists():
            continue
        path_data = load_yaml(path_yaml)
        path_id = path_data.get("id")
        if not isinstance(path_id, str):
            errors.append(f"{path_yaml}: missing string id")
            continue
        edges = []
        for edge_file in sorted((path_yaml.parent / "edges").glob("*.md")):
            edge_data, prose = parse_front_matter(edge_file)
            edge_data["body"] = prose
            if isinstance(edge_data.get("source"), str):
                edge_data["resolved_source"] = resolve_source_id(edge_data["source"], papers)
            validate_claims(edge_data, str(edge_file.relative_to(REPO_ROOT)), errors)
            for endpoint in ("from", "to"):
                if edge_data.get(endpoint) not in level_ids:
                    errors.append(f"{edge_file}: dangling {endpoint} level {edge_data.get(endpoint)!r}")
            edges.append(edge_data)
        for node in path_data.get("nodes", []):
            if node not in level_ids:
                errors.append(f"{path_yaml}: dangling node {node!r}")
        if isinstance(path_data.get("source"), str):
            path_data["resolved_source"] = resolve_source_id(path_data["source"], papers)
        declared_edges = set(path_data.get("edges", []))
        actual_edges = {edge.get("id") for edge in edges}
        missing_edges = declared_edges - actual_edges
        if missing_edges:
            errors.append(f"{path_yaml}: missing edge files for {sorted(missing_edges)}")
        path_data["edge_records"] = edges
        paths.append(path_data)

    # Deduplicate if both glob variants matched on the current platform.
    deduped_paths: dict[str, dict[str, Any]] = {}
    for path_data in paths:
        deduped_paths[path_data["id"]] = path_data
    paths = [deduped_paths[key] for key in sorted(deduped_paths)]
    path_ids = {path["id"] for path in paths}

    models = []
    for path in sorted((REGISTRY_ROOT / "models").glob("*.yaml")):
        model = load_yaml(path)
        model_id = model.get("id")
        if not isinstance(model_id, str):
            errors.append(f"{path}: missing string id")
        for entry in model.get("levels", []):
            if isinstance(entry, dict) and isinstance(entry.get("levels"), list):
                candidate_ids = entry["levels"]
            else:
                candidate_ids = [entry.get("level") if isinstance(entry, dict) else entry]
            for level_id in candidate_ids:
                if level_id not in level_ids:
                    errors.append(f"{path}: dangling model level {level_id!r}")
        for path_id in model.get("paths", []):
            if path_id not in path_ids:
                errors.append(f"{path}: dangling model path {path_id!r}")
        models.append(model)

    lenses = load_yaml(REGISTRY_ROOT / "lenses.yaml")

    renderer_ids = sorted(
        {
            level.get("renderer", {}).get("id")
            for level in levels
            if isinstance(level.get("renderer"), dict) and level.get("renderer", {}).get("id")
        }
    )
    available_renderers = discover_renderers()
    missing_renderers = [renderer_id for renderer_id in renderer_ids if renderer_id not in available_renderers]

    if errors:
        for error in errors:
            print(f"registry error: {error}", file=sys.stderr)
        raise SystemExit(1)

    coverage = {
        "claim_badges": sorted(CLAIM_BADGES),
        "level_count": len(levels),
        "path_count": len(paths),
        "model_count": len(models),
        "renderer_ids": renderer_ids,
        "available_renderer_ids": sorted(available_renderers),
        "missing_renderer_ids": missing_renderers,
        "notes": [
            "Missing renderer ids are reported for Track B and do not fail generation.",
            "Publication metadata remains authoritative in Dist/PAPERS.yaml.",
            "Reader-facing sources are DOI links or t-theory.org placeholders; repository paths are developer-only.",
        ],
    }
    zabstract = splash_text(errors)
    source_resolver = {
        "unpublished_base_url": UNPUBLISHED_SOURCE_BASE_URL,
        "abstract_source": {"id": "TTLib.Programme", "slug": "ttlib-programme", "title": "TTLib: what [T]-Theory is",
                            "doi": None, "status": "library", "kind": "library", "publication_label": "TTLib",
                            "url": "https://github.com/ITI-Theory/U/blob/main/TTLib/Programme.lean",
                            "repo_path": "TTLib/Programme.lean"},
    }
    return levels, paths, models, eras, lenses, coverage, zabstract, source_resolver


def latex_tilde_to_nbsp(text: str) -> str:
    # Even-indexed segments are outside $...$ math; only there is `~` a LaTeX tie.
    parts = text.split("$")
    return "$".join(p.replace("~", "\u00a0") if i % 2 == 0 else p for i, p in enumerate(parts))


def js_export(name: str, value: Any) -> str:
    return f"export const {name} = {json.dumps(value, ensure_ascii=False, indent=2)};\n"


def write_outputs(levels: list[dict[str, Any]], paths: list[dict[str, Any]], models: list[dict[str, Any]], eras: list[dict[str, Any]], lenses: dict[str, Any], coverage: dict[str, Any], zabstract: str, source_resolver: dict[str, Any], examples: list[dict[str, Any]] | None = None, questions: list[dict[str, Any]] | None = None, tours: list[dict[str, Any]] | None = None, reading: list[dict[str, Any]] | None = None, concepts: list[dict[str, Any]] | None = None, reminders: list[dict[str, Any]] | None = None) -> None:
    annotate_forms(levels)
    GENERATED_ROOT.mkdir(parents=True, exist_ok=True)
    comment = """/*
Generated by scripts/generate.py from U/registry.

Exported shapes:
- levels: array of level records. Each record has id, label, substrate/field/equation
  metadata, explain.cookie/general/specialist, claims, sources, renderer, and media.
- paths: array of path records. Each path has id, label, nodes, edges, and edge_records
  parsed from registry/paths/<path-id>/edges/*.md.
- models: array of model records. Each model orders level ids with its own coordinates.
- eras: ordered time-axis records from registry/eras.yaml.
- lenses: lens catalogue for baseline/T-Theory/display/affect modes.
- coverage: validation and renderer coverage report. Missing renderer ids are warnings.
- zSplash: what [T]-Theory is (TTLib.Programme), the statement and the key claims with their states; zSplashTitle its headline.
- sourceResolver: source-resolution constants and resolved abstract source metadata.
- examples: worked examples (registry/examples), each a level, paths, and
  4d-baseline / 8d-life / 11d-mind steps with title, body, equation, badge.
- questions: curated "What's Different?" tours (registry/questions), each with
  view settings, evidence label, MOTHER prompt, optional example, and next link.
- tours: preset soma-tours (registry/tours), each a title, summary and steps of
  view (hash fragment), say, optional dwell and evidence label (docs/TOUR-LANGUAGE.md).
- reading: further reading (registry/reading.yaml): title, author, why, url, levels
  (level ids or "all").
- concepts: the Sherlock concept registry (registry/concepts): concept, ontology class,
  Lean name and its status derived from the source (paper/scripts/check_concepts.py),
  papers, levels, evidence label.
- reminders: maintenance-deck reminders (registry/reminders.yaml), static prompts for
  author-only admin steps; browser state stores done/snooze only.
- levelFigures: level id -> the textbook's generated figures for that level (src, optional
  sweep strip, caption, context, chapter), for the equation panel's FIGURES tab (ISS-051).
- televator: the [T]-Elevator (registry/televator.yaml, ISS-121): aspects, moves, the floors note, the
  place-to-case links, and worms (place -> Sherlock's MAC/FAC routes: to, test, document, line, quote,
  similarity, beyond).
- rooms: the rooms that make something (registry/usm.yaml's vessel rooms, ISS-122), each with its four outputs and how each is made.
- studio: the studio standard (registry/studio/standard.yaml, ISS-120).
- consoleRules: the console's sections, the standard's slots by section, the channel's Twister (registry/audio/console.yaml).

Do not edit this file directly; edit U/registry and rerun npm run generate.
*/
"""
    module = (
        comment
        + js_export("levels", levels)
        + js_export("paths", paths)
        + js_export("models", models)
        + js_export("eras", eras)
        + js_export("strata", load_strata(levels))
        + js_export("lenses", lenses)
        + js_export("coverage", coverage)
        + js_export("zSplash", zabstract)
        + js_export("zSplashTitle", load_programme()["headline"])
        + js_export("sourceResolver", source_resolver)
        + js_export("examples", examples or [])
        + js_export("questions", questions or [])
        + js_export("tours", tours or [])
        + js_export("reading", reading or [])
        + js_export("concepts", concepts or [])
        + js_export("reminders", reminders or [])
        + js_export("scores", load_scores())
        + js_export("viewers", load_viewers())
        + js_export("users", load_users())
        + js_export("regions", load_regions())
        + js_export("gallery", load_gallery())
        + js_export("hubs", load_hubs({level["id"] for level in levels}))
        + js_export("televator", load_televator({level["id"] for level in levels}))
        + js_export("rooms", load_rooms())
        + js_export("studio", load_studio())
        + js_export("consoleRules", load_console())
        + js_export("transitions", load_transitions())
        + js_export("showData", load_show())
        + js_export("leanTowers", load_lean_towers())
        + js_export("cycSkyline", load_cyc_skyline())
        + js_export("modelClaims", load_model_claims())
        + js_export("thoughtImages", load_thought_images())
        + js_export("levelFigures", load_level_figures({level["id"] for level in levels}))
        + js_export("scribeIndex", load_scribe())
        + js_export("shelf", load_shelf())
        + js_export("worlds", load_worlds())
        + js_export("currents", load_currents())
        + js_export("baselineLean", load_baseline_lean())
    )
    (GENERATED_ROOT / "app-data.js").write_text(module, encoding="utf-8", newline="\n")
    # the vessel's rooms, small enough for every page's strip (pages.js): one list, the model's (registry/usm.yaml)
    rooms = ((load_yaml(REGISTRY_ROOT / "usm.yaml") or {}).get("vessel") or {}).get("rooms") or []
    vessel = [{"id": r["id"], "name": r["name"], "say": r.get("say", ""), "for": r.get("for", ""), "opens": r.get("opens", ""),
               "doors": [[v["at"], v["name"]] if isinstance(v, dict) else [v, v] for v in r["views"]]} for r in rooms]
    (GENERATED_ROOT / "vessel-rooms.js").write_text("// Generated by scripts/generate.py from registry/usm.yaml (the vessel's rooms: one list). "
                                                     "Do not edit.\n" + js_export("VESSEL_ROOMS", vessel), encoding="utf-8", newline="\n")

    coverage_lines = [
        "# Operator Registry Coverage",
        "",
        f"- Levels: {coverage['level_count']}",
        f"- Paths: {coverage['path_count']}",
        f"- Models: {coverage['model_count']}",
        f"- Renderer ids declared: {', '.join(coverage['renderer_ids']) or 'none'}",
        f"- Renderer ids available: {', '.join(coverage['available_renderer_ids']) or 'none'}",
        f"- Missing renderer ids (warning only): {', '.join(coverage['missing_renderer_ids']) or 'none'}",
        "",
        "## Notes",
        "",
        *[f"- {note}" for note in coverage["notes"]],
        "",
    ]
    (GENERATED_ROOT / "coverage.md").write_text("\n".join(coverage_lines), encoding="utf-8", newline="\n")


def load_examples() -> list[dict[str, Any]]:
    papers, _ = load_paper_registry()
    level_ids = {load_yaml(path).get("id") for path in (REGISTRY_ROOT / "levels").glob("*.yaml")}
    path_ids = {path.parent.name for path in (REGISTRY_ROOT / "paths").glob("*/path.yaml")}
    axis_ids = {axis["id"] for axis in load_yaml(REGISTRY_ROOT / "lenses.yaml").get("display_axes", [])}
    errors: list[str] = []
    examples: list[dict[str, Any]] = []
    for path in sorted((REGISTRY_ROOT / "examples").glob("*.yaml")):
        example = load_yaml(path)
        if example.get("level") not in level_ids:
            errors.append(f"{path}: unknown level {example.get('level')!r}")
        for path_id in example.get("paths", []):
            if path_id not in path_ids:
                errors.append(f"{path}: unknown path {path_id!r}")
        for step in example.get("steps", []):
            if step.get("axis") not in axis_ids:
                errors.append(f"{path}: unknown axis {step.get('axis')!r}")
            if step.get("badge") not in CLAIM_BADGES:
                errors.append(f"{path}: unknown badge {step.get('badge')!r}")
            validate_equation(step.get("equation"), f"{path}:{step.get('axis')}", errors)
            # Programme ids (P1, D2, C1) resolve to DOIs; anything else is a bibliography key.
            step["resolved_sources"] = [
                resolve_source_id(source, papers) if re.fullmatch(r"[PDC]\d+", str(source)) else {"label": str(source), "kind": "reference"}
                for source in step.get("sources", [])
            ]
        examples.append(example)
    if errors:
        for error in errors:
            print(f"registry error: {error}", file=sys.stderr)
        raise SystemExit(1)
    return examples


def load_questions(examples: list[dict[str, Any]]) -> list[dict[str, Any]]:
    papers, _ = load_paper_registry()
    question_dir = REGISTRY_ROOT / "questions"
    if not question_dir.exists():
        return []
    level_ids = {load_yaml(path).get("id") for path in (REGISTRY_ROOT / "levels").glob("*.yaml")}
    path_ids = {path.parent.name for path in (REGISTRY_ROOT / "paths").glob("*/path.yaml")}
    example_ids = {example["id"] for example in examples}
    errors: list[str] = []
    questions: list[dict[str, Any]] = []
    for path in sorted(question_dir.glob("*.yaml")):
        question = load_yaml(path)
        qid = question.get("id")
        if qid != path.stem:
            errors.append(f"{path}: id {qid!r} must match file name {path.stem!r}")
        for key in ("question", "short_answer", "mother_prompt"):
            if not isinstance(question.get(key), str) or not question[key].strip():
                errors.append(f"{path}: {key} must be a non-empty string")
        if question.get("level") not in level_ids:
            errors.append(f"{path}: unknown level {question.get('level')!r}")
        if question.get("path") and question.get("path") not in path_ids:
            errors.append(f"{path}: unknown path {question.get('path')!r}")
        if question.get("example") and question.get("example") not in example_ids:
            errors.append(f"{path}: unknown example {question.get('example')!r}")
        if question.get("badge") not in EVIDENCE_LABELS:
            errors.append(f"{path}: badge must be one of {sorted(EVIDENCE_LABELS)}, got {question.get('badge')!r}")
        view = question.get("view", {})
        if not isinstance(view, dict):
            errors.append(f"{path}: view must be a mapping")
        elif view.get("lens") not in (None, "on", "off", True, False):
            errors.append(f"{path}: view.lens must be 'on' or 'off'")
        elif view.get("dimension") not in (None, 4, 8, 11):
            errors.append(f"{path}: view.dimension must be 4, 8, or 11")
        elif view.get("lens") is True:
            view["lens"] = "on"
        elif view.get("lens") is False:
            view["lens"] = "off"
        question["resolved_sources"] = [
            resolve_source_id(source, papers) if re.fullmatch(r"[PDC]\d+", str(source)) else {"label": str(source), "kind": "reference"}
            for source in question.get("sources", [])
        ]
        questions.append(question)
    question_ids = {question["id"] for question in questions if isinstance(question.get("id"), str)}
    for question in questions:
        if question.get("next") and question["next"] not in question_ids:
            errors.append(f"{question_dir / (question['id'] + '.yaml')}: unknown next question {question['next']!r}")
    if errors:
        for error in errors:
            print(f"registry error: {error}", file=sys.stderr)
        raise SystemExit(1)
    return questions


TOUR_KEYS = {"level", "path", "lens", "dim", "model", "reader", "era", "compare", "contours", "q", "labels", "ui",
             "voyage", "phi", "feel", "resource", "kv", "st", "bpm", "kr", "kd", "kt", "kw", "km", "kc",
             "kf", "tw", "pv", "ca", "cs", "cp", "kx", "ab", "ap", "tower", "floor", "uo", "uv", "palace", "pf", "hall", "cave", "choices", "golf", "band", "bhz", "lfly", "led", "glass", "art",
             # the philosophy settings (ISS-142): a tour can open the hall, the book, a dream, a reading, the self-model
             "thinkers", "book", "dream", "reading", "self"}
TOUR_FIXED = {"thinkers": {"off", "hall", "map", "both", "lens"}, "book": {"off", "side", "cinema", "follow"},
              "dream": {"off", "state", "idle", "lens", "place"}, "reading": {"by-regime", "undecided", "screened", "oscillating", "by-level"},
              "self": {"off", "nest"},
              "lens": {"on", "off"}, "dim": {"4", "8", "11"}, "reader": {"cookie", "general", "specialist"},
              "compare": {"0", "1"}, "contours": {"0", "1"}, "labels": {"on", "off"}, "ui": {"clean"},
              # The mind explorer (explorer.js; same lists as STOPS and FEELINGS there).
              "voyage": {"worlds", "human", "body", "wayin", "brain", "limbic", "thought", "neuron", "network", "landscape", "dyad", "tunnel", "ureter", "flight", "score"},
              "feel": {"calm", "fight", "flight", "grief", "freeze", "vigilance", "flow", "joy"},
              "resource": {"0", "1"}, "kr": {"0", "0.5", "1"},
              "kc": {"mind", "river", "body", "session", "cave"}, "tw": {"0", "1"},
              "kx": {"0", "1", "2", "3", "4"}, "ab": {"a", "b"},
              "ap": {"auto", "co", "manual"}, "uo": {"1", "2", "3", "4"}, "uv": {"in", "out", "both"},
              "hall": {"0", "1"}, "cave": {"0", "1"}, "choices": {"0", "1"}, "golf": {"0", "1"},
              "band": {"delta", "theta", "alpha", "beta", "gamma"}, "lfly": {"0", "1"}, "led": {"0", "1"}, "glass": {"0", "1"}, "art": {"pencil", "retro", "distort"}}
# phi (the limbic field, the FX bar): a number from 0 to 1, as tour.js PHI.
TOUR_PHI = r"^(0(\.\d{1,3})?|1(\.0{1,3})?)$"
# Presentation overlays drawn by presentation.js (same list as OVERLAYS there).
# Tour pokes fired by tour.js (same names as POKES there).
TOUR_POKES = {"weak", "strong", "twice"}
TOUR_OVERLAYS = {"ripple", "dimensions", "zoom", "split", "threshold", "landscape", "network"}


def load_show() -> dict[str, Any]:
    """registry/show.yaml: the show presets and the flashing-light warning (ISS-095; ROOTED's until 10 Dec)."""
    path = REGISTRY_ROOT / "show.yaml"
    return (load_yaml(path) or {}) if path.exists() else {}


def load_transitions() -> dict[str, Any]:
    """registry/transitions.yaml: the `via:` kinds and syncs, and the style directive's limit."""
    path = REGISTRY_ROOT / "transitions.yaml"
    return (load_yaml(path) or {}) if path.exists() else {}


def via_errors(via: Any, reg: dict[str, Any]) -> list[str]:
    """Same rules as transitions.js parseVia: kind [seconds"s"] [on sync]."""
    m = re.match(r"^([a-z]+)(?:\s+(\d+(?:\.\d+)?)s)?(?:\s+on\s+([a-z]+))?$", str(via).strip())
    kinds, syncs = reg.get("kinds") or {}, reg.get("syncs") or {}
    if not m:
        return [f"via {via!r} is not: kind [seconds\"s\"] [on sync]"]
    kind, secs, sync = m.groups()
    if kind not in kinds:
        return [f"via kind {kind!r} not in {sorted(kinds)}"]
    if sync and sync not in syncs:
        return [f"via sync {sync!r} not in {sorted(syncs)}"]
    if secs and float(secs) > float(reg.get("max_seconds", 20)):
        return [f"via {secs}s longer than {reg.get('max_seconds', 20)}s"]
    return []


def tour_layouts() -> set[str]:
    """The named layouts a step may switch to: layout-tree.js LAYOUTS (ISS-143), read, not copied."""
    text = (Path(__file__).resolve().parents[1] / "layout-tree.js").read_text(encoding="utf-8")
    block = text.split("export const LAYOUTS = {", 1)[1].split("\n};", 1)[0]
    return set(re.findall(r"^  (\w+): \{ title:", block, re.M))


def tour_stage_errors(step: dict[str, Any], abstract_paragraphs: int) -> list[str]:
    """Same rules as tour.js stageProblems: a known overlay, an abstract paragraph and a pause in range,
    a `via:` in the transition grammar and a `style:` of a few words."""
    problems = []
    reg = load_transitions()
    if step.get("via") is not None:
        problems.extend(via_errors(step["via"], reg))
    style = step.get("style")
    limit = int((reg.get("style") or {}).get("max_length", 80))
    if style is not None and not (isinstance(style, str) and style.strip() and len(style) <= limit):
        problems.append(f"style must be words, at most {limit} characters")
    if step.get("overlay") is not None and step["overlay"] not in TOUR_OVERLAYS:
        problems.append(f"overlay {step['overlay']!r} not in {sorted(TOUR_OVERLAYS)}")
    if step.get("voice") is not None and step["voice"] not in {"hal", "mother", "munch"}:
        problems.append(f"voice {step['voice']!r} not in ['hal', 'mother', 'munch']")
    if step.get("poke") is not None and step["poke"] not in TOUR_POKES:
        problems.append(f"poke {step['poke']!r} not in {sorted(TOUR_POKES)}")
    if step.get("overview") is not None and step["overview"] not in (0, 1):
        problems.append(f"overview {step['overview']!r} not 0 or 1")
    if step.get("layout") is not None and step["layout"] not in tour_layouts():
        problems.append(f"layout {step['layout']!r} not in {sorted(tour_layouts())}")
    pause = step.get("pause")
    if pause is not None and not (isinstance(pause, (int, float)) and not isinstance(pause, bool) and 0 <= pause <= 30):
        problems.append(f"pause {pause!r} must be 0 to 30 seconds")
    abstract = step.get("abstract")
    if abstract is not None and not (isinstance(abstract, int) and not isinstance(abstract, bool) and 0 <= abstract <= abstract_paragraphs):
        problems.append(f"abstract {abstract!r} must be a paragraph number from 0 to {abstract_paragraphs}")
    return problems


def tour_view_errors(view: str, ids: dict[str, set[str]]) -> list[str]:
    """Same rules as tour.js: known hash keys, known registry ids, fixed vocabularies."""
    from urllib.parse import parse_qsl
    problems = []
    pairs = parse_qsl(view, keep_blank_values=True)
    if not pairs:
        problems.append(f"empty view {view!r}")
    for key, value in pairs:
        if key not in TOUR_KEYS:
            problems.append(f"unknown key {key!r}")
        elif key in TOUR_FIXED and value not in TOUR_FIXED[key]:
            problems.append(f"{key}={value!r} not in {sorted(TOUR_FIXED[key])}")
        elif key in ("phi", "st", "kd", "kt", "ca", "cs", "cp") and not re.match(TOUR_PHI, value):
            problems.append(f"{key}={value!r} not a number from 0 to 1")
        elif key == "kv" and not (re.match(r"^\d+(\.\d+)?$", value) and 0.1 <= float(value) <= 3):
            problems.append(f"kv={value!r} not from 0.1 to 3")
        elif key == "kw" and not (re.match(r"^\d+(\.\d+)?$", value) and 0.5 <= float(value) <= 2):
            problems.append(f"kw={value!r} not from 0.5 to 2")
        elif key == "km" and not set(value.split(",")) <= {"S", "F", "C", "A", "G", "L", "PV"}:
            problems.append(f"km={value!r} not a list of S,F,C,A,G,L,PV")
        elif key in ("tower", "floor") and not re.match(r"^[A-Za-z0-9_.]+$", value):
            problems.append(f"{key}={value!r} not a Lean module or declaration name")
        elif key == "palace" and value not in ("0", "1"):
            problems.append(f"palace={value!r} not 0 or 1")
        elif key == "pf" and not (value.isdigit() and 1 <= int(value) <= 21):
            problems.append(f"pf={value!r} not a palace floor from 1 to 21")
        elif key == "bhz" and not (re.match(r"^\d+(\.\d+)?$", value) and 0.5 <= float(value) <= 100):
            problems.append(f"bhz={value!r} not from 0.5 to 100 Hz")
        elif key == "bpm" and not (value.isdigit() and 50 <= int(value) <= 140):
            problems.append(f"bpm={value!r} not from 50 to 140")
        elif key in ids and value not in ids[key]:
            problems.append(f"unknown {key} {value!r}")
    return problems


def load_lean_towers() -> dict[str, Any]:
    """bld/sherlock/towers.json (`python sherlock/towers.py`, ISS-071): the programme's Lean,
    a tower per module and a floor per declaration, kernel-checked at a stated commit.
    Generated, never committed: without it the city of code shows the concepts only."""
    path = REPO_ROOT / "bld" / "sherlock" / "towers.json"
    if not path.exists():
        return {"commit": None, "towers": []}
    data = json.loads(path.read_text(encoding="utf-8"))
    # who cites each declaration: Sherlock's ledger (bld/sherlock/ledger-claims.json)
    cites: dict[str, list[str]] = {}
    claims = REPO_ROOT / "bld" / "sherlock" / "ledger-claims.json"
    if claims.exists():
        for c in json.loads(claims.read_text(encoding="utf-8")):
            entry = f"{c['doc']} (line {c['line']}, says {c['said']})"
            short = c["name"].split(".")[-1]
            if entry not in cites.setdefault(short, []):
                cites[short].append(entry)
    towers = []
    for t in data.get("towers", []):
        decls = [{"n": d["name"].split(".")[-1], "k": d["kind"], "s": " ".join(d["statement"].split())[:160],
                  "sorry": bool(d.get("sorry")), "trivial": bool(d.get("trivial")),
                  "ax": [a for a in d.get("own_axioms", []) if a != d["name"]],
                  "line": d.get("line"), "cite": cites.get(d["name"].split(".")[-1], [])[:8],
                  **({"f": d["name"]} if d["kind"] == "axiom" else {})}
                 for d in t["declarations"] if d["kind"] in ("theorem", "def", "axiom", "inductive", "opaque")]
        towers.append({"module": t["module"], "file": t["file"], "decls": decls})
    return {"commit": data.get("commit"), "towers": towers}


# Visual thoughts (ISS-077): the programme's own generated figures, shown as bubbles in the
# brain's cathedral. A curated spread: round-robin over the drawing primitives, at most four
# per document, the busiest primitives last. Downscaled copies in public/thoughts/ (generated,
# git-ignored); without bld/*/visualize the bubbles are empty film.
THOUGHT_COUNT = 60
THOUGHT_PRIMITIVES = ["energy-landscape", "contour-map", "vector-field", "complex-plane", "spectrum",
                      "convolution", "distribution", "matrix-heatmap", "area-under", "log-scale",
                      "data-points", "process-diagram", "type-decomposition", "function-plot"]


def load_thought_images() -> list[dict[str, Any]]:
    specs = []
    for proj in ("papers", "books", "textbook"):
        root = REPO_ROOT / "bld" / proj / "visualize"
        files = sorted((root / "docs").glob("*.json")) + ([root / "manifest.json"] if (root / "manifest.json").exists() else [])
        for f in files:
            data = json.loads(f.read_text(encoding="utf-8"))
            for x in data if isinstance(data, list) else data.get("figures", []):
                png = root / f"{x['id']}.png"
                if png.exists():
                    specs.append({**x, "_png": png})
    seen: set[str] = set()
    per_doc: dict[str, int] = {}
    queues = {p: [x for x in specs if x.get("primitive") == p] for p in THOUGHT_PRIMITIVES}
    picked = []
    while len(picked) < THOUGHT_COUNT and any(queues.values()):
        for p in THOUGHT_PRIMITIVES:
            q = queues[p]
            while q:
                x = q.pop(0)
                doc = x.get("document", "")
                if x["id"] in seen or per_doc.get(doc, 0) >= 4:
                    continue
                seen.add(x["id"])
                per_doc[doc] = per_doc.get(doc, 0) + 1
                picked.append(x)
                break
            if len(picked) >= THOUGHT_COUNT:
                break
    out_dir = APP_ROOT / "public" / "thoughts"
    out_dir.mkdir(parents=True, exist_ok=True)
    try:
        from PIL import Image
    except ImportError:
        Image = None
    rows = []
    for x in picked:
        dest = out_dir / f"{x['id']}.jpg"
        if not dest.exists():
            if Image is None:
                continue
            with Image.open(x["_png"]) as im:
                im = im.convert("RGB")
                im.thumbnail((512, 512))
                im.save(dest, quality=82)
        params = x.get("params") or {}
        rows.append({"src": f"thoughts/{x['id']}.jpg", "caption": x.get("caption", ""), "document": x.get("document", ""),
                     "concept": x.get("concept", ""), "primitive": x.get("primitive", ""),
                     "formula": params.get("f") or params.get("V") or params.get("matrix") or ""})
    return rows


# The level's figures (ISS-051): the Soma Machine's equation panel gets the tabs the HTML
# books have (EQUATION, FIGURES, READ MORE). A textbook example names the view it shows
# (show="level=<id>..."), so every label inside it (the example, its equations) belongs to that
# level; a label outside any example belongs to its chapter's most shown level. Each
# {{Visualize}} figure of the textbook then goes to the level of its context. Copies in
# public/figures/ (generated, git-ignored), the sweep strip beside the figure.
LEVEL_FIGURES_MAX = 8
TEXTBOOK_ROOT = REPO_ROOT / "Part2" / "book" / "field-atlas-textbook"


def textbook_label_levels() -> tuple[dict[str, str], dict[str, str]]:
    level_of: dict[str, str] = {}
    chapter_of: dict[str, str] = {}
    for md in sorted(TEXTBOOK_ROOT.rglob("*.md")):
        text = md.read_text(encoding="utf-8")
        heading = re.search(r"(?m)^# (.+?)(?:\s*\{[^}]*\})?\s*$", text)
        chapter = heading.group(1).strip() if heading else md.stem
        stack: list[str | None] = []
        counts: dict[str, int] = {}
        free: list[str] = []
        for line in text.splitlines():
            if re.match(r"^:::+\s*\{", line):
                shown = re.search(r'show="level=([a-z0-9-]+)', line)
                stack.append(shown.group(1) if shown else None)
            elif re.match(r"^:::+\s*$", line) and stack:
                stack.pop()
                continue
            here = next((lv for lv in reversed(stack) if lv), None)
            for label in re.findall(r"#((?:eq|sec|ex|ch):[\w.:-]+)", line):
                chapter_of[label] = chapter
                if here:
                    level_of[label] = here
                    counts[here] = counts.get(here, 0) + 1
                else:
                    free.append(label)
        if counts:
            main = max(counts, key=counts.get)
            for label in free:
                level_of.setdefault(label, main)
    return level_of, chapter_of


# The master equation's sign by floor (TTLib/Chapters/Reading.lean, the author 1 Dec: "so it's auto?"): a level's form is
# read off its own equation; for the model's floors it must agree with the Lean table, which is the source.
FORM_RULES = [
    ("screened", [r"e\^\{-m", r"-\\lambda\^\{-2\}", r"\\nabla\^2-k"]),
    ("oscillating", [r"\\nabla\^2\+k", r"\\cos\(\\omega", r"c_s\^2\\nabla\^2", r"\\Box", r"\\partial_\{?tt\}?", r"\\delta\(\(x-x'\)\^2\)"]),
    ("massless", [r"\\frac\{1\}\{4\\pi r\}", r"\\frac\{Gm\}\{r\}", r"^\\nabla\^2\\Phi"]),
]


def field_form(equation: str) -> str:
    for form, patterns in FORM_RULES:
        if any(re.search(pat, equation or "") for pat in patterns):
            return form
    return "other"


def annotate_forms(levels: list[dict[str, Any]]) -> None:
    lean = REPO_ROOT / "TTLib" / "Chapters" / "Reading.lean"
    src = lean.read_text(encoding="utf-8") if lean.exists() else ""
    block = lambda start, end: src[src.find(start):src.find(end, src.find(start))] if start in src else ""
    row = r'\| "([a-z-]+)" => \.(\w+)'
    table = dict(re.findall(row, block("def floorForm", "def floors")))
    ranks = dict(re.findall(row, block("def floorRank", "opaque ComponentsObeyScalar")))
    wrong = []
    for level in levels:
        form = field_form(str(level.get("equation", "")))
        if level["id"] in table and table[level["id"]] != form:
            wrong.append(f"{level['id']}: its equation reads {form}, TTLib/Chapters/Reading.lean says {table[level['id']]}")
        level["form"] = table.get(level["id"], form)
        if level["id"] in ranks:
            level["rank"] = ranks[level["id"]]
    if wrong:
        raise SystemExit("the sign by floor disagrees with the Lean (TTLib/Chapters/Reading.lean):\n  " + "\n  ".join(wrong))


def load_currents() -> dict[str, Any]:
    """The currents at every floor (registry/currents.yaml, ISS-127): each floor's real flow; currents.js draws them."""
    path = REGISTRY_ROOT / "currents.yaml"
    data = (load_yaml(path) or {}) if path.exists() else {}
    return {"flows": data.get("currents") or {}, "none": data.get("none") or {}}


def load_worlds() -> list[dict[str, Any]]:
    """The made-up bodies (registry/worlds.yaml, ISS-148), in SpaceEngine's vocabulary; moon.html draws them."""
    path = REGISTRY_ROOT / "worlds.yaml"
    return list((load_yaml(path) or {}).get("worlds") or []) if path.exists() else []


def load_shelf() -> dict[str, Any]:
    """THE CHART TABLE's shelf (chart.html): the collections (the books, from Dist/PAPERS.yaml, with their DOI or
    status) and, per level, the Field Atlas course's chapters that teach it (atlas-map.yaml, by chapter title)."""
    papers, _ = load_paper_registry()
    books = [{k: r[k] for k in ("id", "slug", "title", "doi", "status", "url", "publication_label") if k in r}
             for r in papers.values() if r["section"] == "collections"]
    _, chapter_of = textbook_label_levels()
    atlas = load_yaml(TEXTBOOK_ROOT / "atlas-map.yaml") if (TEXTBOOK_ROOT / "atlas-map.yaml").exists() else {}
    chapters = {e["id"]: list(dict.fromkeys(chapter_of.get(c, c) for c in e.get("chapters") or []))
                for e in atlas.get("levels") or [] if isinstance(e, dict) and e.get("id")}
    return {"books": books, "chapters": chapters}


GREEK_TEXT = {"alpha": "α", "beta": "β", "gamma": "γ", "delta": "δ", "epsilon": "ε", "varepsilon": "ε", "zeta": "ζ",
              "eta": "η", "theta": "θ", "kappa": "κ", "lambda": "λ", "mu": "μ", "nu": "ν", "xi": "ξ", "pi": "π",
              "rho": "ρ", "sigma": "σ", "tau": "τ", "phi": "φ", "varphi": "φ", "chi": "χ", "psi": "ψ", "omega": "ω",
              "Gamma": "Γ", "Delta": "Δ", "Theta": "Θ", "Lambda": "Λ", "Sigma": "Σ", "Phi": "Φ", "Psi": "Ψ", "Omega": "Ω",
              "cdot": "·", "times": "×", "approx": "≈", "le": "≤", "leq": "≤", "ge": "≥", "geq": "≥", "sim": "~",
              "pm": "±", "infty": "∞", "to": "→", "rightarrow": "→", "propto": "∝", "partial": "∂", "nabla": "∇",
              "hbar": "ħ", "ell": "ℓ", "degree": "°", "circ": "°", "langle": "⟨", "rangle": "⟩"}


def caption_text(text: str) -> str:
    """Captions reach the manifest with their TeX but without the $ delimiters: plain text for the app."""
    s = str(text)
    for _ in range(3):
        s = re.sub(r"\\(?:mathrm|text|mathit|mathbf|operatorname|mathcal)\{([^{}]*)\}", r"\1", s)
        s = re.sub(r"\\[dt]?frac\{([^{}]*)\}\{([^{}]*)\}", r"\1/\2", s)
        s = re.sub(r"\\sqrt\{([^{}]*)\}", r"√(\1)", s)
    s = re.sub(r"\\([A-Za-z]+)", lambda m: GREEK_TEXT.get(m.group(1), m.group(1)), s)
    s = re.sub(r"\\[,;:! ]", " ", s)
    s = re.sub(r"\^\{([^{}]*)\}", r"^\1", s)
    s = re.sub(r"_\{([^{}]*)\}", r"_\1", s)
    return re.sub(r"\s+", " ", s.replace("{", "").replace("}", "")).strip()


def load_level_figures(level_ids: set[str]) -> dict[str, list[dict[str, Any]]]:
    root = REPO_ROOT / "bld" / "textbook" / "visualize"
    listing = root / "docs" / "textbook.json"
    if not listing.exists():
        return {}
    try:
        from PIL import Image
    except ImportError:
        return {}
    level_of, chapter_of = textbook_label_levels()
    out_dir = APP_ROOT / "public" / "figures"
    out_dir.mkdir(parents=True, exist_ok=True)
    order = {"ex": 0, "eq": 1, "sec": 2, "ch": 3}
    by_level: dict[str, list[dict[str, Any]]] = {}
    specs = sorted(json.loads(listing.read_text(encoding="utf-8")), key=lambda x: order.get(x["context"].split(":")[0], 9))
    for x in specs:
        level = level_of.get(x["context"])
        png = root / f"{x['id']}.png"
        if level not in level_ids or not png.exists() or len(by_level.get(level, [])) >= LEVEL_FIGURES_MAX:
            continue
        row = {"src": f"figures/{x['id']}.jpg", "caption": caption_text(x.get("caption", "")), "context": x["context"],
               "chapter": chapter_of.get(x["context"], ""), "primitive": x.get("primitive", "")}
        for source, name, key in ((png, f"{x['id']}.jpg", None), (root / f"{x['id']}-sweep.png", f"{x['id']}-sweep.jpg", "sweep")):
            if not source.exists():
                continue
            dest = out_dir / name
            if not dest.exists() or dest.stat().st_mtime < source.stat().st_mtime:
                with Image.open(source) as im:
                    im = im.convert("RGB")
                    im.thumbnail((1400 if key else 900, 900))
                    im.save(dest, quality=85)
            if key:
                row[key] = f"figures/{name}"
        by_level.setdefault(level, []).append(row)
    return by_level


# SCRIBE (ISS-079): the programme's own sources in a vim-keyed editor panel. The files are
# copied to public/scribe/ (generated, git-ignored) and fetched when opened; the index lists
# them with Sherlock's findings (bld/sherlock/ledger.txt, `file:line: error|warning: message`).
SCRIBE_SOURCES = [("paper", "paper/soma/*/*.md"), ("book", "books/T-Theory/*/book-*.md"),
                  ("lean", "paper/proofs/*.lean"), ("sherlock", "sherlock/*/*.lean")]
FINDING = re.compile(r"^(.+?):(\d+)(?::\d+)?:\s*(error|warning|note|info):\s*(.*)$")


def load_scribe() -> dict[str, Any]:
    out_dir = APP_ROOT / "public" / "scribe"
    files = []
    for kind, pattern in SCRIBE_SOURCES:
        for src in sorted(REPO_ROOT.glob(pattern)):
            rel = src.relative_to(REPO_ROOT).as_posix()
            if ".lake" in rel or src.name.endswith(".draft.md"):
                continue
            text = src.read_text(encoding="utf-8", errors="replace")
            dest = out_dir / rel
            dest.parent.mkdir(parents=True, exist_ok=True)
            if not dest.exists() or dest.read_text(encoding="utf-8", errors="replace") != text:
                dest.write_text(text, encoding="utf-8", newline="\n")
            title = src.stem
            if src.suffix == ".md":
                m = re.search(r'^title:\s*["\']?(.+?)["\']?\s*$', text[:3000], re.M)
                title = m.group(1) if m else title
            files.append({"path": rel, "kind": kind, "title": title, "lines": text.count("\n") + 1})
    findings = []
    ledger = REPO_ROOT / "bld" / "sherlock" / "ledger.txt"
    if ledger.exists():
        for line in ledger.read_text(encoding="utf-8").splitlines():
            m = FINDING.match(line)
            if m:
                findings.append({"file": m.group(1).replace("\\", "/"), "line": int(m.group(2)),
                                 "severity": m.group(3), "message": m.group(4)})
    return {"files": files, "findings": findings}


def load_cyc_skyline() -> list[list[Any]]:
    """bld/sherlock/skyline.json (`python sherlock/skyline.py`, ISS-071): OpenCyc's facts per
    microtheory, [name, facts], largest first; the city of code's horizon. Generated, never
    committed: without it there is no skyline."""
    path = REPO_ROOT / "bld" / "sherlock" / "skyline.json"
    if not path.exists():
        return []
    return [[r["mt"], r["facts"]] for r in json.loads(path.read_text(encoding="utf-8"))]


def cite(key: str) -> dict[str, Any]:
    """A bibliography key as a short citation and a DOI link (paper/bibliography.bib)."""
    text = (REPO_ROOT / "paper" / "bibliography.bib").read_text(encoding="utf-8")
    m = re.search(r"@\w+\{" + re.escape(key) + r",(.*?)\n\}", text, re.S)
    if not m:
        raise SystemExit(f"bibliography: no entry {key}")
    body = m.group(1) + "\n"
    for tex, ch in (('{\\"a}', "ä"), ('{\\"o}', "ö"), ('{\\"u}', "ü"), ("{\\'e}", "é")):
        body = body.replace(tex, ch)
    field = lambda name: (re.search(name + r"\s*=\s*\{(.*?)\}\s*,?\s*\n", body, re.S) or [None, ""])[1]  # noqa: E731
    authors = [a.strip() for a in field("author").split(" and ") if a.strip()]
    first = re.sub(r"[{}\\\"]", "", authors[0].split(",")[0]) if authors else key
    short = f"{first}{' et al.' if len(authors) > 2 else (' and ' + re.sub(r'[{}]', '', authors[1].split(',')[0]) if len(authors) == 2 else '')} {field('year')}"
    doi = field("doi")
    return {"key": key, "short": short, "url": f"https://doi.org/{doi}" if doi else None}


def load_regions() -> dict[str, Any]:
    """registry/regions.yaml (ISS-099): where a feeling is in the brain, its sources resolved."""
    path = REGISTRY_ROOT / "regions.yaml"
    if not path.exists():
        return {}
    reg = load_yaml(path) or {}
    for part in [reg.get("verdict"), reg.get("pattern"), *(reg.get("feelings") or {}).values()]:
        if isinstance(part, dict):
            part["cites"] = [cite(k) for k in part.get("sources") or []]
    return reg


def load_gallery() -> dict[str, Any]:
    """A Gallery of Thoughts in the app (ISS-097): the rooms of registry/gallery.yaml, each with its
    text (Part2/book/gallery-of-thoughts/rooms) and its plates as the book renders them
    (bld/gallery/plates/lulu-a4, `make -C Part2/book/gallery-of-thoughts plates`), copied to
    public/gallery/ at 1600 px (not committed). Plates not yet rendered are left out."""
    reg = load_yaml(REGISTRY_ROOT / "gallery.yaml") or {}
    plates_dir = REPO_ROOT / "bld" / "gallery" / "plates" / "lulu-a4"
    book_dir = REPO_ROOT / "Part2" / "book" / "gallery-of-thoughts"
    tstops = json.loads((plates_dir / "tstops.json").read_text(encoding="utf-8")) if (plates_dir / "tstops.json").exists() else {}
    out_dir = APP_ROOT / "public" / "gallery"
    out_dir.mkdir(parents=True, exist_ok=True)
    try:
        from PIL import Image
    except ImportError:
        Image = None
    rooms = []
    for room in reg.get("rooms") or []:
        text_file = book_dir / str(room.get("file", ""))
        text = text_file.read_text(encoding="utf-8").strip() if room.get("file") and text_file.is_file() else ""
        plates = []
        for plate in room.get("plates") or []:
            if plate.get("candidate"):
                continue
            src = plates_dir / f"{plate['id']}.jpg"
            if not src.exists():
                continue
            dest = out_dir / f"{plate['id']}.jpg"
            if not dest.exists() or dest.stat().st_mtime < src.stat().st_mtime:
                if Image is None:
                    continue
                with Image.open(src) as im:
                    im = im.convert("RGB")
                    im.thumbnail((1600, 1600))
                    im.save(dest, quality=84)
            plates.append({"id": plate["id"], "src": f"gallery/{plate['id']}.jpg", "caption": " ".join(str(plate.get("caption", "")).split()),
                           "tstop": tstops.get(plate["id"], "")})
        if plates:
            rooms.append({"id": room["id"], "title": room.get("title", room["id"]), "when": room.get("when", ""),
                          "text": [" ".join(par.split()) for par in text.split("\n\n") if par.strip()], "plates": plates})
    return {"title": reg.get("title", "A Gallery of Thoughts"), "subtitle": reg.get("subtitle", ""), "rooms": rooms}


def load_hubs(level_ids: set[str]) -> dict[str, Any]:
    """registry/hubs.yaml (ISS-103): each hall's words and routes; every route must go somewhere the
    explorer knows (a stop, or one of a stop's own places), every floor must be a level."""
    path = REGISTRY_ROOT / "hubs.yaml"
    if not path.exists():
        return {}
    hubs = (load_yaml(path) or {}).get("hubs") or {}
    known = set(TOUR_FIXED["voyage"]) | {"cathedral", "palace", "choices", "bloodstream"}
    errors = []
    for hid, hub in hubs.items():
        if hub.get("stop") not in TOUR_FIXED["voyage"]:
            errors.append(f"registry/hubs.yaml {hid}: stop {hub.get('stop')!r} is not an explorer stop")
        if hub.get("floor") not in level_ids:
            errors.append(f"registry/hubs.yaml {hid}: floor {hub.get('floor')!r} is not a level")
        for r in hub.get("routes") or []:
            if r.get("id") not in known:
                errors.append(f"registry/hubs.yaml {hid}: route {r.get('id')!r} goes nowhere the explorer knows")
    if errors:
        raise SystemExit("\n".join(errors))
    return hubs


MEDIA = ("gas", "surface", "liquid", "solid", "plasma", "vacuum", "particle")
# TTLib/Chapters/Reading.lean's floorResponseExp (ISS-142: the damping per floor, gamma = 2/tau), read here so the two agree
LEAN_RESPONSE = {k: int(v) for k, v in re.findall(r'\| "([a-z-]+)" => (-?\d+)', (REPO_ROOT / "TTLib" / "Chapters" / "Reading.lean").read_text(encoding="utf-8").split("def floorResponseExp", 1)[1].split("| _ =>", 1)[0])}


def load_strata(levels: list[dict[str, Any]]) -> dict[str, Any]:
    """registry/strata.yaml (ISS-158): THE MOLE's columns, one for each solid level; each source named."""
    data = yaml.safe_load((REGISTRY_ROOT / "strata.yaml").read_text(encoding="utf-8")) or {}
    columns, sources = data.get("columns", {}), data.get("sources", {})
    errors: list[str] = []
    for level in levels:
        if level.get("medium") == "solid" and level["id"] not in columns:
            errors.append(f"registry/strata.yaml: the solid level {level['id']} has no column for the Mole")
    for lid, col in columns.items():
        if col.get("source") not in sources or not col.get("layers"):
            errors.append(f"registry/strata.yaml: {lid} needs a source from `sources` and its layers")
        col["source_text"] = sources.get(col.get("source"), "")
    if errors:
        raise SystemExit("\n".join(errors))
    return columns


def load_televator(level_ids: set[str]) -> dict[str, Any]:
    """registry/televator.yaml (ISS-121): the [T]-Elevator's moves and the link from places to MAC/FAC's
    cases; the WORM's routes are Sherlock's own, computed here from sherlock/macfac.py (read, never
    copied): each claimed sameness between two places, its quote and line, its similarity and its
    share beyond the template, in both directions."""
    path = REGISTRY_ROOT / "televator.yaml"
    if not path.exists():
        return {}
    tv = load_yaml(path) or {}
    errors = []
    case_dir = REGISTRY_ROOT / "cases"
    known_cases = {p.stem for p in case_dir.glob("*.yaml")} - {"vocabulary", "tests"}
    links = tv.get("cases") or {}
    places: dict[str, list[dict[str, str]]] = {}
    for lid, cid in (links.get("levels") or {}).items():
        if lid not in level_ids:
            errors.append(f"registry/televator.yaml: level {lid!r} is not a level")
        places.setdefault(cid, []).append({"level": lid})
    for sid, cid in (links.get("stops") or {}).items():
        if sid not in TOUR_FIXED["voyage"]:
            errors.append(f"registry/televator.yaml: stop {sid!r} is not an explorer stop")
        places.setdefault(cid, []).append({"stop": sid})
    for cid in places:
        if cid not in known_cases:
            errors.append(f"registry/televator.yaml: case {cid!r} is not in registry/cases")
    for sid, at in (tv.get("map_stops") or {}).items():
        if sid not in TOUR_FIXED["voyage"]:
            errors.append(f"registry/televator.yaml map_stops: {sid!r} is not an explorer stop")
        if at.get("level") not in level_ids or str(at.get("dim")) not in TOUR_FIXED["dim"]:
            errors.append(f"registry/televator.yaml map_stops.{sid}: level or dim unknown")
    reg = load_transitions()
    for mid, move in (tv.get("moves") or {}).items():
        errors += [f"registry/televator.yaml moves.{mid}: {e}" for e in via_errors(move.get("via", ""), reg)]
    if errors:
        raise SystemExit("\n".join(errors))
    import importlib.util
    spec = importlib.util.spec_from_file_location("macfac", REPO_ROOT / "sherlock" / "macfac.py")
    macfac = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(macfac)

    def key(p: dict[str, str]) -> str:
        return f"level:{p['level']}" if "level" in p else f"stop:{p['stop']}"

    worms: dict[str, list[dict[str, Any]]] = {}
    seen = set()
    for r in macfac.routes():
        for a, b in ((r["a"], r["b"]), (r["b"], r["a"])):
            for src in places.get(a, []):
                for dst in places.get(b, []):
                    if key(src) == key(dst) or (key(src), key(dst), r["test"]) in seen:
                        continue
                    seen.add((key(src), key(dst), r["test"]))
                    worms.setdefault(key(src), []).append({"to": dst, "test": r["test"], "document": r["document"],
                                                          "line": r["line"], "quote": r["quote"],
                                                          "similarity": r["similarity"], "beyond": r["beyond"]})
    for routes in worms.values():
        routes.sort(key=lambda w: (-w["beyond"], -w["similarity"]))
    return {"aspects": tv.get("aspects") or [], "moves": tv.get("moves") or {}, "floorsNote": tv.get("floors_note", ""),
            "cases": links, "mapStops": tv.get("map_stops") or {}, "worms": worms}


def load_rooms() -> dict[str, Any]:
    """The rooms that make something (ISS-122), from the USM's model (registry/usm.yaml, the vessel's rooms: one list
    since 7 Dec; registry/rooms.yaml folded in): each with its four outputs and how each is made, its line, how it opens."""
    path = REGISTRY_ROOT / "usm.yaml"
    if not path.exists():
        return {}
    rooms = {r["id"]: {"title": r["name"], "for": r.get("for", ""), "say": r.get("say", ""), "opens": r.get("opens", ""),
                       "outputs": r["outputs"]}
             for r in ((load_yaml(path) or {}).get("vessel") or {}).get("rooms") or [] if r.get("outputs")}
    errors = []
    for rid, room in rooms.items():
        outs = room["outputs"]
        if len(outs) != 4:
            errors.append(f"registry/usm.yaml room {rid}: {len(outs)} outputs, a room that makes things has four")
        for o in outs:
            if not o.get("name") or not o.get("how"):
                errors.append(f"registry/usm.yaml room {rid}: an output needs a name and how it is made")
    if errors:
        raise SystemExit("\n".join(errors))
    return rooms


def load_studio() -> dict[str, Any]:
    """registry/studio/standard.yaml (ISS-120): the studio standard, shown in the Music Room."""
    path = REGISTRY_ROOT / "studio" / "standard.yaml"
    return (load_yaml(path) or {}) if path.exists() else {}


def load_console() -> dict[str, Any]:
    """registry/audio/console.yaml (ISS-120): the console's sections, the standard's slots by section, and the
    channel's Twister. The plugins' controls (private) come through MOTHER's bridge (/music/console)."""
    path = REGISTRY_ROOT / "audio" / "console.yaml"
    if not path.exists():
        return {}
    c = load_yaml(path) or {}
    sections = c.get("sections") or {}
    errors = [f"console twister knob {i + 1}: section {k.get('section')!r} unknown"
              for i, k in enumerate((c.get("twister") or {}).get("knobs") or []) if k.get("section") not in sections]
    errors += [f"console role {r}: section {s!r} unknown" for r, s in (c.get("roles") or {}).items() if s not in sections]
    if errors:
        raise SystemExit("\n".join(errors))
    return {k: c.get(k) for k in ("order", "homes", "sections", "roles", "twister", "m32", "f1")}


def load_users() -> dict[str, Any]:
    """registry/users.yaml: the three users (ISS-108), each with its start, names and companion.
    A companion source is a Dist/PAPERS.yaml id (a DOI link), `presence:<place>` (a URL from
    registry/presence.yaml) or a repository path (named, no link, until it is published)."""
    path = REGISTRY_ROOT / "users.yaml"
    if not path.exists():
        return {}
    users = (load_yaml(path) or {}).get("users") or {}
    papers, _ = load_paper_registry()
    places = (load_yaml(REGISTRY_ROOT / "presence.yaml") or {}).get("places") or {}
    errors = []
    for uid, user in users.items():
        companion = user.get("companion") or {}
        items = []
        for sid in companion.get("sources") or []:
            if sid.startswith("presence:"):
                place = places.get(sid.split(":", 1)[1])
                if not place:
                    errors.append(f"registry/users.yaml {uid}: unknown presence place {sid}")
                    continue
                items.append({"id": sid, "title": place.get("title"), "url": place.get("url"), "kind": "place"})
            elif sid in papers:
                paper = papers[sid]
                items.append({"id": sid, "title": paper.get("title"), "url": paper.get("url"), "kind": "paper"})
            else:
                if not (REPO_ROOT / sid).exists():
                    errors.append(f"registry/users.yaml {uid}: {sid} is neither a paper id nor a path")
                    continue
                unpublished = resolve_source_id(sid, papers)
                items.append({"id": sid, "title": companion.get("name") if len(items) == 0 else unpublished["title"], "url": None, "kind": "coming"})
        user["companion"] = {"name": companion.get("name"), "items": items}
    if errors:
        raise SystemExit("\n".join(errors))
    return users


def load_viewers() -> list[dict[str, Any]]:
    """registry/viewers: viewer presets for the twin view (score.js presetParams): a baseline
    [somatic, cognitive] offset per mode in [-1, 1] and three condition operators in [0, 1]."""
    folder = REGISTRY_ROOT / "viewers"
    modes = ("S", "F", "Sh", "G", "C", "A", "L", "PV")
    out = []
    for path in sorted(folder.glob("*.yaml")) if folder.exists() else []:
        v = load_yaml(path)
        problems = [f"unknown mode {k}" for k in (v.get("baseline") or {}) if k not in modes]
        problems += [f"{k}: want [somatic, cognitive] in [-1, 1]" for k, b in (v.get("baseline") or {}).items()
                     if not (isinstance(b, list) and len(b) == 2 and all(-1 <= float(x) <= 1 for x in b))]
        problems += [f"unknown condition {k}" for k in (v.get("conditions") or {}) if k not in ("adhd", "asd", "cptsd")]
        problems += [f"{k} out of [0, 1]" for k, x in (v.get("conditions") or {}).items() if not 0 <= float(x) <= 1]
        if not v.get("id") or not v.get("title"):
            problems.append("needs id and title")
        if problems:
            raise SystemExit(f"registry error: {path}: {'; '.join(problems)}")
        out.append(v)
    out.sort(key=lambda v: (v.get("order", 50), v["id"]))
    return out


def load_scores() -> list[dict[str, Any]]:
    """registry/scores: emotional scores (The Tensor); keyframes checked for shape and range."""
    folder = REGISTRY_ROOT / "scores"
    scores = []
    for path in sorted(folder.glob("*.yaml")) if folder.exists() else []:
        score = load_yaml(path)
        n = len(score.get("modes") or [])
        last = -1.0
        for t, values in score.get("keyframes") or []:
            if not (0 <= float(t) <= 1) or float(t) <= last or len(values) != n or not all(0 <= float(v) <= 1 for v in values):
                raise SystemExit(f"registry error: {path}: keyframe at t={t} out of order, wrong length or out of [0, 1]")
            last = float(t)
        scores.append(score)
    return scores


def load_concepts() -> list[dict[str, Any]]:
    """registry/concepts with each Lean status derived by the same code as `make concepts`."""
    folder = REGISTRY_ROOT / "concepts"
    if not folder.exists():
        return []
    import importlib.util
    spec = importlib.util.spec_from_file_location("check_concepts", REPO_ROOT / "paper" / "scripts" / "check_concepts.py")
    checker = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(checker)
    concepts = []
    for path in sorted(folder.glob("*.yaml")):
        concept = load_yaml(path)
        lean = concept.get("lean") or {}
        status, where = (checker.lean_status(lean["module"], lean["name"]) if lean.get("module") and lean.get("name") else (None, ""))
        concepts.append({
            "id": concept["id"], "concept": concept.get("concept", concept["id"]), "kind": concept.get("kind", ""),
            "ontology": (concept.get("ontology") or {}).get("class"),
            "lean": f"{lean['module']}.{lean['name']}" if lean.get("name") else None,
            "status": status, "where": where if status else "",
            "papers": concept.get("papers") or [], "levels": concept.get("levels") or [],
            "label": concept.get("label"), "notes": concept.get("notes", ""),
        })
    return concepts


def load_reading(level_ids: set[str]) -> list[dict[str, Any]]:
    """registry/reading.yaml: each item needs title, author, why, an https url, and
    levels that exist (or "all")."""
    path = REGISTRY_ROOT / "reading.yaml"
    if not path.exists():
        return []
    items = load_yaml(path).get("items") or []
    errors = []
    for number, item in enumerate(items, 1):
        where = f"{path}: item {number}"
        for key in ("title", "author", "why", "url"):
            if not isinstance(item.get(key), str) or not item[key].strip():
                errors.append(f"{where}: {key} must be a non-empty string")
        if not str(item.get("url", "")).startswith("https://"):
            errors.append(f"{where}: url must start with https://")
        levels = item.get("levels")
        if not isinstance(levels, list) or not levels:
            errors.append(f"{where}: levels must be a list of level ids or [all]")
        else:
            for level in levels:
                if level != "all" and level not in level_ids:
                    errors.append(f"{where}: unknown level {level!r}")
    if errors:
        raise SystemExit("\n".join(errors))
    return items


def load_reminders() -> list[dict[str, Any]]:
    """The Maintenance deck's prompts (ISS-065: read, never copy): the author's open steps,
    read from ISSUES.md by bin/remind, the same list `HAL remind` prints. The browser
    records only done/snooze state, keyed by a hash of the item."""
    import importlib.util
    from importlib.machinery import SourceFileLoader
    loader = SourceFileLoader("remind", str(REPO_ROOT / "bin" / "remind"))
    remind = importlib.util.module_from_spec(importlib.util.spec_from_loader("remind", loader))
    loader.exec_module(remind)
    return remind.read_author_steps(REPO_ROOT / "ISSUES.md")


def spoken_text(say: Any) -> str:
    """A scene's words as subtitles: the reading marks dropped (a lone `/` or `//` a pause, `*word*` stressed),
    the breath lines joined."""
    s = re.sub(r"(?<!\S)/{1,2}(?!\S)", " ", str(say or ""))
    return " ".join(s.replace("*", "").split())


def load_scenes(ids: dict[str, set], errors: list[str]) -> dict[str, dict[str, Any]]:
    """registry/scenes.yaml (ISS-125): one scene per place, its words per user, recorded once and used by any tour.
    Checked: unique ids, a valid view, each user's words open or {say, label}, a hook of two lines and two lines."""
    path = REGISTRY_ROOT / "scenes.yaml"
    if not path.exists():
        return {}
    doc = load_yaml(path) or {}
    users = doc.get("users") or ["u"]
    out: dict[str, dict[str, Any]] = {}
    for i, sc in enumerate(doc.get("scenes") or [], 1):
        where = f"{path}: scene {i} ({sc.get('id')})"
        sid = sc.get("id")
        if not sid or sid in out:
            errors.append(f"{where}: an id, once")
            continue
        for problem in tour_view_errors(str(sc.get("view", "")), ids):
            errors.append(f"{where}: {problem}")
        for user in users:
            words = sc.get(user)
            if words == "open":
                continue
            if not isinstance(words, dict) or not str(words.get("say", "")).strip():
                errors.append(f"{where}: {user}: the words (say) or `open`")
                continue
            if words.get("label") not in EVIDENCE_LABELS:
                errors.append(f"{where}: {user}: label must be one of {sorted(EVIDENCE_LABELS)}")
            hook = words.get("hook")
            if hook is not None and not all(isinstance(hook.get(k), list) and len(hook[k]) == 2 and all(isinstance(x, str) and x.strip() for x in hook[k])
                                            for k in ("question", "answer")):
                errors.append(f"{where}: {user}: a hook is a question of two lines and an answer of two lines")
        out[sid] = sc
    return out


def load_tours(questions: list[dict[str, Any]], models: list[dict[str, Any]], eras: list[dict[str, Any]]) -> list[dict[str, Any]]:
    tour_dir = REGISTRY_ROOT / "tours"
    if not tour_dir.exists():
        return []
    ids = {
        "level": {load_yaml(path).get("id") for path in (REGISTRY_ROOT / "levels").glob("*.yaml")},
        "path": {path.parent.name for path in (REGISTRY_ROOT / "paths").glob("*/path.yaml")},
        "model": {model.get("id") for model in models},
        "era": {era.get("id") for era in eras},
        "q": {question.get("id") for question in questions},
        "kf": {load_yaml(path).get("id") for path in (REGISTRY_ROOT / "scores").glob("*.yaml")},
        "pv": {load_yaml(path).get("id") for path in (REGISTRY_ROOT / "viewers").glob("*.yaml")},
    }
    errors: list[str] = []
    # The explorer vocabularies above are copies of explorer.js STOPS and FEELINGS.
    explorer_js = (Path(__file__).resolve().parents[1] / "explorer.js").read_text(encoding="utf-8")
    stops = set(re.findall(r"'(\w+)'", re.search(r"export const STOPS = \[(.*?)\]", explorer_js).group(1)))
    feelings = set(re.findall(r"^  (\w+): \{ label:", explorer_js, re.M))
    for level in set(re.findall(r"level: '([\w-]+)'", explorer_js.split("export const STOP_LEVELS", 1)[1].split("};", 1)[0])):
        if level not in ids["level"]:
            errors.append(f"explorer.js STOP_LEVELS: unknown level {level!r}")
    if stops != TOUR_FIXED["voyage"] or feelings != TOUR_FIXED["feel"]:
        errors.append(f"generate.py TOUR_FIXED voyage/feel differ from explorer.js STOPS {sorted(stops)} / FEELINGS {sorted(feelings)}")
    # the show presets (registry/show.yaml) and the Gallery's captures are views like a tour step's: checked the same way
    gallery = REGISTRY_ROOT / "gallery.yaml"
    views = [("registry/show.yaml preset", p) for p in load_show().get("presets") or []]
    views += [("registry/gallery.yaml capture", c) for c in ((load_yaml(gallery) or {}).get("captures") or [] if gallery.exists() else [])]
    for where, preset in views:
        for problem in tour_view_errors(str(preset.get("view", "")), ids):
            errors.append(f"{where} {preset.get('id')!r}: {problem}")
    tours: list[dict[str, Any]] = []
    abstract_paragraphs = len(splash_text([]).split("\n\n"))
    raw = {path.stem: load_yaml(path) for path in sorted(tour_dir.glob("*.yaml"))}
    # THE MODEL (ISS-108): a tour made from registry/model.yaml, one stop per claim, where the app
    # shows it; the claims are pointed to, not copied (the tour is generated, never committed)
    model_file = REGISTRY_ROOT / "model.yaml"
    if model_file.exists():
        claims = (load_yaml(model_file) or {}).get("claims") or {}
        raw["the-model"] = {"id": "the-model", "title": "The model, claim by claim",
                            "summary": "The programme's spine at a high level (registry/model.yaml), each claim with its label.",
                            "steps": [{"view": f"level=human-vertebrate&voyage={(c.get('shown_at') or ['worlds'])[0]}&dim=11&reader=specialist",
                                       "say": " ".join(str(c.get("say", "")).split()), "label": c.get("label")} for c in claims.values()]}

    # A film (or any long tour) may be built from others: `include:` lists tour ids (their
    # steps, in order) and literal steps (title cards, bridges). Includes do not nest.
    def expand(tour: dict[str, Any], where: Path) -> None:
        if "include" not in tour:
            return
        steps: list[Any] = []
        for item in tour.get("include") or []:
            if isinstance(item, str):
                other = raw.get(item)
                if other is None:
                    errors.append(f"{where}: include of unknown tour {item!r}")
                elif "include" in other:
                    errors.append(f"{where}: included tour {item!r} has includes of its own")
                else:
                    steps.extend(other.get("steps") or [])
            else:
                steps.append(item)
        tour["steps"] = steps

    generated = [tour_dir / f"{stem}.yaml" for stem in raw if not (tour_dir / f"{stem}.yaml").exists()]
    scenes = load_scenes(ids, errors)

    # A step `scene: <id>` (registry/scenes.yaml, ISS-125): the scene's view, its words for the tour's user (U by
    # default) and their label; the step's own keys (pause, dwell, poke, film) win.
    def resolve(step: Any, tour: dict[str, Any], where: str) -> Any:
        if not isinstance(step, dict) or "scene" not in step:
            return step
        sc = scenes.get(step["scene"])
        user = step.get("user") or tour.get("user") or "u"
        if sc is None:
            errors.append(f"{where}: unknown scene {step['scene']!r} (registry/scenes.yaml)")
            return step
        words = sc.get(user)
        if not isinstance(words, dict):
            errors.append(f"{where}: scene {step['scene']!r} has no words for {user!r} yet")
            return step
        say = spoken_text(words.get("say", ""))
        if step.get("words") == "hook":
            # `words: hook` (ISS-124): the scene's question and its answer, the song's lines, instead of its narration
            hook = words.get("hook") or {}
            if not (hook.get("question") and hook.get("answer")):
                errors.append(f"{where}: scene {step['scene']!r} has no hook (question and answer) yet")
            else:
                say = " ".join(hook["question"]) + " " + " ".join(hook["answer"])
        elif step.get("words") is not None:
            errors.append(f"{where}: words {step['words']!r}: only `hook` (or nothing, the narration)")
        out = {"view": sc["view"], "say": say, "label": words.get("label")}
        if sc.get("poke"):
            out["poke"] = sc["poke"]
        out.update({k: v for k, v in step.items() if k not in ("user", "words")})
        return out

    for path in sorted(tour_dir.glob("*.yaml")) + generated:
        tour = raw[path.stem]
        expand(tour, path)
        if isinstance(tour.get("steps"), list):
            tour["steps"] = [resolve(s, tour, f"{path}: step {i}") for i, s in enumerate(tour["steps"], 1)]
        if tour.get("id") != path.stem:
            errors.append(f"{path}: id {tour.get('id')!r} must match file name {path.stem!r}")
        for key in ("title", "summary"):
            if not isinstance(tour.get(key), str) or not tour[key].strip():
                errors.append(f"{path}: {key} must be a non-empty string")
        steps = tour.get("steps")
        if not isinstance(steps, list) or not steps:
            errors.append(f"{path}: steps must be a non-empty list")
            steps = []
        for index, step in enumerate(steps, 1):
            where = f"{path}: step {index}"
            if not isinstance(step, dict):
                errors.append(f"{where}: expected mapping")
                continue
            for problem in tour_view_errors(str(step.get("view", "")), ids) + tour_stage_errors(step, abstract_paragraphs):
                errors.append(f"{where}: {problem}")
            if not isinstance(step.get("say"), str) or not step["say"].strip():
                errors.append(f"{where}: say must be a non-empty string")
            if step.get("label") is not None and step["label"] not in EVIDENCE_LABELS:
                errors.append(f"{where}: label must be one of {sorted(EVIDENCE_LABELS)}")
            if step.get("dwell") is not None and not (isinstance(step["dwell"], (int, float)) and 2 <= step["dwell"] <= 60):
                errors.append(f"{where}: dwell must be a number of seconds from 2 to 60")
        tours.append(tour)
    # The Observatory Guide's example blocks must also be valid tours.
    guide = REPO_ROOT / "docs" / "TOUR-LANGUAGE.md"
    preset_ids = {tour.get("id") for tour in tours}
    if guide.exists():
        for number, block in enumerate(re.findall(r"```soma-tour\n(.*?)```", guide.read_text(encoding="utf-8"), re.S), 1):
            for line in block.splitlines():
                key, _, value = line.strip().removeprefix("- ").partition(":")
                value = value.strip().strip('"')
                if key == "view":
                    for problem in tour_view_errors(value, ids):
                        errors.append(f"{guide}: example block {number}: {problem}")
                elif key == "tour" and value not in preset_ids:
                    errors.append(f"{guide}: example block {number}: unknown preset {value!r}")
                elif key == "label" and value not in EVIDENCE_LABELS:
                    errors.append(f"{guide}: example block {number}: unknown label {value!r}")
    if errors:
        for error in errors:
            print(f"registry error: {error}", file=sys.stderr)
        raise SystemExit(1)
    return tours


def write_library() -> None:
    """THE LIBRARY (ISS-152): every paper (Dist/PAPERS.yaml) and book (TTLib's series, TTLib/data/books.json, with
    Dist's DOI, status and PDF by its id) for library.html: its title, discipline and level (a book's reader and scale),
    DOI and status, its abstract (the paper's front matter; the book's why), and where its HTML edition and PDF are
    built (bld/papers, bld/books, Dist), which the dev server serves; nothing is copied."""
    def clean(text: Any) -> str:
        return re.sub(r"\s+", " ", str(text or "")).strip()
    sources = {p.parent.name: p for p in (REPO_ROOT / "paper").rglob("*.md") if p.stem == p.parent.name and "OBSOLETE" not in str(p)}
    items = []
    dist_entry = {}
    for section, entries in load_yaml(DIST_ROOT / "PAPERS.yaml").items():
        if not isinstance(entries, list):
            continue
        for e in entries:
            if not isinstance(e, dict) or not isinstance(e.get("id"), str):
                continue
            dist_entry[e["id"]] = e
            if e["id"].startswith("C2-book"):
                continue
            slug = e.get("slug") or slugify(e["id"])
            src = sources.get(slug)
            abstract = extract_front_matter_field(src, "abstract") if src else None
            items.append({"id": e["id"], "kind": "paper", "section": section, "slug": slug,
                          "title": e.get("title") or e.get("source_title") or e["id"], "discipline": e.get("discipline", ""),
                          "level": e.get("level", ""), "doi": e.get("doi"), "status": e.get("status", ""),
                          "pdf": f"dist/{e['file']}" if e.get("file") else None, "html": f"bld/papers/{slug}.html",
                          "abstract": clean(abstract)[:1200]})
    # the books: TTLib's series (Book 0 to 15); each edition is built under its pdf name (bld/books/<pdf>.html)
    for b in json.loads((REPO_ROOT / "TTLib" / "data" / "books.json").read_text(encoding="utf-8")):
        sheet, e = b.get("sheet") or {}, dist_entry.get(b["id"], {})
        items.append({"id": b["id"], "kind": "book", "section": "books", "slug": b["pdf"], "title": b["title"],
                      "discipline": sheet.get("reader", ""), "level": sheet.get("scale", ""), "doi": e.get("doi"),
                      "status": e.get("status", ""), "pdf": f"dist/{e['file']}" if e.get("file") else None,
                      "html": f"bld/books/{b['pdf']}.html", "abstract": clean(sheet.get("prose"))[:1200]})
    # [T]-Theory's other books (TTLib/data/works.json: the Atlas, the course, Background, the Gallery): on their own
    # shelf, not the Fractal Thesis's; one with no build is listed, its editions null
    for w in json.loads((REPO_ROOT / "TTLib" / "data" / "works.json").read_text(encoding="utf-8")):
        items.append({"id": w["id"], "kind": "work", "section": "works", "slug": w["id"], "title": w["title"],
                      "discipline": w["kind"], "level": "", "doi": None, "status": "" if w["pdf"] else "not built",
                      "pdf": w["pdf"], "html": w["html"], "abstract": w["subtitle"]})
    out = APP_ROOT / "public" / "model" / "library.json"
    out.write_text(json.dumps({"source": "Dist/PAPERS.yaml, the papers' front matter, TTLib/data/books.json and works.json (scripts/generate.py)",
                               "items": items}, ensure_ascii=False, indent=1), encoding="utf-8", newline="\n")
    print(f"library: {sum(i['kind'] == 'paper' for i in items)} papers, {sum(i['kind'] == 'book' for i in items)} books of the Fractal Thesis, {sum(i['kind'] == 'work' for i in items)} other books -> {out.relative_to(APP_ROOT)}")


def write_help() -> None:
    """HELP EVERYWHERE (ISS-168): registry/help.yaml, one entry per panel, for the panels' "?" (help.js) and MOTHER's
    /help. Each cite (`Eq id`, `Level id`, `Val id`, as the documents write them) becomes READ links: the Library's
    papers and books that cite it, at their anchors (bld/usc/ttlib-index.json, `make -C sherlock ttlib-index`)."""
    data = load_yaml(REGISTRY_ROOT / "help.yaml") or {}
    panels = data.get("panels") or {}
    errors: list[str] = []
    cited = [c for e in panels.values() if isinstance(e, dict) for c in e.get("cites") or []]
    index_path = REPO_ROOT / "bld" / "usc" / "ttlib-index.json"
    if cited and not index_path.exists():
        raise SystemExit(f"registry/help.yaml cites TTLib: {index_path.relative_to(REPO_ROOT)} is missing; run `make -C sherlock ttlib-index`")
    index = {(e["kind"], e["id"]): e["cited"] for e in json.loads(index_path.read_text(encoding="utf-8"))["ids"]} if cited else {}
    library = json.loads((APP_ROOT / "public" / "model" / "library.json").read_text(encoding="utf-8"))["items"]
    by_file = {}
    for item in library:
        for f in (item.get("html"), item.get("pdf")):
            if f:
                by_file[Path(f).name] = item
    out = {}
    for pid, e in panels.items():
        if not isinstance(e, dict) or not str(e.get("what") or "").strip():
            errors.append(f"registry/help.yaml {pid}: needs `what`")
            continue
        docs = []
        for c in e.get("cites") or []:
            kind, _, cid = str(c).partition(" ")
            if (kind, cid) not in index:
                errors.append(f"registry/help.yaml {pid}: `{c}` is cited by no document TTLib's index knows")
                continue
            per_cite = 0
            for cite in sorted(index[(kind, cid)], key=lambda x: x["anchor"] is None):
                item = next((by_file[Path(f).name] for f in (cite.get("html"), cite.get("pdf")) if f and Path(f).name in by_file), None)
                # two documents a cite, the anchored first, six a panel: a few to read, not the index
                if not item or item["id"] in {d["id"] for d in docs} or per_cite >= 2 or len(docs) >= 6:
                    continue
                per_cite += 1
                docs.append({"id": item["id"], "title": item["title"], "kind": item["kind"], "cite": c, "anchor": cite["anchor"]})
        keys = e.get("keys") or {}
        if not isinstance(keys, dict):
            errors.append(f"registry/help.yaml {pid}: `keys` maps a CSS selector to its words")
            keys = {}
        out[pid] = {"what": re.sub(r"\s+", " ", e["what"]).strip(), "keys": [{"sel": k, "text": v} for k, v in keys.items()],
                    "docs": docs, "ask": e.get("ask") or ""}
    if errors:
        raise SystemExit("\n".join(errors))
    path = APP_ROOT / "public" / "model" / "help.json"
    path.write_text(json.dumps({"source": "registry/help.yaml, its cites resolved by TTLib's index (scripts/generate.py)",
                                "panels": out}, ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")
    print(f"help: {len(out)} panels, {sum(len(x['docs']) for x in out.values())} links to the documents -> {path.relative_to(APP_ROOT)}")


def main() -> None:
    examples = load_examples()
    registry = load_registry()
    questions = load_questions(examples)
    tours = load_tours(questions, registry[2], registry[3])
    reading = load_reading({level["id"] for level in registry[0]})
    reminders = load_reminders()
    concepts = load_concepts()
    write_outputs(*registry, examples=examples, questions=questions, tours=tours, reading=reading, concepts=concepts, reminders=reminders)
    write_library()
    write_help()


if __name__ == "__main__":
    main()
