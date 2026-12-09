// efb.js: THE EFB (efb.html; the author, 3 Dec: "a 3D mini tablet in our 3D cockpit, click it, it expands to the EFB,
// the EFB can be moved to a new window ... what we need is like MSFS 2024 ... your flight plan screen should just be
// part of the EFB ... a route is a series of waypoints, a waypoint can also be a zoom change, otherwise like a normal
// nav system"). MSFS's Electronic Flight Bag in the Soma Machine's terms: a tablet with a sidebar and a dock of apps.
//   FLIGHT PLAN  MY ROUTE (tour.js's `soma-route`, the same route the app, the worlds and the [T]-Elevator show) as
//                waypoints: each a ZOOM (a level), a WORLD (a target) and/or a PLACE (a stop in the app), or a THOUGHT (a
//                chain of concepts a to p, ISS-162: folded as one waypoint, unfolded on a tap); add, move, drop;
//                NEXT LEG sequences the cockpit to the next waypoint
//   CHARTS       THE LIBRARY AT A FLOOR (ISS-158, the author, 9 Dec: "charts first"): the floor's chart table from the
//                model (its scale, time, substrate, field and equation; its claims beside the Field Atlas's rows; the
//                papers and collections about it, with their DOIs); the cockpit's floor while it answers
//   PILOT BOOK   the flights kept (the cockpit writes each as it is flown: when, its legs, the route it began with), with
//                the seconds of the knobs' RECORD that fall inside it, where RECORD was on
//   CHECKLISTS   a tour as a checklist: each step what to look at there, ticked when the cockpit has flown to its level
//                this flight, or by hand; LOAD AS ROUTE makes the tour the flight plan
//   AIRCRAFT     the vessel (HANGAR's, ISS-158): its form at the cockpit's floor and at every floor (vessel-forms.js),
//                and its skin (WIRE, FIELD, SILVER), set from here on the ship
//                + DATE an era as a waypoint; + WORM a wormhole (a document's claim that two levels share a structure)
//   MAP          THE ROUTE MAP (the author, 8 Dec: "one screen ... keep it a technical chart"): the vertical profile, the
//                levels for altitudes; thoughts as airways, each link's stress as line weight; the nav log; PRINT
//   WORLDS       the five made-up worlds, one the target
//   NAV LOG      the legs flown this flight
//   SETTINGS     the cockpit's right gauge; START: THE COCKPIT
// One page wherever it is: in the cockpit's overlay (?embed=1), popped out to its own window, or as a window in the
// app; it talks to the cockpit over a BroadcastChannel ('soma-cockpit'), and works on its own when none answers.
import { levels, models, worlds as allWorlds, tours, eras, televator } from './generated/app-data.js';
import { MAP } from './pages.js';
import { START_KEY } from './start.js';
import { bioLook, setBioLook, onBioLook } from './bio-look.js';
import { DEFAULT_ROUTE, MAGIC_ROUTE } from './route-default.js';
import { loadConcepts, chainBetween, linkStress, action, words, thoughtStep, isThought, WHERE } from './thought-paths.js';
import { legAudio } from './audio-model.js';
import { FORMS, formFor } from './vessel-forms.js';
import { CRAFTS } from './crafts.js';

const params = new URLSearchParams(location.search);
if (params.get('embed') === '1') {
  document.body.classList.add('embed');
  // Esc inside the tablet puts it down, as it does in the cockpit (the focus is in this frame after a click here)
  addEventListener('keydown', e => { if (e.key === 'Escape') parent.postMessage({ type: 'efb-key', key: 'Escape' }, location.origin); });
}
const root = document.getElementById('efb');
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const ROUTE = 'soma-route';
const readRoute = () => { try { return JSON.parse(localStorage.getItem(ROUTE) || '[]'); } catch { return []; } };
const writeRoute = r => { try { localStorage.setItem(ROUTE, JSON.stringify(r.slice(0, 24))); } catch { /* private mode */ } dispatchEvent(new CustomEvent('soma-route')); render(); };

// the levels and the worlds of its own (the cockpit's, when it answers, are the same model's)
const byId = new Map(levels.map(l => [l.id, l]));
const model = models.find(m => m.id === 'universal-20-branch') ?? models[0];
const ownLevels = model.levels.map(e => byId.get(e.level)).filter(Boolean)
  .map(f => ({ id: f.id, label: f.label, scale: String(f.length_scale?.display ?? f.length_scale ?? '').replace('[object Object]', '') }));
const ownWorlds = ['t1', 't2', 't3', 't4', 't5'].map(id => allWorlds.find(w => w.id === id)).filter(Boolean)
  .map(w => ({ id: w.id, name: w.name, kind: w.kind, cls: String(w.class).replace(/([a-z])([A-Z])/g, '$1 $2'), note: w.note }));
const PLACES = MAP.flatMap(s => s.stops.map(x => ({ stop: x.stop, title: x.title, section: s.short })));
// THE WORMHOLES (ISS-158, + WORM): a jump where a document claims two levels share a structure (the [T]-Elevator's WORM,
// televator.worms from Sherlock's MAC/FAC at build); the cockpit flies the level-to-level ones
const WORMS = Object.entries(televator?.worms ?? {}).filter(([k]) => k.startsWith('level:'))
  .flatMap(([k, list]) => list.filter(w => w.to?.level).map(w => ({ from: k.slice(6), to: w.to.level, document: w.document, line: w.line, quote: w.quote, similarity: w.similarity })));

let st = null;                      // the cockpit's state, while it answers
let lastHeard = 0;
let app = params.get('app') || 'plan';
let chartFloor = params.get('floor');   // CHARTS: the floor shown (else the cockpit's, else the first)
let concepts = null;                // the concepts a thought can pass through (thought-paths.js)
const unfolded = new Set();         // the thought waypoints shown unfolded, by index
loadConcepts().then(c => { concepts = c; render(); }).catch(() => {});
const floors = () => st?.floors ?? ownLevels;
const worlds = () => st?.worlds ?? ownWorlds;
const live = () => st && Date.now() - lastHeard < 6000;
const line = 'BroadcastChannel' in globalThis ? new BroadcastChannel('soma-cockpit') : null;
let vessel = null;                  // the ship's skin and form, while it answers (ship.js)
const stateKey = s => JSON.stringify(s ? [s.floor, s.world, s.gauge, s.era, s.theme, s.figure, s.flown?.length, s.floors?.length, s.worlds?.length] : null);
line?.addEventListener('message', ({ data }) => {
  if (data?.type === 'state') {
    // re-drawn only when what the page shows changed (Φ only in SHIP): a page re-drawn at the cockpit's rate loses an
    // open menu and a click
    const changed = !live() || stateKey(st) !== stateKey(data) || (app === 'ship' && st.phi !== data.phi);
    st = data; lastHeard = Date.now();
    if (changed) render(); else renderStatus();
  }
  else if (data?.type === 'vessel') { vessel = data; if (app === 'aircraft') render(); }
});
const hello = () => line?.postMessage({ type: 'hello' });
hello();
setInterval(() => { if (!live()) hello(); renderStatus(); }, 2500);
const tell = m => { line?.postMessage(m); setTimeout(hello, 200); };

// a waypoint, read: its level, world and place, and how it is named
function waypoint(step) {
  if (isThought(step)) {
    const th = step.thought, ls = linkStress(th.chain.length - 1, th.where, th.amount);
    return { fi: -1, thought: th, links: ls, S: action(ls), name: step.label ?? step.view, view: step.view ?? '' };
  }
  const q = new URLSearchParams(step.view ?? '');
  const fi = floors().findIndex(f => f.id === q.get('level'));
  const w = worlds().find(x => x.id === q.get('world'));
  const place = PLACES.find(p => p.stop === q.get('voyage'));
  const era = eras.find(e => e.id === q.get('era'));     // a DATE waypoint (ISS-158)
  const name = step.label ?? [place?.title, w?.name, fi >= 0 ? floors()[fi].label.toUpperCase() : null, era ? era.label.toUpperCase() : null].filter(Boolean)[0] ?? step.view;
  return { fi, w, place, era, worm: step.worm ?? null, name, view: step.view ?? '' };
}
const exp = s => Number(String(s).match(/10\^?(-?\d+(?:\.\d+)?)/)?.[1] ?? NaN);
const decades = (a, b) => {
  const d = Math.round(exp(floors()[b]?.scale) - exp(floors()[a]?.scale));
  return Number.isFinite(d) ? `${d > 0 ? '▲' : d < 0 ? '▼' : '='}${Math.abs(d)}` : '';
};

const APPS = [['plan', '✈', 'FLIGHT PLAN'], ['charts', '▦', 'CHARTS'], ['book', '▤', 'PILOT BOOK'], ['checks', '☑', 'CHECKLISTS'], ['aircraft', '⛴', 'AIRCRAFT'], ['map', '⇕', 'MAP'], ['ship', '⛭', 'SHIP'], ['worlds', '◎', 'WORLDS'], ['log', '≡', 'NAV LOG'], ['settings', '⚙', 'SETTINGS']];
function render() {
  const appsHtml = APPS.map(([id, icon, name]) => `<button type="button" data-app="${id}" class="${app === id ? 'is-on' : ''}"><b>${icon}</b>${name}</button>`).join('');
  root.innerHTML = `<nav class="efb__side">${appsHtml}</nav><main class="efb__main">${({ plan, charts, book, checks, aircraft, map, ship, worlds: worldsApp, log, settings })[app]()}</main>
    <nav class="efb__dock">${APPS.slice(0, 5).map(([id, icon, name]) => `<button type="button" data-app="${id}" class="${app === id ? 'is-on' : ''}"><b>${icon}</b>${name}</button>`).join('')}
    <span class="efb__status"></span></nav>`;
  for (const b of root.querySelectorAll('button')) b.classList.add('ui-own');   // the EFB's own look, not the app's buttons
  renderStatus();
}
function renderStatus() {
  const s = root.querySelector('.efb__status');
  if (!s) return;
  const here = live() ? floors().find(f => f.id === st.floor) : null;
  s.className = `efb__status${live() ? ' is-live' : ''}`;
  s.textContent = live() ? `● THE COCKPIT · ${here?.label.toUpperCase() ?? ''} · ${new Date().toTimeString().slice(0, 5)}` : '○ NOT CONNECTED: open the cockpit';
}

function plan() {
  const route = readRoute(), here = live() ? floors().findIndex(f => f.id === st.floor) : -1;
  let prev = here, nextShown = false;
  const rows = route.map((step, k) => {
    const wp = waypoint(step);
    const tags = `${wp.fi >= 0 ? '<span class="tag zoom">ZOOM</span>' : ''}${wp.w ? '<span class="tag world">WORLD</span>' : ''}${wp.place ? '<span class="tag place">PLACE</span>' : ''}${wp.thought ? '<span class="tag thought">THOUGHT</span>' : ''}${wp.era ? '<span class="tag date">DATE</span>' : ''}${wp.worm ? '<span class="tag worm">WORM</span>' : ''}`;
    const flies = (wp.fi >= 0 && wp.fi !== here) || (wp.w && (!live() || wp.w.id !== st.world)) || Boolean(wp.thought) || (wp.era && (!live() || wp.era.label !== st.era));
    const isNext = live() && flies && !nextShown;
    if (isNext) nextShown = true;
    const delta = wp.fi >= 0 && prev >= 0 ? decades(prev, wp.fi) : '';
    if (wp.fi >= 0) prev = wp.fi;
    // GO flies the cockpit there (never leaves it: the author, 3 Dec); off the cockpit, the place opens in the app
    const go = live() ? `<button class="btn mini" data-goto="${k}" title="Fly there: the waypoints before it are passed">GO ▸</button>`
      : wp.place ? `<a class="btn mini" href="./index.html#${esc(wp.view)}" title="Open this place in the app">OPEN ▸</a>` : '';
    const name = wp.thought ? `<span class="fold" data-fold="${k}" title="Unfold or fold the thought's inner route">${unfolded.has(k) ? '▾' : '▸'} ${esc(wp.name)}</span> <small>${wp.links.length} LINKS · ${esc(WHERE.find(x => x[0] === wp.thought.where)?.[1] ?? '')} · S ${wp.S.toFixed(1)}</small>` : esc(wp.name);
    // THE LEG's audio (ISS-164): made in the Music Studio, shown here, for a leg between two of the model's places
    const before = k ? route[k - 1].code : [DEFAULT_ROUTE, MAGIC_ROUTE].find(R => R?.id === step.from)?.start.code;
    const la = before && step.code ? legAudio(before, step.code) : null;
    // REDUNDANT, hidden (9 Dec, the author: the wrong structure, ISS-164): the leg's ♪ line
    const sound = la && false ? ` <span class="tag sound" data-leg="${esc(`${la.from}>${la.to}`)}" title="This leg's audio, made in the Music Studio: ${esc(la.direction.join(' + ') || 'no direction yet')}">♪ ${esc(la.state.toUpperCase())}</span>` : '';
    const inner = wp.thought && unfolded.has(k) ? wp.thought.chain.map((c, i) => `<tr class="sub"><td></td><td></td><td>${i ? `<i>${esc(c.rel)}</i> ` : ''}${esc(words(c.concept))}</td>
      <td colspan="4">${i ? `<span class="stress" style="width:${Math.round(4 + 60 * wp.links[i - 1])}px" title="the stress on this link: ${wp.links[i - 1].toFixed(2)}"></span>` : ''}</td></tr>`).join('') : '';
    return `<tr class="${isNext ? 'is-next' : ''}"><td>${String(k + 1).padStart(2, '0')}</td><td>${tags}</td><td>${name} ${go}${sound}</td>
      <td>${wp.fi >= 0 ? `${wp.fi + 1} · ${esc(floors()[wp.fi].scale)}` : wp.thought ? 'IN PLACE' : wp.era ? esc(wp.era.time?.display ?? '') : '—'}</td><td>${delta}</td><td>${isNext ? 'NEXT' : ''}</td>
      <td><button class="btn mini" data-move="${k}:-1" title="Earlier">▲</button> <button class="btn mini" data-move="${k}:1" title="Later">▼</button> <button class="btn mini" data-drop="${k}" title="Drop">✕</button></td></tr>${inner}`;
  }).join('');
  const levelOpts = floors().map((f, i) => `<option value="${f.id}">${i + 1} · ${esc(f.label)}</option>`).reverse().join('');
  const worldOpts = worlds().map(w => `<option value="${w.id}">${esc(w.name)} · ${esc(w.kind)}</option>`).join('');
  const placeOpts = PLACES.map(p => `<option value="${p.stop}">${esc(p.section)} · ${esc(p.title)}</option>`).join('');
  const conceptOpts = sel => (concepts?.concepts ?? []).map(c => `<option value="${esc(c)}" ${c === sel ? 'selected' : ''}>${esc(words(c))}</option>`).join('');
  // + THOUGHT: a chain from a to p through the concepts, its stress set on its own knob (where it sits, how hard)
  const thoughtAdd = concepts ? `<span class="thought-add"><select data-pick="ta" title="The thought starts at">${conceptOpts('LimbicSystem')}</select> →
      <select data-pick="tp" title="and ends at">${conceptOpts('HumanBody')}</select>
      <select data-pick="tw" title="Where the stress sits">${WHERE.map(([id, n]) => `<option value="${id}">${n}</option>`).join('')}</select>
      <input type="range" data-pick="tx" min="0" max="1" step="0.05" value="0.5" title="How hard: the stress, set on its own knob" />
      <button class="btn" data-do="thought">+ THOUGHT</button></span>` : '';
  return `<h1>FLIGHT PLAN <small>MY ROUTE · ${route.length} WAYPOINT${route.length === 1 ? '' : 'S'}</small></h1>
    <p class="efb__sub">A route is a series of waypoints; a waypoint is a ZOOM (a level), a WORLD (a target) or a PLACE in the app, or more than one; or a THOUGHT, a chain of concepts from one to another, folded as one waypoint as an airway is one line of a plan (tap it to unfold). The cockpit flies the zooms and the worlds, and a thought link by link where it is; NEXT LEG goes to the next waypoint and takes it off the plan.</p>
    <table><thead><tr><th>#</th><th>TYPE</th><th>WAYPOINT</th><th>LEVEL · SCALE</th><th>Δ</th><th></th><th></th></tr></thead>
    <tbody>${live() ? `<tr class="is-now"><td>▶</td><td><span class="tag zoom">NOW</span></td><td>${esc(floors()[here]?.label.toUpperCase())}${st.world ? ` · ${esc(worlds().find(w => w.id === st.world)?.name)}` : ''}</td><td>${here + 1} · ${esc(floors()[here]?.scale)}</td><td></td><td>HERE</td><td></td></tr>` : ''}
    ${rows || '<tr><td colspan="7">No waypoints yet: add one below, or build a route in the app (MY ROUTE).</td></tr>'}</tbody></table>
    <div class="bar"><button class="btn is-go" data-do="next" ${live() ? '' : 'disabled'}>⏭ NEXT LEG</button>
      <button class="btn" data-do="here" ${live() ? '' : 'disabled'}>+ HERE</button>
      <select data-pick="floor">${levelOpts}</select><button class="btn" data-do="floor">+ ZOOM</button>
      <select data-pick="world">${worldOpts}</select><button class="btn" data-do="world">+ WORLD</button>
      <select data-pick="place">${placeOpts}</select><button class="btn" data-do="place">+ PLACE</button>
      <select data-pick="era" title="A date: the eras, the Big Bang to today">${eras.map(e => `<option value="${e.id}">${esc(e.label)} · ${esc(e.time?.display ?? '')}</option>`).join('')}</select><button class="btn" data-do="date" title="A DATE waypoint: the cockpit flies to that era (TIME)">+ DATE</button>
      <select data-pick="worm" title="A wormhole: two levels a document says share a structure">${WORMS.map((w, i) => `<option value="${i}">${esc(byId.get(w.from)?.label ?? w.from)} → ${esc(byId.get(w.to)?.label ?? w.to)} · ${esc(w.document)} l.${w.line}</option>`).join('')}</select><button class="btn" data-do="worm" title="A WORM waypoint: the cockpit jumps to the level a document says has the same structure, the document's line on the glass">+ WORM</button>
      ${thoughtAdd}
      <button class="btn" data-do="clear">CLEAR</button><button class="btn" data-do="default" title="${esc(DEFAULT_ROUTE.name)}">LOAD: EXPEDITION 01 · THE GRAND TOUR</button><button class="btn" data-do="magic" title="${esc(MAGIC_ROUTE.name)}">LOAD: EXPEDITION 02 · THE MAGICAL TRIP</button></div>`;
}

// THE ROUTE MAP: the vertical profile as a technical chart. x the waypoints in order, y the levels (the largest at the
// top, as altitudes); a thought is an airway flown in place at the level before it, its links drawn by their stress
// (line weight), a bar at its end when the stress sits there; tap it to unfold its concepts. Under it, the nav log.
function map() {
  const fl = floors(), n = fl.length, steps = readRoute().map(waypoint);
  const here = live() ? fl.findIndex(f => f.id === st.floor) : -1;
  const brain = fl.findIndex(f => /brain/.test(f.id));
  let at = here >= 0 ? here : steps.find(w => w.fi >= 0)?.fi ?? (brain >= 0 ? brain : Math.floor(n / 2));
  const pts = [...(here >= 0 ? [{ fi: here, name: 'NOW', k: -1 }] : [])];
  steps.forEach((w, k) => { if (w.fi >= 0) { at = w.fi; pts.push({ fi: w.fi, name: w.name, k }); } else if (w.thought) pts.push({ fi: at, name: w.name, k, th: w }); });
  const Wd = 900, Hd = 440, x0 = 250, x1 = Wd - (pts.at(-1)?.th ? 130 : 40), y = i => 22 + (n - 1 - i) * ((Hd - 50) / Math.max(1, n - 1));
  const slot = pts.length < 2 ? 0 : (x1 - x0) / (pts.length - 1);
  const x = k => pts.length < 2 ? (x0 + x1) / 2 : x0 + k * slot;
  const half = Math.max(24, Math.min(90, slot * 0.38));
  const ends = pts.map((p, k) => p.th ? [x(k) - half, x(k) + half] : [x(k), x(k)]);
  const grid = fl.map((f, i) => `<line x1="${x0 - 8}" y1="${y(i)}" x2="${x1 + 20}" y2="${y(i)}" stroke="#141b28" /><text x="${x0 - 12}" y="${y(i) + 3}" text-anchor="end" fill="${i === here ? '#39ff9e' : '#7d88a6'}">${i + 1} ${esc(f.label.toUpperCase().slice(0, 22))}</text>`).join('');
  const legs = pts.slice(1).map((p, k) => `<line x1="${ends[k][1]}" y1="${y(pts[k].fi)}" x2="${ends[k + 1][0]}" y2="${y(p.fi)}" stroke="#ff9a2e" stroke-width="2.5" />`).join('');
  const marks = pts.map((p, k) => {
    const cx = x(k), cy = y(p.fi);
    if (!p.th) return `<circle cx="${cx}" cy="${cy}" r="${p.k < 0 ? 7 : 5}" fill="${p.k < 0 ? '#39ff9e' : '#5ee7ff'}" /><text x="${cx}" y="${cy - 10}" text-anchor="${k === 0 ? 'start' : 'middle'}" fill="#c9d4f2">${esc(String(p.name).slice(0, 16))}</text>`;
    const th = p.th, L = th.links.length, [a, b] = ends[k], open = unfolded.has(p.k);
    const tl = `◇ ${String(th.name).toUpperCase().slice(0, 34)}`, tw = 14 + 6.2 * tl.length;
    const segs = th.links.map((s, i) => `<line x1="${a + (b - a) * i / L}" y1="${cy}" x2="${a + (b - a) * (i + 1) / L}" y2="${cy}" stroke="#c8a2ff" stroke-width="${(1.5 + 7 * s).toFixed(1)}" stroke-linecap="butt" />`).join('');
    const endBar = th.thought.where !== 'along' ? `<line x1="${b}" y1="${cy - 5 - 12 * th.thought.amount}" x2="${b}" y2="${cy + 5 + 12 * th.thought.amount}" stroke="#c8a2ff" stroke-width="3" />` : '';
    const ticks = open ? th.thought.chain.map((c, i) => { const tx = a + (b - a) * i / L; return `<circle cx="${tx}" cy="${cy}" r="2.6" fill="#05070c" stroke="#c8a2ff" /><text x="${tx}" y="${cy + 12}" transform="rotate(40 ${tx} ${cy + 12})" fill="#a99bd0" style="font-size:8px">${esc(words(c.concept).slice(0, 26))}</text>`; }).join('') : '';
    return `<g data-fold="${p.k}" style="cursor:pointer"><title>${esc(th.name)}: ${L} links, S ${th.S.toFixed(1)} (tap to ${open ? 'fold' : 'unfold'})</title><rect x="${a - 4}" y="${cy - 26}" width="${b - a + 8}" height="${open ? 80 : 40}" fill="transparent" />${segs}${endBar}
      <rect x="${(a + b) / 2 - tw / 2}" y="${cy - 26}" width="${tw}" height="14" rx="3" fill="#120d1e" stroke="#c8a2ff" stroke-width="0.8" /><text x="${(a + b) / 2}" y="${cy - 16}" text-anchor="middle" fill="#e6dcff">${esc(tl)}</text>${ticks}</g>`;
  }).join('');
  const era = st?.era ?? null;
  let weather = null; try { weather = localStorage.getItem('soma-weather'); } catch { /* private mode */ }
  let prev = here;
  const logRows = steps.map((w, k) => {
    const kind = w.thought ? 'THOUGHT' : [w.fi >= 0 && 'ZOOM', w.w && 'WORLD', w.place && 'PLACE'].filter(Boolean).join('+') || '—';
    const d = w.fi >= 0 && prev >= 0 ? decades(prev, w.fi) : ''; if (w.fi >= 0) prev = w.fi;
    const stress = w.thought ? `${WHERE.find(x => x[0] === w.thought.where)?.[1] ?? ''} · ${w.thought.amount.toFixed(2)} · S ${w.S.toFixed(1)}` : '';
    return `<tr><td>${String(k + 1).padStart(2, '0')}</td><td>${kind}</td><td>${esc(w.name)}${w.thought ? ` <small>(${w.links.length} links)</small>` : ''}</td><td>${w.fi >= 0 ? `${w.fi + 1} ${esc(fl[w.fi].label.toUpperCase())}` : w.thought ? 'IN PLACE' : '—'}</td><td>${d}</td><td>${stress}</td></tr>`;
  }).join('');
  return `<h1>MAP <small>THE ROUTE MAP · THE VERTICAL PROFILE THROUGH THE ${n} LEVELS</small></h1>
    <p class="efb__sub">As MSFS's vertical profile, the zoom for the altitude: each waypoint at its level, the legs between them. A thought is an airway flown in place: its line as heavy as each link's stress, a bar at its end when the stress sits there; tap it to unfold its concepts.</p>
    <svg viewBox="0 0 ${Wd} ${Hd}" width="100%" style="max-height:58vh">${grid}${legs}${marks}</svg>
    <p class="chart-cond">CONDITIONS · THE ERA <b>${esc(era ?? 'today')}</b> · THE WEATHER INSIDE <b>${esc(weather ?? 'not set')}</b> · ${steps.length} WAYPOINT${steps.length === 1 ? '' : 'S'}</p>
    <table class="navlog"><thead><tr><th>#</th><th>KIND</th><th>WAYPOINT</th><th>LEVEL</th><th>Δ</th><th>STRESS</th></tr></thead><tbody>${logRows || '<tr><td colspan="6">No waypoints: build the plan in FLIGHT PLAN.</td></tr>'}</tbody></table>
    <div class="bar noprint"><button class="btn" data-do="print" title="The chart and the nav log on one sheet">⎙ PRINT</button></div>`;
}

// SHIP: what the console's screens did, in the EFB now (the author: "all in the EFB")
function ship() {
  const here = live() ? floors().findIndex(f => f.id === st.floor) : -1, dis = live() ? '' : 'disabled';
  return `<h1>SHIP <small>${live() ? `LEVEL ${here + 1}/${floors().length} · ${esc(floors()[here]?.label.toUpperCase())} · ${esc(floors()[here]?.scale)}` : 'NOT CONNECTED'}</small></h1>
    <p class="efb__sub">${live() ? `The date: ${esc(st.era ?? 'today')} · Φ ${Number(st.phi).toFixed(2)}` : 'Open the cockpit to fly it from here.'}</p>
    <h3>THE ROUTE</h3><div class="bar"><button class="btn is-go" data-run="start" ${dis}>▶ START</button><button class="btn" data-run="pause" ${dis}>❚❚ PAUSE</button><button class="btn" data-run="stop" ${dis}>■ STOP</button><button class="btn" data-do="next" ${dis}>⏭ NEXT LEG</button></div>
    <h3>THE LEVEL</h3><div class="bar"><button class="btn" data-act="down" ${dis}>▼ DOWN</button><button class="btn" data-act="up" ${dis}>▲ UP</button></div>
    <h3>THE DATE</h3><div class="bar"><button class="btn" data-act="earlier" ${dis}>◂ EARLIER</button><button class="btn" data-act="later" ${dis}>LATER ▸</button><button class="btn" data-act="now" ${dis}>NOW</button></div>
    <h3>THE SHIP</h3><div class="bar"><button class="btn" data-act="horn" ${dis}>♪ HORN</button><button class="btn" data-act="leave" ${dis}>◂ GO OUTSIDE</button><button class="btn" data-act="app" ${dis}>THE APP ▸</button></div>`;
}

function worldsApp() {
  return `<h1>WORLDS <small>THE MADE-UP WORLDS ROUND T-0</small></h1><p class="efb__sub">One is the target: outside the canopy, and its hologram on the dash.</p>
    <div class="cards">${worlds().map(w => `<div class="card${live() && st.world === w.id ? ' is-on' : ''}"><b>${esc(w.name)}</b> · ${esc(w.kind)} · ${esc(w.cls)}<p>${esc(w.note)}</p>
      <button class="btn" data-target="${w.id}" ${live() ? '' : 'disabled'}>TARGET</button> <button class="btn" data-wpworld="${w.id}">+ WAYPOINT</button></div>`).join('')}</div>`;
}

function log() {
  const legs = live() ? st.flown : [];
  const name = id => floors().find(f => f.id === id)?.label.toUpperCase() ?? id;
  return `<h1>NAV LOG <small>THE LEGS FLOWN THIS FLIGHT</small></h1>
    <table><thead><tr><th>#</th><th>TIME</th><th>FROM</th><th>TO</th><th>Δ</th></tr></thead><tbody>
    ${legs.map((l, k) => { const a = floors().findIndex(f => f.id === l.from), b = floors().findIndex(f => f.id === l.to);
      return `<tr><td>${k + 1}</td><td>${new Date(l.at).toTimeString().slice(0, 8)}</td><td>${esc(name(l.from))}</td><td>${esc(name(l.to))}</td><td>${decades(a, b)}</td></tr>`; }).reverse().join('')
      || `<tr><td colspan="5">${live() ? 'No legs yet.' : 'Not connected: the log is the cockpit\'s.'}</td></tr>`}</tbody></table>`;
}

// AIRCRAFT: the vessel's form, floor by floor, and its skin
function aircraft() {
  const here = live() ? st.floor : null, now = here ? formFor(here) : null;
  const name = id => byId.get(id)?.label ?? id;
  const rows = Object.entries(FORMS).map(([id, f]) => `<tr class="${id === now ? 'is-next' : ''}"><td>${esc(f.name)}</td>
    <td>${f.floors.length ? esc(f.floors.map(name).join(', ')) : '—'}</td><td>${esc(f.what)}</td></tr>`).join('');
  const skins = [['wire', 'WIRE · a wireframe, sparse to a pencil drawing'], ['field', 'FIELD · the wires are field lines: the hull breathes, POKE rings it'], ['silver', 'SILVER · a polished hull, the lines faint over it']];
  const can = Boolean(vessel);
  return `<h1>AIRCRAFT <small>THE VESSEL</small></h1>
    <p class="efb__sub">The vessel takes each floor's own self-holding body (the vessel as a dependent type, one form per level; inside, the cockpit stays the same). Its forms are interpretive pictures of each level's real entity.</p>
    <h3>NOW</h3><p>${now ? `<b>${esc(FORMS[now].name)}</b> · AT ${esc(name(here).toUpperCase())}: ${esc(FORMS[now].what)}` : 'Not connected: open the cockpit to see the vessel\'s form now.'}</p>
    <h3>THE THEME</h3><p class="efb__sub">DEFAULT: the vessel takes each level's own body. SCI-FI: the craft for the state of matter it moves through (plane, car, sub, the Mole, the microscope; rocket, ship and station in vacuum; a solar probe in plasma). Seen from FOLLOW; the cockpit stays your size, the hull shrinks round it below human scale and grows above.${live() && st.craft ? ` Now: <b>${esc(st.craft)}</b> in ${esc(String(st.medium ?? '').toUpperCase())}.` : ''}</p>
    ${[['default', 'DEFAULT · THE LEVEL\'S OWN BODY'], ['scifi', 'SCI-FI · THE CRAFT FOR ITS MEDIUM']].map(([id, n]) => `<label class="opt"><input type="radio" name="theme" value="${id}" ${(st?.theme ?? 'default') === id ? 'checked' : ''} ${live() ? '' : 'disabled'} /> ${n}</label>`).join('')}
    <h3>THE SKIN</h3>${skins.map(([id, n]) => `<label class="opt"><input type="radio" name="skin" value="${id}" ${vessel?.skin === id ? 'checked' : ''} ${can ? '' : 'disabled'} /> ${n}</label>`).join('')}
    ${can ? '' : '<p class="efb__sub">The skin is set on the ship: open the cockpit.</p>'}
    <h3>THE FORMS</h3><table class="chart"><thead><tr><th>FORM</th><th>AT</th><th>WHAT</th></tr></thead><tbody>${rows}</tbody></table>
    <h3>THE CRAFTS (SCI-FI)</h3><table class="chart"><thead><tr><th>CRAFT</th><th>WHAT</th></tr></thead><tbody>${Object.values(CRAFTS).map(c => `<tr><td>${esc(c.name)}</td><td>${esc(c.what)}</td></tr>`).join('')}</tbody></table>`;
}

// CHECKLISTS: a tour, step by step; ticked as flown (the cockpit's legs this flight) or by hand (kept per tour)
let checkTour = params.get('tour') || 'grand-tour';
const readTicks = () => { try { return JSON.parse(localStorage.getItem('soma-checklist') || '{}'); } catch { return {}; } };
const stepLevel = s => new URLSearchParams(s.view ?? '').get('level');
function checks() {
  const tour = tours.find(x => x.id === checkTour) ?? tours[0];
  if (!tour) return '<h1>CHECKLISTS</h1><p class="efb__sub">No tours in the model.</p>';
  const hand = new Set(readTicks()[tour.id] ?? []);
  const reached = new Set(live() ? [st.floor, ...(st.flown ?? []).map(l => l.to)] : []);
  const name = id => floors().find(f => f.id === id)?.label.toUpperCase() ?? byId.get(id)?.label.toUpperCase() ?? '';
  let done = 0;
  const rows = tour.steps.map((s, k) => {
    const lv = stepLevel(s), flownTo = lv && reached.has(lv), on = flownTo || hand.has(k);
    if (on) done++;
    return `<tr class="${on ? 'is-done' : ''}"><td>${String(k + 1).padStart(2, '0')}</td>
      <td><label title="${flownTo ? 'Flown: the cockpit reached this level this flight' : 'Tick by hand'}"><input type="checkbox" data-tick="${k}" ${on ? 'checked' : ''} ${flownTo ? 'disabled' : ''} /></label></td>
      <td>${esc(lv ? name(lv) : (s.view ?? ''))}</td><td>${esc(s.say ?? '')}</td><td>${s.label ? `<span class="tag">${esc(s.label)}</span>` : ''}</td></tr>`;
  }).join('');
  const opts = tours.map(x => `<option value="${x.id}" ${x.id === tour.id ? 'selected' : ''}>${esc(x.title)} · ${x.steps.length}</option>`).join('');
  return `<h1>CHECKLISTS <small>${esc(tour.title.toUpperCase())} · ${done} OF ${tour.steps.length}</small></h1>
    <p class="efb__sub">${esc(tour.summary ?? '')} Each step says what to look at there; it is ticked when the cockpit has flown to its level this flight, or by hand.</p>
    <p><select data-pick="ct" title="The tour">${opts}</select> <button class="btn" data-do="tourroute" title="Make this tour the flight plan">LOAD AS ROUTE</button>
      <button class="btn" data-do="untick" title="Clear the ticks made by hand">CLEAR TICKS</button></p>
    <table class="checklist"><thead><tr><th>#</th><th>✓</th><th>WHERE</th><th>WHAT TO LOOK AT</th><th>LABEL</th></tr></thead><tbody>${rows}</tbody></table>`;
}

// THE PILOT BOOK: the flights the cockpit kept, newest first
const readBook = () => { try { return JSON.parse(localStorage.getItem('soma-pilot-book') || '[]'); } catch { return []; } };
function recordSeconds(from, to) {
  let r = null; try { r = JSON.parse(localStorage.getItem('soma-knobs-record') || 'null'); } catch { /* private mode */ }
  if (!r?.samples?.length) return 0;
  return r.samples.filter(s => { const at = r.started + s.t * 1000; return at >= from && at <= to; }).length;
}
function book() {
  const flights = readBook();
  const name = id => floors().find(f => f.id === id)?.label.toUpperCase() ?? id;
  const rows = flights.map((f, k) => {
    const a = f.legs[0], z = f.legs.at(-1), when = new Date(f.id);
    const span = decades(floors().findIndex(x => x.id === a?.from), floors().findIndex(x => x.id === z?.to));
    const rec = recordSeconds(f.id - 1000, (z?.at ?? f.id) + 60000);
    return `<tr><td>${k + 1}</td><td>${when.toLocaleDateString('en-CA')} ${when.toTimeString().slice(0, 5)}</td><td>${f.legs.length}</td>
      <td>${esc(name(a?.from))} → ${esc(name(z?.to))}</td><td>${span}</td><td title="${esc((f.route ?? []).join(' · '))}">${(f.route ?? []).length}</td>
      <td>${rec ? `${rec} s` : '—'}</td></tr>`;
  }).reverse().join('');
  return `<h1>PILOT BOOK <small>THE FLIGHTS KEPT ON THIS MACHINE</small></h1>
    <p class="efb__sub">The cockpit keeps each flight as it is flown: when, its legs, and the route it began with (hover the count). RECORD: the seconds of the knobs' record inside the flight, where RECORD (THE INSTRUMENT) was on.</p>
    <table class="book"><thead><tr><th>#</th><th>DATE</th><th>LEGS</th><th>FROM → TO</th><th>Δ</th><th>ROUTE</th><th>RECORD</th></tr></thead><tbody>
    ${rows || '<tr><td colspan="7">No flights yet: fly a leg in the cockpit.</td></tr>'}</tbody></table>
    ${flights.length ? '<p><button class="btn" data-do="clearbook" title="Forget every flight kept on this machine">CLEAR THE BOOK</button></p>' : ''}`;
}

// CHARTS: the library at a floor, read from the model (registry/levels through generate.py)
function charts() {
  const ids = floors().map(f => f.id);
  const id = (chartFloor && byId.has(chartFloor)) ? chartFloor : (live() && byId.has(st.floor)) ? st.floor : ids[0];
  const L = byId.get(id);
  if (!L) return '<h1>CHARTS</h1><p class="efb__sub">No floor in the model.</p>';
  const opts = floors().map((f, i) => `<option value="${f.id}" ${f.id === id ? 'selected' : ''}>${i + 1} · ${esc(f.label)}</option>`).reverse().join('');
  const txt = v => esc(typeof v === 'object' && v ? (v.display ?? JSON.stringify(v)) : v);
  const rows = [['SCALE', txt(L.length_scale)], ['RESPONSE', `${txt(L.response_time)}${L.response_time_basis ? ` <small>${esc(L.response_time_basis)}</small>` : ''}`],
    ['SUBSTRATE', txt(L.substrate)], ['FIELD', txt(L.field)], ['EQUATION', `<code>${esc(L.equation)}</code>`]]
    .filter(([, v]) => v && v !== 'undefined').map(([k, v]) => `<tr><th>${k}</th><td>${v}</td></tr>`).join('');
  const claims = Object.entries(L.claims ?? {}).map(([k, label]) => `<tr><th>${esc(k.toUpperCase())}</th><td><span class="tag">${esc(label)}</span></td>
    <td>${esc(L.atlas_rows?.[k] ?? '')}</td></tr>`).join('');
  const item = s => `<tr><td>${esc(s.id)}</td><td>${s.url ? `<a href="${esc(s.url)}" target="_blank" rel="noopener">${esc(s.title)}</a>` : esc(s.title)}</td>
    <td>${esc(s.doi ?? '')}</td><td>${esc(s.publication_label ?? s.status ?? '')}</td></tr>`;
  const papers = (L.resolved_sources ?? []).map(item).join('');
  const books = (L.related_collections ?? []).map(item).join('');
  return `<h1>CHARTS <small>THE LIBRARY AT A FLOOR</small></h1>
    <p class="efb__sub">Each floor's chart, from the model: what the floor is, what [T]-Theory claims there and with what label (beside the Field Atlas's row), and the papers and collections about it.${live() ? ' The cockpit\'s floor is shown unless you pick another.' : ''}</p>
    <p><select data-pick="cf" title="The floor">${opts}</select></p>
    <h3>${esc(L.label.toUpperCase())} <small>${esc(L.code ?? '')}</small></h3>
    <table class="chart"><tbody>${rows}</tbody></table>
    <h3>THE CLAIMS</h3><table class="chart"><thead><tr><th>LAYER</th><th>LABEL</th><th>THE FIELD ATLAS</th></tr></thead><tbody>${claims || '<tr><td colspan="3">None recorded.</td></tr>'}</tbody></table>
    <h3>THE PAPERS</h3><table class="chart"><thead><tr><th>ID</th><th>TITLE</th><th>DOI</th><th></th></tr></thead><tbody>${papers || '<tr><td colspan="4">No paper names this floor yet.</td></tr>'}</tbody></table>
    ${books ? `<h3>THE COLLECTIONS</h3><table class="chart"><thead><tr><th>ID</th><th>TITLE</th><th>DOI</th><th></th></tr></thead><tbody>${books}</tbody></table>` : ''}`;
}

function settings() {
  const g = st?.gauge ?? 'phi';
  let start = 'worlds'; try { start = localStorage.getItem(START_KEY) || 'worlds'; } catch { /* private mode */ }
  return `<h1>SETTINGS</h1>
    <h3>THE COCKPIT'S RIGHT GAUGE</h3><p class="efb__sub">Down the right of the glass; the levels are always on the left.</p>
    ${[['phi', 'Φ · THE FIELD'], ['date', 'THE DATE (the eras)'], ['none', 'NONE']].map(([id, name]) => `<label class="opt"><input type="radio" name="gauge" value="${id}" ${g === id ? 'checked' : ''} ${live() ? '' : 'disabled'} /> ${name}</label>`).join('')}
    <h3>THE LOOK</h3><p class="efb__sub">The worlds outside the canopy and the chambers: the app's setting.</p>
    ${[['neon', 'NEON · fluorescence on the dark'], ['warm', 'WARM · the film\'s backlit resin, an exhibition\'s photoreal warm']].map(([id, name]) => `<label class="opt"><input type="radio" name="look" value="${id}" ${bioLook() === id ? 'checked' : ''} /> ${name}</label>`).join('')}
    <h3>THE FIGURE FOR SCALE</h3><label class="opt"><input type="checkbox" data-figure ${(st?.figure ?? true) ? 'checked' : ''} ${live() ? '' : 'disabled'} /> A crew member beside the vessel, seen from FOLLOW (and on the generator pages), so the world has a size</label>
    <h3>START</h3><label class="opt"><input type="checkbox" data-start ${start === 'cockpit' ? 'checked' : ''} /> THE COCKPIT is the Soma Machine's first screen (else THE WORLDS)</label>
    <p class="efb__sub">${document.body.classList.contains('embed') ? 'This EFB is in the cockpit: ⇗ on its frame pops it out to its own window.' : '<a class="btn" href="./ship.html?view=cockpit&rest=1" title="The cockpit as a room, at rest: a flight is set off in JOURNEY (rule 12)">◂ THE COCKPIT</a>'}</p>`;
}

root.addEventListener('click', e => {
  const a = e.target.closest('[data-app]'); if (a) { app = a.dataset.app; render(); return; }
  const fo = e.target.closest('[data-fold]'); if (fo) { const k = Number(fo.dataset.fold); if (unfolded.has(k)) unfolded.delete(k); else unfolded.add(k); render(); return; }
  const mv = e.target.closest('[data-move]');
  if (mv) { const [k, d] = mv.dataset.move.split(':').map(Number), r = readRoute(), j = k + d; if (j >= 0 && j < r.length) { [r[k], r[j]] = [r[j], r[k]]; unfolded.clear(); writeRoute(r); } return; }
  const dr = e.target.closest('[data-drop]'); if (dr) { const r = readRoute(); r.splice(Number(dr.dataset.drop), 1); unfolded.clear(); writeRoute(r); return; }
  const tg = e.target.closest('[data-target]'); if (tg) { tell({ type: 'world', id: tg.dataset.target }); return; }
  const gt = e.target.closest('[data-goto]'); if (gt) { tell({ type: 'goto', k: Number(gt.dataset.goto) }); return; }
  const ac = e.target.closest('[data-act]'); if (ac) { tell({ type: 'act', act: ac.dataset.act }); return; }
  const rn = e.target.closest('[data-run]'); if (rn) { tell({ type: 'run', cmd: rn.dataset.run }); return; }
  const ww = e.target.closest('[data-wpworld]'); if (ww) { writeRoute([...readRoute(), { view: `world=${ww.dataset.wpworld}`, from: 'efb' }]); return; }
  const b = e.target.closest('[data-do]'); if (!b) return;
  const pick = k => root.querySelector(`[data-pick="${k}"]`)?.value;
  const add = view => writeRoute([...readRoute(), { view, from: 'efb' }]);
  if (b.dataset.do === 'next') tell({ type: 'next' });
  else if (b.dataset.do === 'here' && live()) add(`level=${st.floor}${st.world ? `&world=${st.world}` : ''}`);
  else if (b.dataset.do === 'floor') add(`level=${pick('floor')}`);
  else if (b.dataset.do === 'world') add(`world=${pick('world')}`);
  else if (b.dataset.do === 'place') add(`voyage=${pick('place')}`);
  else if (b.dataset.do === 'date') add(`era=${pick('era')}`);
  else if (b.dataset.do === 'worm') {
    const w = WORMS[Number(pick('worm'))];
    if (w) writeRoute([...readRoute(), { view: `level=${w.to}`, label: `◎ ${(byId.get(w.from)?.label ?? w.from).toUpperCase()} → ${(byId.get(w.to)?.label ?? w.to).toUpperCase()}`, worm: w, from: 'efb' }]);
  }
  else if (b.dataset.do === 'thought' && concepts) {
    const chain = chainBetween(concepts.paths, pick('ta'), pick('tp'));
    if (chain && chain.length > 1) writeRoute([...readRoute(), thoughtStep(chain, pick('tw'), Number(pick('tx')))]);
  }
  else if (b.dataset.do === 'print') print();
  else if (b.dataset.do === 'tourroute') { const tour = tours.find(x => x.id === checkTour) ?? tours[0]; unfolded.clear(); writeRoute(tour.steps.map(s => ({ view: s.view, label: stepLevel(s) ? undefined : s.say?.slice(0, 40), from: tour.id }))); }
  else if (b.dataset.do === 'untick') { const all = readTicks(); delete all[checkTour]; try { localStorage.setItem('soma-checklist', JSON.stringify(all)); } catch { /* private mode */ } render(); }
  else if (b.dataset.do === 'clearbook') { try { localStorage.removeItem('soma-pilot-book'); } catch { /* private mode */ } render(); }
  else if (b.dataset.do === 'clear') { unfolded.clear(); writeRoute([]); }
  else if (b.dataset.do === 'default' || b.dataset.do === 'magic') { const R = b.dataset.do === 'magic' ? MAGIC_ROUTE : DEFAULT_ROUTE; if (live()) tell({ type: 'default', key: R.key }); else writeRoute(R.waypoints.map(w => ({ ...w, from: R.id }))); }
});
root.addEventListener('change', e => {
  if (e.target.name === 'gauge') tell({ type: 'gauge', gauge: e.target.value });
  if (e.target.matches('[data-pick="cf"]')) { chartFloor = e.target.value; render(); }
  if (e.target.matches('[data-pick="ct"]')) { checkTour = e.target.value; render(); }
  if (e.target.matches('[data-tick]')) {
    const all = readTicks(), k = Number(e.target.dataset.tick), s = new Set(all[checkTour] ?? []);
    if (e.target.checked) s.add(k); else s.delete(k);
    all[checkTour] = [...s]; try { localStorage.setItem('soma-checklist', JSON.stringify(all)); } catch { /* private mode */ } render();
  }
  if (e.target.name === 'look') setBioLook(e.target.value);
  if (e.target.name === 'skin') tell({ type: 'skin', skin: e.target.value });
  if (e.target.name === 'theme') tell({ type: 'theme', theme: e.target.value });
  if (e.target.matches('[data-figure]')) tell({ type: 'figure', on: e.target.checked });
  if (e.target.matches('[data-start]')) { try { localStorage.setItem(START_KEY, e.target.checked ? 'cockpit' : 'worlds'); } catch { /* private mode */ } }
});
addEventListener('storage', e => { if (e.key === ROUTE || (e.key === 'soma-pilot-book' && app === 'book')) render(); });
onBioLook(() => { if (app === 'settings') render(); });
render();
window.efb = { get app() { return app; }, set app(a) { app = a; render(); }, get live() { return Boolean(live()); }, get route() { return readRoute(); }, get concepts() { return concepts?.concepts.length ?? 0; }, get unfolded() { return [...unfolded]; }, get chartFloor() { return chartFloor; }, get checkTour() { return checkTour; }, get vessel() { return vessel; } };
