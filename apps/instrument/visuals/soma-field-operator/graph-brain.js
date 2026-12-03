// graph-brain.js: the thoughts as a brain (graph.html?view=brain). The author, 30 Nov: "these are my thoughts, right?
// and the ball looks like a brain ... so why not split the thoughts into the correct brain region? ... start with
// left/right, then the sub regions". Step 1: a ball for each region (registry/thought-regions.yaml: Yeo et al. 2011's
// seven networks, the hippocampus and the cerebellum), held at its place on the brain seen from the side; a thread
// goes in the ball of its first concept; a thread's other concepts are the faint lines between balls. INTERPRETIVE: a
// memory palace, not where the thoughts happen. A ball's region opens in the voyage where the body has the place.

import cytoscape from 'cytoscape';
import fcose from 'cytoscape-fcose';
import { conceptColours, stampLabel, esc, FATE } from './graph-network.js';
import { thoughtCardHtml, wireThoughtCard, threadListHtml, injectThoughtCardStyles } from './thought-card.js';

cytoscape.use(fcose);

const SCALE = 1.7, TOP = 1.25;

/** The brain view's elements. A ball is a region (seen from the side) or a region on one side (split: seen from
 *  above, the left hemisphere on the left); its concepts and threads inside; a thread's other concepts the lines
 *  between balls; the issues and chats only when asked. A thread goes to its first concept's region, and when split
 *  to that concept's side (registry/thought-regions.yaml sides; a concept on both sides shares its threads between
 *  them, in turn). Pure. */
export function brainElements(data, { issues = false, chats = false, split = false } = {}) {
  const table = data.regions ?? { regions: {}, concepts: {} };
  const regions = { ...table.regions };
  const sides = table.sides ?? {};
  const ideas = data.nodes.filter(n => n.kind === 'idea');
  const { colour } = conceptColours(ideas);
  const regionOf = c => (table.concepts[c] && regions[table.concepts[c]] ? table.concepts[c] : 'unplaced');
  if (ideas.some(t => (t.concepts ?? []).some(c => regionOf(c) === 'unplaced')) || ideas.some(t => !(t.concepts ?? []).length)) {
    regions.unplaced = { name: 'NOT YET PLACED', does: 'concepts the table does not place yet (registry/thought-regions.yaml)', place: null, at: [-600, 280], top: [-560, 560] };
  }
  const sideOf = c => (split ? (sides[c] === 'left' ? 'L' : sides[c] === 'right' ? 'R' : 'B') : '');
  const turn = new Map();
  const threadSide = t => {
    const c = (t.concepts ?? [])[0];
    const s = sideOf(c);
    if (s !== 'B') return s;
    const k = turn.get(c) ?? 0;
    turn.set(c, k + 1);
    return k % 2 ? 'R' : 'L';
  };
  const ballOf = (r, s) => (s ? `${r}:${s}` : r);
  const els = [];
  const nodes = new Set();
  const placed = ideas.map(t => ({ t, r: regionOf((t.concepts ?? [])[0]), s: threadSide(t) }));
  const count = {};
  for (const { r, s } of placed) count[ballOf(r, s)] = (count[ballOf(r, s)] ?? 0) + 1;
  for (const [id, r] of Object.entries(regions)) {
    for (const s of split ? ['L', 'R'] : ['']) {
      const ball = ballOf(id, s);
      const [x, y] = split ? r.top ?? [0, 0] : r.at;
      const pos = split ? [(s === 'R' ? -x : x) * TOP, y * TOP] : [x * SCALE, y * SCALE];
      const side = s === 'L' ? 'LEFT ' : s === 'R' ? 'RIGHT ' : '';
      els.push({ group: 'nodes', data: { id: `region:${ball}`, kind: 'region', ball, region: id, side: s, label: `${side}${r.name} · ${count[ball] ?? 0}`, name: `${side}${r.name}`, does: r.does, yeo: r.yeo ?? '', place: r.place ?? '', pos } });
    }
  }
  // step 3: a region's parts (table.parts); a concept in its part (table.part_of, else the region's first part)
  const partsOf = r => Object.entries((table.parts ?? {})[r] ?? {});
  const partOf = c => {
    const r = regionOf(c), ps = partsOf(r);
    const want = (table.part_of ?? {})[c];
    return ps.some(([k]) => k === want) ? want : ps[0]?.[0] ?? '';
  };
  const conceptNode = (c, s) => {
    const id = `concept:${c}${s ? `:${s}` : ''}`;
    if (!nodes.has(id)) {
      nodes.add(id);
      const r = regionOf(c), ball = ballOf(r, s), part = partOf(c);
      els.push({ group: 'nodes', data: { id, kind: 'concept', label: c, concept: c, colour: colour(c), region: r, ball, side: s, part } });
      const pid = `part:${ball}:${part}`;
      if (part && !nodes.has(pid)) {
        nodes.add(pid);
        const info = Object.fromEntries(partsOf(r))[part];
        els.push({ group: 'nodes', data: { id: pid, kind: 'part', ball, part, label: info.name, name: info.name, does: info.does, place: info.place ?? '' } });
      }
    }
    return id;
  };
  for (const { t, r, s } of placed) {
    const first = (t.concepts ?? [])[0];
    els.push({ group: 'nodes', data: { id: t.id, kind: 'thread', label: t.label, title: t.title, fate: t.fate, chat: t.chat, concepts: t.concepts ?? [], product: t.product, colour: first ? colour(first) : '#7f8fa6', region: r, ball: ballOf(r, s), side: s } });
    for (const [i, c] of (t.concepts ?? []).entries()) {
      // the other concepts: on the thread's side if the concept may be there, else on its own side
      const cs = i === 0 ? s : split ? (sideOf(c) === 'B' ? s : sideOf(c)) : '';
      const target = conceptNode(c, cs);
      const across = ballOf(regionOf(c), cs) !== ballOf(r, s);
      els.push({ group: 'edges', data: { id: `a:${t.id}:${c}`, source: t.id, target, kind: i === 0 ? 'about' : across ? 'across' : 'also', colour: i === 0 ? colour(c) : '#8a93a8' } });
    }
  }
  if (split) {
    for (const [s, x] of [['L', -1], ['R', 1]]) {
      els.push({ group: 'nodes', data: { id: `hemisphere:${s}`, kind: 'hemisphere', label: s === 'L' ? 'LEFT HEMISPHERE' : 'RIGHT HEMISPHERE', pos: [x * 300 * TOP, -560 * TOP] } });
    }
  }
  if (issues) {
    for (const e of data.edges) {
      const to = data.nodes.find(n => n.id === e.to);
      if (!to || to.kind !== 'issue' || !ideas.some(t => t.id === e.from)) continue;
      if (!nodes.has(to.id)) { nodes.add(to.id); els.push({ group: 'nodes', data: { id: to.id, kind: 'issue', label: to.label, title: to.title ?? '', colour: '#ff9f43' } }); }
      els.push({ group: 'edges', data: { id: `w:${e.from}:${e.to}`, source: e.from, target: e.to, kind: 'went', colour: '#ff9f43' } });
    }
  }
  if (chats) {
    for (const t of ideas) {
      const ch = `chat:${t.chat}`;
      if (!nodes.has(ch)) { nodes.add(ch); els.push({ group: 'nodes', data: { id: ch, kind: 'chat', label: stampLabel(t.chat), chat: t.chat, colour: '#dfe6f5' } }); }
      els.push({ group: 'edges', data: { id: `s:${t.id}`, source: ch, target: t.id, kind: 'said', colour: '#dfe6f5' } });
    }
  }
  return els;
}

export function brainView(data, params, $) {
  const opts = { issues: params.get('issues') === '1', chats: params.get('chats') === '1', split: params.get('split') === '1' };
  document.body.classList.add('dg-network');
  $('dg-title').textContent = 'THE THOUGHTS AS A BRAIN';
  $('dg-about').innerHTML = '<span class="dg-label" style="background:#b388ff">INTERPRETIVE</span> A memory palace, not where the thoughts happen: '
    + (opts.split
      ? "the brain seen from above, the forehead at the top, the left hemisphere on the left; each region of Yeo's seven networks (2011), the hippocampus and the cerebellum on both sides. "
        + 'A concept goes to the side its kind of thinking leans to (language left, space and the felt body right), or to both, its threads shared. '
        + 'Leaning, not owning: there are no left- or right-brained people (Nielsen et al. 2013). '
      : "the brain seen from the side, facing left, in Yeo's seven networks (2011) with the hippocampus and the cerebellum. ")
    + 'A thread sits in the ball of its first concept; its other concepts are the faint lines between balls. Where each concept goes is a guess for the author to correct '
    + '(registry/thought-regions.yaml).';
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
      { selector: 'node[kind = "part"]', style: { shape: 'ellipse', 'background-opacity': 0, 'border-width': 1, 'border-style': 'dotted', 'border-color': '#cfd9ff', 'border-opacity': 0.35, label: 'data(label)', 'text-valign': 'bottom', 'text-halign': 'center', 'font-size': 8, color: '#9fb4ff', 'text-margin-y': 2, 'min-zoomed-font-size': 6, 'z-index': 1 } },
      { selector: 'node[kind = "hemisphere"]', style: { 'background-opacity': 0, label: 'data(label)', 'font-size': 30, 'font-weight': 700, color: '#5ee7ff', 'text-halign': 'center', 'min-zoomed-font-size': 3, events: 'no' } },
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

  const regions = cy.nodes('[kind = "region"]');
  const GOLDEN = Math.PI * (3 - Math.sqrt(5));
  cy.nodes('[kind = "hemisphere"]').forEach(h => h.position({ x: h.data('pos')[0], y: h.data('pos')[1] }));
  // a cluster of concepts round (0, 0): the biggest in the middle, the others in a ring, each concept's threads
  // spiralled round it like a sunflower's seeds; its items and how far it reaches
  const cluster = concepts => {
    const n = concepts.reduce((s, c) => s + c.data('n'), 0);
    const ring = 20 + 8 * Math.sqrt(n);
    const items = [];
    let reach = 22;
    concepts.forEach((c, k) => {
      const a = (2 * Math.PI * (k - 1)) / Math.max(1, concepts.length - 1);
      const at = k === 0 ? { x: 0, y: 0 } : { x: Math.cos(a) * ring, y: Math.sin(a) * ring };
      items.push([c, at]);
      c.data('threads').forEach((tid, i) => {
        const rr = 9 * Math.sqrt(i + 1.5), aa = i * GOLDEN;
        const q = { x: at.x + Math.cos(aa) * rr, y: at.y + Math.sin(aa) * rr };
        items.push([cy.$id(tid), q]);
        reach = Math.max(reach, Math.hypot(q.x, q.y) + 10);
      });
      reach = Math.max(reach, Math.hypot(at.x, at.y) + 16);
    });
    return { items, reach };
  };
  // push circles apart until none overlap (a fixed number of passes); keep(c) holds one in bounds
  const separate = (circles, gap, keep = () => {}) => {
    for (let pass = 0; pass < 200; pass++) {
      let moved = false;
      for (let i = 0; i < circles.length; i++) for (let j = i + 1; j < circles.length; j++) {
        const A = circles[i], B = circles[j];
        const dx = B.x - A.x, dy = B.y - A.y, d = Math.hypot(dx, dy) || 1, need = A.reach + B.reach + gap;
        if (d >= need) continue;
        const push = (need - d) / 2, ux = dx / d || 1, uy = dy / d;
        A.x -= ux * push; A.y -= uy * push; B.x += ux * push; B.y += uy * push;
        moved = true;
      }
      circles.forEach(keep);
      if (!moved) break;
    }
  };
  // each ball: its parts' clusters, the biggest in the middle and the others round it, pushed apart; the part's
  // faint ring and name over its cluster
  const balls = regions.map(r => {
    const id = r.data('ball');
    const concepts = cy.nodes(`[kind = "concept"][ball = "${id}"]`).sort((a, b) => b.data('n') - a.data('n'));
    const byPart = new Map();
    concepts.forEach(c => { const k = c.data('part'); if (!byPart.has(k)) byPart.set(k, []); byPart.get(k).push(c); });
    const parts = [...byPart].map(([k, cs]) => ({ k, ...cluster(cs), n: cs.reduce((s, c) => s + c.data('n'), 0) })).sort((a, b) => b.n - a.n);
    parts.forEach((P, k) => {
      const a = (2 * Math.PI * k) / Math.max(1, parts.length - 1) + 0.6;
      const d = k === 0 ? 0 : parts[0].reach + P.reach + 14;
      P.x = Math.cos(a) * d; P.y = Math.sin(a) * d;
    });
    separate(parts, 14);
    if (parts.length) {
      // centre the parts in their ball
      const x0 = Math.min(...parts.map(P => P.x - P.reach)), x1 = Math.max(...parts.map(P => P.x + P.reach));
      const y0 = Math.min(...parts.map(P => P.y - P.reach)), y1 = Math.max(...parts.map(P => P.y + P.reach));
      for (const P of parts) { P.x -= (x0 + x1) / 2; P.y -= (y0 + y1) / 2; }
    }
    const local = [];
    let reach = 30;
    for (const P of parts) {
      for (const [n, q] of P.items) local.push([n, { x: P.x + q.x, y: P.y + q.y }]);
      const pn = cy.$id(`part:${id}:${P.k}`);
      if (pn.length) { local.push([pn, { x: P.x, y: P.y }]); pn.data('reach', P.reach); }
      reach = Math.max(reach, Math.hypot(P.x, P.y) + P.reach + 10);
    }
    const [x, y] = r.data('pos');
    return { r, local, reach, x, y, side: r.data('side') };
  });
  // the balls at their places, pushed apart until none overlap; a ball keeps to its hemisphere
  separate(balls, 46, B => {
    if (B.side === 'L') B.x = Math.min(B.x, -B.reach - 30);
    if (B.side === 'R') B.x = Math.max(B.x, B.reach + 30);
  });
  for (const B of balls) {
    for (const [n, q] of B.local) n.position({ x: B.x + q.x, y: B.y + q.y });
    B.r.position({ x: B.x, y: B.y });
    B.r.style({ width: 2 * B.reach, height: 2 * B.reach });
  }
  cy.nodes('[kind = "part"]').forEach(n => n.style({ width: 2 * n.data('reach'), height: 2 * n.data('reach') }));
  // issues and chats, when shown, between the balls of their threads
  cy.nodes('[kind = "issue"], [kind = "chat"]').forEach(n => {
    const ts = n.neighborhood('node[kind = "thread"]');
    if (!ts.length) return;
    const p = ts.reduce((s, t) => ({ x: s.x + t.position('x') / ts.length, y: s.y + t.position('y') / ts.length }), { x: 0, y: 0 });
    n.position({ x: p.x + (Math.random() - 0.5) * 30, y: p.y + (Math.random() - 0.5) * 30 });
  });

  const ideas = data.nodes.filter(n => n.kind === 'idea');
  const { colour } = conceptColours(ideas);
  const legendRegions = regions.map(r => `<label data-region="${r.data('ball')}" style="cursor:pointer"><i style="background:transparent;border:1px solid #9fb4ff"></i>${esc(r.data('label'))}</label>`).join('');
  const q = (k, v) => { const s = new URLSearchParams(location.search); s.set('view', 'brain'); v ? s.set(k, '1') : s.delete(k); return `./graph.html?${s}`; };
  $('dg-legend').innerHTML = legendRegions
    + `<p><a href="${q('split', !opts.split)}">${opts.split ? 'ONE BRAIN, FROM THE SIDE' : 'THE TWO HEMISPHERES, FROM ABOVE'}</a> · <a href="./thoughts.html">IN THE REAL BRAIN ▸</a></p>`
    + `<p><a href="${q('issues', !opts.issues)}">${opts.issues ? 'HIDE' : 'SHOW'} THE ISSUES</a> · <a href="${q('chats', !opts.chats)}">${opts.chats ? 'HIDE' : 'SHOW'} THE CHATS</a></p>`;
  document.querySelectorAll('[data-region]').forEach(l => l.addEventListener('click', () => {
    const r = cy.$(`[id = "region:${l.dataset.region}"]`);
    cy.animate({ fit: { eles: r, padding: 60 } }, { duration: 400 });
    r.emit('tap');
  }));
  function find() {
    const s = $('dg-find').value.trim().toLowerCase();
    cy.batch(() => cy.nodes('[kind != "region"][kind != "hemisphere"][kind != "part"]').forEach(n => {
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
  // the drill-down (ISS-149): a region, a part or a concept lists its threads; a thread opens its card
  injectThoughtCardStyles();
  const panel = $('dg-node');
  const listThreads = (nodes, title) => { panel.insertAdjacentHTML('beforeend', threadListHtml(nodes.map(n => n.data()), title)); };
  panel.addEventListener('click', ev => {
    const b = ev.target.closest('button[data-node]');
    if (!b) return;
    const n = cy.$id(b.dataset.node);
    if (!n.length) return;
    cy.animate({ center: { eles: n } }, { duration: 300 });
    n.emit('tap');
  });
  cy.on('tap', 'node', e => {
    const d = e.target.data();
    if (d.kind === 'region') {
      const mine = k => cy.nodes(`[kind = "${k}"][ball = "${d.ball}"]`);
      const cs = mine('concept').map(n => n.data('label'));
      const out = mine('thread').connectedEdges('[kind = "across"]').length;
      $('dg-node').innerHTML = `<h2>${esc(d.name)}</h2><p><span class="dg-tag" style="background:#b388ff">INTERPRETIVE</span> ${d.yeo ? `Yeo's ${esc(d.yeo)} network` : ''}</p>`
        + `<p>${esc(d.does)}</p><p>${mine('thread').length} threads; concepts: ${esc(cs.join(', '))}</p><p>${out} lines to other regions</p>`
        + (d.place ? `<p><a href="./voyage.html?from=heart&to=${encodeURIComponent(d.place)}">FLY THERE IN THE VOYAGE ▸</a></p>` : '');
      listThreads(mine('thread'), 'THE THREADS HERE');
      return;
    }
    const nb = e.target.neighborhood('node');
    if (d.kind === 'hemisphere') return;
    if (d.kind === 'part') {
      const cs = cy.nodes(`[kind = "concept"][ball = "${d.ball}"][part = "${d.part}"]`);
      $('dg-node').innerHTML = `<h2>${esc(d.name)}</h2><p><span class="dg-tag" style="background:#b388ff">INTERPRETIVE</span> in ${esc(cy.$id(`region:${d.ball}`).data('name') ?? '')}</p>`
        + `<p>${esc(d.does)}</p><p>${cs.reduce((s, c) => s + c.data('n'), 0)} threads; concepts: ${esc(cs.map(c => c.data('label')).join(', '))}</p>`
        + (d.place ? `<p><a href="./voyage.html?from=heart&to=${encodeURIComponent(d.place)}">FLY THERE IN THE VOYAGE ▸</a></p>` : '<p>no place for it in the voyage yet</p>');
      listThreads(cs.neighborhood('node[kind = "thread"]'), 'THE THREADS HERE');
      return;
    }
    if (d.kind === 'thread') {
      panel.innerHTML = thoughtCardHtml(d, { where: d.ball ? cy.$(`[id = "region:${d.ball}"]`).data('name') ?? '' : '' })
        + `<p><a href="./graph.html?chat=${d.chat}">THIS CHAT IN THE GRAPH ▸</a></p>`;
      wireThoughtCard(panel);
      return;
    }
    $('dg-node').innerHTML = `<h2>${esc(d.label)}</h2><p><span class="dg-tag" style="background:${d.colour}">${d.kind === 'thread' ? FATE[d.fate] ?? d.fate : d.kind.toUpperCase()}</span> ${d.ball ? esc(cy.$(`[id = "region:${d.ball}"]`).data('name') ?? '') : ''}</p>`
      + (d.title ? `<p>${esc(d.title)}</p>` : '')
      + (d.kind === 'thread' ? `<p>the chat: <a href="./graph.html?chat=${d.chat}">${stampLabel(d.chat)}</a></p>` : '')
      + (d.concepts?.length ? `<p>concepts: ${esc(d.concepts.join(', '))}</p>` : '')
      + (d.kind === 'concept' ? `<p>${nb.filter(n => n.data('kind') === 'thread').length} threads</p>` : '');
    if (d.kind === 'concept') listThreads(nb.filter(n => n.data('kind') === 'thread'), `THE THREADS OF ${d.label}`);
  });
  cy.fit(cy.nodes(), 30);
  window.devgraph = { cy, view: opts.split ? 'brain-split' : 'brain', get regions() { return Object.fromEntries(regions.map(r => [r.data('ball'), cy.nodes(`[kind = "thread"][ball = "${r.data('ball')}"]`).length])); } };
  return colour;
}
