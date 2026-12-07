// board.js: THE BOARD (board.html, ISS-144). Two sides of one graph (the author, 1 Dec: "this is a normal kanban ...
// boring ... we have thoughts, and we can slice and spice and see what was originally said"):
//   ISSUES    the kanban of the issues (GET /board: sherlock/kanban.py over ISSUES.md and docs/agent/board.md); a
//             card dragged to another column is moved (POST /board/move), a click opens the issue in usc-vim
//   THOUGHTS  every chat thread (GET /board/thoughts), with its fate, topics, product and issue; a click shows what was
//             originally said (GET /board/said: the author's prompts, from the chat), its links narrow the slice
// A slice is a filter of tokens and a grouping, drawn as COLUMNS or as a GRAPH (the thoughts linked to their topics,
// issues and chats). Tokens (AND; a leading - negates): fate:queued product:USM topic:Televator issue:ISS-127
// chat:20261120 month:2026-11 column:doing need:dev status:OPEN, or a word. The slice is in the address
// (?side=&q=&by=&view=), so a view can be kept and sent. URL: ?bridge=http://127.0.0.1:8765
import cytoscape from 'cytoscape';

const params = new URLSearchParams(location.search);
const BRIDGE = (params.get('bridge') || localStorage.getItem('mother-bridge') || 'http://127.0.0.1:8765').replace(/\/$/, '');
const $ = id => document.getElementById(id);
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const status = s => { $('bd-status').textContent = s; };
const KIND = { DEV: 'dev', UAT: 'uat', RELEASE: 'rel' };
const FATES = ['untriaged', 'queued', 'parked', 'implemented', 'discarded'];
const FATE_TITLE = { untriaged: 'OPEN', queued: 'QUEUED', parked: 'PARKED', implemented: 'DONE', discarded: 'DROPPED' };
const GROUPS = { issues: ['column', 'product', 'status', 'need'], thoughts: ['fate', 'product', 'topic', 'issue', 'month', 'chat'] };
const CAP = 60;

const state = { side: params.get('side') || 'thoughts', q: params.get('q') || '', by: params.get('by') || '', view: params.get('view') || 'columns' };
let data = null;      // the issues board
let tdata = null;     // the thoughts
let focus = { iid: '', n: -1 };
let picked = '';      // an ISS-NNN or a thought's key
let cy = null;

async function getJSON(path, body) {
  const r = await fetch(`${BRIDGE}${path}`, body ? { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) } : {});
  return r.json();
}

// ---- the slice: tokens and groups, the same for both sides
// `concept:` was the old name of `topic:` (7 Dec, ISS-161): a slice saved before still works
function tokens(q) { return (q.match(/-?\w+:"[^"]*"|-?"[^"]*"|\S+/g) ?? []).map(t => t.replace(/"/g, '').replace(/^(-?)concept:/, '$1topic:')); }
const fields = {
  issues: c => ({ column: [c.column], product: c.products, status: [c.status], need: Object.entries(c.author).filter(([, n]) => n).map(([k]) => k.toLowerCase()),
    issue: [c.iid], text: `${c.iid} ${c.title} ${c.note}` }),
  thoughts: t => ({ fate: [t.fate], product: [t.product], topic: t.topics, issue: [t.issue].filter(Boolean), month: [t.date.slice(0, 7)],
    chat: [t.stamp, t.chat], text: `${t.id} ${t.topic} ${t.ref}` }),
};
function holds(tok, f) {
  if (tok.startsWith('-')) return !holds(tok.slice(1), f);
  const m = /^(\w+):(.*)$/.exec(tok);
  if (m && f[m[1]]) return f[m[1]].some(v => String(v).toLowerCase().includes(m[2].toLowerCase()));
  return f.text.toLowerCase().includes(tok.toLowerCase());
}
const passes = (item, side) => { const f = fields[side](item); return tokens(state.q).every(t => holds(t, f)); };
function groupOf(item, side, by) {
  const f = fields[side](item);
  const v = f[by] ?? [];
  return v.length ? v : ['(none)'];
}

// ---- the items
function issueItems() {
  return data.columns.flatMap(col => col.cards.map(c => ({ ...c, column: col.id })));
}
function columnsFor(side) {
  const by = state.by || (side === 'issues' ? 'column' : 'fate');
  const items = side === 'issues' ? issueItems() : tdata.thoughts;
  const shown = items.filter(x => passes(x, side));
  const groups = new Map();
  if (by === 'column' && side === 'issues') for (const c of data.columns) groups.set(c.id, []);
  if (by === 'fate') for (const f of FATES) groups.set(f, []);
  for (const x of shown) for (const g of groupOf(x, side, by)) { if (!groups.has(g)) groups.set(g, []); groups.get(g).push(x); }
  let cols = [...groups.entries()].map(([id, list]) => ({ id, list }));
  if (!['column', 'fate'].includes(by)) cols.sort((a, b) => b.list.length - a.list.length || String(a.id).localeCompare(b.id));
  if (by === 'month') cols.sort((a, b) => String(b.id).localeCompare(a.id));
  return { by, shown, cols };
}

// ---- drawing
function badges(c) {
  const b = [`<span class="badge">${c.open} open</span>`];
  for (const [k, n] of Object.entries(c.author)) if (n) b.push(`<span class="badge ${KIND[k]}">${k} ${n}</span>`);
  if (c.threads.length) b.push(`<span class="badge">${c.threads.length} thread${c.threads.length > 1 ? 's' : ''}</span>`);
  return `<div class="badges">${b.join('')}</div>`;
}
function issueCard(c) {
  return `<div class="card ${esc(c.products[0])}${c.iid === focus.iid || c.iid === picked ? ' focus' : ''}" draggable="true" data-iid="${c.iid}" tabindex="0">
    <span class="id">${c.iid}</span> <span class="t">${esc(c.title)}</span>${c.note ? `<div class="note">${esc(c.note)}</div>` : ''}${badges(c)}</div>`;
}
function thoughtCard(t) {
  const chips = [`<span class="badge fate-${t.fate}">${FATE_TITLE[t.fate] ?? t.fate}</span>`];
  if (t.issue) chips.push(`<span class="badge">${t.issue}</span>`);
  for (const c of t.topics.slice(0, 3)) chips.push(`<span class="badge">${esc(c)}</span>`);
  return `<div class="card thought ${esc(t.product)}${t.key === picked ? ' focus' : ''}" data-key="${esc(t.key)}" tabindex="0">
    <span class="id">${esc(t.date)}</span> <span class="t">${esc(t.topic)}</span><div class="badges">${chips.join('')}</div></div>`;
}
const chip = (tok, label) => `<button type="button" class="chip" data-tok="${esc(tok)}">${esc(label ?? tok)}</button>`;

async function thoughtDetail(t) {
  const links = [chip(`fate:${t.fate}`, FATE_TITLE[t.fate]), chip(`product:${t.product}`, t.product), ...t.topics.map(c => chip(`topic:${c}`, c)),
    t.issue ? chip(`issue:${t.issue}`, `${t.issue} ${t.issueTitle}`) : '', chip(`chat:${t.stamp}`, `the chat ${t.date}`), chip(`month:${t.date.slice(0, 7)}`, t.date.slice(0, 7))].join(' ');
  $('bd-detail').innerHTML = `<h3>${esc(t.id)} · ${esc(FATE_TITLE[t.fate] ?? t.fate)}</h3><div>${esc(t.topic)}</div>
    ${t.ref ? `<p class="note">${esc(t.ref)}</p>` : ''}<p class="links">${links}</p>
    <p><b>What was said</b> <small>(${esc(t.chat)}, prompts ${t.prompts.join(', ')})</small></p><div id="bd-said">reading the chat ...</div>`;
  try {
    // the same route as the graph's thought card (ISS-149, thought-card.js): the prompts with their place in the chat file
    const r = await getJSON(`/chats/thread?chat=${encodeURIComponent(t.stamp)}&thread=${encodeURIComponent(t.id)}`);
    if (picked !== t.key) return;
    $('bd-said').innerHTML = !r.error ? `<p class="note">${esc(r.file)}</p>` + (r.prompts.map(p => `<blockquote><small>${esc(p.time)} · #${p.index} · <span class="loc" title="click to copy">${esc(r.file)}:${p.line}</span></small><br>${esc(p.text)}</blockquote>`).join('') || '<p>none</p>')
      : `<p>${esc(r.error)}</p>`;
    for (const loc of $('bd-said').querySelectorAll('.loc')) loc.addEventListener('click', () => navigator.clipboard?.writeText(loc.textContent));
  } catch { $('bd-said').textContent = 'the bridge does not answer'; }
}
function issueDetail(c) {
  const boxes = c.boxes.map(b => `<li>${b.kind ? `<span class="k badge ${KIND[b.kind]}">${b.kind}</span>` : ''}${esc(b.text)}</li>`).join('');
  const threads = c.threads.map(t => `<li>${chip(`chat:${t.stamp}`, t.stamp)} <b>${esc(t.id)}</b>: ${esc(t.topic)}</li>`).join('');
  $('bd-detail').innerHTML = `<h3>${c.iid} · ${esc(c.status)}</h3><div>${esc(c.title)}</div>${c.note ? `<p class="note">${esc(c.note)}</p>` : ''}
    <p class="links">${chip(`issue:${c.iid}`, `its thoughts (THOUGHTS, issue:${c.iid})`)}</p>
    <p><b>Open boxes (${c.open})</b></p><ul>${boxes || '<li>none</li>'}</ul>
    <p><b>The chats' threads queued here (${c.threads.length})</b></p><ul>${threads || '<li>none</li>'}</ul>`;
}
function detail() {
  if (state.side === 'issues') {
    const c = data && issueItems().find(x => x.iid === picked);
    if (c) return issueDetail(c);
  } else {
    const t = tdata?.thoughts.find(x => x.key === picked);
    if (t) return thoughtDetail(t);
  }
  $('bd-detail').innerHTML = state.side === 'issues'
    ? '<p>Click a card: its open boxes and its chats here, and the issue opens in usc-vim. Drag a card to move it.</p>'
    : '<p>Click a thought: what was originally said, and its links (a topic, the issue, the chat) to narrow the slice.</p>';
}

function drawColumns(cols, side) {
  const issueCol = id => data.columns.find(c => c.id === id);
  return cols.map(({ id, list }) => {
    const ic = side === 'issues' && (state.by || 'column') === 'column' ? issueCol(id) : null;
    const title = ic ? ic.title.toUpperCase() : side === 'thoughts' && (state.by || 'fate') === 'fate' ? FATE_TITLE[id] : String(id);
    const over = ic?.limit && list.length > ic.limit;
    const shown = list.slice(0, CAP).map(x => side === 'issues' ? issueCard(x) : thoughtCard(x)).join('');
    const more = list.length > CAP ? `<div class="more">+ ${list.length - CAP} more: narrow the slice</div>` : '';
    return `<section class="col" data-col="${esc(id)}"><h2>${esc(title)}<span class="n${over ? ' over' : ''}">${list.length}${ic?.limit ? `/${ic.limit}` : ''}</span></h2>
      <div class="cards">${shown}${more}</div></section>`;
  }).join('');
}

function drawGraph(shown, side) {
  const els = [], seen = new Set();
  const node = (id, label, kind) => { if (!seen.has(id)) { seen.add(id); els.push({ data: { id, label, kind } }); } };
  const edge = (a, b) => els.push({ data: { id: `${a}->${b}`, source: a, target: b } });
  for (const x of shown.slice(0, 400)) {
    if (side === 'thoughts') {
      node(x.key, x.id, `t-${x.fate}`);
      if (x.issue) { node(x.issue, x.issue, 'issue'); edge(x.key, x.issue); }
      for (const c of x.topics) { node(`c:${c}`, c, 'topic'); edge(x.key, `c:${c}`); }
      node(`chat:${x.stamp}`, x.date, 'chat'); edge(x.key, `chat:${x.stamp}`);
    } else {
      node(x.iid, x.iid, `i-${x.column}`);
      for (const t of x.threads) { node(`chat:${t.stamp}`, t.stamp.slice(0, 8), 'chat'); edge(x.iid, `chat:${t.stamp}`); }
    }
  }
  if (cy) cy.destroy();
  cy = cytoscape({ container: $('bd-graph'), elements: els, layout: { name: 'cose', animate: false, nodeRepulsion: 6000, idealEdgeLength: 60 },
    style: [
      { selector: 'node', style: { label: 'data(label)', color: '#c9d4f2', 'font-size': 8, 'font-family': 'Space Mono, monospace', width: 10, height: 10, 'background-color': '#5ee7ff' } },
      { selector: 'node[kind = "topic"]', style: { 'background-color': '#ffd166', width: 18, height: 18, 'font-size': 10, color: '#ffd166' } },
      { selector: 'node[kind = "issue"]', style: { 'background-color': '#7dffb2', shape: 'round-rectangle', width: 22, height: 14, color: '#7dffb2' } },
      { selector: 'node[kind = "chat"]', style: { 'background-color': '#9fb4ff', shape: 'diamond', width: 12, height: 12 } },
      { selector: 'node[kind = "t-implemented"]', style: { 'background-color': '#3fae7a' } },
      { selector: 'node[kind = "t-discarded"]', style: { 'background-color': '#555b70' } },
      { selector: 'node[kind = "t-parked"]', style: { 'background-color': '#9fb4ff' } },
      { selector: 'edge', style: { width: 0.6, 'line-color': '#24304d' } },
      { selector: ':selected', style: { 'border-width': 2, 'border-color': '#ffd166' } },
    ] });
  cy.on('tap', 'node', e => {
    const { id, kind } = e.target.data();
    if (kind === 'topic') return addToken(`topic:${id.slice(2)}`);
    if (kind === 'chat') return addToken(`chat:${id.slice(5)}`);
    if (kind === 'issue' && side === 'thoughts') return addToken(`issue:${id}`);
    if (side === 'issues') return pick(id);
    picked = id; detail();
  });
}

function render() {
  const side = state.side;
  if ((side === 'issues' && !data) || (side === 'thoughts' && !tdata)) return;
  const { by, shown, cols } = columnsFor(side);
  $('bd-by').innerHTML = GROUPS[side].map(g => `<option${g === by ? ' selected' : ''}>${g}</option>`).join('');
  for (const b of document.querySelectorAll('[data-side]')) b.classList.toggle('on', b.dataset.side === side);
  for (const b of document.querySelectorAll('[data-view]')) b.classList.toggle('on', b.dataset.view === state.view);
  const main = state.view === 'graph' ? `<section class="col wide"><div id="bd-graph"></div></section>` : `<div class="cols">${drawColumns(cols, side)}</div>`;
  $('bd-main').innerHTML = `${main}<section class="col card-col"><h2>${side === 'issues' ? 'THE CARD' : 'THE THOUGHT'}</h2><div id="bd-detail"></div></section>`;
  if (state.view === 'graph') drawGraph(shown, side);
  detail();
  const total = side === 'issues' ? issueItems().length : tdata.thoughts.length;
  $('bd-sum').textContent = side === 'issues'
    ? `${shown.length} of ${total} issues · ${data.columns.find(c => c.id === 'doing').cards.length} in progress (limit ${data.limits.doing})`
    : `${shown.length} of ${total} thoughts${tdata.private ? ` (${tdata.private} personal, not listed)` : ''} · in ${cols.filter(c => c.list.length).length} groups by ${by}`;
  const u = new URL(location.href);
  for (const k of ['side', 'q', 'by', 'view']) { if (state[k]) u.searchParams.set(k, state[k]); else u.searchParams.delete(k); }
  history.replaceState(null, '', u);
  window.board = { ready: true, data, tdata, state: { ...state }, shown: shown.length };
}

function addToken(tok) {
  const have = tokens(state.q);
  if (!have.includes(tok)) state.q = [...have, tok.includes(' ') ? tok.replace(/:(.*)$/, ':"$1"') : tok].join(' ');
  if (tok.startsWith('issue:') && state.side === 'issues') state.side = 'thoughts';
  $('bd-q').value = state.q;
  picked = '';
  render();
}

async function load() {
  try {
    const [b, t] = await Promise.all([getJSON('/board'), getJSON('/board/thoughts')]);
    if (b.error) throw new Error(b.error);
    if (t.error) throw new Error(t.error);
    data = b; tdata = t;
    render();
    status(data.warnings.length ? data.warnings.join(' · ') : `the board: ${data.file}, read ${data.generated}`);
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
  data = await getJSON('/board');
  render();
}

// ---- the controls
$('bd-q').value = state.q;
$('bd-q').addEventListener('input', () => { state.q = $('bd-q').value; render(); });
$('bd-by').addEventListener('change', () => { state.by = $('bd-by').value; render(); });
$('bd-tools').addEventListener('click', e => {
  const s = e.target.closest('[data-side]'), v = e.target.closest('[data-view]');
  if (s) { state.side = s.dataset.side; state.by = ''; picked = ''; render(); }
  if (v) { state.view = v.dataset.view; render(); }
  if (e.target.closest('#bd-clear')) { state.q = ''; $('bd-q').value = ''; render(); }
});
$('bd-main').addEventListener('click', e => {
  const t = e.target.closest('.chip');
  if (t) return addToken(t.dataset.tok);
  const c = e.target.closest('.card');
  if (!c) return;
  if (c.dataset.iid) return pick(c.dataset.iid);
  picked = c.dataset.key; render();
});
$('bd-main').addEventListener('keydown', e => { const c = e.target.closest('.card'); if (c && e.key === 'Enter') c.click(); });
$('bd-main').addEventListener('dragstart', e => { const c = e.target.closest('.card[data-iid]'); if (c) e.dataTransfer.setData('text/plain', c.dataset.iid); });
$('bd-main').addEventListener('dragover', e => { const col = e.target.closest('[data-col]'); if (col && state.side === 'issues') { e.preventDefault(); col.classList.add('drop'); } });
$('bd-main').addEventListener('dragleave', e => e.target.closest('[data-col]')?.classList.remove('drop'));
$('bd-main').addEventListener('drop', e => {
  const col = e.target.closest('[data-col]');
  if (!col || state.side !== 'issues' || (state.by || 'column') !== 'column') return;
  e.preventDefault();
  col.classList.remove('drop');
  const iid = e.dataTransfer.getData('text/plain');
  if (iid && col.dataset.col !== 'done') move(iid, col.dataset.col);
});

// usc-vim's cursor: the issue it is on, lit here
setInterval(async () => {
  try {
    const f = await getJSON('/board/focus');
    if (f.n !== focus.n) {
      focus = f;
      if (f.from === 'nvim' && state.side === 'issues') {
        picked = f.iid;
        render();
        document.querySelector(`.card[data-iid="${f.iid}"]`)?.scrollIntoView({ block: 'nearest' });
        $('bd-pair').textContent = `usc-vim: on ${f.iid}`;
        $('bd-pair').classList.add('on');
      }
    }
  } catch { /* no bridge */ }
}, 1000);
setInterval(async () => { if (state.side === 'issues') { try { data = await getJSON('/board'); render(); } catch { /* no bridge */ } } }, 30000);
load();
