// moon.js: THE WORLDS, the first made-up body (moon.html; ISS-148). A Selena-class moon (SpaceEngine's word for an airless
// rocky body) generated from its spec in registry/worlds.yaml: highlands, flooded dark basins, craters in octaves
// (bowl, raised rim, ejecta; a few young ones rayed), hills; lit by the Lommel-Seeliger law (why an airless body looks
// flat-lit, bright to its limb). Abstract by rule: no real body, no real maps. The moon-film thread's passes
// (20261027_221653): DRIFT, the telescope fixed while the moon crosses the eyepiece (prompt 2); ZOOM, zooming in to mimic
// a crash (prompt 12); FLYBY, a low orbit with our HUD; DESCENT, down the magenta boxes to a landing site.
// The surface is a function evaluated on the GPU (more crater octaves as the view closes in) and the same function in
// JavaScript (below, kept in step) for the HUD's height above ground and the descent's path. Relief shown 2.5 times.
// URL: moon.html[?mode=drift|zoom|flyby|descent|free][&seed=N][&from=glarus][&quality=low]

import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { worlds } from './generated/app-data.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const world = worlds.find(w => w.id === (params.get('world') ?? 't1')) ?? worlds[0];
const S = world.surface;
const EXAG = 2.5;
const LOW = params.get('quality') === 'low'; // for software rendering (the checks): a coarser sphere, fewer octaves
const BUMP = S.BumpHeight / world.radius_km * EXAG;
let seed = Number(params.get('seed') ?? S.Randomize);
const seedOff = n => [((n * 0.1371) % 1) * 97, ((n * 0.2713) % 1) * 97, ((n * 0.4199) % 1) * 97];

// ---- the surface, in GLSL and in JavaScript (the same steps, in the same order) ----
const GLSL = /* glsl */`
uniform vec3 uSeedOff;
uniform float uMainFreq, uMareFreq, uMareDensity, uCraterFreq, uCraterMagn, uCraterDensity, uRayed, uHillsFreq, uHillsMagn;
float hash13(vec3 p3) { p3 = fract((p3 + uSeedOff) * 0.1031); p3 += dot(p3, p3.zyx + 31.32); return fract((p3.x + p3.y) * p3.z); }
vec3 hash33(vec3 p3) { p3 = fract((p3 + uSeedOff) * vec3(0.1031, 0.1030, 0.0973)); p3 += dot(p3, p3.yxz + 33.33); return fract((p3.xxy + p3.yxx) * p3.zyx); }
float vnoise(vec3 p) {
  vec3 i = floor(p); vec3 f = fract(p); vec3 u = f * f * (3.0 - 2.0 * f);
  float a = hash13(i), b = hash13(i + vec3(1, 0, 0)), c = hash13(i + vec3(0, 1, 0)), d = hash13(i + vec3(1, 1, 0));
  float e = hash13(i + vec3(0, 0, 1)), g = hash13(i + vec3(1, 0, 1)), k = hash13(i + vec3(0, 1, 1)), l = hash13(i + vec3(1, 1, 1));
  return mix(mix(mix(a, b, u.x), mix(c, d, u.x), u.y), mix(mix(e, g, u.x), mix(k, l, u.x), u.y), u.z);
}
float fbm(vec3 p, float oct) {
  float s = 0.0, a = 0.5;
  for (int i = 0; i < 8; i++) { if (float(i) >= oct) break; s += a * vnoise(p); p = p * 2.03 + vec3(1.7, 9.2, 3.1); a *= 0.5; }
  return s;
}
vec2 craterOctave(vec3 p, float freq, float dens) {
  vec3 q = p * freq; vec3 c = floor(q); vec2 acc = vec2(0.0);
  for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++) {
    vec3 cell = c + vec3(float(x), float(y), float(z)); vec3 h = hash33(cell);
    if (h.x > dens) continue;
    vec3 fp = cell + 0.2 + 0.6 * hash33(cell + 17.31);
    float r = 0.16 + 0.30 * h.y;
    vec3 dv = q - fp; float d = length(dv) / r;
    bool young = h.z < uRayed;
    if (d > (young ? 4.0 : 2.2)) continue;
    float s = r / 0.46;
    float bowl = d < 1.0 ? (d * d - 1.0) : 0.0;
    float rim = 0.32 * exp(-pow((d - 1.0) * 3.2, 2.0));
    float ej = d > 1.0 ? 0.10 * exp(-(d - 1.0) * 2.6) : 0.0;
    acc.x += (bowl * 0.85 + rim + ej) * s;
    if (young) { float ray = pow(vnoise(normalize(dv) * 6.0 + cell), 3.0); acc.y += d < 1.0 ? 0.35 : exp(-(d - 1.0) * 0.7) * (0.15 + 0.85 * ray) * 0.6; }
  }
  return acc;
}
// x the height (about -1 .. 0.6), y how flooded (0..1), z the rays' brightness
vec3 surface(vec3 p, float oct) {
  float t = 0.38 + 0.2 * uMareDensity;
  float mare = 1.0 - smoothstep(t - 0.03, t + 0.03, fbm(p * uMareFreq + vec3(11.0, 3.0, 7.0), 4.0));
  float h = (fbm(p * uMainFreq, 5.0) - 0.5) * 0.7;
  h = mix(h, -0.38 + 0.04 * (fbm(p * 30.0, 3.0) - 0.5), mare);
  float rays = 0.0, f = uCraterFreq, a = uCraterMagn;
  for (int i = 0; i < 11; i++) {
    if (float(i) >= ceil(oct)) break;
    vec2 c = craterOctave(p, f, uCraterDensity * mix(1.0, i < 2 ? 0.12 : 0.4, mare));
    float fade = clamp(oct - float(i), 0.0, 1.0);   // the finest octave fades in: no step where the detail changes
    h += c.x * a * fade; rays += c.y * min(1.0, a * 1.5) * fade;
    f *= 2.1; a *= 0.5;
  }
  h += (fbm(p * uHillsFreq, 4.0) - 0.5) * uHillsMagn * (1.0 - 0.8 * mare);
  return vec3(h, mare, rays);
}`;

const fract = x => x - Math.floor(x);
let SO = seedOff(seed);
function hash13(x, y, z) {
  let a = fract((x + SO[0]) * 0.1031), b = fract((y + SO[1]) * 0.1031), c = fract((z + SO[2]) * 0.1031);
  const d = a * (c + 31.32) + b * (b + 31.32) + c * (a + 31.32);
  a += d; b += d; c += d;
  return fract((a + b) * c);
}
function hash33(x, y, z) {
  let a = fract((x + SO[0]) * 0.1031), b = fract((y + SO[1]) * 0.1030), c = fract((z + SO[2]) * 0.0973);
  const d = a * (b + 33.33) + b * (a + 33.33) + c * (c + 33.33);
  a += d; b += d; c += d;
  return [fract((a + b) * c), fract((a + b) * b), fract((b + a) * a)];
}
function vnoise(x, y, z) {
  const ix = Math.floor(x), iy = Math.floor(y), iz = Math.floor(z), fx = x - ix, fy = y - iy, fz = z - iz;
  const ux = fx * fx * (3 - 2 * fx), uy = fy * fy * (3 - 2 * fy), uz = fz * fz * (3 - 2 * fz);
  const m = (p, q, t) => p + (q - p) * t;
  const h = (dx, dy, dz) => hash13(ix + dx, iy + dy, iz + dz);
  return m(m(m(h(0, 0, 0), h(1, 0, 0), ux), m(h(0, 1, 0), h(1, 1, 0), ux), uy), m(m(h(0, 0, 1), h(1, 0, 1), ux), m(h(0, 1, 1), h(1, 1, 1), ux), uy), uz);
}
function fbm(x, y, z, oct) {
  let s = 0, a = 0.5;
  for (let i = 0; i < oct; i++) { s += a * vnoise(x, y, z); x = x * 2.03 + 1.7; y = y * 2.03 + 9.2; z = z * 2.03 + 3.1; a *= 0.5; }
  return s;
}
function craterOctave(px, py, pz, freq, dens) {
  const qx = px * freq, qy = py * freq, qz = pz * freq, cx = Math.floor(qx), cy = Math.floor(qy), cz = Math.floor(qz);
  let acc = 0;
  for (let x = -1; x <= 1; x++) for (let y = -1; y <= 1; y++) for (let z = -1; z <= 1; z++) {
    const X = cx + x, Y = cy + y, Z = cz + z, h = hash33(X, Y, Z);
    if (h[0] > dens) continue;
    const o = hash33(X + 17.31, Y + 17.31, Z + 17.31);
    const r = 0.16 + 0.30 * h[1];
    const d = Math.hypot(qx - (X + 0.2 + 0.6 * o[0]), qy - (Y + 0.2 + 0.6 * o[1]), qz - (Z + 0.2 + 0.6 * o[2])) / r;
    if (d > 2.2) continue;
    const bowl = d < 1 ? d * d - 1 : 0, rim = 0.32 * Math.exp(-(((d - 1) * 3.2) ** 2)), ej = d > 1 ? 0.10 * Math.exp(-(d - 1) * 2.6) : 0;
    acc += (bowl * 0.85 + rim + ej) * (r / 0.46);
  }
  return acc;
}
function heightAt(px, py, pz, oct = 7) {
  const t = 0.38 + 0.2 * S.mareDensity;
  const e = fbm(px * S.mareFreq + 11, py * S.mareFreq + 3, pz * S.mareFreq + 7, 4);
  const k = Math.min(1, Math.max(0, (t + 0.03 - e) / 0.06)), mare = k * k * (3 - 2 * k);
  let h = (fbm(px * S.mainFreq, py * S.mainFreq, pz * S.mainFreq, 5) - 0.5) * 0.7;
  h += (-0.38 + 0.04 * (fbm(px * 30, py * 30, pz * 30, 3) - 0.5) - h) * mare;
  let f = S.craterFreq, a = S.craterMagn;
  for (let i = 0; i < oct; i++) { h += craterOctave(px, py, pz, f, S.craterDensity * (1 + ((i < 2 ? 0.12 : 0.4) - 1) * mare)) * a; f *= 2.1; a *= 0.5; }
  h += (fbm(px * S.hillsFreq, py * S.hillsFreq, pz * S.hillsFreq, 4) - 0.5) * S.hillsMagn * (1 - 0.8 * mare);
  return h;
}
const radiusAt = v => 1 + heightAt(v.x, v.y, v.z) * BUMP; // in moon radii

// ---- the scene ----
const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
renderer.setPixelRatio(LOW ? 1 : Math.min(2, devicePixelRatio));
renderer.setSize(innerWidth, innerHeight);
$('mn-view').appendChild(renderer.domElement);
const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(22, innerWidth / innerHeight, 0.0005, 3000);
const controls = new OrbitControls(camera, renderer.domElement);
controls.enabled = false;
controls.minDistance = 1.05;
addEventListener('resize', () => { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); renderer.setSize(innerWidth, innerHeight); });

const sun = (() => { const az = world.sun.azimuth * Math.PI / 180, el = world.sun.elevation * Math.PI / 180; return new THREE.Vector3(Math.cos(el) * Math.sin(az), Math.sin(el), Math.cos(el) * Math.cos(az)).normalize(); })();
const v3 = a => new THREE.Vector3(...a);
const uniforms = {
  uSeedOff: { value: v3(SO) }, uSun: { value: sun }, uBump: { value: BUMP }, uVertexOct: { value: LOW ? 2 : Math.min(5, S.craterOctaves) }, uMaxOct: { value: LOW ? 4 : 11 },
  uMainFreq: { value: S.mainFreq }, uMareFreq: { value: S.mareFreq }, uMareDensity: { value: S.mareDensity },
  uCraterFreq: { value: S.craterFreq }, uCraterMagn: { value: S.craterMagn }, uCraterDensity: { value: S.craterDensity },
  uRayed: { value: S.craterRayedFactor }, uHillsFreq: { value: S.hillsFreq }, uHillsMagn: { value: S.hillsMagn },
  uLow: { value: v3(S.colorLowland) }, uUp: { value: v3(S.colorUpland) }, uMare: { value: v3(S.colorMare) },
};
// the ground's heights at the vertices, baked once a seed (the flyby's judder, 1 Dec: the vertex shader ran five crater
// octaves on every vertex every frame, half the frame's cost for ground that never moves): one texel a vertex, the same
// surface() as the pixels, so the shape and the shading agree. Without float targets, the old way, every frame.
const SEG = LOW ? [192, 96] : [640, 320];
const canBake = renderer.capabilities.isWebGL2 && renderer.extensions.has('EXT_color_buffer_float');
const bakeRT = new THREE.WebGLRenderTarget(SEG[0] + 1, SEG[1] + 1, { type: THREE.FloatType, format: THREE.RedFormat, minFilter: THREE.NearestFilter, magFilter: THREE.NearestFilter, depthBuffer: false, generateMipmaps: false });
uniforms.uHeights = { value: bakeRT.texture };
uniforms.uSeg = { value: new THREE.Vector2(...SEG) };
uniforms.uBaked = { value: 0 };
const bakeScene = new THREE.Scene(), bakeCam = new THREE.Camera();
{
  const quad = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), new THREE.ShaderMaterial({
    uniforms,
    vertexShader: 'void main() { gl_Position = vec4(position.xy, 0.0, 1.0); }',
    fragmentShader: `precision highp float;
${GLSL}
uniform float uVertexOct; uniform vec2 uSeg;
void main() {
  vec2 ij = floor(gl_FragCoord.xy);                  // the vertex (ix, iy) of SphereGeometry's grid
  float phi = ij.x / uSeg.x * 6.283185307179586, th = ij.y / uSeg.y * 3.141592653589793;
  vec3 pn = normalize(vec3(-cos(phi) * sin(th), cos(th), sin(phi) * sin(th)));
  gl_FragColor = vec4(surface(pn, uVertexOct).x, 0.0, 0.0, 1.0);
}`,
  }));
  quad.frustumCulled = false;
  bakeScene.add(quad);
}
function bake() {
  if (!canBake) return;
  renderer.setRenderTarget(bakeRT); renderer.render(bakeScene, bakeCam); renderer.setRenderTarget(null);
  uniforms.uBaked.value = 1;
}
const material = new THREE.ShaderMaterial({
  uniforms,
  vertexShader: `${GLSL}
uniform float uBump, uVertexOct, uBaked;
uniform sampler2D uHeights; uniform vec2 uSeg;
varying vec3 vP;
void main() {
  vec3 pn = normalize(position);
  vP = pn;
  float h;
  if (uBaked > 0.5) {
    vec2 ij = floor(vec2(uv.x, 1.0 - uv.y) * uSeg + 0.5);
    h = texture2D(uHeights, (ij + 0.5) / (uSeg + 1.0)).r;
  } else h = surface(pn, uVertexOct).x;
  vec3 pos = pn * (1.0 + h * uBump);
  gl_Position = projectionMatrix * modelViewMatrix * vec4(pos, 1.0);
}`,
  fragmentShader: `precision highp float;
${GLSL}
uniform float uBump, uMaxOct;
uniform vec3 uSun, uLow, uUp, uMare;
varying vec3 vP;
void main() {
  vec3 pn = normalize(vP);
  // more crater octaves as a pixel covers less ground: detail at every zoom
  float w = max(length(fwidth(vP)), 1e-7);
  float oct = clamp(log(1.0 / (5.0 * w * uCraterFreq)) / log(2.1) + 1.0, 2.0, uMaxOct);
  vec3 s = surface(pn, oct);
  vec3 P = pn * (1.0 + s.x * uBump);
  vec3 N = normalize(cross(dFdx(P), dFdy(P)));
  if (dot(N, pn) < 0.0) N = -N;
  vec3 V = normalize(cameraPosition - P);
  float mu0 = max(dot(N, uSun), 0.0), mu = max(dot(N, V), 1e-3);
  float ls = mu0 / (mu0 + mu);                       // Lommel-Seeliger
  float lit = (1.15 * ls + 0.18 * mu0) * smoothstep(-0.04, 0.03, dot(pn, uSun));
  vec3 alb = mix(uLow, uUp, smoothstep(-0.45, 0.5, s.x));
  alb = mix(alb, uMare, s.y) + vec3(s.z * 0.35);
  alb *= 0.9 + 0.2 * vnoise(pn * 90.0);
  vec3 c = alb * lit + alb * 0.012;                  // a little earthshine on the night side
  gl_FragColor = vec4(pow(c, vec3(1.0 / 2.2)), 1.0);
}`,
});
scene.add(new THREE.Mesh(new THREE.SphereGeometry(1, SEG[0], SEG[1]), material));
bake();
// the stars
{
  const n = 4000, pos = new Float32Array(n * 3);
  for (let i = 0; i < n; i++) { const v = new THREE.Vector3().randomDirection().multiplyScalar(1500); pos.set([v.x, v.y, v.z], i * 3); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  scene.add(new THREE.Points(g, new THREE.PointsMaterial({ color: 0xbfd4ff, size: 1.4, sizeAttenuation: false })));
}

// ---- the passes ----
const up = new THREE.Vector3(0, 1, 0);
const side = new THREE.Vector3().crossVectors(sun, up).normalize();
const face = sun.clone().multiplyScalar(Math.cos(1.0)).addScaledVector(side, Math.sin(1.0)).normalize(); // seen at about 57° from the sun: gibbous
const across = new THREE.Vector3().crossVectors(face, up).normalize();
const orbitN = new THREE.Vector3().crossVectors(face, sun).normalize(); // an orbit through the lit face and over the terminator
const orbitE2 = new THREE.Vector3().crossVectors(orbitN, face).normalize();
const GM = 6.674e-11 * world.mass_earth * 5.972e24, R_M = world.radius_km * 1000;
const flybyR = 1 + world.passes.flyby.altitude_km / world.radius_km;
const vOrbit = Math.sqrt(GM / (flybyR * R_M)); // m/s
const LAPSE = 20;
const toLatLon = v => [Math.asin(v.y / v.length()) * 180 / Math.PI, Math.atan2(v.x, v.z) * 180 / Math.PI];
const fromLatLon = (lat, lon) => { const a = lat * Math.PI / 180, b = lon * Math.PI / 180; return new THREE.Vector3(Math.cos(a) * Math.sin(b), Math.sin(a), Math.cos(a) * Math.cos(b)); };

const pass = { mode: null, t: 0 };
const boxes = new THREE.Group(); scene.add(boxes);
let descent = null;
function buildDescent() {
  boxes.clear();
  const a = new THREE.Vector3().copy(face).applyAxisAngle(orbitN, -0.55).normalize(); // a little way back along the orbit
  const site = fromLatLon(world.passes.descent.site.lat, world.passes.descent.site.lon).normalize();
  const ang = a.angleTo(site), n = 400, pts = [];
  const axis = new THREE.Vector3().crossVectors(a, site).normalize();
  const ground = radiusAt(site);
  for (let i = 0; i <= n; i++) {
    const t = i / n, dir = a.clone().applyAxisAngle(axis, ang * t);
    const alt = (flybyR - 1) * (1 - t) ** 1.7 + 0.0012 * (1 - t);
    pts.push(dir.multiplyScalar(Math.max(radiusAt(dir) + 0.0004, (1 - t) * (1 + alt) + t * ground + alt * t)));
  }
  pts[n] = site.clone().multiplyScalar(ground + 0.00006);
  const box = new THREE.BufferGeometry().setFromPoints([[-1, -1], [1, -1], [1, 1], [-1, 1], [-1, -1]].map(([x, y]) => new THREE.Vector3(x, y * 0.65, 0)));
  for (let i = 12; i < n; i += 12) {
    const p = pts[i], q = pts[Math.min(n, i + 2)], s = 0.0012 + 0.008 * (1 - i / n);
    const m = new THREE.Line(box, new THREE.LineBasicMaterial({ color: 0xff4fd8 }));
    m.position.copy(p); m.up.copy(p).normalize(); m.lookAt(q); m.scale.setScalar(s); m.userData.i = i;
    boxes.add(m);
  }
  descent = { pts, n };
}
const ease = t => t * t * (3 - 2 * t);
const NOTES = { ...Object.fromEntries(Object.entries(world.passes).map(([k, v]) => [k, v.note])), free: 'Look round: drag to turn the moon, scroll to come closer.' };
function setMode(mode) {
  pass.mode = mode; pass.t = 0;
  document.body.classList.toggle('eyepiece', mode === 'drift' || mode === 'zoom');
  document.body.classList.toggle('hud', mode === 'flyby' || mode === 'descent');
  controls.enabled = mode === 'free';
  boxes.visible = mode === 'descent';
  if (mode === 'descent') buildDescent();
  if (mode === 'free') { camera.fov = 40; camera.position.copy(face).multiplyScalar(3.2); controls.target.set(0, 0, 0); camera.updateProjectionMatrix(); controls.update(); }
  for (const id of ['drift', 'zoom', 'flyby', 'descent', 'free']) $(`mn-${id}`).classList.toggle('off', id !== mode);
  $('mn-note').textContent = NOTES[mode] ?? '';
  $('mn-hud').textContent = '';
  const u = new URL(location.href); u.searchParams.set('mode', mode); history.replaceState(null, '', u);
}
const D = 12;
function frame(dt) {
  pass.t += dt;
  const P = world.passes;
  if (pass.mode === 'drift') {
    const f = (pass.t / P.drift.seconds + 0.35) % 1, x = 3.2 - 6.4 * f;
    camera.fov = 22; camera.up.copy(up); camera.position.copy(face).multiplyScalar(D).addScaledVector(across, x);
    camera.lookAt(camera.position.clone().sub(face));
    $('mn-hud').textContent = `TELESCOPE FIXED\nTHE SKY TURNS 15°/h\n×${Math.round(120 / P.drift.seconds)} TIME`;
  } else if (pass.mode === 'zoom') {
    const f = Math.min(1, pass.t / P.zoom.seconds);
    camera.up.copy(up); camera.position.copy(face).multiplyScalar(D);
    const aim = face.clone().addScaledVector(across, 0.18).addScaledVector(up, 0.12).normalize();
    camera.lookAt(aim);
    camera.fov = 22 * Math.pow(0.0008, f ** 1.4);
    $('mn-hud').textContent = `ZOOM ×${(22 / camera.fov).toFixed(0)}\nFIELD ${(2 * (D - 1) * Math.tan(camera.fov * Math.PI / 360) * world.radius_km).toFixed(1)} km`;
    if (f >= 1 && !pass.hit) { pass.hit = true; $('mn-flash').style.opacity = 1; setTimeout(() => { $('mn-flash').style.opacity = 0; }, 250); $('mn-note').textContent = 'IMPACT ✸: a zoom, not a fall: the telescope never moved. ' + NOTES.zoom; }
    if (f < 1) pass.hit = false;
    if (pass.t > P.zoom.seconds + 3) pass.t = 0;
  } else if (pass.mode === 'flyby') {
    const th = pass.t * vOrbit / (flybyR * R_M) * LAPSE - 0.6;
    const pos = face.clone().multiplyScalar(Math.cos(th)).addScaledVector(orbitE2, Math.sin(th)).multiplyScalar(flybyR);
    const fwd = face.clone().multiplyScalar(-Math.sin(th)).addScaledVector(orbitE2, Math.cos(th));
    const radial = pos.clone().normalize();
    camera.fov = 62; camera.position.copy(pos); camera.up.copy(radial);
    camera.lookAt(pos.clone().add(fwd.multiplyScalar(Math.cos(0.42))).addScaledVector(radial, -Math.sin(0.42)));
    hud(pos, vOrbit);
  } else if (pass.mode === 'descent' && descent) {
    const f = Math.min(1, ease(Math.min(1, pass.t / 40))), i = Math.min(descent.n - 3, Math.floor(f * descent.n));
    const p = descent.pts[i], q = descent.pts[Math.min(descent.n, i + 3)], radial = p.clone().normalize();
    camera.fov = 62; camera.position.copy(p).addScaledVector(radial, 0.0003); camera.up.copy(radial);
    camera.lookAt(q.clone().addScaledVector(q.clone().sub(p).normalize(), 0.01).addScaledVector(radial, -0.002));
    let lit = 0;
    boxes.children.forEach(b => { b.visible = b.userData.i > i && lit < 4; if (b.visible) lit++; });
    hud(p, (vOrbit * (1 - f)) + 2);
    if (f >= 1 && !pass.landed) { pass.landed = true; $('mn-note').textContent = `TOUCHDOWN at ${world.passes.descent.site.lat}°, ${world.passes.descent.site.lon}°. ${NOTES.descent}`; }
    if (f < 1) pass.landed = false;
  }
  camera.updateProjectionMatrix();
}
function hud(pos, v) {
  const r = pos.length(), dir = pos.clone().normalize(), ground = radiusAt(dir);
  const [lat, lon] = toLatLon(pos), sunEl = Math.asin(dir.dot(sun)) * 180 / Math.PI;
  $('mn-hud').textContent = `ALT ${((r - 1) * world.radius_km).toFixed(1)} km\nAGL ${((r - ground) * world.radius_km).toFixed(2)} km\nV ${(v / 1000).toFixed(2)} km/s\nLAT ${lat.toFixed(1)}°  LON ${lon.toFixed(1)}°\nSUN ${sunEl.toFixed(1)}°${Math.abs(sunEl) < 3 ? '  TERMINATOR' : sunEl < 0 ? '  NIGHT' : ''}\n×${LAPSE} TIME`;
}

for (const id of ['drift', 'zoom', 'flyby', 'descent', 'free']) $(`mn-${id}`).onclick = () => setMode(id);
$('mn-seed').onclick = () => {
  seed = Math.floor(Math.random() * 100000); SO = seedOff(seed); uniforms.uSeedOff.value.set(...SO); bake();
  if (pass.mode === 'descent') buildDescent();
  $('mn-name').textContent = `${world.name}, seed ${seed}`;
  const u = new URL(location.href); u.searchParams.set('seed', seed); history.replaceState(null, '', u);
};
$('mn-full').onclick = () => (document.fullscreenElement ? document.exitFullscreen() : document.documentElement.requestFullscreen()).catch(() => {});
$('mn-name').textContent = `${world.name}${seed !== S.Randomize ? `, seed ${seed}` : ''}`;
$('mn-sub').textContent = (params.get('from') === 'glarus' ? 'From Glarus: the real ground stays behind; from here the worlds are made up. ' : '')
  + `A ${world.class}-class ${world.kind.toLowerCase()} (SpaceEngine's words), ${world.radius_km} km, generated from its spec (registry/worlds.yaml): no real body.`;
setMode(['drift', 'zoom', 'flyby', 'descent', 'free'].includes(params.get('mode')) ? params.get('mode') : 'drift');

// dynamic resolution (the author's UAT, 1 Dec: "moon flyby is very jittery, painful to watch"): the surface shader is
// heavy (up to 11 crater octaves a pixel), and at 4K the frames came at 4 a second; fewer pixels until a frame takes
// about 30 ms, more again when there is room. ?quality=low keeps its fixed ratio.
const PR_MAX = LOW ? 1 : Math.min(2, devicePixelRatio), PR_MIN = Math.min(PR_MAX, 0.35);
// steady, not just fast on average: a mix of 16 ms and 50 ms frames is the judder itself. A window of half a second:
// more than 15% of frames late steps down; none late and room to spare steps up, never past a ratio once too slow (no
// hunting). Below 0.7 of the pixels at 60 a second the ground turns blocky (its normals come from 2x2 pixel quads), so a
// weaker GPU gets the second gear: every other vsync, a steady 30, at the ratio that holds it.
let pr = PR_MAX, prCeil = PR_MAX, prSum = 0, prN = 0, prLate = 0, pace = 1;
const SHARP = Math.min(PR_MAX, 0.7);
function setRatio(next) { if (Math.abs(next - pr) > 0.02) { pr = next; renderer.setPixelRatio(pr); renderer.setSize(innerWidth, innerHeight); } }
function adapt(raw) {
  if (LOW) return;
  prSum += raw; prN++; if (raw > 0.025 * pace) prLate++;
  if (prSum < 0.5 || prN < 6) return;
  const late = prLate / prN, mean = prSum / prN; prSum = 0; prN = 0; prLate = 0;
  const slot = 0.0167 * pace;
  let next = pr;
  if (late > 0.15) { prCeil = Math.max(PR_MIN, pr * 0.95); next = Math.max(PR_MIN, pr * (mean > 2.4 * slot ? Math.max(0.6, Math.sqrt(1.5 * slot / mean)) : 0.85)); }
  else if (late === 0 && mean < slot * 1.1) next = Math.min(prCeil, pr * 1.1);
  if (pace === 1 && next < SHARP) { pace = 2; prCeil = PR_MAX; next = Math.max(SHARP, pr); }
  setRatio(next);
}
const clock = new THREE.Clock();
let tick = 0;
renderer.setAnimationLoop(() => {
  if (pace === 2 && (tick++ & 1)) return;            // the second gear: every other vsync
  const raw = clock.getDelta(), dt = Math.min(0.05, raw);
  adapt(raw);
  if (pass.mode === 'free') controls.update(); else frame(dt);
  renderer.render(scene, camera);
});
window.moon = { world: world.id, get mode() { return pass.mode; }, setMode, jump: s => { pass.t = s; }, heightAt, radiusAt, vOrbit, get seed() { return seed; }, get boxes() { return boxes.children.length; },
  get litBoxes() { return boxes.children.filter(b => b.visible).length; }, get hud() { return $('mn-hud').textContent; }, camera,
  get pixelRatio() { return pr; }, get pace() { return pace; }, get baked() { return uniforms.uBaked.value === 1; }, uniforms };
