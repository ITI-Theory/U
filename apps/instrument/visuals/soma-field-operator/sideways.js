// sideways.js: SIDEWAYS (sideways.html; ISS-121, the chats' sideways-time, 20261007_222230: "parallel zooms side by
// side, and sideways through time like a DJ's deck"). Two decks, each the Soma Machine in a frame (index.html?
// tile=canopy&link=mood: its own place, the mood shared), each on its own level and era: side by side, or MIXED, B
// over A, the crossfader between them. SPIN turns a deck through the eras on the beat, like a record. The levels and
// the 84 eras are the app's own (generated/app-data.js, as the cockpit's drums).
// URL: ?a=stellar&ea=12&b=atomic&eb=-1&mix=1&x=0.5

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
import * as data from './generated/app-data.js';
import { backToMachine } from './home.js';
const byId = new Map(data.levels.map(l => [l.id, l]));
const model = data.models.find(m => m.id === 'universal-20-branch') ?? data.models[0];
const FLOORS = model.levels.map(e => byId.get(e.level)).filter(Boolean);
const ERAS = data.eras;
const deck = {
  a: { floor: params.get('a') ?? 'stellar', era: Number(params.get('ea') ?? -1), spin: null },
  b: { floor: params.get('b') ?? 'human-vertebrate', era: Number(params.get('eb') ?? -1), spin: null },
};
let mixed = params.get('mix') === '1';
let x = Math.max(0, Math.min(1, Number(params.get('x') ?? 0.5)));

const hashOf = d => `level=${d.floor}&dim=4&ui=clean&layout=desktop${ERAS[d.era] ? `&era=${ERAS[d.era].id}` : ''}`;
function show(side) {
  const d = deck[side];
  if (!byId.has(d.floor)) d.floor = FLOORS[0].id;
  d.era = Math.max(-1, Math.min(ERAS.length - 1, d.era));
  const frame = $(`sw-frame-${side}`);
  const hash = hashOf(d);
  if (!frame.src) frame.src = `./index.html?tile=canopy&link=mood#${hash}`;
  else if (frame.contentWindow && frame.contentWindow.location.hash.slice(1) !== hash) frame.contentWindow.location.hash = hash;
  $(`sw-floor-${side}`).value = d.floor;
  $(`sw-era-${side}`).value = String(d.era);
  const era = ERAS[d.era];
  $(`sw-era-name-${side}`).textContent = era ? `${era.band}: ${era.label}${era.time?.display ? ` (${era.time.display})` : ''}` : 'now';
  remember();
}
function blend() {
  $('sw-stage').classList.toggle('mix', mixed);
  $('sw-side').classList.toggle('off', mixed);
  $('sw-mix').classList.toggle('off', !mixed);
  // side by side the fader dims the deck it moves away from; mixed, B is laid over A at the fader's strength
  $('sw-a').style.opacity = mixed ? '1' : String(0.35 + 0.65 * (1 - Math.max(0, x - 0.5) * 2));
  $('sw-b').style.opacity = mixed ? String(x) : String(0.35 + 0.65 * (1 - Math.max(0, 0.5 - x) * 2));
  remember();
}
function remember() {
  const q = new URLSearchParams({ a: deck.a.floor, ea: String(deck.a.era), b: deck.b.floor, eb: String(deck.b.era), x: x.toFixed(2) });
  if (mixed) q.set('mix', '1');
  history.replaceState(null, '', `${location.pathname}?${q}`);
}
for (const side of ['a', 'b']) {
  const other = side === 'a' ? 'b' : 'a';
  $(`sw-floor-${side}`).innerHTML = FLOORS.map((l, i) => `<option value="${l.id}">${i + 1} · ${l.label}</option>`).join('');
  $(`sw-era-${side}`).max = String(ERAS.length - 1);
  $(`sw-floor-${side}`).addEventListener('change', e => { deck[side].floor = e.target.value; show(side); });
  $(`sw-era-${side}`).addEventListener('input', e => { deck[side].era = Number(e.target.value); show(side); });
  $(`sw-same-${side}`).addEventListener('click', () => { deck[side].floor = deck[other].floor; show(side); });
  $(`sw-spin-${side}`).addEventListener('click', () => {
    const d = deck[side];
    const b = $(`sw-spin-${side}`);
    if (d.spin) { clearInterval(d.spin); d.spin = null; b.classList.add('off'); return; }
    b.classList.remove('off');
    // a record turning: one era a beat at 30 beats a minute, round again at the end
    d.spin = setInterval(() => { d.era = d.era >= ERAS.length - 1 ? -1 : d.era + 1; show(side); }, 2000);
  });
  show(side);
}
$('sw-side').onclick = () => { mixed = false; blend(); };
$('sw-mix').onclick = () => { mixed = true; blend(); };
$('sw-x').value = String(x);
$('sw-x').addEventListener('input', e => { x = Number(e.target.value); blend(); });
$('sw-back').onclick = backToMachine;
blend();
window.sideways = { deck, floors: FLOORS.length, eras: ERAS.length, get mixed() { return mixed; }, get x() { return x; }, show, blend };
