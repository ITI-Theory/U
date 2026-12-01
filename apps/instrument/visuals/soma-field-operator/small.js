// small.js: THE WORLDS, the small bodies (small.html; ISS-148): a made-up asteroid (T-4) and a comet (T-5) from their
// specs in registry/worlds.yaml. The body is built on the CPU: an ellipsoid of the spec's axes, lumps from noise, and
// craters in octaves (a bowl and a raised rim, each octave half the size); it tumbles (its spin axis wobbling round its
// angular momentum, as small bodies often do). Its escape velocity follows from its size and density. The comet's
// nucleus is the same, darker, with a few icy patches; along its orbit (Kepler, orbits.js) it wakes inside about 3 AU:
// the coma, the ion tail straight away from the star, the dust tail curving behind the orbit, all growing as 1/r².
// Abstract by rule: no real body. URL: small.html?world=t4|t5[&phase=0..1][&seed=N][&quality=low][&view=nucleus|tails]

import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { mergeVertices } from 'three/examples/jsm/utils/BufferGeometryUtils.js';
import { worlds } from './generated/app-data.js';
import { inPlane, visViva, keplerPeriod } from './orbits.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const world = worlds.find(w => w.id === (params.get('world') ?? 't4')) ?? worlds.find(w => w.kind === 'Asteroid');
const star = worlds.find(w => w.kind === 'Star') ?? { MassSol: 1, name: 'the star' };
const S = world.surface;
const COMET = world.kind === 'Comet';
const LOW = params.get('quality') === 'low';
const TIME = 1800;   // seconds of the body's time per second of ours (its spin)
let seed = Number(params.get('seed') ?? S.Randomize);

// noise and a seeded generator
function rng(s) { return () => { s |= 0; s = (s + 0x6D2B79F5) | 0; let t = Math.imul(s ^ (s >>> 15), 1 | s); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }
function noise3(s) {
  const h = (x, y, z) => { let n = Math.imul(x, 374761393) ^ Math.imul(y, 668265263) ^ Math.imul(z, 1274126177) ^ Math.imul(s, 144665); n = Math.imul(n ^ (n >>> 13), 1274126177); return ((n ^ (n >>> 16)) >>> 0) / 4294967296; };
  const f = t => t * t * (3 - 2 * t);
  const v = (x, y, z) => {
    const X = Math.floor(x), Y = Math.floor(y), Z = Math.floor(z), u = f(x - X), w = f(y - Y), q = f(z - Z);
    const L = (a, b, t) => a + (b - a) * t;
    return L(L(L(h(X, Y, Z), h(X + 1, Y, Z), u), L(h(X, Y + 1, Z), h(X + 1, Y + 1, Z), u), w),
      L(L(h(X, Y, Z + 1), h(X + 1, Y, Z + 1), u), L(h(X, Y + 1, Z + 1), h(X + 1, Y + 1, Z + 1), u), w), q);
  };
  return (x, y, z, oct = 5) => { let s2 = 0, a = 0.5; for (let i = 0; i < oct; i++) { s2 += a * v(x, y, z); x = x * 2.03 + 1.7; y = y * 2.03 + 9.2; z = z * 2.03 + 3.1; a *= 0.5; } return s2; };
}

// the body: an ellipsoid, lumps, craters in octaves
function buildBody(seedN) {
  const fbm = noise3(seedN), rand = rng(seedN);
  const [ax, ay, az] = world.shape ?? [1, 1, 1];
  const craters = [];
  for (let o = 0; o < (S.craterOctaves ?? 4); o++) {
    const n = Math.round((S.craterDensity ?? 0.5) * 8 * 4 ** o), R = 0.42 / 2 ** o;
    for (let k = 0; k < n; k++) {
      const c = new THREE.Vector3(rand() * 2 - 1, rand() * 2 - 1, rand() * 2 - 1).normalize();
      craters.push({ c, R: R * (0.6 + 0.8 * rand()), fresh: rand() < 0.08 });
    }
  }
  const g = mergeVertices(new THREE.IcosahedronGeometry(1, LOW ? 48 : 96).deleteAttribute('normal').deleteAttribute('uv'));
  const pos = g.attributes.position, col = new Float32Array(pos.count * 3);
  const lo = new THREE.Color(...S.colorLowland).convertSRGBToLinear(), up = new THREE.Color(...S.colorUpland).convertSRGBToLinear();
  const ice = new THREE.Color(...(S.colorIce ?? S.colorUpland)).convertSRGBToLinear();
  const p = new THREE.Vector3(), c = new THREE.Color();
  for (let i = 0; i < pos.count; i++) {
    p.fromBufferAttribute(pos, i).normalize();
    const s = 1 / Math.sqrt((p.x / ax) ** 2 + (p.y / ay) ** 2 + (p.z / az) ** 2);
    let h = (S.lumpMagn ?? 0.2) * (fbm(p.x * S.mainFreq + 5, p.y * S.mainFreq, p.z * S.mainFreq, 4) - 0.5) * 2;
    let floor = 0, bright = 0;
    for (const k of craters) {
      const d = p.distanceTo(k.c);
      if (d > k.R * 1.8) continue;
      const x = d / k.R, depth = 0.22 * k.R * (S.craterMagn ?? 1), rim = 0.15;
      h += depth * (x < 1 ? x * x - 1 + rim : rim * Math.exp(-(((x - 1) / 0.3) ** 2)));
      if (x < 1) { floor = Math.max(floor, 1 - x); if (k.fresh) bright = Math.max(bright, 1 - x); }
    }
    pos.setXYZ(i, p.x * s * (1 + h), p.y * s * (1 + h), p.z * s * (1 + h));
    const t = fbm(p.x * 4, p.y * 4 + 3, p.z * 4, 3);
    c.copy(lo).lerp(up, THREE.MathUtils.smoothstep(t, 0.35, 0.65)).multiplyScalar(1 - 0.45 * floor).lerp(up, bright * 0.6);
    if (COMET) c.lerp(ice, THREE.MathUtils.smoothstep(fbm(p.x * 6 + 11, p.y * 6, p.z * 6, 3), 0.62, 0.7) * 0.9);
    col.set([c.r, c.g, c.b], i * 3);
  }
  g.setAttribute('color', new THREE.BufferAttribute(col, 3));
  g.computeVertexNormals();
  return g;
}

const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
renderer.setPixelRatio(LOW ? 1 : Math.min(2, devicePixelRatio));
renderer.setSize(innerWidth, innerHeight);
renderer.outputColorSpace = THREE.SRGBColorSpace;
$('sm-view').appendChild(renderer.domElement);
const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(36, innerWidth / innerHeight, 0.01, 8000);
const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true; controls.minDistance = 1.6;
addEventListener('resize', () => { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); renderer.setSize(innerWidth, innerHeight); });
{
  const n = 3000, pos = new Float32Array(n * 3);
  for (let i = 0; i < n; i++) { const v = new THREE.Vector3().randomDirection().multiplyScalar(3500); pos.set([v.x, v.y, v.z], i * 3); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  scene.add(new THREE.Points(g, new THREE.PointsMaterial({ color: 0xbfd4ff, size: 1.3, sizeAttenuation: false })));
}

// the star's light: from the left for the comet (its tails to the right), from the spec's azimuth for the asteroid
const az = (world.sun?.azimuth ?? 60) * Math.PI / 180, el = (world.sun?.elevation ?? 0) * Math.PI / 180;
const SUN = COMET ? new THREE.Vector3(-1, 0.05, 0.25).normalize() : new THREE.Vector3(Math.cos(el) * Math.sin(az), Math.sin(el), Math.cos(el) * Math.cos(az));
const light = new THREE.DirectionalLight(0xfff4e6, 3.2); light.position.copy(SUN); scene.add(light);
scene.add(new THREE.AmbientLight(0x404858, 0.08));

const frameL = new THREE.Group(); scene.add(frameL);           // the angular momentum's frame (fixed)
const body = new THREE.Mesh(buildBody(seed), new THREE.MeshStandardMaterial({ vertexColors: true, roughness: 1, metalness: 0 }));
frameL.add(body);

// the comet's coma and tails
let coma = null, ion = null, dust = null;
const NP = LOW ? 1500 : 4000;
const rnd = rng(77);
const seeds = Array.from({ length: NP }, () => [rnd(), rnd(), rnd(), rnd()]);
function glowTexture(rgb) {
  const cv = document.createElement('canvas'); cv.width = cv.height = 128;
  const x = cv.getContext('2d'), gr = x.createRadialGradient(64, 64, 0, 64, 64, 64);
  gr.addColorStop(0, `rgba(${rgb},1)`); gr.addColorStop(0.25, `rgba(${rgb},.45)`); gr.addColorStop(1, `rgba(${rgb},0)`);
  x.fillStyle = gr; x.fillRect(0, 0, 128, 128);
  return new THREE.CanvasTexture(cv);
}
function cloud(rgb, size) {
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.BufferAttribute(new Float32Array(NP * 3), 3));
  g.setAttribute('color', new THREE.BufferAttribute(new Float32Array(NP * 3), 3));
  const pts = new THREE.Points(g, new THREE.PointsMaterial({ size, map: glowTexture(rgb), vertexColors: true, transparent: true,
    depthWrite: false, blending: THREE.AdditiveBlending }));
  pts.frustumCulled = false; scene.add(pts); return pts;
}
if (COMET) {
  coma = new THREE.Sprite(new THREE.SpriteMaterial({ map: glowTexture('190,255,215'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending }));
  scene.add(coma);
  ion = cloud('255,255,255', 1.6);
  dust = cloud('255,255,255', 3.0);
}

// the state: the orbit's phase (comet), the spin, the clock
const state = { phase: Number(params.get('phase') ?? 0), go: false, spin: true, t: 0, view: params.get('view') ?? (COMET ? 'tails' : 'nucleus') };
const C = world.comet ?? {};
function orbitNow() {
  const o = world.orbit, s = inPlane(o, state.phase * o.Period);
  const e = o.Eccentricity ?? 0;
  const v = new THREE.Vector2(-Math.sin(s.nu), e + Math.cos(s.nu)).normalize();             // the velocity in the plane
  const rot = new THREE.Vector2(v.x, v.y).rotateAround(new THREE.Vector2(), -s.nu);          // with the star along -x
  const onset = C.activityOnset_AU ?? 3;
  const act = THREE.MathUtils.smoothstep(onset + 0.5 - s.r, 0, 1) / (s.r * s.r);             // grows as 1/r² inside the onset
  return { r: s.r, act, vel: new THREE.Vector3(rot.x, rot.y, 0).normalize(), speed: visViva(s.r, o.SemiMajorAxis, star.MassSol ?? 1) };
}
function setView(v) {
  state.view = v;
  $('sm-view-n').classList.toggle('off', v !== 'nucleus'); $('sm-view-t').classList.toggle('off', v !== 'tails');
  if (v === 'tails') { camera.position.set(30, 22, 95); controls.target.set(32, 0, 0); }
  else { camera.position.set(0.6, 1.2, 4.6); controls.target.set(0, 0, 0); }
}
const escape = world.radius_km * 1000 * Math.sqrt(8 * Math.PI * 6.674e-11 * (world.density ?? 2) * 1000 / 3);   // m/s, a sphere of the mean radius

function frame(dt) {
  state.t += dt;
  const hours = state.t * TIME / 3600;
  const tb = world.tumble ?? { angle: 0, period: 1e9 };
  if (state.spin) {
    body.quaternion.setFromAxisAngle(new THREE.Vector3(0, 1, 0), 2 * Math.PI * hours / tb.period)
      .multiply(new THREE.Quaternion().setFromAxisAngle(new THREE.Vector3(1, 0, 0), -Math.PI / 2 + tb.angle * Math.PI / 180))
      .multiply(new THREE.Quaternion().setFromAxisAngle(new THREE.Vector3(0, 0, 1), 2 * Math.PI * hours / world.RotationPeriod));
  }
  const [ax, ay, az] = (world.shape ?? [1, 1, 1]).map(x => 2 * x * world.radius_km);
  const lines = [`${world.kind.toUpperCase()} · ${world.class.toUpperCase()}-CLASS`, `${ax.toFixed(1)} × ${ay.toFixed(1)} × ${az.toFixed(1)} km`,
    `ESCAPE VELOCITY ${escape.toFixed(1)} m/s${escape < 25 ? ' (A THROWN BALL LEAVES IT)' : ''}`,
    `DAY ${world.RotationPeriod} h${world.tumble ? ` · TUMBLING (${tb.angle}° WOBBLE, ${tb.period} h)` : ''} · TIME ×${TIME}`];
  if (COMET) {
    if (state.go) { state.phase = (state.phase + dt / 40) % 1; $('sm-orbit').value = state.phase; }
    const o = orbitNow(), rel = Math.min(3, o.act);
    const ionL = (C.ionTail_Mkm ?? 60) * o.act, dustL = (C.dustTail_Mkm ?? 15) * o.act;
    const Li = 110 * Math.min(1.6, Math.sqrt(rel)), Ld = 55 * Math.min(1.6, Math.sqrt(rel));
    coma.scale.setScalar(2 + 26 * Math.sqrt(rel)); coma.material.opacity = Math.min(1, rel * 1.4);
    const anti = SUN.clone().negate(), back = o.vel.clone().negate();
    const ip = ion.geometry.attributes.position, ic = ion.geometry.attributes.color, dp = dust.geometry.attributes.position, dc = dust.geometry.attributes.color;
    for (let i = 0; i < NP; i++) {
      const [a, b, c2, d] = seeds[i];
      // the ion tail: straight away from the star, in streamers, flowing out
      const u = (a + state.t * 0.12) % 1, x = u * Li, ang = b * 6.283, w = 0.4 + x * 0.035 * (0.3 + c2);
      ip.setXYZ(i, anti.x * x, anti.y * x + Math.sin(ang) * w, anti.z * x + Math.cos(ang) * w);
      const fi = (1 - u) * Math.min(1, rel) * 0.8; ic.setXYZ(i, 0.45 * fi, 0.65 * fi, 1.0 * fi);
      // the dust tail: each grain pushed from the star by light (β), left behind the orbit: a curved fan
      const age = (c2 + state.t * 0.05) % 1, beta = 0.2 + 0.8 * d;
      const along = Ld * beta * age * age * 1.6, lag = Ld * age * (1.15 - beta) * 0.4, spread = 0.3 + age * 2 * (b - 0.5);
      dp.setXYZ(i, anti.x * along + back.x * lag, anti.y * along + back.y * lag + spread * 0.3, anti.z * along + spread);
      const fd = (1 - age * 0.85) * Math.min(1, rel) * 0.6; dc.setXYZ(i, 1.0 * fd, 0.86 * fd, 0.62 * fd);
    }
    ip.needsUpdate = ic.needsUpdate = dp.needsUpdate = dc.needsUpdate = true;
    const q = world.orbit.SemiMajorAxis * (1 - world.orbit.Eccentricity), Q = world.orbit.SemiMajorAxis * (1 + world.orbit.Eccentricity);
    lines.push(`FROM ${star.name} ${o.r.toFixed(2)} AU · ${o.act > 0.02 ? 'ACTIVE (THE ICE SUBLIMES)' : 'DORMANT'}`,
      `SPEED ${o.speed.toFixed(1)} km/s (VIS-VIVA)`,
      `ION TAIL ~${ionL.toFixed(1)} Mkm · DUST TAIL ~${dustL.toFixed(1)} Mkm`,
      `PERIHELION ${q.toFixed(2)} AU · APHELION ${Q.toFixed(1)} AU · YEAR ${world.orbit.Period} y`);
    state.now = { ...o, ionL, dustL };
  } else {
    lines.push(`ORBIT ${world.orbit.SemiMajorAxis} AU round ${star.name} · YEAR ${world.orbit.Period} y`);
  }
  $('sm-hud').textContent = lines.join('\n');
}

$('sm-name').textContent = `${world.name}${seed !== S.Randomize ? `, seed ${seed}` : ''}`;
$('sm-sub').textContent = `A made-up ${world.kind.toLowerCase()} (SpaceEngine's words: ${world.kind}, ${world.class}), generated from its spec (registry/worlds.yaml): no real body. ${world.note}`;
$(`sm-w-${world.id}`)?.classList.add('on');
$('sm-note').textContent = COMET
  ? `ALONG ITS ORBIT moves the comet round its ellipse (Kepler): far out it is a dark, dormant nucleus; inside about ${C.activityOnset_AU ?? 3} AU its ice sublimes, and the coma and the tails grow as 1/r². The ion tail (blue) points straight away from the star, blown by the solar wind; the dust tail (yellow) curves behind the orbit, the grains pushed by light. The coma and the tails are not to scale: millions of km against a nucleus of a few.`
  : 'A rubble pile: lumps, craters in octaves (each a bowl with a rim), and a spin that tumbles, its axis wobbling. So small that a ball thrown at walking-pace speeds would leave it. Drag to look round.';
if (!COMET) { for (const id of ['sm-orbit-l', 'sm-go', 'sm-view-n', 'sm-view-t']) $(id).style.display = 'none'; }
$('sm-orbit').value = state.phase;
$('sm-orbit').oninput = e => { state.phase = Number(e.target.value); state.go = false; $('sm-go').classList.add('off'); };
$('sm-go').onclick = () => { state.go = !state.go; $('sm-go').classList.toggle('off', !state.go); };
$('sm-view-n').onclick = () => setView('nucleus');
$('sm-view-t').onclick = () => setView('tails');
$('sm-spin').onclick = () => { state.spin = !state.spin; $('sm-spin').classList.toggle('off', !state.spin); };
$('sm-seed').onclick = () => {
  seed = Math.floor(Math.random() * 100000);
  body.geometry.dispose(); body.geometry = buildBody(seed);
  $('sm-name').textContent = `${world.name}, seed ${seed}`;
  const u = new URL(location.href); u.searchParams.set('seed', seed); history.replaceState(null, '', u);
};
setView(state.view);

const clock = new THREE.Clock();
renderer.setAnimationLoop(() => {
  frame(Math.min(0.05, clock.getDelta()));
  controls.update();
  renderer.render(scene, camera);
});
window.small = {
  world: world.id, kind: world.kind, get hud() { return $('sm-hud').textContent; }, escape,
  set phase(f) { state.phase = f; }, get now() { return state.now; }, setView,
  kepler: () => keplerPeriod(world.orbit.SemiMajorAxis, star.MassSol ?? 1) / world.orbit.Period,
};
