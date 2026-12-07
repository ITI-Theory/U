// atlas.js: THE FIELD ATLAS (ISS-160; the author, 7 Dec: "2 is the field atlas ... bundle field atlas (levels) and worlds").
// Was HANGAR's atlas panel. Look, never fly (rule 12, ONE WAY TO FLY): every level by code, smallest first, its places
// and worlds, each opening where the app shows it; a place's + FLIGHT PLAN adds it to MY ROUTE (soma-route), which
// JOURNEY and the EFB fly. The model only (public/model/usm.json): no hand list of levels or places.
import { usm, waypoint } from './usm-model.js';

const $ = id => document.getElementById(id);
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const levels = [...usm.levels].sort((a, b) => a.lo - b.lo || a.hi - b.hi);
const placesOf = id => usm.places.filter(p => p.level === id);
const scale = l => `10^${l.lo} m`;

// MY ROUTE: the waypoints JOURNEY and the EFB fly (tour.js's soma-route)
const route = () => { try { return JSON.parse(localStorage.getItem('soma-route') || '[]'); } catch { return []; } };
const inRoute = code => route().some(w => w.code === code);
function addToPlan(p) {
  const r = route();
  if (!r.some(w => w.code === p.code)) r.push(waypoint(p));
  try { localStorage.setItem('soma-route', JSON.stringify(r)); } catch { /* private mode */ }
}

// a place's views, each opening where the app shows it; a chamber of the cockpit is flown to, not looked at: left out
const opens = (p, a) => {
  if (a.startsWith('cockpit:')) return null;
  if (a.startsWith('index.html#') && !a.includes('level=')) return `./${a.replace('#', `#level=${p.level}&`)}`;
  return `./${a}`;
};
function showLevel(id) {
  for (const el of document.querySelectorAll('.lvl')) el.classList.toggle('on', el.dataset.level === id);
  const l = levels.find(x => x.id === id);
  const ps = placesOf(id);
  $('fa-level').innerHTML = `<h2>${esc(l.code)} · ${esc(String(l.name).toUpperCase())}</h2>`
    + `<div class="note">${esc(scale(l))} · ${ps.length} of ${usm.target} places</div>`
    + `<div class="self"><a href="./index.html#level=${esc(id)}">THE LEVEL ITSELF ▸</a> <span class="note">its view; other levels by the televator</span></div>`
    + (ps.map(p => {
      const links = p.addresses.map(a => opens(p, a)).filter(Boolean);
      return `<div class="place"><span class="code">${esc(p.code)}</span><span>${links.length ? `<a href="${esc(links[0])}">${esc(p.name)}</a>` : esc(p.name)}</span>`
        + `<button type="button" data-add="${esc(p.code)}" class="${inRoute(p.code) ? 'added' : ''}" title="Add to the flight plan (MY ROUTE): fly it from JOURNEY">${inRoute(p.code) ? '✓ IN THE PLAN' : '+ FLIGHT PLAN'}</button></div>`;
    }).join('') || '<div class="note">No places here yet: the level itself is there.</div>');
}
$('fa-levels').innerHTML = levels.map(l => `<div class="lvl" data-level="${esc(l.id)}"><span class="code">${esc(l.code)}</span><span>${esc(String(l.name).toUpperCase())}</span><span class="bar" title="${l.places} of ${usm.target}"><i style="width:${Math.min(100, (l.places / usm.target) * 100)}%"></i></span></div>`).join('');
$('fa-levels').addEventListener('click', e => { const l = e.target.closest('[data-level]'); if (l) { showLevel(l.dataset.level); history.replaceState(null, '', `#${l.dataset.level}`); } });
$('fa-level').addEventListener('click', e => {
  const b = e.target.closest('[data-add]');
  if (!b) return;
  addToPlan(usm.places.find(p => p.code === b.dataset.add));
  b.classList.add('added'); b.textContent = '✓ IN THE PLAN';
});
const first = location.hash.slice(1);
showLevel(levels.some(l => l.id === first) ? first : 'human-vertebrate');
window.atlas = { levels: levels.length, places: usm.places.length, route, showLevel };
