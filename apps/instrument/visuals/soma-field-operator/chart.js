// chart.js: THE CHART TABLE (chart.html; ISS-121, the moving map; the author, 1 Dec: "in aviation, you have EFB apps
// for tablets ... where are we, moving map, links to destination, the route ... the pdfs you get in a EFB, that link to
// the maps ... like my books"). The navigator's table beside the Soma Machine, for a tablet beside the big screen.
// The map: the 21 floors (scale, up) against the 84 eras in order (time, across; not to scale), the machine's place on
// it, and the route when a tour is flying. The documents: for the floor looked at, its card, its papers and books (DOIs
// from Dist/PAPERS.yaml through generated/app-data.js), the course chapters that teach it, its eras, the reading.
// Tap a floor or an era to look it up (the map does not move the machine); GO sends the machine there (a 'set' on the
// screens' channel, as THE KEYS do). It follows the machine on the screens' channel, and across devices on the relay.
// URL: chart.html[?tab=papers][&relay=URL&token=T][#level=stellar]

import * as data from './generated/app-data.js';
import { relaySetting } from './screens.js';
import { libraryHref } from './library-link.js';

const $ = id => document.getElementById(id);
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const params = new URLSearchParams(location.search);

const byId = new Map(data.levels.map(l => [l.id, l]));
const model = data.models.find(m => m.id === 'universal-20-branch') ?? data.models[0];
const FLOORS = model.levels.map(e => byId.get(e.level)).filter(Boolean);
const floorIndex = new Map(FLOORS.map((l, i) => [l.id, i]));
const ATLAS = Object.keys(data.shelf?.chapters ?? {});
const ERAS = data.eras;
const BANDS = [...new Set(ERAS.map(e => e.band))];
const BAND_COLOURS = { cosmic: '#5ee7ff', geological: '#ff9f43', palaeontology: '#56f0a2', human: '#ffd166', philosophy: '#b388ff' };
const books = new Map((data.shelf?.books ?? []).map(b => [b.slug, b]));
// THE SHELF HERE (ISS-149; the author, 1 Dec: "if not uploaded, we have it local ... so we can also see other pdfs, such
// as the openstax relevant books"): every paper and book also opens in THE LIBRARY, which reads the local build; and
// the floor's other reading, the open textbooks' chapters about what the floor shows (the Any map: the floor's Cyc
// classes against each chapter's, AnyMap.Areas), with each book's licence as on its local copy
let anymap = null;
fetch('./model/anymap.json').then(r => (r.ok ? r.json() : null)).then(d => { anymap = d; draw(); }).catch(() => {});
function textbookReading(l) {
  const cls = anymap?.scenes?.find(s => s.id === l.id)?.classes ?? [];
  if (!cls.length) return [];
  return (anymap.chapters ?? []).flatMap(a => {
    const auth = anymap.areas?.find(x => x.id === a.area)?.authority ?? '';
    return a.list.filter(c => c.classes.some(x => cls.includes(x))).map(c => ({ title: c.title, auth, via: c.classes.filter(x => cls.includes(x)) }));
  });
}
// which domain books suit a floor's sector: the shelf's reading order, a choice of the chart table's, not a claim
const SECTOR_BOOKS = {
  'micro-physical': ['ttheory-book-physics', 'ttheory-book-formal-mathematics'],
  network: ['ttheory-book-neuroscience', 'ttheory-book-complex-systems'],
  organismal: ['ttheory-book-neuroscience', 'ttheory-book-clinical-psychology', 'ttheory-book-psychiatry-asd', 'ttheory-book-music-arts'],
  collective: ['ttheory-book-social-science', 'ttheory-book-complex-systems', 'ttheory-book-economics', 'ttheory-book-law', 'ttheory-book-ppe'],
  geological: ['ttheory-book-geophysics'],
  systemic: ['ttheory-book-physics', 'ttheory-book-geophysics'],
  cosmological: ['ttheory-book-physics'],
};
const ALWAYS = ['ttheory-book-gateway', 'ttheory-fractal-programme'];

// a floor for every level: an era on a level between floors sits on the nearest floor (in the Atlas's order)
function floorOf(levelId) {
  if (floorIndex.has(levelId)) return levelId;
  const at = ATLAS.indexOf(levelId);
  if (at < 0) return null;
  let best = null, gap = Infinity;
  for (const f of FLOORS) {
    const d = Math.abs(ATLAS.indexOf(f.id) - at);
    if (ATLAS.includes(f.id) && d < gap) { gap = d; best = f.id; }
  }
  return best;
}
const eraIndex = new Map(ERAS.map((e, i) => [e.id, i]));

const state = {
  here: { level: null, era: null },
  sel: { level: null, era: null },
  follow: true,
  tab: ['here', 'papers', 'eras', 'route', 'reading'].includes(params.get('tab')) ? params.get('tab') : 'here',
  route: null,
};

// the screens' channel and the relay (screens.js): what the machine shows, and where GO goes
const channel = 'BroadcastChannel' in globalThis ? new BroadcastChannel('soma-screens') : null;
const relay = relaySetting();
const me = `chart-${Math.random().toString(36).slice(2)}`;
const heard = new Set();
const told = [];
function post(message) {
  const m = { ...message, from: me, mid: `${me}-${Math.random().toString(36).slice(2, 10)}` };
  heard.add(m.mid);
  told.push(m);
  channel?.postMessage(m);
  if (relay) fetch(`${relay.url}/send?token=${encodeURIComponent(relay.token)}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(m) })
    .catch(() => status('the relay does not answer'));
  return m;
}
function receive(m) {
  if (!m || typeof m !== 'object' || m.from === me) return;
  if (m.mid) { if (heard.has(m.mid)) return; heard.add(m.mid); }
  if (m.type === 'view' && typeof m.shared === 'string') arrive(new URLSearchParams(m.shared));
  else if (m.type === 'set' && m.params) arrive(new URLSearchParams(Object.entries(m.params).map(([k, v]) => [k, String(v)])), true);
  else if (m.type === 'step' && Array.isArray(m.views)) {
    state.route = { title: m.title ?? 'the tour', views: m.views, index: Number(m.index ?? 0), live: true };
    draw();
  } else if (m.type === 'tour-end' && state.route?.live) { state.route = null; draw(); }
}
channel?.addEventListener('message', ({ data: m }) => receive(m));
if (relay && 'EventSource' in globalThis) {
  const events = new EventSource(`${relay.url}/events?token=${encodeURIComponent(relay.token)}`);
  events.onmessage = event => { try { receive(JSON.parse(event.data)); } catch { /* not ours */ } };
}

function arrive(p, partial = false) {
  const level = p.get('level');
  if (level && byId.has(level)) state.here.level = level;
  if (p.has('era')) state.here.era = eraIndex.has(p.get('era')) ? p.get('era') : null;
  else if (!partial && level) state.here.era = null;
  if (state.follow) state.sel = { ...state.here };
  draw();
}

function look(level, era = null) {
  state.sel = { level, era };
  if (state.follow && (level !== state.here.level || era !== state.here.era)) setFollow(false);
  draw();
}
function go() {
  const { level, era } = state.sel;
  if (!level) return;
  const p = { level };
  if (era) p.era = era;
  post({ type: 'set', params: p });
  state.here = { level, era: era ?? state.here.era };
  setFollow(true);
}
function setFollow(on) {
  state.follow = on;
  if (on) state.sel = { ...state.here };
  $('ct-follow').textContent = on ? 'FOLLOWING' : 'PLANNING';
  $('ct-follow').classList.toggle('off', !on);
  draw();
}
const status = text => { $('ct-status').textContent = text; };

// TeX to a readable line (the equations are the registry's; this only sets them in type)
function tex(s) {
  const G = { alpha: 'α', beta: 'β', gamma: 'γ', delta: 'δ', epsilon: 'ε', varepsilon: 'ε', eta: 'η', theta: 'θ', kappa: 'κ', lambda: 'λ', mu: 'μ', nu: 'ν', xi: 'ξ', pi: 'π', rho: 'ρ', sigma: 'σ', tau: 'τ', phi: 'φ', varphi: 'φ', chi: 'χ', psi: 'ψ', omega: 'ω', Gamma: 'Γ', Delta: 'Δ', Phi: 'Φ', Psi: 'Ψ', Omega: 'Ω', Lambda: 'Λ', nabla: '∇', partial: '∂', cdot: '·', times: '×', infty: '∞', to: '→', hbar: 'ħ', ell: 'ℓ', int: '∫', sum: 'Σ', approx: '≈', le: '≤', ge: '≥', langle: '⟨', rangle: '⟩', quad: ' ', left: '', right: '', mathcal: '', mathbf: '', mathrm: '', boldsymbol: '' };
  const sup = { 0: '⁰', 1: '¹', 2: '²', 3: '³', 4: '⁴', 5: '⁵', 6: '⁶', 7: '⁷', 8: '⁸', 9: '⁹', '-': '⁻', '+': '⁺', n: 'ⁿ' };
  const sub = { 0: '₀', 1: '₁', 2: '₂', 3: '₃', 4: '₄', 5: '₅', 6: '₆', 7: '₇', 8: '₈', 9: '₉', '-': '₋', '+': '₊' };
  let t = String(s ?? '');
  t = t.replace(/\\frac\{([^{}]*)\}\{([^{}]*)\}/g, '($1)/($2)');
  t = t.replace(/\\([A-Za-z]+)/g, (m, w) => (w in G ? G[w] : w));
  t = t.replace(/\^\{([^{}]*)\}|\^(.)/g, (m, a, b) => { const x = a ?? b; return [...x].every(c => c in sup) ? [...x].map(c => sup[c]).join('') : `^(${x})`; });
  t = t.replace(/_\{([^{}]*)\}|_(.)/g, (m, a, b) => { const x = a ?? b; return [...x].every(c => c in sub) ? [...x].map(c => sub[c]).join('') : `_${x}`; });
  return t.replace(/[{}]/g, '').replace(/\s+/g, ' ').trim();
}

// the map
// across: each band of time gets room for at least 12 eras, so the short bands (geology, the fossils) stay readable
const X0 = 285, X1 = 930, XNOW = 965, Y0 = 50;
let Y1 = 690, rowH = (Y1 - Y0) / FLOORS.length;
const bandRoom = BANDS.map(b => Math.max(12, ERAS.filter(e => e.band === b).length));
const roomTotal = bandRoom.reduce((a, b) => a + b, 0);
const eraX = new Map();
{
  let at = 0;
  BANDS.forEach((b, k) => {
    const list = ERAS.filter(e => e.band === b);
    list.forEach((e, i) => eraX.set(e.id, X0 + (X1 - X0) * (at + (i + 0.5) * bandRoom[k] / list.length) / roomTotal));
    at += bandRoom[k];
  });
}
const bandSpan = k => { const a = bandRoom.slice(0, k).reduce((s, n) => s + n, 0); return [X0 + (X1 - X0) * a / roomTotal, X0 + (X1 - X0) * (a + bandRoom[k]) / roomTotal]; };
const xOf = era => (era == null || !eraX.has(era) ? XNOW : eraX.get(era));
const yOf = level => { const f = floorOf(level); const i = f == null ? 0 : floorIndex.get(f); return Y1 - rowH * (i + 0.5); };

function drawMap() {
  // the map fills the panel: the view box is as tall as the panel is, relative to 1000 across
  const svg = $('ct-svg');
  const vh = svg.clientWidth > 0 ? Math.max(500, Math.round(1000 * svg.clientHeight / svg.clientWidth)) : 700;
  svg.setAttribute('viewBox', `0 0 1000 ${vh}`);
  Y1 = vh - 12;
  rowH = (Y1 - Y0) / FLOORS.length;
  const out = [];
  // the bands of time across the top
  BANDS.forEach((band, k) => {
    const [xa, xb] = bandSpan(k);
    out.push(`<line x1="${xa}" x2="${xa}" y1="${Y0 - 6}" y2="${Y1}" stroke="#16203a" />`);
    out.push(`<text x="${(xa + xb) / 2}" y="${Y0 - 26}" text-anchor="middle" font-size="11" style="fill:${BAND_COLOURS[band] ?? '#9fb4ff'}">${esc(band.toUpperCase())}</text>`);
  });
  out.push(`<text x="${XNOW}" y="${Y0 - 26}" text-anchor="middle" font-size="12" style="fill:#e8eefc">NOW</text>`);
  out.push(`<text x="${(X0 + X1) / 2}" y="${Y0 - 10}" text-anchor="middle" font-size="10" style="fill:#5a6a90">the eras in order, not to scale →</text>`);
  // the floors: a row each, tap to look it up
  FLOORS.forEach((l, i) => {
    const y = Y1 - rowH * (i + 1);
    const cls = ['row', l.id === state.here.level ? 'here' : '', l.id === state.sel.level ? 'sel' : ''].join(' ');
    out.push(`<g class="${cls}" data-level="${l.id}"><rect x="0" y="${y}" width="1000" height="${rowH}" />`
      + `<line x1="${X0 - 6}" x2="990" y1="${y + rowH / 2}" y2="${y + rowH / 2}" stroke="#121a30" />`
      + `<text x="8" y="${y + rowH / 2 + 4}" font-size="${rowH < 26 ? 12 : 13}">${String(i + 1).padStart(2, ' ')} · ${esc(l.label)}</text>`
      + `<text x="${X0 - 12}" y="${y + rowH / 2 + 4}" font-size="10" text-anchor="end" style="fill:#5a6a90">${esc(String(l.length_scale ?? '').replace(/10\^(-?\d+)/g, '1e$1'))}</text></g>`);
  });
  // the eras: a light each, on its floor
  ERAS.forEach(e => {
    const x = xOf(e.id), y = yOf(e.level);
    const on = e.id === state.sel.era, at = e.id === state.here.era;
    out.push(`<circle class="era" data-era="${e.id}" cx="${x}" cy="${y}" r="${on || at ? 7 : 4.5}" style="fill:${BAND_COLOURS[e.band] ?? '#9fb4ff'};opacity:${on || at ? 1 : 0.7}"`
      + `${on ? ' stroke="#ffd166" stroke-width="3"' : ''}><title>${esc(`${e.label} (${e.time?.display ?? ''})`)}</title></circle>`);
  });
  // the route, when a tour flies (or one is picked on ROUTE)
  if (state.route?.views?.length) {
    const pts = state.route.views.map(v => new URLSearchParams(String(v))).map(p => ({ level: p.get('level'), era: p.get('era') })).filter(p => p.level && byId.has(p.level));
    if (pts.length) {
      out.push(`<polyline points="${pts.map(p => `${xOf(p.era)},${yOf(p.level)}`).join(' ')}" fill="none" stroke="#ffd166" stroke-width="2" stroke-dasharray="6 5" opacity=".8" />`);
      pts.forEach((p, i) => {
        const cur = i === state.route.index;
        out.push(`<circle cx="${xOf(p.era)}" cy="${yOf(p.level)}" r="${cur ? 11 : 8}" fill="#05070e" stroke="#ffd166" stroke-width="${cur ? 3 : 1.5}" />`
          + `<text x="${xOf(p.era)}" y="${yOf(p.level) + 4}" text-anchor="middle" font-size="10" style="fill:#ffd166">${i + 1}</text>`);
      });
    }
  }
  // the machine: you are here
  if (state.here.level) {
    const x = xOf(state.here.era), y = yOf(state.here.level);
    out.push(`<g class="ship"><circle cx="${x}" cy="${y}" r="15" fill="none" stroke="#5ee7ff" stroke-width="2.5" />`
      + `<line x1="${x - 24}" x2="${x + 24}" y1="${y}" y2="${y}" stroke="#5ee7ff" stroke-width="1.5" />`
      + `<line x1="${x}" x2="${x}" y1="${y - 24}" y2="${y + 24}" stroke="#5ee7ff" stroke-width="1.5" /></g>`);
  }
  $('ct-svg').innerHTML = out.join('');
}

// the documents
const link = (url, title, sub, id) => (url ? `<a class="item" href="${esc(url)}" target="_blank" rel="noopener">${esc(title)} <b class="out">↗</b><small>${esc(sub)}</small></a>`
  : `<div class="item">${esc(title)}<small>${esc(sub)}</small></div>`) + (id ? `<a class="here-link" href="${libraryHref(id)}">READ IT HERE ▸</a>` : '');
const pub = r => r.doi ? `doi:${r.doi}` : (r.status === 'pending-upload' ? 'not yet uploaded' : (r.publication_label ?? r.status ?? ''));

function bodyFor(l) {
  if (!l) return '<p class="note">Waiting for the Soma Machine: open it in this browser (or set the relay), or tap a floor on the map.</p>';
  const n = (floorIndex.get(l.id) ?? -1) + 1;
  const where = l.id === state.here.level ? 'where the machine is' : 'looked up (the machine is elsewhere)';
  if (state.tab === 'here') {
    const c = l.claims ?? {};
    return `<h2>${n ? `Floor ${n} · ` : ''}${esc(l.label)}</h2><p class="note">${where}</p>`
      + `<div class="eq">${esc(tex(l.equation))}</div>`
      + `<dl><dt>scale</dt><dd>${esc(l.length_scale)}</dd><dt>response</dt><dd>${esc(l.response_time)} <span class="note">${esc(l.response_time_basis)}</span></dd>`
      + `<dt>substrate</dt><dd>${esc(l.substrate)}</dd><dt>field</dt><dd>${esc(l.field)}</dd><dt>sector</dt><dd>${esc(l.sector)}</dd></dl>`
      + `<h3>The three rows</h3><dl>${['physical', 'field', 'mind'].map(k => `<dt>${k} <span class="badge ${esc(c[k])}">${esc(c[k] ?? '')}</span></dt><dd>${esc(l.atlas_rows?.[k])}</dd>`).join('')}</dl>`
      + `<h3>In plain words</h3><p>${esc(l.explain?.general ?? '')}</p>`;
  }
  if (state.tab === 'papers') {
    const papers = (l.resolved_sources ?? []).map(r => link(r.doi ? r.url : null, r.title, `${r.id} · ${pub(r)}`, r.id)).join('') || '<p class="note">No paper names this floor.</p>';
    const coll = (l.related_collections ?? []).map(r => link(r.doi ? r.url : null, r.title, `${r.id} · ${pub(r)}`, r.id)).join('');
    const shelf = [...(SECTOR_BOOKS[l.sector] ?? []), ...ALWAYS].map(s => books.get(s)).filter(Boolean)
      .map(b => link(b.doi ? b.url : null, b.title, `${b.id} · ${pub(b)}`, b.id)).join('');
    const open = textbookReading(l);
    const reading = open.length ? open.map(c => `<div class="item">${esc(c.title)}<small>${esc(c.auth)} · about ${esc(c.via.join(', '))}</small></div>`).join('')
      : '<p class="note">No open textbook chapter is about what this floor shows (the Any map counts the chapters).</p>';
    const ch = (data.shelf?.chapters?.[l.id] ?? []).map(t => `<div class="item">${esc(t)}<small>the Field Atlas course</small></div>`).join('') || '<p class="note">No course chapter maps this floor.</p>';
    return `<h2>${esc(l.label)}: the papers</h2><p class="note">From Dist/PAPERS.yaml: a DOI opens the published PDF; READ IT HERE the local build, uploaded or not.</p>${papers}${coll ? `<h3>In the collected works</h3>${coll}` : ''}`
      + `<h3>The books</h3>${shelf}<h3>The course chapters</h3>${ch}<h3>The open textbooks</h3>${reading}`;
  }
  if (state.tab === 'eras') {
    const here = ERAS.filter(e => floorOf(e.level) === l.id);
    return `<h2>${esc(l.label)}: its eras</h2><p class="note">${here.length} on this floor. Tap one to look it up; GO takes the machine there and then.</p>`
      + (here.map(e => `<button type="button" class="item${e.id === state.sel.era ? ' sel' : ''}${e.id === state.here.era ? ' here' : ''}" data-era="${e.id}">`
        + `${esc(e.time?.display ?? '')} · ${esc(e.label)} <span class="badge ${esc(e.badge)}">${esc(e.badge ?? '')}</span><small>${esc(e.summary ?? '')}</small></button>`).join('')
        || '<p class="note">No era sits on this floor.</p>');
  }
  if (state.tab === 'route') {
    const r = state.route;
    const legs = r ? r.views.map((v, i) => {
      const p = new URLSearchParams(String(v)); const lv = byId.get(p.get('level'));
      return `<button type="button" class="item${i === r.index ? ' here' : ''}" data-level="${esc(p.get('level') ?? '')}" data-era="${esc(p.get('era') ?? '')}">${i + 1} · ${esc(lv?.label ?? p.get('level') ?? '?')}${p.get('era') ? ` · ${esc(p.get('era'))}` : ''}<small>${esc(String(v))}</small></button>`;
    }).join('') : '';
    const tours = data.tours.map(t => `<button type="button" class="item${r?.id === t.id ? ' sel' : ''}" data-tour="${esc(t.id)}">${esc(t.title)}<small>${esc(String(t.summary ?? '').slice(0, 140))}</small></button>`).join('');
    return r ? `<h2>${esc(r.title)}</h2><p class="note">${r.live ? 'flying now, on the main screen' : 'a route to look over: tap a leg, GO to fly it'}</p>${legs}`
      + `${r.live ? '' : '<h3>Other routes</h3>' + tours}` : `<h2>The routes</h2><p class="note">The tours, as routes: pick one to see its legs on the map. A tour flown on the main screen shows here by itself.</p>${tours}`;
  }
  const reads = data.reading.filter(r => (r.levels ?? []).includes(l.id) || (r.levels ?? []).includes('all'))
    .map(r => link(r.url, `${r.title} · ${r.author}`, r.why)).join('');
  const qs = data.questions.filter(q => q.level === l.id).map(q => `<div class="item">${esc(q.question)}<small>${esc(q.short_answer)}</small></div>`).join('');
  return `<h2>${esc(l.label)}: further reading</h2>${reads}${qs ? `<h3>Questions asked here</h3>${qs}` : ''}`;
}

function draw() {
  drawMap();
  const l = byId.get(state.sel.level ?? state.here.level);
  $('ct-body').innerHTML = bodyFor(l);
  for (const b of document.querySelectorAll('#ct-tabs button')) b.classList.toggle('on', b.dataset.tab === state.tab);
  const h = byId.get(state.here.level);
  const he = ERAS[eraIndex.get(state.here.era)];
  $('ct-here').textContent = h ? `▸ ${(floorIndex.get(h.id) ?? -1) + 1} · ${h.label} · ${he ? `${he.label} (${he.time?.display ?? ''})` : 'now'}` : 'waiting for the Soma Machine';
  const s = state.sel;
  const differs = s.level && (s.level !== state.here.level || (s.era && s.era !== state.here.era));
  $('ct-go').hidden = !differs;
  if (differs) {
    const e = ERAS[eraIndex.get(s.era)];
    $('ct-go').textContent = `GO ▸ ${byId.get(s.level)?.label ?? s.level}${e ? ` · ${e.label}` : ''}`;
  }
}

$('ct-svg').addEventListener('click', ev => {
  const era = ev.target.closest('[data-era]')?.dataset.era;
  if (era) { const e = ERAS[eraIndex.get(era)]; return look(e.level, era); }
  const level = ev.target.closest('[data-level]')?.dataset.level;
  if (level) look(level);
});
$('ct-body').addEventListener('click', ev => {
  const t = ev.target.closest('[data-tour]');
  if (t) {
    const tour = data.tours.find(x => x.id === t.dataset.tour);
    state.route = { id: tour.id, title: tour.title, views: tour.steps.map(s => s.view), index: 0, live: false };
    const first = new URLSearchParams(String(state.route.views[0] ?? ''));
    if (first.get('level')) return look(first.get('level'), first.get('era') || null);
    return draw();
  }
  const b = ev.target.closest('button[data-era], button[data-level]');
  if (!b) return;
  const era = b.dataset.era || null;
  const level = b.dataset.level || (era ? ERAS[eraIndex.get(era)]?.level : null);
  if (state.route && !state.route.live && b.dataset.level) state.route.index = [...b.parentNode.querySelectorAll('button[data-level]')].indexOf(b);
  if (level) look(level, era);
});
for (const b of document.querySelectorAll('#ct-tabs button')) b.addEventListener('click', () => { state.tab = b.dataset.tab; draw(); });
$('ct-go').addEventListener('click', go);
$('ct-follow').addEventListener('click', () => setFollow(!state.follow));
addEventListener('resize', () => drawMap());
$('ct-full').addEventListener('click', () => (document.fullscreenElement ? document.exitFullscreen() : document.documentElement.requestFullscreen()).catch(() => {}));

// a start: the address's place (chart.html#level=...), then ask the machine where it is
if (location.hash.length > 1) arrive(new URLSearchParams(location.hash.slice(1)));
post({ type: 'hello', role: 'chart' });
if (relay) status(`following through the relay at ${relay.url}`);
draw();

window.chartTable = {
  get here() { return { ...state.here }; }, get sel() { return { ...state.sel }; }, get follow() { return state.follow; },
  get route() { return state.route; }, floors: FLOORS.length, eras: ERAS.length, told, look, go, floorOf,
};
