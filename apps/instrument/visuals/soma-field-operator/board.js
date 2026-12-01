// board.js: THE BOARD (board.html, ISS-144; the author, 1 Dec: "rather than X hundred items ... 6, some in progress, some
// on hold ... in neovim, and in a browser beside it, paired"). The kanban of the issues from the bridge (GET /board:
// sherlock/kanban.py over ISSUES.md and docs/agent/board.md); a card dragged to another column is moved (POST
// /board/move: the board's file changes, ISSUES.md never); a click opens the issue in usc-vim and shows the card's
// boxes (what needs the author marked DEV, UAT or RELEASE) and the chats' threads queued to it; the card usc-vim is on
// is lit here (GET /board/focus, polled). URL: ?bridge=http://127.0.0.1:8765
const params = new URLSearchParams(location.search);
const BRIDGE = (params.get('bridge') || localStorage.getItem('mother-bridge') || 'http://127.0.0.1:8765').replace(/\/$/, '');
const $ = id => document.getElementById(id);
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const status = s => { $('bd-status').textContent = s; };
const KIND = { DEV: 'dev', UAT: 'uat', RELEASE: 'rel' };

let data = null;
let focus = { iid: '', n: -1 };
let picked = '';

async function getJSON(path, body) {
  const r = await fetch(`${BRIDGE}${path}`, body ? { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) } : {});
  return r.json();
}

function badges(c) {
  const b = [`<span class="badge">${c.open} open</span>`];
  for (const [k, n] of Object.entries(c.author)) if (n) b.push(`<span class="badge ${KIND[k]}">${k} ${n}</span>`);
  if (c.threads.length) b.push(`<span class="badge">${c.threads.length} thread${c.threads.length > 1 ? 's' : ''}</span>`);
  return `<div class="badges">${b.join('')}</div>`;
}

function cardHTML(c, small = false) {
  return `<div class="card ${esc(c.products[0])}${c.iid === focus.iid ? ' focus' : ''}" draggable="true" data-iid="${c.iid}" tabindex="0">
    <span class="id">${c.iid}</span> <span class="t">${esc(small ? c.title.slice(0, 60) : c.title)}</span>
    ${small ? '' : (c.note ? `<div class="note">${esc(c.note)}</div>` : '') + badges(c)}</div>`;
}

function detail() {
  const c = data?.columns.flatMap(x => x.cards).find(x => x.iid === picked);
  if (!c) return '<p>Click a card: its open boxes and its chats here, and the issue opens in usc-vim.</p>';
  const boxes = c.boxes.map(b => `<li>${b.kind ? `<span class="k badge ${KIND[b.kind]}">${b.kind}</span>` : ''}${esc(b.text)}</li>`).join('');
  const threads = c.threads.map(t => `<li>${esc(t.stamp)} <b>${esc(t.id)}</b>: ${esc(t.topic)}</li>`).join('');
  return `<h3>${c.iid} · ${esc(c.status)}</h3><div>${esc(c.title)}</div>${c.note ? `<p class="note">${esc(c.note)}</p>` : ''}
    <p><b>Open boxes (${c.open})</b></p><ul>${boxes || '<li>none</li>'}</ul>
    <p><b>The chats' threads queued here (${c.threads.length})</b></p><ul>${threads || '<li>none</li>'}</ul>`;
}

function render() {
  const cols = data.columns;
  const main = cols.filter(c => !c.folded).map(c => {
    const over = c.limit && c.cards.length > c.limit;
    return `<section class="col" data-col="${c.id}"><h2>${esc(c.title.toUpperCase())}<span class="n${over ? ' over' : ''}">${c.cards.length}${c.limit ? `/${c.limit}` : ''}</span></h2>
      <div class="cards">${c.cards.map(x => cardHTML(x)).join('')}</div></section>`;
  }).join('');
  const side = cols.filter(c => c.folded).map(c => `<details ${c.id === 'backlog' ? '' : ''} data-col="${c.id}"><summary>${esc(c.title.toUpperCase())} (${c.cards.length})</summary>
      <div class="cards">${c.cards.map(x => cardHTML(x, true)).join('')}</div></details>`).join('');
  const open = [...document.querySelectorAll('.side details[open]')].map(d => d.dataset.col);
  $('bd-main').innerHTML = `${main}<section class="col side" data-col="backlog">${side}</section><section class="col"><h2>THE CARD</h2><div id="bd-detail">${detail()}</div></section>`;
  for (const id of open) document.querySelector(`.side details[data-col="${id}"]`)?.setAttribute('open', '');
  const n = id => cols.find(c => c.id === id).cards.length;
  $('bd-sum').textContent = `${n('doing')} in progress, ${n('next')} next, ${n('hold')} on hold, ${n('uat')} for UAT · ${n('backlog')} in the backlog`;
  if (data.warnings.length) status(data.warnings.join(' · '));
}

async function load() {
  try {
    data = await getJSON('/board');
    if (data.error) throw new Error(data.error);
    render();
    if (!data.warnings.length) status(`the board: ${data.file}, read ${data.generated}`);
    window.board = { ready: true, data };
  } catch (e) {
    status(`the bridge does not answer at ${BRIDGE} (start it: apps/instrument/mother, run_bridge): ${e.message}`);
    window.board = { ready: true, data: null, error: String(e) };
  }
}

async function pick(iid) {
  picked = iid;
  focus = { ...focus, iid };
  render();
  try {
    const r = await getJSON('/board/focus', { iid, from: 'board' });
    focus.n = r.n;
    const on = r.nvim === 'opened';
    $('bd-pair').textContent = on ? `usc-vim: ${iid} opened` : `usc-vim: ${r.nvim || 'not paired'}`;
    $('bd-pair').classList.toggle('on', on);
  } catch { /* the board still works alone */ }
}

async function move(iid, column) {
  const r = await getJSON('/board/move', { iid, column });
  status(r.ok ? `${iid}: ${r.from} → ${r.to}` : `not moved: ${r.error}`);
  await load();
}

$('bd-main').addEventListener('click', e => { const c = e.target.closest('.card'); if (c) pick(c.dataset.iid); });
$('bd-main').addEventListener('keydown', e => { const c = e.target.closest('.card'); if (c && e.key === 'Enter') pick(c.dataset.iid); });
$('bd-main').addEventListener('dragstart', e => { const c = e.target.closest('.card'); if (c) e.dataTransfer.setData('text/plain', c.dataset.iid); });
$('bd-main').addEventListener('dragover', e => { const col = e.target.closest('[data-col]'); if (col) { e.preventDefault(); col.classList.add('drop'); } });
$('bd-main').addEventListener('dragleave', e => e.target.closest('[data-col]')?.classList.remove('drop'));
$('bd-main').addEventListener('drop', e => {
  const col = e.target.closest('[data-col]');
  if (!col) return;
  e.preventDefault();
  col.classList.remove('drop');
  const iid = e.dataTransfer.getData('text/plain');
  if (iid && col.dataset.col !== 'done') move(iid, col.dataset.col);
});

// usc-vim's cursor: the card it is on, lit here
setInterval(async () => {
  try {
    const f = await getJSON('/board/focus');
    if (f.n !== focus.n) {
      focus = f;
      if (f.from === 'nvim') {
        picked = f.iid;
        render();
        document.querySelector(`.card[data-iid="${f.iid}"]`)?.scrollIntoView({ block: 'nearest' });
        $('bd-pair').textContent = `usc-vim: on ${f.iid}`;
        $('bd-pair').classList.add('on');
      }
    }
  } catch { /* no bridge */ }
}, 1000);
addEventListener('focus', load);
setInterval(load, 30000);
load();
