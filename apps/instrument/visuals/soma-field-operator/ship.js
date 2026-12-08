// ship.js: THE VESSEL (ship.html; ISS-145, phase 1). The Soma Machine as a ship you can walk round: a round sub, a
// homage to Fantastic Voyage's Proteus (a generic shape, not the film's design), drawn as lines, not metal. Three
// skins (author, 30 Nov):
//   WIRE    a wireframe, its density a dial: sparse lines to a pencil drawing's dense, sketched strokes
//   FIELD   the wires are field lines: the hull breathes with the heartbeat, shocks run down the wires, and POKE (the
//           horn, "beep beep") sends a ring of light over it from where it is struck: the vessel is a field excitation
//           holding its shape, part of the Universal Somatic Field (the programme's reading; interpretive)
//   SILVER  a polished hull, for Hawkwind's Silver Machine, the lines faint over it
// Interpretive throughout: a picture of the idea that a body is a field holding its shape (Wheeler's geons, 1955,
// are physics' precedent), not a model of a ship. URL: ?skin=field&density=48&sketch=0.5
// The horn is the poke made audible: two tones, a soft attack, a level cap; softer in CLIENT mode (startle).

import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { RoomEnvironment } from 'three/examples/jsm/environments/RoomEnvironment.js';
import { regionAt, sensationOf, voyageHref } from './bodymap-data.js';
import { FORMS, formFor, formLines, resample, MORPH } from './vessel-forms.js';
import { sayTime } from './eye.js';
import { backToMachine } from './home.js';
import { createCockpit3d } from './cockpit3d.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const seeded = seed => { let s = seed >>> 0; return () => (s = (Math.imul(s, 1664525) + 1013904223) >>> 0) / 4294967296; };

// ---------------------------------------------------------------- the hull: a body of revolution along z
const LENGTH = 4.0;
// the radius along the hull, u from the nose (0) to the tail (1): a rounded nose, a full middle, a tapered tail
export function radiusAt(u) {
  const nose = Math.sqrt(Math.max(0, 1 - ((0.18 - Math.min(u, 0.18)) / 0.18) ** 2));
  const tail = u > 0.55 ? 1 - 0.78 * ((u - 0.55) / 0.45) ** 1.6 : 1;
  return 0.62 * nose * tail;
}
const zAt = u => LENGTH / 2 - u * LENGTH;

// the canopy: a bubble on top, a third of the way back
const CANOPY = { u: 0.3, r: 0.42, lift: 0.42 };
// the fins and the tail's ring
const FINS = [0, (2 * Math.PI) / 3, (4 * Math.PI) / 3].map(a => a + Math.PI / 2);
const RING = { u: 0.93, r: 0.42, w: 0.16 };
// a fin's four corners: the root along the hull, the tip swept back
export function finOutlines() {
  return FINS.map(a => {
    const P = (u, h) => { const r = radiusAt(u) + h; return [r * Math.cos(a), r * Math.sin(a), zAt(u)]; };
    return [P(0.72, 0), P(0.84, 0.55), P(0.97, 0.5), P(0.97, 0)];
  });
}

// Lines: a list of polylines, each with its kind; every vertex knows its line and how far along it it is (0 to 1)
export function hullLines(density = 32, sketch = 0) {
  const rand = seeded(1234);
  const lines = [];
  const meridians = Math.max(6, Math.round(density));
  const rings = Math.max(6, Math.round(density * 0.9));
  const N = 96;
  const jitter = () => (rand() - 0.5) * 0.04 * sketch;
  const strokes = 1 + Math.round(2 * sketch);
  // a sketched stroke wobbles off the line and stops short of its ends, as a hand's does
  const push = (pts, kind) => {
    for (let k = 0; k < strokes; k++) {
      const off = k === 0 ? 0 : 1;
      const trim = off ? Math.floor(rand() * 0.15 * pts.length) : 0;
      const keep = pts.slice(trim, pts.length - (off ? Math.floor(rand() * 0.15 * pts.length) : 0));
      if (keep.length < 2) continue;
      const dx = jitter(), dy = jitter(), dz = jitter();
      lines.push({ kind, pts: keep.map(p => [p[0] + off * (dx + jitter() * 0.3), p[1] + off * (dy + jitter() * 0.3), p[2] + off * (dz + jitter() * 0.3)]) });
    }
  };
  for (let j = 0; j < meridians; j++) {
    const a = (j / meridians) * Math.PI * 2;
    const pts = [];
    for (let i = 0; i <= N; i++) {
      const u = i / N, r = radiusAt(u);
      pts.push([r * Math.cos(a), r * Math.sin(a), zAt(u)]);
    }
    push(pts, 'meridian');
  }
  for (let i = 1; i < rings; i++) {
    const u = i / rings, r = radiusAt(u);
    if (r < 0.01) continue;
    const pts = [];
    for (let j = 0; j <= 64; j++) {
      const a = (j / 64) * Math.PI * 2;
      pts.push([r * Math.cos(a), r * Math.sin(a), zAt(u)]);
    }
    push(pts, 'ring');
  }
  // the canopy: a dome's latitudes and longitudes
  const c = [0, radiusAt(CANOPY.u) * 0.55 + CANOPY.lift * 0.4, zAt(CANOPY.u)];
  const lat = Math.max(4, Math.round(density / 4));
  for (let k = 1; k <= lat; k++) {
    const t = (k / lat) * (Math.PI / 2), rr = CANOPY.r * Math.sin(t), y = CANOPY.r * Math.cos(t);
    const pts = [];
    for (let j = 0; j <= 48; j++) {
      const a = (j / 48) * Math.PI * 2;
      pts.push([c[0] + rr * Math.cos(a), c[1] + y * 0.85, c[2] + rr * Math.sin(a)]);
    }
    push(pts, 'canopy');
  }
  for (let j = 0; j < Math.max(6, Math.round(density / 3)); j++) {
    const a = (j / Math.max(6, Math.round(density / 3))) * Math.PI * 2;
    const pts = [];
    for (let k = 0; k <= 24; k++) {
      const t = (k / 24) * (Math.PI / 2);
      pts.push([c[0] + CANOPY.r * Math.sin(t) * Math.cos(a), c[1] + CANOPY.r * Math.cos(t) * 0.85, c[2] + CANOPY.r * Math.sin(t) * Math.sin(a)]);
    }
    push(pts, 'canopy');
  }
  // three fins at the tail: outlines and a few ribs
  for (const [p0, p1, p2, p3] of finOutlines()) {
    push([p0, p1, p2, p3], 'fin');
    const ribs = Math.max(2, Math.round(density / 10));
    const mix = (a, b, f) => a.map((v, i) => v + (b[i] - v) * f);
    for (let k = 1; k < ribs; k++) push([mix(p0, p3, k / ribs), mix(p1, p2, k / ribs)], 'fin');
  }
  // the ring round the tail (a shroud): two circles and their struts
  for (const du of [-RING.w / 2, RING.w / 2]) {
    const pts = [];
    for (let j = 0; j <= 64; j++) {
      const a = (j / 64) * Math.PI * 2;
      pts.push([(radiusAt(RING.u) + RING.r) * Math.cos(a), (radiusAt(RING.u) + RING.r) * Math.sin(a), zAt(RING.u + du * 0.25)]);
    }
    push(pts, 'ring');
  }
  return lines;
}

function lineGeometry(lines) {
  const pos = [], s = [], id = [];
  lines.forEach((l, k) => {
    let len = 0;
    const acc = [0];
    for (let i = 1; i < l.pts.length; i++) {
      len += Math.hypot(l.pts[i][0] - l.pts[i - 1][0], l.pts[i][1] - l.pts[i - 1][1], l.pts[i][2] - l.pts[i - 1][2]);
      acc.push(len);
    }
    for (let i = 1; i < l.pts.length; i++) {
      pos.push(...l.pts[i - 1], ...l.pts[i]);
      s.push(acc[i - 1] / (len || 1), acc[i] / (len || 1));
      id.push(k, k);
    }
  });
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  g.setAttribute('aS', new THREE.Float32BufferAttribute(s, 1));
  g.setAttribute('aLine', new THREE.Float32BufferAttribute(id, 1));
  return g;
}

// the field's look: a shader on the lines
const lineMaterial = new THREE.ShaderMaterial({
  transparent: true,
  depthWrite: false,
  blending: THREE.AdditiveBlending,
  uniforms: {
    uTime: { value: 0 }, uBeat: { value: 0 }, uSkin: { value: 0 }, uSketch: { value: 0 },
    uPokeAt: { value: -100 }, uPokeP: { value: new THREE.Vector3() },
    uColour: { value: new THREE.Color('#9fe7ff') }, uShock: { value: new THREE.Color('#ffffff') },
  },
  vertexShader: `
    attribute float aS; attribute float aLine;
    uniform float uTime, uBeat, uSkin;
    varying float vS; varying float vLine; varying vec3 vP;
    void main() {
      vS = aS; vLine = aLine;
      vec3 p = position;
      // the field breathes with the heartbeat: the hull swells along its radius
      if (uSkin > 0.5 && uSkin < 1.5) p.xy *= 1.0 + 0.025 * uBeat;
      vP = p;
      gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0);
    }`,
  fragmentShader: `
    uniform float uTime, uBeat, uSkin, uSketch, uPokeAt;
    uniform vec3 uPokeP, uColour, uShock;
    varying float vS; varying float vLine; varying vec3 vP;
    float hash(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
    void main() {
      vec3 col = uColour; float a;
      if (uSkin < 0.5) {
        // a pencil drawing at full SKETCH: strokes of uneven weight, graphite rather than light
        a = mix(0.55, 0.3, uSketch) * mix(1.0, 0.25 + 1.3 * hash(vLine), uSketch);
        col = mix(uColour, vec3(0.8, 0.81, 0.83), uSketch * 0.85);
      } else if (uSkin < 1.5) {
        // shocks: a bright pulse running down a third of the wires, each its own speed and moment
        float slot = floor(uTime * 0.7 + hash(vLine) * 7.0);
        float live = step(hash(vLine * 3.1 + slot), 0.33);
        float d = fract(vS - uTime * (0.35 + hash(vLine + 7.0) * 0.5) - hash(vLine * 1.7));
        float shock = live * exp(-pow((d - 0.5) * 28.0, 2.0));
        // the poke: a ring of light from where the hull was struck, running over it and fading
        float age = uTime - uPokeAt;
        float ring = age > 0.0 && age < 3.0 ? exp(-pow((distance(vP, uPokeP) - age * 2.2) * 6.0, 2.0)) * (1.0 - age / 3.0) : 0.0;
        a = 0.22 + 0.35 * uBeat + shock * 0.9 + ring;
        col = mix(uColour, uShock, clamp(shock + ring, 0.0, 1.0));
      } else {
        a = 0.12;
        col = vec3(0.85, 0.9, 1.0);
      }
      gl_FragColor = vec4(col, a);
    }`,
});

// ---------------------------------------------------------------- the scene
const canvas = $('sh-view');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
renderer.toneMapping = THREE.ACESFilmicToneMapping;
const scene = new THREE.Scene();
scene.background = new THREE.Color('#03050b');
const camera = new THREE.PerspectiveCamera(45, 1, 0.05, 200);
camera.position.set(5.2, 2.2, 4.6);
const controls = new OrbitControls(camera, canvas);
controls.enableDamping = true;
controls.minDistance = 2.2;
controls.maxDistance = 18;
controls.target.set(0, 0.1, 0);
const pmrem = new THREE.PMREMGenerator(renderer);
const room = pmrem.fromScene(new RoomEnvironment(), 0.04).texture;
scene.add(new THREE.AmbientLight('#ffffff', 0.4));
const key = new THREE.DirectionalLight('#ffffff', 2.4);
key.position.set(4, 6, 3);
scene.add(key);
// a floor of field lines, the dock: the ship rests over it
const grid = new THREE.GridHelper(40, 80, '#14e5ff', '#0b2a3a');
grid.position.y = -1.25;
grid.material.transparent = true;
grid.material.opacity = 0.35;
scene.add(grid);

const ship = new THREE.Group();
ship.rotation.y = Math.PI / 2;
scene.add(ship);
let wires = null;
// the silver hull: the same profile, solid; the canopy glass
const profile = Array.from({ length: 97 }, (_, i) => new THREE.Vector2(Math.max(0.0001, radiusAt(i / 96)), zAt(i / 96)));
const silverMat = new THREE.MeshStandardMaterial({ color: '#d9dee6', metalness: 1, roughness: 0.12, envMap: room, envMapIntensity: 1.3 });
const hull = new THREE.Mesh(new THREE.LatheGeometry(profile, 96), silverMat);
hull.rotation.x = Math.PI / 2;
const glass = new THREE.Mesh(new THREE.SphereGeometry(CANOPY.r, 48, 24, 0, Math.PI * 2, 0, Math.PI / 2),
  new THREE.MeshPhysicalMaterial({ color: '#9fe7ff', metalness: 0, roughness: 0.05, transmission: 0.9, transparent: true, opacity: 0.35, envMap: room }));
glass.scale.y = 0.85;
glass.position.set(0, radiusAt(CANOPY.u) * 0.55 + CANOPY.lift * 0.4, zAt(CANOPY.u));
const solid = new THREE.Group();
solid.add(hull, glass);
const finMat = new THREE.MeshStandardMaterial({ color: '#d9dee6', metalness: 1, roughness: 0.12, envMap: room, envMapIntensity: 1.3, side: THREE.DoubleSide });
for (const pts of finOutlines()) {
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute([...pts[0], ...pts[1], ...pts[2], ...pts[0], ...pts[2], ...pts[3]], 3));
  g.computeVertexNormals();
  solid.add(new THREE.Mesh(g, finMat));
}
const shroud = new THREE.Mesh(new THREE.TorusGeometry(radiusAt(RING.u) + RING.r, 0.035, 12, 96), silverMat);
shroud.position.z = zAt(RING.u);
solid.add(shroud);
ship.add(solid);

const state = { skin: 'wire', density: 32, sketch: 0, client: false, pokes: 0, lines: 0, view: 'dock', form: 'ship', morph: 1 };

// ---------------------------------------------------------------- what the vessel becomes (vessel-forms.js)
// A second wire geometry, always 64 lines of 48 points, morphed from one form into the next; the field's shader runs
// on it as on the hull. At the dock the vessel is the ship; at a level it becomes that level's own body.
const MP = MORPH.points, ML = MORPH.lines;
const morphGeo = new THREE.BufferGeometry();
{
  const s = [], id = [];
  for (let k = 0; k < ML; k++) for (let i = 1; i < MP; i++) { s.push((i - 1) / (MP - 1), i / (MP - 1)); id.push(k, k); }
  morphGeo.setAttribute('position', new THREE.Float32BufferAttribute(new Float32Array(ML * (MP - 1) * 2 * 3), 3));
  morphGeo.setAttribute('aS', new THREE.Float32BufferAttribute(s, 1));
  morphGeo.setAttribute('aLine', new THREE.Float32BufferAttribute(id, 1));
}
const morphWires = new THREE.LineSegments(morphGeo, lineMaterial);
morphWires.frustumCulled = false;
morphWires.visible = false;
ship.add(morphWires);
let formFrom = null, formTo = null;
// SILVER for a form (the author, 2 Dec: "silver worked on the ship, but not since e.g. silver in vertebrate"): a form is
// lines, not a closed hull, so its silver is the lines as polished rods, a chrome wire sculpture, the field lines
// faint over it as over the ship's hull; built when a morph lands, kept until the next
const silverForm = new THREE.Group();
silverForm.visible = false;
ship.add(silverForm);
let silverFormOf = '';
function buildSilverForm(id, pts) {
  for (const m of [...silverForm.children]) { silverForm.remove(m); m.geometry.dispose(); }
  silverFormOf = id;
  if (!pts) return;
  for (let l = 0; l < ML; l++) {
    const line = [];
    for (let i = 0; i < MP; i++) { const b = (l * MP + i) * 3; line.push(new THREE.Vector3(pts[b], pts[b + 1], pts[b + 2])); }
    // a line folded back on itself (a point repeated) has no tangent: skip the repeats
    const clean = line.filter((v, i) => i === 0 || v.distanceToSquared(line[i - 1]) > 1e-8);
    if (clean.length < 2) continue;
    silverForm.add(new THREE.Mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(clean), Math.max(8, clean.length * 2), 0.022, 8, false), silverMat));
  }
}
const shipPoints = () => resample(hullLines(state.density, 0).map(l => l.pts));
const formPoints = id => (id === 'ship' ? shipPoints() : resample(formLines(id)));
function setMorph(k) {
  const pos = morphGeo.attributes.position.array;
  let o = 0;
  for (let l = 0; l < ML; l++) for (let i = 1; i < MP; i++) for (const j of [i - 1, i]) {
    const b = (l * MP + j) * 3;
    for (let c = 0; c < 3; c++) pos[o++] = formFrom[b + c] + (formTo[b + c] - formFrom[b + c]) * k;
  }
  morphGeo.attributes.position.needsUpdate = true;
}
function showForm() {
  const isShip = state.form === 'ship' && state.morph >= 1;
  if (wires) wires.visible = isShip;
  morphWires.visible = !isShip;
  solid.visible = state.skin === 'silver' && isShip;
  // a form that is not the ship: under SILVER its lines as polished rods once the morph has landed (while it morphs, wire)
  const landed = !isShip && state.morph >= 1;
  if (state.skin === 'silver' && landed && silverFormOf !== state.form) buildSilverForm(state.form, formTo ?? formPoints(state.form));
  silverForm.visible = state.skin === 'silver' && landed;
  lineMaterial.uniforms.uSkin.value = state.skin === 'silver' && !isShip && !landed ? 0 : { wire: 0, field: 1, silver: 2 }[state.skin];
  const f = FORMS[state.form];
  $('sh-form-note').textContent = `${f.name}: ${f.what}.${state.form === 'ship' ? '' : ' The body is the level\'s own (sourced); the vessel becoming it is the programme\'s picture (interpretive).'}`;
  if ($('sh-become').value !== state.form) $('sh-become').value = state.form;
}
function morphTo(id, ms = 1200) {
  if (!FORMS[id]) return Promise.resolve();
  formFrom = state.morph < 1 && formTo ? formTo : formPoints(state.form);
  formTo = formPoints(id);
  state.form = id; state.morph = 0;
  showForm();
  const start = performance.now();
  return new Promise(done => {
    const step = now => {
      const k = Math.min(1, (now - start) / ms), e = k * k * (3 - 2 * k);
      state.morph = e; setMorph(e);
      if (k < 1) requestAnimationFrame(step); else { state.morph = 1; showForm(); const q = new URLSearchParams(location.search); if (id === 'ship') q.delete('become'); else q.set('become', id); history.replaceState(null, '', `${location.pathname}?${q}`); done(); }
    };
    requestAnimationFrame(step);
  });
}
function rebuild() {
  if (wires) { ship.remove(wires); wires.geometry.dispose(); }
  const lines = hullLines(state.density, state.sketch);
  wires = new THREE.LineSegments(lineGeometry(lines), lineMaterial);
  state.lines = lines.length;
  ship.add(wires);
  const skin = { wire: 0, field: 1, silver: 2 }[state.skin];
  lineMaterial.uniforms.uSkin.value = skin;
  lineMaterial.uniforms.uSketch.value = state.sketch;
  lineMaterial.blending = skin === 0 && state.sketch > 0.5 ? THREE.NormalBlending : THREE.AdditiveBlending;
  showForm();
  $('sh-density-out').textContent = `${state.density} · ${state.lines} lines`;
  $('sh-sketch-out').textContent = state.sketch.toFixed(2);
  document.querySelectorAll('[data-skin]').forEach(b => b.classList.toggle('is-on', b.dataset.skin === state.skin));
  $('sh-skin-note').textContent = {
    wire: 'WIRE: the vessel as a flight sim starts it, lines only; turn up SKETCH for a pencil drawing.',
    field: 'FIELD: the wires are field lines. The hull breathes with the heartbeat, shocks run down the wires, a poke rings over it: the vessel is a field excitation holding its shape (interpretive).',
    silver: 'SILVER: polished, for Hawkwind\'s Silver Machine; the field lines faint over it.',
  }[state.skin];
  const q = new URLSearchParams(location.search);
  q.set('skin', state.skin); q.set('density', state.density); q.set('sketch', state.sketch);
  history.replaceState(null, '', `${location.pathname}?${q}`);
}

// ---------------------------------------------------------------- the horn: the poke made audible
let audio = null;
function horn() {
  try {
    audio ??= new AudioContext();
    const now = audio.currentTime, peak = state.client ? 0.08 : 0.2;
    for (const [at, f] of [[0, 523.25], [0.22, 659.25]]) {
      const o = audio.createOscillator(), g = audio.createGain(), lp = audio.createBiquadFilter();
      o.type = 'sawtooth'; o.frequency.value = f;
      lp.type = 'lowpass'; lp.frequency.value = 1800;
      g.gain.setValueAtTime(0, now + at);
      g.gain.linearRampToValueAtTime(peak, now + at + 0.025);       // a soft attack: never a startle
      g.gain.exponentialRampToValueAtTime(0.0008, now + at + 0.19);
      o.connect(lp).connect(g).connect(audio.destination);
      o.start(now + at); o.stop(now + at + 0.2);
    }
  } catch { /* no audio: the light still rings */ }
}
function poke(point) {
  state.pokes += 1;
  document.body.dataset.pokes = String(state.pokes);
  lineMaterial.uniforms.uPokeAt.value = clock.elapsedTime;
  lineMaterial.uniforms.uPokeP.value.copy(point ?? new THREE.Vector3(0, 0.6, 0.6));
  if (state.skin !== 'field') { state.skin = 'field'; rebuild(); }
  horn();
}
// a click on the hull strikes it there
const ray = new THREE.Raycaster();
canvas.addEventListener('dblclick', e => {
  const r = canvas.getBoundingClientRect();
  ray.setFromCamera(new THREE.Vector2(((e.clientX - r.left) / r.width) * 2 - 1, -((e.clientY - r.top) / r.height) * 2 + 1), camera);
  const hit = ray.intersectObject(hull, false)[0];
  if (hit) poke(ship.worldToLocal(hit.point.clone()));
});

// ---------------------------------------------------------------- the panel
document.querySelectorAll('[data-skin]').forEach(b => b.addEventListener('click', () => { state.skin = b.dataset.skin; rebuild(); }));
$('sh-density').addEventListener('input', e => { state.density = Number(e.target.value); rebuild(); });
$('sh-sketch').addEventListener('input', e => { state.sketch = Number(e.target.value); rebuild(); });
$('sh-poke').addEventListener('click', () => poke());
$('sh-client').addEventListener('change', e => { state.client = e.target.checked; });
$('sh-back').addEventListener('click', backToMachine);   // where the app was (home.js), not the start: it may be this ship
addEventListener('keydown', e => {
  if (e.key !== ' ' || e.target.closest('input')) return;
  e.preventDefault();
  if (state.view === 'cockpit') $('sh-horn').click(); else poke();
});

function resize() {
  renderer.setPixelRatio(Math.min(2, devicePixelRatio || 1));
  renderer.setSize(innerWidth, innerHeight, false);
  camera.aspect = innerWidth / innerHeight;
  camera.updateProjectionMatrix();
}
addEventListener('resize', resize);
resize();

const clock = new THREE.Clock();
function frame() {
  const t = clock.getElapsedTime();
  const beat = Math.pow(Math.max(0, Math.sin(t * Math.PI * 2 * 64 / 60)), 8);
  lineMaterial.uniforms.uTime.value = t;
  if (!state.shrinking) {
    lineMaterial.uniforms.uBeat.value = state.skin === 'field' ? beat : 0;
    ship.position.y = 0.05 * Math.sin(t * 0.6);
    controls.update();
  }
  if (!cp3?.running) renderer.render(scene, camera);   // aboard, the cockpit draws (cockpit3d.js)
  drawRadar(t);
  requestAnimationFrame(frame);
}

// ---------------------------------------------------------------- the cockpit (phase 3): inside always looks the same
// The canopy is the Soma Machine's own level view (clean, no panels) in a frame; the lever and the drums write its
// address, the horn pokes every screen on the screens' channel (screens.js), the canopy among them.
const cockpit = { floors: [], eras: [], level: 7, era: -1, loaded: false };
const screensChannel = 'BroadcastChannel' in globalThis ? new BroadcastChannel('soma-screens') : null;
const sendPoke = strength => screensChannel?.postMessage({ type: 'poke', strength, from: 'ship', mid: `ship-${Math.random().toString(36).slice(2)}` });
async function loadCockpit() {
  if (cockpit.loaded) return;
  const data = await import('./generated/app-data.js');
  const byId = new Map(data.levels.map(l => [l.id, l]));
  const model = data.models.find(m => m.id === 'universal-20-branch') ?? data.models[0];
  cockpit.floors = model.levels.map(e => byId.get(e.level)).filter(Boolean);
  cockpit.eras = data.eras;
  cockpit.level = Math.max(0, cockpit.floors.findIndex(l => l.id === 'human-vertebrate'));
  $('sh-level').max = String(cockpit.floors.length - 1);
  cockpit.loaded = true;
}
function canopyHash() {
  const l = cockpit.floors[cockpit.level];
  const era = cockpit.eras[cockpit.era];
  return `level=${l.id}&dim=4&ui=clean&layout=desktop${era ? `&era=${era.id}` : ''}`;
}
function showCockpit() {
  const l = cockpit.floors[cockpit.level];
  $('sh-level').value = String(cockpit.level);
  $('sh-level-name').textContent = `${cockpit.level + 1} · ${l.label.toUpperCase()}`;
  $('sh-level-scale').textContent = `${l.length_scale?.display ?? l.length_scale ?? ''}`.replace(/^\[object Object\]$/, '');
  const era = cockpit.eras[cockpit.era];
  $('sh-drum-band').innerHTML = era ? `${era.band.toUpperCase()}<small>the band</small>` : 'NOW<small>the band</small>';
  $('sh-drum-era').innerHTML = era ? `${era.label}<small>the era</small>` : '—<small>the era</small>';
  $('sh-drum-time').innerHTML = era ? `${era.time?.display ?? ''}<small>the date</small>` : 'TODAY<small>the date</small>';
  $('sh-where').textContent = `${l.label}${era ? `, ${era.label}` : ''}`;
  // the level's own clock (scale time, TTheory/ScaleTime.lean) and its field (TTheory/Reading.lean); at a neutron star,
  // the relativity that is real there (ScaleTime.pulsar)
  const field = [l.rank, l.form && l.form !== 'other' ? l.form : null].filter(Boolean).join(', ');
  $('sh-level-clock').innerHTML = `<b>ITS CLOCK</b> one tick ~ ${l.response_time} (about ${sayTime(l.response_time)})${field ? ` · <b>FIELD</b> ${field}` : ''}`
    + (l.id === 'compact-object' ? '<br><b>RELATIVITY</b> clocks at the surface run at about 0.81 of ours; light bent round the star shows three quarters of it' : '');
  const hash = canopyHash();
  if (FLAT) {
    const frame = $('sh-canopy');
    if (!frame.src) frame.src = `./index.html?tile=canopy#${hash}`;
    else if (frame.contentWindow && frame.contentWindow.location.hash.slice(1) !== hash) frame.contentWindow.location.hash = hash;
  } else start3d();
  state.view = 'cockpit';
  const q = new URLSearchParams(location.search);
  q.set('view', 'cockpit'); q.set('level', l.id);
  if (era) q.set('era', era.id); else q.delete('era');
  history.replaceState(null, '', `${location.pathname}?${q}`);
}
// the 3D cockpit (cockpit3d.js; the author, 3 Dec) is the cockpit; the flat one, the app's view in a frame under the
// console, stays as ?cockpit=flat
const FLAT = params.get('cockpit') === 'flat';
let cp3 = null;
function start3d() {
  cp3 ??= createCockpit3d({
    container: $('sh-cockpit'), floors: cockpit.floors, eras: cockpit.eras,
    getLevel: () => cockpit.level, setLevel: i => { cockpit.level = i; showCockpit(); },
    getEra: () => cockpit.era,
    stepEra: d => $(d < 0 ? 'sh-date-back' : d > 0 ? 'sh-date-on' : 'sh-date-off').click(),
    horn: () => $('sh-horn').click(), leave: () => $('sh-leave').click(), openApp: () => $('sh-app').click(),
    shipObject: ship,
  });
  document.body.classList.add('cockpit-3d');
  // the console is not drawn in 3D; its RADAR is, on its own (ISS-146)
  if ($('sh-radar-box').parentElement !== $('sh-cockpit')) $('sh-cockpit').append($('sh-radar-box'));
  if (!cp3.running) cp3.start(); else cp3.refresh();
}
async function enter() {
  await loadCockpit();
  // fly to the canopy, then aboard
  const from = camera.position.clone(), to = new THREE.Vector3(1.4, 1.1, 0.2), start = performance.now();
  await new Promise(done => {
    const step = now => {
      const k = Math.min(1, (now - start) / 900), e = k * k * (3 - 2 * k);
      camera.position.lerpVectors(from, to, e);
      camera.lookAt(0, 0.6, 0);
      if (k < 1) requestAnimationFrame(step); else done();
    };
    requestAnimationFrame(step);
  });
  document.body.classList.add('in-cockpit');
  // ONE WAY TO FLY (rule 12): boarded from the vessel, the cockpit is a room, AT REST; a flight is set off in JOURNEY
  const q = new URLSearchParams(location.search);
  q.set('rest', '1');
  history.replaceState(null, '', `${location.pathname}?${q}`);
  showCockpit();
}
function leave() {
  cp3?.stop();
  document.body.classList.remove('in-cockpit', 'cockpit-3d');
  state.view = 'dock';
  camera.position.set(5.2, 2.2, 4.6);
  controls.update();
  const q = new URLSearchParams(location.search);
  q.delete('view');
  history.replaceState(null, '', `${location.pathname}?${q}`);
}
$('sh-enter').addEventListener('click', enter);

// ---------------------------------------------------------------- the film's shrink (phase 4): seen from outside, the
// ship grows small and the world large (the dock's grid opens out a decade at a time), then you are aboard at the level
async function shrinkTo(levelId) {
  await loadCockpit();
  const target = Math.max(0, cockpit.floors.findIndex(l => l.id === levelId));
  const up = target > cockpit.level ? 1 : -1;        // a larger level grows the ship, a smaller one shrinks it
  const steps = Math.max(1, Math.abs(cockpit.level - target)), start = performance.now(), dur = 900 + 450 * Math.min(steps, 8);
  state.shrinking = true;
  const cam0 = camera.position.clone();
  morphTo(formFor(cockpit.floors[target].id), dur * 0.9);   // on the way it becomes the level's own body
  await new Promise(done => {
    const step = now => {
      const k = Math.min(1, (now - start) / dur), e = k * k * (3 - 2 * k);
      const s = Math.pow(10, up * 2.2 * e);           // the ship: about two hundred times smaller (or larger)
      ship.scale.setScalar(s);
      grid.scale.setScalar(Math.pow(10, -up * 1.6 * e));   // the world: its lines open out (or close in)
      grid.material.opacity = 0.35 * (1 - 0.6 * e);
      // the camera holds while the ship dwindles (as the film's does), then dives in after it
      const dive = e < 0.5 ? 1 : 1 + (Math.max(s, 0.03) - 1) * ((e - 0.5) * 2);
      camera.position.copy(cam0).multiplyScalar(up < 0 ? dive : 1);
      camera.lookAt(0, ship.position.y, 0);
      lineMaterial.uniforms.uBeat.value = 0.5 + 0.5 * Math.sin(now / 60);   // the field flickers as it changes size
      if (k < 1) requestAnimationFrame(step); else done();
    };
    requestAnimationFrame(step);
  });
  cockpit.level = target;
  document.body.classList.add('in-cockpit');
  showCockpit();
  ship.scale.setScalar(1); grid.scale.setScalar(1); grid.material.opacity = 0.35;
  state.shrinking = false;
}
$('sh-shrink').addEventListener('click', () => shrinkTo($('sh-shrink-to').value));
$('sh-become').addEventListener('change', e => morphTo(e.target.value));
loadCockpit().then(() => {
  const sel = $('sh-shrink-to');
  sel.innerHTML = cockpit.floors.map((l, i) => `<option value="${l.id}">${i + 1} · ${l.label}</option>`).reverse().join('');
  sel.value = 'cellular-synaptic';
  $('sh-become').innerHTML = `<option value="ship">${FORMS.ship.name}</option>`
    + cockpit.floors.map((l, i) => `<option value="${formFor(l.id)}">${i + 1} · ${l.label}: ${FORMS[formFor(l.id)].name.toLowerCase()}</option>`).reverse().join('')
    + `<option value="marble">THE LANDSCAPE: ${FORMS.marble.name.toLowerCase()}</option><option value="glider">THE LANDSCAPE: ${FORMS.glider.name.toLowerCase()} (flying over)</option>`;
  const b = params.get('become');
  if (b && FORMS[b] && b !== 'ship') { formFrom = formTo = formPoints(b); setMorph(1); state.form = b; }
  showForm();
});
$('sh-leave').addEventListener('click', leave);
$('sh-app').addEventListener('click', () => { location.href = `./index.html#${canopyHash().replace('&ui=clean&layout=desktop', '')}`; });
$('sh-level').addEventListener('input', e => { cockpit.level = Number(e.target.value); showCockpit(); });
$('sh-date-back').addEventListener('click', () => { cockpit.era = cockpit.era < 0 ? cockpit.eras.length - 1 : Math.max(0, cockpit.era - 1); showCockpit(); });
$('sh-date-on').addEventListener('click', () => { if (cockpit.era >= 0) cockpit.era = cockpit.era + 1 >= cockpit.eras.length ? -1 : cockpit.era + 1; showCockpit(); });
$('sh-date-off').addEventListener('click', () => { cockpit.era = -1; showCockpit(); });
$('sh-horn').addEventListener('click', () => { horn(); sendPoke(1); state.pokes += 1; document.body.dataset.pokes = String(state.pokes); });
$('sh-cockpit').addEventListener('wheel', e => {
  if (!e.target.closest('.sh-drums')) return;
  e.preventDefault();
  (e.deltaY > 0 ? $('sh-date-on') : $('sh-date-back')).click();
}, { passive: false });
addEventListener('keydown', e => {
  if (e.target.closest?.('input, select')) return;
  if (cp3?.running) return;   // aboard the 3D cockpit, its own keys (cockpit3d.js)
  if (e.key === 'Enter' && state.view === 'dock') enter();
  if (e.key === 'Escape' && state.view === 'cockpit') leave();
  if (state.view === 'cockpit' && (e.key === 'ArrowUp' || e.key === 'ArrowDown')) {
    e.preventDefault();
    cockpit.level = Math.max(0, Math.min(cockpit.floors.length - 1, cockpit.level + (e.key === 'ArrowUp' ? 1 : -1)));
    showCockpit();
  }
});

// ---------------------------------------------------------------- the radar (ISS-146): the body map as the ship sees it
// A sonar sweep over the body map's spots (kept in this browser by bodymap.html); a SOMABUOY on station is a bright
// contact. Pick one and APPROACH: the voyage flies there (an ILS approach) to launch or visit its buoy.
const radar = { sel: null, contacts: [] };
function radarContacts() {
  const read = k => { try { return JSON.parse(localStorage.getItem(k)) ?? []; } catch { return []; } };
  const spots = read('usm-bodymap-v1'), onStation = new Set(read('usm-somabuoys-v1').map(b => b.spot));
  return spots.map(s => ({ ...s, buoy: onStation.has(s.id) }));
}
function drawRadar(t) {
  const c = $('sh-radar');
  if (!c || state.view !== 'cockpit') return;
  const g = c.getContext('2d'), W = c.width, H = c.height, cx = W / 2, cy = H * 0.3;
  radar.contacts = radarContacts();
  if (cp3) $('sh-radar-box').hidden = !radar.contacts.length;   // in 3D, no scope without contacts
  g.fillStyle = '#020a06'; g.fillRect(0, 0, W, H);
  g.strokeStyle = 'rgba(86,240,162,.25)';
  for (let k = 1; k <= 4; k++) { g.beginPath(); g.arc(cx, cy, k * 52, 0, Math.PI * 2); g.stroke(); }
  // the body, faint: the voyage frame scaled to the scope (y up from the soles)
  const P = (x, y) => [W / 2 + x * 150, H - 12 - y * 150];
  g.strokeStyle = 'rgba(86,240,162,.35)';
  g.beginPath(); const [hx, hy] = P(0, 1.66); g.arc(hx, hy, 13, 0, Math.PI * 2); g.stroke();
  g.strokeRect(...P(-0.17, 1.5), 0.34 * 150, 0.62 * 150);
  for (const [x0, y0, x1, y1] of [[0.08, 0.88, 0.1, 0.02], [-0.08, 0.88, -0.1, 0.02], [0.17, 1.45, 0.28, 0.82], [-0.17, 1.45, -0.28, 0.82]]) { g.beginPath(); g.moveTo(...P(x0, y0)); g.lineTo(...P(x1, y1)); g.stroke(); }
  const sweep = (t * 1.2) % (Math.PI * 2);
  g.strokeStyle = 'rgba(86,240,162,.8)';
  g.beginPath(); g.moveTo(cx, cy); g.lineTo(cx + Math.cos(sweep) * 220, cy + Math.sin(sweep) * 220); g.stroke();
  for (const s of radar.contacts) {
    const [x, y] = P(s.x, s.y);
    const a = (Math.atan2(y - cy, x - cx) + Math.PI * 2) % (Math.PI * 2);
    const glow = Math.max(0.25, 1 - (((sweep - a) + Math.PI * 2) % (Math.PI * 2)) / 4);
    g.fillStyle = s.buoy ? `rgba(246,199,90,${glow})` : `rgba(86,240,162,${glow})`;
    g.beginPath(); g.arc(x, y, s.buoy ? 7 : 5, 0, Math.PI * 2); g.fill();
    if (radar.sel === s.id) { g.strokeStyle = '#ffffff'; g.beginPath(); g.arc(x, y, 11, 0, Math.PI * 2); g.stroke(); }
    s.px = x; s.py = y;
  }
  if (!radar.contacts.length) { g.fillStyle = 'rgba(86,240,162,.7)'; g.font = '18px Space Mono, monospace'; g.fillText('NO CONTACTS: THE BODY MAP', 18, H - 20); }
}
$('sh-radar').addEventListener('click', e => {
  const r = e.target.getBoundingClientRect(), k = e.target.width / r.width;
  const x = (e.clientX - r.left) * k, y = (e.clientY - r.top) * k;
  // the nearest contact; a buoy is drawn larger, so it wins a near tie with a spot beside it
  const hit = radar.contacts.reduce((best, s) => { const d = Math.hypot(s.px - x, s.py - y) - (s.buoy ? 3 : 0); return d < (best?.d ?? 24) ? { s, d } : best; }, null);
  radar.sel = hit?.s.id ?? null;
  $('sh-approach').disabled = !hit;
  $('sh-contact').textContent = hit ? `${regionAt(hit.s.x, hit.s.y).name.toLowerCase()}: ${sensationOf(hit.s.sensation).label.toLowerCase()}${hit.s.buoy ? ', buoy on station' : ''}` : 'no contact';
});
$('sh-approach').addEventListener('click', () => {
  const s = radar.contacts.find(x => x.id === radar.sel);
  if (s) location.href = voyageHref(s).replace('back=bodymap', 'back=ship');
});

if (['wire', 'field', 'silver'].includes(params.get('skin'))) state.skin = params.get('skin');
const d0 = Number(params.get('density')), k0 = Number(params.get('sketch'));
if (d0 >= 8 && d0 <= 96) state.density = d0;
if (k0 >= 0 && k0 <= 1) state.sketch = k0;
$('sh-density').value = state.density;
$('sh-sketch').value = state.sketch;
rebuild();
requestAnimationFrame(frame);
if (params.get('view') === 'cockpit') {
  loadCockpit().then(() => {
    const li = cockpit.floors.findIndex(l => l.id === params.get('level'));
    if (li >= 0) cockpit.level = li;
    cockpit.era = cockpit.eras.findIndex(x => x.id === params.get('era'));
    document.body.classList.add('in-cockpit');
    showCockpit();
  });
}
window.ship = { get state() { return { ...state }; }, get form() { return { id: state.form, morph: state.morph, name: FORMS[state.form].name, morphVisible: morphWires.visible, silverRods: silverForm.visible ? silverForm.children.length : 0 }; }, get cockpit() { return { level: cockpit.floors[cockpit.level]?.id, era: cockpit.eras[cockpit.era]?.id ?? null, floors: cockpit.floors.length, canopy: $('sh-canopy').src || cp3?.running ? canopyHash() : null, cockpit3d: cp3 ? { running: cp3.running, target: cp3.target, dome: cp3.domeOpen, plan: cp3.plan, gauge: cp3.gauge, phi: cp3.phi, efb: cp3.efbOpen, journey: cp3.journey, outside: cp3.outside, outsideTurn: cp3.outsideTurn, view: cp3.view, hud: cp3.hud, vessel: cp3.vessel, jump: cp3.jump, stereo: cp3.stereo, micro: cp3.micro, pose: cp3.pose, tour: cp3.tour, chamber: cp3.chamber, route: cp3.route, look: cp3.look, nowHolo: cp3.nowHolo, pixels: cp3.pixels, drawn: cp3.drawn } : null }; },
  get radar() { const c = $('sh-radar'), r = c.getBoundingClientRect(), k = r.width / c.width; return radar.contacts.map(s => ({ id: s.id, buoy: s.buoy, x: r.left + s.px * k, y: r.top + s.py * k })); },
  poke, enter, leave, cycleWorlds: () => cp3?.cycleNow?.(), set skin(s) { state.skin = s; rebuild(); }, set density(d) { state.density = d; rebuild(); }, set sketch(k) { state.sketch = k; rebuild(); } };
