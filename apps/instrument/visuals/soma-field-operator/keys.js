// keys.js: THE KEYS (keys.html; the neovim-rice chat's glass cockpit, on a tablet; ISS-144). The author, 30 Nov: "i have
// 3 tablets, plus notebook plus main screen. why not have a view for a simple button interface? ... a tablet becomes a
// 32 button". The same decks as the Stream Deck XLs (U.Dot/streamdeck writes them; the bridge serves them at
// /keys/layout): the PFD that never changes, or the MFD whose four keys down the right edge choose its page. A tap sends
// that key into the running usc-vim through the bridge (POST /keys: only a key on a deck can be sent; local only).
// Not the remix deck (deck.js, ISS-118).
// URL: ?deck=pfd | mfd [&page=LEAN LOGIC] [&bridge=http://127.0.0.1:8765]

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const BRIDGE = (params.get('bridge') || localStorage.getItem('mother-bridge') || 'http://127.0.0.1:8765').replace(/\/$/, '');
const MFD_PAGES = ['BUILD AND GIT', 'LEAN LOGIC', 'LEAN TYPES', 'MARKDOWN'];
let layout = null;
let mode = params.get('deck') === 'mfd' ? 'mfd' : 'pfd';
let page = MFD_PAGES.includes(params.get('page')) ? params.get('page') : MFD_PAGES[0];

const status = text => { $('dk-status').textContent = text; };
const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

function draw() {
  const deckId = mode === 'pfd' ? 'PFD' : page;
  const deck = layout.decks.find(d => d.id === deckId);
  const byAt = new Map(deck.keys.map(k => [k.at, k]));
  $('dk-name').textContent = deck.name;
  $('dk-pfd').classList.toggle('off', mode !== 'pfd');
  $('dk-mfd').classList.toggle('off', mode !== 'mfd');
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
  send(b);
});
$('dk-pfd').onclick = () => { mode = 'pfd'; draw(); };
$('dk-mfd').onclick = () => { mode = 'mfd'; draw(); };
$('dk-full').onclick = () => document.documentElement.requestFullscreen?.().catch(() => {});

window.keysDeck = { ready: false, last: null, error: null, get mode() { return mode; }, get page() { return page; } };
fetch(`${BRIDGE}/keys/layout`).then(r => r.json()).then(j => {
  if (!j.ok) throw new Error(j.error);
  layout = j;
  draw();
}).catch(e => {
  window.keysDeck.error = String(e.message || e);
  status(`no decks: ${window.keysDeck.error} (the bridge at ${BRIDGE}; the decks from python U.Dot/streamdeck/usc_vim_decks.py)`);
}).finally(() => { window.keysDeck.ready = true; });
