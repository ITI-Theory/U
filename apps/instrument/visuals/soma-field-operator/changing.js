// changing.js: THE CHANGING ROOM (changing.html; ISS-145; the author, 1 Dec: "as a kid, i loved Mr Benn ... and that's
// what we are building ... if we can explain it to the Cookie Monster (aka children) we have done it ... in a copyright
// proof diff way"). The shape only, the programme's own: a rail of bodies, one per floor (vessel-forms.js: each level's
// own self-holding body; Being Barbie's finding that the body owned sets the size of the world); H-AL helps; TRY IT ON
// turns your wire figure into it, point by point; THROUGH THE DOOR opens the Soma Machine on that level; back here, a
// postcard on the shelf (this browser only). The tag's line for a child is the level's cookie-level explanation.
// URL: changing.html[?floor=stellar]

import * as THREE from 'three';
import * as data from './generated/app-data.js';
import { FORMS, formFor, formLines, resample, MORPH } from './vessel-forms.js';
import { sayTime } from './eye.js';

const $ = id => document.getElementById(id);
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const byId = new Map(data.levels.map(l => [l.id, l]));
const model = data.models.find(m => m.id === 'universal-20-branch') ?? data.models[0];
const LEVELS = model.levels.map(e => byId.get(e.level)).filter(Boolean);
const SECTOR = { 'micro-physical': 0x8fd8ff, network: 0xb388ff, organismal: 0xff9f9f, collective: 0x56f0a2, geological: 0xff9f43, systemic: 0xffd166, cosmological: 0xc9b8ff };
const ML = MORPH.lines, MP = MORPH.points, H = 2.2;
// scale time (TTLib/Chapters/ScaleTime.lean): a body's own clock is its level's response time; one tick of it, against ours
function clockLine(l) {
  const m = /10\^(-?\d+(?:\.\d+)?)\s*s/.exec(String(l.response_time ?? ''));
  if (!m) return '';
  // the registry's response time is an order of magnitude: say it so, and round the comparison to one figure
  const s = 10 ** Number(m[1]);
  const n = x => { const e = Math.floor(Math.log10(x)); return e >= 4 ? `about 10^${e}` : `about ${Number((x / 10 ** e).toFixed(0)) * 10 ** e}`; };
  const against = s < 1 ? `one of our seconds is ${n(1 / s)} of its ticks` : s < 86400 ? `one of our days is ${n(86400 / s)} of its ticks`
    : s < 3.156e10 ? `one of its ticks is ${sayTime(l.response_time)} of ours` : `all of human history (300,000 years) is ${n(300000 * 3.156e7 / s)} of its ticks`;
  return `one tick is of the order of 10^${m[1]} s${l.response_time_basis ? ` (${l.response_time_basis})` : ''}; ${against}`;
}
// where relativity is real (sourced; ScaleTime.pulsar)
const RELATIVITY = { 'compact-object': "Relativity, for real: at a neutron star's surface its clock runs at about 0.81 of ours, and light bent round it shows you three quarters of its surface." };

// a form's points, stood up (its long axis vertical), centred, H tall
function standUp(points) {
  const p = Float32Array.from(points), n = p.length / 3, lo = [1e9, 1e9, 1e9], hi = [-1e9, -1e9, -1e9];
  for (let i = 0; i < n; i++) for (let c = 0; c < 3; c++) { lo[c] = Math.min(lo[c], p[i * 3 + c]); hi[c] = Math.max(hi[c], p[i * 3 + c]); }
  const swap = hi[2] - lo[2] > (hi[1] - lo[1]) * 1.2;
  const cx = (lo[0] + hi[0]) / 2, cy = (lo[1] + hi[1]) / 2, cz = (lo[2] + hi[2]) / 2;
  const tall = swap ? hi[2] - lo[2] : hi[1] - lo[1], wide = Math.max(hi[0] - lo[0], swap ? hi[1] - lo[1] : hi[2] - lo[2]);
  const k = Math.min(H / (tall || 1), 2.4 / (wide || 1));
  for (let i = 0; i < n; i++) {
    const x = p[i * 3] - cx, y = p[i * 3 + 1] - cy, z = p[i * 3 + 2] - cz;
    p[i * 3] = x * k; p[i * 3 + 1] = (swap ? z : y) * k; p[i * 3 + 2] = (swap ? -y : z) * k;
  }
  return p;
}
const segs = pts => {
  const out = new Float32Array(ML * (MP - 1) * 6);
  let o = 0;
  for (let l = 0; l < ML; l++) for (let i = 0; i < MP - 1; i++) {
    const a = (l * MP + i) * 3, b = a + 3;
    out.set([pts[a], pts[a + 1], pts[a + 2], pts[b], pts[b + 1], pts[b + 2]], o); o += 6;
  }
  return out;
};
const costumes = LEVELS.map((l, i) => {
  const form = formFor(l.id);
  return { floor: l.id, n: i + 1, label: l.label, sector: l.sector, form, name: FORMS[form].name, what: FORMS[form].what,
    child: l.explain?.cookie?.text ?? l.explain?.general ?? '', draft: !!l.explain?.cookie?.draft, clock: clockLine(l),
    size: String(l.length_scale ?? ''), material: String(l.substrate ?? ''), tick: sayTime(l.response_time), claims: l.claims ?? {},
    field: [l.rank, l.form && l.form !== 'other' ? l.form : null].filter(Boolean).join(', '), relativity: RELATIVITY[l.id] ?? '', pts: standUp(resample(formLines(form))) };
});
const person = standUp(resample(formLines('human')));

// the room
const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
renderer.setPixelRatio(Math.min(2, devicePixelRatio));
renderer.setSize(innerWidth, innerHeight);
$('cr-view').appendChild(renderer.domElement);
const scene = new THREE.Scene();
scene.fog = new THREE.Fog(0x07060a, 9, 26);
const camera = new THREE.PerspectiveCamera(46, innerWidth / innerHeight, 0.05, 100);
const HOME = { pos: new THREE.Vector3(0, 1.9, 8.4), look: new THREE.Vector3(0, 1.6, 0) };
camera.position.copy(HOME.pos); camera.lookAt(HOME.look);
addEventListener('resize', () => { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); renderer.setSize(innerWidth, innerHeight); });
const lineMat = (color, opacity = 1) => new THREE.LineBasicMaterial({ color, transparent: opacity < 1, opacity });
// the level's boards and the back wall, in lines
{
  const pts = [];
  for (let x = -14; x <= 14; x += 0.7) pts.push(x, 0, -6, x, 0, 9);
  for (let z = -6; z <= 9; z += 1.4) pts.push(-14, 0, z, 14, 0, z);
  for (let y = 0; y <= 6; y += 0.6) pts.push(-14, y, -6, 14, y, -6);
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pts, 3));
  scene.add(new THREE.LineSegments(g, lineMat(0x3a2c1c, 0.55)));
}
// the rail, and a costume on a hanger at every level
const SP = 3.1, RAIL_Y = 3.75;
const rail = new THREE.Group(); scene.add(rail);
rail.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints([new THREE.Vector3(-SP, RAIL_Y, -1.5), new THREE.Vector3(SP * costumes.length, RAIL_Y, -1.5)]), lineMat(0xc9a86a)));
costumes.forEach((c, i) => {
  const g = new THREE.Group(); g.position.set(i * SP, RAIL_Y - 0.35 - H / 2, -1.5);
  const geo = new THREE.BufferGeometry(); geo.setAttribute('position', new THREE.Float32BufferAttribute(segs(c.pts), 3));
  c.wire = new THREE.LineSegments(geo, lineMat(SECTOR[c.sector] ?? 0xffffff, 0.85));
  g.add(c.wire);
  const hook = new THREE.BufferGeometry().setFromPoints([[-0.45, H / 2 + 0.05], [0, H / 2 + 0.3], [0.45, H / 2 + 0.05], [-0.45, H / 2 + 0.05], [0, H / 2 + 0.3], [0, H / 2 + 0.38], [0.08, H / 2 + 0.44]].map(([x, y]) => new THREE.Vector3(x, y, 0)));
  g.add(new THREE.Line(hook, lineMat(0xc9a86a)));
  c.group = g;
  rail.add(g);
});
// the care label: a small tag sewn in at each hanger (the author, 1 Dec: "a real life costume would have a small label
// (size, material, etc oh env friendly)"): the level's size, material and clock, the evidence as the care line
function careLabel(c) {
  const cv = document.createElement('canvas'); cv.width = 384; cv.height = 256;
  const x = cv.getContext('2d');
  x.fillStyle = '#f6f1e4'; x.fillRect(0, 0, 384, 256);
  x.strokeStyle = '#b9a684'; x.setLineDash([6, 5]); x.lineWidth = 3; x.strokeRect(8, 8, 368, 240); x.setLineDash([]);
  x.fillStyle = '#1b1610'; x.font = 'bold 24px "Space Mono", Consolas, monospace';
  x.fillText(`[T] · LEVEL ${c.n}`, 22, 42);
  x.font = '18px "Space Mono", Consolas, monospace';
  const fit = (s, n) => (s.length > n ? `${s.slice(0, n - 1)}…` : s);
  const rows = [['SIZE', c.size.replace(/10\^(-?\d+)/g, '1e$1')], ['MATERIAL', c.material], ['FIELD', c.field || '–'], ['CLOCK', `1 tick ≈ ${c.tick}`]];
  rows.forEach(([k, v], i) => { x.fillStyle = '#7a6a52'; x.fillText(k, 22, 72 + i * 26); x.fillStyle = '#1b1610'; x.fillText(fit(v, 22), 128, 72 + i * 26); });
  x.fillStyle = '#2f6b3a'; x.font = 'bold 18px "Space Mono", Consolas, monospace';
  x.fillText('100% FIELD · RECYCLED', 22, 196);
  const short = s => ({ SOURCED: 'SRC', INTERPRETIVE: 'INT', SPECULATIVE: 'SPEC', OPEN: 'OPEN' }[s] ?? (s ? String(s).slice(0, 4) : '–'));
  x.fillStyle = '#7a6a52'; x.font = '15px "Space Mono", Consolas, monospace';
  x.fillText(`CARE  body ${short(c.claims.physical)} · field ${short(c.claims.field)} · mind ${short(c.claims.mind)}`, 22, 222);
  const tex = new THREE.CanvasTexture(cv); tex.anisotropy = 4;
  const m = new THREE.Mesh(new THREE.PlaneGeometry(0.66, 0.44), new THREE.MeshBasicMaterial({ map: tex, transparent: true }));
  return m;
}
costumes.forEach((c, i) => {
  c.care = careLabel(c);
  c.care.position.set(i * SP + 0.62, RAIL_Y - 0.62, -1.42);
  c.care.rotation.z = -0.06;
  rail.add(c.care);
});

// the door at the back, with its light behind
const door = new THREE.Group(); door.position.set(4.6, 0, -5.9); scene.add(door);
door.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints([[-1, 0], [-1, 3.4], [1, 3.4], [1, 0]].map(([x, y]) => new THREE.Vector3(x, y, 0))), lineMat(0xffd166)));
const light = new THREE.Mesh(new THREE.PlaneGeometry(2, 3.4), new THREE.MeshBasicMaterial({ color: 0xfff3d6, transparent: true, opacity: 0 }));
light.position.set(0, 1.7, -0.02); door.add(light);
const leaf = new THREE.Group(); leaf.position.set(-1, 0, 0); door.add(leaf);
{
  const pts = [], w = 2;
  for (let y = 0; y <= 3.4; y += 0.34) pts.push(0, y, 0.01, w, y, 0.01);
  pts.push(0, 0, 0.01, 0, 3.4, 0.01, w, 0, 0.01, w, 3.4, 0.01, w * 0.85, 1.6, 0.01, w * 0.9, 1.6, 0.01);
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pts, 3));
  leaf.add(new THREE.LineSegments(g, lineMat(0x8a6a3a)));
}
// you, in the middle of the room: a person, until you try something on
const youGeo = new THREE.BufferGeometry(); youGeo.setAttribute('position', new THREE.Float32BufferAttribute(segs(person), 3));
const you = new THREE.LineSegments(youGeo, lineMat(0xf3ead8, 0.9));
you.position.set(0, H / 2 + 0.05, 2.6); you.visible = false; scene.add(you);

// state
const params = new URLSearchParams(location.search);
const state = { sel: Math.max(0, costumes.findIndex(c => c.floor === params.get('floor'))), wearing: null, morph: null, leaving: null, railX: 0 };
const say = text => { $('cr-say').textContent = text; };
const POST_KEY = 'soma-postcards', TRIP_KEY = 'soma-changing-trip';
const postcards = () => { try { return JSON.parse(localStorage.getItem(POST_KEY) || '[]'); } catch { return []; } };

function tag() {
  const c = costumes[state.sel];
  $('cr-tag').innerHTML = `<div class="floor">LEVEL ${c.n} OF ${costumes.length} · ${esc(c.label.toUpperCase())}</div><div class="name">${esc(c.name)}</div>`
    + `<div class="what">${esc(c.what)}</div><div class="child">${esc(c.child)}${c.draft ? ' <i>(a draft, for a child)</i>' : ''}</div>`
    + (c.clock ? `<div class="clock"><b>ITS CLOCK</b> ${esc(c.clock)}${c.relativity ? `<br>${esc(c.relativity)}` : ''}</div>` : '');
  $('cr-door').disabled = state.wearing !== state.sel;
  $('cr-try').textContent = state.wearing === state.sel ? 'TAKE IT OFF' : 'TRY IT ON';
}
function select(i) {
  if (state.leaving) return;
  state.sel = (i + costumes.length) % costumes.length;
  if (state.wearing != null && state.wearing !== state.sel) takeOff(false);
  say(`That one is ${costumes[state.sel].name.toLowerCase()}: ${costumes[state.sel].what}.`);
  const u = new URL(location.href); u.searchParams.set('floor', costumes[state.sel].floor); history.replaceState(null, '', u);
  tag();
}
function morphTo(target, color) {
  const from = Float32Array.from(youGeo.attributes.position.array);
  state.morph = { from, to: segs(target), t: 0, color: new THREE.Color(color) };
}
function tryOn() {
  if (state.leaving) return;
  if (state.wearing === state.sel) return takeOff(true);
  const c = costumes[state.sel];
  state.wearing = state.sel;
  you.visible = true;
  morphTo(c.pts, SECTOR[c.sector] ?? 0xffffff);
  say(`It fits. Now you are ${c.name.toLowerCase()}. The door is open when you are ready.`);
  tag();
}
function takeOff(talk) {
  state.wearing = null;
  morphTo(person, 0xf3ead8);
  if (talk) say('Back to yourself. Which one next?');
  tag();
}
// Where the door opens for each body: a place worth arriving at in it (the author's UAT, 1 Dec: "i need to end up
// somewhere AWESOME ... a mind palace, the neon cathedral ... otherwise you lose the theatrical effect of a costume").
// A level not listed opens on its level view.
const ARRIVALS = {
  'quantum-foam': './index.html#voyage=flight&level=quantum-foam&dim=11&phi=0.3',
  'string-boundary': './index.html#level=string-boundary&lens=on&dim=11',
  'nuclear': './index.html#level=nuclear&lens=on&dim=8&contours=1',
  'atomic': './index.html#q=hydrogen-feeling',
  'molecular': './index.html#level=molecular&lens=on&dim=8&contours=1',
  'cellular-synaptic': './index.html#voyage=neuron&dim=8&phi=0.4',
  'whole-brain-cemi': './index.html#voyage=brain&dim=11&phi=0.5&palace=1&pf=7',
  'human-vertebrate': './index.html#voyage=brain&dim=11&phi=0.5&cave=1',
  'animal-swarm': './index.html#voyage=flight&level=animal-swarm&dim=11&phi=0.4',
  'society-city': './index.html#q=crowd-mood',
  'geological': './terrain.html',
  'planetary': './planet.html?world=t2',
  'orbital-system': './system.html',
  'stellar': './deep.html?obj=d1',
  'compact-object': './deep.html?obj=d7',
  'galactic-disc': './deep.html?obj=d15',
  'galactic-halo': './deep.html?obj=d9',
  'galaxy-cluster': './deep.html?obj=d13',
  'cosmic-filaments': './index.html#voyage=flight&level=cosmic-web&dim=11&phi=0.4',
  'observable-universe': './index.html#q=early-universe-sound',
  'cosmic-web': './index.html#voyage=worlds&dim=11',
};

function through() {
  if (state.wearing !== state.sel || state.leaving) return;
  const c = costumes[state.sel];
  try { sessionStorage.setItem(TRIP_KEY, JSON.stringify({ floor: c.floor, form: c.form })); } catch { /* no trip kept */ }
  say(`Off you go: level ${c.n}, ${c.label}. Come back for your postcard.`);
  state.leaving = { t: 0, to: ARRIVALS[c.floor] ?? `./index.html#level=${c.floor}&dim=4` };
}

// the shelf of postcards: each the body worn, drawn flat, and where it went
function card(p, isNew) {
  const c = costumes.find(x => x.floor === p.floor) ?? costumes[0];
  const pts = c.pts, lines = [];
  for (let l = 0; l < ML; l += 2) {
    const s = [];
    for (let i = 0; i < MP; i += 2) s.push(`${(100 + pts[(l * MP + i) * 3] * 30).toFixed(1)},${(45 - pts[(l * MP + i) * 3 + 1] * 18).toFixed(1)}`);
    lines.push(`<polyline points="${s.join(' ')}" />`);
  }
  const col = `#${(SECTOR[c.sector] ?? 0xffffff).toString(16).padStart(6, '0')}`;
  return `<div class="card${isNew ? ' new' : ''}" style="--tilt:${((p.at % 7) - 3) * 0.6}deg"><svg viewBox="0 0 200 90"><g fill="none" stroke="${col}" stroke-width=".7" opacity=".9">${lines.join('')}</g></svg>`
    + `<p><b>Greetings from level ${c.n}, ${esc(c.label)}</b><br>I went as ${esc(c.name.toLowerCase())}. ${new Date(p.at).toLocaleDateString()}</p></div>`;
}
function shelf(fresh = null) {
  const list = postcards();
  $('cr-shelf').innerHTML = list.length ? `<h3>POSTCARDS (${list.length})</h3>${list.slice().reverse().map((p, i) => card(p, fresh && i === 0)).join('')}` : '';
}
function homecoming() {
  let trip = null;
  try { trip = JSON.parse(sessionStorage.getItem(TRIP_KEY) || 'null'); sessionStorage.removeItem(TRIP_KEY); } catch { /* none */ }
  if (!trip) return false;
  const list = postcards();
  list.push({ floor: trip.floor, form: trip.form, at: Date.now() });
  try { localStorage.setItem(POST_KEY, JSON.stringify(list.slice(-30))); } catch { /* not kept */ }
  const c = costumes.find(x => x.floor === trip.floor);
  if (c) { state.sel = costumes.indexOf(c); state.wearing = null; }
  say(`Welcome back. Here is your postcard from ${c?.label ?? trip.floor}. Which one next?`);
  shelf(true);
  tag();
  return true;
}
addEventListener('pageshow', e => {
  if (e.persisted) {
    state.leaving = null; $('cr-fade').style.opacity = 0;
    camera.position.copy(HOME.pos); camera.lookAt(HOME.look); leaf.rotation.y = 0; light.material.opacity = 0;
    youGeo.attributes.position.array.set(segs(person)); youGeo.attributes.position.needsUpdate = true; you.material.color.set(0xf3ead8); you.visible = false; you.position.set(0, H / 2 + 0.05, 2.6);
    homecoming();
  }
});

$('cr-prev').onclick = () => select(state.sel - 1);
$('cr-next').onclick = () => select(state.sel + 1);
$('cr-try').onclick = tryOn;
$('cr-door').onclick = through;
$('cr-say-it').onclick = () => {
  const c = costumes[state.sel];
  if (!('speechSynthesis' in window)) return;
  speechSynthesis.cancel();
  speechSynthesis.speak(new SpeechSynthesisUtterance(`${c.name}. ${c.child}`));
};
addEventListener('keydown', e => {
  if (e.key === 'ArrowLeft') select(state.sel - 1);
  else if (e.key === 'ArrowRight') select(state.sel + 1);
  else if (e.key === 'Enter') (state.wearing === state.sel ? through : tryOn)();
});

if (!homecoming()) { say(`Hello. Which body would you like to be today? There are ${costumes.length}, from the smallest to the largest: look along the rail.`); tag(); }
shelf();

const clock = new THREE.Clock();
renderer.setAnimationLoop(() => {
  const dt = Math.min(0.05, clock.getDelta()), t = clock.elapsedTime;
  state.railX += (-state.sel * SP - state.railX) * Math.min(1, dt * 6);
  rail.position.x = state.railX;
  costumes.forEach((c, i) => {
    const near = Math.abs(i - state.sel);
    c.group.rotation.y = t * (i === state.sel ? 0.6 : 0.15) + i;
    c.group.position.z = -1.5 + (i === state.sel ? 0.6 : 0);
    c.wire.material.opacity = i === state.wearing ? 0.15 : Math.max(0.12, 0.95 - near * 0.22);
    const big = i === state.sel ? 1.7 : 1; c.care.scale.setScalar(c.care.scale.x + (big - c.care.scale.x) * Math.min(1, dt * 6));
    c.care.position.z = -1.42 + (i === state.sel ? 0.75 : 0); c.care.material.opacity = Math.max(0.25, 1 - near * 0.25);
  });
  you.rotation.y = t * 0.5;
  if (state.morph) {
    const m = state.morph; m.t = Math.min(1, m.t + dt / 1.8);
    const e = m.t * m.t * (3 - 2 * m.t), arr = youGeo.attributes.position.array;
    for (let i = 0; i < arr.length; i++) arr[i] = m.from[i] + (m.to[i] - m.from[i]) * e;
    youGeo.attributes.position.needsUpdate = true;
    you.material.color.lerp(m.color, e);
    if (m.t >= 1) { state.morph = null; if (state.wearing == null) you.visible = false; }
  }
  if (state.leaving) {
    const L = state.leaving; L.t += dt;
    const f = Math.min(1, L.t / 2.6);
    leaf.rotation.y = -Math.min(1, f * 2) * 1.9;
    light.material.opacity = Math.min(1, f * 2);
    you.position.lerpVectors(new THREE.Vector3(0, H / 2 + 0.05, 2.6), new THREE.Vector3(4.6, H / 2 + 0.05, -5.5), Math.min(1, f * 1.4));
    camera.position.lerpVectors(HOME.pos, new THREE.Vector3(4.6, 1.8, -4.2), f * f);
    camera.lookAt(new THREE.Vector3(0, 1.6, 0).lerp(new THREE.Vector3(4.6, 1.7, -6), Math.min(1, f * 1.5)));
    if (f > 0.6) $('cr-fade').style.opacity = 1;
    if (f >= 1 && !L.gone) { L.gone = true; location.href = L.to; }
  }
  renderer.render(scene, camera);
});

window.changing = {
  floors: costumes.length, get sel() { return costumes[state.sel].floor; }, get wearing() { return state.wearing == null ? null : costumes[state.wearing].form; },
  get morphing() { return !!state.morph; }, get leaving() { return state.leaving?.to ?? null; }, postcards, select, tryOn, through, homecoming,
  costumes: costumes.map(c => ({ floor: c.floor, form: c.form, name: c.name, child: c.child, clock: c.clock, relativity: c.relativity })),
};
