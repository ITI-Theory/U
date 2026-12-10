// hall.js (ISS-142, the philosophy ideas, (7) "a hall of philosophers: a door each, with its claim's live state").
// The doors come from the model (TTLib.Machine.Hall, through public/model/hall.json): each thinker on the philosophy
// band, with what [T]-Theory reads in them and that claim's computed state. Both forms the author wanted, as
// one setting (HALL): THE HALL, a 3D corridor of doors, each lit as bright as its claim stands (a dark door is a
// thinker not yet read); THE MAP, the same quietly (thinker, claim, state); or both. The philosophy track
// rides on the map: star the thinkers whose philosophies are yours, or add your own (kept on this machine;
// yours are not in the model until written in an install, ISS-142 (7)).
import * as THREE from 'three';
import { libraryHref } from './library-link.js';

export const HALL_CHOICES = [
  { id: 'off', label: 'CLOSED' },
  { id: 'hall', label: 'THE HALL (3D: A DOOR EACH, LIT BY ITS STATE)' },
  { id: 'map', label: 'THE MAP (QUIET: THINKER, CLAIM, STATE)' },
  { id: 'both', label: 'HALL + MAP' },
  { id: 'lens', label: 'LENS: EACH LEVEL THROUGH YOUR PHILOSOPHIES' },
];

/** The level as each lit door reads it (the philosophy track's second form): a template per thinker whose
 *  reading rests on a theorem (the door's claim), filled with the level's own rows; interpretive, said so. A
 *  thinker the model does not yet read says the book's words for them, and that the model does not read them yet. */
export const LENSES = {
  spinoza: l => `One state, two descriptions: at ${l.label}, "${l.physical}" and "${l.mind}" describe the same state; the body's words do not fix the mind's.`,
  kant: l => `What ${l.label} shows is an appearance: the instrument's categories applied to something in itself; two different states could look the same here.`,
  cantor: l => `${l.label} has no complete model of itself; the level above maps every part of it, and is itself incomplete.`,
  gabriel: l => `${l.label} is a field of sense at its scale: zoom in or out and its rules and rationality stay; only the scale changes.`,
  heraclitus: l => `At ${l.label} the response is history-laden: what happens now depends on what came before, never on what comes after${l.time ? ` (its response time: ${l.time})` : ''}.`,
  aristotle: l => `At ${l.label} form and matter are one organised state: the body's side and the neural side coupled, not a mind laid over stuff.`,
  russell: l => `${l.label} has a place in the history of responses: each thinker an impulse into a medium, read in time order.`,
};

const MINE_KEY = 'usm-philosophies';
// ISS-152: each door opens the philosophy book's edition at the thinker's first mention (every name is found there)
const readHref = d => libraryHref('book-philosophy', { at: d.name });
const BOOKS = [['entrance', 'THE ENTRANCE'], ['ancient', 'ANCIENT'], ['catholic', 'CATHOLIC'], ['modern', 'MODERN'], ['after', 'AFTER RUSSELL']];

/** How a door glows for its claim's state: kernel-verified brightest, an unread thinker dark. */
export function stateGlow(state) {
  return ({
    'kernel-verified': { color: 0xf6c75a, intensity: 1.0, word: 'PROVED' },
    derived: { color: 0xffa040, intensity: 0.7, word: 'DERIVED' },
    frontier: { color: 0xb47cff, intensity: 0.45, word: 'FRONTIER' },
    refuted: { color: 0xff3b5c, intensity: 0.6, word: 'REFUTED' },
    inconsistent: { color: 0xff3bce, intensity: 0.6, word: 'INCONSISTENT' },
  })[state] ?? { color: 0x3a4258, intensity: 0.14, word: 'NOT YET READ' };
}

/** The doors, and the guests' layers last checked in an install (sherlock/layer.py), which the map lists. */
export async function loadHall(base = '') {
  try {
    const r = await fetch(`${base}model/hall.json`);
    const j = r.ok ? await r.json() : {};
    return { doors: j.doors ?? [], layers: j.layers ?? [] };
  } catch { return { doors: [], layers: [] }; }
}

export function loadMine() {
  try {
    const m = JSON.parse(localStorage.getItem(MINE_KEY) ?? '{}');
    return { stars: Array.isArray(m.stars) ? m.stars : [], own: Array.isArray(m.own) ? m.own : [] };
  } catch { return { stars: [], own: [] }; }
}
function saveMine(mine) {
  try { localStorage.setItem(MINE_KEY, JSON.stringify(mine)); } catch { /* strict mode */ }
}

function labelTexture(text, color = '#eaf5ff') {
  const c = document.createElement('canvas');
  c.width = 512; c.height = 96;
  const g = c.getContext('2d');
  g.font = '700 44px "Space Mono", monospace';
  g.textAlign = 'center';
  g.fillStyle = color;
  g.fillText(text.toUpperCase(), 256, 64);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

export function createHall({ base = '', onClose } = {}) {
  let doors = [];
  let layers = [];
  let mode = 'off';
  let mine = loadMine();

  // THE MAP
  const map = document.createElement('aside');
  map.className = 'hall-map';
  map.setAttribute('aria-label', 'The hall of philosophers: the map');
  map.hidden = true;
  // THE HALL
  const lens = document.createElement('aside');
  lens.className = 'hall-lens';
  lens.setAttribute('aria-label', 'This level through your philosophies');
  lens.hidden = true;
  let level = null;
  const room = document.createElement('section');
  room.className = 'hall-room';
  room.setAttribute('aria-label', 'The hall of philosophers');
  room.hidden = true;
  room.innerHTML = '<p class="hall-room__say">THE HALL OF PHILOSOPHERS · a door each, as bright as its claim stands · ↑ ↓ or the wheel to walk, click a door</p>'
    + '<button type="button" class="hall-room__exit">LEAVE (Esc)</button><article class="hall-room__card" aria-live="polite"><h3></h3><p></p><small></small><a class="hall-room__read" title="the philosophy book, in THE LIBRARY, at this thinker">READ IN THE BOOK ▸</a></article>';
  document.body.append(room, map, lens);

  let renderer = null, scene = null, camera = null, raf = 0, at = 0, target = 0;
  const meshes = [];
  const SPACING = 3.2;

  function build3d() {
    // preserveDrawingBuffer: the hall can be read back (a capture, the check)
    renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
    renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
    renderer.domElement.className = 'hall-room__canvas';
    room.prepend(renderer.domElement);
    scene = new THREE.Scene();
    scene.background = new THREE.Color(0x05070e);
    scene.fog = new THREE.Fog(0x05070e, 10, 70);
    camera = new THREE.PerspectiveCamera(55, 1, 0.1, 80);
    scene.add(new THREE.AmbientLight(0x404a66, 1.1));
    for (let z = 0; z > -doors.length * SPACING; z -= 3 * SPACING) {
      const lamp = new THREE.PointLight(0x9fb8ff, 2.2, 9);
      lamp.position.set(0, 4.2, z - SPACING);
      scene.add(lamp);
    }
    const length = doors.length * SPACING + 12;
    const floor = new THREE.Mesh(new THREE.PlaneGeometry(8, length), new THREE.MeshStandardMaterial({ color: 0x0b1020, roughness: 0.4, metalness: 0.6 }));
    floor.rotation.x = -Math.PI / 2;
    floor.position.z = -length / 2 + 4;
    scene.add(floor);
    for (const side of [-1, 1]) {
      const wall = new THREE.Mesh(new THREE.PlaneGeometry(length, 5), new THREE.MeshStandardMaterial({ color: 0x0d1428, roughness: 0.9 }));
      wall.rotation.y = -side * Math.PI / 2;
      wall.position.set(side * 3, 2.5, -length / 2 + 4);
      scene.add(wall);
    }
    doors.forEach((d, k) => {
      const side = k === 0 ? 0 : (k % 2 ? -1 : 1);
      const glow = stateGlow(d.state);
      const group = new THREE.Group();
      const frame = new THREE.Mesh(new THREE.BoxGeometry(1.5, 2.7, 0.12), new THREE.MeshStandardMaterial({ color: 0x1a2236, metalness: 0.7, roughness: 0.3 }));
      const panel = new THREE.Mesh(new THREE.PlaneGeometry(1.2, 2.4), new THREE.MeshStandardMaterial({
        color: 0x111522, emissive: glow.color, emissiveIntensity: glow.intensity }));
      panel.position.z = 0.07;
      panel.userData.door = k;
      const label = new THREE.Mesh(new THREE.PlaneGeometry(1.8, 0.34), new THREE.MeshBasicMaterial({
        map: labelTexture(d.name, mine.stars.includes(d.id) ? '#f6c75a' : '#eaf5ff'), transparent: true }));
      label.position.set(0, 1.62, 0.08);
      group.add(frame, panel, label);
      if (glow.intensity > 0.3) {
        const light = new THREE.PointLight(glow.color, 3 * glow.intensity, 4.5);
        light.position.set(0, 1.4, 0.8);
        group.add(light);
      }
      const z = -k * SPACING;
      // the entrance's door (Russell's History, framing the hall) is the far wall, seen from the start
      if (side === 0) group.position.set(0, 1.35, -doors.length * SPACING - 1);
      else { group.position.set(side * 2.9, 1.35, z); group.rotation.y = -side * Math.PI / 2; }
      scene.add(group);
      meshes.push(panel);
    });
    renderer.domElement.addEventListener('click', e => {
      const r = renderer.domElement.getBoundingClientRect();
      const ray = new THREE.Raycaster();
      ray.setFromCamera(new THREE.Vector2(((e.clientX - r.left) / r.width) * 2 - 1, -((e.clientY - r.top) / r.height) * 2 + 1), camera);
      const hit = ray.intersectObjects(meshes)[0];
      if (hit) walkTo(hit.object.userData.door);
    });
    renderer.domElement.addEventListener('wheel', e => { e.preventDefault(); walkTo(target + Math.sign(e.deltaY)); }, { passive: false });
  }

  function walkTo(k) {
    target = Math.max(0, Math.min(doors.length - 1, Math.round(k)));
    const d = doors[target];
    if (!d) return;
    const card = room.querySelector('.hall-room__card');
    card.querySelector('h3').textContent = `${d.name.toUpperCase()}${mine.stars.includes(d.id) ? ' ★' : ''}`;
    card.querySelector('p').textContent = d.text;
    card.querySelector('small').textContent = `${stateGlow(d.state).word} · ${d.claim} · ${d.book}`;
    card.querySelector('.hall-room__read').href = readHref(d);
    room.dataset.door = d.id;
  }

  function frame() {
    const w = room.clientWidth, h = room.clientHeight;
    if (renderer.domElement.width !== Math.round(w * renderer.getPixelRatio())) {
      renderer.setSize(w, h, false);
      camera.aspect = w / Math.max(1, h);
      camera.updateProjectionMatrix();
    }
    at += (target - at) * 0.08;
    // door k (k ≥ 1) is k spacings in; the entrance (k = 0, Russell's far door) is seen from the start
    camera.position.set(0, 1.6, 3 - Math.max(0, at - 1) * SPACING);
    camera.lookAt(0, 1.4, -Math.max(0, at - 1) * SPACING - 6);
    renderer.render(scene, camera);
    raf = requestAnimationFrame(frame);
  }

  function openRoom(on) {
    room.hidden = !on;
    if (!on) { cancelAnimationFrame(raf); raf = 0; return; }
    if (!renderer && doors.length) build3d();
    if (renderer && !raf) { walkTo(target); raf = requestAnimationFrame(frame); }
  }

  function renderMap() {
    const lit = doors.filter(d => d.state !== 'open').length;
    const entry = d => `<li data-id="${d.id}" class="hall-map__door is-${d.state}"><button type="button" class="hall-map__star" aria-pressed="${mine.stars.includes(d.id)}" title="Mine: one of my philosophies">${mine.stars.includes(d.id) ? '★' : '☆'}</button><strong></strong><em>${stateGlow(d.state).word}</em><p></p><a class="hall-map__read" title="the philosophy book, in THE LIBRARY, at this thinker">READ ▸</a></li>`;
    const starred = doors.filter(d => mine.stars.includes(d.id));
    map.innerHTML = `<h2>THE HALL OF PHILOSOPHERS</h2><p class="hall-map__count">${lit} of ${doors.length} doors lit: the model reads these thinkers; a dark door is one not yet read.</p>
      <section class="hall-map__mine"><h3>YOUR PHILOSOPHIES</h3><ul>${starred.map(entry).join('')}${mine.own.map((o, k) => `<li class="hall-map__door is-yours" data-own="${k}"><button type="button" class="hall-map__drop" title="Remove">×</button><strong></strong><em>YOURS · NOT IN THE MODEL</em><p></p></li>`).join('')}</ul>
      ${starred.length || mine.own.length ? '' : '<p class="hall-map__hint">Star the thinkers whose philosophy is yours, or add your own.</p>'}
      <form class="hall-map__add"><input name="name" placeholder="a philosophy" maxlength="40" aria-label="Your philosophy's name" /><input name="claim" placeholder="what it says" maxlength="160" aria-label="What it says" /><button type="submit">ADD</button></form>
      <p class="hall-map__hint">Yours stay on this machine; to put one in the model, write it in an install (the VS Code extension or Neovim).</p></section>
      ${layers.length ? `<section class="hall-map__layers"><h3>LAYERS, FROM AN INSTALL</h3><p class="hall-map__hint">Guests' claims beside the model's, checked by Lean in an install (layers/, USC: Check this Layer); here, read only.</p>${layers.map((l, k) => `<h4 data-layer="${k}"></h4><ul>${l.claims.map((c, j) => `<li class="hall-map__door is-${String(c.state).split(' ')[0]}" data-layer="${k}" data-claim="${j}"><span></span><strong></strong><em>${stateGlow(String(c.state).startsWith('kernel-verified') ? 'kernel-verified' : c.state).word}</em><p></p></li>`).join('')}</ul>`).join('')}</section>` : ''}
      ${BOOKS.map(([b, title]) => {
        const here = doors.filter(d => d.book === b);
        return here.length ? `<section><h3>${title}</h3><ul>${here.map(entry).join('')}</ul></section>` : '';
      }).join('')}`;
    map.querySelectorAll('li[data-id]').forEach(li => {
      const d = doors.find(x => x.id === li.dataset.id);
      li.querySelector('strong').textContent = d.name;
      li.querySelector('p').textContent = d.text;
      li.querySelector('.hall-map__read').href = readHref(d);
    });
    map.querySelectorAll('h4[data-layer]').forEach(h => {
      const l = layers[Number(h.dataset.layer)];
      h.textContent = `${l.layer}${l.by ? ` · ${l.by}` : ''}`;
    });
    map.querySelectorAll('li[data-claim]').forEach(li => {
      const c = layers[Number(li.dataset.layer)].claims[Number(li.dataset.claim)];
      li.querySelector('strong').textContent = c.id;
      li.querySelector('p').textContent = `${c.text}${c.rests_on ? ` (rests on ${c.rests_on})` : ' (their hypothesis)'}`;
    });
    map.querySelectorAll('li[data-own]').forEach(li => {
      const o = mine.own[Number(li.dataset.own)];
      li.querySelector('strong').textContent = o.name;
      li.querySelector('p').textContent = o.claim;
    });
  }

  function renderLens() {
    if (mode !== 'lens' || !level) return;
    const mine = loadMine();
    const starred = doors.filter(d => mine.stars.includes(d.id));
    lens.replaceChildren();
    const h = document.createElement('h3');
    h.textContent = `${level.label.toUpperCase()} · THROUGH YOUR PHILOSOPHIES`;
    lens.append(h);
    if (!starred.length && !mine.own.length) {
      const p = document.createElement('p');
      p.textContent = 'No philosophy chosen: star a thinker in the hall\'s map (HALL: THE MAP), or add your own.';
      lens.append(p);
    }
    for (const d of starred) {
      const p = document.createElement('p');
      const b = document.createElement('strong');
      b.textContent = d.name;
      p.append(b, ' ', LENSES[d.id] ? LENSES[d.id](level) : `${d.text} The model does not read ${d.name} yet.`);
      lens.append(p);
    }
    for (const o of mine.own) {
      const p = document.createElement('p');
      const b = document.createElement('strong');
      b.textContent = o.name;
      p.append(b, ' ', `${o.claim || 'your own'}; at ${level.label}: yours to read (not in the model).`);
      lens.append(p);
    }
    const s = document.createElement('small');
    s.textContent = 'INTERPRETIVE · each reading rests on its door\'s claim (TTLib.Machine.Hall); the level\'s rows are the model\'s';
    lens.append(s);
  }

  map.addEventListener('click', e => {
    const star = e.target.closest('.hall-map__star');
    const drop = e.target.closest('.hall-map__drop');
    if (star) {
      const id = star.closest('li').dataset.id;
      mine.stars = mine.stars.includes(id) ? mine.stars.filter(x => x !== id) : [...mine.stars, id];
    } else if (drop) {
      mine.own.splice(Number(drop.closest('li').dataset.own), 1);
    } else return;
    saveMine(mine);
    renderMap();
    if (target != null && room.dataset.door) walkTo(target);
  });
  map.addEventListener('submit', e => {
    e.preventDefault();
    const f = new FormData(e.target);
    const name = String(f.get('name') ?? '').trim();
    if (!name) return;
    mine.own.push({ name, claim: String(f.get('claim') ?? '').trim() });
    saveMine(mine);
    renderMap();
  });
  room.querySelector('.hall-room__exit').addEventListener('click', () => onClose?.());
  // while the hall is open it owns the keys (the arrows would otherwise move the elevator behind it)
  addEventListener('keydown', e => {
    if (room.hidden || e.target.closest?.('input, textarea, select')) return;
    const step = { ArrowUp: 1, ArrowRight: 1, ArrowDown: -1, ArrowLeft: -1 }[e.key];
    if (e.key === 'Escape') { e.stopImmediatePropagation(); onClose?.(); }
    if (step) { e.preventDefault(); e.stopImmediatePropagation(); walkTo(target + step); }
  }, { capture: true });

  const ready = loadHall(base).then(d => { doors = d.doors; layers = d.layers; renderMap(); if (mode === 'hall' || mode === 'both') openRoom(true); });

  return {
    ready,
    /** The level shown now (its label, rows, response time), for LENS. */
    level(l) { level = l; renderLens(); },
    get mode() { return mode; },
    set(next) {
      mode = HALL_CHOICES.some(c => c.id === next) ? next : 'off';
      map.hidden = !(mode === 'map' || mode === 'both');
      lens.hidden = mode !== 'lens';
      renderLens();
      document.body.classList.toggle('hall-with-map', mode === 'both');
      openRoom(mode === 'hall' || mode === 'both');
    },
  };
}
