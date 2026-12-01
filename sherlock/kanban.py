#!/usr/bin/env python3
"""The board: a kanban of the issues, a few cards at a time (the author, 1 Dec: "rather than X hundred items ... 6, some
in progress, some on hold ... really easy").

A card is an issue. Four columns are placed by hand in docs/agent/board.md (one `- ISS-NNN // a note` line per card
under its `## Column`): NEXT, IN PROGRESS, ON HOLD and UAT; two are computed: BACKLOG (every other live issue, folded)
and DONE (closed within `done_days`). A card placed by hand stays where it is put; ISSUES.md stays the truth of an
issue's status: an IN-PROGRESS issue not placed shows in IN PROGRESS (moved off it, it is pinned under `## Backlog`), a
closed one placed by hand shows in DONE, each with a warning. The front matter sets the
limits (`wip`, `next`): a column over its limit is flagged, not refused.

Each card carries its open boxes, what of them needs the author (DEV, UAT or RELEASE, from the author view's groups:
docs/agent/views/author.md), and the chats' threads queued to it (the affidavits), so a card is an issue with its chats.

    python sherlock/kanban.py                       # the board as JSON (the browser's board.html, usc.nvim's :UscBoard)
    python sherlock/kanban.py move ISS-NNN COLUMN [NOTE]   # COLUMN: next, doing, hold, uat, backlog (off the board)
    python sherlock/kanban.py text                  # the board as plain text
    python sherlock/kanban.py thoughts              # the chats' threads, for the board's THOUGHTS side (JSON)
    python sherlock/kanban.py said STAMP THREAD     # what was originally said: the thread's prompts, from the chat
"""
from __future__ import annotations

import datetime as dt
import json
import re
import sys
from pathlib import Path

import yaml

import chats
import issue_views

U = Path(__file__).resolve().parents[1]
BOARD = U / "docs" / "agent" / "board.md"
HAND = {"next": "Next", "doing": "In progress", "hold": "On hold", "uat": "UAT", "backlog": "Backlog"}
COLUMNS = ["next", "doing", "hold", "uat", "backlog", "done"]
TITLES = {**HAND, "done": "Done"}
LIVE = ("OPEN", "IN-PROGRESS", "ON-HOLD", "PARKED", "SOMEDAY")


def read_board() -> tuple[dict, dict[str, list[tuple[str, str]]]]:
    text = BOARD.read_text(encoding="utf-8") if BOARD.exists() else "---\n---\n"
    m = re.match(r"^---\n(.*?)\n---\n?(.*)$", text, re.S)
    meta, body = ((yaml.safe_load(m[1]) or {}), m[2]) if m else ({}, text)
    by_title = {v.lower(): k for k, v in HAND.items()}
    placed: dict[str, list[tuple[str, str]]] = {k: [] for k in HAND}
    col = None
    for line in body.splitlines():
        if (h := re.match(r"^##\s+(.*?)\s*$", line)):
            col = by_title.get(h[1].lower())
        elif col and (e := re.match(r"^\s*-\s+(ISS-\d+)\s*(?://\s*(.*))?$", line)):
            placed[col].append((f"ISS-{int(e[1][4:]):03d}", (e[2] or "").strip()))
    return meta, placed


def write_board(meta: dict, placed: dict[str, list[tuple[str, str]]]) -> None:
    head = BOARD.read_text(encoding="utf-8").split("\n---\n", 1)[0] + "\n---\n" if BOARD.exists() else \
        "---\n" + yaml.safe_dump(meta, sort_keys=False) + "---\n"
    out = [head]
    for k, title in HAND.items():
        out.append(f"\n## {title}\n")
        out += [f"- {iid}" + (f" // {note}" if note else "") + "\n" for iid, note in placed[k]]
    BOARD.write_text("".join(out), encoding="utf-8", newline="\n")


def author_kinds() -> dict[int, str]:
    """Each box the author view places, by line: DEV, UAT or RELEASE, from its group's heading."""
    kinds = {}
    for g in issue_views.view("author")["groups"]:
        kind = next((k for k in ("DEV", "UAT", "RELEASE") if g["title"].upper().startswith(k)), "")
        for r in g["rows"]:
            for b in r["boxes"]:
                if kind and not b["done"]:
                    kinds[b["line"]] = kind
    return kinds


def queued_threads() -> dict[str, list[dict]]:
    out: dict[str, list[dict]] = {}
    for path in chats.all_affs():
        aff = yaml.safe_load(path.read_text(encoding="utf-8")) or {}
        for t in aff.get("threads") or []:
            ref = str(t.get("ref") or "")
            if t.get("disposition") == "queued" and (m := re.fullmatch(r"ISS-(\d+)", ref.strip())):
                out.setdefault(f"ISS-{int(m[1]):03d}", []).append(
                    {"stamp": chats.stamp_of(path.stem), "id": t.get("id", ""), "topic": " ".join(str(t.get("topic", "")).split())})
    return out


def board() -> dict:
    meta, placed = read_board()
    _, issues = chats.parse_issues()
    by_id = {f"ISS-{i['id']:03d}": i for i in issues}
    kinds, threads = author_kinds(), queued_threads()
    today = dt.date.today()
    done_days = int(meta.get("done_days", 14))
    warnings: list[str] = []

    def card(iid: str, note: str = "") -> dict:
        i = by_id[iid]
        open_ = [b for b in i["items"] if b["box"] == ".empty"]
        need = {k: sum(1 for b in open_ if kinds.get(b["line"]) == k) for k in ("DEV", "UAT", "RELEASE")}
        return {"iid": iid, "title": i["title"], "status": i["status"], "line": i["line"], "note": note,
                "products": issue_views.products(i), "open": len(open_),
                "done": sum(1 for b in i["items"] if b["box"] == ".done"), "author": need,
                "boxes": [{"line": b["line"], "kind": kinds.get(b["line"], ""),
                           "text": " ".join(((f"({b['note']}) " if b["note"] else "") + b["text"]).split())[:220]} for b in open_],
                "threads": threads.get(iid, []), "start": i["fields"].get("date.start", ""), "end": i["fields"].get("date.end", "")}

    def i_status(iid: str) -> str:
        return by_id[iid]["status"]

    cols: dict[str, list[dict]] = {k: [] for k in COLUMNS}
    seen: set[str] = set()
    for k in HAND:
        for iid, note in placed[k]:
            if iid not in by_id:
                warnings.append(f"{iid} on the board is not an issue")
                continue
            if iid in seen:
                warnings.append(f"{iid} is on the board twice")
                continue
            seen.add(iid)
            if by_id[iid]["status"] == "CLOSED":
                warnings.append(f"{iid} is closed (ISSUES.md) but placed in {HAND[k]}: shown in Done")
                continue
            c = card(iid, note)
            if i_status(iid) == "IN-PROGRESS" and k != "doing":
                c["note"] = (note + "; " if note else "") + "ISSUES.md: in progress"
            cols[k].append(c)
    for iid, i in by_id.items():
        if iid in seen and i["status"] != "CLOSED":
            continue
        if i["status"] == "IN-PROGRESS":
            warnings.append(f"{iid} is IN-PROGRESS in ISSUES.md but not placed: shown in In progress")
            cols["doing"].append(card(iid, "status: in progress"))
        elif i["status"] in LIVE:
            cols["backlog"].append(card(iid))
        elif i["status"] == "CLOSED":
            try:
                end = dt.date.fromisoformat(i["fields"].get("date.end", "")[:10])
            except ValueError:
                continue
            if (today - end).days <= done_days:
                cols["done"].append(card(iid))
    cols["done"].sort(key=lambda c: c["end"], reverse=True)
    limits = {"next": int(meta.get("next", 6)), "doing": int(meta.get("wip", 3))}
    for k, n in limits.items():
        if len(cols[k]) > n:
            warnings.append(f"{TITLES[k]}: {len(cols[k])} cards, the limit is {n}")
    return {"title": meta.get("title", "The board"), "file": BOARD.relative_to(U).as_posix(),
            "generated": dt.datetime.now().isoformat(timespec="seconds"), "limits": limits,
            "columns": [{"id": k, "title": TITLES[k], "folded": k in ("backlog", "done"), "limit": limits.get(k),
                         "cards": cols[k]} for k in COLUMNS], "warnings": warnings}


def thoughts() -> dict:
    """The thoughts: every chat thread (the affidavits) with its fate, concepts, product and issue, for the board's
    THOUGHTS side (the author, 1 Dec: "ideas/tasks are todo items ... these are ideas, concepts, thoughts ... slice and
    spice and see what was originally said"). Personal threads are counted, never listed (chats.PRIVATE, as `ideas`)."""
    _, issues = chats.parse_issues()
    titles = {f"ISS-{i['id']:03d}": i["title"] for i in issues}
    out, private = [], 0
    for path in chats.all_affs():
        aff = yaml.safe_load(path.read_text(encoding="utf-8")) or {}
        stamp = chats.stamp_of(path.stem)
        for t in aff.get("threads") or []:
            own = set(t.get("concepts") or [])
            cs = own | set(aff.get("concepts") or [])
            topic = " ".join(str(t.get("topic", "")).split())
            if own & chats.PRIVATE or not (cs - chats.PRIVATE) or chats.PERSONAL_HINT.search(topic):
                private += 1
                continue
            product = next((k for k, v in chats.PRODUCTS.items() if own & v), None) or next(
                (k for k, v in chats.PRODUCTS.items() if cs & v), "Ops")
            ref = str(t.get("ref") or "")
            issue = f"ISS-{int(m[1]):03d}" if (m := re.search(r"ISS-(\d+)", ref)) else ""
            out.append({"key": f"{stamp}/{t.get('id', '')}", "stamp": stamp, "chat": path.stem[len(stamp) + 1:][:60],
                        "date": f"{stamp[:4]}-{stamp[4:6]}-{stamp[6:8]}", "id": t.get("id", ""), "topic": topic,
                        "status": t.get("status", ""), "fate": t.get("disposition", "untriaged"), "ref": ref,
                        "issue": issue, "issueTitle": titles.get(issue, ""), "concepts": sorted(own),
                        "product": product, "prompts": t.get("prompts") or []})
    return {"thoughts": out, "private": private, "generated": dt.datetime.now().isoformat(timespec="seconds")}


def said(stamp: str, thread: str) -> dict:
    """What was originally said: the author's prompts the thread is made of, from the chat itself."""
    aff = next((a for a in chats.all_affs() if chats.stamp_of(a.stem) == stamp), None)
    if aff is None:
        return {"ok": False, "error": f"no chat {stamp}"}
    t = next((x for x in (yaml.safe_load(aff.read_text(encoding="utf-8")) or {}).get("threads") or [] if x.get("id") == thread), None)
    if t is None:
        return {"ok": False, "error": f"no thread {thread} in {stamp}"}
    chat = chats.chat_for(aff)
    if not chat.exists():
        return {"ok": False, "error": f"the chat file is not here ({chat.name})"}
    by = {p["index"]: p for p in chats.parse(chat)["prompts"]}
    return {"ok": True, "chat": chat.name, "prompts": [{"index": n, "time": by[n]["time"], "line": by[n]["line"],
                                                         "text": by[n]["text"][:1500]} for n in t.get("prompts") or [] if n in by]}


def move(iid: str, column: str, note: str = "") -> dict:
    iid = f"ISS-{int(re.sub(r'(?i)^ISS-', '', iid)):03d}"
    column = column.lower()
    if column not in HAND:
        return {"ok": False, "error": f"no column {column!r}: next, doing, hold, uat or backlog"}
    meta, placed = read_board()
    _, issues = chats.parse_issues()
    if iid not in {f"ISS-{i['id']:03d}" for i in issues}:
        return {"ok": False, "error": f"{iid} is not an issue"}
    old = ""
    for k in HAND:
        for x in placed[k]:
            if x[0] == iid:
                old, note = k, note or x[1]
        placed[k] = [x for x in placed[k] if x[0] != iid]
    status = next(i["status"] for i in issues if f"ISS-{i['id']:03d}" == iid)
    if column != "backlog" or status == "IN-PROGRESS":  # an in-progress issue is pinned to the backlog, else it springs back
        placed[column].append((iid, note))
    write_board(meta, placed)
    return {"ok": True, "iid": iid, "from": old or "backlog", "to": column}


def text(b: dict) -> str:
    out = [b["title"]]
    for c in b["columns"]:
        lim = f" ({len(c['cards'])}/{c['limit']})" if c["limit"] else f" ({len(c['cards'])})"
        out.append(f"\n{c['title'].upper()}{lim}")
        if c["folded"]:
            continue
        for x in c["cards"]:
            need = " ".join(f"{k} {n}" for k, n in x["author"].items() if n)
            out.append(f"  {x['iid']} {x['title'][:70]}  [{x['open']} open{', you: ' + need if need else ''}"
                       f"{', ' + str(len(x['threads'])) + ' threads' if x['threads'] else ''}]" + (f"  // {x['note']}" if x["note"] else ""))
    out += [f"! {w}" for w in b["warnings"]]
    return "\n".join(out)


def main(argv: list[str]) -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    if argv[:1] == ["move"]:
        if len(argv) < 3:
            print("usage: kanban.py move ISS-NNN COLUMN [NOTE]")
            return 1
        r = move(argv[1], argv[2], " ".join(argv[3:]))
        print(json.dumps(r))
        return 0 if r["ok"] else 1
    if argv[:1] == ["thoughts"]:
        print(json.dumps(thoughts(), ensure_ascii=False))
        return 0
    if argv[:1] == ["said"] and len(argv) == 3:
        print(json.dumps(said(argv[1], argv[2]), ensure_ascii=False))
        return 0
    b = board()
    print(text(b) if argv[:1] == ["text"] else json.dumps(b, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
