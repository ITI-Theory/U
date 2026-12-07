// journey.js: JOURNEY (ISS-160; the author, 7 Dec: one way to fly, from here; after MSFS 2024's free flight: the aircraft,
// departure and arrival, and FLIGHT CONDITIONS, time and weather). Was HANGAR's flight plan (6 Dec); HANGAR is split in
// two: this and the FIELD ATLAS. Light: no 3D. Everything shown is the model (public/model/usm.json, from
// registry/usm.yaml through Lean: UsmModel.lean): the levels and places by code, the doors, the journeys. FROM → TO is
// checked by the model's own rule before FLY is allowed: on one level a journey goes through doors; to another level,
// by the televator. CONDITIONS: TIME, an era (the cockpit's date), and WEATHER, the somagraph's starting state (the
// seven modes, kept as soma-weather; fx-modes.js reads it while nothing plays). The detailed route is the EFB's.
import { levels as registryLevels, models as registryModels, eras as registryEras } from './generated/app-data.js';
import { WEATHERS, readWeather, setWeather } from './fx-modes.js';
import { FORMS, formFor } from './vessel-forms.js';
import { bioLook, setBioLook, onBioLook } from './bio-look.js';
import { usm, waypoint as placeWaypoint } from './usm-model.js';

const $ = id => document.getElementById(id);
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const LAST = 'soma-journey-last';
const label = Object.fromEntries(registryLevels.map(l => [l.id, l]));
// the levels in the whole Atlas's order (registry/models/atlas-31.yaml), the smallest first
const atlas = registryModels.find(m => m.id === 'atlas-31');
const order = (atlas?.levels ?? []).map(l => l.level).filter(Boolean);
const levels = [...usm.levels].sort((a, b) => order.indexOf(a.id) - order.indexOf(b.id));
const placesOf = id => usm.places.filter(p => p.level === id);
const placeBy = Object.fromEntries(usm.places.map(p => [p.code, p]));
const levelName = id => `${label[id]?.label ?? id}`.toUpperCase();
const doorsOf = code => usm.doors.flatMap(([a, b]) => (a === code ? [b] : b === code ? [a] : []));

// a place's own entry for the start: the level itself (its view, where the televator is), then its places
const levelPlace = id => ({ code: `${usm.levels.find(l => l.id === id)?.code ?? '??'}`, name: `${levelName(id)} · THE LEVEL ITSELF`, level: id, addresses: [`index.html#level=${id}`], self: true });

const plan = { level: 'human-vertebrate', start: null, dest: 'free', dlevel: 'whole-brain-cemi', to: null, exp: usm.journeys[0]?.id, era: '', weather: readWeather().id };

function levelOptions(sel, value) {
  sel.innerHTML = levels.map(l => `<option value="${esc(l.id)}"${l.id === value ? ' selected' : ''}>${esc(l.code)} · ${esc(levelName(l.id))} · ${esc(label[l.id]?.length_scale ?? '')} · ${l.places} places</option>`).join('');
}
function placeList(el, id, chosen, withLevel) {
  const list = [...(withLevel ? [levelPlace(id)] : []), ...placesOf(id)];
  el.innerHTML = list.map(p => `<div class="place${p.code === chosen ? ' on' : ''}" data-code="${esc(p.code)}"><span class="code">${esc(p.code)}</span><span>${esc(p.name)}</span></div>`).join('')
    || '<div class="note" style="padding:6px">No places here yet: the level itself is the start.</div>';
}

// the model's rule (UsmModel.lean `legFault`): one level, through doors (a path of them); another level, the televator
function check() {
  const start = plan.start && (placeBy[plan.start] ?? (plan.start === levelPlace(plan.level).code ? levelPlace(plan.level) : null));
  if (!start) return { ok: false, say: 'Pick a start: a level, then a place (or the level itself).' };
  if (plan.dest === 'free') return { ok: true, say: `FREE FLIGHT from ${start.code} · ${start.name}: the cockpit opens there, no destination.` };
  if (plan.dest === 'expedition') {
    const j = usm.journeys.find(x => x.id === plan.exp);
    const faults = usm.findings.journeyFaults.filter(([id]) => id === plan.exp).map(([, f]) => f);
    return { ok: Boolean(j), say: j ? `${j.name}: ${j.stops.length} places, from ${j.stops[0]}.${faults.length ? ` The model notes: ${[...new Set(faults)].join('; ')} (the mind's places come later).` : ''}` : 'Pick an expedition.' };
  }
  const to = placeBy[plan.to];
  if (!to) return { ok: false, say: 'Pick a destination: a level, then a place.' };
  if (to.code === start.code) return { ok: false, say: 'The destination is the start.' };
  if (to.level !== start.level) return { ok: true, say: `${start.code} → ${to.code}: BY THE TELEVATOR, ${levelName(start.level)} → ${levelName(to.level)}.` };
  if (start.self) return { ok: true, say: `${start.code} → ${to.code}: from the level's view to its place.` };
  // doors on one level: breadth first
  const seen = new Map([[start.code, null]]), todo = [start.code];
  while (todo.length) { const c = todo.shift(); for (const n of doorsOf(c)) if (!seen.has(n)) { seen.set(n, c); todo.push(n); } }
  if (!seen.has(to.code)) return { ok: false, say: `${start.code} → ${to.code}: both on ${levelName(to.level)}, but no doors join them in the model. Pick another, or go by the level's view.` };
  const path = []; for (let c = to.code; c; c = seen.get(c)) path.unshift(c);
  return { ok: true, say: `${path.join(' → ')}: THROUGH ${path.length - 1} DOOR${path.length > 2 ? 'S' : ''} on ${levelName(to.level)}.` };
}

// a place as the cockpit's waypoint (usm-model.js), marked as planned here
export const waypoint = p => ({ ...placeWaypoint(p), from: 'journey' });
function flyUrl() {
  const era = plan.era ? `&era=${encodeURIComponent(plan.era)}` : '';
  if (plan.dest === 'expedition') return `./ship.html?view=cockpit&route=${encodeURIComponent(plan.exp)}&fly=1${era}`;
  const start = placeBy[plan.start];
  const lv = start?.level ?? plan.level;
  return `./ship.html?view=cockpit&level=${encodeURIComponent(lv)}${plan.dest === 'place' ? '&fly=1' : ''}${era}`;
}
function fly() {
  const c = check();
  if (!c.ok) return;
  if (plan.dest === 'place') {
    const route = [placeBy[plan.start], placeBy[plan.to]].filter(p => p && !p.self).map(waypoint);
    const legs = plan.start && placeBy[plan.start] ? route.slice(1) : route;   // the start is where the cockpit opens
    try { localStorage.setItem('soma-route', JSON.stringify(legs)); } catch { /* private mode */ }
  }
  setWeather(plan.weather);
  const url = flyUrl();
  try { localStorage.setItem(LAST, JSON.stringify({ url, say: c.say, at: new Date().toISOString() })); } catch { /* private mode */ }
  location.href = url;
}

function render() {
  levelOptions($('hg-level'), plan.level);
  placeList($('hg-places'), plan.level, plan.start, true);
  levelOptions($('hg-dlevel'), plan.dlevel);
  placeList($('hg-dplaces'), plan.dlevel, plan.to, false);
  $('hg-exp').innerHTML = usm.journeys.map(j => `<option value="${esc(j.id)}"${j.id === plan.exp ? ' selected' : ''}>${esc(j.name)}</option>`).join('');
  const j = usm.journeys.find(x => x.id === plan.exp);
  $('hg-exp-stops').textContent = j ? j.stops.join(' → ') : '';
  for (const b of document.querySelectorAll('[data-dest]')) b.classList.toggle('on', b.dataset.dest === plan.dest);
  $('hg-dest-place').hidden = plan.dest !== 'place';
  $('hg-dest-expedition').hidden = plan.dest !== 'expedition';
  // the vessel's shape at the start's level
  const lv = plan.dest === 'expedition' ? (placeBy[j?.stops[0]]?.level ?? plan.level) : plan.level;
  const form = FORMS[formFor(lv)];
  $('hg-form').textContent = `${form.name} · AT ${levelName(lv)}`;
  $('hg-form-what').textContent = form.what;
  const c = check();
  $('hg-check').textContent = c.say;
  $('hg-check').classList.toggle('bad', !c.ok);
  $('hg-fly').disabled = !c.ok;
  $('hg-go-note').textContent = c.ok ? 'FLY: the cockpit, the plan loaded' : 'FLY waits for a valid flight plan';
  // CONDITIONS: the era (any; "now" by default) and the weather inside
  const era = registryEras.find(e => e.id === plan.era);
  $('jy-era').value = plan.era;
  $('jy-era-note').textContent = era ? `${era.label}: on ${levelName(era.level)}; the cockpit opens at this date` : 'NOW: the present day';
  for (const b of document.querySelectorAll('[data-weather]')) b.classList.toggle('on', b.dataset.weather === plan.weather);
  $('jy-weather-note').textContent = WEATHERS.find(w => w.id === plan.weather)?.say ?? '';
}

$('hg-rooms').textContent = usm.rooms.map(r => r.name.replace(/^THE /, '')).join(' · ');
$('hg-look').value = bioLook();
$('hg-look').addEventListener('change', e => setBioLook(e.target.value));
onBioLook(l => { $('hg-look').value = l; });
$('hg-level').addEventListener('change', e => { plan.level = e.target.value; plan.start = levelPlace(plan.level).code; render(); });
$('hg-dlevel').addEventListener('change', e => { plan.dlevel = e.target.value; plan.to = null; render(); });
$('hg-places').addEventListener('click', e => { const p = e.target.closest('[data-code]'); if (p) { plan.start = p.dataset.code; render(); } });
$('hg-dplaces').addEventListener('click', e => { const p = e.target.closest('[data-code]'); if (p) { plan.to = p.dataset.code; render(); } });
$('hg-exp').addEventListener('change', e => { plan.exp = e.target.value; render(); });
for (const b of document.querySelectorAll('[data-dest]')) b.addEventListener('click', () => { plan.dest = b.dataset.dest; render(); });
$('hg-fly').addEventListener('click', fly);

// CONTINUE: the last journey from here
let last = null;
try { last = JSON.parse(localStorage.getItem(LAST) || 'null'); } catch { /* none */ }
$('hg-continue').disabled = !last;
if (last) $('hg-continue').title = `Back to: ${last.say}`;
$('hg-continue').addEventListener('click', () => { if (last) location.href = last.url; });

$('jy-era').innerHTML = `<option value="">NOW · the present day</option>` + registryEras.map(e => `<option value="${esc(e.id)}">${esc(e.label)}</option>`).join('');
$('jy-era').addEventListener('change', e => { plan.era = e.target.value; render(); });
$('jy-weather').innerHTML = WEATHERS.map(w => `<button type="button" data-weather="${esc(w.id)}"${w.live ? ' disabled title="The chest strap: not connected (normal)"' : ''}>${esc(w.name)}</button>`).join('');
$('jy-weather').addEventListener('click', e => { const b = e.target.closest('[data-weather]'); if (b && !b.disabled) { plan.weather = b.dataset.weather; render(); } });

plan.start = levelPlace(plan.level).code;
render();
window.journey = { get plan() { return { ...plan }; }, check, waypoint, flyUrl, set(p) { Object.assign(plan, p); render(); }, levels: levels.length, places: usm.places.length, eras: registryEras.length };
