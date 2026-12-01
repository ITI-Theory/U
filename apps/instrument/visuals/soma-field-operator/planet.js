// planet.js: THE WORLDS, phase 2 (planet.html; ISS-148): made-up planets from their specs in registry/worlds.yaml, in
// SpaceEngine's vocabulary. A Terra-class planet (T-2): continents and seas from noise, the eight-colour table by height,
// a climate from the latitude, the season's sun and the height (ice caps and snow that move with the season, dry belts
// outside the tropics, land browning in the winter hemisphere), cloud layers drifting in bands by latitude with storm
// swirls (weather), and an atmosphere's rim, blue by day, reddening at the terminator. A GasGiant (T-3): bands that turn at
// their own speeds, storms, rings with the planet's shadow across them. Seasons follow the tilt (Obliquity): the sun's
// latitude is the tilt times the sine of the year's phase. Abstract by rule: no real body, no real maps.
// URL: planet.html?world=t2|t3[&season=0..1][&seed=N][&quality=low]

import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { worlds } from './generated/app-data.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const world = worlds.find(w => w.id === (params.get('world') ?? 't2')) ?? worlds.find(w => w.class === 'Terra');
const S = world.surface;
const TERRA = world.class !== 'GasGiant';
const LOW = params.get('quality') === 'low';
const TILT = (world.Obliquity ?? 0) * Math.PI / 180;
let seed = Number(params.get('seed') ?? S.Randomize);
const seedOff = n => new THREE.Vector3(((n * 0.1371) % 1) * 97, ((n * 0.2713) % 1) * 97, ((n * 0.4199) % 1) * 97);
const v3 = a => new THREE.Vector3(...(a ?? [1, 1, 1]));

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
  for (int i = 0; i < 8; i++) { if (float(i) >= oct) break; s += a * vnoise(p); p = p * 2.03 + vec3(1.7, 9.2, 3.1); a *= 0.5; }
  return s;
}
vec3 rotY(vec3 p, float a) { float c = cos(a), s = sin(a); return vec3(c * p.x + s * p.z, p.y, -s * p.x + c * p.z); }
`;
const VERT = `
varying vec3 vP; varying vec3 vWN; varying vec3 vWPos;
void main() {
  vP = position;
  vWN = normalize(mat3(modelMatrix) * normal);
  vec4 w = modelMatrix * vec4(position, 1.0); vWPos = w.xyz;
  gl_Position = projectionMatrix * viewMatrix * w;
}`;

// the scene: a tilted frame (the axis), and in it the spinning planet
const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
renderer.setPixelRatio(LOW ? 1 : Math.min(2, devicePixelRatio));
renderer.setSize(innerWidth, innerHeight);
$('pl-view').appendChild(renderer.domElement);
const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(36, innerWidth / innerHeight, 0.01, 4000);
camera.position.set(0, 0.9, TERRA ? 3.6 : 6.2);
const controls = new OrbitControls(camera, renderer.domElement);
controls.minDistance = 1.25; controls.enableDamping = true;
addEventListener('resize', () => { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); renderer.setSize(innerWidth, innerHeight); });
const tilted = new THREE.Group(); tilted.rotation.z = TILT; scene.add(tilted);
const spinning = new THREE.Group(); tilted.add(spinning);
{
  const n = 3000, pos = new Float32Array(n * 3);
  for (let i = 0; i < n; i++) { const v = new THREE.Vector3().randomDirection().multiplyScalar(1800); pos.set([v.x, v.y, v.z], i * 3); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  scene.add(new THREE.Points(g, new THREE.PointsMaterial({ color: 0xbfd4ff, size: 1.3, sizeAttenuation: false })));
}

const common = { uSeedOff: { value: seedOff(seed) }, uSunObj: { value: new THREE.Vector3(1, 0, 0) }, uCamObj: { value: new THREE.Vector3() }, uTime: { value: 0 } };
const seg = LOW ? 96 : 256;
let planetMat, cloudMat = null, atmo = null, rings = null;

if (TERRA) {
  planetMat = new THREE.ShaderMaterial({
    uniforms: { ...common, uDelta: { value: 0 }, uMainFreq: { value: S.mainFreq }, uSea: { value: S.seaLevel }, uMontesFreq: { value: S.montesFreq },
      uMontesMagn: { value: S.montesMagn }, uTropic: { value: S.tropicLatitude }, uIce: { value: S.icecapLatitude }, uSnow: { value: S.snowLevel },
      cSea: { value: v3(S.colorSea) }, cShelf: { value: v3(S.colorShelf) }, cBeach: { value: v3(S.colorBeach) }, cDesert: { value: v3(S.colorDesert) },
      cLow: { value: v3(S.colorLowland) }, cUp: { value: v3(S.colorUpland) }, cRock: { value: v3(S.colorRock) }, cSnow: { value: v3(S.colorSnow) } },
    vertexShader: VERT,
    fragmentShader: `precision highp float;
${NOISE}
uniform vec3 uSunObj, uCamObj; uniform float uDelta, uMainFreq, uSea, uMontesFreq, uMontesMagn, uTropic, uIce, uSnow;
uniform vec3 cSea, cShelf, cBeach, cDesert, cLow, cUp, cRock, cSnow;
varying vec3 vP;
float height(vec3 p) {
  float h = fbm(p * uMainFreq, ${LOW ? '5.0' : '8.0'});
  float ridge = pow(1.0 - abs(2.0 * vnoise(p * uMontesFreq) - 1.0), 3.0) * uMontesMagn;
  return h + ridge * smoothstep(uSea, uSea + 0.08, h) * 0.5;
}
void main() {
  vec3 p = normalize(vP);
  float h = height(p);
  float lat = asin(clamp(p.y, -1.0, 1.0));
  // the climate: insolation by latitude from the season's sun, colder with height
  float land = smoothstep(uSea - 0.002, uSea + 0.002, h);
  // the ice edge moves a fraction of the tilt over the year (the sea's and the land's heat lag); the land's colour follows
  // the whole season
  float temp = cos(lat - 0.35 * uDelta) - 0.9 * max(0.0, h - uSea);
  float iceT = cos(asin(uIce));                                // the ice caps' edge at the equinox
  float ice = 1.0 - smoothstep(iceT - 0.03, iceT + 0.03, temp);
  float winter = 1.0 - smoothstep(0.55, 0.85, cos(lat - uDelta));
  // the colours: the sea by depth, the land by height, the dry belts outside the tropics
  vec3 sea = mix(cShelf, cSea, smoothstep(0.0, 0.1, uSea - h));
  float alt = (h - uSea) / max(0.001, 1.0 - uSea);
  vec3 col = mix(cLow, cUp, smoothstep(0.08, 0.32, alt));
  float dry = exp(-pow((abs(lat) - asin(uTropic) - 0.12) / 0.16, 2.0)) * smoothstep(0.35, 0.65, vnoise(p * 3.0 + 7.0));
  col = mix(col, cDesert, dry * (1.0 - smoothstep(0.3, 0.5, alt)));
  col = mix(col, cDesert * 0.85, winter * 0.45 * (1.0 - dry));     // the land browns in winter
  col = mix(col, cRock, smoothstep(0.42, 0.6, alt));
  col = mix(col, cBeach, 1.0 - smoothstep(0.0, 0.015, alt));
  float snow = max(ice, smoothstep(uSnow - 0.05, uSnow + 0.05, alt + (0.9 - temp) * 0.5));
  col = mix(col, cSnow, snow);
  vec3 base = mix(sea, col, land);
  base = mix(base, cSnow * 0.92, ice * (1.0 - land));                // sea ice
  // the light: relief from the height's derivatives, the sun, the sea's glint
  vec3 P = p * (1.0 + 0.012 * max(0.0, h - uSea));
  vec3 N = normalize(cross(dFdx(P), dFdy(P))); if (dot(N, p) < 0.0) N = -N;
  N = normalize(mix(p, N, land));
  float diff = max(dot(N, uSunObj), 0.0);
  vec3 V = normalize(uCamObj - p);
  float spec = pow(max(dot(p, normalize(uSunObj + V)), 0.0), 80.0) * 0.7 * (1.0 - land) * (1.0 - ice);
  vec3 c = base * (diff * 1.05 + 0.025) + vec3(1.0, 0.95, 0.85) * spec;
  gl_FragColor = vec4(pow(c, vec3(1.0 / 2.2)), 1.0);
}`,
  });
  // the clouds: a shell above, drifting in bands by latitude (trade winds, westerlies), with storm swirls
  const C = world.clouds ?? {};
  cloudMat = new THREE.ShaderMaterial({
    uniforms: { ...common, uCov: { value: C.Coverage ?? 0.4 }, uFreq: { value: C.mainFreq ?? 2 }, uSpeed: { value: (C.Velocity ?? 0.03) * 4 } },
    vertexShader: VERT, transparent: true, depthWrite: false,
    fragmentShader: `precision highp float;
${NOISE}
uniform vec3 uSunObj; uniform float uTime, uCov, uFreq, uSpeed;
varying vec3 vP;
void main() {
  vec3 p = normalize(vP);
  float lat = asin(clamp(p.y, -1.0, 1.0));
  float zonal = -cos(3.0 * lat);   // easterlies at the equator, westerlies at 60°, smoothly between (no seam)
  // the weather renews: two fields at staggered phases of a 12 s cycle, cross-faded, so the bands' shear never piles up
  float cyc = uTime / 12.0, pa = fract(cyc), pb = fract(cyc + 0.5);
  float wa = 1.0 - abs(2.0 * pa - 1.0);
  vec3 qa = rotY(p, pa * 12.0 * uSpeed * zonal) + vec3(floor(cyc) * 3.1, 0.0, 0.0);
  vec3 qb = rotY(p, pb * 12.0 * uSpeed * zonal) + vec3(floor(cyc + 0.5) * 3.1 + 1.7, 0.0, 0.0);
  vec3 q = p;
  // three storms: a swirl of the noise round each centre, turning with the hemisphere's sense
  for (int k = 0; k < 3; k++) {
    vec3 c = normalize(vec3(cos(float(k) * 2.1 + 0.4), (float(k) - 1.0) * 0.55 + 0.1, sin(float(k) * 2.1 + 0.4)));
    c = rotY(c, uTime * uSpeed * 0.6);
    float d = distance(p, c);
    float w = exp(-d * d / 0.03) * 4.0 * sign(c.y + 0.0001);
    q = rotY(q, 0.0) + cross(c, q) * w * 0.25;
  }
  vec3 sw = q - p;   // the storms' swirl
  float n = mix(fbm((qb + sw) * uFreq, 6.0), fbm((qa + sw) * uFreq, 6.0), wa);
  float a = smoothstep(1.0 - uCov - 0.12, 1.0 - uCov + 0.18, n);
  float diff = smoothstep(-0.12, 0.35, dot(p, uSunObj));
  gl_FragColor = vec4(vec3(0.97) * (0.08 + 0.92 * diff), a * 0.92);
}`,
  });
  const atmoMat = new THREE.ShaderMaterial({
    uniforms: { uSunT: { value: new THREE.Vector3(1, 0, 0) }, uColor: { value: v3(world.atmosphere?.color ?? [0.35, 0.55, 1]) } },
    vertexShader: VERT, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.BackSide,
    fragmentShader: `precision highp float;
uniform vec3 uSunT, uColor;
varying vec3 vP; varying vec3 vWN; varying vec3 vWPos;
void main() {
  vec3 V = normalize(cameraPosition - vWPos);
  float rim = pow(1.0 - abs(dot(normalize(vWN), V)), 2.2);
  float s = dot(normalize(vP), uSunT);
  vec3 col = mix(vec3(1.0, 0.45, 0.2), uColor, smoothstep(-0.05, 0.35, s));
  gl_FragColor = vec4(col * rim * smoothstep(-0.35, 0.15, s) * 1.4, 1.0);
}`,
  });
  spinning.add(new THREE.Mesh(new THREE.SphereGeometry(1, seg, seg / 2), planetMat));
  spinning.add(new THREE.Mesh(new THREE.SphereGeometry(1 + (C.Height ?? 8) / world.radius_km * 30, seg, seg / 2), cloudMat));
  atmo = new THREE.Mesh(new THREE.SphereGeometry(1.045, 96, 48), atmoMat);
  tilted.add(atmo);
} else {
  planetMat = new THREE.ShaderMaterial({
    uniforms: { ...common, uZones: { value: S.stripeZones }, uFluct: { value: S.stripeFluct }, uTwist: { value: S.stripeTwist },
      uStorm: { value: S.cycloneMagn }, uStorms: { value: Math.round(2 + 6 * (S.cycloneDensity ?? 0.5)) },
      uLayers: { value: [0, 1, 2, 3, 4, 5, 6, 7].map(i => v3(S[`colorLayer${i}`])) } },
    vertexShader: VERT,
    fragmentShader: `precision highp float;
${NOISE}
uniform vec3 uSunObj; uniform float uTime, uZones, uFluct, uTwist, uStorm, uStorms; uniform vec3 uLayers[8];
varying vec3 vP;
void main() {
  vec3 p = normalize(vP);
  float lat = asin(clamp(p.y, -1.0, 1.0));
  // each band turns at its own speed, east and west by turns
  vec3 q = rotY(p, uTime * 0.04 * sin(lat * uZones));
  float warp = fbm(q * 4.0 + vec3(0.0, 0.0, uTime * 0.005), 6.0);
  float v = lat / 3.14159 * uZones + uFluct * (warp - 0.5) * 1.6 + uTwist * 0.25 * sin(atan(q.z, q.x) * 2.0 + lat * 3.0);
  // the storms: ovals turning in their bands
  float bright = 0.0;
  for (int k = 0; k < 8; k++) {
    if (float(k) >= uStorms) break;
    float sl = (hash13(vec3(float(k), 3.0, 7.0)) - 0.5) * 1.8;
    float sp = hash13(vec3(float(k), 5.0, 1.0)) * 6.283 + uTime * 0.04 * sin(sl * uZones);
    vec3 c = vec3(cos(sl) * cos(sp), sin(sl), cos(sl) * sin(sp));
    float r = 0.05 + 0.12 * hash13(vec3(float(k), 9.0, 2.0)) * uStorm;
    float d = distance(p, c) / r;
    float in_ = exp(-d * d);
    v += in_ * 0.35 * sin(atan(p.y - c.y, dot(p - c, normalize(vec3(-c.z, 0.0, c.x)))) * 2.0 + d * 6.0);
    bright += in_ * (k == 0 ? 0.0 : 0.25);
  }
  float f = fract(v * 0.5) * 8.0;
  int i0 = int(floor(f)) & 7; int i1 = (i0 + 1) & 7;
  vec3 col = mix(uLayers[i0], uLayers[i1], smoothstep(0.2, 0.8, fract(f)));
  col = mix(col, vec3(0.95, 0.9, 0.85), bright);
  float diff = max(dot(p, uSunObj), 0.0);
  vec3 c = col * (pow(diff, 0.85) * 1.05 + 0.02);
  gl_FragColor = vec4(pow(c, vec3(1.0 / 2.2)), 1.0);
}`,
  });
  spinning.add(new THREE.Mesh(new THREE.SphereGeometry(1, seg, seg / 2), planetMat));
  const R = world.rings ?? { InnerRadius: 1.4, OuterRadius: 2.2, color: [0.8, 0.75, 0.65] };
  const ringMat = new THREE.ShaderMaterial({
    uniforms: { ...common, uSunT: { value: new THREE.Vector3(1, 0, 0) }, uIn: { value: R.InnerRadius }, uOut: { value: R.OuterRadius }, uColor: { value: v3(R.color) } },
    vertexShader: `varying vec3 vT; void main() { vT = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }`,
    transparent: true, depthWrite: false, side: THREE.DoubleSide,
    fragmentShader: `precision highp float;
${NOISE}
uniform vec3 uSunT, uColor; uniform float uIn, uOut;
varying vec3 vT;
void main() {
  // the ring plane is the planet's equator: (x, z) in the tilted frame
  vec3 P = vec3(vT.x, 0.0, -vT.y);
  float r = length(P.xz);
  float t = (r - uIn) / (uOut - uIn);
  float bands = 0.45 + 0.55 * vnoise(vec3(r * 38.0, 0.0, 0.0)) * vnoise(vec3(r * 9.0, 1.0, 0.0));
  float gap = smoothstep(0.0, 0.02, abs(t - 0.62) - 0.025);           // a gap, as rings have
  float alpha = bands * gap * smoothstep(0.0, 0.03, t) * smoothstep(1.0, 0.97, t) * 0.85;
  // the planet's shadow: the planet between this point and the sun
  float along = dot(P, uSunT);
  float shadow = (along < 0.0 && length(P - along * uSunT) < 1.0) ? 0.12 : 1.0;
  gl_FragColor = vec4(uColor * bands * shadow, alpha);
}`,
  });
  rings = new THREE.Mesh(new THREE.RingGeometry(R.InnerRadius, R.OuterRadius, 256, 1), ringMat);
  rings.rotation.x = -Math.PI / 2;
  tilted.add(rings);
}

// the season, the spin, the clock
const state = { season: Number(params.get('season') ?? 0.25), year: false, spin: true, clouds: true, rot: 0, time: 0 };
const sunTilted = () => {
  const delta = TILT * Math.sin(2 * Math.PI * state.season);
  const az = (world.sun?.azimuth ?? 210) * Math.PI / 180;
  return { delta, L: new THREE.Vector3(Math.cos(delta) * Math.sin(az), Math.sin(delta), Math.cos(delta) * Math.cos(az)).normalize() };
};
function seasonName(delta) {
  const d = delta / Math.max(1e-6, TILT);
  if (TILT < 0.01) return 'no seasons (no tilt)';
  if (d > 0.7) return 'northern summer, southern winter';
  if (d < -0.7) return 'northern winter, southern summer';
  return Math.cos(2 * Math.PI * state.season) > 0 ? 'northern autumn, southern spring' : 'northern spring, southern autumn';
}
function frame(dt) {
  state.time += dt;
  if (state.spin) state.rot += dt * (2 * Math.PI / 40);
  if (state.year) { state.season = (state.season + dt / 30) % 1; $('pl-season').value = state.season; }
  spinning.rotation.y = state.rot;
  const { delta, L } = sunTilted();
  common.uSunObj.value.copy(L).applyAxisAngle(new THREE.Vector3(0, 1, 0), -state.rot);
  scene.updateMatrixWorld();
  const inv = new THREE.Matrix4().copy(spinning.matrixWorld).invert();
  common.uCamObj.value.copy(camera.position).applyMatrix4(inv);
  common.uTime.value = state.time;
  if (TERRA) { planetMat.uniforms.uDelta.value = delta; atmo.material.uniforms.uSunT.value.copy(L); }
  else rings.material.uniforms.uSunT.value.copy(L);
  if (cloudMat) cloudMat.visible = state.clouds;
  const deg = x => (x * 180 / Math.PI).toFixed(1);
  const iceEdge = TERRA ? Math.acos(Math.max(-1, Math.min(1, Math.cos(Math.asin(S.icecapLatitude))))) * 180 / Math.PI : 0;
  $('pl-hud').textContent = `${world.class.toUpperCase()} · ${world.radius_km.toLocaleString()} km\nTILT ${world.Obliquity}° · DAY ${world.RotationPeriod} h · YEAR ${world.Period} y\n`
    + `SEASON ${(state.season * 100).toFixed(0)}% of the year\nTHE SUN OVER ${deg(delta)}°\n${seasonName(delta).toUpperCase()}`
    + (TERRA ? `\nICE CAPS FROM ~${iceEdge.toFixed(0)}° (EQUINOX)` : `\n${S.stripeZones} BANDS · ${Math.round(2 + 6 * (S.cycloneDensity ?? 0.5))} STORMS`);
}

$('pl-name').textContent = `${world.name}${seed !== S.Randomize ? `, seed ${seed}` : ''}`;
$('pl-sub').textContent = `A ${world.class}-class ${world.kind.toLowerCase()} (SpaceEngine's words), generated from its spec (registry/worlds.yaml): no real body. ${world.note}`;
$(`pl-w-${world.id}`)?.classList.add('on');
$('pl-note').textContent = TERRA
  ? 'SEASON moves the sun north and south by the tilt: the ice caps, the snow line and the land\'s colours follow, the winter hemisphere browns. The clouds drift in bands (the trade winds, the westerlies) and turn in storms: the weather. Drag to look round.'
  : 'Each band turns at its own speed, east and west by turns; the storms are ovals carried in their bands. The rings lie in the equator, the planet\'s shadow across them. Drag to look round.';
if (!TERRA) { $('pl-clouds').hidden = true; }
$('pl-season').value = state.season;
$('pl-season').oninput = e => { state.season = Number(e.target.value); state.year = false; $('pl-year').classList.add('off'); };
$('pl-year').onclick = () => { state.year = !state.year; $('pl-year').classList.toggle('off', !state.year); };
$('pl-clouds').onclick = () => { state.clouds = !state.clouds; $('pl-clouds').classList.toggle('off', !state.clouds); };
$('pl-spin').onclick = () => { state.spin = !state.spin; $('pl-spin').classList.toggle('off', !state.spin); };
$('pl-seed').onclick = () => {
  seed = Math.floor(Math.random() * 100000); common.uSeedOff.value.copy(seedOff(seed));
  $('pl-name').textContent = `${world.name}, seed ${seed}`;
  const u = new URL(location.href); u.searchParams.set('seed', seed); history.replaceState(null, '', u);
};

const clock = new THREE.Clock();
renderer.setAnimationLoop(() => {
  const dt = Math.min(0.05, clock.getDelta());
  frame(dt);
  controls.update();
  renderer.render(scene, camera);
});
window.planet = {
  world: world.id, cls: world.class, get season() { return state.season; }, set season(s) { state.season = s; },
  get delta() { return sunTilted().delta; }, get hud() { return $('pl-hud').textContent; }, get seed() { return seed; },
  set spin(on) { state.spin = on; },
};
