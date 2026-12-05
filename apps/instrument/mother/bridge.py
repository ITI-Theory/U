#!/usr/bin/env python3
"""MOTHER bridge: answer Soma Machine questions from the programme's NotebookLM
notebook, using the author's own NotebookLM login (notebooklm-py, unofficial).

Local use only. Binds to 127.0.0.1 and answers only browser requests from
localhost origins. Never deploy it publicly: it acts with your Google account.

    .venv\\Scripts\\notebooklm login          # once, interactive
    $env:MOTHER_NOTEBOOK_ID = "<notebook id>" # or put it in mother.local.json
    .\\run_bridge.ps1                         # serves http://127.0.0.1:8765

POST /ask {"prompt": "...", "question": "...", "compare": false} -> {"answer": "...", "citations": ["..."]}
     with "compare": true and a baseline notebook (mainstream reference sources):
     also {"baseline": {"answer", "citations"}, "diff": "what [T]-Theory adds"}
GET  /health -> {"ok": true, "notebook": "<id>", "voice": true|false}
POST /speak {"text": "..."} -> audio/wav in the H-AL voice (Piper; optional, private use)
GET  /art/manifest.json, /art/<book>/<n>.jpg -> the author's private art (art_private.py; RICE)
POST /prove {"module", "name"} -> {"output", "code"}: Lean's #check and #print axioms for a tower floor
"""
from __future__ import annotations

import asyncio
import base64
import hashlib
import json
import os
import re
import secrets
import shutil
import socket
import struct
import subprocess
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, unquote, urlparse

from notebooklm import NotebookLMClient
from notebooklm.exceptions import RateLimitError

import nlm_usage
from art_private import ART_DIR

try:
    from winpty import PtyProcess
except ImportError:  # installed only when the local shell is wanted
    PtyProcess = None

# The voices load on the first /speak, not at import: Piper and Kokoro bring onnxruntime, which took 200 of the
# bridge's 220 s to start on 5 Dec (and the rooms check, which starts its own bridge, gave up before it answered).
# Whether one is installed is asked without importing it.
import importlib.util


def _installed(module: str) -> bool:
    try:
        return importlib.util.find_spec(module) is not None
    except (ImportError, ValueError):
        return False

HERE = Path(__file__).resolve().parent
DEFAULT_SHELL_CWD = HERE.parents[2]
PORT = int(os.environ.get("MOTHER_PORT", "8765"))
LOCAL_ORIGIN = re.compile(r"^http://(127\.0\.0\.1|localhost)(:\d+)?$")
SHELL_TOKEN = secrets.token_urlsafe(32)
SHELL_LOCK = threading.Lock()
ACTIVE_SHELLS = 0


PROVE_LOCK = threading.Lock()


def prove_decl(module: str, short: str) -> dict:
    """PROVE on a tower floor (ISS-083): the kernel's answer for a declaration of the programme's
    Lean. Only names in Sherlock's towers export are accepted (never free text); one Lean process
    at a time; a fixed argument list, no shell."""
    towers = DEFAULT_SHELL_CWD / "bld" / "sherlock" / "towers.json"
    if not towers.exists():
        return {"output": "No towers export (make -C sherlock towers).", "code": 1}
    full = None
    for t in json.loads(towers.read_text(encoding="utf-8")).get("towers", []):
        if t.get("module") == module:
            for d in t.get("declarations", []):
                if d["name"] == short or d["name"].endswith("." + short):
                    full = d["name"]
                    break
    if not full or not re.fullmatch(r"[\w.']+", full) or not re.fullmatch(r"[\w.]+", module):
        return {"output": f"{module}.{short} is not in the towers export.", "code": 1}
    lake = shutil.which("lake") or str(Path.home() / ".elan" / "bin" / ("lake.exe" if os.name == "nt" else "lake"))
    if not PROVE_LOCK.acquire(blocking=False):
        return {"output": "Lean is already running; one process at a time.", "code": 1}
    try:
        scratch = DEFAULT_SHELL_CWD / "bld" / "sherlock" / "prove" / "Prove.lean"
        scratch.parent.mkdir(parents=True, exist_ok=True)
        scratch.write_text(f"import {module}\n#check @{full}\n#print axioms {full}\n", encoding="utf-8")
        r = subprocess.run([lake, "env", "lean", str(scratch)], cwd=DEFAULT_SHELL_CWD, capture_output=True,
                           text=True, encoding="utf-8", errors="replace", timeout=900)
        head = f"lake env lean (import {module}; #check @{full}; #print axioms {full})\n"
        return {"output": head + r.stdout + r.stderr, "code": r.returncode}
    except subprocess.TimeoutExpired:
        return {"output": "Lean took longer than 15 minutes; stopped.", "code": 1}
    finally:
        PROVE_LOCK.release()


def local_config() -> dict:
    config = HERE / "mother.local.json"
    return json.loads(config.read_text(encoding="utf-8-sig")) if config.exists() else {}


def shell_enabled() -> bool:
    # Deliberately config-only: the shell must be explicitly opted in locally.
    return local_config().get("shell") is True


def shell_limit() -> int:
    try:
        return max(1, min(8, int(local_config().get("shell_limit", 2))))
    except (TypeError, ValueError):
        return 2


def shell_cwd() -> Path:
    configured = local_config().get("shell_cwd")
    if configured:
        path = Path(configured).expanduser()
        if path.is_dir():
            return path
        print(f"[mother] shell_cwd does not exist; using {DEFAULT_SHELL_CWD}: {path}", flush=True)
    return DEFAULT_SHELL_CWD


def notebook_id() -> str:
    value = os.environ.get("MOTHER_NOTEBOOK_ID") or local_config().get("notebook_id")
    if not value:
        raise SystemExit("Set MOTHER_NOTEBOOK_ID or create mother.local.json with {\"notebook_id\": \"...\"}")
    return value


def hal_id() -> str | None:
    # H-AL ("Hologram Al"): the author's private notebook (MOTHER's sources plus Phase Dot and chats).
    return os.environ.get("MOTHER_HAL_ID") or local_config().get("hal_notebook_id")


DEFAULT_VOICE_MODEL = Path.home() / ".voice-admin" / "models" / "hal9000" / "hal.onnx"
VOICE_LOCK = threading.Lock()
_VOICE = None


def voice_model() -> Path:
    # The HAL 9000 Piper model is private use only; it lives outside the repo.
    configured = os.environ.get("MOTHER_VOICE_MODEL") or local_config().get("voice_model")
    return Path(configured).expanduser() if configured else DEFAULT_VOICE_MODEL


# Kokoro (ISS-111, "choose by ear"): a second engine, Apache-2.0 (Kokoro-82M), so licence-clean
# for a public voice (ISS-082), through kokoro-onnx; the model files live outside the repo in
# ~/.voice-admin/models/kokoro/. local_config "voice_engine": "piper" | "kokoro";
# "kokoro_voice" (default bm_george, a British male voice).
KOKORO_DIR = Path.home() / ".voice-admin" / "models" / "kokoro"
_KOKORO = None


def kokoro_available() -> bool:
    if not _installed("kokoro_onnx"):
        return False
    return (KOKORO_DIR / "kokoro-v1.0.onnx").exists() and (KOKORO_DIR / "voices-v1.0.bin").exists()


def voice_engine() -> str | None:
    want = os.environ.get("MOTHER_VOICE_ENGINE") or local_config().get("voice_engine")
    piper = _installed("piper") and voice_model().exists()
    if want == "kokoro" and kokoro_available():
        return "kokoro"
    if want in (None, "", "piper") and piper:
        return "piper"
    return "kokoro" if kokoro_available() else ("piper" if piper else None)


def voice_available() -> bool:
    return voice_engine() is not None


def synthesize_kokoro(text: str, voice: str | None = None) -> bytes:
    global _KOKORO
    import io
    import re as _re
    import wave
    import numpy as np
    delivery = {**HAL_DELIVERY, **(local_config().get("hal_delivery") or {})}
    voice = voice or local_config().get("kokoro_voice") or "bm_george"
    with VOICE_LOCK:
        if _KOKORO is None:
            from kokoro_onnx import Kokoro
            _KOKORO = Kokoro(str(KOKORO_DIR / "kokoro-v1.0.onnx"), str(KOKORO_DIR / "voices-v1.0.bin"))
        parts, rate = [], 24000
        for sentence in [x for x in _re.split(r"(?<=[.!?])\s+", text.strip()) if x] or [text]:
            samples, rate = _KOKORO.create(sentence, voice=voice, speed=1 / delivery["length_scale"], lang="en-gb" if voice.startswith("b") else "en-us")
            parts += [samples, np.zeros(int(rate * delivery["sentence_pause"]), dtype="float32")]
    pcm = (np.clip(np.concatenate(parts[:-1]), -1, 1) * 32767).astype("<i2").tobytes()
    buffer = io.BytesIO()
    with wave.open(buffer, "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(rate)
        wav.writeframes(pcm)
    return buffer.getvalue()


# The H-AL-ifier's delivery (ISS-054, ISS-065 D5): any stock Piper voice made H-AL by
# rules, not by imitation. Slower (length_scale above 1), an even contour (less phoneme-
# duration noise), and a pause after each sentence. local_config "hal_delivery" overrides.
HAL_DELIVERY = {"length_scale": 1.15, "noise_scale": 0.55, "noise_w_scale": 0.5, "sentence_pause": 0.45}


def synthesize(text: str) -> bytes:
    if voice_engine() == "kokoro":
        return synthesize_kokoro(text)
    return synthesize_piper(text)


def synthesize_piper(text: str) -> bytes:
    global _VOICE
    import io
    import re as _re
    import wave
    delivery = {**HAL_DELIVERY, **(local_config().get("hal_delivery") or {})}
    with VOICE_LOCK:
        if _VOICE is None:
            from piper import PiperVoice
            _VOICE = PiperVoice.load(str(voice_model()))
        try:
            from piper.config import SynthesisConfig
            config = SynthesisConfig(length_scale=delivery["length_scale"], noise_scale=delivery["noise_scale"],
                                     noise_w_scale=delivery["noise_w_scale"])
        except Exception:  # an older piper: its defaults
            config = None
        sentences = [s for s in _re.split(r"(?<=[.!?])\s+", text.strip()) if s] or [text]
        frames, params = [], None
        for sentence in sentences:
            part = io.BytesIO()
            with wave.open(part, "wb") as wav:
                _VOICE.synthesize_wav(sentence, wav, syn_config=config)
            part.seek(0)
            with wave.open(part, "rb") as wav:
                params = wav.getparams()
                frames.append(wav.readframes(wav.getnframes()))
                frames.append(b"\x00" * int(params.framerate * delivery["sentence_pause"]) * params.sampwidth * params.nchannels)
        buffer = io.BytesIO()
        with wave.open(buffer, "wb") as wav:
            wav.setparams(params)
            wav.writeframes(b"".join(frames[:-1]))
    return buffer.getvalue()


def baseline_id() -> str | None:
    # Optional reference notebook of mainstream sources (the lens-off answer).
    return os.environ.get("MOTHER_BASELINE_ID") or local_config().get("baseline_notebook_id")


DIFF_PROMPT = """Compare two answers to the same question. Answer A is grounded in mainstream reference sources; Answer B is grounded in the [T]-Theory research programme.
Question: {question}

Answer A (mainstream):
{baseline}

Answer B ([T]-Theory):
{answer}

Reply concisely in three short sections: 1. ADDS: what B adds that A does not contain. 2. CHANGES OR CONTRADICTS: where B reframes or departs from mainstream science. 3. STATUS: for each addition, whether it is established science, a mathematical result within the programme, or the programme's interpretation or open hypothesis. Do not repeat the answers and do not offer follow-up questions."""


KEEPALIVE_SECONDS = 20 * 60


def notebooklm_cli() -> str:
    folder = Path(os.sys.executable).parent
    for name in ("notebooklm.exe", "notebooklm"):
        if (folder / name).exists():
            return str(folder / name)
    return "notebooklm"


def refresh_auth(quiet: bool = False) -> bool:
    """Renew the NotebookLM session without a login window: rotate the stored cookies;
    if that fails, read them again from the signed-in Chrome."""
    for extra in ([], ["--browser-cookies", "chrome"]):
        result = subprocess.run([notebooklm_cli(), "auth", "refresh", "--verify", *extra], capture_output=True, text=True, timeout=120)
        if result.returncode == 0:
            if not quiet:
                print(f"[mother] NotebookLM session renewed{' from Chrome' if extra else ''}", flush=True)
            return True
    print("[mother] could not renew the NotebookLM session: run `notebooklm login`", flush=True)
    return False


def auth_expired(error: Exception) -> bool:
    text = f"{type(error).__name__} {error}"
    return any(mark in text for mark in ("CSRF", "Authentication", "auth", "login", "401", "403"))



# OBS as the video desk (ISS-117): the app flips OBS's scene through here, so the password OBS
# generated stays in OBS's own settings (read at each call, never sent to the browser).
def obs_scene(scene: str = "") -> dict:
    import obsws_python as obs
    cfg = json.loads((Path(os.environ["APPDATA"]) / "obs-studio" / "plugin_config" / "obs-websocket" / "config.json").read_text(encoding="utf-8"))
    if not cfg.get("server_enabled"):
        return {"error": "OBS's websocket is off (make obs-soma switches it on)"}
    try:
        c = obs.ReqClient(host="localhost", port=cfg.get("server_port", 4455), password=cfg.get("server_password", ""), timeout=5)
    except (ConnectionRefusedError, OSError):
        return {"error": "OBS is not running (start it, Scene Collection: Soma)"}
    scenes = [s["sceneName"] for s in reversed(c.get_scene_list().scenes)]
    if scene:
        match = next((s for s in scenes if s.lower() == scene.lower()), None) or next((s for s in scenes if s.lower().startswith(scene.lower())), None)
        if not match:
            return {"error": f"no scene {scene}", "scenes": scenes}
        c.set_current_program_scene(match)
        scene = match
    return {"scene": scene or c.get_current_program_scene().scene_name, "scenes": scenes, "collection": c.get_scene_collection_list().current_scene_collection_name}

class Bridge:
    """One event loop and one NotebookLM client shared by all requests."""

    def __init__(self, notebook: str, baseline: str | None = None, hal: str | None = None) -> None:
        self.notebook = notebook
        self.baseline = baseline
        self.hal = hal
        self.conversations: dict[str, str] = {}
        self.loop = asyncio.new_event_loop()
        threading.Thread(target=self.loop.run_forever, daemon=True).start()
        self.client = None
        self.titles: dict[str, str] = {}
        self.conversation: str | None = None

    async def _ensure(self) -> None:
        if self.client is None:
            try:
                self.client = await NotebookLMClient.from_storage().__aenter__()
            except Exception as error:
                if not auth_expired(error) or not await asyncio.to_thread(refresh_auth):
                    raise
                self.client = await NotebookLMClient.from_storage().__aenter__()
            for notebook in filter(None, (self.notebook, self.baseline, self.hal)):
                for source in await self.client.sources.list(notebook):
                    self.titles[source.id] = getattr(source, "title", None) or source.id

    async def _chat(self, notebook: str, prompt: str, conversation: str | None):
        # NotebookLM's internal API is occasionally flaky under load: retry once in a fresh conversation.
        try:
            return await self.client.chat.ask(notebook, prompt, conversation_id=conversation)
        except RateLimitError:
            raise
        except Exception as error:
            print(f"[mother] retrying after {type(error).__name__}", flush=True)
            if auth_expired(error) and await asyncio.to_thread(refresh_auth):
                self.client = None
                await self._ensure()
            await asyncio.sleep(3)
            return await self.client.chat.ask(notebook, prompt)

    def _cited(self, result) -> list[str]:
        seen: list[str] = []
        for reference in result.references:
            title = self.titles.get(reference.source_id, reference.source_id)
            if title not in seen:
                seen.append(title)
        return seen

    async def _ask(self, prompt: str, question: str, compare: bool, persona: str = "mother") -> dict:
        await self._ensure()
        notebook = self.hal if persona == "hal" else self.notebook
        if not notebook:
            raise ValueError("no H-AL notebook configured (hal_notebook_id)")
        if not (compare and self.baseline):
            result = await self._chat(notebook, prompt, self.conversations.get(notebook))
            self.conversations[notebook] = result.conversation_id
            return {"answer": result.answer, "citations": self._cited(result)}
        # Lens off (mainstream reference notebook) and lens on in parallel, then the difference.
        result, baseline = await asyncio.gather(
            self._chat(notebook, prompt, self.conversations.get(notebook)),
            self._chat(self.baseline, question, self.conversations.get(self.baseline)),
        )
        self.conversations[notebook] = result.conversation_id
        self.conversations[self.baseline] = baseline.conversation_id
        diff = await self._chat(
            self.baseline, DIFF_PROMPT.format(question=question, baseline=baseline.answer, answer=result.answer), None
        )
        return {
            "answer": result.answer,
            "citations": self._cited(result),
            "baseline": {"answer": baseline.answer, "citations": self._cited(baseline)},
            "diff": diff.answer,
        }

    def ask(self, prompt: str, question: str = "", compare: bool = False, persona: str = "mother") -> dict:
        coroutine = self._ask(prompt, question or prompt, compare, persona)
        return asyncio.run_coroutine_threadsafe(coroutine, self.loop).result(timeout=300)

    # Fuel: the knowledge banks (notebooks) H-AL can answer from, named in the private
    # config as "hal_notebooks": {"HAL": "<id>", "HAL-UAT": "<id>"}.
    def hal_notebooks(self) -> dict[str, str]:
        named = dict(local_config().get("hal_notebooks") or {})
        if self.hal and self.hal not in named.values():
            named["H-AL"] = self.hal
        return named

    async def _fuel(self) -> dict:
        await self._ensure()
        banks = []
        rows = [("MOTHER", self.notebook, "mother")] + [(name, notebook, "hal") for name, notebook in self.hal_notebooks().items()]
        if self.baseline:
            rows.append(("BASELINE", self.baseline, "baseline"))
        for name, notebook, role in rows:
            try:
                sources = await self.client.sources.list(notebook)
                titles = [getattr(source, "title", None) or source.id for source in sources]
            except Exception as error:  # one unreadable notebook must not hide the others
                titles, name = [], f"{name} (unreadable: {type(error).__name__})"
            banks.append({"name": name, "role": role, "active": role != "hal" or notebook == self.hal, "count": len(titles), "titles": sorted(titles)})
        return {"banks": banks}

    def fuel(self) -> dict:
        return asyncio.run_coroutine_threadsafe(self._fuel(), self.loop).result(timeout=120)

    def set_hal(self, name: str) -> dict:
        notebook = self.hal_notebooks().get(name)
        if not notebook:
            raise ValueError(f"unknown H-AL notebook {name!r}")
        self.hal = notebook
        self.conversations.pop(notebook, None)

        async def titles() -> None:
            await self._ensure()
            for source in await self.client.sources.list(notebook):
                self.titles[source.id] = getattr(source, "title", None) or source.id

        asyncio.run_coroutine_threadsafe(titles(), self.loop).result(timeout=120)
        print(f"[mother] H-AL now answers from {name}", flush=True)
        return {"ok": True, "hal": name}


def _which(command: str) -> str | None:
    path = shutil.which(command)
    if path:
        return path
    try:
        result = subprocess.run(["where.exe", command], capture_output=True, text=True, timeout=2, check=False)
    except (OSError, subprocess.SubprocessError):
        return None
    return result.stdout.splitlines()[0].strip() if result.returncode == 0 and result.stdout.strip() else None


def git_bash_path() -> str | None:
    configured = local_config().get("bash_path")
    candidates = [
        configured,
        Path(os.environ.get("ProgramFiles", r"C:\Program Files")) / "Git" / "bin" / "bash.exe",
        Path(os.environ.get("ProgramFiles", r"C:\Program Files")) / "Git" / "usr" / "bin" / "bash.exe",
        _which("bash.exe"),
    ]
    for candidate in filter(None, candidates):
        path = Path(candidate)
        if path.exists():
            return str(path)
    return None


def shell_profiles() -> dict[str, dict]:
    bash = git_bash_path()
    nvim = _which("nvim.exe") or _which("nvim")
    python = HERE / ".venv" / "Scripts" / "python.exe"
    return {
        "bash": {
            "label": "Git Bash",
            "enabled": bool(bash),
            "hint": "" if bash else r"Install Git for Windows so C:\Program Files\Git\bin\bash.exe exists.",
            "argv": [bash, "--login", "-i"] if bash else None,
        },
        "nvim": {
            "label": "Neovim",
            "enabled": bool(nvim),
            "hint": "" if nvim else "install Neovim, e.g. scoop install neovim",
            # the editor's home (ISS-129): usc.nvim on the path whatever the user's config, the models one key away
            "argv": [nvim, "--cmd", "set runtimepath^=" + (DEFAULT_SHELL_CWD / "apps" / "nvim").as_posix(),
                     "-c", "lua require('usc').home()"] if nvim else None,
        },
        "side": {
            "label": "Neovim: the River Film, prose beside its Lean",
            "enabled": bool(nvim),
            "hint": "" if nvim else "install Neovim, e.g. scoop install neovim",
            # a document beside its Lean, linked (ISS-156): the prose left, the facts right, each cursor moving the other
            "argv": [nvim, "--cmd", "set runtimepath^=" + (DEFAULT_SHELL_CWD / "apps" / "nvim").as_posix(),
                     "-c", "UscSide"] if nvim else None,
        },
        "python": {
            "label": "Python (mother venv)",
            "enabled": python.exists(),
            "hint": "" if python.exists() else r"Create apps\instrument\mother\.venv first.",
            "argv": [str(python), "-i"] if python.exists() else None,
        },
    }


# ASK SHERLOCK, LIVE (ISS-155): the full lexicon sherlock/Tools/Lexicon.lean wrote (`make -C sherlock anymap`):
# NextKB's words for every class of the Any map, not only the ones the app's small file holds. Read, not computed here.
WORDS_FILE = DEFAULT_SHELL_CWD / "bld" / "sherlock" / "words.json"
_words: dict = {"mtime": None, "data": None}


def sherlock_words(phrases: list[str]) -> dict:
    if not WORDS_FILE.exists():
        return {"error": "no lexicon yet: make -C sherlock anymap (it runs lake exe lexicon)"}
    mtime = WORDS_FILE.stat().st_mtime
    if _words["mtime"] != mtime:
        _words["data"], _words["mtime"] = json.loads(WORDS_FILE.read_text(encoding="utf-8")), mtime
    data = _words["data"]
    found = {}
    for phrase in phrases[:24]:
        classes = data["words"].get(phrase.lower().strip())
        if classes:
            found[phrase] = [{"class": c, **data["classes"].get(c, {})} for c in classes[:3]]
    return {"source": data.get("source", ""), "found": found}


def chat_thread(chat: str, thread: str) -> dict:
    """One thread of a chat, as its affidavit gives it (ISS-149: "drill down on the node ... and end up with chat .md
    locations in a panel"): the prompts it names, with their number, time and line in the chat file, read from Me
    (private: served to this machine only). A personal chat or thread is not shown."""
    import sys
    sherlock_dir = str(DEFAULT_SHELL_CWD / "sherlock")
    if sherlock_dir not in sys.path:
        sys.path.insert(0, sherlock_dir)
    import chats as C
    import yaml
    if not re.fullmatch(r"\d{8}_\d+", chat or "") or not re.fullmatch(r"[\w.-]+", thread or ""):
        return {"error": "a chat stamp (20261127_033130) and a thread id"}
    affs = [a for a in C.all_affs() if a.stem.startswith(chat)]
    if not affs:
        return {"error": f"no affidavit for the chat {chat} (Me/chats/affidavits)"}
    aff = yaml.safe_load(affs[0].read_text(encoding="utf-8")) or {}
    t = next((x for x in aff.get("threads") or [] if x.get("id") == thread), None)
    if not t:
        return {"error": f"the chat {chat} has no thread {thread}"}
    if "Personal" in (aff.get("concepts") or []) + (t.get("concepts") or []):
        return {"error": "a personal thread: not shown"}
    path = C.chat_for(affs[0])
    want = set(t.get("prompts") or [])
    prompts = [{"index": q["index"], "time": q["time"], "line": q["line"], "text": q["text"][:1200]}
               for q in C.parse(path)["prompts"] if q["index"] in want] if path.exists() else []
    return {"chat": path.name, "file": str(path.relative_to(C.ME.parent)).replace("\\", "/"), "topic": t.get("topic", ""),
            "status": t.get("status", ""), "disposition": t.get("disposition", ""), "ref": t.get("ref", ""), "prompts": prompts}


def shell_status(include_token: bool = False) -> dict:
    profiles = shell_profiles()
    return {
        "enabled": shell_enabled(),
        "available": PtyProcess is not None,
        "token": SHELL_TOKEN if shell_enabled() and include_token else None,
        "active": ACTIVE_SHELLS,
        "limit": shell_limit(),
        "profiles": {name: {k: v for k, v in profile.items() if k != "argv"} for name, profile in profiles.items()},
    }


def _recv_exact(sock: socket.socket, length: int) -> bytes:
    chunks = []
    remaining = length
    while remaining:
        chunk = sock.recv(remaining)
        if not chunk:
            raise ConnectionAbortedError("socket closed")
        chunks.append(chunk)
        remaining -= len(chunk)
    return b"".join(chunks)


def _ws_accept(key: str) -> str:
    value = (key + "258EAFA5-E914-47DA-95CA-C5AB0DC85B11").encode("ascii")
    return base64.b64encode(hashlib.sha1(value).digest()).decode("ascii")


def _ws_send(sock: socket.socket, data: str, lock: threading.Lock) -> None:
    payload = data.encode("utf-8", errors="replace")
    if len(payload) < 126:
        header = struct.pack("!BB", 0x81, len(payload))
    elif len(payload) < 65536:
        header = struct.pack("!BBH", 0x81, 126, len(payload))
    else:
        header = struct.pack("!BBQ", 0x81, 127, len(payload))
    with lock:
        sock.sendall(header + payload)


def _ws_close(sock: socket.socket, lock: threading.Lock) -> None:
    with lock:
        try:
            sock.sendall(b"\x88\x00")
        except OSError:
            pass


def _ws_recv(sock: socket.socket) -> tuple[int, bytes]:
    first, second = _recv_exact(sock, 2)
    opcode = first & 0x0F
    masked = bool(second & 0x80)
    length = second & 0x7F
    if length == 126:
        length = struct.unpack("!H", _recv_exact(sock, 2))[0]
    elif length == 127:
        length = struct.unpack("!Q", _recv_exact(sock, 8))[0]
    mask = _recv_exact(sock, 4) if masked else b""
    payload = _recv_exact(sock, length) if length else b""
    if masked:
        payload = bytes(byte ^ mask[index % 4] for index, byte in enumerate(payload))
    return opcode, payload



# Live's clock (ISS-112 one clock, ISS-117 the cut on the beat): the bridge holds the line to Ableton Live
# (AbletonOSC: Live listens on UDP 11000 and answers on 11001, one listener at a time), listens to Live's
# beat, tempo, transport and metre, and streams each beat to the app (GET /live/clock, server-sent events;
# GET /live/state for a snapshot). Started on the first request; nothing runs while no page asks.
class LiveLink:
    def __init__(self) -> None:
        self.lock = threading.Condition()
        self.state = {"beat": None, "position": None, "tempo": None, "playing": None, "numerator": 4, "n": 0, "at": None}
        self.started = False
        self.error: str | None = None

    def start(self) -> bool:
        with self.lock:
            if self.started:
                return self.error is None
            self.started = True
        try:
            from pythonosc.dispatcher import Dispatcher
            from pythonosc.osc_server import ThreadingOSCUDPServer
            from pythonosc.udp_client import SimpleUDPClient
            d = Dispatcher()
            d.map("/live/song/get/current_song_time", self._song_time)
            for key, addr in (("tempo", "tempo"), ("playing", "is_playing"), ("numerator", "signature_numerator")):
                d.map(f"/live/song/get/{addr}", self._setter(key))
            self.server = ThreadingOSCUDPServer(("127.0.0.1", 11001), d)
            threading.Thread(target=self.server.serve_forever, daemon=True).start()
            self.client = SimpleUDPClient("127.0.0.1", 11000)
            threading.Thread(target=self._poll, daemon=True).start()
        except (ImportError, OSError) as error:
            self.error = f"Live's line not opened: {error} (another program may hold UDP 11001)"
        return self.error is None

    def _poll(self) -> None:
        # the song position 20 times a second (AbletonOSC's own beat listener sends only the first beat here);
        # tempo, transport and metre once a second
        k = 0
        while True:
            self.client.send_message("/live/song/get/current_song_time", [])
            if k % 20 == 0:
                for addr in ("tempo", "is_playing", "signature_numerator"):
                    self.client.send_message(f"/live/song/get/{addr}", [])
            k += 1
            time.sleep(0.05)

    def _setter(self, key: str):
        def handler(_addr, *args) -> None:
            with self.lock:
                self.state[key] = args[0] if args else None
                self.lock.notify_all()
        return handler

    def _song_time(self, _addr, *args) -> None:
        if not args:
            return
        beat = int(args[0])
        with self.lock:
            self.state["position"] = float(args[0])
            if beat != self.state["beat"]:
                self.state.update(beat=beat, at=time.time(), n=self.state["n"] + 1)
                self.lock.notify_all()

    def snapshot(self) -> dict:
        with self.lock:
            return {**self.state, "error": self.error}

    def pause(self) -> bool:
        """Free Live's reply port for another program (the deck's loader); resume() takes it back."""
        if not self.started or self.error:
            return False
        self.server.shutdown()
        self.server.server_close()
        self.started = False
        return True

    def send(self, address: str, *args) -> None:
        from pythonosc.udp_client import SimpleUDPClient
        (self.client if self.started and not self.error else SimpleUDPClient("127.0.0.1", 11000)).send_message(address, list(args))


LIVE = LiveLink()

# The remix deck (ISS-118): the author's private deck (Me/music/deck.py) behind the app's drop-downs. The
# bridge only runs it: list the pack's options, set a pick (the clips rebuilt and loaded into Live), fire a
# level (a scene). Where the deck lives: local_config "music_dir", else ../Me/music beside the repositories.
DECK_SCENE = 10


def music_dir() -> Path:
    configured = local_config().get("music_dir")
    return Path(configured) if configured else Path(__file__).resolve().parents[5] / "Me" / "music"


def deck(cmd: str, slot: str = "", option: str = "", level: int = 0) -> dict:
    d = music_dir()
    if not (d / "deck.py").exists():
        return {"error": f"no deck at {d} (the music is private: Me/music)"}
    py = shutil.which("python") or "python"
    if cmd == "list":
        r = subprocess.run([py, "-c", "import json, deck; print(json.dumps({'options': deck.options(), 'selection': deck.selection(), "
                            "'slots': deck.SLOTS, 'levels': list(deck.LEVELS)}))"], cwd=d, capture_output=True, text=True, timeout=120)
        return json.loads(r.stdout) if r.returncode == 0 else {"error": r.stderr.strip()[-400:]}
    if cmd == "set":
        r = subprocess.run([py, "deck.py", "set", slot, option], cwd=d, capture_output=True, text=True, timeout=600)
        if r.returncode:
            return {"error": (r.stderr or r.stdout).strip()[-400:]}
        resumed = LIVE.pause()
        try:
            r2 = subprocess.run([py, "deck.py", "load", "--scene", str(DECK_SCENE)], cwd=d, capture_output=True, text=True, timeout=600)
        finally:
            if resumed:
                LIVE.start()
        return {"set": f"{slot} = {option}", "live": (r2.stdout or r2.stderr).strip()[-300:]}
    if cmd == "level":
        LIVE.send("/live/scene/fire", DECK_SCENE - 1 + int(level))
        return {"level": int(level)}
    return {"error": f"unknown deck command {cmd}"}


# The rooms (ISS-122): what exists on the author's machine, for the Music Room and the Cinema. A room shows; it
# makes nothing (music is made in Ableton Live, ISS-120; films by the compiler). Local origins only; a file is
# served only from inside its own folder.
AUDIO = {".wav": "audio/wav", ".flac": "audio/flac", ".mp3": "audio/mpeg", ".aif": "audio/aiff", ".aiff": "audio/aiff"}
VIDEO = {".mp4": "video/mp4", ".mkv": "video/x-matroska", ".mov": "video/quicktime", ".webm": "video/webm"}
FILM_DIR = Path(__file__).resolve().parents[3] / "bld" / "film"


def live_dir() -> Path:
    configured = local_config().get("live_dir")
    return Path(configured) if configured else Path.home() / "OneDrive" / "prj" / "Music" / "Soma"


def recordings_dir() -> Path:
    configured = local_config().get("recordings_dir")
    return Path(configured) if configured else Path.home() / "Videos" / "Soma"


def _files(root: Path, kinds, pattern: str = "**/*") -> list[dict]:
    if not root.is_dir():
        return []
    out = []
    for p in sorted(root.glob(pattern)):
        if p.is_file() and p.suffix.lower() in kinds:
            st = p.stat()
            out.append({"name": p.relative_to(root).as_posix(), "bytes": st.st_size, "modified": int(st.st_mtime)})
    return out


def music_room() -> dict:
    """The Music Room's private side: the latest printed suite (its movements, its pages and costs), Live's
    bounces (Me/music/bounces) and the Live sets."""
    d = music_dir()
    if not d.is_dir():
        return {"error": f"no music at {d} (the music is private: Me/music)"}
    out: dict = {"suite": None, "print": None, "bounces": _files(d / "bounces", AUDIO), "live_sets": _files(live_dir(), {".als"}, "*.als")}
    takes = sorted((d / "bld" / "print").glob("*-suite*/movements.json"), key=lambda p: p.stat().st_mtime)
    if takes:
        mv = json.loads(takes[-1].read_text(encoding="utf-8"))
        out["suite"] = {"take": mv.get("take"), "title": mv.get("title"),
                        "movements": [{k: m.get(k) for k in ("title", "part", "phases", "minutes", "bars")} for m in mv.get("movements", [])]}
        pr = takes[-1].parent / "PRINT.md"
        if pr.exists():
            text = pr.read_text(encoding="utf-8")
            conductor = re.search(r"\| \*\*The set\*\* \| (\d+) \| \*\*(\d+)\*\*", text)
            parts = re.search(r"(\d+) parts, (\d+) pages in all, about \*\*(\d+)\*\*", text)
            currency = re.search(r"\(([A-Z]{3});", text)
            out["print"] = {"conductor_pages": int(conductor.group(1)) if conductor else None, "conductor_cost": int(conductor.group(2)) if conductor else None,
                            "parts": int(parts.group(1)) if parts else None, "parts_pages": int(parts.group(2)) if parts else None,
                            "parts_cost": int(parts.group(3)) if parts else None, "currency": currency.group(1) if currency else ""}
    return out


def console_index() -> dict:
    """The console's private side (ISS-120): the author's plugins by section, from their NKS presets
    (Me/music/console/index.json: lib/audio/console_index.py, `make console-index` on the audio branch)."""
    p = music_dir() / "console" / "index.json"
    if not p.exists():
        return {"error": f"no console index at {p} (make console-index: the plugins are private, Me/music/console)"}
    doc = json.loads(p.read_text(encoding="utf-8"))
    return {"plugins": doc.get("plugins") or {}, "modified": int(p.stat().st_mtime)}


def cinema_room() -> dict:
    """The Cinema's private side: the compiled films (U/bld/film) and the recordings (OBS, Videos/Soma)."""
    films = []
    for p in sorted(FILM_DIR.glob("*.timeline.json")) if FILM_DIR.is_dir() else []:
        try:
            doc = json.loads(p.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        if doc.get("schema") == "soma-film-timeline/1":
            films.append({"name": p.name, "tour": doc.get("tour"), "score": doc.get("score"), "viewer": doc.get("viewer"),
                          "minutes": doc.get("minutes"), "places": len(doc.get("places") or []), "jumps": len(doc.get("transitions") or [])})
    return {"films": films, "recordings": _files(recordings_dir(), VIDEO)}


# The Writers' Room (ISS-123): four authors by four reader levels; sherlock/writers.py does the work (the scores,
# the differences, a pick, writing the picks into the target); the room shows it. The passages are private
# (Me/writers: H-AL's versions draw on the author's chats).
def writers_dir() -> Path:
    configured = local_config().get("writers_dir")
    return Path(configured) if configured else Path(__file__).resolve().parents[5] / "Me" / "writers"


def _writers(*args: str) -> subprocess.CompletedProcess:
    py = shutil.which("python") or "python"
    tool = Path(__file__).resolve().parents[3] / "sherlock" / "writers.py"
    return subprocess.run([py, str(tool), *args, "--dir", str(writers_dir())], capture_output=True, text=True, encoding="utf-8", timeout=300)


def writers_room() -> dict:
    d = writers_dir()
    if not d.is_dir():
        return {"error": f"no passages at {d} (the passages are private: Me/writers)"}
    r = _writers("report")
    if r.returncode:
        return {"error": (r.stderr or r.stdout).strip()[-400:]}
    out = []
    for rep in sorted(d.glob("*/report.json")):
        out.append(json.loads(rep.read_text(encoding="utf-8")))
    return {"passages": out}


def writers_act(cmd: str, pid: str, level: str = "", author: str = "") -> dict:
    if not re.fullmatch(r"[a-z0-9-]+", pid or "") or (cmd == "pick" and not (re.fullmatch(r"[a-z]+", level) and re.fullmatch(r"[a-z]+", author))):
        return {"error": "a passage id, and for a pick a level and an author"}
    r = _writers("pick", pid, level, author) if cmd == "pick" else _writers("apply", pid) if cmd == "apply" else None
    if r is None:
        return {"error": f"unknown command {cmd}"}
    return {"ok": r.returncode == 0, "said": (r.stdout or r.stderr).strip()[-400:]}


# THE TABLET DECK (deck.html; the neovim-rice chat's glass cockpit on a tablet, ISS-144): the decks U.Dot/streamdeck
# writes (decks.json: every key's face and what it sends, in Neovim's notation), and a key sent into the running
# usc-vim through Neovim's own remote channel (it listens on a fixed pipe). Only a key on a deck can be sent.
def keys_layout_path() -> Path:
    return Path(local_config().get("deck_layout") or HERE.parents[2].parent / "U.Dot" / "streamdeck" / "build" / "decks.json")


def keys_layout() -> dict:
    path = keys_layout_path()
    if not path.exists():
        return {"ok": False, "error": f"no decks yet: run python U.Dot/streamdeck/usc_vim_decks.py ({path})"}
    return {"ok": True, **json.loads(path.read_text(encoding="utf-8"))}


def nvim_server() -> str:
    return str(local_config().get("nvim_server") or (r"\\.\pipe\usc-vim" if os.name == "nt" else os.path.expandvars("$XDG_RUNTIME_DIR/usc-vim.sock")))


def keys_send(deck_id: str, at: str) -> dict:
    layout = keys_layout()
    if not layout.get("ok"):
        return layout
    deck = next((d for d in layout["decks"] if d["id"] == deck_id), None)
    key = next((k for k in (deck or {}).get("keys", []) if k["at"] == at), None)
    if key is None:
        return {"ok": False, "error": f"no key {at} on deck {deck_id}"}
    nvim = shutil.which("nvim")
    if not nvim:
        return {"ok": False, "error": "nvim is not on the PATH"}
    r = subprocess.run([nvim, "--server", nvim_server(), "--remote-send", key["send"]], capture_output=True, text=True, timeout=6)
    if r.returncode:
        return {"ok": False, "error": "usc-vim is not running, or not listening (start it with HAL usc)", "detail": (r.stderr or r.stdout).strip()[-200:]}
    return {"ok": True, "sent": key["label"].replace("\n", " ")}


# THE BOARD (board.html and usc-vim's :UscBoard, ISS-144): the kanban of the issues (sherlock/kanban.py does the work),
# and the card in focus, shared: a click on the board opens the issue in usc-vim (through its pipe, as the keys go), a
# move in usc-vim lights the card on the board (usc-vim posts it here; the board polls).
BOARD_FOCUS = {"iid": "", "from": "", "n": 0}
BOARD_COLUMNS = ("next", "doing", "hold", "uat", "backlog")


def _kanban(*args: str) -> subprocess.CompletedProcess:
    py = shutil.which("python") or "python"
    tool = Path(__file__).resolve().parents[3] / "sherlock" / "kanban.py"
    return subprocess.run([py, str(tool), *args], capture_output=True, text=True, encoding="utf-8", timeout=60,
                          env={**os.environ, "PYTHONIOENCODING": "utf-8"})


def board_get() -> dict:
    r = _kanban()
    if r.returncode:
        return {"error": (r.stderr or r.stdout).strip()[-400:]}
    return {**json.loads(r.stdout), "focus": BOARD_FOCUS}


def board_thoughts() -> dict:
    r = _kanban("thoughts")
    return json.loads(r.stdout) if r.returncode == 0 else {"error": (r.stderr or r.stdout).strip()[-400:]}


def board_said(stamp: str, thread: str) -> dict:
    if not (re.fullmatch(r"\d{8}_\d{2,6}", stamp or "") and re.fullmatch(r"[\w.-]{1,80}", thread or "")):
        return {"ok": False, "error": "a chat's stamp and a thread id"}
    r = _kanban("said", stamp, thread)
    try:
        return json.loads(r.stdout)
    except ValueError:
        return {"ok": False, "error": (r.stderr or r.stdout).strip()[-400:]}


def board_move(iid: str, column: str, note: str = "") -> dict:
    if not re.fullmatch(r"ISS-\d{1,4}", iid or "") or column not in BOARD_COLUMNS or len(note) > 200:
        return {"ok": False, "error": "an issue (ISS-NNN) and a column: " + ", ".join(BOARD_COLUMNS)}
    r = _kanban("move", iid, column, *([note] if note else []))
    try:
        return json.loads(r.stdout)
    except ValueError:
        return {"ok": False, "error": (r.stderr or r.stdout).strip()[-400:]}


def board_focus(iid: str, source: str) -> dict:
    if not re.fullmatch(r"ISS-\d{1,4}", iid or "") or source not in ("board", "nvim"):
        return {"ok": False, "error": "an issue (ISS-NNN) and where it came from (board, nvim)"}
    if BOARD_FOCUS["iid"] == iid and BOARD_FOCUS["from"] == source:
        return {"ok": True, **BOARD_FOCUS}
    BOARD_FOCUS.update(iid=iid, n=BOARD_FOCUS["n"] + 1, **{"from": source})
    if source == "nvim":
        return {"ok": True, **BOARD_FOCUS}
    nvim = shutil.which("nvim")
    if not nvim:
        return {"ok": True, **BOARD_FOCUS, "nvim": "nvim is not on the PATH"}
    r = subprocess.run([nvim, "--server", nvim_server(), "--remote-expr", f"luaeval(\"require('usc.board').focus(_A)\", '{iid}')"],
                       capture_output=True, text=True, timeout=6)
    return {"ok": True, **BOARD_FOCUS, "nvim": "opened" if r.returncode == 0 else "usc-vim is not running (HAL usc)"}


class Handler(BaseHTTPRequestHandler):
    bridge: Bridge

    def _origin_ok(self) -> bool:
        origin = self.headers.get("Origin", "")
        return not origin or bool(LOCAL_ORIGIN.match(origin))

    def _cors(self) -> None:
        origin = self.headers.get("Origin", "")
        if origin and LOCAL_ORIGIN.match(origin):
            self.send_header("Access-Control-Allow-Origin", origin)
            self.send_header("Vary", "Origin")
        self.send_header("Access-Control-Allow-Methods", "POST, GET, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")

    def _json(self, status: int, payload: dict) -> None:
        if not self._origin_ok():
            status, payload = 403, {"error": "local origins only"}
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self._cors()
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _live_clock(self) -> None:
        """Server-sent events: one message per beat of Live's clock, a comment every few seconds between."""
        if not self._origin_ok():
            self._json(403, {"error": "local origins only"})
            return
        if not LIVE.start():
            self._json(503, LIVE.snapshot())
            return
        self.send_response(200)
        self._cors()
        self.send_header("Content-Type", "text/event-stream")
        self.send_header("Cache-Control", "no-cache")
        self.end_headers()
        seen = -1
        try:
            while True:
                with LIVE.lock:
                    LIVE.lock.wait(timeout=5)
                    state = dict(LIVE.state)
                if state["n"] != seen:
                    seen = state["n"]
                    self.wfile.write(f"data: {json.dumps(state)}\n\n".encode("utf-8"))
                else:
                    self.wfile.write(b": waiting\n\n")
                self.wfile.flush()
        except (BrokenPipeError, ConnectionAbortedError, ConnectionResetError):
            pass

    def do_OPTIONS(self) -> None:  # noqa: N802
        self.send_response(204)
        self._cors()
        self.end_headers()

    def do_GET(self) -> None:  # noqa: N802
        if self.path == "/live/state":
            LIVE.start()
            self._json(200, LIVE.snapshot())
            return
        if self.path == "/live/clock":
            self._live_clock()
            return
        if urlparse(self.path).path == "/shell":
            self._shell_ws()
            return
        if urlparse(self.path).path.startswith("/art/"):
            self._art(unquote(urlparse(self.path).path[len("/art/"):]))
            return
        route = urlparse(self.path).path
        if route == "/chats/thread":
            if not self._origin_ok():
                self._json(403, {"error": "local origins only"})
                return
            q = parse_qs(urlparse(self.path).query)
            self._json(200, chat_thread(q.get("chat", [""])[0], q.get("thread", [""])[0]))
            return
        if route == "/sherlock/words":
            if not self._origin_ok():
                self._json(403, {"error": "local origins only"})
                return
            self._json(200, sherlock_words(parse_qs(urlparse(self.path).query).get("w", [])))
            return
        if route in ("/music/room", "/cinema/room", "/writers/room", "/music/console"):
            if not self._origin_ok():
                self._json(403, {"error": "local origins only"})
                return
            try:
                self._json(200, music_room() if route == "/music/room" else console_index() if route == "/music/console"
                           else cinema_room() if route == "/cinema/room" else writers_room())
            except Exception as error:
                self._json(500, {"error": f"{type(error).__name__}: {error}"})
            return
        if route.startswith("/music/bounce/"):
            self._serve(music_dir() / "bounces", unquote(route[len("/music/bounce/"):]), AUDIO)
            return
        if route.startswith("/cinema/film/"):
            self._serve(FILM_DIR, unquote(route[len("/cinema/film/"):]), {".json": "application/json", ".wav": "audio/wav"})
            return
        if route.startswith("/cinema/recording/"):
            self._serve(recordings_dir(), unquote(route[len("/cinema/recording/"):]), VIDEO)
            return
        if self.path == "/usage":
            try:
                self._json(200, nlm_usage.usage())
            except Exception as error:
                self._json(500, {"error": f"{type(error).__name__}: {error}"})
            return
        if self.path == "/fuel":
            try:
                self._json(200, self.bridge.fuel())
            except Exception as error:
                self._json(500, {"error": f"{type(error).__name__}: {error}"})
            return
        if self.path == "/keys/layout":
            self._json(200, keys_layout())
            return
        if route in ("/board", "/board/focus", "/board/thoughts", "/board/said"):
            if not self._origin_ok():
                self._json(403, {"error": "local origins only"})
                return
            try:
                q = parse_qs(urlparse(self.path).query)
                self._json(200, board_get() if route == "/board" else board_thoughts() if route == "/board/thoughts"
                           else board_said(q.get("stamp", [""])[0], q.get("id", [""])[0]) if route == "/board/said" else BOARD_FOCUS)
            except Exception as error:
                self._json(500, {"error": f"{type(error).__name__}: {error}"})
            return
        if self.path == "/health":
            origin = self.headers.get("Origin", "")
            self._json(200, {"ok": True, "notebook": self.bridge.notebook, "baseline": self.bridge.baseline, "hal": bool(self.bridge.hal), "voice": voice_available(), "shell": shell_status(bool(origin and LOCAL_ORIGIN.match(origin)))})
        else:
            self._json(404, {"error": "not found"})

    def _serve(self, root: Path, rel: str, kinds: dict) -> None:
        """A file for a room (ISS-122): inside `root` only, of the given kinds, local origins only; streamed, with
        byte ranges so audio and video can seek."""
        if not self._origin_ok():
            self._json(403, {"error": "local origins only"})
            return
        root = root.resolve()
        path = (root / rel).resolve()
        if root not in path.parents or not path.is_file() or path.suffix.lower() not in kinds:
            self._json(404, {"error": "not found"})
            return
        size = path.stat().st_size
        start, end = 0, size - 1
        m = re.match(r"bytes=(\d*)-(\d*)$", self.headers.get("Range", ""))
        if m and (m.group(1) or m.group(2)):
            if m.group(1):
                start = int(m.group(1))
                end = min(int(m.group(2)), size - 1) if m.group(2) else size - 1
            else:
                start = max(0, size - int(m.group(2)))
        if start > end:
            self.send_response(416)
            self._cors()
            self.send_header("Content-Range", f"bytes */{size}")
            self.end_headers()
            return
        self.send_response(206 if m and (m.group(1) or m.group(2)) else 200)
        self._cors()
        self.send_header("Content-Type", kinds[path.suffix.lower()])
        self.send_header("Accept-Ranges", "bytes")
        self.send_header("Content-Length", str(end - start + 1))
        if m and (m.group(1) or m.group(2)):
            self.send_header("Content-Range", f"bytes {start}-{end}/{size}")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        try:
            with path.open("rb") as f:
                f.seek(start)
                left = end - start + 1
                while left > 0:
                    chunk = f.read(min(1 << 20, left))
                    if not chunk:
                        break
                    self.wfile.write(chunk)
                    left -= len(chunk)
        except (BrokenPipeError, ConnectionAbortedError, ConnectionResetError):
            pass

    def _art(self, rel: str) -> None:
        """The author's private art (ISS-077): files under ART_DIR only, local origins only."""
        if not self._origin_ok():
            self._json(403, {"error": "local origins only"})
            return
        root = ART_DIR.resolve()
        path = (root / rel).resolve()
        if root not in path.parents or not path.is_file() or path.suffix.lower() not in (".jpg", ".json"):
            self._json(404, {"error": "not found"})
            return
        body = path.read_bytes()
        self.send_response(200)
        self._cors()
        self.send_header("Content-Type", "application/json" if path.suffix == ".json" else "image/jpeg")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def _shell_error(self, status: int, message: str) -> None:
        body = json.dumps({"error": message}).encode("utf-8")
        self.send_response(status)
        self._cors()
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _shell_ws(self) -> None:
        global ACTIVE_SHELLS
        if not self._origin_ok():
            self._shell_error(403, "local origins only")
            return
        if not shell_enabled():
            self._shell_error(403, "shell disabled in mother.local.json")
            return
        if PtyProcess is None:
            self._shell_error(503, "pywinpty is not installed in the bridge venv")
            return
        parsed = urlparse(self.path)
        query = parse_qs(parsed.query)
        if query.get("token", [""])[0] != SHELL_TOKEN:
            self._shell_error(403, "bad shell token")
            return
        key = self.headers.get("Sec-WebSocket-Key")
        if self.headers.get("Upgrade", "").lower() != "websocket" or not key:
            self._shell_error(400, "websocket upgrade required")
            return
        profiles = shell_profiles()
        profile_name = query.get("profile", ["bash"])[0]
        profile = profiles.get(profile_name)
        if not profile or not profile.get("enabled") or not profile.get("argv"):
            self._shell_error(400, f"profile unavailable: {profile_name}")
            return
        try:
            cols = max(20, min(240, int(query.get("cols", ["100"])[0] or "100")))
            rows = max(6, min(80, int(query.get("rows", ["28"])[0] or "28")))
        except ValueError:
            self._shell_error(400, "bad terminal size")
            return
        with SHELL_LOCK:
            if ACTIVE_SHELLS >= shell_limit():
                self._shell_error(429, "too many open shells")
                return
            ACTIVE_SHELLS += 1

        send_lock = threading.Lock()
        pty = None
        try:
            self.send_response(101)
            self.send_header("Upgrade", "websocket")
            self.send_header("Connection", "Upgrade")
            self.send_header("Sec-WebSocket-Accept", _ws_accept(key))
            self.end_headers()

            # true colour for Neovim's themes in the browser (the neovim-rice chat, ISS-144)
            env = dict(os.environ, TERM="xterm-256color", COLORTERM="truecolor")
            pty = PtyProcess.spawn(profile["argv"], cwd=str(shell_cwd()), dimensions=(rows, cols), env=env)
            stop = threading.Event()

            def pump_output() -> None:
                while not stop.is_set():
                    try:
                        chunk = pty.read(1024)
                    except Exception:
                        break
                    if chunk:
                        try:
                            _ws_send(self.connection, chunk, send_lock)
                        except OSError:
                            break
                stop.set()

            threading.Thread(target=pump_output, daemon=True).start()
            while not stop.is_set():
                opcode, payload = _ws_recv(self.connection)
                if opcode == 0x8:
                    break
                if opcode == 0x9:
                    continue
                if opcode != 0x1:
                    continue
                try:
                    message = json.loads(payload.decode("utf-8"))
                except (UnicodeDecodeError, json.JSONDecodeError):
                    continue
                if message.get("type") == "input":
                    pty.write(str(message.get("data", "")))
                elif message.get("type") == "resize":
                    pty.setwinsize(max(6, min(80, int(message.get("rows", rows)))), max(20, min(240, int(message.get("cols", cols)))))
        except (ConnectionAbortedError, ConnectionResetError, BrokenPipeError, OSError):
            pass
        finally:
            if pty is not None:
                try:
                    pty.close(force=True)
                except TypeError:
                    pty.close()
                except Exception:
                    pass
            try:
                _ws_close(self.connection, send_lock)
            except OSError:
                pass
            with SHELL_LOCK:
                ACTIVE_SHELLS = max(0, ACTIVE_SHELLS - 1)

    def _speak(self) -> None:
        if not voice_available():
            self._json(404, {"error": "H-AL voice not installed (pip install piper-tts or kokoro-onnx; see README)"})
            return
        try:
            length = int(self.headers.get("Content-Length", "0"))
            data = json.loads(self.rfile.read(min(length, 64_000)) or b"{}")
            text = str(data.get("text") or "").strip()[:4000]
            if not text:
                self._json(400, {"error": "empty text"})
                return
            audio = synthesize(text)
            self.send_response(200)
            self._cors()
            self.send_header("Content-Type", "audio/wav")
            self.send_header("Content-Length", str(len(audio)))
            self.end_headers()
            self.wfile.write(audio)
        except (ConnectionAbortedError, ConnectionResetError, BrokenPipeError):
            pass
        except Exception as error:
            self._json(500, {"error": f"{type(error).__name__}: {error}"})

    def do_POST(self) -> None:  # noqa: N802
        if self.path == "/prove":
            if not self._origin_ok():
                self._json(403, {"error": "local origins only"})
                return
            try:
                length = int(self.headers.get("Content-Length", "0"))
                data = json.loads(self.rfile.read(min(length, 2000)) or b"{}")
                self._json(200, prove_decl(str(data.get("module", "")), str(data.get("name", ""))))
            except Exception as error:
                self._json(400, {"error": f"{type(error).__name__}: {error}"})
            return
        if self.path == "/writers":
            if not self._origin_ok():
                self._json(403, {"error": "local origins only"})
                return
            try:
                length = int(self.headers.get("Content-Length", "0"))
                data = json.loads(self.rfile.read(min(length, 2000)) or b"{}")
                self._json(200, writers_act(str(data.get("cmd", "")), str(data.get("id", "")), str(data.get("level", "")), str(data.get("author", ""))))
            except Exception as error:
                self._json(500, {"error": f"{type(error).__name__}: {error}"})
            return
        if self.path in ("/board/move", "/board/focus"):
            if not self._origin_ok():
                self._json(403, {"error": "local origins only"})
                return
            try:
                length = int(self.headers.get("Content-Length", "0"))
                data = json.loads(self.rfile.read(min(length, 1000)) or b"{}")
                self._json(200, board_move(str(data.get("iid", "")), str(data.get("column", "")), str(data.get("note", "")))
                           if self.path == "/board/move" else board_focus(str(data.get("iid", "")), str(data.get("from", ""))))
            except Exception as error:
                self._json(500, {"error": f"{type(error).__name__}: {error}"})
            return
        if self.path == "/keys":
            if not self._origin_ok():
                self._json(403, {"error": "local origins only"})
                return
            try:
                length = int(self.headers.get("Content-Length", "0"))
                data = json.loads(self.rfile.read(min(length, 500)) or b"{}")
                self._json(200, keys_send(str(data.get("deck", "")), str(data.get("at", ""))))
            except Exception as error:
                self._json(500, {"error": f"{type(error).__name__}: {error}"})
            return
        if self.path == "/deck":
            if not self._origin_ok():
                self._json(403, {"error": "local origins only"})
                return
            try:
                length = int(self.headers.get("Content-Length", "0"))
                data = json.loads(self.rfile.read(min(length, 4000)) or b"{}")
                self._json(200, deck(str(data.get("cmd", "list")), str(data.get("slot", "")), str(data.get("option", "")), int(data.get("level", 0) or 0)))
            except Exception as error:
                self._json(500, {"error": f"{type(error).__name__}: {error}"})
            return
        if self.path == "/obs":
            if not self._origin_ok():
                self._json(403, {"error": "local origins only"})
                return
            try:
                length = int(self.headers.get("Content-Length", "0"))
                data = json.loads(self.rfile.read(min(length, 2000)) or b"{}")
                self._json(200, obs_scene(str(data.get("scene", "")).strip()))
            except Exception as error:
                self._json(502, {"error": f"OBS: {type(error).__name__}: {error}"})
            return
        if self.path == "/wm":
            # the TILING renderer (ISS-143, wm.py): the layout tree's tiles placed as real windows
            if not self._origin_ok():
                self._json(403, {"error": "local origins only"})
                return
            try:
                import wm
                length = int(self.headers.get("Content-Length", "0"))
                data = json.loads(self.rfile.read(min(length, 20000)) or b"{}")
                tiles = data.get("tiles") or []
                if not isinstance(tiles, list) or not 0 < len(tiles) <= 16:
                    raise ValueError("between 1 and 16 tiles")
                self._json(200, wm.arrange(tiles, point=data.get("point"), monitor=data.get("monitor"),
                                           dry=bool(data.get("dry")), tree=data.get("tree")))
            except ValueError as error:
                self._json(400, {"error": str(error)})
            except Exception as error:
                self._json(500, {"error": f"{type(error).__name__}: {error}"})
            return
        if self.path == "/speak":
            if not self._origin_ok():
                self._json(403, {"error": "local origins only"})
                return
            self._speak()
            return
        if self.path == "/hal-notebook":
            try:
                length = int(self.headers.get("Content-Length", "0"))
                data = json.loads(self.rfile.read(min(length, 4000)) or b"{}")
                self._json(200 if self._origin_ok() else 403, self.bridge.set_hal(str(data.get("name", ""))) if self._origin_ok() else {"error": "local origins only"})
            except Exception as error:
                self._json(400, {"error": f"{type(error).__name__}: {error}"})
            return
        if self.path != "/ask":
            self._json(404, {"error": "not found"})
            return
        if not self._origin_ok():
            self._json(403, {"error": "local origins only"})
            return
        try:
            length = int(self.headers.get("Content-Length", "0"))
            data = json.loads(self.rfile.read(min(length, 64_000)) or b"{}")
            prompt = str(data.get("prompt") or data.get("question") or "").strip()
            question = str(data.get("baseline_prompt") or data.get("question") or prompt).strip()
            if not prompt:
                self._json(400, {"error": "empty question"})
                return
            persona = "hal" if data.get("persona") == "hal" else "mother"
            self._json(200, self.bridge.ask(prompt[:8000], question[:4000], bool(data.get("compare")), persona))
        except (ConnectionAbortedError, ConnectionResetError, BrokenPipeError):
            print("[mother] client went away before the answer arrived")
        except RateLimitError:
            self._json(429, {"error": "NotebookLM chat quota reached for this account; try again later (free accounts have a daily chat limit)."})
        except Exception as error:  # report, do not crash the bridge
            try:
                self._json(500, {"error": f"{type(error).__name__}: {error}"})
            except (ConnectionAbortedError, ConnectionResetError, BrokenPipeError):
                pass

    def log_message(self, fmt: str, *args) -> None:
        print(f"[mother] {self.address_string()} {fmt % args}")


def main() -> None:
    Handler.bridge = Bridge(notebook_id(), baseline_id(), hal_id())
    server = ThreadingHTTPServer(("127.0.0.1", PORT), Handler)

    # Keep the NotebookLM session alive while the bridge runs (no login windows).
    def keepalive() -> None:
        while True:
            threading.Event().wait(KEEPALIVE_SECONDS)
            refresh_auth(quiet=True)

    threading.Thread(target=keepalive, daemon=True).start()
    print(f"MOTHER bridge on http://127.0.0.1:{PORT} (notebook {Handler.bridge.notebook}; H-AL voice {'on' if voice_available() else 'off'}); Ctrl+C to stop")
    server.serve_forever()


if __name__ == "__main__":
    main()
