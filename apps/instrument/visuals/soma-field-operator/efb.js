// efb.js: THE EFB (efb.html; the author, 3 Dec: "a 3D mini tablet in our 3D cockpit, click it, it expands to the EFB,
// the EFB can be moved to a new window ... what we need is like MSFS 2024 ... your flight plan screen should just be
// part of the EFB ... a route is a series of waypoints, a waypoint can also be a zoom change, otherwise like a normal
// nav system"). MSFS's Electronic Flight Bag in the Soma Machine's terms: a tablet with a sidebar and a dock of apps.
//   FLIGHT PLAN  MY ROUTE (tour.js's `soma-route`, the same route the app, the worlds and the [T]-Elevator show) as
//                waypoints: each a ZOOM (a floor), a WORLD (a target) and/or a PLACE (a stop in the app); add, move, drop;
//                NEXT LEG sequences the cockpit to the next waypoint
//   MAP          the vertical profile: the route through the 21 floors, where we are, the legs flown
//   WORLDS       the five made-up worlds, one the target
//   NAV LOG      the legs flown this flight
//   SETTINGS     the cockpit's right gauge; START: THE COCKPIT
// One page wherever it is: in the cockpit's overlay (?embed=1), popped out to its own window, or as a window in the
// app; it talks to the cockpit over a BroadcastChannel ('soma-cockpit'), and works on its own when none answers.
import { levels, models, worlds as allWorlds } from './generated/app-data.js';
import { MAP } from './pages.js';
import { START_KEY } from './start.js';
import { bioLook, setBioLook, onBioLook } from './bio-look.js';
import { DEFAULT_ROUTE, MAGIC_ROUTE } from './route-default.js';

const params = new URLSearchParams(location.search);
if (params.get('embed') === '1') document.body.classList.add('embed');
const root = document.getElementById('efb');
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const ROUTE = 'soma-route';
const readRoute = () => { try { return JSON.parse(localStorage.getItem(ROUTE) || '[]'); } catch { return []; } };
const writeRoute = r => { try { localStorage.setItem(ROUTE, JSON.stringify(r.slice(0, 24))); } catch { /* private mode */ } dispatchEvent(new CustomEvent('soma-route')); render(); };

// the floors and the worlds of its own (the cockpit's, when it answers, are the same model's)
const byId = new Map(levels.map(l => [l.id, l]));
const model = models.find(m => m.id === 'universal-20-branch') ?? models[0];
const ownFloors = model.levels.map(e => byId.get(e.level)).filter(Boolean)
  .map(f => ({ id: f.id, label: f.label, scale: String(f.length_scale?.display ?? f.length_scale ?? '').replace('[object Object]', '') }));
const ownWorlds = ['t1', 't2', 't3', 't4', 't5'].map(id => allWorlds.find(w => w.id === id)).filter(Boolean)
  .map(w => ({ id: w.id, name: w.name, kind: w.kind, cls: String(w.class).replace(/([a-z])([A-Z])/g, '$1 $2'), note: w.note }));
const PLACES = MAP.flatMap(s => s.stops.map(x => ({ stop: x.stop, title: x.title, section: s.short })));

let st = null;                      // the cockpit's state, while it answers
let lastHeard = 0;
let app = params.get('app') || 'plan';
const floors = () => st?.floors ?? ownFloors;
const worlds = () => st?.worlds ?? ownWorlds;
const live = () => st && Date.now() - lastHeard < 6000;
const line = 'BroadcastChannel' in globalThis ? new BroadcastChannel('soma-cockpit') : null;
line?.addEventListener('message', ({ data }) => { if (data?.type === 'state') { st = data; lastHeard = Date.now(); render(); } });
const hello = () => line?.postMessage({ type: 'hello' });
hello();
setInterval(() => { if (!live()) hello(); renderStatus(); }, 2500);
const tell = m => { line?.postMessage(m); setTimeout(hello, 200); };

// a waypoint, read: its floor, world and place, and how it is named
function waypoint(step) {
  const q = new URLSearchParams(step.view ?? '');
  const fi = floors().findIndex(f => f.id === q.get('level'));
  const w = worlds().find(x => x.id === q.get('world'));
  const place = PLACES.find(p => p.stop === q.get('voyage'));
  const name = step.label ?? [place?.title, w?.name, fi >= 0 ? floors()[fi].label.toUpperCase() : null].filter(Boolean)[0] ?? step.view;
  return { fi, w, place, name, view: step.view ?? '' };
}
const exp = s => Number(String(s).match(/10\^?(-?\d+(?:\.\d+)?)/)?.[1] ?? NaN);
const decades = (a, b) => {
  const d = Math.round(exp(floors()[b]?.scale) - exp(floors()[a]?.scale));
  return Number.isFinite(d) ? `${d > 0 ? '▲' : d < 0 ? '▼' : '='}${Math.abs(d)}` : '';
};

const APPS = [['plan', '✈', 'FLIGHT PLAN'], ['map', '⇕', 'MAP'], ['ship', '⛭', 'SHIP'], ['worlds', '◎', 'WORLDS'], ['log', '≡', 'NAV LOG'], ['settings', '⚙', 'SETTINGS']];
function render() {
  const appsHtml = APPS.map(([id, icon, name]) => `<button type="button" data-app="${id}" class="${app === id ? 'is-on' : ''}"><b>${icon}</b>${name}</button>`).join('');
  root.innerHTML = `<nav class="efb__side">${appsHtml}</nav><main class="efb__main">${({ plan, map, ship, worlds: worldsApp, log, settings })[app]()}</main>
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
    const tags = `${wp.fi >= 0 ? '<span class="tag zoom">ZOOM</span>' : ''}${wp.w ? '<span class="tag world">WORLD</span>' : ''}${wp.place ? '<span class="tag place">PLACE</span>' : ''}`;
    const flies = (wp.fi >= 0 && wp.fi !== here) || (wp.w && (!live() || wp.w.id !== st.world));
    const isNext = live() && flies && !nextShown;
    if (isNext) nextShown = true;
    const delta = wp.fi >= 0 && prev >= 0 ? decades(prev, wp.fi) : '';
    if (wp.fi >= 0) prev = wp.fi;
    // GO flies the cockpit there (never leaves it: the author, 3 Dec); off the cockpit, the place opens in the app
    const go = live() ? `<button class="btn mini" data-goto="${k}" title="Fly there: the waypoints before it are passed">GO ▸</button>`
      : wp.place ? `<a class="btn mini" href="./index.html#${esc(wp.view)}" title="Open this place in the app">OPEN ▸</a>` : '';
    return `<tr class="${isNext ? 'is-next' : ''}"><td>${String(k + 1).padStart(2, '0')}</td><td>${tags}</td><td>${esc(wp.name)} ${go}</td>
      <td>${wp.fi >= 0 ? `${wp.fi + 1} · ${esc(floors()[wp.fi].scale)}` : '—'}</td><td>${delta}</td><td>${isNext ? 'NEXT' : ''}</td>
      <td><button class="btn mini" data-move="${k}:-1" title="Earlier">▲</button> <button class="btn mini" data-move="${k}:1" title="Later">▼</button> <button class="btn mini" data-drop="${k}" title="Drop">✕</button></td></tr>`;
  }).join('');
  const floorOpts = floors().map((f, i) => `<option value="${f.id}">${i + 1} · ${esc(f.label)}</option>`).reverse().join('');
  const worldOpts = worlds().map(w => `<option value="${w.id}">${esc(w.name)} · ${esc(w.kind)}</option>`).join('');
  const placeOpts = PLACES.map(p => `<option value="${p.stop}">${esc(p.section)} · ${esc(p.title)}</option>`).join('');
  return `<h1>FLIGHT PLAN <small>MY ROUTE · ${route.length} WAYPOINT${route.length === 1 ? '' : 'S'}</small></h1>
    <p class="efb__sub">A route is a series of waypoints; a waypoint is a ZOOM (a floor), a WORLD (a target) or a PLACE in the app, or more than one. The cockpit flies the zooms and the worlds; NEXT LEG goes to the next waypoint and takes it off the plan.</p>
    <table><thead><tr><th>#</th><th>TYPE</th><th>WAYPOINT</th><th>FLOOR · SCALE</th><th>Δ</th><th></th><th></th></tr></thead>
    <tbody>${live() ? `<tr class="is-now"><td>▶</td><td><span class="tag zoom">NOW</span></td><td>${esc(floors()[here]?.label.toUpperCase())}${st.world ? ` · ${esc(worlds().find(w => w.id === st.world)?.name)}` : ''}</td><td>${here + 1} · ${esc(floors()[here]?.scale)}</td><td></td><td>HERE</td><td></td></tr>` : ''}
    ${rows || '<tr><td colspan="7">No waypoints yet: add one below, or build a route in the app (MY ROUTE).</td></tr>'}</tbody></table>
    <div class="bar"><button class="btn is-go" data-do="next" ${live() ? '' : 'disabled'}>⏭ NEXT LEG</button>
      <button class="btn" data-do="here" ${live() ? '' : 'disabled'}>+ HERE</button>
      <select data-pick="floor">${floorOpts}</select><button class="btn" data-do="floor">+ ZOOM</button>
      <select data-pick="world">${worldOpts}</select><button class="btn" data-do="world">+ WORLD</button>
      <select data-pick="place">${placeOpts}</select><button class="btn" data-do="place">+ PLACE</button>
      <button class="btn" data-do="clear">CLEAR</button><button class="btn" data-do="default" title="${esc(DEFAULT_ROUTE.name)}">LOAD: EXPEDITION 01 · THE GRAND TOUR</button><button class="btn" data-do="magic" title="${esc(MAGIC_ROUTE.name)}">LOAD: EXPEDITION 02 · THE MAGICAL TRIP</button></div>`;
}

// the vertical profile: x the waypoints in order, y the floors (the largest at the top), where we are and the legs flown
function map() {
  const fl = floors(), n = fl.length, route = readRoute().map(waypoint).filter(w => w.fi >= 0);
  const here = live() ? fl.findIndex(f => f.id === st.floor) : -1;
  const pts = [...(here >= 0 ? [{ fi: here, name: 'NOW' }] : []), ...route.map(w => ({ fi: w.fi, name: w.name }))];
  const Wd = 760, Hd = 420, x0 = 210, x1 = Wd - 30, y = i => 20 + (n - 1 - i) * ((Hd - 40) / (n - 1));
  const x = k => pts.length < 2 ? (x0 + x1) / 2 : x0 + k * (x1 - x0) / (pts.length - 1);
  const grid = fl.map((f, i) => `<line x1="${x0 - 8}" y1="${y(i)}" x2="${x1}" y2="${y(i)}" stroke="#141b28" /><text x="${x0 - 12}" y="${y(i) + 3}" text-anchor="end" fill="${i === here ? '#39ff9e' : '#7d88a6'}">${i + 1} ${esc(f.label.toUpperCase().slice(0, 22))}</text>`).join('');
  const path = pts.map((p, k) => `${x(k)},${y(p.fi)}`).join(' ');
  const dots = pts.map((p, k) => `<circle cx="${x(k)}" cy="${y(p.fi)}" r="${k === 0 && here >= 0 ? 7 : 5}" fill="${k === 0 && here >= 0 ? '#39ff9e' : '#5ee7ff'}" /><text x="${x(k)}" y="${y(p.fi) - 10}" text-anchor="middle" fill="#c9d4f2">${esc(String(p.name).slice(0, 14))}</text>`).join('');
  return `<h1>MAP <small>THE VERTICAL PROFILE: THE ROUTE THROUGH THE 21 FLOORS</small></h1>
    <p class="efb__sub">As MSFS's vertical profile, with the zoom for the height: each waypoint a point at its floor, the legs between them.</p>
    <svg viewBox="0 0 ${Wd} ${Hd}" width="100%" style="max-height:62vh">${grid}${pts.length > 1 ? `<polyline points="${path}" fill="none" stroke="#ff9a2e" stroke-width="2.5" />` : ''}${dots}</svg>`;
}

// SHIP: what the console's screens did, in the EFB now (the author: "all in the EFB")
function ship() {
  const here = live() ? floors().findIndex(f => f.id === st.floor) : -1, dis = live() ? '' : 'disabled';
  return `<h1>SHIP <small>${live() ? `FLOOR ${here + 1}/${floors().length} · ${esc(floors()[here]?.label.toUpperCase())} · ${esc(floors()[here]?.scale)}` : 'NOT CONNECTED'}</small></h1>
    <p class="efb__sub">${live() ? `The date: ${esc(st.era ?? 'today')} · Φ ${Number(st.phi).toFixed(2)}` : 'Open the cockpit to fly it from here.'}</p>
    <h3>THE ROUTE</h3><div class="bar"><button class="btn is-go" data-run="start" ${dis}>▶ START</button><button class="btn" data-run="pause" ${dis}>❚❚ PAUSE</button><button class="btn" data-run="stop" ${dis}>■ STOP</button><button class="btn" data-do="next" ${dis}>⏭ NEXT LEG</button></div>
    <h3>THE FLOOR</h3><div class="bar"><button class="btn" data-act="down" ${dis}>▼ DOWN</button><button class="btn" data-act="up" ${dis}>▲ UP</button></div>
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

function settings() {
  const g = st?.gauge ?? 'phi';
  let start = 'worlds'; try { start = localStorage.getItem(START_KEY) || 'worlds'; } catch { /* private mode */ }
  return `<h1>SETTINGS</h1>
    <h3>THE COCKPIT'S RIGHT GAUGE</h3><p class="efb__sub">Down the right of the glass; the floors are always on the left.</p>
    ${[['phi', 'Φ · THE FIELD'], ['date', 'THE DATE (the eras)'], ['none', 'NONE']].map(([id, name]) => `<label class="opt"><input type="radio" name="gauge" value="${id}" ${g === id ? 'checked' : ''} ${live() ? '' : 'disabled'} /> ${name}</label>`).join('')}
    <h3>THE LOOK</h3><p class="efb__sub">The worlds outside the canopy and the chambers: the app's setting.</p>
    ${[['neon', 'NEON · fluorescence on the dark'], ['warm', 'WARM · the film\'s backlit resin, an exhibition\'s photoreal warm']].map(([id, name]) => `<label class="opt"><input type="radio" name="look" value="${id}" ${bioLook() === id ? 'checked' : ''} /> ${name}</label>`).join('')}
    <h3>START</h3><label class="opt"><input type="checkbox" data-start ${start === 'cockpit' ? 'checked' : ''} /> THE COCKPIT is the Soma Machine's first screen (else THE WORLDS)</label>
    <p class="efb__sub">${document.body.classList.contains('embed') ? 'This EFB is in the cockpit: ⇗ on its frame pops it out to its own window.' : '<a class="btn" href="./ship.html?view=cockpit">◂ THE COCKPIT</a>'}</p>`;
}

root.addEventListener('click', e => {
  const a = e.target.closest('[data-app]'); if (a) { app = a.dataset.app; render(); return; }
  const mv = e.target.closest('[data-move]');
  if (mv) { const [k, d] = mv.dataset.move.split(':').map(Number), r = readRoute(), j = k + d; if (j >= 0 && j < r.length) { [r[k], r[j]] = [r[j], r[k]]; writeRoute(r); } return; }
  const dr = e.target.closest('[data-drop]'); if (dr) { const r = readRoute(); r.splice(Number(dr.dataset.drop), 1); writeRoute(r); return; }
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
  else if (b.dataset.do === 'clear') writeRoute([]);
  else if (b.dataset.do === 'default' || b.dataset.do === 'magic') { const R = b.dataset.do === 'magic' ? MAGIC_ROUTE : DEFAULT_ROUTE; if (live()) tell({ type: 'default', key: R.key }); else writeRoute(R.waypoints.map(w => ({ ...w, from: R.id }))); }
});
root.addEventListener('change', e => {
  if (e.target.name === 'gauge') tell({ type: 'gauge', gauge: e.target.value });
  if (e.target.name === 'look') setBioLook(e.target.value);
  if (e.target.matches('[data-start]')) { try { localStorage.setItem(START_KEY, e.target.checked ? 'cockpit' : 'worlds'); } catch { /* private mode */ } }
});
addEventListener('storage', e => { if (e.key === ROUTE) render(); });
onBioLook(() => { if (app === 'settings') render(); });
render();
window.efb = { get app() { return app; }, set app(a) { app = a; render(); }, get live() { return Boolean(live()); }, get route() { return readRoute(); } };
