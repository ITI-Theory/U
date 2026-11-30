"""footprint.py: what the chats designed that nothing built (meta-Sherlock's search; author, 30 Nov).

The chats are one long to-do list: every thread an affidavit queued, or marked implemented, is a promise. The
gap checks (gaps.py, G1 to G8) follow the bookkeeping: a thread to its issue, the issue to its boxes. A thread an
open issue names passes them, built or not: the body voyage, queued to ISS-127 on 21 Nov, passed every check
for eight days with nothing built. This looks the other way, at the work itself:

  1. a thread's design is its distinctive word pairs: two words said near each other ("flight plan", "heading
     tape", "capillary bed", "snake layout") in the author's own asks (weighted 3) and the answers (1), rare
     across the other threads (TF-IDF), each word also in the answers (the author types fast; the answers
     spell the design's words), the chats' pasted code left out;
  2. the footprint is the share of those pairs found together (on one line or the next) in the built
     repositories: the code, the Lean, the papers and books, the app; ISSUES.md, the agent's views and plans,
     the changelog and the issues' mirrors left out (they restate; they do not build). `best` is the one file
     holding most of them, where the design lives if anywhere;
  3. the ranking: what is missing times the discussion's size (log of its turns), queued threads first (a
     promise), implemented ones checked (a claim). The missing pairs say what is missing.

Single words do not work: 1,400 files use nearly every word (vessel, capillary, fluorescence); a pair is a
design. A lead, never a verdict: a pair can be built under other words, and a design can be set aside in the
thread that discussed it. Read only. Private threads are counted, never listed (as `chats.py chronicle`).

  python sherlock/footprint.py                  # the ranking, bld/sherlock/footprint.{json,md}
  python sherlock/footprint.py --at bf8ddc0b^   # as U was then (a backtest; U.Dot and Me/music as they are)
  python sherlock/footprint.py --thread body-voyage
  python sherlock/footprint.py --product USM --top 40
"""
from __future__ import annotations

import argparse
import json
import math
import re
import subprocess
import sys
from collections import Counter, defaultdict
from pathlib import Path

import yaml

import chats

U = Path(__file__).resolve().parents[1]
OUT = U / "bld" / "sherlock"
TEXT = {".js", ".mjs", ".ts", ".py", ".lean", ".lua", ".html", ".css", ".md", ".tex", ".bib", ".sh", ".yaml", ".yml", ".mk", ""}
SKIP = re.compile(r"^(ISSUES\.md|docs/agent/|CHANGELOG|bld/)|[.]OBSOLETE|node_modules/|package-lock|(^|/)\.adm/|(^|/)\.git/|\.venv")
# the built repositories besides U, read from their working trees (a backtest moves U only)
ALSO = [(U.parent / "U.Dot", "U.Dot/"), (chats.ME / "music", "Me/music/")]
WEIGHT = {"queued": 1.0, "implemented": 0.6, "untriaged": 0.8}
CODE = re.compile(r"```.*?(```|$)", re.S)
# a pasted line of code (the AI mode exports do not fence it): punctuation a sentence does not use
CODE_LINE = re.compile(r"[;{}<>=]|^\s{4}|\b(const|let|var|function|import|return|def)\b|[a-z]\(")
TOP = 20


def prose(text: str) -> str:
    return "\n".join(x for x in CODE.sub(" ", text).split("\n") if not CODE_LINE.search(x))


def stem(w: str) -> str:
    w = w.lower().strip("-_")
    for a, b in (("ies", "y"), ("sses", "ss"), ("es", ""), ("s", "")):
        if w.endswith(a) and len(w) - len(a) >= 4 and not w.endswith(("ss", "us", "is")):
            return w[: -len(a)] + b
    return w


def line_terms(text: str) -> set[str]:
    """A line's words as the chats would say them: CatmullRomCurve3 gives catmull, rom, curve (and the whole)."""
    out = set()
    for tok in re.findall(r"[A-Za-z][A-Za-z0-9_-]{2,}", text):
        out.add(stem(tok))
        for part in re.split(r"[_-]|(?<=[a-z])(?=[A-Z])", tok):
            if len(part) >= 3:
                out.add(stem(part))
    return out


def seq(text: str) -> list[str]:
    return [stem(w) for w in chats.words(prose(text)) if len(w) >= 4 and not w[:1].isdigit()]


def pairs(ws: list[str]) -> list[tuple[str, str]]:
    """Unordered pairs within three words: "snake like mode" gives (mode, snake)."""
    out = []
    for i, a in enumerate(ws):
        for b in ws[i + 1:i + 3]:
            if a != b:
                out.append((a, b) if a < b else (b, a))
    return out


def threads() -> tuple[list[dict], int]:
    out, private = [], 0
    for a in chats.all_affs():
        if not re.match(r"\d{8}_\d+", a.stem):
            continue
        aff = yaml.safe_load(a.read_text(encoding="utf-8")) or {}
        ts = aff.get("threads") or []
        if not ts:
            continue
        try:
            chat = chats.parse(chats.chat_for(a))
        except Exception:  # an affidavit whose chat is not in the Inbox (Phase Dot): nothing to read
            continue
        lines = Path(chat["path"]).read_text(encoding="utf-8", errors="replace").replace("\r\n", "\n").split("\n")
        prompts = chat["prompts"]
        at = {p["index"]: k for k, p in enumerate(prompts)}
        for t in ts:
            own = set(t.get("concepts") or [])
            cs = own | set(aff.get("concepts") or [])
            if own & chats.PRIVATE or not (cs - chats.PRIVATE) or chats.PERSONAL_HINT.search(str(t.get("topic", ""))):
                private += 1
                continue
            product = next((k for k, v in chats.PRODUCTS.items() if own & v), None) or next(
                (k for k, v in chats.PRODUCTS.items() if cs & v), "Ops")
            if product == "Ops":
                continue
            tf: Counter = Counter()
            said: set[str] = set()
            asked_pairs: set = set()
            asked_words: set = set()
            for n in t.get("prompts") or []:
                if n not in at:
                    continue
                k = at[n]
                p = prompts[k]
                end = prompts[k + 1]["line"] - 1 if k + 1 < len(prompts) else len(lines)
                asked = {x.strip() for x in p["text"].split("\n") if x.strip()}
                answer = "\n".join(x for x in lines[p["line"]:end] if x.strip() not in asked)
                aw = seq(answer)
                said.update(aw)
                for q in pairs(seq(p["text"])):
                    tf[q] += 3
                    asked_pairs.add(q)
                asked_words.update(seq(p["text"]))
                for q in pairs(aw):
                    tf[q] += 1
            if not tf:
                continue
            out.append({"stamp": chats.stamp_of(a.stem), "id": t.get("id", ""), "topic": " ".join(str(t.get("topic", "")).split()),
                        "disposition": str(t.get("disposition", "untriaged")), "ref": str(t.get("ref", "") or ""),
                        "product": product, "turns": len(t.get("prompts") or []), "tf": tf, "said": said, "asked": asked_pairs,
                        "asked_words": asked_words})
    return out, private


def all_prompts(until: str) -> list[tuple[str, str, set]]:
    """Every author prompt of every chat up to a time (ISO, UTC): its chat's stamp, its time and its word pairs.
    Counted against threads, never shown (private chats included only as counts)."""
    out = []
    for f in sorted(chats.INBOX.glob("*.md")):
        if not (m := re.match(r"\d{8}_\d+", f.name)):
            continue
        try:
            chat = chats.parse(f)
        except Exception:
            continue
        day = f"{m[0][:4]}-{m[0][4:6]}-{m[0][6:8]}"
        for p in chat["prompts"]:
            when = p.get("time") or day
            if when <= until:
                ws = seq(p["text"])
                out.append((m[0], when, set(pairs(ws)) | set(ws)))
    return out


ROUTING = re.compile(r"queued here|threads queued|chats\.py route|left unrouted|so none is lost|routed here", re.I)


def issues_at(rev: str | None) -> list[dict]:
    """ISSUES.md parsed as it was at a revision (chats.parse_issues reads U's root; pointed at a copy)."""
    if not rev:
        return chats.parse_issues()[1]
    import tempfile
    text = subprocess.run(["git", "-C", str(U), "show", f"{rev}:ISSUES.md"], capture_output=True, check=True).stdout
    with tempfile.TemporaryDirectory() as d:
        (Path(d) / "ISSUES.md").write_bytes(text)
        keep, chats.U = chats.U, Path(d)
        try:
            return chats.parse_issues()[1]
        finally:
            chats.U = keep


def promise(t: dict, by_id: dict) -> tuple[str, str]:
    """Where a queued thread stands in its issues: its own work box open (`open`) or all ticked (`done`); named
    only in a routing box, `chats.py route`'s "queued here" (`routed`: the routing counted as the work); not named
    in a live issue (`unnamed`) or in the closed one (`closed`)."""
    named = lambda x: (t["stamp"] in x and re.search(rf"\b{re.escape(t['id'])}\b", x)) or (
        "-" in t["id"] and re.search(rf"(?<![\w-]){re.escape(t['id'])}(?![\w-])", x))
    states, where, routed, closed = [], "", False, False
    for iid in re.findall(r"ISS-(\d+)", t["ref"]):
        i = by_id.get(int(iid))
        if not i:
            continue
        if i["status"].split()[0] not in ("OPEN", "IN-PROGRESS", "PARKED", "ON-HOLD", "SOMEDAY"):
            closed = True
        for x in i["items"]:
            if not named(x["text"]):
                continue
            if ROUTING.search(x["text"]):
                routed = True
                continue
            states.append(x["box"])
            if x["box"] != ".done" and not where:
                where = f"ISSUES.md:{x['line']}"
    if any(s != ".done" for s in states):
        return "open", where
    if states:
        return "done", ""
    if closed:
        return "closed", ""
    return ("routed" if routed else "unnamed"), ""


def texts(rev: str | None):
    """(path, text) of every built file: U at a revision or its working tree, and the other repositories."""
    def keep(p: str) -> bool:
        return Path(p).suffix in TEXT and not SKIP.search(p) and (Path(p).suffix or Path(p).parent.name == "bin")

    if rev:
        ls = subprocess.run(["git", "-C", str(U), "ls-tree", "-r", "--name-only", rev], capture_output=True, text=True,
                            check=True).stdout.split("\n")
        names = [p for p in ls if p and keep(p)]
        blob = subprocess.run(["git", "-C", str(U), "cat-file", "--batch"], input="".join(f"{rev}:{p}\n" for p in names).encode(),
                              capture_output=True, check=True).stdout
        i = 0
        for p in names:
            head = blob.index(b"\n", i)
            size = int(blob[i:head].split()[2])
            yield p, blob[head + 1:head + 1 + size].decode("utf-8", "replace")
            i = head + 1 + size + 1
    else:
        ls = subprocess.run(["git", "-C", str(U), "ls-files", "--cached", "--others", "--exclude-standard"], capture_output=True,
                            text=True, check=True).stdout.split("\n")
        for p in ls:
            if p and keep(p) and (U / p).is_file():
                yield p, (U / p).read_text(encoding="utf-8", errors="replace")
    for root, prefix in ALSO:
        if not root.is_dir():
            continue
        for f in root.rglob("*"):
            rel = f.relative_to(root).as_posix()
            if f.is_file() and keep(rel) and f.stat().st_size < 2_000_000:
                yield prefix + rel, f.read_text(encoding="utf-8", errors="replace")


def found_in(rev: str | None, wanted: set[tuple[str, str]]) -> tuple[dict[str, set], int]:
    """For each file, which of the wanted pairs it holds (both words on one line or the next)."""
    partner: dict[str, set[str]] = defaultdict(set)
    for a, b in wanted:
        partner[a].add(b)
        partner[b].add(a)
    hits: dict[str, set] = {}
    n = 0
    for path, text in texts(rev):
        n += 1
        got = set()
        prev: set[str] = set()
        for line in text.split("\n"):
            cur = line_terms(line)
            near = cur | prev
            for w in cur & partner.keys():
                for b in partner[w] & near:
                    got.add((w, b) if w < b else (b, w))
            prev = cur
        if got:
            hits[path] = got
    return hits, n


STATE_W = {"routed": 1.0, "unnamed": 0.9, "open": 0.8, "closed": 0.7, "untriaged": 0.6, "done": 0.15, "implemented": 0.15}


def until_of(rev: str | None) -> str:
    if not rev:
        return "9999"
    from datetime import datetime, timezone
    when = subprocess.run(["git", "-C", str(U), "log", "-1", "--format=%cI", rev], capture_output=True, text=True, check=True).stdout.strip()
    return datetime.fromisoformat(when).astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def rank(rev: str | None = None, product: str | None = None) -> dict:
    ts, private = threads()
    df = Counter(q for t in ts for q in t["tf"])
    wdf = Counter(w for t in ts for w in t["said"] | {x for q in t["tf"] for x in q})
    n = len(ts)
    by_id = {i["id"]: i for i in issues_at(rev)}

    def design(q: tuple[str, str]) -> bool:
        """A design's pair: one word rare across the threads (under 1 in 15), the other not common (under 1 in 4)."""
        a, b = sorted((wdf[q[0]], wdf[q[1]]))
        return a <= n / 15 and b <= n / 4

    chosen = []
    for t in ts:
        if t["disposition"] not in WEIGHT or (product and t["product"] != product):
            continue
        score = {q: c * math.log(n / df[q]) for q, c in t["tf"].items()
                 if c >= 3 and df[q] <= max(2, n // 25) and q[0] in t["said"] and q[1] in t["said"] and design(q)}
        terms = sorted(score, key=lambda q: -score[q])[:TOP]
        if len(terms) >= 3:
            chosen.append((t, score, terms))
    hits, nfiles = found_in(rev, {q for _, _, terms in chosen for q in terms})
    anywhere = set().union(*hits.values()) if hits else set()
    # the recurrence: later prompts, in other chats, that bring the thread back: one of its own pairs, or two of
    # the rare words the author used asking it (the author's later words are rarely the same pair)
    owners: dict = defaultdict(set)
    rare: dict = defaultdict(set)
    for k, (t, _, terms) in enumerate(chosen):
        for q in terms:
            owners[q].add(k)
        for w in t["asked_words"]:
            if wdf[w] <= n / 30:
                rare[w].add(k)
    recur: Counter = Counter()
    for stamp, _, ps in all_prompts(until_of(rev)):
        words = Counter(k for w in ps if isinstance(w, str) for k in rare.get(w, ()))
        for k in {k for q in ps if isinstance(q, tuple) for k in owners.get(q, ())} | {k for k, c in words.items() if c >= 2}:
            if stamp > chosen[k][0]["stamp"]:
                recur[k] += 1
    rows = []
    for k, (t, score, terms) in enumerate(chosen):
        mass = sum(score[q] for q in terms)
        cover = sum(score[q] for q in terms if q in anywhere) / mass
        best, best_cover = "", 0.0
        for path, got in hits.items():
            c = sum(score[q] for q in terms if q in got) / mass
            if c > best_cover:
                best, best_cover = path, c
        if t["disposition"] == "queued":
            state, box = promise(t, by_id)
        else:
            state, box = t["disposition"], ""
        lead = STATE_W[state] * math.log(1 + t["turns"]) * (1 + math.log(1 + recur[k])) * (1 - 0.5 * best_cover)
        rows.append({k2: t[k2] for k2 in ("stamp", "id", "topic", "disposition", "ref", "product", "turns")} | {
            "state": state, "box": box, "recur": recur[k],
            "cover": round(cover, 2), "best": best, "best_cover": round(best_cover, 2),
            "missing": [" ".join(q) for q in terms if q not in anywhere][:10],
            "built": [" ".join(q) for q in terms if q in anywhere][:6], "lead": round(lead, 3)})
    rows.sort(key=lambda r: -r["lead"])
    return {"generated_by": "sherlock/footprint.py", "at": rev or "working tree", "threads": len(rows), "private_counted": private,
            "files": nfiles, "states": dict(Counter(r["state"] for r in rows)), "rows": rows}


def markdown(data: dict, top: int = 60) -> str:
    out = [f"# What the chats designed that nothing built (footprint.py, at {data['at']})", "",
           f"{data['threads']} public threads against {data['files']} built files; {data['private_counted']} private threads "
           "counted, not listed. A lead, never a verdict: read the thread, then its box, then the `best` file.", "",
           "- **state**: `routed` (named only in a routing box: the routing counted as the work), `unnamed` (not in its "
           "live issue), `open` (its own box open), `closed` (its issue closed without it), `done`, `implemented`.",
           "- **back**: how many later prompts, in other chats, bring its own word pairs back (what keeps returning).",
           "- **best**: the built file holding most of its word pairs (where the design lives, if anywhere).", "",
           f"States: {', '.join(f'{k} {v}' for k, v in sorted(data['states'].items()))}.", "",
           "| # | lead | thread | state | turns | back | best file (share) | missing pairs |",
           "|---|---|---|---|---|---|---|---|"]
    for k, r in enumerate(data["rows"][:top], 1):
        out.append(f"| {k} | {r['lead']} | {r['stamp']} `{r['id']}` ({r['product']}, {r['ref']}) | {r['state']} {r['box']} | "
                   f"{r['turns']} | {r['recur']} | `{r['best']}` ({r['best_cover']}) | {'; '.join(r['missing'][:5])} |")
    return "\n".join(out) + "\n"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--at", help="a git revision of U to read instead of the working tree (a backtest)")
    ap.add_argument("--product", choices=["USF", "USM", "USC"])
    ap.add_argument("--thread", help="show one thread (its id) in full")
    ap.add_argument("--watch", nargs="*", help="thread ids whose rank to print (for backtests)")
    ap.add_argument("--top", type=int, default=25)
    ap.add_argument("--no-write", action="store_true")
    a = ap.parse_args(argv)
    data = rank(a.at, a.product)
    rows = data["rows"]
    if a.thread:
        for k, r in enumerate(rows, 1):
            if r["id"] == a.thread:
                print(f"#{k} of {len(rows)}", json.dumps(r, indent=1, ensure_ascii=False))
        return 0
    if not a.no_write:
        OUT.mkdir(parents=True, exist_ok=True)
        (OUT / "footprint.json").write_text(json.dumps(data, indent=1, ensure_ascii=False), encoding="utf-8")
        (OUT / "footprint.md").write_text(markdown(data), encoding="utf-8")
    for k, r in enumerate(rows[:a.top], 1):
        print(f"{k:3} {r['lead']:.2f} {r['stamp']} {r['id']:<24} {r['product']} {r['ref'][:7]:<7} {r['state']:<8} t{r['turns']:<3} "
              f"back {r['recur']:<3} best {r['best_cover']:.2f}  missing: {'; '.join(r['missing'][:3])}")
    for want in a.watch or []:
        for k, r in enumerate(rows, 1):
            if r["id"] == want:
                print(f"watch {want}: #{k} of {len(rows)}, {r['state']} {r['box']}, back {r['recur']}, best {r['best_cover']} {r['best']}; "
                      f"missing {'; '.join(r['missing'][:5])}")
    print(f"footprint: {data['threads']} threads against {data['files']} files at {data['at']}; {data['states']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
