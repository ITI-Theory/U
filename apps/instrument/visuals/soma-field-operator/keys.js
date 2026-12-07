// keys.js: THE KEYS (keys.html; the neovim-rice chat's glass cockpit, on a tablet; ISS-144). The author, 30 Nov: "i have
// 3 tablets, plus notebook plus main screen. why not have a view for a simple button interface? ... a tablet becomes a
// 32 button". The same decks as the Stream Deck XLs (U.Dot/streamdeck writes them; the bridge serves them at
// /keys/layout): the PFD that never changes, or the MFD whose four keys down the right edge choose its page. A tap sends
// that key into the running usc-vim through the bridge (POST /keys: only a key on a deck can be sent; local only).
// Not the remix deck (deck.js, ISS-118).
// The USM deck (?deck=usm; the author: "the keys drive USM too"): the Soma Machine's own keys, sent on the screens'
// channel (soma-screens, every window of the machine in this browser; no bridge): the levels, ▲ and ▼ (it follows
// the level the machine is on), POKE at three strengths, the field's FX, the cockpit camera.
// URL: ?deck=pfd | mfd | usm [&page=LEAN LOGIC] [&bridge=http://127.0.0.1:8765]

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const BRIDGE = (params.get('bridge') || localStorage.getItem('mother-bridge') || 'http://127.0.0.1:8765').replace(/\/$/, '');
const MFD_PAGES = ['BUILD AND GIT', 'LEAN LOGIC', 'LEAN TYPES', 'MARKDOWN'];
let layout = null;
let mode = ['mfd', 'usm'].includes(params.get('deck')) ? params.get('deck') : 'pfd';
// the levels, smallest first (vessel-forms.js's order, the elevator's)
const LEVELS = ['quantum-foam', 'string-boundary', 'nuclear', 'atomic', 'molecular', 'cellular-synaptic', 'whole-brain-cemi', 'human-vertebrate',
  'animal-swarm', 'society-city', 'geological', 'planetary', 'orbital-system', 'stellar', 'compact-object', 'galactic-disc', 'galactic-halo',
  'galaxy-cluster', 'cosmic-filaments', 'observable-universe', 'cosmic-web'];
const levelKey = (label, level) => ({ label, group: 'floor', send: { type: 'set', params: { level } }, level });
const USM = {
  '0,0': levelKey('QUANTUM\nFOAM', 'quantum-foam'), '1,0': levelKey('ATOM', 'atomic'), '2,0': levelKey('MOLECULE', 'molecular'), '3,0': levelKey('CELL', 'cellular-synaptic'),
  '4,0': levelKey('BRAIN', 'whole-brain-cemi'), '5,0': levelKey('HUMAN', 'human-vertebrate'), '6,0': levelKey('SWARM', 'animal-swarm'), '7,0': levelKey('CITY', 'society-city'),
  '0,1': levelKey('EARTH', 'geological'), '1,1': levelKey('PLANET', 'planetary'), '2,1': levelKey('SOLAR\nSYSTEM', 'orbital-system'), '3,1': levelKey('STAR', 'stellar'),
  '4,1': levelKey('PULSAR', 'compact-object'), '5,1': levelKey('GALAXY', 'galactic-disc'), '6,1': levelKey('CLUSTER', 'galaxy-cluster'), '7,1': levelKey('COSMIC\nWEB', 'cosmic-web'),
  '0,2': { label: 'POKE\nSOFT', group: 'poke', send: { type: 'poke', strength: 0.3 } }, '1,2': { label: 'POKE', group: 'poke', send: { type: 'poke', strength: 0.6 } },
  '2,2': { label: 'POKE\nHARD', group: 'poke', send: { type: 'poke', strength: 1 } },
  '4,2': { label: 'FIELD\nOFF', group: 'fx', send: { type: 'fx', value: 0 } }, '5,2': { label: 'FIELD\nHALF', group: 'fx', send: { type: 'fx', value: 0.5 } },
  '6,2': { label: 'FIELD\nFULL', group: 'fx', send: { type: 'fx', value: 1 } },
  '0,3': { label: '▼\nSMALLER', group: 'step', step: -1 }, '1,3': { label: '▲\nLARGER', group: 'step', step: 1 },
  '6,3': { label: 'CAMERA\nOUTSIDE', group: 'camera', send: { type: 'camera', mode: 'external' } },
  '7,3': { label: 'CAMERA\nFOLLOWS', group: 'camera', send: { type: 'camera', mode: 'follow' } },
};
const USM_COLOURS = { floor: '#5ee7ff', poke: '#ffd166', fx: '#b388ff', step: '#56f0a2', camera: '#ff9f43' };
// the screens' channel: what the machine shows (its level), and where the USM deck's keys go
const channel = 'BroadcastChannel' in globalThis ? new BroadcastChannel('soma-screens') : null;
const me = `keys-${Math.random().toString(36).slice(2)}`;
let levelNow = null;
channel?.addEventListener('message', ({ data }) => {
  if (data?.type === 'view' && typeof data.shared === 'string') levelNow = new URLSearchParams(data.shared).get('level') ?? levelNow;
  if (data?.type === 'set' && data.params?.level) levelNow = data.params.level;
  if (mode === 'usm') $('dk-name').textContent = `the Soma Machine${levelNow ? `: ${levelNow}` : ''}`;
});
const tell = message => {
  const m = { ...message, from: me, mid: `${me}-${Math.random().toString(36).slice(2, 10)}` };
  channel?.postMessage(m);
  window.keysDeck.told.push(m);
  return m;
};
let page = MFD_PAGES.includes(params.get('page')) ? params.get('page') : MFD_PAGES[0];

const status = text => { $('dk-status').textContent = text; };
const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

function drawUsm() {
  $('dk-name').textContent = `the Soma Machine${levelNow ? `: ${levelNow}` : ''}`;
  const cells = [];
  for (let r = 0; r < 4; r++) for (let c = 0; c < 8; c++) {
    const k = USM[`${c},${r}`];
    if (!k) { cells.push('<div class="key empty"></div>'); continue; }
    cells.push(`<button type="button" class="key" style="--c:${USM_COLOURS[k.group]}" data-usm="${c},${r}"><span class="band">${esc(k.group.toUpperCase())}</span>`
      + `<span class="label">${esc(k.label)}</span>${k.level ? `<span class="hint">${esc(k.level)}</span>` : ''}</button>`);
  }
  $('dk-grid').innerHTML = cells.join('');
}

function draw() {
  $('dk-usm').classList.toggle('off', mode !== 'usm');
  if (mode === 'usm') { drawUsm(); return keepAddress(); }
  if (!layout) { $('dk-grid').innerHTML = ''; status('no decks from the bridge: the USM deck works without it'); return keepAddress(); }
  const deckId = mode === 'pfd' ? 'PFD' : page;
  const deck = layout.decks.find(d => d.id === deckId);
  const byAt = new Map(deck.keys.map(k => [k.at, k]));
  $('dk-name').textContent = deck.name;
  const cells = [];
  for (let r = 0; r < 4; r++) for (let c = 0; c < 8; c++) {
    const at = `${c},${r}`;
    if (mode === 'mfd' && c === 7) {
      const p = MFD_PAGES[r];
      cells.push(`<button type="button" class="key page${p === page ? ' here' : ''}" data-page="${esc(p)}"><span class="band">PAGE</span><span class="label">${esc((p === page ? '> ' : '') + p.replace(' AND ', '\n& ').replace('LEAN ', 'LEAN\n'))}</span></button>`);
      continue;
    }
    const k = byAt.get(at);
    if (!k) { cells.push('<div class="key empty"></div>'); continue; }
    const colour = layout.colours[k.group] ?? '#5ee7ff';
    cells.push(`<button type="button" class="key" style="--c:${colour}" data-deck="${esc(deckId)}" data-at="${at}"><span class="band">${esc(k.group.toUpperCase())}</span>`
      + (k.symbol ? `<span class="symbol">${esc(k.symbol)}</span>` : '')
      + `<span class="label">${esc(k.symbol ? k.label.toUpperCase() : k.label)}</span>${k.hint && !k.symbol ? `<span class="hint">${esc(k.hint)}</span>` : ''}</button>`);
  }
  $('dk-grid').innerHTML = cells.join('');
  keepAddress();
}

function keepAddress() {
  $('dk-pfd').classList.toggle('off', mode !== 'pfd');
  $('dk-mfd').classList.toggle('off', mode !== 'mfd');
  const q = new URLSearchParams(location.search);
  q.set('deck', mode);
  if (mode === 'mfd') q.set('page', page); else q.delete('page');
  history.replaceState(null, '', `${location.pathname}?${q}`);
}

async function send(button) {
  const { deck, at } = button.dataset;
  button.classList.add('sent');
  setTimeout(() => button.classList.remove('sent'), 180);
  try {
    const r = await fetch(`${BRIDGE}/keys`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ deck, at }) });
    const j = await r.json();
    button.classList.toggle('failed', !j.ok);
    status(j.ok ? `sent: ${j.sent}` : `not sent: ${j.error}`);
    window.keysDeck.last = j;
  } catch {
    button.classList.add('failed');
    status(`the bridge does not answer at ${BRIDGE} (start it: apps/instrument/mother, run_bridge)`);
  }
}

$('dk-grid').addEventListener('click', ev => {
  const b = ev.target.closest('button.key');
  if (!b) return;
  if (b.dataset.page) { page = b.dataset.page; draw(); return; }
  if (b.dataset.usm) { usmKey(b); return; }
  send(b);
});
function usmKey(button) {
  const k = USM[button.dataset.usm];
  button.classList.add('sent');
  setTimeout(() => button.classList.remove('sent'), 180);
  if (k.step) {
    const i = Math.max(0, LEVELS.indexOf(levelNow ?? 'human-vertebrate'));
    const next = LEVELS[Math.max(0, Math.min(LEVELS.length - 1, i + k.step))];
    tell({ type: 'set', params: { level: next } });
    levelNow = next;
  } else {
    tell(k.send);
    if (k.level) levelNow = k.level;
  }
  status(channel ? `told the machine: ${k.label.replace('\n', ' ').toLowerCase()}${levelNow ? ` (now ${levelNow})` : ''}` : 'this browser has no channel to the machine');
  $('dk-name').textContent = `the Soma Machine${levelNow ? `: ${levelNow}` : ''}`;
}
$('dk-usm').onclick = () => { mode = 'usm'; draw(); };
$('dk-pfd').onclick = () => { mode = 'pfd'; draw(); };
$('dk-mfd').onclick = () => { mode = 'mfd'; draw(); };
$('dk-full').onclick = () => document.documentElement.requestFullscreen?.().catch(() => {});

window.keysDeck = { ready: false, last: null, error: null, told: [], get mode() { return mode; }, get page() { return page; }, get floor() { return levelNow; } };
if (mode === 'usm') draw();
fetch(`${BRIDGE}/keys/layout`).then(r => r.json()).then(j => {
  if (!j.ok) throw new Error(j.error);
  layout = j;
  if (mode !== 'usm') draw();
}).catch(e => {
  window.keysDeck.error = String(e.message || e);
  if (mode !== 'usm') status(`no decks: ${window.keysDeck.error} (the bridge at ${BRIDGE}; the decks from python U.Dot/streamdeck/usc_vim_decks.py)`);
}).finally(() => { window.keysDeck.ready = true; });
