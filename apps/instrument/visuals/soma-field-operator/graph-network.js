// graph-network.js: the chats as a network (graph.html?view=network; one chat: ?chat=STAMP). The author, 30 Nov,
// at the UAT of the first chat imported one at a time: "lets do [the star and the ball]", after Cytoscape's
// structure-aware picture ("you cant tell it was originally from bio world... which kinda fits us, too"). The same
// data as the timeline (public/model/development.json: the public threads, their fates, where they went); here every
// chat is a hub of its threads, every concept a hub of the threads about it, the issues and artefacts where they
// went. A thread takes its first concept's colour, so the concepts show as coloured families; the lines to issues are
// faint grey, the links between families. The layout is fcose's (cytoscape-fcose, a force-directed layout that keeps
// clusters together). A record of the work, not a claim of the theory.

import cytoscape from 'cytoscape';
import { thoughtCardHtml, wireThoughtCard, threadListHtml, injectThoughtCardStyles } from './thought-card.js';
import fcose from 'cytoscape-fcose';

cytoscape.use(fcose);

export const FATE = { implemented: 'BUILT', queued: 'QUEUED', parked: 'PARKED', discarded: 'A DEAD END' };
const ISSUE = '#ff9f43', ARTEFACT = '#b388ff', CHAT = '#dfe6f5', OTHER = '#7f8fa6';

// eighteen colours far apart (the hue wheel's neighbours look alike on black)
const PALETTE = ['#00ff6a', '#ff9f1c', '#ff3b30', '#2ec4ff', '#ffe100', '#b14aed', '#a6ff00', '#ff2d95', '#00e5c7', '#4d6bff',
  '#ff6b00', '#d4ff8a', '#ff8fab', '#7fdbff', '#ffd6a5', '#8338ec', '#06d6a0', '#c9184a'];

/** The concepts' colours: the most-used each its own colour, the rest grey. Pure. */
export function conceptColours(ideas, n = 18) {
  const count = new Map();
  for (const t of ideas) for (const c of t.concepts ?? []) count.set(c, (count.get(c) ?? 0) + 1);
  const top = [...count].sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0])).slice(0, n).map(([c]) => c);
  return { colour: c => (top.includes(c) ? PALETTE[top.indexOf(c) % PALETTE.length] : OTHER), top, count };
}

/** The network's elements: chats, threads, concepts, issues and artefacts, and the lines between them. With a chat
 *  stamp, that chat's threads and what they touch, plus the other threads on the same issues and the same concepts
 *  (a concept of 25 threads or fewer) and their chats, as a second ring. Pure. */
export function networkElements(data, chat = '') {
  const ideas = data.nodes.filter(n => n.kind === 'idea');
  const { colour } = conceptColours(ideas);
  const byId = new Map(data.nodes.map(n => [n.id, n]));
  let keep = new Set(ideas.map(t => t.id));
  const ring = new Set();
  if (chat) {
    const mine = ideas.filter(t => t.chat === chat);
    const concepts = new Set(mine.flatMap(t => t.concepts ?? []));
    const targets = new Set(data.edges.filter(e => mine.some(t => t.id === e.from)).map(e => e.to));
    const small = c => ideas.filter(t => (t.concepts ?? []).includes(c)).length <= 25;
    keep = new Set(mine.map(t => t.id));
    for (const t of ideas) {
      if (keep.has(t.id)) continue;
      const near = (t.concepts ?? []).some(c => concepts.has(c) && small(c)) || data.edges.some(e => e.from === t.id && targets.has(e.to));
      if (near) { keep.add(t.id); ring.add(t.id); }
    }
  }
  const nodes = new Map();
  const edges = [];
  const add = (id, d) => { if (!nodes.has(id)) nodes.set(id, { group: 'nodes', data: { id, ...d } }); };
  for (const t of ideas.filter(t => keep.has(t.id))) {
    const c = (t.concepts ?? [])[0];
    const col = c ? colour(c) : OTHER;
    const far = ring.has(t.id);
    add(t.id, { kind: 'thread', label: t.label, title: t.title, fate: t.fate, chat: t.chat, concepts: t.concepts ?? [], product: t.product, colour: col, far });
    const ch = `chat:${t.chat}`;
    add(ch, { kind: 'chat', label: stampLabel(t.chat), chat: t.chat, colour: CHAT, far: far && t.chat !== chat });
    edges.push({ group: 'edges', data: { id: `s:${t.id}`, source: ch, target: t.id, kind: 'said', colour: col, far } });
    for (const [i, k] of (t.concepts ?? []).entries()) {
      if (chat && ring.has(t.id) && !nodes.has(`concept:${k}`) && !ideas.some(m => m.chat === chat && (m.concepts ?? []).includes(k))) continue;
      add(`concept:${k}`, { kind: 'concept', label: k, colour: colour(k), far: false });
      // the first concept is the thread's family (it pulls); the others are links between families (faint)
      edges.push({ group: 'edges', data: { id: `a:${t.id}:${k}`, source: t.id, target: `concept:${k}`, kind: i === 0 ? 'about' : 'also', colour: i === 0 ? colour(k) : '#56607a', far } });
    }
  }
  for (const e of data.edges) {
    if (!keep.has(e.from)) continue;
    const to = byId.get(e.to);
    if (!to) continue;
    if (to.kind === 'idea') {
      if (!keep.has(to.id)) continue;
    } else {
      add(to.id, { kind: to.kind, label: to.label, title: to.title ?? '', colour: to.kind === 'issue' ? ISSUE : ARTEFACT, far: false });
    }
    edges.push({ group: 'edges', data: { id: `f:${e.from}:${e.to}`, source: e.from, target: e.to, kind: e.kind === 'lineage' ? 'lineage' : 'went', colour: '#56607a', far: ring.has(e.from) } });
  }
  return [...nodes.values(), ...edges];
}

export function stampLabel(stamp) {
  const m = /^(\d{4})(\d{2})(\d{2})_(\d{2})(\d{2})/.exec(stamp ?? '');
  if (!m) return stamp;
  const d = new Date(`${m[1]}-${m[2]}-${m[3]}T00:00:00Z`).toLocaleString('en-GB', { day: 'numeric', month: 'short', year: 'numeric', timeZone: 'UTC' });
  return `${d} ${m[4]}:${m[5]}`;
}

export function networkView(data, params, $) {
  const chat = params.get('chat') ?? '';
  const elements = networkElements(data, chat);
  document.body.classList.add('dg-network');
  $('dg-title').textContent = chat ? `ONE CHAT: ${stampLabel(chat)}` : 'THE CHATS AS A NETWORK';
  $('dg-about').innerHTML = chat
    ? '<span class="dg-label">A RECORD</span> The chat in the middle, its threads round it, each joined to its concepts and to where it went; faint, the other threads on the same issues and concepts, and their chats. A long line across is a link between chats.'
    : '<span class="dg-label">A RECORD</span> Every public thread round its chat, joined to its concepts (the coloured families) and to the issue or artefact it went to (the faint grey lines between families). The layout gathers what is joined.';
  $('dg-product').hidden = true;
  const cy = cytoscape({
    container: $('dg-view'),
    elements,
    layout: { name: 'fcose', quality: 'default', randomize: true, animate: false, nodeRepulsion: () => (chat ? 9000 : 5200), idealEdgeLength: e => ({ about: 30, said: 70, also: 160, went: 160, lineage: 120 })[e.data('kind')] ?? 80, edgeElasticity: e => ({ about: 0.6, said: 0.08, also: 0.02, went: 0.02, lineage: 0.05 })[e.data('kind')] ?? 0.1, gravity: 0.3, numIter: 2500, nodeSeparation: 40 },
    wheelSensitivity: 0.25,
    minZoom: 0.05,
    maxZoom: 4,
    style: [
      { selector: 'node', style: { 'background-color': 'data(colour)', width: 'mapData(deg, 1, 30, 5, 26)', height: 'mapData(deg, 1, 30, 5, 26)', label: '', color: '#e8eefc', 'font-family': 'Space Mono, monospace', 'font-size': 8, 'text-valign': 'center', 'text-halign': 'right', 'text-margin-x': 4, 'min-zoomed-font-size': 9 } },
      { selector: 'node[kind = "concept"]', style: { label: 'data(label)', 'font-size': 14, 'font-weight': 700, color: 'data(colour)', 'text-outline-color': '#000', 'text-outline-width': 2, 'min-zoomed-font-size': 4 } },
      { selector: 'node[kind = "chat"]', style: { shape: 'ellipse', 'border-width': 1, 'border-color': '#ffffff', 'background-opacity': 0.35 } },
      { selector: 'node[kind = "issue"]', style: { shape: 'round-rectangle', label: 'data(label)', 'font-size': 9, color: ISSUE, 'min-zoomed-font-size': 12 } },
      { selector: 'node[kind = "artefact"]', style: { shape: 'diamond', label: 'data(label)', 'font-size': 9, color: ARTEFACT, 'min-zoomed-font-size': 12 } },
      { selector: 'node[kind = "thread"]', style: { label: 'data(label)' } },
      { selector: 'edge', style: { width: 0.8, 'line-color': 'data(colour)', 'curve-style': 'haystack', opacity: 0.6 } },
      { selector: 'edge[kind = "went"], edge[kind = "lineage"], edge[kind = "also"]', style: { opacity: 0.16, width: 0.5 } },
      { selector: 'edge[kind = "said"]', style: { opacity: 0.35 } },
      { selector: '[?far]', style: { opacity: 0.28 } },
      { selector: '.dim', style: { opacity: 0.05 } },
      { selector: '.hit', style: { 'border-width': 3, 'border-color': '#ffffff', label: 'data(label)', 'font-size': 12, 'z-index': 10 } },
      { selector: ':selected', style: { 'border-width': 3, 'border-color': '#ffd166' } },
    ],
  });
  cy.nodes().forEach(n => n.data('deg', n.degree()));
  if (chat) cy.nodes(`[id = "chat:${chat}"]`).style({ width: 34, height: 34, 'background-opacity': 0.9, label: 'data(label)', 'font-size': 13, 'font-weight': 700 });

  // the legend: the concepts by colour, a click finds them
  const ideas = data.nodes.filter(n => n.kind === 'idea');
  const { colour, top, count } = conceptColours(ideas);
  const shown = new Set(cy.nodes('[kind = "concept"]').map(n => n.data('label')));
  $('dg-legend').innerHTML = top.filter(c => shown.has(c)).map(c => `<label data-concept="${c}" style="cursor:pointer"><i style="background:${colour(c)}"></i>${c} (${count.get(c)})</label>`).join('')
    + `<label><i style="background:${ISSUE}"></i>ISSUES</label><label><i style="background:${ARTEFACT}"></i>ARTEFACTS</label><label><i style="background:${CHAT};opacity:.6"></i>CHATS</label>`;
  document.querySelectorAll('[data-concept]').forEach(l => l.addEventListener('click', () => { $('dg-find').value = l.dataset.concept; find(); }));
  function find() {
    const q = $('dg-find').value.trim().toLowerCase();
    cy.batch(() => cy.nodes().forEach(n => {
      const d = n.data();
      n.toggleClass('hit', Boolean(q) && `${d.label} ${d.title ?? ''} ${(d.concepts ?? []).join(' ')}`.toLowerCase().includes(q));
    }));
    const hits = cy.nodes('.hit');
    $('dg-count').textContent = q ? `${hits.length} found` : `${cy.nodes('[kind = "thread"]').length} threads, ${cy.nodes('[kind = "chat"]').length} chats, ${cy.nodes('[kind = "concept"]').length} concepts`;
    if (hits.length) cy.animate({ fit: { eles: hits.closedNeighborhood(), padding: 80 } }, { duration: 400 });
  }
  $('dg-find').addEventListener('input', () => { clearTimeout(find.t); find.t = setTimeout(find, 250); });
  find();
  $('dg-fit').onclick = () => cy.animate({ fit: { eles: cy.nodes(), padding: 30 } }, { duration: 400 });
  $('dg-views').innerHTML = `<a href="./graph.html">THE TIMELINE</a> · <a href="./graph.html?view=network">ALL THE CHATS</a> · <a href="./graph.html?view=brain">THE BRAIN</a> · <a href="#" id="dg-save">SAVE FOR CYTOSCAPE</a>`;
  $('dg-save').onclick = ev => {
    ev.preventDefault();
    const blob = new Blob([JSON.stringify({ format_version: '1.0', generated_by: 'the Soma Machine, graph.html', data: { name: chat ? `chat ${chat}` : 'the chats' }, elements: cy.json().elements }, null, 1)], { type: 'application/json' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = chat ? `chat-${chat}.cyjs` : 'chats-network.cyjs';
    a.click();
  };
  // the drill-down (ISS-149): a thread opens its card; a chat, a concept or an issue lists its threads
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
    const nb = e.target.neighborhood('node');
    const list = k => nb.filter(n => n.data('kind') === k).map(n => n.data('label'));
    if (d.kind === 'thread') {
      $('dg-node').innerHTML = thoughtCardHtml(d, { wentTo: [...list('issue'), ...list('artefact')] });
      wireThoughtCard($('dg-node'));
      return;
    }
    $('dg-node').innerHTML = `<h2>${esc(d.label)}</h2><p><span class="dg-tag" style="background:${d.colour}">${d.kind === 'thread' ? FATE[d.fate] ?? d.fate : d.kind.toUpperCase()}</span> ${d.product ?? ''}</p>`
      + (d.title ? `<p>${esc(d.title)}</p>` : '')
      + (d.kind === 'chat' ? `<p>${list('thread').length} threads: ${esc(list('thread').join(', '))}</p><p><a href="./graph.html?chat=${d.chat}">THIS CHAT ALONE ▸</a></p>` : '')
      + (d.kind === 'thread' ? `<p>the chat: <a href="./graph.html?chat=${d.chat}">${stampLabel(d.chat)}</a></p>` : '')
      + (d.concepts?.length ? `<p>concepts: ${esc(d.concepts.join(', '))}</p>` : '')
      + (list('issue').length || list('artefact').length ? `<p>went to: ${esc([...list('issue'), ...list('artefact')].join(', '))}</p>` : '')
      + (d.kind === 'concept' || d.kind === 'issue' ? `<p>${list('thread').length} threads</p>` : '');
    const threads = nb.filter(n => n.data('kind') === 'thread');
    if (threads.length && d.kind !== 'thread') $('dg-node').insertAdjacentHTML('beforeend', threadListHtml(threads.map(n => n.data()), 'THE THREADS'));
  });
  cy.fit(cy.nodes(), 30);
  window.devgraph = { cy, view: chat ? 'chat' : 'network', get counts() { return { threads: cy.nodes('[kind = "thread"]').length, near: cy.nodes('[kind = "thread"][?far]').length, chats: cy.nodes('[kind = "chat"]').length, concepts: cy.nodes('[kind = "concept"]').length }; } };
}

export function esc(s) { return String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c])); }
