// system.js: THE WORLDS, the system (system.html; ISS-148): the made-up star T-0 and every made-up body on its orbit
// (registry/worlds.yaml: ParentBody and the orbit in SpaceEngine's words), moved by Kepler's equation (orbits.js). The
// periods obey Kepler's third law (shown, and checked); the comet's tail points away from the star and grows inside
// about 3 AU. Sizes are not to scale, nor is the moon's distance from its planet. Each label opens its body.
// Abstract by rule: no real system. URL: system.html[?year=Y][&speed=log10(years a second)][&quality=low]

import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { worlds } from './generated/app-data.js';
import { position, outline, keplerPeriod, GM_EARTH, AU, YEAR } from './orbits.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const LOW = params.get('quality') === 'low';
const star = worlds.find(w => w.kind === 'Star');
const byName = Object.fromEntries(worlds.map(w => [w.name, w]));
const bodies = worlds.filter(w => w.orbit && w.ParentBody);
const U = 10;                       // scene units per AU
const MOON_STRETCH = 60;            // the moon's orbit drawn 60 times wider, to be seen
const PAGE = { Moon: 'moon.html', Planet: 'planet.html', Asteroid: 'small.html', Comet: 'small.html' };
const LOOK = { t1: [0.6, 0.6, 0.6], t2: [0.3, 0.6, 1.0], t3: [0.85, 0.72, 0.55], t4: [0.55, 0.52, 0.48], t5: [0.75, 0.9, 1.0] };
const SIZE = { Moon: 0.12, Planet: 0.32, Asteroid: 0.12, Comet: 0.1 };
const toScene = ([x, y, z], s = U) => new THREE.Vector3(x * s, z * s, -y * s);   // the ecliptic's pole is up

const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
renderer.setPixelRatio(LOW ? 1 : Math.min(2, devicePixelRatio));
renderer.setSize(innerWidth, innerHeight);
$('sy-view').appendChild(renderer.domElement);
const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(40, innerWidth / innerHeight, 0.05, 20000);
const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;
addEventListener('resize', () => { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); renderer.setSize(innerWidth, innerHeight); });
{
  const n = 3000, pos = new Float32Array(n * 3);
  for (let i = 0; i < n; i++) { const v = new THREE.Vector3().randomDirection().multiplyScalar(9000); pos.set([v.x, v.y, v.z], i * 3); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  scene.add(new THREE.Points(g, new THREE.PointsMaterial({ color: 0xbfd4ff, size: 1.2, sizeAttenuation: false })));
}

// the star: its colour from its temperature (a blackbody's, roughly), a glow round it
function starColour(T) {
  const t = T / 100;
  const r = t <= 66 ? 255 : 329.7 * (t - 60) ** -0.1332;
  const g = t <= 66 ? 99.47 * Math.log(t) - 161.1 : 288.1 * (t - 60) ** -0.0755;
  const b = t >= 66 ? 255 : t <= 19 ? 0 : 138.5 * Math.log(t - 10) - 305.0;
  return new THREE.Color(...[r, g, b].map(x => Math.max(0, Math.min(255, x)) / 255));
}
const sc = starColour(star.Teff);
scene.add(new THREE.Mesh(new THREE.SphereGeometry(0.9, 48, 24), new THREE.MeshBasicMaterial({ color: sc })));
{
  const cv = document.createElement('canvas'); cv.width = cv.height = 128;
  const x = cv.getContext('2d'), gr = x.createRadialGradient(64, 64, 0, 64, 64, 64);
  gr.addColorStop(0, 'rgba(255,255,255,1)'); gr.addColorStop(0.2, `rgba(${sc.r * 255 | 0},${sc.g * 255 | 0},${sc.b * 255 | 0},.5)`); gr.addColorStop(1, 'rgba(0,0,0,0)');
  x.fillStyle = gr; x.fillRect(0, 0, 128, 128);
  const glow = new THREE.Sprite(new THREE.SpriteMaterial({ map: new THREE.CanvasTexture(cv), blending: THREE.AdditiveBlending, depthWrite: false }));
  glow.scale.setScalar(7); scene.add(glow);
}
scene.add(new THREE.PointLight(0xffffff, 3, 0, 0));
scene.add(new THREE.AmbientLight(0xffffff, 0.08));

// the bodies, their orbits, their labels
const items = bodies.map(w => {
  const parent = byName[w.ParentBody];
  const isMoon = parent && parent.kind !== 'Star';
  const col = new THREE.Color(...(LOOK[w.id] ?? [0.8, 0.8, 0.8]));
  const mesh = new THREE.Mesh(new THREE.SphereGeometry(SIZE[w.kind] ?? 0.15, 24, 12), new THREE.MeshStandardMaterial({ color: col, roughness: 0.9 }));
  scene.add(mesh);
  const pts = outline(w.orbit, LOW ? 128 : 256).map(p => toScene(p, isMoon ? U * MOON_STRETCH : U));
  const line = new THREE.LineLoop(new THREE.BufferGeometry().setFromPoints(pts), new THREE.LineBasicMaterial({ color: col, transparent: true, opacity: 0.35 }));
  scene.add(line);
  const label = document.createElement('a');
  label.href = `./${PAGE[w.kind] ?? 'planet.html'}?world=${w.id}`;
  label.textContent = `${w.name} · ${w.kind.toUpperCase()}`;
  if (isMoon) label.style.marginTop = '14px';   // below its planet's name
  $('sy-labels').appendChild(label);
  let tail = null;
  if (w.kind === 'Comet') {
    tail = new THREE.Line(new THREE.BufferGeometry().setFromPoints([new THREE.Vector3(), new THREE.Vector3()]),
      new THREE.LineBasicMaterial({ color: 0x9fd0ff, transparent: true, opacity: 0.8 }));
    scene.add(tail);
  }
  return { w, parent, isMoon, mesh, line, label, tail, r: 0 };
});

// Kepler's third law, each orbit against its parent's mass
const kepler = bodies.map(w => {
  const parent = byName[w.ParentBody];
  const P = parent.kind === 'Star'
    ? keplerPeriod(w.orbit.SemiMajorAxis, parent.MassSol)
    : 2 * Math.PI * Math.sqrt((w.orbit.SemiMajorAxis * AU) ** 3 / (GM_EARTH * (parent.mass_earth + (w.mass_earth ?? 0)))) / YEAR;
  return { id: w.id, ratio: w.orbit.Period / P };
});
const worst = Math.max(...kepler.map(k => Math.abs(k.ratio - 1)));

const state = { year: Number(params.get('year') ?? 0), run: true, speed: Number(params.get('speed') ?? -0.6) };
function frame(dt) {
  if (state.run) state.year += dt * 10 ** state.speed;
  const at = {};
  for (const it of items) {
    const p = position(it.w.orbit, state.year);
    it.r = Math.hypot(...p);
    const local = toScene(p, it.isMoon ? U * MOON_STRETCH : U);
    if (it.isMoon) { const host = items.find(h => h.w.name === it.w.ParentBody); local.add(host.mesh.position); }
    it.mesh.position.copy(local);
    if (it.isMoon) it.line.position.copy(local.clone().sub(toScene(p, U * MOON_STRETCH)));
    at[it.w.id] = it.r;
    if (it.tail) {
      const C = it.w.comet ?? {}, onset = C.activityOnset_AU ?? 3;
      const act = THREE.MathUtils.smoothstep(onset + 0.5 - it.r, 0, 1) / (it.r * it.r);
      const away = it.mesh.position.clone().normalize().multiplyScalar(Math.min(3, act) * 12);
      it.tail.geometry.setFromPoints([it.mesh.position, it.mesh.position.clone().add(away)]);
      it.act = act;
    }
  }
  for (const it of items) {
    const v = it.mesh.position.clone().project(camera);
    const hide = v.z > 1;
    it.label.style.display = hide ? 'none' : '';
    it.label.style.left = `${(v.x + 1) / 2 * innerWidth}px`; it.label.style.top = `${(1 - v.y) / 2 * innerHeight}px`;
  }
  const rows = items.map(it => `${it.w.name} ${it.w.kind.toUpperCase().padEnd(8)} a ${String(it.w.orbit.SemiMajorAxis).padStart(5)} AU · e ${(it.w.orbit.Eccentricity ?? 0).toFixed(2)} · P ${String(it.w.orbit.Period).padStart(6)} y · NOW ${it.isMoon ? (it.r * AU / 1e9).toFixed(2) + ' Gm' : it.r.toFixed(2) + ' AU'}`);
  $('sy-hud').textContent = `${star.name} · ${star.class} · ${star.Teff} K · ${star.MassSol} M☉ · ${star.Luminosity} L☉\nYEAR ${state.year.toFixed(2)}\n${rows.join('\n')}\nKEPLER'S THIRD LAW: ALL WITHIN ${(worst * 100).toFixed(1)}%`;
  state.at = at;
}

function fit(au) { camera.position.set(0, au * U * 0.9, au * U * 1.5); controls.target.set(0, 0, 0); }
$('sy-name').textContent = star.name;
$('sy-sub').textContent = `A made-up ${star.class} star and its made-up bodies on their orbits (registry/worlds.yaml, SpaceEngine's words), moved by Kepler's equation: no real system. ${star.note}`;
$('sy-note').textContent = `Each body keeps its own year: the inner ones quick, the giant slow, the comet's long ellipse bringing it close once in ${byName['T-5']?.orbit.Period ?? 76} years, when its tail (blue) grows and points away from the star. Sizes are not to scale; nor is the moon's distance (${MOON_STRETCH} times wider). Click a name to go there.`;
const speedLabel = () => { $('sy-speed-v').textContent = `${(10 ** state.speed).toFixed(2)}`; };
$('sy-speed').value = state.speed; speedLabel();
$('sy-speed').oninput = e => { state.speed = Number(e.target.value); speedLabel(); };
$('sy-run').onclick = () => { state.run = !state.run; $('sy-run').classList.toggle('off', !state.run); };
$('sy-inner').onclick = () => { fit(4); $('sy-inner').classList.remove('off'); $('sy-outer').classList.add('off'); };
$('sy-outer').onclick = () => { fit(26); $('sy-outer').classList.remove('off'); $('sy-inner').classList.add('off'); };
fit(params.get('fit') === 'outer' ? 26 : 4);

const clock = new THREE.Clock();
renderer.setAnimationLoop(() => {
  frame(Math.min(0.05, clock.getDelta()));
  controls.update();
  renderer.render(scene, camera);
});
window.system = {
  get year() { return state.year; }, set year(y) { state.year = y; }, set run(on) { state.run = on; },
  get hud() { return $('sy-hud').textContent; }, kepler, get at() { return state.at; },
  comet: () => items.find(it => it.w.kind === 'Comet')?.act ?? 0,
  orbits: bodies.map(w => ({ id: w.id, q: w.orbit.SemiMajorAxis * (1 - (w.orbit.Eccentricity ?? 0)), Q: w.orbit.SemiMajorAxis * (1 + (w.orbit.Eccentricity ?? 0)) })),
};
