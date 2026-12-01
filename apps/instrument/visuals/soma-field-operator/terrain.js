// terrain.js: THE TERRAIN (terrain.html; ISS-127, the chats' wireframe-terrain, 20261027_221653: "3D wireframe of
// valleys and hills with geological features ... military sci-fi"; the author, 1 Dec: flight-path boxes as in a flight
// sim and real HUDs, thermals as gliders see them, "would match my thermals"). The Tectonic Arena Sardona from the
// Copernicus DEM (scripts/terrain-prep.py), drawn in lines:
//   THRUST    the Glarus thrust, older rock on younger: where the terrain cuts a plane through the Tschingelhörner,
//             dipping gently north (approximate, illustrative)
//   THERMALS  where thermals tend to start on a sunny afternoon (sun-facing slopes, high up), as rings up the column
//             (as gliding sims mark them for learners), leaning with the wind, a cumulus at the cloud base
//   WINDS     the slope winds: up the sunlit slopes by day (anabatic), down them by night (katabatic)
//   PATHWAY   the route as magenta boxes, as Garmin's synthetic vision draws a flight plan ("highway in the sky");
//             FLY flies it, the next four boxes lit
// The physics named is textbook; the places and strengths are illustrative, never a forecast.

import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';

const $ = id => document.getElementById(id);

async function main() {
const U = 100; // metres per scene unit
const meta = await fetch('./terrain/sardona.json').then(r => r.json());
const H = new Uint16Array(await fetch('./terrain/sardona.bin').then(r => r.arrayBuffer()));
const C = meta.cols, R = meta.rows, DX = meta.width_m / (C - 1), DY = meta.height_m / (R - 1);
const hAt = (c, r) => H[Math.max(0, Math.min(R - 1, r)) * C + Math.max(0, Math.min(C - 1, c))];
// height in metres at (x east, y south) metres from the north-west corner
function heightAt(x, y) {
  const c = Math.max(0, Math.min(C - 1.001, x / DX)), r = Math.max(0, Math.min(R - 1.001, y / DY));
  const c0 = Math.floor(c), r0 = Math.floor(r), fc = c - c0, fr = r - r0;
  return hAt(c0, r0) * (1 - fc) * (1 - fr) + hAt(c0 + 1, r0) * fc * (1 - fr) + hAt(c0, r0 + 1) * (1 - fc) * fr + hAt(c0 + 1, r0 + 1) * fc * fr;
}
const grad = (x, y) => [(heightAt(x + DX, y) - heightAt(x - DX, y)) / (2 * DX), (heightAt(x, y + DY) - heightAt(x, y - DY)) / (2 * DY)];
// the relief, readable (the author's UAT, 1 Dec: "i cant make out the relief ... contour lines, relief shading ... as
// sliders on screen"): SHADE lights the surface from the north-west as maps are, CONTOURS every 50 to 500 m (each fifth
// brighter), GRID the wire's brightness. In the address: shade, contour, grid.
const qs = new URLSearchParams(location.search);
const num = (k, d, lo, hi) => { const v = Number(qs.get(k)); return qs.has(k) && Number.isFinite(v) ? Math.max(lo, Math.min(hi, v)) : d; };
const CONTOURS = [0, 50, 100, 250, 500];
const state = { step: 2, exag: 1, day: true, thermals: true, winds: true, thrust: true, path: true, all: false, flying: false,
  shade: num('shade', 0.7, 0, 1), contour: CONTOURS.includes(num('contour', 100, 0, 500)) ? num('contour', 100, 0, 500) : 100, grid: num('grid', 0.45, 0, 1) };
// the map's light, not the sun's: from the north-west, low (x east, z south), as maps shade, so valleys never read as
// ridges; the real sun (SSW, below) drives the thermals
const MAPLIGHT = new THREE.Vector3(-1, 1, -1).normalize(); // 35° up
const toScene = (x, y, h) => new THREE.Vector3((x - meta.width_m / 2) / U, (h - meta.min) / U * state.exag, (y - meta.height_m / 2) / U);

// the scene
const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
renderer.setPixelRatio(Math.min(2, devicePixelRatio));
renderer.setSize(innerWidth, innerHeight);
$('tr-view').appendChild(renderer.domElement);
const scene = new THREE.Scene();
scene.fog = new THREE.FogExp2(0x000000, 0.0045);
const camera = new THREE.PerspectiveCamera(50, innerWidth / innerHeight, 0.5, 2000);
camera.position.set(25, 95, 125);
const controls = new OrbitControls(camera, renderer.domElement);
controls.target.set(8, 8, -12);
controls.maxPolarAngle = Math.PI * 0.49;
controls.update();
addEventListener('resize', () => { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); renderer.setSize(innerWidth, innerHeight); });

// the wireframe: lines along the rows and the columns, over a black surface that hides what is behind
const groups = { land: new THREE.Group(), thrust: new THREE.Group(), thermals: new THREE.Group(), winds: new THREE.Group(), path: new THREE.Group() };
Object.values(groups).forEach(g => scene.add(g));
const low = new THREE.Color(0x0a5c34), mid = new THREE.Color(0x39ff9e), top = new THREE.Color(0xeafff5);
const tint = h => { const t = (h - meta.min) / (meta.max - meta.min); return t < 0.6 ? low.clone().lerp(mid, t / 0.6) : mid.clone().lerp(top, (t - 0.6) / 0.4); };
// the light on the ground at a grid point, the slope as drawn (with RELIEF)
const lightAt = (c, r) => {
  const gx = (hAt(c + 1, r) - hAt(c - 1, r)) / (2 * DX) * state.exag, gy = (hAt(c, r + 1) - hAt(c, r - 1)) / (2 * DY) * state.exag;
  return Math.max(0, new THREE.Vector3(-gx, 1, -gy).normalize().dot(MAPLIGHT));
};
const surfaceMaterial = new THREE.ShaderMaterial({
  uniforms: { uShade: { value: state.shade }, uContour: { value: state.contour }, uSun: { value: MAPLIGHT }, uNight: { value: 0 },
    uFog: { value: 0.0045 }, uFogColor: { value: new THREE.Color(0x000000) } },
  vertexShader: `attribute float hm;
varying float vH; varying vec3 vN; varying float vDepth;
void main() {
  vH = hm; vN = normal;
  vec4 mv = modelViewMatrix * vec4(position, 1.0);
  vDepth = -mv.z;
  gl_Position = projectionMatrix * mv;
}`,
  fragmentShader: `uniform float uShade, uContour, uNight, uFog; uniform vec3 uSun, uFogColor;
varying float vH; varying vec3 vN; varying float vDepth;
void main() {
  float lam = smoothstep(0.2, 0.95, max(dot(normalize(vN), uSun), 0.0)); // stretched: the slopes facing away dark
  vec3 c = mix(vec3(0.0, 0.006, 0.003), vec3(0.16, 0.55, 0.32), lam) * uShade * (1.0 - 0.65 * uNight);
  if (uContour > 0.0) {
    float f = vH / uContour, d = abs(fract(f - 0.5) - 0.5) / max(fwidth(f), 1e-4);
    bool major = mod(floor(f + 0.5), 5.0) < 0.5;
    float line = (1.0 - smoothstep(0.0, major ? 1.6 : 1.1, d)) * (major ? 0.95 : 0.6);
    c = mix(c, major ? vec3(0.95, 1.0, 0.62) : vec3(0.30, 0.85, 0.55), line);
  }
  float fog = 1.0 - exp(-uFog * uFog * vDepth * vDepth);
  gl_FragColor = vec4(mix(c, uFogColor, fog), 1.0);
}`,
  polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1, side: THREE.DoubleSide,
});
function clear(g) { for (const o of [...g.children]) { g.remove(o); o.geometry?.dispose(); if (o.material !== surfaceMaterial) o.material?.dispose?.(); } }
function buildLand() {
  clear(groups.land);
  const s = state.step, pos = [], col = [];
  const put = (c, r) => { const h = hAt(c, r); const v = toScene(c * DX, r * DY, h); pos.push(v.x, v.y, v.z); const k = tint(h).multiplyScalar(1 - state.shade * 0.85 * (1 - Math.min(1, Math.max(0, (lightAt(c, r) - 0.2) / 0.75)))); col.push(k.r, k.g, k.b); };
  for (let r = 0; r < R; r += s) for (let c = 0; c + s < C; c += s) { put(c, r); put(c + s, r); }
  for (let c = 0; c < C; c += s) for (let r = 0; r + s < R; r += s) { put(c, r); put(c, r + s); }
  const lines = new THREE.BufferGeometry();
  lines.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  lines.setAttribute('color', new THREE.Float32BufferAttribute(col, 3));
  wire = new THREE.LineSegments(lines, new THREE.LineBasicMaterial({ vertexColors: true, transparent: true, opacity: 0.85 * state.grid }));
  wire.visible = state.grid > 0;
  groups.land.add(wire);
  // the surface finer than the wire (the step of 1), so the contours and the shading follow the ground, not the grid
  const ss = Math.min(s, 2), sp = [], hm = [], idx = [], cs = Math.ceil(C / ss), rs = Math.ceil(R / ss);
  for (let r = 0; r < rs; r++) for (let c = 0; c < cs; c++) { const cc = Math.min(C - 1, c * ss), rr = Math.min(R - 1, r * ss), h = hAt(cc, rr), v = toScene(cc * DX, rr * DY, h); sp.push(v.x, v.y, v.z); hm.push(h); }
  for (let r = 0; r + 1 < rs; r++) for (let c = 0; c + 1 < cs; c++) { const a = r * cs + c; idx.push(a, a + cs, a + 1, a + 1, a + cs, a + cs + 1); }
  const surf = new THREE.BufferGeometry();
  surf.setAttribute('position', new THREE.Float32BufferAttribute(sp, 3));
  surf.setAttribute('hm', new THREE.Float32BufferAttribute(hm, 1));
  surf.setIndex(idx);
  surf.computeVertexNormals();
  groups.land.add(new THREE.Mesh(surf, surfaceMaterial));
}
let wire = null;

// the thrust: the terrain cut by a plane through the Tschingelhörner (2620 m at the Martinsloch), 80 m lower per km north
const martin = meta.features.find(f => f.name === 'Martinsloch') ?? { x: meta.width_m / 2, y: meta.height_m / 2 };
const THRUST_AT = 2620, THRUST_DROP = 80;
const thrustZ = (x, y) => THRUST_AT - THRUST_DROP * (martin.y - y) / 1000;
let thrustLabel = null;
function buildThrust() {
  clear(groups.thrust);
  const pos = [], f = (c, r) => hAt(c, r) - thrustZ(c * DX, r * DY);
  const cross = (c1, r1, c2, r2) => { const a = f(c1, r1), b = f(c2, r2); const t = a / (a - b); const x = (c1 + (c2 - c1) * t) * DX, y = (r1 + (r2 - r1) * t) * DY; return toScene(x, y, thrustZ(x, y) + 20); };
  for (let r = 0; r + 1 < R; r++) for (let c = 0; c + 1 < C; c++) {
    const e = [];
    if ((f(c, r) > 0) !== (f(c + 1, r) > 0)) e.push(cross(c, r, c + 1, r));
    if ((f(c + 1, r) > 0) !== (f(c + 1, r + 1) > 0)) e.push(cross(c + 1, r, c + 1, r + 1));
    if ((f(c, r + 1) > 0) !== (f(c + 1, r + 1) > 0)) e.push(cross(c, r + 1, c + 1, r + 1));
    if ((f(c, r) > 0) !== (f(c, r + 1) > 0)) e.push(cross(c, r, c, r + 1));
    for (let i = 0; i + 1 < e.length; i += 2) pos.push(e[i].x, e[i].y, e[i].z, e[i + 1].x, e[i + 1].y, e[i + 1].z);
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  groups.thrust.add(new THREE.LineSegments(g, new THREE.LineBasicMaterial({ color: 0xff4a2a })));
  thrustLabel = { x: martin.x - 2600, y: martin.y + 900, h: thrustZ(martin.x - 2600, martin.y + 900) + 120, text: 'the Glarus thrust (approximate)', kind: 'thrust' };
}

// the thermals: the sun from the SSW (azimuth 200°, 45° up) on the slopes; the strongest sunny ground high up
const SUN = (() => { const a = 200 * Math.PI / 180, e = 45 * Math.PI / 180; return [Math.sin(a) * Math.cos(e), Math.sin(e), -Math.cos(a) * Math.cos(e)]; })();
const WIND = (() => { const from = 250 * Math.PI / 180, speed = 4; return [-Math.sin(from) * speed, Math.cos(from) * speed]; })(); // m/s east, south
const CLOUD_BASE = 3500;
const thermals = (() => {
  const score = new Float32Array(C * R);
  for (let r = 2; r < R - 2; r++) for (let c = 2; c < C - 2; c++) {
    const gx = (hAt(c + 1, r) - hAt(c - 1, r)) / (2 * DX), gy = (hAt(c, r + 1) - hAt(c, r - 1)) / (2 * DY);
    const n = [-gx, 1, -gy], len = Math.hypot(...n);
    const heat = Math.max(0, (n[0] * SUN[0] + n[1] * SUN[1] + n[2] * SUN[2]) / len);
    score[r * C + c] = heat * heat * (hAt(c, r) - meta.min) / (meta.max - meta.min);
  }
  const smooth = new Float32Array(C * R), k = 4;
  for (let r = k; r < R - k; r++) for (let c = k; c < C - k; c++) {
    let s = 0;
    for (let i = -k; i <= k; i++) for (let j = -k; j <= k; j++) s += score[(r + i) * C + c + j];
    smooth[r * C + c] = s / ((2 * k + 1) ** 2);
  }
  const order = [...smooth.keys()].sort((a, b) => smooth[b] - smooth[a]);
  const picked = [], best = smooth[order[0]];
  for (const i of order) {
    const x = (i % C) * DX, y = Math.floor(i / C) * DY;
    if (picked.length >= 9 || smooth[i] < best * 0.45) break;
    if (picked.some(p => Math.hypot(p.x - x, p.y - y) < 1600)) continue;
    picked.push({ x, y, ground: heightAt(x, y), w: +(1 + 2.5 * smooth[i] / best).toFixed(1) });
  }
  return picked;
})();
const ringGeo = new THREE.BufferGeometry().setFromPoints([...Array(33).keys()].map(i => new THREE.Vector3(Math.cos(i / 32 * Math.PI * 2), 0, Math.sin(i / 32 * Math.PI * 2))));
const RINGS = 9;
function buildThermals() {
  clear(groups.thermals);
  for (const t of thermals) {
    t.rings = [];
    for (let i = 0; i < RINGS; i++) {
      const ring = new THREE.Line(ringGeo.clone(), new THREE.LineBasicMaterial({ color: 0xffe066, transparent: true, opacity: 0.8 }));
      ring.userData = { phase: i / RINGS };
      groups.thermals.add(ring);
      t.rings.push(ring);
    }
    // the cumulus at the top of the column, drifted downwind
    const rise = CLOUD_BASE - t.ground, drift = rise / t.w;
    const cx = t.x + WIND[0] * drift, cy = t.y + WIND[1] * drift;
    for (let j = 0; j < 4; j++) {
      const puff = new THREE.LineSegments(new THREE.WireframeGeometry(new THREE.IcosahedronGeometry((260 + 120 * Math.sin(j * 2.1 + t.x)) / U, 1)),
        new THREE.LineBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.35 }));
      puff.position.copy(toScene(cx + (j - 1.5) * 230, cy + 120 * Math.sin(j * 1.7), CLOUD_BASE + 150 + 90 * (j % 2)));
      groups.thermals.add(puff);
    }
    t.top = { x: cx, y: cy, h: CLOUD_BASE + 520 };
  }
}
function animateThermals(time) {
  for (const t of thermals) {
    const rise = CLOUD_BASE - t.ground;
    for (const ring of t.rings) {
      const f = (ring.userData.phase + time * t.w / rise * 25) % 1; // a ring climbs at the thermal's rate, 25 times fast
      const z = t.ground + 60 + f * (rise - 60), drift = (z - t.ground) / t.w;
      ring.position.copy(toScene(t.x + WIND[0] * drift, t.y + WIND[1] * drift, z));
      const s = (140 + 0.18 * (z - t.ground)) / U;
      ring.scale.set(s, 1, s);
      ring.material.opacity = 0.85 * Math.sin(Math.PI * f);
    }
  }
}

// the slope winds: streaks a little above the ground, up the slope by day, down it by night
const WN = 1400, winds = { pts: [], geo: new THREE.BufferGeometry() };
const spawn = p => { p.x = Math.random() * meta.width_m; p.y = Math.random() * meta.height_m; p.life = 2 + Math.random() * 4; p.px = p.x; p.py = p.y; return p; };
for (let i = 0; i < WN; i++) winds.pts.push(spawn({}));
winds.geo.setAttribute('position', new THREE.Float32BufferAttribute(new Float32Array(WN * 6), 3));
const windLines = new THREE.LineSegments(winds.geo, new THREE.LineBasicMaterial({ color: 0xf3e7c9, transparent: true, opacity: 0.45 }));
groups.winds.add(windLines);
function animateWinds(dt) {
  const arr = winds.geo.attributes.position.array, sign = state.day ? 1 : -1;
  windLines.material.color.set(state.day ? 0xf3e7c9 : 0x4fb3ff);
  winds.pts.forEach((p, i) => {
    const [gx, gy] = grad(p.x, p.y), slope = Math.hypot(gx, gy);
    const v = Math.min(5, 1 + 8 * slope); // a few m/s, more on the steep ground
    const ux = slope > 1e-3 ? gx / slope : 0, uy = slope > 1e-3 ? gy / slope : 0;
    p.px = p.x; p.py = p.y;
    p.x += sign * ux * v * dt * 120; p.y += sign * uy * v * dt * 120; // 120 times fast
    p.life -= dt;
    if (p.life <= 0 || p.x < 0 || p.y < 0 || p.x > meta.width_m || p.y > meta.height_m) spawn(p);
    const a = toScene(p.x - sign * ux * 140, p.y - sign * uy * 140, heightAt(p.x, p.y) + 40), b = toScene(p.x, p.y, heightAt(p.x, p.y) + 40);
    arr.set([a.x, a.y, a.z, b.x, b.y, b.z], i * 6);
  });
  winds.geo.attributes.position.needsUpdate = true;
}

// the pathway: a soaring tour of the arena, pass to pass and summit to summit, 150 to 250 m above the ground
const named = n => [...meta.peaks, ...meta.features].find(f => f.name === n);
const WAYPOINTS = [['Foopass', 220], ['Martinsloch', 160], ['Segnespass / Pass dil Segnas', 200], ['Piz Segnas', 220],
  ['Sardonapass', 200], ['Piz Sardona', 240], ['Surenjoch', 220]].map(([n, agl]) => ({ ...named(n), agl })).filter(w => w.name);
const path = (() => {
  const pts = [];
  for (let i = 0; i + 1 < WAYPOINTS.length; i++) {
    const a = WAYPOINTS[i], b = WAYPOINTS[i + 1], d = Math.hypot(b.x - a.x, b.y - a.y), n = Math.max(2, Math.ceil(d / 50));
    const za = heightAt(a.x, a.y) + a.agl, zb = heightAt(b.x, b.y) + b.agl;
    for (let k = 0; k < n; k++) {
      const t = k / n, x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t;
      pts.push({ x, y, z: Math.max(za + (zb - za) * t, heightAt(x, y) + 120), leg: i + 1 });
    }
  }
  const last = WAYPOINTS[WAYPOINTS.length - 1];
  pts.push({ x: last.x, y: last.y, z: heightAt(last.x, last.y) + last.agl, leg: WAYPOINTS.length - 1 });
  for (let pass = 0; pass < 3; pass++) for (let i = 1; i + 1 < pts.length; i++) pts[i].z = Math.max((pts[i - 1].z + pts[i].z + pts[i + 1].z) / 3, heightAt(pts[i].x, pts[i].y) + 120);
  let s = 0;
  pts.forEach((p, i) => { if (i) s += Math.hypot(p.x - pts[i - 1].x, p.y - pts[i - 1].y, p.z - pts[i - 1].z); p.s = s; });
  return pts;
})();
const pathLength = path[path.length - 1]?.s ?? 0;
function along(s) {
  s = Math.max(0, Math.min(pathLength, s));
  let i = path.findIndex(p => p.s >= s);
  if (i <= 0) i = 1;
  const a = path[i - 1], b = path[i], t = (s - a.s) / Math.max(1e-6, b.s - a.s);
  return { x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t, z: a.z + (b.z - a.z) * t, leg: b.leg };
}
const boxes = [];
const BOX_EVERY = 350, BOX_W = 220, BOX_H = 140;
function buildPath() {
  clear(groups.path);
  boxes.length = 0;
  const geo = new THREE.BufferGeometry().setFromPoints([[-1, -1], [1, -1], [1, 1], [-1, 1], [-1, -1]].map(([a, b]) => new THREE.Vector3(a * BOX_W / 2 / U, b * BOX_H / 2 / U * state.exag, 0)));
  for (let s = BOX_EVERY; s < pathLength; s += BOX_EVERY) {
    const p = along(s), q = along(s + 30);
    const box = new THREE.Line(geo, new THREE.LineBasicMaterial({ color: 0xff4fd8, transparent: true, opacity: 0.9 }));
    box.position.copy(toScene(p.x, p.y, p.z));
    box.lookAt(toScene(q.x, q.y, q.z));
    box.userData.s = s;
    groups.path.add(box);
    boxes.push(box);
  }
  const line = new THREE.BufferGeometry().setFromPoints(path.map(p => toScene(p.x, p.y, p.z)));
  groups.path.add(new THREE.Line(line, new THREE.LineDashedMaterial({ color: 0xff4fd8, dashSize: 0.6, gapSize: 0.6, transparent: true, opacity: 0.45 })).computeLineDistances());
}

// FLY: through the boxes, the next four lit (as the G1000 thins them once on the path)
const fly = { s: 0, speed: 120, saved: null };
function startFly() {
  if (!path.length) return;
  fly.s = 0; fly.saved = { pos: camera.position.clone(), target: controls.target.clone() };
  state.flying = true; controls.enabled = false; state.path = true; sync();
}
function stopFly() {
  state.flying = false; controls.enabled = true;
  if (fly.saved) { camera.position.copy(fly.saved.pos); controls.target.copy(fly.saved.target); controls.update(); }
  for (const b of boxes) b.visible = true;
  $('tr-hud').textContent = '';
  sync();
}
function animateFly(dt) {
  fly.s += fly.speed * dt * 2.5;
  if (fly.s >= pathLength - 60) return stopFly();
  const p = along(fly.s), q = along(fly.s + 260);
  // a chase view, behind and above the glider (the author's UAT, 1 Dec: "flight is weird ... too near ground for the mesh
  // relief we have"): at the pathway's 150-250 m the 30 m mesh reads as triangles; from 450 m up and 500 m back it reads
  // as mountains, the boxes ahead below. The HUD keeps the glider's own height.
  const c = along(Math.max(0, fly.s - 500)), ahead = along(fly.s + 600);
  camera.position.copy(toScene(c.x, c.y, Math.max(c.z, p.z) + 450));
  camera.lookAt(toScene(ahead.x, ahead.y, ahead.z));
  let lit = 0;
  for (const b of boxes) { const ahead = b.userData.s > fly.s + 20; b.visible = ahead && lit < 4; if (b.visible) lit++; }
  const hdg = (Math.atan2(q.x - p.x, -(q.y - p.y)) * 180 / Math.PI + 360) % 360;
  const wp = WAYPOINTS[Math.min(WAYPOINTS.length - 1, p.leg)];
  $('tr-hud').textContent = `ALT ${Math.round(p.z)} m\nAGL ${Math.round(p.z - heightAt(p.x, p.y))} m\nHDG ${String(Math.round(hdg)).padStart(3, '0')}°\nNEXT ${wp?.name ?? ''}\n${(fly.s / 1000).toFixed(1)} / ${(pathLength / 1000).toFixed(1)} km`;
}

// the labels, in HTML over the picture
const DEFAULT_FEATURES = new Set(['Martinsloch', 'Tschingelhörner', 'Sardonagletscher']);
function labelList() {
  const out = meta.peaks.slice(0, state.all ? 99 : 6).map(p => ({ ...p, h: p.height + 60, text: `<b>${p.name}</b> ${p.height}` }));
  for (const f of meta.features) if (state.all || DEFAULT_FEATURES.has(f.name)) out.push({ ...f, h: f.height + 60, text: f.name });
  if (state.thrust && thrustLabel) out.push(thrustLabel);
  if (state.thermals && state.day) for (const t of thermals) out.push({ x: t.top.x, y: t.top.y, h: t.top.h, kind: 'thermal', text: `+${t.w} m/s` });
  return out;
}
const labelEls = [];
function drawLabels() {
  const list = state.flying ? [] : labelList(), box = $('tr-labels');
  while (labelEls.length < list.length) { const d = document.createElement('div'); box.appendChild(d); labelEls.push(d); }
  labelEls.forEach((el, i) => {
    const l = list[i];
    if (!l) { el.style.display = 'none'; return; }
    const v = toScene(l.x, l.y, l.h).project(camera);
    if (v.z > 1 || Math.abs(v.x) > 1.1 || Math.abs(v.y) > 1.1) { el.style.display = 'none'; return; }
    el.style.display = '';
    el.className = `lab ${l.kind}`;
    if (el.dataset.t !== l.text) { el.innerHTML = l.text; el.dataset.t = l.text; }
    el.style.left = `${(v.x + 1) / 2 * innerWidth}px`;
    el.style.top = `${(1 - v.y) / 2 * innerHeight}px`;
  });
}

const NOTES = {
  thermals: 'THERMALS: where thermals tend to start on a sunny afternoon (the sun from the SSW): the sunlit slopes high up. Each climbs at its rate (shown 25 times fast) and leans with a WSW wind to its cumulus at about 3500 m. Illustrative, never a forecast.',
  night: 'NIGHT: the slopes cool, the air drains down them (katabatic winds, blue); no thermals.',
  winds: 'WINDS: by day the air flows up the sunlit slopes (anabatic, pale streaks), by night down them.',
  thrust: 'THRUST: the Glarus thrust, where old Verrucano lies on younger flysch: drawn where the terrain meets a plane through the Tschingelhörner dipping gently north (approximate).',
  path: 'PATHWAY: the route as magenta boxes, as synthetic vision draws a flight plan ("highway in the sky"). FLY ▸ flies it, the next four boxes lit.',
};
function sync() {
  groups.thermals.visible = state.thermals && state.day;
  groups.winds.visible = state.winds;
  groups.thrust.visible = state.thrust;
  groups.path.visible = state.path;
  const set = (id, on, text) => { $(id).classList.toggle('off', !on); if (text) $(id).textContent = text; };
  set('tr-thermals', state.thermals && state.day); set('tr-winds', state.winds); set('tr-thrust', state.thrust); set('tr-path', state.path);
  set('tr-fly', state.flying, state.flying ? 'STOP ■' : 'FLY ▸'); set('tr-labels-all', state.all);
  set('tr-day', true, state.day ? 'DAY ☀' : 'NIGHT ☾');
  $('tr-wire').textContent = `WIRE ${['', 'DENSE', 'FINE', 'MEDIUM', 'OPEN'][state.step]}`;
  $('tr-exag').textContent = `RELIEF ${state.exag.toFixed(1)}×`;
  surfaceMaterial.uniforms.uShade.value = state.shade;
  surfaceMaterial.uniforms.uContour.value = state.contour;
  surfaceMaterial.uniforms.uNight.value = state.day ? 0 : 1;
  surfaceMaterial.uniforms.uFogColor.value.copy(scene.fog.color);
  if (wire) { wire.material.opacity = 0.85 * state.grid; wire.visible = state.grid > 0; }
  $('tr-shade').value = state.shade; $('tr-shade-v').textContent = `${Math.round(state.shade * 100)}%`;
  $('tr-contour').value = CONTOURS.indexOf(state.contour); $('tr-contour-v').textContent = state.contour ? `${state.contour} m` : 'OFF';
  $('tr-grid').value = state.grid; $('tr-grid-v').textContent = `${Math.round(state.grid * 100)}%`;
  $('tr-note').textContent = state.flying ? '' : [state.day ? (state.thermals ? NOTES.thermals : '') : NOTES.night, state.winds ? NOTES.winds : '', state.thrust ? NOTES.thrust : '', state.path ? NOTES.path : ''].filter(Boolean)[0] ?? '';
}
function rebuild() { buildLand(); buildThrust(); buildThermals(); buildPath(); }
$('tr-wire').onclick = () => { state.step = state.step % 4 + 1; buildLand(); sync(); };
function remember() {
  const u = new URL(location.href);
  u.searchParams.set('shade', state.shade.toFixed(2)); u.searchParams.set('contour', String(state.contour)); u.searchParams.set('grid', state.grid.toFixed(2));
  history.replaceState(null, '', u);
}
let relight = 0;
$('tr-shade').oninput = e => { state.shade = Number(e.target.value); sync(); remember(); clearTimeout(relight); relight = setTimeout(buildLand, 150); };
$('tr-contour').oninput = e => { state.contour = CONTOURS[Number(e.target.value)] ?? 100; sync(); remember(); };
$('tr-grid').oninput = e => { state.grid = Number(e.target.value); sync(); remember(); };
$('tr-exag').onclick = () => { state.exag = state.exag >= 2 ? 1 : state.exag + 0.5; rebuild(); sync(); };
$('tr-day').onclick = () => { state.day = !state.day; scene.fog.color.set(state.day ? 0x000000 : 0x00040c); sync(); };
$('tr-thermals').onclick = () => { state.thermals = !state.thermals; if (state.thermals) state.day = true; sync(); };
$('tr-winds').onclick = () => { state.winds = !state.winds; sync(); };
$('tr-thrust').onclick = () => { state.thrust = !state.thrust; sync(); };
$('tr-path').onclick = () => { state.path = !state.path; sync(); };
$('tr-fly').onclick = () => (state.flying ? stopFly() : startFly());
$('tr-labels-all').onclick = () => { state.all = !state.all; sync(); };
// UP AND AWAY: climb straight up off Glarus, the ground falling away into black, then the made-up worlds (ISS-148)
$('tr-away').onclick = () => {
  if (state.flying) stopFly();
  controls.enabled = false;
  const from = camera.position.clone(), t0 = performance.now();
  (function climb() {
    const f = Math.min(1, (performance.now() - t0) / 3000);
    camera.position.set(from.x * (1 - f), from.y + 900 * f * f, from.z * (1 - f) + 1);
    camera.lookAt(0, 0, 0);
    scene.fog.density = 0.0045 + 0.03 * f * f;
    if (f < 1) requestAnimationFrame(climb); else location.href = './moon.html?from=glarus&mode=drift';
  })();
};
$('tr-full').onclick = () => (document.fullscreenElement ? document.exitFullscreen() : document.documentElement.requestFullscreen()).catch(() => {});
$('tr-credit').textContent = `${meta.credit} Labels ${meta.labels}. Heights ${meta.min} to ${meta.max} m.`;

rebuild();
sync();
const clock = new THREE.Clock();
renderer.setAnimationLoop(() => {
  const dt = Math.min(0.05, clock.getDelta()), t = clock.elapsedTime;
  if (groups.thermals.visible) animateThermals(t);
  if (groups.winds.visible) animateWinds(dt);
  if (state.flying) animateFly(dt); else controls.update();
  surfaceMaterial.uniforms.uFog.value = scene.fog.density;
  renderer.render(scene, camera);
  drawLabels();
});

window.terrain = {
  ready: true, meta, thermals: thermals.map(({ x, y, ground, w }) => ({ x, y, ground, w })), waypoints: WAYPOINTS.map(w => w.name),
  get boxes() { return boxes.length; }, get litBoxes() { return boxes.filter(b => b.visible).length; }, get flying() { return state.flying; },
  pathLength, heightAt, startFly, stopFly, state,
};
}
main();
