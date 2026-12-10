#!/usr/bin/env python3
"""usc_lsp.py (ISS-129, ISS-132: "one USC server, two thin clients"): USC as a language server, for any editor that
speaks LSP (Neovim's built-in client, VS Code, Helix, Emacs...). Standard library only: JSON-RPC over stdio.

    python sherlock/usc_lsp.py          (the editor starts it; it reads U from where it lives)

What it gives a document:
  * diagnostics: the findings USC, Sherlock and the last layer check wrote (bld/sherlock/usc.txt, ledger.txt,
    layer.txt, equations-match.txt, ai-use.txt, cite.txt: `path:line: error|warning|note: message`), at their lines, refreshed
    when a document is opened or saved, or when those files change; a client that asks (initializationOptions
    `publishAll`, as VS Code's does) gets every file's, open or not, then a `usc/published` notification;
  * hover: on a model claim id (`P10.retarded`, `Books.registry`, `Hall.spinoza` ...) or a claim's Lean name
    (`TTLib.Papers.P10.cRetarded`): its words and its computed state, from the model's export (bld/usc/model.json);
  * completion: model claim ids, after `rests-on:` in a layer (.usc) and anywhere a claim id is being typed;
  * definition: from a claim id to its Lean declaration;
  * logic checked as typed (ISS-136): an ISS-NNN that does not exist and a paper id past the catalogue are errors at
    their place; a line asking "didn't I ...?" gets `usc recall`'s best match in place (on open and save).
Nothing is computed here: the states are the kernel's (the export), the findings the tools'.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlparse
from urllib.request import pathname2url

U = Path(__file__).resolve().parents[1]
MODEL = U / "bld" / "usc" / "model.json"
FINDINGS = [("USC", U / "bld" / "sherlock" / "usc.txt"), ("Sherlock", U / "bld" / "sherlock" / "ledger.txt"),
            ("Layer", U / "bld" / "sherlock" / "layer.txt"), ("Equations", U / "bld" / "sherlock" / "equations-match.txt"),
            ("AI use", U / "bld" / "sherlock" / "ai-use.txt"), ("USM links", U / "bld" / "sherlock" / "usm-links.txt"),
            ("Cite", U / "bld" / "sherlock" / "cite.txt"), ("Gaps", U / "bld" / "sherlock" / "gaps.txt")]
RECALL_STOP = {"think", "thought", "about", "the", "that", "this", "with", "already", "ever", "say", "said", "talk",
               "talked", "mention", "mentioned", "have", "something", "anything", "once", "before", "and", "for", "was"}
FINDING = re.compile(r"^(.+?):(\d+)(?::(\d+))?:\s*(error|warning|note|info):\s*(.*)$")
SEVERITY = {"error": 1, "warning": 2, "note": 3, "info": 3}
WORD = re.compile(r"[A-Za-z0-9_.\-]+")


def uri_to_path(uri: str) -> Path:
    p = unquote(urlparse(uri).path)
    if re.match(r"^/[A-Za-z]:", p):
        p = p[1:]
    return Path(p)


def path_to_uri(path: Path) -> str:
    return "file:" + pathname2url(str(path.resolve()))


def key(path: Path) -> str:
    return str(path.resolve()).replace("\\", "/").lower()


class Server:
    def __init__(self, out=sys.stdout.buffer):
        self.out = out
        self.model_mtime = 0.0
        self.claims: dict[str, dict] = {}       # id -> claim
        self.by_name: dict[str, dict] = {}      # Lean name -> claim
        self.findings: dict[str, list] = {}     # file key -> diagnostics
        self.paths: dict[str, Path] = {}        # file key -> the file, for its URI
        self.publish_all = False                # the client asked for every file's findings, open or not (VS Code)
        self.published: set[str] = set()        # the keys last published that way, so a fixed file is cleared
        self.stamps: tuple = ()
        self.docs: dict[str, str] = {}          # uri -> text
        self.live: dict[str, list] = {}         # uri -> diagnostics computed from the text as typed (ISS-136)
        self.recalled: dict[str, list] = {}     # uri -> "didn't I ...?" answered in place (on open and save)
        self.issue_ids: set[str] = set()
        self.paper_ids: set[str] = set()
        self.shutdown = False

    # --- the data -----------------------------------------------------------------------------------------
    def load_model(self) -> None:
        if not MODEL.exists() or MODEL.stat().st_mtime == self.model_mtime:
            return
        self.model_mtime = MODEL.stat().st_mtime
        data = json.loads(MODEL.read_text(encoding="utf-8"))
        self.claims = {c["id"]: c for c in data["claims"]}
        self.by_name = {c["name"]: c for c in data["claims"] if c.get("name")}

    def load_findings(self) -> bool:
        stamps = tuple(f.stat().st_mtime if f.exists() else 0 for _, f in FINDINGS)
        if stamps == self.stamps:
            return False
        self.stamps = stamps
        self.findings = {}
        for source, f in FINDINGS:
            if not f.exists():
                continue
            for line in f.read_text(encoding="utf-8", errors="replace").splitlines():
                m = FINDING.match(line)
                if not m:
                    continue
                path = Path(m[1]) if Path(m[1]).is_absolute() else U / m[1]
                ln, col = max(0, int(m[2]) - 1), max(0, int(m[3] or 1) - 1)
                self.paths.setdefault(key(path), path)
                self.findings.setdefault(key(path), []).append({
                    "range": {"start": {"line": ln, "character": col}, "end": {"line": ln, "character": 1000}},
                    "severity": SEVERITY[m[4]], "source": source, "message": m[5]})
        return True

    # --- JSON-RPC -----------------------------------------------------------------------------------------
    def send(self, msg: dict) -> None:
        body = json.dumps(msg, ensure_ascii=False).encode("utf-8")
        self.out.write(f"Content-Length: {len(body)}\r\n\r\n".encode("ascii") + body)
        self.out.flush()

    def reply(self, mid, result) -> None:
        self.send({"jsonrpc": "2.0", "id": mid, "result": result})

    def notify(self, method: str, params: dict) -> None:
        self.send({"jsonrpc": "2.0", "method": method, "params": params})

    def publish(self, uri: str) -> None:
        self.load_findings()
        self.notify("textDocument/publishDiagnostics",
                    {"uri": uri, "diagnostics": self.findings.get(key(uri_to_path(uri)), []) + self.live.get(uri, []) + self.recalled.get(uri, [])})

    # --- logic checked as typed (ISS-136) ------------------------------------------------------------------
    def load_ids(self) -> None:
        if not self.issue_ids and (U / "ISSUES.md").exists():
            self.issue_ids = set(re.findall(r"(?m)^## (ISS-\d+)\b", (U / "ISSUES.md").read_text(encoding="utf-8")))
        if not self.paper_ids:
            reg = U / "registry" / "papers.yaml"
            self.paper_ids = set(re.findall(r"(?m)^\s*-?\s*id:\s*(P\d+|SH1)\b", reg.read_text(encoding="utf-8"))) if reg.exists() else set()

    def check_live(self, uri: str, text: str) -> None:
        """An issue that does not exist, a paper id past the catalogue: errors at the place, as a compiler's. (P3 and
        the like are also the theory's dimension names, M4 + P3 + L1 + C3: only an id no paper can have is flagged.)"""
        self.load_ids()
        top = max((int(x[1:]) for x in self.paper_ids if x[1:].isdigit()), default=0)
        out = []
        for n, line in enumerate(text.split("\n")):
            for m in re.finditer(r"\bISS-(\d+)\b", line):
                if self.issue_ids and m.group(0) not in self.issue_ids:
                    out.append(self.diag(n, m.start(), m.end(), 1, f"{m.group(0)}: no such issue (ISSUES.md)"))
            for m in re.finditer(r"\bP(\d{1,3})\b", line):
                if top and int(m.group(1)) > top:
                    out.append(self.diag(n, m.start(), m.end(), 1, f"{m.group(0)}: no such paper (the catalogue ends at P{top})"))
        self.live[uri] = out

    def recall_in_place(self, uri: str, text: str) -> None:
        """A line asking "didn't I ...?" answered where it stands: `usc recall`'s best match, as information."""
        import subprocess
        out = []
        for n, line in enumerate(text.split("\n")):
            m = re.search(r"didn'?t I ([^?]{3,120})\?", line, re.I)
            if not m:
                continue
            words = [w for w in re.findall(r"[A-Za-z][\w-]{2,}", m.group(1)) if w.lower() not in RECALL_STOP][:6]
            if not words:
                continue
            r = subprocess.run([sys.executable, str(U / "sherlock" / "usc.py"), "recall", *words], cwd=U, capture_output=True,
                               text=True, encoding="utf-8", errors="replace", env={**__import__("os").environ, "PYTHONIOENCODING": "utf-8"})
            hit = " ".join(x.strip() for x in r.stdout.splitlines()[:2])
            if hit:
                out.append(self.diag(n, m.start(), m.end(), 3, f"recall: {hit}", source="USC recall"))
        self.recalled[uri] = out

    @staticmethod
    def diag(line: int, start: int, end: int, severity: int, message: str, source: str = "USC live") -> dict:
        return {"range": {"start": {"line": line, "character": start}, "end": {"line": line, "character": end}},
                "severity": severity, "source": source, "message": message}

    def republish_all(self) -> None:
        if self.load_findings():
            for uri in self.docs:
                self.publish(uri)
            if self.publish_all:
                self.publish_everywhere()

    def publish_everywhere(self) -> None:
        """Every file's findings, open or not (the Problems panel of a client that asked: initializationOptions
        publishAll), files that had findings and have none now cleared; then `usc/published`."""
        self.load_findings()
        now = set(self.findings)
        for k in now | self.published:
            path = self.paths.get(k)
            if path:
                self.notify("textDocument/publishDiagnostics", {"uri": path_to_uri(path), "diagnostics": self.findings.get(k, [])})
        self.published = now
        self.notify("usc/published", {"files": len(now), "findings": sum(len(v) for v in self.findings.values())})

    # --- the features -------------------------------------------------------------------------------------
    def word_at(self, uri: str, pos: dict) -> str:
        lines = self.docs.get(uri, "").split("\n")
        if pos["line"] >= len(lines):
            return ""
        line, ch = lines[pos["line"]], pos["character"]
        for m in WORD.finditer(line):
            if m.start() <= ch <= m.end():
                return m[0].strip(".")
        return ""

    def claim_for(self, word: str) -> dict | None:
        self.load_model()
        return self.claims.get(word) or self.by_name.get(word) or self.by_name.get(f"TTLib.{word}")

    def hover(self, params: dict):
        c = self.claim_for(self.word_at(params["textDocument"]["uri"], params["position"]))
        if not c:
            return None
        at = c.get("at") or {}
        rests = ", ".join(c.get("rests_on") or [])
        text = (f"**{c['id']}** · `{c['state']}`\n\n{c['text']}\n\n"
                + (f"Rests on: {rests}\n\n" if rests else "")
                + (f"Lean: `{c['name']}` ({at.get('file', '')}:{at.get('line', '')})" if at else f"Lean: `{c['name']}`"))
        return {"contents": {"kind": "markdown", "value": text}}

    def definition(self, params: dict):
        c = self.claim_for(self.word_at(params["textDocument"]["uri"], params["position"]))
        at = (c or {}).get("at") or {}
        if not at.get("file"):
            return None
        line = max(0, int(at.get("line", 1)) - 1)
        return {"uri": path_to_uri(U / at["file"]), "range": {"start": {"line": line, "character": 0},
                                                             "end": {"line": line, "character": 0}}}

    def completion(self, params: dict):
        self.load_model()
        uri, pos = params["textDocument"]["uri"], params["position"]
        lines = self.docs.get(uri, "").split("\n")
        line = lines[pos["line"]][:pos["character"]] if pos["line"] < len(lines) else ""
        m = re.search(r"([A-Za-z0-9_.\-]*)$", line)
        prefix = m[1] if m else ""
        in_layer = bool(re.search(r"rests-on:\s*\S*$", line))
        if not in_layer and "." not in prefix:
            return {"isIncomplete": False, "items": []}
        items = [{"label": cid, "kind": 21, "detail": c["state"], "documentation": c["text"][:400]}
                 for cid, c in self.claims.items() if cid.startswith(prefix)][:200]
        return {"isIncomplete": len(items) == 200, "items": items}

    # --- the loop -----------------------------------------------------------------------------------------
    def handle(self, msg: dict) -> None:
        method, mid, params = msg.get("method"), msg.get("id"), msg.get("params") or {}
        if method == "initialize":
            self.publish_all = bool((params.get("initializationOptions") or {}).get("publishAll"))
            self.load_model()
            self.reply(mid, {"capabilities": {
                "textDocumentSync": {"openClose": True, "change": 1, "save": True},
                "hoverProvider": True, "definitionProvider": True,
                "completionProvider": {"triggerCharacters": [".", " "]}},
                "serverInfo": {"name": "usc", "version": "0.1"}})
        elif method == "initialized":
            if self.publish_all:
                self.publish_everywhere()
        elif method == "shutdown":
            self.shutdown = True
            self.reply(mid, None)
        elif method == "exit":
            raise SystemExit(0 if self.shutdown else 1)
        elif method == "textDocument/didOpen":
            doc = params["textDocument"]
            self.docs[doc["uri"]] = doc["text"]
            self.check_live(doc["uri"], doc["text"])
            self.recall_in_place(doc["uri"], doc["text"])
            self.publish(doc["uri"])
        elif method == "textDocument/didChange":
            changes = params.get("contentChanges") or []
            if changes:
                uri = params["textDocument"]["uri"]
                self.docs[uri] = changes[-1].get("text", "")
                self.check_live(uri, self.docs[uri])
                self.publish(uri)
        elif method == "textDocument/didSave":
            self.stamps = ()  # the tools may have run: read the findings again
            uri = params["textDocument"]["uri"]
            if uri in self.docs:
                self.recall_in_place(uri, self.docs[uri])
            self.republish_all()
            self.publish(params["textDocument"]["uri"])
        elif method == "textDocument/didClose":
            self.docs.pop(params["textDocument"]["uri"], None)
        elif method == "workspace/didChangeWatchedFiles":
            self.republish_all()
        elif method == "textDocument/hover":
            self.reply(mid, self.hover(params))
        elif method == "textDocument/definition":
            self.reply(mid, self.definition(params))
        elif method == "textDocument/completion":
            self.reply(mid, self.completion(params))
        elif mid is not None:
            self.send({"jsonrpc": "2.0", "id": mid, "error": {"code": -32601, "message": f"not supported: {method}"}})

    def run(self, inp=sys.stdin.buffer) -> None:
        while True:
            headers = {}
            while True:
                line = inp.readline()
                if not line:
                    return
                line = line.decode("ascii", errors="replace").strip()
                if not line:
                    break
                k, _, v = line.partition(":")
                headers[k.strip().lower()] = v.strip()
            body = inp.read(int(headers.get("content-length", "0")))
            try:
                self.handle(json.loads(body.decode("utf-8")))
            except SystemExit:
                raise
            except Exception as error:  # a bad message never kills the server
                sys.stderr.write(f"usc_lsp: {type(error).__name__}: {error}\n")


def check() -> int:
    """`--check`: start the server as an editor would and use it on the example layer (layers/): its findings,
    a hover on a model claim id, completion after `rests-on:`, the definition of a claim id."""
    import subprocess
    sys.stdout.reconfigure(encoding="utf-8")
    proc = subprocess.Popen([sys.executable, __file__], stdin=subprocess.PIPE, stdout=subprocess.PIPE, cwd=U)
    failed = 0

    def ok(cond: bool, what: str) -> None:
        nonlocal failed
        print(("ok   " if cond else "FAIL ") + what)
        failed += not cond

    def send(msg: dict) -> None:
        body = json.dumps(msg).encode("utf-8")
        proc.stdin.write(f"Content-Length: {len(body)}\r\n\r\n".encode() + body)
        proc.stdin.flush()

    def recv() -> dict:
        n = 0
        while (line := proc.stdout.readline().decode().strip()):
            if line.lower().startswith("content-length:"):
                n = int(line.split(":")[1])
        return json.loads(proc.stdout.read(n))

    def request(mid: int, method: str, params: dict) -> dict:
        send({"jsonrpc": "2.0", "id": mid, "method": method, "params": params})
        while (m := recv()).get("id") != mid:
            pass
        return m.get("result")

    layer = U / "layers" / "example-practitioner.usc"
    text = layer.read_text(encoding="utf-8")
    uri = path_to_uri(layer)
    caps = request(1, "initialize", {"processId": None, "rootUri": path_to_uri(U), "capabilities": {}})["capabilities"]
    ok(caps["hoverProvider"] and caps["definitionProvider"], "initialize: hover, definition, completion")
    send({"jsonrpc": "2.0", "method": "textDocument/didOpen", "params": {"textDocument": {"uri": uri, "languageId": "usc", "version": 1, "text": text}}})
    recv()  # the layer's own diagnostics (whatever the last layer check left)
    wkb = U / "sherlock" / "Fishing" / "WKB.lean"
    send({"jsonrpc": "2.0", "method": "textDocument/didOpen", "params": {"textDocument": {"uri": path_to_uri(wkb), "languageId": "lean4", "version": 1, "text": wkb.read_text(encoding="utf-8")}}})
    diags = recv()["params"]["diagnostics"]
    ok(sum(d["source"] == "USC" for d in diags) >= 5 and any("open assumption" in d["message"] for d in diags),
       f"didOpen: USC's findings for WKB.lean in the editor ({len(diags)}, the open assumptions at their lines)")
    lines = text.split("\n")
    ln = next(i for i, l in enumerate(lines) if "rests-on: P10.retarded" in l)
    col = lines[ln].index("P10.retarded") + 3
    h = request(2, "textDocument/hover", {"textDocument": {"uri": uri}, "position": {"line": ln, "character": col}})
    ok(bool(h) and "P10.retarded" in h["contents"]["value"] and "kernel-verified" in h["contents"]["value"], "hover: P10.retarded, its words and state")
    d = request(3, "textDocument/definition", {"textDocument": {"uri": uri}, "position": {"line": ln, "character": col}})
    ok(bool(d) and d["uri"].endswith("TTLib/Papers/P10.lean"), f"definition: to its Lean ({(d or {}).get('uri', '')[-20:]})")
    send({"jsonrpc": "2.0", "method": "textDocument/didChange", "params": {"textDocument": {"uri": uri, "version": 2},
          "contentChanges": [{"text": text + "\nclaim new-one: Something.\n  rests-on: P7.\n"}]}})
    nl = len((text + "\nclaim new-one: Something.\n  rests-on: P7.\n").split("\n")) - 2
    c = request(4, "textDocument/completion", {"textDocument": {"uri": uri}, "position": {"line": nl, "character": len("  rests-on: P7.")}})
    labels = [i["label"] for i in c["items"]]
    ok("P7.freeze" in labels and all(l.startswith("P7.") for l in labels), f"completion after rests-on: P7.: {len(labels)} claims of P7")
    request(5, "shutdown", {})
    send({"jsonrpc": "2.0", "method": "exit"})
    proc.wait(timeout=10)
    ok(proc.returncode == 0, "shutdown and exit")
    # a client that asks for every file's findings (VS Code's, ISS-129): WKB.lean's, never opened, then usc/published
    proc = subprocess.Popen([sys.executable, __file__], stdin=subprocess.PIPE, stdout=subprocess.PIPE, cwd=U)
    request(1, "initialize", {"processId": None, "rootUri": path_to_uri(U), "capabilities": {}, "initializationOptions": {"publishAll": True}})
    send({"jsonrpc": "2.0", "method": "initialized", "params": {}})
    got, done = {}, None
    while done is None:
        m = recv()
        if m.get("method") == "textDocument/publishDiagnostics":
            got[m["params"]["uri"]] = m["params"]["diagnostics"]
        elif m.get("method") == "usc/published":
            done = m["params"]
    wkb_all = got.get(path_to_uri(wkb), [])
    ok(sum(d["source"] == "USC" for d in wkb_all) >= 5 and done["files"] == len(got),
       f"publishAll: every file's findings unopened ({done['files']} files, WKB.lean {len(wkb_all)}), then usc/published")
    # logic checked as typed (ISS-136): a missing issue and an impossible paper are errors; "didn't I ...?" answered
    draft = U / "bld" / "lsp-draft.md"
    text = "See ISS-999, ISS-143 and P42; M4 + P3 + L1 + C3.\nDidn't I think about tiling windows on the desktop?\n"
    send({"jsonrpc": "2.0", "method": "textDocument/didOpen", "params": {"textDocument": {"uri": path_to_uri(draft), "languageId": "markdown", "version": 1, "text": text}}})
    while (m := recv()).get("method") != "textDocument/publishDiagnostics" or m["params"]["uri"] != path_to_uri(draft):
        pass
    ds = m["params"]["diagnostics"]
    errs = sorted(d["message"].split(":")[0] for d in ds if d["severity"] == 1)
    ok(errs == ["ISS-999", "P42"], f"as typed: the missing issue and the impossible paper are errors, ISS-143 and P3 are not ({errs})")
    ok(any(d["source"] == "USC recall" and d["range"]["start"]["line"] == 1 for d in ds),
       f"didn't I ...? answered in place ({next((d['message'][:70] for d in ds if d['source'] == 'USC recall'), 'nothing')})")
    request(2, "shutdown", {})
    send({"jsonrpc": "2.0", "method": "exit"})
    proc.wait(timeout=10)
    print("usc lsp check: " + ("PASS" if not failed else f"{failed} FAILED"))
    return 1 if failed else 0


if __name__ == "__main__":
    if "--check" in sys.argv:
        raise SystemExit(check())
    Server().run()
