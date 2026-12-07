// deep.js: THE WORLDS, phase 3 (deep.html; ISS-148): the deep sky as made-up forms on their levels, from their specs in
// registry/worlds.yaml (d1 to d18; SpaceEngine's words where it has them). Abstract by rule: no real object, but the
// physics underneath is the real one:
//   stars by spectral class (colour from temperature, limb darkening, granulation; the main sequence's typical values;
//     the lifetime ~10 Gyr × M/L), a red giant, a binary on its barycentre;
//   a white dwarf (a sun's mass in an Earth's size), a pulsar (beams sweeping as it spins: a pulse when one crosses
//     you), a black hole ray-traced through Schwarzschild's geometry (the photon's bending, the disc's Doppler beaming,
//     the photon ring), its numbers from its mass;
//   clusters drawn from a mass function and cut at the turn-off for their age (a star lives ~10 Gyr × M^-2.5);
//   nebulae ray-marched as volumes glowing in hydrogen-alpha and oxygen, with dust;
//   galaxies by Hubble type as star fields (bulge, disc, arms, bar, dust; an elliptical's smooth ball; a quasar).
// URL: deep.html?obj=d1..d18[&quality=low][&seed=N]

import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { worlds } from './generated/app-data.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const LOW = params.get('quality') === 'low';
const DEEP = worlds.filter(w => /^d\d+$/.test(w.id));
const obj = DEEP.find(w => w.id === (params.get('obj') ?? 'd1')) ?? DEEP[0];
let seed = Number(params.get('seed') ?? 7);

const G = 6.674e-11, MSUN = 1.989e30, RSUN = 6.957e8, C = 2.998e8, LY = 9.461e15, YEAR = 3.156e7;
const FLOORS = [['stellar', 'STELLAR · LEVEL 14'], ['compact-object', 'COMPACT OBJECTS · LEVEL 15'], ['galactic-disc', 'GALACTIC DISC · LEVEL 16'],
  ['galactic-halo', 'GALACTIC HALO · LEVEL 17'], ['galaxy-cluster', 'GALAXIES · LEVEL 18']];
const fmt = (x, d = 2) => x >= 1e4 || (x < 0.01 && x > 0) ? x.toExponential(d).replace('e+', 'e') : x.toLocaleString(undefined, { maximumFractionDigits: d });

// the main sequence's typical values by class (temperature K, mass, radius and luminosity in suns)
export const MAIN_SEQUENCE = [
  ['O5 V', 42000, 40, 12, 400000], ['B0 V', 30000, 17, 7, 30000], ['B5 V', 15000, 4.5, 3, 700], ['A0 V', 9700, 2.3, 2.0, 40],
  ['A5 V', 8200, 1.9, 1.7, 14], ['F0 V', 7300, 1.6, 1.5, 6], ['F5 V', 6500, 1.3, 1.3, 2.7], ['G0 V', 5900, 1.05, 1.05, 1.3],
  ['G5 V', 5600, 0.93, 0.93, 0.8], ['K0 V', 5200, 0.8, 0.85, 0.45], ['K5 V', 4400, 0.7, 0.72, 0.17], ['M0 V', 3800, 0.55, 0.6, 0.07],
  ['M5 V', 3100, 0.16, 0.2, 0.004], ['M8 V', 2600, 0.09, 0.11, 0.0006],
];
/** The main-sequence lifetime in years: the fuel (∝ M) over the rate it burns (∝ L), the sun's 10 Gyr. */
export const lifetime = (M, L) => 1e10 * M / L;
/** The turn-off: a cluster of this age has lost its stars heavier than this (lifetime ~10 Gyr × M^-2.5). */
export const turnoff = ageYears => (1e10 / ageYears) ** 0.4;
/** A blackbody's colour, roughly (sRGB 0..1), for a temperature in kelvin. */
function bbColour(T) {
  const t = T / 100;
  const r = t <= 66 ? 255 : 329.7 * (t - 60) ** -0.1332;
  const g = t <= 66 ? 99.47 * Math.log(t) - 161.1 : 288.1 * (t - 60) ** -0.0755;
  const b = t >= 66 ? 255 : t <= 19 ? 0 : 138.5 * Math.log(t - 10) - 305.0;
  return [r, g, b].map(x => Math.max(0, Math.min(255, x)) / 255);
}
const msByMass = M => {   // the typical temperature for a main-sequence mass (interpolated in log M)
  const rows = [...MAIN_SEQUENCE].reverse();
  if (M <= rows[0][2]) return rows[0][1];
  for (let i = 1; i < rows.length; i++) if (M <= rows[i][2]) {
    const f = Math.log(M / rows[i - 1][2]) / Math.log(rows[i][2] / rows[i - 1][2]);
    return rows[i - 1][1] * (rows[i][1] / rows[i - 1][1]) ** f;
  }
  return rows.at(-1)[1];
};
function rng(s) { return () => { s |= 0; s = (s + 0x6D2B79F5) | 0; let t = Math.imul(s ^ (s >>> 15), 1 | s); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }
const gauss = r => Math.sqrt(-2 * Math.log(r() + 1e-12)) * Math.cos(2 * Math.PI * r());

const NOISE = /* glsl */`
uniform vec3 uSeedOff;
float hash13(vec3 p3) { p3 = fract((p3 + uSeedOff) * 0.1031); p3 += dot(p3, p3.zyx + 31.32); return fract((p3.x + p3.y) * p3.z); }
float vnoise(vec3 p) {
  vec3 i = floor(p); vec3 f = fract(p); vec3 u = f * f * (3.0 - 2.0 * f);
  float a = hash13(i), b = hash13(i + vec3(1, 0, 0)), c = hash13(i + vec3(0, 1, 0)), d = hash13(i + vec3(1, 1, 0));
  float e = hash13(i + vec3(0, 0, 1)), g = hash13(i + vec3(1, 0, 1)), k = hash13(i + vec3(0, 1, 1)), l = hash13(i + vec3(1, 1, 1));
  return mix(mix(mix(a, b, u.x), mix(c, d, u.x), u.y), mix(mix(e, g, u.x), mix(k, l, u.x), u.y), u.z);
}
float fbm(vec3 p, float oct) {
  float s = 0.0, a = 0.5;
  for (int i = 0; i < 6; i++) { if (float(i) >= oct) break; s += a * vnoise(p); p = p * 2.03 + vec3(1.7, 9.2, 3.1); a *= 0.5; }
  return s;
}
vec3 bb(float T) {
  float t = T / 100.0;
  float r = t <= 66.0 ? 255.0 : 329.7 * pow(t - 60.0, -0.1332);
  float g = t <= 66.0 ? 99.47 * log(t) - 161.1 : 288.1 * pow(t - 60.0, -0.0755);
  float b = t >= 66.0 ? 255.0 : (t <= 19.0 ? 0.0 : 138.5 * log(t - 10.0) - 305.0);
  return pow(clamp(vec3(r, g, b) / 255.0, 0.0, 1.0), vec3(2.2));   // linear
}
`;
const seedOff = n => new THREE.Vector3(((n * 0.1371) % 1) * 97, ((n * 0.2713) % 1) * 97, ((n * 0.4199) % 1) * 97);
const common = { uSeedOff: { value: seedOff(seed) }, uTime: { value: 0 } };

const renderer = new THREE.WebGLRenderer({ antialias: !LOW, preserveDrawingBuffer: true });
renderer.setPixelRatio(LOW ? 1 : Math.min(2, devicePixelRatio));
renderer.setSize(innerWidth, innerHeight);
$('dp-view').appendChild(renderer.domElement);
const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(40, innerWidth / innerHeight, 0.01, 20000);
const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;
addEventListener('resize', () => { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); renderer.setSize(innerWidth, innerHeight); });
const holder = new THREE.Group(); scene.add(holder);

function backgroundStars(n = 2500) {
  const pos = new Float32Array(n * 3);
  for (let i = 0; i < n; i++) { const v = new THREE.Vector3().randomDirection().multiplyScalar(9000); pos.set([v.x, v.y, v.z], i * 3); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  scene.add(new THREE.Points(g, new THREE.PointsMaterial({ color: 0xbfd4ff, size: 1.2, sizeAttenuation: false })));
}
function glowSprite(rgb, scale, opacity = 1) {
  const cv = document.createElement('canvas'); cv.width = cv.height = 128;
  const x = cv.getContext('2d'), gr = x.createRadialGradient(64, 64, 0, 64, 64, 64);
  const c = rgb.map(v => Math.round(v * 255)).join(',');
  gr.addColorStop(0, `rgba(${c},1)`); gr.addColorStop(0.18, `rgba(${c},.55)`); gr.addColorStop(0.5, `rgba(${c},.12)`); gr.addColorStop(1, `rgba(${c},0)`);
  x.fillStyle = gr; x.fillRect(0, 0, 128, 128);
  const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: new THREE.CanvasTexture(cv), blending: THREE.AdditiveBlending, depthWrite: false, transparent: true, opacity }));
  s.scale.setScalar(scale);
  return s;
}

// ---------- stars ----------
function starMaterial(o) {
  return new THREE.ShaderMaterial({
    uniforms: { ...common, uColor: { value: new THREE.Vector3(...bbColour(o.Teff).map(v => v ** 2.2)) }, uGran: { value: o.giant ? 5 : 22 },
      uSpots: { value: o.Teff < 4200 ? 1 : 0 }, uFlare: { value: o.flares ? 1 : 0 }, uSmooth: { value: o.smooth ? 1 : 0 } },
    vertexShader: `varying vec3 vP; varying vec3 vN; varying vec3 vV;
void main() { vP = position; vN = normalize(normalMatrix * normal); vec4 mv = modelViewMatrix * vec4(position, 1.0); vV = -mv.xyz; gl_Position = projectionMatrix * mv; }`,
    fragmentShader: `precision highp float;
${NOISE}
uniform vec3 uColor; uniform float uTime, uGran, uSpots, uFlare, uSmooth;
varying vec3 vP; varying vec3 vN; varying vec3 vV;
void main() {
  vec3 p = normalize(vP);
  float mu = max(dot(normalize(vN), normalize(vV)), 0.0);
  float limb = 1.0 - 0.62 * (1.0 - mu) - 0.12 * (1.0 - mu) * (1.0 - mu);     // limb darkening
  float cells = 1.0 - abs(2.0 * vnoise(p * uGran + vec3(0.0, 0.0, uTime * 0.05)) - 1.0);  // granulation: bright cells, dark lanes
  float gran = mix(0.78 + 0.32 * cells + 0.1 * (fbm(p * uGran * 2.3, 3.0) - 0.5), 1.0, uSmooth);
  float spot = uSpots * smoothstep(0.62, 0.7, fbm(p * 3.0 + 4.0, 4.0)) * 0.65;   // the cool stars' spots
  vec3 c = uColor * limb * gran * (1.0 - spot) * 0.95;
  // a flare: a bright patch flickering on and off
  float fl = uFlare * exp(-pow(distance(p, normalize(vec3(0.5, 0.4, 0.75))) / 0.1, 2.0)) * pow(max(0.0, sin(uTime * 0.7)), 18.0) * 3.0;
  c += vec3(1.0, 0.9, 0.8) * fl;
  c = 1.0 - exp(-c * 1.6);
  gl_FragColor = vec4(pow(c, vec3(1.0 / 2.2)), 1.0);
}`,
  });
}
const visR = R => Math.max(0.35, Math.min(2.4, 1 + 0.42 * Math.log10(R)));
function makeStar(o, r) {
  const g = new THREE.Group();
  const mat = starMaterial(o);
  const mesh = new THREE.Mesh(new THREE.SphereGeometry(r, LOW ? 64 : 128, LOW ? 32 : 64), mat);
  g.add(mesh);
  const halo = glowSprite(bbColour(o.Teff), r * 4.2, 0.9);
  g.add(halo);
  return { g, mesh, mat, halo, setTeff(T, rr) {
    mat.uniforms.uColor.value.set(...bbColour(T).map(v => v ** 2.2));
    halo.material.color.setRGB(1, 1, 1); halo.material.map.dispose();
    const fresh = glowSprite(bbColour(T), rr * 4.2, 0.9); halo.material = fresh.material; halo.scale.setScalar(rr * 4.2);
    mesh.scale.setScalar(rr / r);
  } };
}

// ---------- points (clusters, galaxies) ----------
function starPoints(pos, col, size, blending = THREE.AdditiveBlending, alpha = 1) {
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.BufferAttribute(new Float32Array(pos), 3));
  g.setAttribute('color', new THREE.BufferAttribute(new Float32Array(col), 3));
  g.setAttribute('size', new THREE.BufferAttribute(new Float32Array(size), 1));
  const m = new THREE.ShaderMaterial({
    uniforms: { uScale: { value: innerHeight * 0.5 }, uAlpha: { value: alpha } }, transparent: true, depthWrite: false, blending,
    vertexShader: `attribute float size; attribute vec3 color; varying vec3 vC; uniform float uScale;
void main() { vC = color; vec4 mv = modelViewMatrix * vec4(position, 1.0); gl_PointSize = max(1.0, size * uScale / -mv.z); gl_Position = projectionMatrix * mv; }`,
    fragmentShader: `varying vec3 vC; uniform float uAlpha;
void main() { vec2 d = gl_PointCoord - 0.5; float r = dot(d, d) * 4.0; if (r > 1.0) discard; float a = exp(-r * 3.0);
  gl_FragColor = ${blending === THREE.AdditiveBlending ? 'vec4(vC * a, a)' : 'vec4(vC, a * uAlpha)'}; }`,
  });
  const p = new THREE.Points(g, m); p.frustumCulled = false;
  return p;
}

// ---------- the builders, one per kind ----------
const out = { hud: [], note: '', numbers: {}, update: () => {}, controls: [] };

function buildStar(o) {
  backgroundStars();
  const r = visR(o.RadSol);
  const s = makeStar(o, r);
  holder.add(s.g);
  camera.position.set(0, 0.6, r * 4.2 + 2);
  const show = (cls, T, M, R, L, slider) => {
    const g = Math.log10(G * M * MSUN / (R * RSUN) ** 2 * 100);
    out.hud = [`${o.giant ? 'GIANT' : 'STAR'} · CLASS ${cls}${slider ? ' (THE SLIDER\'S: TYPICAL VALUES)' : ''}`, `TEMPERATURE ${fmt(T, 0)} K`,
      `MASS ${fmt(M)} M☉ · RADIUS ${fmt(R)} R☉`, `LUMINOSITY ${fmt(L, 3)} L☉ · log g ${g.toFixed(2)}`,
      o.giant ? 'OFF THE MAIN SEQUENCE: ITS CORE\'S HYDROGEN SPENT' : `ON THE MAIN SEQUENCE ~${fmt(lifetime(M, L), 1)} YEARS (~10 Gyr × M/L)`];
    out.numbers = { cls, T, M, L, life: lifetime(M, L) };
  };
  show(o.class, o.Teff, o.MassSol, o.RadSol, o.Luminosity);
  if (!o.giant) {
    out.controls.push('dp-ms-l');
    const nearest = MAIN_SEQUENCE.reduce((b, row, i) => Math.abs(Math.log(row[1] / o.Teff)) < Math.abs(Math.log(MAIN_SEQUENCE[b][1] / o.Teff)) ? i : b, 0);
    $('dp-ms').value = nearest; $('dp-ms-v').textContent = MAIN_SEQUENCE[nearest][0];
    $('dp-ms').oninput = e => {
      const [cls, T, M, R, L] = MAIN_SEQUENCE[Number(e.target.value)];
      $('dp-ms-v').textContent = cls;
      s.setTeff(T, visR(R)); s.mat.uniforms.uSpots.value = T < 4200 ? 1 : 0;
      show(cls, T, M, R, L, true);
    };
  }
  out.note = o.giant
    ? 'A red giant: the convection cells (the granulation) as wide as continents of a planet, the edge dimmer than the centre (limb darkening: you see cooler, higher gas at the edge). Its colour is its temperature.'
    : 'Its colour is its temperature (a blackbody\'s): blue-white is hot, red is cool. The edge is dimmer than the centre (limb darkening); the surface boils in granules. ALONG THE MAIN SEQUENCE runs from the hot, heavy, short-lived O stars to the cool, light, long-lived M dwarfs.';
  out.update = dt => { s.mesh.rotation.y += dt * 0.04; };
}

function buildBinary(o) {
  backgroundStars();
  const [a, b] = o.components, M = a.MassSol + b.MassSol, sep = 6;
  const r1 = sep * b.MassSol / M, r2 = sep * a.MassSol / M;
  const s1 = makeStar({ ...a }, visR(a.RadSol) * 0.55), s2 = makeStar({ ...b }, visR(b.RadSol) * 0.55);
  holder.add(s1.g, s2.g);
  for (const rr of [r1, r2]) {
    const pts = Array.from({ length: 129 }, (_, i) => new THREE.Vector3(Math.cos(i / 128 * 2 * Math.PI) * rr, 0, Math.sin(i / 128 * 2 * Math.PI) * rr));
    holder.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts), new THREE.LineBasicMaterial({ color: 0x5c8a74, transparent: true, opacity: 0.6 })));
  }
  const cross = new THREE.LineSegments(new THREE.BufferGeometry().setFromPoints([new THREE.Vector3(-0.25, 0, 0), new THREE.Vector3(0.25, 0, 0), new THREE.Vector3(0, 0, -0.25), new THREE.Vector3(0, 0, 0.25)]),
    new THREE.LineBasicMaterial({ color: 0xff4fd8 }));
  holder.add(cross);
  camera.position.set(0, 6, 11);
  const P = Math.sqrt(o.separation_AU ** 3 / M);
  out.hud = [`A BINARY · ${a.class} + ${b.class}`, `MASSES ${a.MassSol} + ${b.MassSol} M☉ · APART ${o.separation_AU} AU`,
    `PERIOD ${fmt(P, 1)} YEARS (KEPLER: √(a³/M))`, `THE BARYCENTRE (+) ${fmt(o.separation_AU * b.MassSol / M, 2)} AU FROM THE HEAVIER`];
  out.numbers = { P, ratio: r2 / r1 };
  out.note = 'Two stars round their common centre of mass, the barycentre (+): each on its own circle, the lighter one on the wider, both with the same period, always opposite. One orbit here takes twenty seconds; its real period is shown.';
  let ph = 0;
  out.update = dt => {
    ph += dt * 2 * Math.PI / 20;
    s1.g.position.set(-Math.cos(ph) * r1, 0, -Math.sin(ph) * r1);
    s2.g.position.set(Math.cos(ph) * r2, 0, Math.sin(ph) * r2);
    s1.mesh.rotation.y += dt * 0.1; s2.mesh.rotation.y += dt * 0.1;
  };
}

function buildWhiteDwarf(o) {
  backgroundStars();
  const s = makeStar({ ...o, smooth: true }, 0.5);
  holder.add(s.g);
  const earthR = 0.5 * 5900 / (o.RadSol * RSUN / 1000);
  const planet = new THREE.Mesh(new THREE.SphereGeometry(earthR, 48, 24), new THREE.MeshBasicMaterial({ color: 0x3f74c8, wireframe: true, transparent: true, opacity: 0.5 }));
  planet.position.set(1.6, 0, 0); holder.add(planet);
  camera.position.set(0.4, 0.5, 4.2);
  const R = o.RadSol * RSUN, rho = o.MassSol * MSUN / (4 / 3 * Math.PI * R ** 3), spoon = rho * 5e-6;
  out.hud = [`A WHITE DWARF · CLASS ${o.class}`, `TEMPERATURE ${fmt(o.Teff, 0)} K`, `MASS ${o.MassSol} M☉ IN A RADIUS OF ${fmt(R / 1000, 0)} km`,
    `DENSITY ${fmt(rho, 1)} kg/m³: A TEASPOON WEIGHS ${fmt(spoon / 1000, 1)} TONNES`, `BESIDE IT, A PLANET LIKE T-2, TO SCALE (WIRE)`];
  out.numbers = { spoon };
  out.note = 'What a star like T-0 leaves when its fuel is spent: the core, a sun\'s mass squeezed to an Earth\'s size, held up by its electrons refusing to crowd (degeneracy pressure). No fusion: it only cools, white to red to dark, over billions of years.';
  out.update = dt => { s.mesh.rotation.y += dt * 0.05; };
}

function buildPulsar(o) {
  backgroundStars();
  const spin = new THREE.Group(); holder.add(spin);
  const ns = makeStar({ Teff: 400000, smooth: true }, 0.35); spin.add(ns.g); ns.halo.scale.setScalar(1.4);
  const mag = new THREE.Group(); mag.rotation.z = o.tilt * Math.PI / 180; spin.add(mag);
  const beamMat = new THREE.ShaderMaterial({
    uniforms: {}, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide,
    vertexShader: 'varying float vY; void main() { vY = position.y; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
    fragmentShader: 'varying float vY; void main() { float f = clamp((vY + 4.5) / 9.0, 0.0, 1.0); gl_FragColor = vec4(vec3(0.55, 0.75, 1.0) * f * 0.55, f); }',
  });
  for (const s of [1, -1]) {
    const cone = new THREE.Mesh(new THREE.ConeGeometry(0.9, 9, 32, 1, true), beamMat);
    cone.position.y = s * 4.85; if (s > 0) cone.rotation.x = Math.PI;
    mag.add(cone);
  }
  for (const L of [0.8, 1.4, 2.4]) for (let k = 0; k < 8; k++) {   // the dipole's field lines, r = L sin²θ
    const phi = k / 8 * 2 * Math.PI, pts = [];
    for (let i = 0; i <= 64; i++) { const th = 0.05 + i / 64 * (Math.PI - 0.1), r = L * Math.sin(th) ** 2; if (r < 0.36) continue; pts.push(new THREE.Vector3(r * Math.sin(th) * Math.cos(phi), r * Math.cos(th), r * Math.sin(th) * Math.sin(phi))); }
    mag.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts), new THREE.LineBasicMaterial({ color: 0x4f7cff, transparent: true, opacity: 0.35 })));
  }
  camera.position.set(5.8, 9.7, 5.8);   // on the beams' cone (40° from the spin axis), so they sweep across you
  const R = o.radius_km * 1000, M = o.MassSol * MSUN;
  const vesc = Math.sqrt(2 * G * M / R) / C, veq = 2 * Math.PI * R / o.period_s / 1000, rho = M / (4 / 3 * Math.PI * R ** 3), g = G * M / R ** 2;
  out.numbers = { vesc, spoon: rho * 5e-6, pulses: 0 };
  out.controls.push('dp-slow-l');
  const slowed = () => 10 ** Number($('dp-slow').value);
  const label = () => { $('dp-slow-v').textContent = `×${fmt(slowed(), 0)}`; };
  $('dp-slow').oninput = label; label();
  let lit = false, flash = 0;
  out.update = dt => {
    spin.rotation.y += dt * 2 * Math.PI / (o.period_s * slowed());
    const axis = new THREE.Vector3(0, 1, 0).applyQuaternion(mag.getWorldQuaternion(new THREE.Quaternion()));
    const toCam = camera.position.clone().normalize();
    const on = Math.abs(axis.dot(toCam)) > Math.cos(14 * Math.PI / 180);
    if (on && !lit) { out.numbers.pulses++; flash = 1; }
    lit = on;
    flash = Math.max(0, flash - dt * 4); $('dp-flash').style.opacity = flash.toFixed(2);
    out.hud = [`A PULSAR · A NEUTRON STAR · ${o.MassSol} M☉ IN ${o.radius_km} km`, `SPIN ${fmt(1 / o.period_s, 1)} TIMES A SECOND (HERE SLOWED ×${fmt(slowed(), 0)})`,
      `ITS EQUATOR MOVES AT ${fmt(veq, 0)} km/s · ESCAPE ${(vesc).toFixed(2)} c`, `SURFACE GRAVITY ${fmt(g / 9.81, 1)} g`,
      `A TEASPOON WEIGHS ${fmt(rho * 5e-6 / 1000, 1)} TONNES`, `${on ? '● PULSE' : '○'} · PULSES SEEN ${out.numbers.pulses}`];
  };
  out.note = 'A neutron star: a star\'s core crushed past the white dwarf\'s limit, a city\'s width holding more than a sun. Its magnetic axis is tilted from its spin axis, so the two beams from its poles sweep round like a lighthouse\'s: each time one crosses you, a pulse. SLOWED lets you see the turn; at ×1 it is a buzz.';
}

function buildBlackHole(o) {
  // a full-screen quad, ray-traced: units of the Schwarzschild radius r_s = 1 (photon sphere 1.5, innermost stable orbit 3)
  const mat = new THREE.ShaderMaterial({
    uniforms: { ...common, uCam: { value: new THREE.Vector3() }, uRot: { value: new THREE.Matrix3() }, uTanHalf: { value: 1 }, uAspect: { value: 1 },
      uIn: { value: o.disc.inner }, uOut: { value: o.disc.outer }, uSteps: { value: LOW ? 150 : 380 } },
    depthTest: false, depthWrite: false,
    vertexShader: 'varying vec2 vUv; void main() { vUv = uv; gl_Position = vec4(position.xy, 0.0, 1.0); }',
    fragmentShader: `precision highp float;
${NOISE}
uniform vec3 uCam; uniform mat3 uRot; uniform float uTanHalf, uAspect, uTime, uIn, uOut; uniform int uSteps;
varying vec2 vUv;
vec3 sky(vec3 d) {
  vec3 c = vec3(0.0);
  vec3 g = floor(d * 180.0); float h = hash13(g);
  if (h > 0.996) c += vec3(0.8, 0.85, 1.0) * (h - 0.996) * 250.0 * smoothstep(0.5, 0.1, length(fract(d * 180.0) - 0.5));
  c += vec3(0.35, 0.3, 0.45) * 0.06 * exp(-d.y * d.y * 18.0) * fbm(d * 6.0, 4.0);
  return c;
}
vec3 disc(vec3 q, vec3 v) {
  float r = length(q.xz);
  float T = pow(r / uIn, -0.75) * pow(max(0.0, 1.0 - sqrt(uIn / r)), 0.25);     // the thin disc's temperature
  float beta = sqrt(0.5 / r);                                                   // its orbital speed, in c
  vec3 t = normalize(vec3(-q.z, 0.0, q.x));
  vec3 n = -normalize(v);                                                       // towards the observer
  float g = sqrt(1.0 - beta * beta) / (1.0 - beta * dot(t, n)) * sqrt(1.0 - 1.0 / r);   // Doppler and gravity
  float phi = atan(q.z, q.x);
  float turb = 0.55 + 0.9 * fbm(vec3(r * 2.2, phi * 3.0 - uTime * beta * 1.5, 0.0), 4.0);
  vec3 col = bb(clamp(7000.0 * T * g * 1.4, 1200.0, 40000.0));
  return col * pow(g, 4.0) * T * 0.9 * turb;
}
void main() {
  vec2 uv = vUv * 2.0 - 1.0;
  vec3 v = normalize(uRot * vec3(uv.x * uTanHalf * uAspect, uv.y * uTanHalf, -1.0));
  vec3 p = uCam;
  float h2 = dot(cross(p, v), cross(p, v));
  vec3 col = vec3(0.0); float acc = 0.0;
  for (int i = 0; i < 600; i++) {
    if (i >= uSteps) break;
    float r = length(p);
    float dt = clamp(0.05 * r, 0.015, 1.0);
    v += -1.5 * h2 * p / pow(r, 5.0) * dt;                       // the photon's bending in Schwarzschild's geometry
    vec3 pn = p + v * dt;
    if (p.y * pn.y < 0.0) {
      vec3 q = mix(p, pn, p.y / (p.y - pn.y));
      float rq = length(q.xz);
      if (rq > uIn && rq < uOut) { float a = 0.92 * smoothstep(uOut, uOut - 2.0, rq); col += (1.0 - acc) * disc(q, v) * a; acc += (1.0 - acc) * a; }
    }
    p = pn;
    if (length(p) < 1.0) { acc = 1.0; break; }
    if (length(p) > 80.0 && dot(p, v) > 0.0) { col += (1.0 - acc) * sky(normalize(v)); break; }
  }
  col = 1.0 - exp(-col * 1.2);
  gl_FragColor = vec4(pow(col, vec3(1.0 / 2.2)), 1.0);
}`,
  });
  const quad = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), mat); quad.frustumCulled = false;
  scene.add(quad);
  camera.position.set(0, 2.6, 26); controls.minDistance = 6; controls.maxDistance = 80;
  const rs = 2 * G * o.MassSol * MSUN / C ** 2, isco = 3 * rs;
  const Pisco = 2 * Math.PI * Math.sqrt(isco ** 3 / (G * o.MassSol * MSUN));
  out.hud = [`A BLACK HOLE · ${o.MassSol} M☉`, `THE HORIZON (r_s) ${fmt(rs / 1000, 1)} km`, `THE PHOTON SPHERE ${fmt(1.5 * rs / 1000, 1)} km (LIGHT IN ORBIT)`,
    `THE DISC'S INNER EDGE ${fmt(isco / 1000, 1)} km: ONE TURN IN ${fmt(Pisco * 1000, 1)} ms`, `THE DISC'S INNER EDGE MOVES AT ${(Math.sqrt(1 / 6)).toFixed(2)} c`];
  out.numbers = { rs, Pisco };
  out.note = 'Ray-traced through Schwarzschild\'s geometry: each pixel\'s light bent by the hole\'s gravity. So the far side of the disc is seen above and below the hole, a thin ring of light hugs the shadow (light that circled it), and the side turning towards you is brighter and bluer (Doppler beaming), the other dimmer and redder. Drag to change the angle.';
  out.update = () => {
    mat.uniforms.uCam.value.copy(camera.position);
    mat.uniforms.uRot.value.setFromMatrix4(camera.matrixWorld);
    mat.uniforms.uTanHalf.value = Math.tan(camera.fov * Math.PI / 360); mat.uniforms.uAspect.value = camera.aspect;
  };
}

function buildCluster(o) {
  backgroundStars();
  const r = rng(seed), age = o.age_Myr ? o.age_Myr * 1e6 : o.age_Gyr * 1e9, to = turnoff(age);
  const N = o.type === 'Open' ? o.stars : (LOW ? 9000 : 30000);
  const pos = [], col = [], size = [];
  let giants = 0, gone = 0, hb = 0;
  const alpha = 2.35, mmin = 0.15, mmax = 12;
  while (pos.length / 3 < N) {
    const M = (mmin ** (1 - alpha) + r() * (mmax ** (1 - alpha) - mmin ** (1 - alpha))) ** (1 / (1 - alpha));
    let T, L, s;
    if (M <= to) { T = msByMass(M); L = M ** 3.5; s = 0.06 + 0.05 * Math.min(4, L) ** 0.35; }
    else if (M <= to * 1.07) { T = 4000 + 500 * r(); L = 300 * M; s = 0.16; giants++; }      // just past the turn-off: red giants
    else if (o.type === 'Globular' && M <= to * 1.15) { T = 11000 + 4000 * r(); L = 50; s = 0.11; hb++; }   // the horizontal branch
    else { gone++; continue; }
    let x, y, z;
    if (o.type === 'Open') { const sig = 1.5 * Math.min(1.4, M ** -0.15); x = gauss(r) * sig; y = gauss(r) * sig; z = gauss(r) * sig; }
    else { const u = Math.max(1e-6, r()), rr = Math.min(14, 1.1 / Math.sqrt(u ** (-2 / 3) - 1)); const d = new THREE.Vector3().randomDirection().multiplyScalar(rr); ({ x, y, z } = d); }
    const c = bbColour(T), b = Math.min(1.8, 0.75 + 0.3 * Math.log10(1 + L));
    pos.push(x, y, z); col.push(c[0] * b, c[1] * b, c[2] * b); size.push(s * (o.type === 'Open' ? 3.2 : 2.0));
  }
  holder.add(starPoints(pos, col, size));
  camera.position.set(0, 2, o.type === 'Open' ? 12 : 16);
  out.numbers = { turnoff: to, giants, gone, hb, drawn: N };
  out.hud = [`${o.type.toUpperCase()} CLUSTER · ${o.stars.toLocaleString()} STARS${o.type === 'Globular' ? ` (${N.toLocaleString()} DRAWN)` : ''}`,
    `AGE ${o.age_Myr ? o.age_Myr + ' MILLION' : o.age_Gyr + ' BILLION'} YEARS · ${o.radius_pc} pc ACROSS`,
    `THE TURN-OFF: ${fmt(to, 2)} M☉ (A STAR LIVES ~10 Gyr × M^-2.5)`, `HEAVIER STARS ALREADY GONE · ${giants} JUST PAST IT, NOW GIANTS${hb ? ` · ${hb} ON THE HORIZONTAL BRANCH` : ''}`];
  out.note = o.type === 'Open'
    ? 'Stars born together from one cloud, so all the same age: the heavy ones live fast, so the cluster has already lost its stars above the turn-off (they have exploded or become white dwarfs); a star just past it would be swelling into a red giant (rare among a few hundred). The heavier stars sit nearer the middle (mass segregation). Colours are temperatures.'
    : 'A ball of old stars in the halo: so old that nothing heavier than about the sun is still on the main sequence; the stars just past the turn-off are bright red giants, the next ones the blue horizontal branch. Densest at the centre (a Plummer sphere).';
  out.update = dt => { holder.rotation.y += dt * 0.03; };
}

function buildNebula(o) {
  backgroundStars();
  const type = { Diffuse: 0, Planetary: 1, SNR: 2 }[o.type];
  const mat = new THREE.ShaderMaterial({
    uniforms: { ...common, uCamObj: { value: new THREE.Vector3() }, uType: { value: type }, uSteps: { value: LOW ? 44 : 110 } },
    transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.BackSide,
    vertexShader: 'varying vec3 vO; void main() { vO = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
    fragmentShader: `precision highp float;
${NOISE}
uniform vec3 uCamObj; uniform int uType, uSteps; uniform float uTime;
varying vec3 vO;
const vec3 HA = vec3(1.0, 0.22, 0.32), O3 = vec3(0.22, 0.95, 0.82), SYN = vec3(0.45, 0.6, 1.0);
void sample_(vec3 p, out vec3 e, out float dust) {
  float r = length(p); e = vec3(0.0); dust = 0.0;
  if (uType == 0) {            // an emission nebula: hydrogen outside, oxygen near the hot stars, dust lanes
    float d = fbm(p * 2.3 + 3.0, 5.0) * smoothstep(1.0, 0.25, r);
    d = max(0.0, d - 0.22) * 2.4;
    e = mix(HA, O3, smoothstep(0.55, 0.05, r) * 0.8) * d;
    dust = smoothstep(0.52, 0.72, fbm(p * 3.6 + 9.0, 4.0)) * smoothstep(1.0, 0.4, r) * 3.0;
  } else if (uType == 1) {     // a planetary nebula: a bipolar shell, oxygen inside, hydrogen and nitrogen outside
    vec3 q = p / vec3(1.0, 1.5, 1.0); float rr = length(q) * 1.15;
    float shell = exp(-pow((rr - 0.55) / 0.11, 2.0)) + 0.7 * exp(-pow((rr - 0.82) / 0.13, 2.0)) * smoothstep(0.35, 0.85, abs(p.y));
    float m = 0.55 + 0.7 * fbm(p * 5.0, 4.0);
    e = (mix(O3, HA, smoothstep(0.45, 0.75, rr)) * shell * m + O3 * 0.25 * exp(-rr * rr * 9.0)) * 1.6;
  } else {                     // a supernova remnant: a shell of filaments, a pulsar's wind inside
    float shell = exp(-pow((r - 0.8) / 0.09, 2.0));
    float ridge = 1.0 - abs(2.0 * vnoise(p * 6.5) - 1.0);
    float fil = pow(ridge, 7.0) + 0.5 * pow(1.0 - abs(2.0 * vnoise(p * 13.0 + 5.0) - 1.0), 9.0);
    e = mix(HA, O3, smoothstep(0.4, 0.65, vnoise(p * 2.0 + 1.0))) * shell * (0.15 + 3.0 * fil) * 1.4
      + SYN * exp(-r * r * 7.0) * (0.4 + 0.4 * fbm(p * 4.0, 3.0));
  }
}
void main() {
  vec3 ro = uCamObj, rd = normalize(vO - uCamObj);
  float b = dot(ro, rd), c = dot(ro, ro) - 1.0, disc = b * b - c;
  if (disc < 0.0) discard;
  float t0 = max(0.0, -b - sqrt(disc)), t1 = -b + sqrt(disc);
  float dt = (t1 - t0) / float(uSteps);
  vec3 col = vec3(0.0); float T = 1.0;
  for (int i = 0; i < 160; i++) {
    if (i >= uSteps) break;
    vec3 p = ro + rd * (t0 + (float(i) + 0.5) * dt);
    vec3 e; float dust; sample_(p, e, dust);
    col += T * e * dt * 1.3;
    T *= exp(-dust * dt);
  }
  col = 1.0 - exp(-col * 1.4);
  gl_FragColor = vec4(pow(col, vec3(1.0 / 2.2)), 1.0);
}`,
  });
  const neb = new THREE.Mesh(new THREE.SphereGeometry(1, 64, 32), mat);
  neb.scale.setScalar(4);
  holder.add(neb);
  const r = rng(seed);
  if (o.type === 'Diffuse') for (let i = 0; i < 6; i++) { const s = glowSprite(bbColour(26000 + 10000 * r()), 0.5 + 0.4 * r()); s.position.set(gauss(r) * 0.8, gauss(r) * 0.6, gauss(r) * 0.8); holder.add(s); }
  if (o.type === 'Planetary') holder.add(glowSprite(bbColour(100000), 0.7));
  if (o.type === 'SNR') holder.add(glowSprite(bbColour(400000), 0.45));
  camera.position.set(0, 1.2, o.type === 'Diffuse' ? 11.5 : 15.5);
  const R = o.radius_ly * LY;
  const lines = [`A NEBULA · ${{ Diffuse: 'AN EMISSION NEBULA (H II REGION)', Planetary: 'A PLANETARY NEBULA', SNR: 'A SUPERNOVA REMNANT' }[o.type]}`,
    `RADIUS ${o.radius_ly} LIGHT YEARS`, 'RED: HYDROGEN-ALPHA, 656 nm · TEAL: OXYGEN [O III], 501 nm'];
  if (o.type === 'SNR') { const v = R / (o.age_y * YEAR) / 1000; lines.push(`AGE ${o.age_y} YEARS: IT GREW AT ~${fmt(v, 0)} km/s ON AVERAGE`, 'BLUE INSIDE: THE PULSAR\'S WIND (SYNCHROTRON)'); out.numbers = { v }; }
  if (o.type === 'Planetary') { const age = R / 25000 / YEAR; lines.push(`AT ~25 km/s IT IS ~${fmt(age, 0)} YEARS OLD`, 'THE WHITE DWARF AT ITS CENTRE LIGHTS IT'); out.numbers = { age }; }
  if (o.type === 'Diffuse') lines.push('LIT BY THE HOT YOUNG STARS INSIDE IT; DUST IN FRONT');
  out.hud = lines;
  out.note = { Diffuse: 'Gas lit from inside by hot young stars: their ultraviolet strips the hydrogen\'s electrons, and as they fall back the gas glows red; near the hottest stars doubly ionised oxygen glows teal. Dust absorbs the light in dark lanes. Ray-marched: the glow summed along each line of sight.',
    Planetary: 'Nothing to do with planets (an old name): the outer layers a dying star blew off, lit by the hot white dwarf left at the centre. Oxygen glows teal inside, hydrogen and nitrogen red at the edges; two lobes where the outflow was pinched at the waist.',
    SNR: 'The blast of an exploded star, still racing outwards: a shell of glowing filaments where it ploughs into the gas round it, and inside, the blue glow of electrons spiralling in the field of the pulsar the explosion left.' }[o.type];
  out.update = dt => { holder.rotation.y += dt * 0.03; scene.updateMatrixWorld(); mat.uniforms.uCamObj.value.copy(camera.position).applyMatrix4(new THREE.Matrix4().copy(neb.matrixWorld).invert()); };
}

function buildGalaxy(o) {
  backgroundStars(1200);
  const r = rng(seed), N = LOW ? Math.round(o.stars_shown / 4) : o.stars_shown;
  const pos = [], col = [], size = [], dpos = [], dcol = [], dsize = [];
  const OLD = [1.0, 0.82, 0.6], DISC = [0.95, 0.9, 0.8], YOUNG = [0.55, 0.72, 1.0], HII = [1.0, 0.42, 0.68];
  const GB = LOW ? 2.4 : 1.3, GS = LOW ? 2.4 : 1.6;
  const put = (x, y, z, c, b, s) => { pos.push(x, y, z); col.push(c[0] * b * GB, c[1] * b * GB, c[2] * b * GB); size.push(s * GS); };
  const hern = a => { const u = Math.sqrt(r()); return a * u / (1 - u + 1e-4); };
  const T = o.type;
  if (T.startsWith('E')) {
    const q = 1 - Number(T.slice(1)) / 10;
    for (let i = 0; i < N; i++) { const rr = Math.min(16, hern(2.0)); const d = new THREE.Vector3().randomDirection().multiplyScalar(rr); put(d.x, d.y * q, d.z * (0.5 + q / 2), OLD, 0.28, 0.09); }
  } else if (T === 'Irr') {
    const clumps = Array.from({ length: 7 }, () => [gauss(r) * 3.2, gauss(r) * 0.9, gauss(r) * 3.2, 0.8 + 1.6 * r()]);
    for (let i = 0; i < N; i++) {
      const k = clumps[Math.floor(r() * clumps.length)];
      const x = k[0] + gauss(r) * k[3], y = k[1] + gauss(r) * k[3] * 0.4, z = k[2] + gauss(r) * k[3];
      const u = r();
      if (u < 0.06) put(x, y, z, HII, 0.9, 0.22); else if (u < 0.55) put(x, y, z, YOUNG, 0.45, 0.1); else put(x, y, z, DISC, 0.25, 0.08);
    }
  } else {
    const spiral = T !== 'S0', m = o.arms ?? 2, pitch = (o.pitch ?? 15) * Math.PI / 180, barL = (o.bar ?? 0) * 10;
    const r0 = barL || 1.2, armT = rr => Math.log(rr / r0) / Math.tan(pitch);
    const bulgeF = T === 'S0' ? 0.35 : T.startsWith('SB') ? 0.12 : 0.2, barF = barL ? 0.14 : 0;
    for (let i = 0; i < N; i++) {
      const u = r();
      if (u < bulgeF) { const rr = Math.min(6, hern(T === 'S0' ? 1.1 : 0.8)); const d = new THREE.Vector3().randomDirection().multiplyScalar(rr); put(d.x, d.y * 0.65, d.z, OLD, 0.34, 0.09); continue; }
      if (u < bulgeF + barF) { put((r() * 2 - 1) * barL, gauss(r) * 0.22, gauss(r) * 0.45, OLD, 0.3, 0.09); continue; }
      const rr = Math.min(15, -3.4 * Math.log(r() * r() + 1e-9));
      if (barL && rr < barL * 0.9) { i--; continue; }
      let th = r() * 2 * Math.PI, c = DISC, b = 0.2, s = 0.08;
      if (spiral && rr > r0 * 0.9 && r() < 0.6) {
        const k = Math.floor(r() * m), young = r() < 0.55;
        th = armT(rr) + k * 2 * Math.PI / m + gauss(r) * (young ? 0.16 : 0.32);
        if (young) { c = r() < 0.05 ? HII : YOUNG; b = c === HII ? 0.95 : 0.5; s = c === HII ? 0.24 : 0.1; }
        if (r() < 0.22) { const dth = armT(rr) + k * 2 * Math.PI / m - 0.16 + gauss(r) * 0.06; dpos.push(rr * Math.cos(dth), gauss(r) * 0.05, rr * Math.sin(dth)); dcol.push(0.06, 0.035, 0.02); dsize.push(0.32 * GS); }
      }
      put(rr * Math.cos(th), gauss(r) * 0.12 * (1 + rr / 15), rr * Math.sin(th), c, b, s);
    }
  }
  const stars = starPoints(pos, col, size); holder.add(stars);
  if (dpos.length) { const dust = starPoints(dpos, dcol, dsize, THREE.NormalBlending, 0.55); dust.renderOrder = 2; holder.add(dust); }
  if (o.quasar) {
    holder.add(glowSprite([0.85, 0.9, 1.0], 9, 1)); holder.add(glowSprite([1, 1, 1], 2.2, 1));
    const jp = [], jc = [], js = [];
    for (const sgn of [1, -1]) for (let i = 0; i < (LOW ? 1500 : 4000); i++) {
      const t = r() ** 0.7, y = sgn * (0.4 + 22 * t), knot = 0.6 + 0.8 * Math.max(0, Math.sin(t * 40)) ** 6, w = 0.05 + 0.5 * t;
      jp.push(gauss(r) * w, y, gauss(r) * w); jc.push(0.9 * knot * GB, 1.1 * knot * GB, 1.6 * knot * GB); js.push(0.22 * GS);
    }
    holder.add(starPoints(jp, jc, js));
  }
  camera.position.set(0, T.startsWith('E') ? 5 : 11, 24);
  const fork = { E3: 'THE FORK\'S HANDLE: ELLIPTICALS (E0 ROUND TO E7 FLAT)', E1: 'AN ELLIPTICAL HOST', S0: 'THE FORK\'S JOINT: LENTICULAR', Sb: 'THE UPPER TINE: SPIRALS (Sa TIGHT TO Sc OPEN)', SBc: 'THE LOWER TINE: BARRED SPIRALS', Irr: 'OFF THE FORK: IRREGULAR' }[T];
  out.hud = [`A GALAXY · HUBBLE TYPE ${T}${o.quasar ? ' · A QUASAR' : ''}`, fork, `${(pos.length / 3).toLocaleString()} STARS DRAWN OF ~10^11`,
    T.startsWith('E') || T === 'S0' ? 'OLD STARS: YELLOW-RED; LITTLE GAS, FEW NEW STARS' : 'BLUE: YOUNG STARS · PINK: STAR-FORMING KNOTS · DARK: DUST'];
  if (o.quasar) out.hud.push('THE CORE OUTSHINES ALL ITS STARS: A FEEDING BLACK HOLE', 'TWIN JETS NEAR THE SPEED OF LIGHT');
  if (!T.startsWith('E') && T !== 'Irr') out.hud.push('THE PATTERN TURNS AS A WHOLE (A DENSITY WAVE); ITS STARS PASS THROUGH IT');
  out.numbers = { drawn: pos.length / 3 };
  out.note = o.note;
  out.update = dt => { holder.rotation.y += dt * 0.02; };
}

const BUILD = { Star: buildStar, Barycenter: buildBinary, WhiteDwarf: buildWhiteDwarf, NeutronStar: buildPulsar, BlackHole: buildBlackHole,
  Cluster: buildCluster, Nebula: buildNebula, Galaxy: buildGalaxy };
BUILD[obj.kind](obj);

// the picker, by level
$('dp-pick').innerHTML = FLOORS.map(([f, label]) => {
  const items = DEEP.filter(w => w.floor === f);
  return items.length ? `<div><div class="grp">${label}</div><div class="row">${items.map(w => `<a href="./deep.html?obj=${w.id}" class="${w.id === obj.id ? 'on' : ''}" title="${w.note.replace(/"/g, '&quot;')}">${w.name} · ${short(w)}</a>`).join('')}</div></div>` : '';
}).join('');
function short(w) {
  return ({ Star: () => (w.giant ? 'GIANT' : w.class.split(' ')[0]), Barycenter: () => 'BINARY', WhiteDwarf: () => 'WHITE DWARF', NeutronStar: () => 'PULSAR',
    BlackHole: () => 'BLACK HOLE', Cluster: () => w.type.toUpperCase(), Nebula: () => ({ Diffuse: 'NEBULA', Planetary: 'PLANETARY', SNR: 'REMNANT' }[w.type]),
    Galaxy: () => (w.quasar ? 'QUASAR' : w.type) }[w.kind] ?? (() => w.kind))();
}
$('dp-name').textContent = obj.name;
$('dp-sub').textContent = `${obj.note} Made up from its spec (registry/worlds.yaml): no real object.`;
$('dp-note').textContent = out.note;
for (const id of ['dp-ms-l', 'dp-slow-l']) if (!out.controls.includes(id)) $(id).style.display = 'none';
const state = { spin: true };
$('dp-spin').onclick = () => { state.spin = !state.spin; $('dp-spin').classList.toggle('off', !state.spin); };
$('dp-seed').onclick = () => { const u = new URL(location.href); u.searchParams.set('seed', Math.floor(Math.random() * 100000)); location.href = u.href; };
if (!['Cluster', 'Galaxy', 'Nebula'].includes(obj.kind)) $('dp-seed').style.display = 'none';

const clock = new THREE.Clock();
// the heavy shaders (the ray-traced black hole, the ray-marched nebulae) keep their pace on any GPU: fewer pixels when
// the frame rate falls under ~28, more when there is room (up to the screen's own)
const HEAVY = ['BlackHole', 'Nebula'].includes(obj.kind);
let pr = renderer.getPixelRatio(), frames = 0, tFps = 0;
renderer.setAnimationLoop(() => {
  const dt = Math.min(0.05, clock.getDelta());
  if (HEAVY && !LOW) {
    frames++;
    const now = performance.now();
    if (!tFps) tFps = now;
    if (now - tFps > 1000) {
      const fps = frames * 1000 / (now - tFps); frames = 0; tFps = now;
      const next = fps < 28 ? Math.max(0.35, pr * 0.8) : fps > 50 ? Math.min(Math.min(2, devicePixelRatio), pr * 1.1) : pr;
      if (Math.abs(next - pr) > 0.01) { pr = next; renderer.setPixelRatio(pr); renderer.setSize(innerWidth, innerHeight); }
      out.numbers.fps = fps; out.numbers.pixelRatio = pr;
    }
  }
  common.uTime.value += dt;
  if (state.spin || obj.kind === 'BlackHole' || obj.kind === 'NeutronStar') out.update(dt);
  $('dp-hud').textContent = out.hud.join('\n');
  controls.update();
  renderer.render(scene, camera);
});
window.deep = { id: obj.id, kind: obj.kind, get hud() { return $('dp-hud').textContent; }, get numbers() { return out.numbers; },
  ids: DEEP.map(w => w.id) };
