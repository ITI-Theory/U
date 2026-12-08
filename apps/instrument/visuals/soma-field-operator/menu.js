// menu.js: THE MAIN MENU (ISS-160; the author, 7 Dec, after MSFS's main screen: "some big buttons with some small buttons
// for settings ... as well as pictures, text describing what there is"). Not a place: a menu. WELCOME first (one click,
// no options), JOURNEY (with CONTINUE: the last journey), FIELD ATLAS, ROOMS (the model's 13); SETTINGS and the strap
// small, top right; Esc STARTS AGAIN (the splash). Behind it, the live vessel (menu-vessel.js: its rooms, its forms, its
// field), loaded only where WebGL runs and motion is wanted (else the picture, as before; ?still=1 keeps the picture).
import './idle.js';
import './instrument-layer.js';
import { ROOMS } from './pages.js';

const $ = id => document.getElementById(id);
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

// CONTINUE: the last journey set off from JOURNEY (or, before 7 Dec, from HANGAR)
let last = null;
try { last = JSON.parse(localStorage.getItem('soma-journey-last') || localStorage.getItem('soma-hangar-last') || 'null'); } catch { /* none */ }
const cont = $('mm-continue');
const journeyTile = document.querySelector('.mm-journey');
function placeContinue() {
  const r = journeyTile.getBoundingClientRect();
  Object.assign(cont.style, { position: 'fixed', left: `${r.right - cont.offsetWidth - 12}px`, top: `${r.top + 10}px`, zIndex: 2 });
}
if (last?.url) {
  cont.hidden = false;
  cont.title = `Back to: ${last.say ?? 'the last journey'}`;
  cont.addEventListener('click', () => { location.href = last.url; });
  placeContinue();
  addEventListener('resize', placeContinue);
}

// THE ROOMS: the model's list, each with its line and its doors
const rooms = $('mm-rooms');
$('mm-room-grid').innerHTML = ROOMS.map(r => `<div class="mm-room" data-room="${esc(r.id)}"><h3>${esc(r.name)}</h3><p>${esc(r.note)}</p>${r.doors
  .map(([href, label]) => `<a href="./${esc(href)}">${esc(label)}</a>`).join('')}</div>`).join('');
const showRooms = on => { rooms.hidden = !on; if (on) rooms.querySelector('a')?.focus(); };
$('mm-rooms-tile').addEventListener('click', e => { e.preventDefault(); history.replaceState(null, '', '#rooms'); showRooms(true); });
rooms.querySelector('[data-act="close"]').addEventListener('click', () => { history.replaceState(null, '', location.pathname); showRooms(false); });
if (location.hash === '#rooms') showRooms(true);

// Esc: the rooms close first; else START AGAIN, the splash (the session forgets that it was seen)
addEventListener('keydown', e => {
  if (e.key !== 'Escape') return;
  if (!rooms.hidden) { history.replaceState(null, '', location.pathname); showRooms(false); return; }
  try { sessionStorage.removeItem('zusf-abstract-acknowledged'); } catch { /* private mode */ }
  location.href = './index.html';
});

// THE LIVE VESSEL, behind the tiles (the author, 7 Dec: the rooms inside, a turn, the forms smallest to largest, the buzz)
let vessel = null;
const webgl = (() => { try { return Boolean(document.createElement('canvas').getContext('webgl2')); } catch { return false; } })();
if (webgl && !matchMedia('(prefers-reduced-motion: reduce)').matches && new URLSearchParams(location.search).get('still') !== '1') {
  import('./menu-vessel.js').then(m => { vessel = m.startMenuVessel(document.querySelector('.mm-back'), ROOMS); }).catch(() => { /* the picture stays */ });
}

window.mainMenu = { get vessel() { return vessel; }, rooms: ROOMS.length, tiles: [...document.querySelectorAll('.mm-tile b')].map(b => b.textContent), continue: Boolean(last?.url) };
