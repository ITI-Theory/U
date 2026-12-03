"""The AI's start, from USC (ISS-147): what `HAL copilot start` prints beside the front doors.

    python sherlock/usc.py start [--chat FILE] [--session DIR]

Four sections, one screen each:
  USC        the gaps (bld/sherlock/gaps.json, with its age), the chats' triage, the model's state and the ledgers
             (apps/.../public/model/usc.json), and the author's open steps (the `author` view's boxes marked AUTHOR)
  PROCEDURES what a session does more than once, each with its command and its doc (registry/procedures.yaml); a
             command that no longer exists, or a doc that is not a written page with its section, is reported; the
             know-how itself: docs/agent/HOWTO.md
  THE CHAT   the author's last prompts and the last full answer (not the chat file's last lines, which are the
             assistant's progress notes)
  DRIFT      the rule files changed since this session began: a long session runs on the rules it loaded, so these
             must be re-read (the session: the newest ~/.copilot/session-state, or --session)
"""
from __future__ import annotations

import json
import re
import shlex
import time
from datetime import datetime, timezone
from pathlib import Path

import yaml

U = Path(__file__).resolve().parents[1]
ITI = U.parent
ME = ITI.parent / "Me"
APP = U / "apps" / "instrument" / "visuals" / "soma-field-operator"
RULES = [ITI / "T" / ".github" / "copilot-instructions.md", U / ".github" / "copilot-instructions.md", ITI / "T" / "README.md",
         U / "README.md", ME / "README.md"]


def _age(path: Path) -> str:
    h = (time.time() - path.stat().st_mtime) / 3600
    return f"{h:.0f} h ago" if h >= 1 else f"{h * 60:.0f} min ago"


def usc() -> list[str]:
    out = []
    g = U / "bld" / "sherlock" / "gaps.json"
    if g.exists():
        d = json.loads(g.read_text(encoding="utf-8"))
        found = {k: len(v) for k, v in d["found"].items()}
        bad = {k: v for k, v in found.items() if v}
        out.append(f"gaps ({_age(g)}): {d['threads']} threads, {d['issues']} issues; "
                   + (", ".join(f"{k} {v}" for k, v in bad.items()) + " (python sherlock/usc.py gaps; G7: thread the new prompts)"
                      if bad else "all 0"))
    else:
        out.append("gaps: not run yet (python sherlock/usc.py gaps)")
    t = ME / "chats" / "triage.md"
    if t.exists():
        text = t.read_text(encoding="utf-8")
        out.append(f"triage ({_age(t)}): {len(re.findall(r': error: ', text))} errors, {len(re.findall(r': warning: ', text))} warnings")
    m = APP / "public" / "model" / "usc.json"
    if m.exists():
        d = json.loads(m.read_text(encoding="utf-8"))
        c, led = d["claims"], d["ledgers"]
        out.append(f"the model ({_age(m)}; make -C sherlock usm-data): {c['total']} claims, {c.get('kernel_verified', 0)} kernel-verified, {c.get('open', 0)} open, "
                   f"{c.get('refuted', 0)} refuted, {c.get('inconsistent', 0)} inconsistent; ledgers: "
                   + ", ".join(f"{v} {k}" for k, v in led.items() if k not in ("documents",)))
    try:
        import issue_views
        groups = issue_views.view("author")["groups"]
        boxes = [(g["title"], r["iid"], b) for g in groups for r in g["rows"] for b in r["boxes"] if not b["done"]]
        out.append(f"the author's view: {len(boxes)} open boxes in {len(groups)} groups (HAL usc issues; HAL remind); the first:")
        for title, iid, b in boxes[:5]:
            out.append(f"  [{title[:28]}] {iid} L{b['line']}: {b['text'][:100]}")
    except Exception as e:   # the view is a convenience: never let it stop the start
        out.append(f"the author's view: unavailable ({type(e).__name__}: {e})")
    return out


def _make_targets(d: Path) -> set[str]:
    mk = d / "Makefile"
    if not mk.exists():
        return set()
    texts = [mk.read_text(encoding="utf-8")]
    for inc in re.findall(r"(?m)^-?include\s+(.+)$", texts[0]):
        for name in inc.split():
            if "$(" not in name:
                texts += [p.read_text(encoding="utf-8") for p in d.glob(name)]
    return {x for t in texts for m in re.finditer(r"(?m)^([\w./%-]+(?:\s+[\w./%-]+)*)\s*:(?!=)", t) for x in m[1].split()}


def _exists(cmd: str) -> bool:
    w = shlex.split(cmd)
    if w[0] == "make":
        d, rest = U, w[1:]
        if rest[:1] == ["-C"]:
            d, rest = (U / rest[1]).resolve(), rest[2:]
        targets = [x for x in rest if "=" not in x and not x.startswith("-")]
        return all(t in _make_targets(d) for t in targets)
    if w[0] == "python":
        return (U / w[1]).exists()
    if w[0] == "npm":
        scripts = json.loads((APP / "package.json").read_text(encoding="utf-8")).get("scripts", {})
        return w[2] in scripts if w[1] == "run" else True
    if w[0] == "HAL":
        hal = [ITI / "T.Dot" / "bin" / "HAL0", ITI / "U.Dot" / "bin" / "HAL1"]
        text = "".join(p.read_text(encoding="utf-8", errors="replace") for p in hal if p.exists())
        return re.search(rf"(?m)^\s*{re.escape(w[1])}\)", text) is not None or f"do_{w[1]}" in text
    if w[0] == "nvim":
        return (U / w[-1]).exists()
    if w[0].startswith("/"):   # a MOTHER slash command, typed in the app
        return f"'{w[0]}" in (APP / "mother.js").read_text(encoding="utf-8")
    if w[0] == "lake":
        return (U / "lakefile.toml").exists() and (len(w) < 4 or (U / w[3]).exists() or "." in w[-1])
    return (U / w[0]).exists()


def _slug(heading: str) -> str:
    return re.sub(r"[^\w\- ]", "", heading.strip().lower()).replace(" ", "-")


def _howto(doc: str) -> str | None:
    """Why `doc` is not a written answer (a Markdown page, with the section an anchor names), or None when it is."""
    path, _, anchor = doc.partition("#")
    f = U / path
    if not f.exists():
        return "no such file"
    if f.suffix != ".md":
        return "code, not a written page"
    if anchor:
        heads = re.findall(r"(?m)^#{1,4} (.+)$", f.read_text(encoding="utf-8"))
        if not any(h.split(":")[0].strip() == anchor or _slug(h) == anchor for h in heads):
            return f"no section '{anchor}'"
    return None


def procedures() -> list[str]:
    reg = yaml.safe_load((U / "registry" / "procedures.yaml").read_text(encoding="utf-8"))["procedures"]
    out = ["how to do each, and what a session has worked out before: docs/agent/HOWTO.md (read the section before "
           "doing one; having worked something new out, write it there and list it here)"]
    missing, unwritten = [], []
    for p in reg:
        gone = [c for c in p["run"] if not _exists(c)]
        missing += [f"{p['id']}: {c}" for c in gone]
        why = _howto(p["doc"])
        if why:
            unwritten.append(f"{p['id']}: {p['doc']} ({why})")
        out.append(f"{p['id']:<13}{p['what'][:62]:<64}{p['run'][0]}  [{p['doc']}]")
    if missing:
        out.append("GONE (the registry names a command that no longer exists): " + "; ".join(missing))
    if unwritten:
        out.append("NOT WRITTEN DOWN (the doc is not a page that says how): " + "; ".join(unwritten))
    return out


def chat_end(path: Path, prompts: int = 4, lines: int = 50) -> list[str]:
    text = path.read_text(encoding="utf-8")
    parts = re.split(r"(?m)^## (User|Assistant) - (\S+)\s*$", text)
    msgs = [(parts[i], parts[i + 1], re.sub(r"\n-{3,}\s*$", "", parts[i + 2].strip()).strip()) for i in range(1, len(parts) - 2, 3)]
    users = [k for k, m in enumerate(msgs) if m[0] == "User"]
    if not users:
        return ["(no prompts in the chat file)"]
    out = [f"{path.name}: {len(users)} prompts; the last {min(prompts, len(users))}:"]
    for k in users[-prompts:]:
        out.append(f"  [{msgs[k][1][:16]}] AUTHOR: " + " ".join(msgs[k][2].split())[:400])
    last = users[-1]
    # the last full answer: the last substantial reply before the last prompt (a turn's end, or the longest note when the
    # author spoke again mid-turn)
    prev = [m for m in msgs[:last] if m[0] == "Assistant"][-12:]
    full = [m for m in prev if len(m[2].splitlines()) >= 6]
    pick = full[-1] if full else (max(prev, key=lambda m: len(m[2])) if prev else None)
    if pick:
        body = pick[2].splitlines()
        out.append(f"the last full answer ({pick[1][:16]}; {len(body)} lines):")
        out += ["  " + x for x in body[:lines]] + (["  ..."] if len(body) > lines else [])
    since = [m for m in msgs[last + 1:] if m[0] == "Assistant"]
    out.append(f"since the last prompt: {len(since)} assistant notes" + (f", the latest: {' '.join(since[-1][2].split())[:200]}" if since else ""))
    return out


def drift(session: Path | None) -> list[str]:
    if session is None:
        base = Path.home() / ".copilot" / "session-state"
        cands = [d for d in base.glob("*") if (d / "events.jsonl").exists()] if base.exists() else []
        session = max(cands, key=lambda d: (d / "events.jsonl").stat().st_mtime) if cands else None
    if session is None:
        return ["(no Copilot session found)"]
    began = None
    with open(session / "events.jsonl", encoding="utf-8") as f:
        for line in f:
            m = re.search(r'"timestamp"\s*:\s*"([^"]+)"', line)
            if m:
                began = datetime.fromisoformat(m[1].replace("Z", "+00:00"))
                break
    if began is None:
        began = datetime.fromtimestamp((session / "events.jsonl").stat().st_ctime, timezone.utc)
    newer = [p for p in RULES if p.exists() and datetime.fromtimestamp(p.stat().st_mtime, timezone.utc) > began]
    head = f"this session began {began.astimezone().strftime('%Y-%m-%d %H:%M')}"
    if not newer:
        return [f"{head}; no rule file has changed since"]
    return [f"{head}; CHANGED SINCE, re-read before going on:"] + [
        f"  {p.relative_to(ITI.parent) if p.is_relative_to(ITI.parent) else p} "
        f"({datetime.fromtimestamp(p.stat().st_mtime).strftime('%Y-%m-%d %H:%M')})" for p in newer]


def main(argv: list[str]) -> int:
    chat = Path(argv[argv.index("--chat") + 1]) if "--chat" in argv else None
    session = Path(argv[argv.index("--session") + 1]) if "--session" in argv else None
    sections = [("USC (sherlock/start.py)", usc()), ("PROCEDURES (registry/procedures.yaml)", procedures())]
    if chat and chat.exists():
        sections.append(("THE CHAT'S END (the author's last prompts, the last full answer)", chat_end(chat)))
    sections.append(("DRIFT (rules newer than this session)", drift(session)))
    for title, lines in sections:
        print(f"\n=== {title} ===")
        print("\n".join(lines))
    print("\nAfter a compaction: run HAL copilot start again, and re-read .github/copilot-instructions.md itself.")
    return 0
