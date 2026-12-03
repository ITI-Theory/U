// graph.js: THE DEVELOPMENT GRAPH (graph.html; ISS-136, author 29 Nov: "the master T-Theory development graph,
// including dead ends"; the chats' drift-branches: "a graph of thoughts"). Every public thread of the USF, USM and
// USC chats placed by the month it was first said, coloured by what became of it (built, queued, parked, a dead
// end), joined to the issue or the artefact it went to; the papers' refuted claims and their repairs. The data is
// sherlock/devgraph.py's (make -C sherlock devgraph -> public/model/development.json); the layout ours (months
// across, the products in bands), the drawing Cytoscape.js's. A record of the work, not a claim about the theory.
// URL: ?product=USM&fate=queued&find=voyage; the network: ?view=network, one chat: ?chat=20261130_182800

import cytoscape from 'cytoscape';
import { networkView } from './graph-network.js';
import { brainView } from './graph-brain.js';
import { thoughtCardHtml, wireThoughtCard, threadListHtml, injectThoughtCardStyles } from './thought-card.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const FATE = {
  implemented: { colour: '#56f0a2', name: 'BUILT' },
  queued: { colour: '#4d9bff', name: 'QUEUED' },
  parked: { colour: '#9aa3ad', name: 'PARKED' },
  discarded: { colour: '#ff4d6d', name: 'A DEAD END' },
  refuted: { colour: '#ff4d6d', name: 'REFUTED' },
  repaired: { colour: '#f6c75a', name: 'REPAIRED' },
};
const KIND = { issue: '#ff9f43', artefact: '#b388ff', document: '#b388ff' };
const BAND = { USF: 0, USM: 1, USC: 2 };
const COL = 260, ROW = 34, ROWS = 18, SUB = 130, BAND_H = ROWS * ROW * 1.6 + 260;

async function main() {
const data = await (await fetch('./model/development.json')).json();
if (params.get('view') === 'brain') {
  $('dg-back').onclick = () => { location.href = './index.html'; };
  brainView(data, params, $);
  return;
}
if (params.get('view') === 'network' || params.get('chat')) {
  $('dg-back').onclick = () => { location.href = './index.html'; };
  networkView(data, params, $);
  return;
}
const months = [...new Set(data.nodes.filter(n => n.kind === 'idea').map(n => n.month))].sort();
const monthName = m => new Date(`${m.slice(0, 4)}-${m.slice(4)}-01T00:00:00Z`).toLocaleString('en-GB', { month: 'short', year: 'numeric', timeZone: 'UTC' });

// the layout: an idea in its month's column, in its product's band, stacked 18 deep then wrapped (a busy month is
// wider); an issue or artefact to the right of the ideas that went to it; a claim under its paper
const pos = new Map();
const stack = new Map();
const ideasOf = data.nodes.filter(n => n.kind === 'idea');
const width = months.map(m => Math.max(1, ...Object.keys(BAND).map(p => Math.ceil(ideasOf.filter(n => n.month === m && n.product === p).length / ROWS)))) ;
const left = width.reduce((a, w, k) => (a.push(k ? a[k - 1] + width[k - 1] * SUB + COL * 0.7 : 0), a), []);
const monthX = m => left[Math.max(0, months.indexOf(m))];
for (const n of ideasOf) {
  const key = `${n.month}|${n.product}`;
  const k = stack.get(key) ?? 0;
  stack.set(key, k + 1);
  pos.set(n.id, { x: monthX(n.month) + Math.floor(k / ROWS) * SUB, y: BAND[n.product] * BAND_H + (k % ROWS) * ROW * 1.6 });
}
const into = new Map();
for (const e of data.edges) {
  if (!into.has(e.to)) into.set(e.to, []);
  into.get(e.to).push(e.from);
}
for (let pass = 0; pass < 3; pass++) {
  for (const n of data.nodes) {
    if (pos.has(n.id) || n.kind === 'idea') continue;
    const from = (into.get(n.id) ?? []).map(id => pos.get(id)).filter(Boolean);
    if (from.length) {
      const x = Math.max(...from.map(p => p.x)) + COL * 0.55;
      const y = from.reduce((s, p) => s + p.y, 0) / from.length;
      pos.set(n.id, { x, y });
    } else if (n.kind === 'issue' && n.month) {
      pos.set(n.id, { x: monthX(n.month) + COL * 0.55, y: 3 * BAND_H });
    }
  }
}
// the papers and their claims: a row of their own under the bands
let docX = 0;
for (const n of data.nodes.filter(n => n.kind === 'document')) {
  pos.set(n.id, { x: docX, y: 3.2 * BAND_H });
  const claims = data.edges.filter(e => e.from === n.id).map(e => e.to);
  claims.forEach((c, k) => {
    pos.set(c, { x: docX + (k % 3) * 90, y: 3.2 * BAND_H + 70 + Math.floor(k / 3) * 46 });
    for (const r of data.edges.filter(e => e.from === c && e.kind === 'repaired')) pos.set(r.to, { x: docX + (k % 3) * 90 + 45, y: 3.2 * BAND_H + 92 + Math.floor(k / 3) * 46 });
  });
  docX += 320;
}
for (const n of data.nodes) if (!pos.has(n.id)) pos.set(n.id, { x: -COL, y: 3 * BAND_H });

const colour = n => FATE[n.fate]?.colour ?? KIND[n.kind] ?? '#5ee7ff';
const elements = [
  ...data.nodes.map(n => ({ group: 'nodes', data: { ...n, colour: colour(n), short: n.label.length > 26 ? `${n.label.slice(0, 25)}…` : n.label }, position: pos.get(n.id) })),
  ...data.edges.filter(e => pos.has(e.from) && pos.has(e.to)).map((e, k) => ({ group: 'edges', data: { id: `e${k}`, source: e.from, target: e.to, kind: e.kind } })),
];
// the month rulers and the bands' names (fixed nodes, not part of the record)
months.forEach((m, k) => elements.push({ group: 'nodes', data: { id: `month:${m}`, label: monthName(m), short: monthName(m), kind: 'ruler' }, position: { x: left[k] + 55, y: -120 }, locked: true, selectable: false }));
for (const [p, b] of Object.entries(BAND)) elements.push({ group: 'nodes', data: { id: `band:${p}`, label: p, short: p, kind: 'band' }, position: { x: -COL * 0.9, y: b * BAND_H }, locked: true, selectable: false });
elements.push({ group: 'nodes', data: { id: 'band:papers', label: 'THE PAPERS: refuted claims and repairs', short: 'THE PAPERS', kind: 'band' }, position: { x: -COL * 0.9, y: 3.2 * BAND_H }, locked: true, selectable: false });

const cy = cytoscape({
  container: $('dg-view'),
  elements,
  layout: { name: 'preset' },
  wheelSensitivity: 0.25,
  minZoom: 0.02,
  maxZoom: 3,
  style: [
    { selector: 'node', style: { 'background-color': 'data(colour)', width: 14, height: 14, label: 'data(short)', color: '#e8eefc', 'font-family': 'Space Mono, monospace', 'font-size': 9, 'text-valign': 'center', 'text-halign': 'right', 'text-margin-x': 5, 'min-zoomed-font-size': 7 } },
    { selector: 'node[kind = "issue"]', style: { shape: 'round-rectangle', width: 22, height: 12 } },
    { selector: 'node[kind = "artefact"], node[kind = "document"]', style: { shape: 'diamond', width: 20, height: 20, 'font-size': 11 } },
    { selector: 'node[kind = "claim"]', style: { shape: 'triangle', width: 10, height: 10, 'font-size': 7 } },
    { selector: 'node[kind = "ruler"]', style: { 'background-opacity': 0, color: '#5ee7ff', 'font-size': 26, 'text-halign': 'center', 'font-weight': 700 } },
    { selector: 'node[kind = "band"]', style: { 'background-opacity': 0, color: '#5ee7ff', 'font-size': 40, 'text-halign': 'center', 'font-weight': 700 } },
    { selector: 'edge', style: { width: 1, 'line-color': '#3b4a63', 'curve-style': 'bezier', 'target-arrow-shape': 'triangle', 'target-arrow-color': '#3b4a63', 'arrow-scale': 0.6, opacity: 0.55 } },
    { selector: 'edge[kind = "lineage"]', style: { 'line-style': 'dashed' } },
    { selector: 'edge[kind = "refuted"]', style: { 'line-color': '#ff4d6d', 'target-arrow-color': '#ff4d6d' } },
    { selector: 'edge[kind = "repaired"]', style: { 'line-color': '#f6c75a', 'target-arrow-color': '#f6c75a' } },
    { selector: '.dim', style: { opacity: 0.08 } },
    { selector: '.hit', style: { 'border-width': 3, 'border-color': '#ffffff', width: 22, height: 22, 'font-size': 13, 'z-index': 10 } },
    { selector: ':selected', style: { 'border-width': 3, 'border-color': '#ffd166' } },
  ],
});

// ---------------------------------------------------------------- the panel: filters, search, what a node is
const counts = data.nodes.reduce((c, n) => ((c[n.fate ?? n.kind] = (c[n.fate ?? n.kind] ?? 0) + 1), c), {});
$('dg-legend').innerHTML = Object.entries(FATE).map(([k, f]) =>
  `<label><input type="checkbox" data-fate="${k}" checked /> <i style="background:${f.colour}"></i>${f.name} (${counts[k] ?? 0})</label>`).join('')
  + `<label><input type="checkbox" data-fate="issue" checked /> <i style="background:${KIND.issue}"></i>ISSUES (${counts.issue ?? 0})</label>`;
const products = new Set(['USF', 'USM', 'USC']);
function apply() {
  const fates = new Set([...document.querySelectorAll('[data-fate]')].filter(b => b.checked).map(b => b.dataset.fate));
  const want = $('dg-product').value;
  const find = $('dg-find').value.trim().toLowerCase();
  cy.batch(() => {
    cy.nodes().forEach(n => {
      const d = n.data();
      if (d.kind === 'ruler' || d.kind === 'band') return;
      const ok = (d.kind === 'idea' ? fates.has(d.fate) && (!want || d.product === want) : d.kind === 'issue' ? fates.has('issue') : !d.fate || fates.has(d.fate));
      n.toggleClass('dim', !ok);
      n.toggleClass('hit', Boolean(find) && ok && `${d.label} ${d.title ?? ''} ${(d.concepts ?? []).join(' ')}`.toLowerCase().includes(find));
    });
    cy.edges().forEach(e => e.toggleClass('dim', e.source().hasClass('dim') || e.target().hasClass('dim')));
  });
  const hits = cy.nodes('.hit');
  $('dg-count').textContent = find ? `${hits.length} found` : `${cy.nodes().not('.dim').filter(n => n.data('kind') === 'idea').length} threads shown`;
  if (hits.length) cy.animate({ fit: { eles: hits, padding: 120 } }, { duration: 400 });
  const q = new URLSearchParams();
  if (want) q.set('product', want);
  if (find) q.set('find', find);
  history.replaceState(null, '', `${location.pathname}${q.size ? `?${q}` : ''}`);
}
for (const p of products) $('dg-product').add(new Option(p, p));
document.querySelectorAll('[data-fate]').forEach(b => b.addEventListener('change', apply));
$('dg-product').addEventListener('change', apply);
$('dg-find').addEventListener('input', () => { clearTimeout(apply.t); apply.t = setTimeout(apply, 250); });
$('dg-fit').onclick = () => cy.animate({ fit: { eles: cy.nodes().not('.dim'), padding: 40 } }, { duration: 400 });
$('dg-back').onclick = () => { location.href = './index.html'; };
// the drill-down (ISS-149): a thread opens its card (what was said, where in the chat); an issue or an artefact lists
// the threads that went to it
injectThoughtCardStyles();
$('dg-node').addEventListener('click', ev => {
  const b = ev.target.closest('button[data-node]');
  const n = b && cy.$id(b.dataset.node);
  if (!n?.length) return;
  cy.animate({ center: { eles: n } }, { duration: 300 });
  n.emit('tap');
});
cy.on('tap', 'node', e => {
  const d = e.target.data();
  if (d.kind === 'ruler' || d.kind === 'band') return;
  if (d.kind === 'idea') {
    $('dg-node').innerHTML = thoughtCardHtml(d, { wentTo: e.target.outgoers('node').map(n => n.data('label')) });
    wireThoughtCard($('dg-node'));
    return;
  }
  const fate = FATE[d.fate]?.name ?? d.status ?? d.kind.toUpperCase();
  const out = e.target.outgoers('node').map(n => n.data('label'));
  const inn = e.target.incomers('node').map(n => n.data('label'));
  $('dg-node').innerHTML = `<h2>${d.label}</h2><p><span class="dg-tag" style="background:${d.colour}">${fate}</span> ${d.product ?? ''} ${d.month ? monthName(d.month) : ''}</p>`
    + (d.title ? `<p>${escapeHtml(d.title)}</p>` : '')
    + (d.chat ? `<p>the chat ${d.chat}${d.reason ? `; ${escapeHtml(d.reason)}` : ''}</p>` : '')
    + (d.concepts?.length ? `<p>concepts: ${d.concepts.join(', ')}</p>` : '')
    + (out.length ? `<p>went to: ${out.slice(0, 8).join(', ')}</p>` : '')
    + (inn.length ? `<p>from: ${inn.slice(0, 8).join(', ')}${inn.length > 8 ? ` and ${inn.length - 8} more` : ''}</p>` : '');
  const threads = e.target.incomers('node').filter(n => n.data('kind') === 'idea');
  if (threads.length) $('dg-node').insertAdjacentHTML('beforeend', threadListHtml(threads.map(n => n.data()), 'THE THREADS THAT WENT HERE'));
});
function escapeHtml(s) { return String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c])); }

if (params.get('product') && products.has(params.get('product'))) $('dg-product').value = params.get('product');
if (params.get('find')) $('dg-find').value = params.get('find');
const fateParam = (params.get('fate') ?? '').split(',').filter(Boolean);
if (fateParam.length) document.querySelectorAll('[data-fate]').forEach(b => { b.checked = fateParam.includes(b.dataset.fate); });
apply();
if (!params.get('find')) cy.fit(cy.nodes().not('.dim'), 40);
$('dg-totals').textContent = `${data.nodes.filter(n => n.kind === 'idea').length} threads from the chats (personal ones left out, Ops left out), ${data.nodes.filter(n => n.kind === 'issue').length} issues, ${counts.refuted ?? 0} refuted claims and ${counts.repaired ?? 0} repairs.`;
window.devgraph = { cy, get shown() { return cy.nodes().not('.dim').filter(n => n.data('kind') === 'idea').length; }, get hits() { return cy.nodes('.hit').map(n => n.id()); } };
}

main();
