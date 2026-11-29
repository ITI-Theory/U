"""gaps.py: what the issues and the chats leave unaddressed (ISS-144, the author: "a drill down on the issues and the
threads ... that might highlight some area that we have not addressed yet"). A sweep, rerun at will:

  G1  a thread queued to a live issue that nothing in the issue covers (neither its id nor its words)
  G2  a thread queued to an issue that is parked, on hold or someday (waiting with it, maybe unseen)
  G3  a concept the chats keep returning to that no live issue names (an area without an owner)
  G4  an open box whose own text says it is done (to tick, or to say what is left)
  G5  a live issue that has never moved: no box ticked, created more than 30 days ago
  G6  an idea waiting in ISS-135 that a live issue now looks like the home for
  G7  a chat whose later prompts no thread of its affidavit covers (the chat grew after its affidavit)
  G8  a thread queued to an issue that closed without ever naming it (ISS-141 counts it implemented; was it dropped?)
  G9  a thread queued to a live issue that only a routing box names ("queued here", `chats.py route`): the routing
      counted as the work (author, 30 Nov: the body voyage passed G1 for eight days so; footprint.py ranks them)

    python sherlock/usc.py gaps     # -> bld/sherlock/gaps.json and gaps.txt (findings, `path:line: note: ...`)

Read only: it reports, it never routes, ticks or moves anything. Private chats are counted and pointed to by their
stamp and thread id, never quoted.
"""
from __future__ import annotations

import json
import math
import re
from collections import Counter
from pathlib import Path

import yaml

import chats

U = Path(__file__).resolve().parents[1]
OUT = U / "bld" / "sherlock"
LIVE = ("OPEN", "IN-PROGRESS")
WAITING = ("PARKED", "ON-HOLD", "SOMEDAY")
DONE_SAID = re.compile(r"(?:\bDONE\b|\bDone[,.:;]|\(done\b|\bdone (?:on|in|by) \d|\bdone\)|—\s*done\b)")
ROUTING = re.compile(r"queued here|threads queued|chats\.py route|left unrouted|so none is lost|routed here", re.I)


def camel_words(name: str) -> str:
    return re.sub(r"(?<=[a-z])(?=[A-Z])", " ", name).lower()


def vector(ws: list[str], df: Counter, n: int) -> dict[str, float]:
    tf = Counter(ws)
    v = {w: c * math.log(n / df[w]) for w, c in tf.items() if df.get(w)}
    norm = math.sqrt(sum(x * x for x in v.values())) or 1.0
    return {w: x / norm for w, x in v.items()}


def cos(a: dict, b: dict) -> float:
    return sum(x * b.get(w, 0.0) for w, x in a.items())


def sweep() -> dict:
    _, issues = chats.parse_issues()
    by_id = {f"ISS-{i['id']:03d}": i for i in issues}
    text = (U / "ISSUES.md").read_text(encoding="utf-8").split("\n")

    def body(i: dict) -> str:
        nxt = min((j["line"] for j in issues if j["line"] > i["line"]), default=len(text) + 1)
        return "\n".join(text[i["line"] - 1:nxt - 1])

    bodies = {k: body(i) for k, i in by_id.items()}
    threads = []
    for a in chats.all_affs():
        aff = yaml.safe_load(a.read_text(encoding="utf-8")) or {}
        for t in aff.get("threads") or []:
            threads.append({"stamp": chats.stamp_of(a.stem), "id": t.get("id", ""), "topic": " ".join(str(t.get("topic", "")).split()),
                            "disposition": str(t.get("disposition", "untriaged")), "ref": str(t.get("ref", "") or ""),
                            "status": t.get("status", ""), "concepts": list(t.get("concepts") or aff.get("concepts") or [])})
    # the words, weighted across issues' boxes and threads' topics
    docs = [chats.words(t["topic"]) for t in threads] + [chats.words(x["text"]) for i in issues for x in i["items"]]
    df = Counter(w for d in docs for w in set(d))
    n = len(docs)
    found = {k: [] for k in ("G1", "G2", "G3", "G4", "G5", "G6", "G7", "G8", "G9")}

    # G1, G2: queued threads
    for t in threads:
        if t["disposition"] != "queued":
            continue
        for iid in re.findall(r"ISS-\d+", t["ref"]):
            iid = f"ISS-{int(iid[4:]):03d}"
            i = by_id.get(iid)
            if not i:
                continue
            status = i["status"].split()[0]
            if status in WAITING:
                found["G2"].append({"issue": iid, "status": status, "stamp": t["stamp"], "thread": t["id"], "topic": t["topic"],
                                    "line": i["line"]})
                continue
            if status not in LIVE:
                # ISS-141: followed to its close, a thread counts as implemented; unless the issue closed never naming it
                if t["id"] and t["id"] not in bodies[iid]:
                    found["G8"].append({"issue": iid, "status": status, "stamp": t["stamp"], "thread": t["id"], "topic": t["topic"],
                                        "line": i["line"]})
                continue
            b = bodies[iid]
            tv = vector(chats.words(t["topic"]), df, n)
            work = [x for x in i["items"] if not ROUTING.search(x["text"])]
            if t["id"] and (t["id"] in b or f"{t['stamp']} {t['id']}" in b):
                # named: but by a box of its own, or only by the routing that sent it here (G9)? (prose counts as its own)
                at = next((x["line"] for x in i["items"] if t["id"] in x["text"]), None)
                if at is None or any(t["id"] in x["text"] for x in work):
                    continue
                best = max((cos(tv, vector(chats.words(x["text"]), df, n)) for x in work), default=0.0)
                if best < 0.30:
                    found["G9"].append({"issue": iid, "stamp": t["stamp"], "thread": t["id"], "topic": t["topic"], "best": round(best, 2),
                                        "line": at})
                continue
            best = max((cos(tv, vector(chats.words(x["text"]), df, n)) for x in i["items"]), default=0.0)
            if best >= 0.30:
                continue
            found["G1"].append({"issue": iid, "stamp": t["stamp"], "thread": t["id"], "topic": t["topic"], "best": round(best, 2),
                                "line": i["line"]})

    # G3: concepts the chats return to that no live issue names
    vocab = (yaml.safe_load((chats.AFF / "concepts.yaml").read_text(encoding="utf-8")) or {}).get("concepts") or {}
    live_text = "\n".join(bodies[k] for k, i in by_id.items() if i["status"].split()[0] in LIVE).lower()
    counts = Counter(c for t in threads if t["disposition"] != "discarded" for c in t["concepts"])
    for c, k in counts.most_common():
        if c not in vocab or k < 3 or c in chats.PRIVATE:
            continue
        if c.lower() in live_text or camel_words(c) in live_text:
            continue
        # named differently? compare what the concept means with each live issue (and its threads' topics)
        cv = vector(chats.words(f"{camel_words(c)} {vocab[c]} " + " ".join(x["topic"] for x in threads if c in x["concepts"])), df, n)
        score, home = max(((cos(cv, vector(chats.words(bodies[k]), df, n)), k) for k, i in by_id.items()
                           if i["status"].split()[0] in LIVE), default=(0.0, ""))
        if score >= 0.20:
            continue
        found["G3"].append({"concept": c, "threads": k, "meaning": vocab[c], "nearest": home, "score": round(score, 2)})

    # G4, G5, G6: the issues themselves
    for iid, i in by_id.items():
        status = i["status"].split()[0]
        if status not in LIVE:
            continue
        for x in i["items"]:
            if x["box"] == ".empty" and DONE_SAID.search(f"{x['note']} {x['text']}"):
                found["G4"].append({"issue": iid, "line": x["line"], "text": " ".join(x["text"].split())[:160]})
        created = i["fields"].get("date.created", "")
        if created and created < "2026-10-30" and not any(x["box"] == ".done" for x in i["items"]) and i["items"]:
            found["G5"].append({"issue": iid, "title": i["title"], "created": created, "open": len(i["items"]), "line": i["line"]})
    homes = {k: vector(chats.words(bodies[k]), df, n) for k, i in by_id.items() if i["status"].split()[0] in LIVE and k != "ISS-135"}
    for x in by_id.get("ISS-135", {"items": []})["items"]:
        if x["box"] != ".empty":
            continue
        v = vector(chats.words(x["text"]), df, n)
        score, home = max(((cos(v, h), k) for k, h in homes.items()), default=(0.0, ""))
        if score >= 0.20:
            found["G6"].append({"line": x["line"], "text": " ".join(x["text"].split())[:120], "home": home,
                                "home_title": by_id[home]["title"], "score": round(score, 2)})
    # G7: the prompts after the last one any thread covers (a chat that grew after its affidavit)
    for a in chats.all_affs():
        f = chats.chat_for(a)
        if not f.exists():
            continue
        aff = yaml.safe_load(a.read_text(encoding="utf-8")) or {}
        last = max((p for th in aff.get("threads") or [] for p in (th.get("prompts") or [])), default=0)
        if last == 0:  # its threads record no prompts (a short chat, one topic): nothing to measure against
            continue
        total = len(chats.parse(f)["prompts"])
        if total - last >= 5:
            found["G7"].append({"stamp": chats.stamp_of(a.stem), "file": f.name, "covered_to": last, "prompts": total})
    return {"threads": len(threads), "issues": len(issues), "found": found}


def findings(data: dict) -> list[str]:
    f = data["found"]
    out = []
    for g in f["G1"]:
        out.append(f"ISSUES.md:{g['line']}: note: G1 {g['issue']}: thread {g['stamp']} {g['thread']} is queued here, but no box "
                   f"names it or covers its words ({g['best']}): {g['topic'][:100]}")
    for g in f["G2"]:
        out.append(f"ISSUES.md:{g['line']}: note: G2 {g['issue']} is {g['status']}: thread {g['stamp']} {g['thread']} waits with it: "
                   f"{g['topic'][:100]}")
    for g in f["G4"]:
        out.append(f"ISSUES.md:{g['line']}: note: G4 {g['issue']}: an open box that says it is done: {g['text'][:110]}")
    for g in f["G5"]:
        out.append(f"ISSUES.md:{g['line']}: note: G5 {g['issue']} has not moved since {g['created']} ({g['open']} boxes, none ticked)")
    for g in f["G6"]:
        out.append(f"ISSUES.md:{g['line']}: note: G6 ISS-135: an idea that {g['home']} looks like the home for ({g['score']}): "
                   f"{g['text'][:90]}")
    for g in f["G7"]:
        out.append(f"Me/chats/affidavits/{g['file'][:-3]}.aff:1: note: G7 {g['stamp']}: prompts {g['covered_to'] + 1} to "
                   f"{g['prompts']} are in no thread (the chat grew after its affidavit)")
    for g in f["G8"]:
        out.append(f"ISSUES.md:{g['line']}: note: G8 {g['issue']} closed without naming thread {g['stamp']} {g['thread']}, still "
                   f"queued to it (counted as implemented by ISS-141's rule): {g['topic'][:100]}")
    for g in f["G9"]:
        out.append(f"ISSUES.md:{g['line']}: note: G9 {g['issue']}: thread {g['stamp']} {g['thread']} is named only by the routing "
                   f"box; no box of its own, none with its words ({g['best']}): {g['topic'][:90]}")
    for g in f["G3"]:
        out.append(f"Me/chats/affidavits/concepts.yaml:1: note: G3 {g['concept']}: in {g['threads']} chat threads, named by no live "
                   f"issue ({g['meaning'][:80]})")
    return out


def main() -> int:
    data = sweep()
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "gaps.json").write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8", newline="\n")
    lines = findings(data)
    (OUT / "gaps.txt").write_text("".join(x + "\n" for x in lines), encoding="utf-8", newline="\n")
    f = data["found"]
    print(f"gaps: {data['threads']} threads, {data['issues']} issues: G1 {len(f['G1'])} queued but uncovered, G2 {len(f['G2'])} "
          f"waiting with a parked issue, G3 {len(f['G3'])} areas without an owner, G4 {len(f['G4'])} boxes that say done, "
          f"G5 {len(f['G5'])} issues never moved, G6 {len(f['G6'])} ideas with a likely home, G7 {len(f['G7'])} chats grown past "
          f"their affidavit, G8 {len(f['G8'])} closed without naming a queued thread, G9 {len(f['G9'])} named only by their "
          f"routing -> bld/sherlock/gaps.txt")
    return 0
