// MOTHER: ask the programme's NotebookLM notebook about the current view.
// Modes (Settings): OFF (hidden), WEB (copy the question with its context and
// open the public notebook, answered under the visitor's own Google account),
// API (answer inline through the local bridge in apps/instrument/mother/,
// which uses the author's own login; never exposed publicly).

import { createThread, chirp } from './mother-thread.js';
import { FitAddon } from '@xterm/addon-fit';
import { Terminal } from '@xterm/xterm';
import '@xterm/xterm/css/xterm.css';
import { eras, levels, questions, regions, rootedRule } from './generated/app-data.js';
import { openRootedGate } from './rooted-gate.js';
import { FEELINGS } from './explorer.js';
import { createVoice } from './voice.js';
import { displayName, isRenamed } from './names.js';
import { rooted, setRooted, clearanceOk, setWho, PROFILES } from './who.js';
import { teletype, trill, bleep, boot } from './nostromo.js';
import { EVIDENCE_LABELS, createTourPlayer, extractTourBlock, parseTourBlock, presetIds, presetTour, resolveTour } from './tour.js';
import { askSherlock, askSherlockLive, sherlockHud } from './sherlock-ask.js';
import { whilePlaying } from './idle.js';

const STORAGE = {
  mode: 'mother-mode',
  notebook: 'mother-notebook-url',
  bridge: 'mother-bridge-url',
  compare: 'mother-compare',
  sherlock: 'mother-sherlock',
  sherlockLive: 'mother-sherlock-live',
  persona: 'mother-persona',
  shellProfile: 'mother-shell-profile',
  history: 'mother-history',
  speak: 'mother-speak',
  observatory: 'mother-observatory',
};
const DEFAULT_BRIDGE = 'http://127.0.0.1:8765';
// The programme's public notebook (NotebookLM is now served from notebook.google.com).
const DEFAULT_NOTEBOOK = 'https://notebook.google.com/notebook/16368cb3-6c5f-47b3-8e79-781b77084944';
const SLASH_COMMANDS = ['/help', '/sherlock', '/obs', '/deck', '/persona mother', '/persona hal', '/compare on', '/compare off', '/speak on', '/speak off', '/speak diff', '/stop', '/observatory on', '/observatory off', '/tours', '/tour', '/play', '/clear', '/shell', '/path', '/path clear', '/who u', '/who scientist', '/teletype on', '/teletype off', '/feel <a mood>', '/film', '/wormhole'];
const COMPLETION_IDS = [...levels.map(level => level.id), ...questions.map(question => question.id), ...eras.map(era => era.id), ...presetIds()].sort();

// NotebookLM has no system prompt, so observatory mode appends this to the question.
// The full format, with examples, is in the Observatory Guide source (docs/TOUR-LANGUAGE.md).
function observatoryInstruction() {
  return `

OBSERVATORY MODE: after your answer, add one soma-tour block that walks the Soma Machine through 2 to 5 views illustrating it, in the format of the Observatory Guide source:
\`\`\`soma-tour
title: <short title>
- view: level=<level-id>&lens=on
  say: "<one sentence>"
  label: <evidence label>
\`\`\`
Or reuse a preset with the single line "tour: <preset-id>". View keys: level, path, lens (on|off), dim (4|8|11), compare (0|1), contours (0|1), q, era, model, reader, labels. Use only these ids.
Levels: ${levels.map(level => level.id).join(', ')}.
Questions (q): ${questions.map(question => question.id).join(', ')}.
Presets: ${presetIds().join(', ')}.
Evidence labels: ${EVIDENCE_LABELS.join(', ')}.`;
}

function read(key, fallback) {
  try { return localStorage.getItem(key) ?? fallback; } catch { return fallback; }
}
function write(key, value) {
  try { localStorage.setItem(key, value); } catch { /* storage unavailable */ }
}

function escapeHtml(text) {
  return text.replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
}

function renderMath(tex, display) {
  try {
    return globalThis.katex ? globalThis.katex.renderToString(tex, { displayMode: display, throwOnError: false }) : escapeHtml(tex);
  } catch {
    return escapeHtml(tex);
  }
}

// NotebookLM answers are Markdown with LaTeX; render a safe subset.
function renderAnswer(markdown) {
  const maths = [];
  const codeBlocks = [];
  const stash = (tex, display) => `\u0000${maths.push(renderMath(tex.replace(/\\\\/g, '\\'), display)) - 1}\u0000`;
  const stashCode = (language, code) => `\u0001${codeBlocks.push({ language: language.trim(), code: code.trimEnd() }) - 1}\u0001`;
  let text = markdown
    .replace(/```([^\n`]*)\n([\s\S]*?)```/g, (_, language, code) => stashCode(language, code))
    .replace(/\\{1,2}\[([\s\S]+?)\\{1,2}\]/g, (_, tex) => stash(tex, true))
    .replace(/\\{1,2}\(([\s\S]+?)\\{1,2}\)/g, (_, tex) => stash(tex, false))
    .replace(/\$\$([\s\S]+?)\$\$/g, (_, tex) => stash(tex, true));
  text = escapeHtml(text);
  const lines = text.split('\n').map(line => {
    if (/^\u0001\d+\u0001$/.test(line.trim())) return line.trim();
    if (/^\s*(-{3,}|\*{3,})\s*$/.test(line)) return '<hr>';
    const heading = line.match(/^#{1,6}\s+(.*)$/);
    if (heading) return `<h4>${heading[1]}</h4>`;
    const item = line.match(/^\s*(?:[-*]|\d+\.)\s+(.*)$/);
    if (item) return `<li>${item[1]}</li>`;
    return line.trim() ? `<p>${line}</p>` : '';
  });
  return lines.join('')
    .replace(/(<li>.*?<\/li>)+/g, match => `<ul>${match}</ul>`)
    .replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>')
    .replace(/(^|[^*])\*([^*]+?)\*/g, '$1<em>$2</em>')
    .replace(/\[(\d+(?:\s*[,\u2013-]\s*\d+)*)\]/g, '<sup class="mother-cite">[$1]</sup>')
    .replace(/\u0000(\d+)\u0000/g, (_, index) => maths[Number(index)])
    .replace(/\u0001(\d+)\u0001/g, (_, index) => {
      const block = codeBlocks[Number(index)];
      const command = block.code.trim();
      return `<div class="mother-code-block"><button type="button" class="mother-run-shell" data-command="${escapeHtml(command)}">RUN IN SHELL</button><pre><code>${escapeHtml(block.code)}</code></pre></div>`;
    });
}

// The baseline (mainstream reference notebook) gets the bare question: no programme framing.
function composeBaselinePrompt(question, context) {
  const register = {
    cookie: 'Explain as if to a curious ten-year-old.',
    general: 'Explain for an educated general reader.',
    specialist: 'Explain for a specialist; include the relevant equations.',
  }[context.reader] ?? '';
  return `${register} Answer from the sources.\n\nQuestion: ${question}`;
}

function composePrompt(question, context) {
  const register = {
    cookie: 'Explain as if to a curious ten-year-old.',
    general: 'Explain for an educated general reader.',
    specialist: 'Explain for a specialist; include the relevant equations.',
  }[context.reader] ?? '';
  return [
    'Context: I am looking at the [T]-Theory Soma Machine.',
    `Level: ${context.levelLabel} (${context.levelId}), scale ${context.lengthScale}, response time ${context.responseTime}.`,
    `Path: ${context.pathLabel}. Model: ${context.modelLabel}.`,
    context.lensOn
      ? `T-Theory lens ON at ${context.dimension}D: the programme's field layers are shown.`
      : 'T-Theory lens OFF: only ordinary 4D physics is shown.',
    `${register} Answer from the sources, and say which claims are established science and which are the programme's interpretation or open hypotheses.`,
    '',
    `Question: ${question}`,
  ].join('\n');
}

export function createMother({ getContext }) {
  const button = document.createElement('button');
  button.id = 'mother-open';
  button.type = 'button';
  button.className = 'mode-button mother-open';
  button.textContent = 'ASK MOTHER';
  button.hidden = true;
  document.querySelector('#poke')?.after(button);

  const settings = document.createElement('div');
  settings.className = 'mother-settings';
  settings.innerHTML = `
    <label for="mother-mode">MOTHER</label>
    <select id="mother-mode" autocomplete="off">
      <option value="off">OFF</option>
      <option value="web">WEB / PUBLIC NOTEBOOK</option>
      <option value="api">API / LOCAL BRIDGE</option>
    </select>
    <input id="mother-notebook" type="url" placeholder="Public NotebookLM notebook URL" autocomplete="off" />
    <input id="mother-bridge" type="url" placeholder="${DEFAULT_BRIDGE}" autocomplete="off" />
    <small class="mother-settings__note">WEB: MOTHER, the public notebook, for everyone. API: H-AL, through a bridge on this machine only (it answers localhost pages, never the web site), so the author's private notebook and material stay with him (ISS-111).</small>`;
  document.querySelector('.settings-panel')?.append(settings);
  const modeSelect = settings.querySelector('#mother-mode');
  const notebookInput = settings.querySelector('#mother-notebook');
  const bridgeInput = settings.querySelector('#mother-bridge');

  const terminal = document.createElement('section');
  terminal.className = 'mother-terminal';
  terminal.hidden = true;
  terminal.setAttribute('role', 'dialog');
  terminal.setAttribute('aria-label', 'MOTHER interface');
  terminal.innerHTML = `
    <header><span class="mother-title">MU/TH/UR // [T]-THEORY INTERFACE</span><nav class="mother-tabs" aria-label="MOTHER panel tabs"><button type="button" class="active" data-tab="chat">CHAT</button><button type="button" data-tab="shell">SHELL</button></nav><span class="mother-persona" role="radiogroup" aria-label="Notebook"><label><input type="radio" name="mother-persona" value="mother" autocomplete="off" /> MOTHER</label><label title="H-AL (Hologram Al): the author's private notebook; API mode only"><input type="radio" name="mother-persona" value="hal" autocomplete="off" /> H-AL</label></span><label class="mother-sherlock" title="ASK SHERLOCK (ISS-155): answers computed from the model and checked in Lean, no language model; a question he cannot read goes on to MOTHER or H-AL. Also: /sherlock QUESTION"><input type="checkbox" autocomplete="off" /> SHERLOCK</label><label class="mother-sherlock-live" title="ASK SHERLOCK, LIVE (ISS-155): when the app's own data has no reading, the words are looked up in the full lexicon through the bridge: every class of the Any map NextKB names, shown or not. Still computed, no language model"><input type="checkbox" autocomplete="off" /> LIVE</label><label class="mother-compare" title="Also ask the mainstream reference notebook and show what [T]-Theory adds (API mode)"><input type="checkbox" autocomplete="off" /> COMPARE</label><label class="mother-observatory" title="Observatory mode: answers end with a soma-tour that moves the Soma Machine through the views it describes"><input type="checkbox" autocomplete="off" /> OBSERVATORY</label><label class="mother-speak" title="Read answers aloud. H-AL uses the HAL 9000 Piper voice when the local bridge has it; otherwise the browser voice. /stop or Esc to silence."><input type="checkbox" autocomplete="off" /> SPEAK</label><button type="button" class="mother-close" aria-label="Close">X</button></header>
    <div class="mother-pane mother-pane-chat" data-pane="chat">
      <div class="mother-log" aria-live="polite"></div>
      <form class="mother-form"><span>&gt;</span><input class="mother-input" autocomplete="off" placeholder="ASK ABOUT THIS VIEW — /help FOR COMMANDS" /></form>
    </div>
    <div class="mother-pane mother-pane-shell" data-pane="shell" hidden>
      <div class="mother-shell-toolbar"><label>PROFILE <select class="mother-shell-profile" autocomplete="off"></select></label><button type="button" class="mother-shell-connect">CONNECT</button><button type="button" class="mother-shell-disconnect">KILL</button><span class="mother-shell-status">BRIDGE NOT CHECKED</span></div>
      <div class="mother-shell-host" aria-label="Local shell terminal"></div>
    </div>`;
  document.body.append(terminal);
  const log = terminal.querySelector('.mother-log');
  const form = terminal.querySelector('.mother-form');
  const input = terminal.querySelector('.mother-input');
  const chatPane = terminal.querySelector('[data-pane="chat"]');
  const shellPane = terminal.querySelector('[data-pane="shell"]');
  const tabButtons = [...terminal.querySelectorAll('.mother-tabs button')];
  const profileSelect = terminal.querySelector('.mother-shell-profile');
  const shellConnect = terminal.querySelector('.mother-shell-connect');
  const shellDisconnect = terminal.querySelector('.mother-shell-disconnect');
  const shellStatus = terminal.querySelector('.mother-shell-status');
  const shellHost = terminal.querySelector('.mother-shell-host');
  const personaInputs = [...terminal.querySelectorAll('.mother-persona input')];
  const titleSpan = terminal.querySelector('.mother-title');
  let activeTab = 'chat';
  let xterm;
  let fitAddon;
  let shellSocket;
  let shellHealth;
  let pendingShellPaste = '';
  let history = [];
  let historyIndex = null;
  const thread = createThread('mother-thread');
  let typing = Promise.resolve();
  const persona = () => (modeSelect.value === 'api' ? personaInputs.find(radio => radio.checked)?.value ?? 'mother' : 'mother');
  const syncPersona = () => {
    terminal.querySelector('.mother-persona').hidden = modeSelect.value !== 'api' || activeTab !== 'chat';
    terminal.querySelector('.mother-compare').hidden = activeTab !== 'chat';
    terminal.querySelector('.mother-speak').hidden = activeTab !== 'chat';
    terminal.querySelector('.mother-observatory').hidden = activeTab !== 'chat';
    // the user's own names for the personas (ISS-070), else the defaults
    titleSpan.textContent = persona() === 'hal'
      ? `${displayName('hal').toUpperCase()} // HOLOGRAM ALISTAIR`
      : `${isRenamed('mother') ? displayName('mother').toUpperCase() : 'MU/TH/UR'} // [T]-THEORY INTERFACE`;
    terminal.classList.toggle('persona-hal', persona() === 'hal');
    if (xterm) xterm.options.theme = shellTheme();
  };
  for (const radio of personaInputs) {
    radio.checked = radio.value === read(STORAGE.persona, 'mother');
    radio.addEventListener('change', () => { write(STORAGE.persona, persona()); loadHistory(); syncPersona(); });
  }
  modeSelect.addEventListener('change', syncPersona);
  globalThis.addEventListener?.('soma-names', syncPersona);
  syncPersona();
  const sherlockInput = terminal.querySelector('.mother-sherlock input');
  sherlockInput.checked = read(STORAGE.sherlock, 'off') === 'on';
  sherlockInput.addEventListener('change', () => write(STORAGE.sherlock, sherlockInput.checked ? 'on' : 'off'));
  const liveInput = terminal.querySelector('.mother-sherlock-live input');
  liveInput.checked = read(STORAGE.sherlockLive, 'off') === 'on';
  liveInput.addEventListener('change', () => write(STORAGE.sherlockLive, liveInput.checked ? 'on' : 'off'));
  const compareInput = terminal.querySelector('.mother-compare input');
  compareInput.checked = read(STORAGE.compare, 'on') === 'on';
  compareInput.addEventListener('change', () => write(STORAGE.compare, compareInput.checked ? 'on' : 'off'));
  const voice = createVoice();
  let lastDiff = '';
  const speakInput = terminal.querySelector('.mother-speak input');
  speakInput.checked = read(STORAGE.speak, 'off') === 'on';
  speakInput.addEventListener('change', () => {
    write(STORAGE.speak, speakInput.checked ? 'on' : 'off');
    if (!speakInput.checked) voice.stop();
  });
  const bridgeUrl = () => (bridgeInput.value.trim() || DEFAULT_BRIDGE).replace(/\/$/, '');
  const observatoryInput = terminal.querySelector('.mother-observatory input');
  observatoryInput.checked = read(STORAGE.observatory, 'off') === 'on';
  observatoryInput.addEventListener('change', () => write(STORAGE.observatory, observatoryInput.checked ? 'on' : 'off'));
  const tourPlayer = createTourPlayer({
    voice,
    narration: () => ({ speak: speakInput.checked, persona: persona(), bridge: modeSelect.value === 'api' ? bridgeUrl() : '' }),
  });
  whilePlaying(() => tourPlayer.playing);   // a tour playing is watched: the idle pause waits for its end
  // Deferred so the 3D view and its hash handling are ready before the first stop.
  setTimeout(() => tourPlayer.fromHash(), 0);
  // the guide (ISS-110) from anywhere: the tours as tabs, MY ROUTE; and a tour by id (the welcome)
  addEventListener('soma-guide', () => tourPlayer.guide());
  addEventListener('soma-play-tour', event => tourPlayer.play(presetTour(event.detail?.id), { autoplay: Boolean(event.detail?.autoplay) }));

  function historyKey() {
    return `${STORAGE.history}-${persona()}`;
  }

  function loadHistory() {
    try {
      const parsed = JSON.parse(localStorage.getItem(historyKey()) || '[]');
      history = Array.isArray(parsed) ? parsed.filter(item => typeof item === 'string').slice(-80) : [];
    } catch {
      history = [];
    }
    historyIndex = null;
  }

  function remember(question) {
    if (question.startsWith('/')) return;
    history = history.filter(item => item !== question);
    history.push(question);
    history = history.slice(-80);
    try { localStorage.setItem(historyKey(), JSON.stringify(history)); } catch { /* storage unavailable */ }
    historyIndex = null;
  }

  function historyStep(direction) {
    if (!history.length) return;
    if (historyIndex === null) historyIndex = direction < 0 ? history.length - 1 : history.length;
    else historyIndex = Math.max(0, Math.min(history.length, historyIndex + direction));
    input.value = historyIndex === history.length ? '' : history[historyIndex];
    queueMicrotask(() => input.setSelectionRange(input.value.length, input.value.length));
  }

  function completionsFor(token) {
    const pool = token.startsWith('/') ? SLASH_COMMANDS : COMPLETION_IDS;
    return pool.filter(item => item.toLowerCase().startsWith(token.toLowerCase()));
  }

  function completeInput() {
    const cursor = input.selectionStart ?? input.value.length;
    const before = input.value.slice(0, cursor);
    const start = Math.max(before.lastIndexOf(' '), before.lastIndexOf('\n')) + 1;
    const token = before.slice(start);
    if (!token) return false;
    const matches = completionsFor(token);
    if (!matches.length) return false;
    const replacement = matches.length === 1 ? matches[0] : matches.reduce((prefix, value) => {
      let index = 0;
      while (index < prefix.length && index < value.length && prefix[index].toLowerCase() === value[index].toLowerCase()) index += 1;
      return prefix.slice(0, index);
    });
    if (!replacement || replacement === token) {
      shellStatus.textContent = `MATCHES: ${matches.slice(0, 6).join('  ')}${matches.length > 6 ? ' ...' : ''}`;
      return true;
    }
    input.value = `${input.value.slice(0, start)}${replacement}${input.value.slice(cursor)}`;
    input.setSelectionRange(start + replacement.length, start + replacement.length);
    return true;
  }

  function showTab(tab) {
    activeTab = tab;
    chatPane.hidden = tab !== 'chat';
    shellPane.hidden = tab !== 'shell';
    terminal.classList.toggle('mother-shell-active', tab === 'shell');
    for (const button of tabButtons) button.classList.toggle('active', button.dataset.tab === tab);
    syncPersona();
    if (tab === 'shell') {
      ensureTerminal();
      refreshShell().then(() => fitShell()).catch(() => fitShell());
    } else {
      input.focus();
    }
  }

  function shellBridge() {
    return (bridgeInput.value.trim() || DEFAULT_BRIDGE).replace(/\/$/, '');
  }

  function shellTheme() {
    const hal = persona() === 'hal';
    return {
      background: hal ? '#120403' : '#020a04',
      foreground: hal ? '#ff9a8a' : '#9dffb5',
      cursor: hal ? '#ffd2ca' : '#d9ffe3',
      selectionBackground: hal ? '#84251e' : '#1d6d38',
      black: '#05070e',
      red: '#ff604a',
      green: '#7dff9a',
      yellow: '#f6c75a',
      blue: '#8fd0ff',
      magenta: '#ff3bce',
      cyan: '#14e5ff',
      white: '#eaf5ff',
    };
  }

  function ensureTerminal() {
    if (xterm) return;
    xterm = new Terminal({
      cursorBlink: true,
      cursorStyle: 'bar',
      cursorWidth: 2,
      // the neovim-rice chat (ISS-144): Neovim's icons from a Nerd Font installed on this machine, behind the app's
      // own face (not shipped: one of its icon sets has no licence); without it, the icons fall back to boxes
      fontFamily: '"Space Mono", "Symbols Nerd Font Mono", "JetBrainsMono Nerd Font Mono", Consolas, monospace',
      fontSize: 13,
      theme: shellTheme(),
      allowProposedApi: false,
    });
    fitAddon = new FitAddon();
    xterm.loadAddon(fitAddon);
    xterm.open(shellHost);
    xterm.write('SOMA MACHINE LOCAL SHELL\r\n');
    xterm.onData(data => {
      if (shellSocket?.readyState === WebSocket.OPEN) shellSocket.send(JSON.stringify({ type: 'input', data }));
    });
  }

  function fitShell() {
    if (!fitAddon || shellPane.hidden) return;
    try {
      fitAddon.fit();
      if (shellSocket?.readyState === WebSocket.OPEN) shellSocket.send(JSON.stringify({ type: 'resize', cols: xterm.cols, rows: xterm.rows }));
    } catch { /* terminal not measurable yet */ }
  }

  async function refreshShell() {
    const response = await fetch(`${shellBridge()}/health`);
    const data = await response.json();
    if (!response.ok) throw new Error(data.error ?? `HTTP ${response.status}`);
    shellHealth = data.shell;
    profileSelect.innerHTML = '';
    for (const [name, profile] of Object.entries(shellHealth.profiles ?? {})) {
      const option = document.createElement('option');
      option.value = name;
      option.disabled = !profile.enabled;
      option.textContent = profile.enabled ? profile.label : `${profile.label} — ${profile.hint}`;
      profileSelect.append(option);
    }
    profileSelect.value = read(STORAGE.shellProfile, 'bash');
    if (profileSelect.selectedOptions[0]?.disabled) profileSelect.value = [...profileSelect.options].find(option => !option.disabled)?.value ?? 'bash';
    shellConnect.disabled = !shellHealth.enabled || !shellHealth.available;
    shellStatus.textContent = shellHealth.enabled
      ? (shellHealth.available ? `READY (${shellHealth.active}/${shellHealth.limit})` : 'INSTALL pywinpty IN THE MOTHER VENV')
      : 'SHELL OFF: set "shell": true in mother.local.json';
    return shellHealth;
  }

  function cleanPaste(command) {
    return command.trim().replace(/\r?\n/g, ' ');
  }

  async function connectShell(commandToPaste = '') {
    ensureTerminal();
    if (!shellHealth) await refreshShell();
    if (!shellHealth?.enabled || !shellHealth?.available || !shellHealth?.token) return;
    if (shellSocket?.readyState === WebSocket.OPEN) {
      if (commandToPaste) shellSocket.send(JSON.stringify({ type: 'input', data: cleanPaste(commandToPaste) }));
      return;
    }
    pendingShellPaste = commandToPaste;
    const wsBase = shellBridge().replace(/^http/i, 'ws');
    const profile = profileSelect.value || 'bash';
    write(STORAGE.shellProfile, profile);
    const params = new URLSearchParams({ token: shellHealth.token, profile, cols: String(xterm.cols || 100), rows: String(xterm.rows || 28) });
    shellSocket = new WebSocket(`${wsBase}/shell?${params}`);
    shellStatus.textContent = `CONNECTING ${profile.toUpperCase()}...`;
    shellSocket.addEventListener('open', () => {
      shellStatus.textContent = `CONNECTED ${profile.toUpperCase()}`;
      fitShell();
      if (pendingShellPaste) {
        shellSocket.send(JSON.stringify({ type: 'input', data: cleanPaste(pendingShellPaste) }));
        pendingShellPaste = '';
      }
    });
    shellSocket.addEventListener('message', event => xterm.write(String(event.data)));
    shellSocket.addEventListener('close', () => { shellStatus.textContent = 'SHELL CLOSED'; });
    shellSocket.addEventListener('error', () => { shellStatus.textContent = 'SHELL ERROR'; });
  }

  function disconnectShell() {
    if (shellSocket) shellSocket.close();
    shellSocket = undefined;
  }

  function openShell(command = '') {
    terminal.hidden = false;
    showTab('shell');
    connectShell(command);
  }

  function helpHtml() {
    const idList = (title, items) => `<p><strong>${title}</strong>: ${items.map(escapeHtml).join(', ')}</p>`;
    return `<div class="mother-answer"><p class="mother-section">CHAT COMMANDS</p><p>${SLASH_COMMANDS.map(escapeHtml).join('  ')}</p>${idList('LEVEL IDS', levels.map(level => level.id))}${idList('QUESTION IDS', questions.map(question => question.id))}${idList('ERA IDS', eras.map(era => era.id))}<p>UP/DOWN browse per-persona history. TAB completes commands and ids. Code blocks have RUN IN SHELL buttons that paste only. /path shows the conversation as a branching path; RETURN on a turn goes back to it and continues from there.</p></div>`;
  }

  function handleCommand(command) {
    const [verb, ...rest] = command.split(/\s+/);
    if (verb === '/help') {
      log.insertAdjacentHTML('beforeend', helpHtml());
      log.scrollTop = log.scrollHeight;
      return true;
    }
    if (verb === '/speak' && rest[0] === 'diff') {
      // Read the last WHAT [T]-THEORY ADDS section aloud (compare mode).
      if (!lastDiff) type('NO "WHAT [T]-THEORY ADDS" YET: ASK WITH /compare on FIRST');
      else voice.speak(lastDiff, persona(), modeSelect.value === 'api' ? bridgeUrl() : '');
      return true;
    }
    if (verb === '/speak') {
      speakInput.checked = rest[0] !== 'off';
      write(STORAGE.speak, speakInput.checked ? 'on' : 'off');
      if (!speakInput.checked) voice.stop();
      type(`SPEAK ${speakInput.checked ? 'ON' : 'OFF'}`);
      return true;
    }
    if (verb === '/stop') {
      voice.stop();
      tourPlayer.end();
      return true;
    }
    if (verb === '/observatory') {
      observatoryInput.checked = rest[0] !== 'off';
      write(STORAGE.observatory, observatoryInput.checked ? 'on' : 'off');
      type(`OBSERVATORY ${observatoryInput.checked ? 'ON' : 'OFF'}`);
      return true;
    }
    if (verb === '/tours') {
      type(`PRESET TOURS: ${presetIds().join(', ')}\nPLAY ONE WITH /tour <id>`);
      return true;
    }
    if (verb === '/play') {
      // WEB mode: answers arrive in NotebookLM's tab, so copy one back and run its soma-tour.
      (async () => {
        let text = '';
        try { text = await navigator.clipboard.readText(); } catch { /* clipboard blocked */ }
        const { block } = extractTourBlock(text);
        if (!block) { await type('NO SOMA-TOUR BLOCK ON THE CLIPBOARD. COPY THE WHOLE ANSWER, THEN /play'); return; }
        const resolved = resolveTour(parseTourBlock(block));
        await type(`TOUR: ${resolved.title} (${resolved.steps.length} STOPS${resolved.dropped.length ? `, ${resolved.dropped.length} SKIPPED` : ''})`);
        tourPlayer.play(resolved);
      })();
      return true;
    }
    if (verb === '/tour') {
      const resolved = presetTour(rest[0] ?? '');
      if (!resolved.steps.length) type(`UNKNOWN TOUR ${rest[0] ?? ''}. TRY /tours`);
      else tourPlayer.play(resolved);
      return true;
    }
    if (verb === '/path') {
      if (rest[0] === 'clear') { thread.clear(); type('THREAD CLEARED'); return true; }
      const rows = thread.tree();
      if (!rows.length) { type('NO THREAD YET: ASK SOMETHING, AND EVERY TURN IS KEPT HERE'); return true; }
      const cur = thread.current?.id;
      const html = rows.map(({ turn, depth, branch }) => `<li style="margin-left:${depth * 14}px">${branch ? '↳ ' : ''}<strong>${escapeHtml(turn.tag.toUpperCase())}</strong> ${escapeHtml(turn.q.length > 70 ? `${turn.q.slice(0, 69)}…` : turn.q)}${turn.id === cur ? ' <em>(here)</em>' : ` <button type="button" class="mother-path-return" data-turn="${turn.id}">RETURN</button>`}</li>`).join('');
      const block = document.createElement('div');
      block.className = 'mother-answer mother-path';
      block.innerHTML = `<p class="mother-section">THE PATH OF THIS CONVERSATION (${rows.length} TURNS, ${rows.filter(r => r.branch).length} DEPARTURES)</p><ol style="list-style:none;padding-left:0">${html}</ol>`;
      block.addEventListener('click', event => {
        const b = event.target.closest('.mother-path-return');
        if (!b) return;
        const t = thread.returnTo(Number(b.dataset.turn));
        if (!t) return;
        if (t.view) location.hash = t.view;
        chirp('return');
        type(`BACK AT ${t.tag.toUpperCase()}: "${t.q}"\nASK TO CONTINUE FROM HERE${t.a ? `\nTHE ANSWER WAS: ${t.a.slice(0, 160)}…` : ''}`);
      });
      log.append(block);
      log.scrollTop = log.scrollHeight;
      return true;
    }
    if (verb === '/clear') {
      voice.stop();
      log.innerHTML = '';
      return true;
    }
    if (verb === '/shell') {
      openShell();
      return true;
    }
    if (verb === '/compare') {
      compareInput.checked = rest[0] !== 'off';
      write(STORAGE.compare, compareInput.checked ? 'on' : 'off');
      type(`COMPARE ${compareInput.checked ? 'ON' : 'OFF'}`);
      return true;
    }
    if (verb === '/persona' && ['mother', 'hal'].includes(rest[0])) {
      for (const radio of personaInputs) radio.checked = radio.value === rest[0];
      write(STORAGE.persona, persona());
      loadHistory();
      syncPersona();
      type(`PERSONA ${persona().toUpperCase()}`);
      return true;
    }
    return false;
  }

  // ACCESS (ISS-108): ROOTED is never offered; you ask MOTHER for it, and she asks for your
  // clearance code (in the page's source, for those who look). Not in /help, on purpose. /who
  // changes who is exploring; LEAVE ROOT (or /unroot) goes back.
  let awaitingCode = false;
  const ROOTED_MENU = [
    'THE MACHINE IS YOURS. NOTHING IN HERE IS DANGEROUS.',
    '  SOMA WORLD ......... THE WORLDS, THE THEME-PARK EDITION',
    '  TELETYPE ........... MOTHER SPEAKS IN 1979 (/teletype off TO SILENCE)',
    '  RICE ............... THE EXTRAS: NEON, CODE RAIN, THE ROOT MONSTER',
    '  THE STARGATE ....... IN THE CATHEDRAL\'S AQUEDUCT, EARLIER AND HOTTER',
    '  THE ROOT MONSTER ... HIS TOUR, IN THE GUIDE',
    '  COMPANION .......... THE FRACTAL THESIS',
    '  SHOW ............... A MIX AND ITS CUE SHEET AS A FILM (/show)',
    '  THE RADIO .......... THE ELEVATOR\'S FREQUENCY TAB: TUNE THE FIELD',
    '  PRESETS ............ /preset <name>:',
    ...(rootedRule?.presets ?? []).map(p => `    ${p.id.padEnd(16, '.')} ${p.title}`),
    'TYPE /rooted FOR THIS LIST. LEAVE ROOT TO GO BACK.',
  ].join('\n');
  async function obsScene(scene) {
    try {
      const res = await fetch(`${bridgeUrl()}/obs`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ scene }) });
      return await res.json();
    } catch { return { error: 'MOTHER\'s bridge is not running (make mother-bridge)' }; }
  }
  // a tour, a film or a button flips OBS by event: dispatchEvent(new CustomEvent('soma-obs', { detail: { scene: 'Live' } }))
  addEventListener('soma-obs', event => { if (event.detail?.scene) obsScene(String(event.detail.scene)); });
  function accessGate(text) {
    const said = text.trim();
    const echo = shown => { const q = document.createElement('div'); q.className = 'mother-line mother-question'; q.textContent = `> ${shown}`; log.append(q); };
    if (awaitingCode) {
      awaitingCode = false;
      echo('●'.repeat(Math.min(12, said.length)));
      // the code opens the gate (ISS-095): the over-18 rule and a confirmation; only ENTER roots
      if (clearanceOk(said)) {
        type('CLEARANCE ACCEPTED. READ THE RULE AT THE GATE.');
        openRootedGate({ onEnter: () => { boot(); type(`WELCOME TO ROOTED.\n${ROOTED_MENU}`); }, onDecline: () => type('THE GATE STAYS SHUT. THE MACHINE IS STILL ITS SCIENCE.') });
      }
      else { bleep('no'); type('CLEARANCE DENIED. THE CODE IS NOT A SECRET, ONLY HIDDEN. LOOK CLOSER AT THIS MACHINE.'); }
      return true;
    }
    if (/^(\/root|request\s+access|request\s+clearance|access\s+request)\b/i.test(said)) {
      echo(said);
      if (rooted()) { type('YOU ARE ALREADY ROOTED.'); return true; }
      awaitingCode = true;
      trill(0.5);
      type('ACCESS RESTRICTED. ENTER CLEARANCE CODE.');
      return true;
    }
    if (/^(\/unroot|leave\s+root)\b/i.test(said)) {
      echo(said);
      setRooted(false);
      type('ROOT RELEASED. THE MACHINE IS BACK TO ITS SCIENCE.');
      return true;
    }
    const pm = said.match(/^\/preset\s+([\w-]+)/i);
    if (pm && rooted()) {
      echo(said);
      const preset = (rootedRule?.presets ?? []).find(p => p.id === pm[1].toLowerCase());
      if (!preset) { bleep('no'); type(`NO PRESET ${pm[1].toUpperCase()}. /rooted LISTS THEM.`); return true; }
      trill(0.3);
      type(`${preset.title}: ${preset.say.toUpperCase()}.`);
      location.hash = preset.view;
      return true;
    }
    if (/^\/rooted\b/i.test(said) && rooted()) { echo(said); trill(0.3); type(ROOTED_MENU); return true; }
    if (/^\/wormhole\b/i.test(said)) { echo(said); trill(0.3); type('A MORRIS-THORNE WORMHOLE: AN EXACT SOLUTION OF THE EQUATIONS. NONE OBSERVED. OPENING.'); setTimeout(() => { location.href = './wormhole.html'; }, 900); return true; }
    // OBS as the video desk (ISS-117): /obs lists the scenes, /obs <scene> flips to one (Live, SpaceEngine,
    // Mix ...: flip, don't rebuild); through MOTHER's bridge, which keeps OBS's password
    const om = said.match(/^\/obs\b\s*(.*)$/i);
    if (om) { echo(said); obsScene(om[1].trim()).then(r => type(r.error ? `OBS: ${r.error.toUpperCase()}${r.scenes ? `. SCENES: ${r.scenes.join(', ').toUpperCase()}` : ''}` : `OBS ${r.collection?.toUpperCase() ?? ''}: ${r.scene.toUpperCase()}. SCENES: ${r.scenes.join(', ').toUpperCase()}.`)); return true; }
    if (/^\/deck\b/i.test(said)) { echo(said); trill(0.3); type('THE DECK. FOUR SLOTS, FOUR LEVELS. PICK EACH SLOT\'S SOURCE; THE LEVELS LAUNCH LIVE\'S SCENES.'); dispatchEvent(new CustomEvent('soma-deck')); return true; }
    if (/^\/film\b/i.test(said)) { echo(said); trill(0.3); type('FILM. PICK A COMPILED FILM (bld/film). IT PLAYS AS ZERO; THE KNOBS MOVE IT FROM THERE. ESC ENDS IT.'); dispatchEvent(new CustomEvent('soma-film')); return true; }
    if (/^\/show\b/i.test(said) && rooted()) { echo(said); trill(0.4); type('SHOW MODE. PICK THE MIX AND ITS CUE SHEET. ESC ENDS IT.'); dispatchEvent(new CustomEvent('soma-show')); return true; }
    const tt = said.match(/^\/teletype\s+(on|off)\b/i);
    if (tt) {
      echo(said);
      try { localStorage.setItem('soma-teletype', tt[1].toLowerCase()); } catch { /* private mode */ }
      type(`TELETYPE ${tt[1].toUpperCase()}.`);
      return true;
    }
    // navigation by words (ISS-099): /feel <a mood>, or a short "I feel ...", flies to the limbic
    // hinge with that feeling and opens WHERE IS THIS FEELING? (the words: registry/regions.yaml)
    const fm = said.match(/^\/feel\s+(.+)/i) || (said.split(/\s+/).length <= 5 && said.match(/^(?:i\s+feel|i'?m\s+feeling|i\s+am\s+feeling|feeling)\s+(.+)/i));
    if (fm) {
      const want = ` ${fm[1].toLowerCase().replace(/[.!?,;:]/g, ' ').replace(/\s+/g, ' ').trim()} `;
      const hit = Object.entries(regions?.feelings ?? {}).find(([, f]) => (f.words ?? []).some(w => want.includes(` ${w} `)));
      if (hit) {
        echo(said);
        const [id] = hit;
        type(`FEELING: ${FEELINGS[id]?.label ?? id.toUpperCase()}. TAKING YOU TO THE LIMBIC HINGE.`);
        location.hash = `voyage=limbic&dim=11&feel=${id}`;
        dispatchEvent(new CustomEvent('soma-where-open'));
        return true;
      }
      if (/^\/feel/i.test(said)) {
        echo(said);
        type("I DON'T KNOW THAT WORD YET. TRY: AFRAID, ANGRY, SAD, HAPPY, CALM, NUMB, ON EDGE, FOCUSED.");
        return true;
      }
    }
    const m = said.match(/^\/who\s+(u|scientist)\b/i);
    if (m) {
      echo(said);
      setWho(m[1].toLowerCase());
      type(`EXPLORING AS ${PROFILES[m[1].toLowerCase()].label}.`);
      return true;
    }
    return false;
  }

  function type(text, speed = 12) {
    typing = typing.then(() => new Promise(resolve => {
      let index = 0;
      const line = document.createElement('div');
      line.className = 'mother-line';
      log.append(line);
      const step = () => {
        line.textContent += text.slice(index, index + 3);
        teletype(text.slice(index, index + 3).replace(/\s/g, '').length);
        index += 3;
        log.scrollTop = log.scrollHeight;
        if (index < text.length) setTimeout(step, speed);
        else resolve();
      };
      step();
    }));
    return typing;
  }

  function sync() {
    const mode = modeSelect.value;
    write(STORAGE.mode, mode);
    write(STORAGE.notebook, notebookInput.value.trim());
    write(STORAGE.bridge, bridgeInput.value.trim());
    notebookInput.hidden = mode !== 'web';
    bridgeInput.hidden = mode !== 'api';
    button.hidden = mode === 'off';
    // off: no notebook, but she still opens (the explorer's MOTHER) for her own commands
  }

  modeSelect.value = read(STORAGE.mode, 'off');
  notebookInput.value = read(STORAGE.notebook, '') || DEFAULT_NOTEBOOK;
  bridgeInput.value = read(STORAGE.bridge, '');
  for (const control of [modeSelect, notebookInput, bridgeInput]) control.addEventListener('change', sync);
  loadHistory();
  sync();

  button.addEventListener('click', () => {
    terminal.hidden = !terminal.hidden;
    if (!terminal.hidden) {
      if (!log.textContent) {
        const context = getContext();
        type(`INTERFACE READY FOR INQUIRY.\nMODE: ${modeSelect.value.toUpperCase()}\nVIEW: ${context.levelLabel} / ${context.pathLabel} / LENS ${context.lensOn ? 'ON' : 'OFF'}`);
      }
      if (activeTab === 'shell') fitShell();
      else input.focus();
    }
  });
  terminal.querySelector('.mother-close').addEventListener('click', () => { voice.stop(); terminal.hidden = true; });
  terminal.addEventListener('keydown', event => { if (event.key === 'Escape') voice.stop(); });
  for (const tab of tabButtons) tab.addEventListener('click', () => showTab(tab.dataset.tab));
  shellConnect.addEventListener('click', () => connectShell());
  shellDisconnect.addEventListener('click', disconnectShell);
  profileSelect.addEventListener('change', () => { write(STORAGE.shellProfile, profileSelect.value); disconnectShell(); });
  log.addEventListener('click', event => {
    const run = event.target.closest('.mother-run-shell');
    if (run) openShell(run.dataset.command ?? '');
  });
  new ResizeObserver(() => fitShell()).observe(terminal);
  window.addEventListener('panel-resize', event => {
    if (!event.detail || event.detail.panel === terminal || event.target === terminal) fitShell();
  });
  input.addEventListener('keydown', event => {
    if (event.key === 'Enter') {
      event.preventDefault();
      form.requestSubmit();
    } else if (event.key === 'ArrowUp') {
      event.preventDefault();
      historyStep(-1);
    } else if (event.key === 'ArrowDown') {
      event.preventDefault();
      historyStep(1);
    } else if (event.key === 'Tab') {
      if (completeInput()) event.preventDefault();
    }
  });

  form.addEventListener('submit', async event => {
    event.preventDefault();
    const question = input.value.trim();
    if (!question) return;
    input.value = '';
    if (accessGate(question)) return;
    // ASK SHERLOCK (ISS-155): /sherlock, or the tick box; computed answers, no model
    const toSherlock = question.match(/^\/sherlock\b\s*(.*)$/i);
    let echoed = false;
    if (toSherlock || sherlockInput.checked) {
      const q = toSherlock ? toSherlock[1] || 'help' : question;
      const asked = document.createElement('div');
      asked.className = 'mother-line mother-question';
      asked.textContent = `> ${question}`;
      log.append(asked);
      echoed = true;
      let answer = await askSherlock(q, { base: import.meta.env?.BASE_URL ?? './' });
      if (!answer && liveInput.checked) answer = await askSherlockLive(q, { bridge: bridgeUrl() });
      if (answer) { log.append(sherlockHud(answer)); log.scrollTop = log.scrollHeight; trill(0.2); return; }
      if (toSherlock) { await type('SHERLOCK HAS NO READING FOR THAT. /sherlock help SAYS WHAT HE ANSWERS.'); return; }
      await type('SHERLOCK HAS NO READING FOR THAT; ASKING ON.');
    }
    if (question.startsWith('/') && handleCommand(question)) return;
    remember(question);
    voice.stop();
    const context = getContext();
    // the wandering chat: every question is a turn; a change of topic is a departure
    const { turn, departure } = thread.add(question, context, location.hash.slice(1));
    const parent = thread.parentOf(turn);
    const followUp = parent ? `\n\nThis follows an earlier question in the same conversation: "${parent.q}"` : '';
    const prompt = composePrompt(question, context) + followUp + (observatoryInput.checked ? observatoryInstruction() : '');
    if (!echoed) {
      const asked = document.createElement('div');
      asked.className = 'mother-line mother-question';
      asked.textContent = `> ${question}`;
      log.append(asked);
    }
    if (departure) {
      const d = document.createElement('div');
      d.className = 'mother-line mother-departure';
      d.textContent = `↳ NEW BRANCH: ${departure.from.toUpperCase()} → ${departure.to.toUpperCase()} (/path shows the way back)`;
      log.append(d);
      chirp('departure');
    }

    if (modeSelect.value === 'off') {
      await type('MOTHER HAS NO NOTEBOOK TO ASK. CHOOSE ONE IN THE LEVEL VIEW: FIELD CONTROLS, MOTHER: WEB (THE PUBLIC NOTEBOOK) OR API.');
      return;
    }

    if (modeSelect.value === 'web') {
      const url = notebookInput.value.trim();
      if (!/^https:\/\/notebook(lm)?\.google\.com\//.test(url)) {
        await type('NO PUBLIC NOTEBOOK SET. ADD ITS URL IN SETTINGS.');
        return;
      }
      try { await navigator.clipboard.writeText(prompt); } catch { /* clipboard blocked */ }
      window.open(url, '_blank', 'noopener');
      await type(observatoryInput.checked ? 'QUESTION COPIED WITH YOUR VIEW AND THE TOUR REQUEST.\nNOTEBOOK OPENED IN A NEW TAB: PASTE TO ASK.\nCOPY THE ANSWER BACK AND TYPE /play TO RUN ITS TOUR.' : 'QUESTION COPIED WITH YOUR VIEW.\nNOTEBOOK OPENED IN A NEW TAB: PASTE TO ASK.');
      return;
    }

    const bridge = bridgeUrl();
    await type('QUERYING...', 30);
    try {
      const response = await fetch(`${bridge}/ask`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ question, prompt, context, persona: persona(), compare: compareInput.checked, baseline_prompt: composeBaselinePrompt(question, context) }),
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error ?? `HTTP ${response.status}`);
      await typing;
      const section = (title, html, className = 'mother-answer') => {
        const block = document.createElement('div');
        block.className = className;
        block.innerHTML = `${title ? `<p class="mother-section">${title}</p>` : ''}${html}`;
        log.append(block);
        log.scrollTop = log.scrollHeight;
        return block;
      };
      const sources = list => (list?.length ? `<p class="mother-sources">SOURCES: ${list.map((title, index) => `[${index + 1}] ${escapeHtml(title)}`).join('; ')}</p>` : '');
      // Observatory: the soma-tour block is taken out of the prose and run, never rendered as code.
      const { prose, block } = extractTourBlock(data.answer ?? '');
      const answerTour = block ? resolveTour(parseTourBlock(block)) : null;
      // how the answer was made, one of the three (ISS-155): Sherlock's are COMPUTED; MOTHER's RETRIEVED, cited passages
      // of the public sources put into words; H-AL's GENERATED, from the private chats, the least checked
      const made = persona() === 'hal' ? 'H-AL // GENERATED: written by a language model from the chats; check it before acting on it'
        : 'MOTHER // RETRIEVED: the cited passages of the sources, put into words by a language model';
      section(data.diff ? `${persona() === 'hal' ? 'H-AL' : 'MOTHER'} / [T]-THEORY` : '', `<p class="mother-provenance">${made}</p>` + renderAnswer(prose || '(NO ANSWER)') + sources(data.citations));
      thread.answer(turn.id, prose);
      if (answerTour) {
        const row = section('', `<p class="mother-tour-line">TOUR: ${escapeHtml(answerTour.title)} (${answerTour.steps.length} STOP${answerTour.steps.length === 1 ? '' : 'S'}${answerTour.dropped.length ? `, ${answerTour.dropped.length} SKIPPED` : ''}) <button type="button" class="mother-tour-play">PLAY TOUR</button></p>`, 'mother-answer mother-tour');
        row.querySelector('.mother-tour-play').addEventListener('click', () => tourPlayer.play(answerTour));
      }
      if (data.diff) {
        lastDiff = data.diff;
        section('WHAT [T]-THEORY ADDS', renderAnswer(data.diff), 'mother-answer mother-diff');
        const baseline = document.createElement('details');
        baseline.className = 'mother-answer mother-baseline';
        baseline.innerHTML = `<summary>MAINSTREAM ANSWER (REFERENCE SOURCES)</summary>${renderAnswer(data.baseline?.answer ?? '')}${sources(data.baseline?.citations)}`;
        log.append(baseline);
      } else if (compareInput.checked) {
        await type('(NO BASELINE NOTEBOOK CONFIGURED: COMPARE SKIPPED)');
      }
      await type('[INTERPRETIVE / MAY ERR: CHECK THE CITED SOURCES]');
      const spoken = speakInput.checked ? voice.speak(prose, persona(), bridge) : Promise.resolve();
      if (answerTour && observatoryInput.checked) spoken.then(() => tourPlayer.play(answerTour));
    } catch (error) {
      // fetch() rejects with TypeError only when the bridge cannot be reached at all.
      if (error instanceof TypeError) await type('BRIDGE OFFLINE.\nSTART IT WITH apps/instrument/mother/run_bridge.ps1');
      else await type(`MOTHER ERROR: ${error.message}`);
    }
  });

  return {
    sync,
    open(prefill = '') {
      terminal.hidden = false;
      showTab('chat');
      if (!log.textContent) {
        const context = getContext();
        type(`INTERFACE READY FOR INQUIRY.\nMODE: ${modeSelect.value.toUpperCase()}\nVIEW: ${context.levelLabel} / ${context.pathLabel} / LENS ${context.lensOn ? 'ON' : 'OFF'}`);
      }
      if (prefill) input.value = prefill;
      input.focus();
      input.select();
    },
  };
}
