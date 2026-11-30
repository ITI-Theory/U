// graph-brain.js: the thoughts as a brain (graph.html?view=brain). The author, 30 Nov: "these are my thoughts, right?
// and the ball looks like a brain ... so why not split the thoughts into the correct brain region? ... start with
// left/right, then the sub regions". Step 1: a ball for each region (registry/thought-regions.yaml: Yeo et al. 2011's
// seven networks, the hippocampus and the cerebellum), held at its place on the brain seen from the side; a thread
// goes in the ball of its first concept; a thread's other concepts are the faint lines between balls. INTERPRETIVE: a
// memory palace, not where the thoughts happen. A ball's region opens in the voyage where the body has the place.

import cytoscape from 'cytoscape';
import fcose from 'cytoscape-fcose';
import { conceptColours, stampLabel, esc, FATE } from './graph-network.js';

cytoscape.use(fcose);

const SCALE = 1.7;

/** The brain view's elements: a region a compound ball, its concepts and threads inside; the lines to other regions'
 *  concepts between balls; the issues and chats only when asked. Pure. */
export function brainElements(data, { issues = false, chats = false } = {}) {
  const table = data.regions ?? { regions: {}, concepts: {} };
  const regions = { ...table.regions };
  const ideas = data.nodes.filter(n => n.kind === 'idea');
  const { colour } = conceptColours(ideas);
  const regionOf = c => (table.concepts[c] && regions[table.concepts[c]] ? table.concepts[c] : 'unplaced');
  if (ideas.some(t => (t.concepts ?? []).some(c => regionOf(c) === 'unplaced')) || ideas.some(t => !(t.concepts ?? []).length)) {
    regions.unplaced = { name: 'NOT YET PLACED', does: 'concepts the table does not place yet (registry/thought-regions.yaml)', place: null, at: [-600, 280] };
  }
  const els = [];
  const count = {};
  for (const t of ideas) {
    const r = regionOf((t.concepts ?? [])[0]);
    count[r] = (count[r] ?? 0) + 1;
  }
  for (const [id, r] of Object.entries(regions)) {
    els.push({ group: 'nodes', data: { id: `region:${id}`, kind: 'region', region: id, label: `${r.name} · ${count[id] ?? 0}`, name: r.name, does: r.does, yeo: r.yeo ?? '', place: r.place ?? '', at: r.at } });
  }
  const conceptsUsed = new Set(ideas.flatMap(t => t.concepts ?? []));
  for (const c of conceptsUsed) els.push({ group: 'nodes', data: { id: `concept:${c}`, kind: 'concept', label: c, colour: colour(c), region: regionOf(c) } });
  for (const t of ideas) {
    const first = (t.concepts ?? [])[0];
    const r = regionOf(first);
    els.push({ group: 'nodes', data: { id: t.id, kind: 'thread', label: t.label, title: t.title, fate: t.fate, chat: t.chat, concepts: t.concepts ?? [], product: t.product, colour: first ? colour(first) : '#7f8fa6', region: r } });
    for (const [i, c] of (t.concepts ?? []).entries()) {
      const across = regionOf(c) !== r;
      els.push({ group: 'edges', data: { id: `a:${t.id}:${c}`, source: t.id, target: `concept:${c}`, kind: i === 0 ? 'about' : across ? 'across' : 'also', colour: i === 0 ? colour(c) : '#8a93a8' } });
    }
  }
  if (issues) {
    for (const e of data.edges) {
      const to = data.nodes.find(n => n.id === e.to);
      if (!to || to.kind !== 'issue' || !ideas.some(t => t.id === e.from)) continue;
      if (!els.some(x => x.data.id === to.id)) els.push({ group: 'nodes', data: { id: to.id, kind: 'issue', label: to.label, title: to.title ?? '', colour: '#ff9f43' } });
      els.push({ group: 'edges', data: { id: `w:${e.from}:${e.to}`, source: e.from, target: e.to, kind: 'went', colour: '#ff9f43' } });
    }
  }
  if (chats) {
    for (const t of ideas) {
      const ch = `chat:${t.chat}`;
      if (!els.some(x => x.data.id === ch)) els.push({ group: 'nodes', data: { id: ch, kind: 'chat', label: stampLabel(t.chat), chat: t.chat, colour: '#dfe6f5' } });
      els.push({ group: 'edges', data: { id: `s:${t.id}`, source: ch, target: t.id, kind: 'said', colour: '#dfe6f5' } });
    }
  }
  return els;
}

export function brainView(data, params, $) {
  const opts = { issues: params.get('issues') === '1', chats: params.get('chats') === '1' };
  document.body.classList.add('dg-network');
  $('dg-title').textContent = 'THE THOUGHTS AS A BRAIN';
  $('dg-about').innerHTML = '<span class="dg-label" style="background:#b388ff">INTERPRETIVE</span> A memory palace, not where the thoughts happen: '
    + "the brain seen from the side, facing left, in Yeo's seven networks (2011) with the hippocampus and the cerebellum. A thread sits in the ball of its "
    + 'first concept; its other concepts are the faint lines between balls. Where each concept goes is a guess for the author to correct '
    + '(registry/thought-regions.yaml). No left brain and right brain (Nielsen et al. 2013); the hemispheres come next.';
  $('dg-product').hidden = true;
  const cy = cytoscape({
    container: $('dg-view'),
    elements: brainElements(data, opts),
    layout: { name: 'preset' },
    wheelSensitivity: 0.25,
    minZoom: 0.05,
    maxZoom: 4,
    style: [
      { selector: 'node', style: { 'background-color': 'data(colour)', width: 6, height: 6, label: '', color: '#e8eefc', 'font-family': 'Space Mono, monospace', 'font-size': 7, 'text-valign': 'center', 'text-halign': 'right', 'text-margin-x': 3, 'min-zoomed-font-size': 9 } },
      { selector: 'node[kind = "thread"]', style: { label: 'data(label)', 'z-index': 5 } },
      { selector: 'node[kind = "region"]', style: { shape: 'ellipse', 'background-color': '#9fb4ff', 'background-opacity': 0.06, 'border-width': 1.5, 'border-color': '#9fb4ff', 'border-opacity': 0.5, label: 'data(label)', 'text-valign': 'top', 'text-halign': 'center', 'font-size': 20, 'font-weight': 700, color: '#cfd9ff', 'text-margin-y': -6, 'min-zoomed-font-size': 3, 'z-index': 0 } },
      { selector: 'node[region = "unplaced"][kind = "region"]', style: { 'border-style': 'dashed', 'border-color': '#ff4d6d', color: '#ff4d6d' } },
      { selector: 'node[kind = "concept"]', style: { width: 'mapData(deg, 1, 60, 10, 30)', height: 'mapData(deg, 1, 60, 10, 30)', label: 'data(label)', 'font-size': 11, 'font-weight': 700, color: 'data(colour)', 'text-outline-color': '#000', 'text-outline-width': 2, 'min-zoomed-font-size': 4 } },
      { selector: 'node[kind = "issue"]', style: { shape: 'round-rectangle', width: 9, height: 6, label: 'data(label)', color: '#ff9f43', 'font-size': 8 } },
      { selector: 'node[kind = "chat"]', style: { 'border-width': 1, 'border-color': '#fff', 'background-opacity': 0.3, width: 8, height: 8 } },
      { selector: 'edge', style: { width: 0.7, 'line-color': 'data(colour)', 'curve-style': 'haystack', opacity: 0.55 } },
      { selector: 'edge[kind = "across"]', style: { opacity: 0.14, width: 0.5, 'curve-style': 'unbundled-bezier', 'control-point-distances': 40 } },
      { selector: 'edge[kind = "also"]', style: { opacity: 0.25 } },
      { selector: 'edge[kind = "went"], edge[kind = "said"]', style: { opacity: 0.12, width: 0.5 } },
      { selector: '.hit', style: { 'border-width': 3, 'border-color': '#ffffff', label: 'data(label)', 'font-size': 12, 'z-index': 10, width: 12, height: 12 } },
      { selector: ':selected', style: { 'border-width': 3, 'border-color': '#ffd166' } },
    ],
  });
  cy.nodes().forEach(n => n.data('deg', n.degree()));
  // a concept's own threads (those it is the first concept of), for the sunflower
  cy.nodes('[kind = "concept"]').forEach(c => {
    const own = c.connectedEdges('[kind = "about"]').sources().map(t => t.id());
    c.data({ threads: own, n: own.length });
  });

  // each ball round its place: the region's biggest concept in the middle, the others in a ring, each concept's
  // threads spiralled round it like a sunflower's seeds; the region's circle drawn behind
  const regions = cy.nodes('[kind = "region"]');
  const GOLDEN = Math.PI * (3 - Math.sqrt(5));
  regions.forEach(r => {
    const id = r.data('region');
    const [cx, cy0] = r.data('at').map(v => v * SCALE);
    const concepts = cy.nodes(`[kind = "concept"][region = "${id}"]`).sort((a, b) => b.data('n') - a.data('n'));
    const ring = 24 + 9 * Math.sqrt(cy.nodes(`[kind = "thread"][region = "${id}"]`).length);
    let reach = 30;
    concepts.forEach((c, k) => {
      const a = (2 * Math.PI * (k - 1)) / Math.max(1, concepts.length - 1);
      const at = k === 0 ? { x: cx, y: cy0 } : { x: cx + Math.cos(a) * ring, y: cy0 + Math.sin(a) * ring };
      c.position(at);
      c.data('threads').forEach((tid, i) => {
        const rr = 9 * Math.sqrt(i + 1.5), aa = i * GOLDEN;
        const p = { x: at.x + Math.cos(aa) * rr, y: at.y + Math.sin(aa) * rr };
        cy.$id(tid).position(p);
        reach = Math.max(reach, Math.hypot(p.x - cx, p.y - cy0) + 12);
      });
      reach = Math.max(reach, Math.hypot(at.x - cx, at.y - cy0) + 18);
    });
    r.position({ x: cx, y: cy0 });
    r.style({ width: 2 * reach, height: 2 * reach });
  });
  // issues and chats, when shown, between the balls of their threads
  cy.nodes('[kind = "issue"], [kind = "chat"]').forEach(n => {
    const ts = n.neighborhood('node[kind = "thread"]');
    if (!ts.length) return;
    const p = ts.reduce((s, t) => ({ x: s.x + t.position('x') / ts.length, y: s.y + t.position('y') / ts.length }), { x: 0, y: 0 });
    n.position({ x: p.x + (Math.random() - 0.5) * 30, y: p.y + (Math.random() - 0.5) * 30 });
  });

  const ideas = data.nodes.filter(n => n.kind === 'idea');
  const { colour } = conceptColours(ideas);
  const legendRegions = regions.map(r => `<label data-region="${r.data('region')}" style="cursor:pointer"><i style="background:transparent;border:1px solid #9fb4ff"></i>${esc(r.data('label'))}</label>`).join('');
  const q = (k, v) => { const s = new URLSearchParams(location.search); s.set('view', 'brain'); v ? s.set(k, '1') : s.delete(k); return `./graph.html?${s}`; };
  $('dg-legend').innerHTML = legendRegions
    + `<p><a href="${q('issues', !opts.issues)}">${opts.issues ? 'HIDE' : 'SHOW'} THE ISSUES</a> · <a href="${q('chats', !opts.chats)}">${opts.chats ? 'HIDE' : 'SHOW'} THE CHATS</a></p>`;
  document.querySelectorAll('[data-region]').forEach(l => l.addEventListener('click', () => {
    const r = cy.$(`[id = "region:${l.dataset.region}"]`);
    cy.animate({ fit: { eles: r, padding: 60 } }, { duration: 400 });
    r.emit('tap');
  }));
  function find() {
    const s = $('dg-find').value.trim().toLowerCase();
    cy.batch(() => cy.nodes('[kind != "region"]').forEach(n => {
      const d = n.data();
      n.toggleClass('hit', Boolean(s) && `${d.label} ${d.title ?? ''} ${(d.concepts ?? []).join(' ')}`.toLowerCase().includes(s));
    }));
    const hits = cy.nodes('.hit');
    $('dg-count').textContent = s ? `${hits.length} found` : `${cy.nodes('[kind = "thread"]').length} threads in ${regions.length} regions`;
    if (hits.length) cy.animate({ fit: { eles: hits, padding: 100 } }, { duration: 400 });
  }
  $('dg-find').addEventListener('input', () => { clearTimeout(find.t); find.t = setTimeout(find, 250); });
  find();
  $('dg-fit').onclick = () => cy.animate({ fit: { eles: cy.nodes(), padding: 30 } }, { duration: 400 });
  $('dg-views').innerHTML = '<a href="./graph.html">THE TIMELINE</a> · <a href="./graph.html?view=network">THE NETWORK</a> · <a href="./graph.html?view=brain">THE BRAIN</a>';
  cy.on('tap', 'node', e => {
    const d = e.target.data();
    if (d.kind === 'region') {
      const mine = k => cy.nodes(`[kind = "${k}"][region = "${d.region}"]`);
      const cs = mine('concept').map(n => n.data('label'));
      const out = mine('thread').connectedEdges('[kind = "across"]').length;
      $('dg-node').innerHTML = `<h2>${esc(d.name)}</h2><p><span class="dg-tag" style="background:#b388ff">INTERPRETIVE</span> ${d.yeo ? `Yeo's ${esc(d.yeo)} network` : ''}</p>`
        + `<p>${esc(d.does)}</p><p>${mine('thread').length} threads; concepts: ${esc(cs.join(', '))}</p><p>${out} lines to other regions</p>`
        + (d.place ? `<p><a href="./voyage.html?from=heart&to=${encodeURIComponent(d.place)}">FLY THERE IN THE VOYAGE ▸</a></p>` : '');
      return;
    }
    const nb = e.target.neighborhood('node');
    $('dg-node').innerHTML = `<h2>${esc(d.label)}</h2><p><span class="dg-tag" style="background:${d.colour}">${d.kind === 'thread' ? FATE[d.fate] ?? d.fate : d.kind.toUpperCase()}</span> ${d.region ? esc(cy.$(`[id = "region:${d.region}"]`).data('name') ?? '') : ''}</p>`
      + (d.title ? `<p>${esc(d.title)}</p>` : '')
      + (d.kind === 'thread' ? `<p>the chat: <a href="./graph.html?chat=${d.chat}">${stampLabel(d.chat)}</a></p>` : '')
      + (d.concepts?.length ? `<p>concepts: ${esc(d.concepts.join(', '))}</p>` : '')
      + (d.kind === 'concept' ? `<p>${nb.filter(n => n.data('kind') === 'thread').length} threads</p>` : '');
  });
  cy.fit(cy.nodes(), 30);
  window.devgraph = { cy, view: 'brain', get regions() { return Object.fromEntries(regions.map(r => [r.data('region'), cy.nodes(`[kind = "thread"][region = "${r.data('region')}"]`).length])); } };
  return colour;
}
