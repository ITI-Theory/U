// sky.js: THE SKY OVER GLARUS (sky.html; ISS-148, the author, 1 Dec: "the sky over Glarus ... light and air ...
// generate sky ourselves"). Night from a place in the Tectonic Arena Sardona, generated, not photographed:
//   THE MOUNTAINS  the real horizon, each direction's elevation out to 60 km (scripts/sky-prep.py, the Copernicus DEM)
//   THE LIGHT      the towns' glow by Walker's law (1977): towards a town of P people at d km the sky at 45° rises by
//                  I = 0.01 P d^-2.5 over natural; the zenith takes about half (Garstang); LIGHTS scales them all
//   THE AIR        the haze's optical depth τ: the stars dim by k = 1.086 (τ + τ_Rayleigh) magnitudes per airmass; the
//                  visibility is Koschmieder's 3.912/β; haze spreads the towns' light (ours, qualitative)
//   THE STARS      made up, but with the real sky's numbers by brightness, N(<m) ≈ 10^(0.5 m + 0.7) over the whole
//                  sky, crowding to a made-up Milky Way; shown down to the naked-eye limit, NELM = 7.93 - 5 log(10^(4.316
//                  - S/5) + 1) for a sky of S mag/arcsec², the Bortle class roughly from S
// Turned by the star time at the site's latitude (the pole at its latitude in the north). No village is named; the
// towns are positions and populations only. URL: sky.html[?site=0|1|2][&lights=x][&air=τ][&lst=h][&quality=low]

import * as THREE from 'three';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const LOW = params.get('quality') === 'low';

/** Walker's law: the sky's rise over natural at 45° towards a town of P people at d km. */
export const walker = (P, dkm) => 0.01 * P * dkm ** -2.5;
/** The naked-eye limiting magnitude for a sky of S mag/arcsec². */
export const nelm = S => 7.93 - 5 * Math.log10(10 ** (4.316 - S / 5) + 1);
/** The Bortle class, roughly, from the zenith's brightness. */
export const bortle = S => S >= 21.99 ? 1 : S >= 21.89 ? 2 : S >= 21.69 ? 3 : S >= 20.49 ? 4 : S >= 19.5 ? 5 : S >= 18.94 ? 6 : S >= 18.38 ? 7 : 8;
const S_NATURAL = 22.0;                     // a dark site's zenith, V mag/arcsec² (airglow and starlight)
const airFactor = tau => 0.55 + 4.5 * tau;  // haze scatters more of the towns' light into the sky (ours: 1 at τ = 0.1)
const tauRayleigh = h => 0.098 * Math.exp(-h / 8000);
const extinction = (tau, h) => 1.086 * (tau + tauRayleigh(h));          // magnitudes per airmass
const visibilityKm = (tau, h) => 3.912 / (tau / 1.5 + 0.0116 * Math.exp(-h / 8000));
const airmass = altDeg => 1 / (Math.sin(altDeg * Math.PI / 180) + 0.50572 * (altDeg + 6.07995) ** -1.6364);
const COMPASS = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
const compass = az => COMPASS[Math.round(((az % 360) + 360) % 360 / 45) % 8];

function rng(s) { return () => { s |= 0; s = (s + 0x6D2B79F5) | 0; let t = Math.imul(s ^ (s >>> 15), 1 | s); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }
function bbColour(T) {
  const t = T / 100;
  const r = t <= 66 ? 255 : 329.7 * (t - 60) ** -0.1332;
  const g = t <= 66 ? 99.47 * Math.log(t) - 161.1 : 288.1 * (t - 60) ** -0.0755;
  const b = t >= 66 ? 255 : t <= 19 ? 0 : 138.5 * Math.log(t - 10) - 305.0;
  return [r, g, b].map(x => Math.max(0, Math.min(255, x)) / 255);
}

async function main() {
  const data = await fetch('./terrain/sky.json').then(r => r.json());
  const state = { site: Number(params.get('site') ?? 0), lights: Number(params.get('lights') ?? 1), air: Number(params.get('air') ?? 0.08),
    lst: Number(params.get('lst') ?? 20), run: false, yaw: Math.PI, pitch: 0.42, fov: 70, dark: null };
  let site, towns, I45, numbers = {};

  // the made-up sky: a galactic pole (at the real one's declination, a made-up right ascension) and the stars
  const ngp = [Math.cos(27.13 * Math.PI / 180) * Math.cos(3.4), Math.cos(27.13 * Math.PI / 180) * Math.sin(3.4), Math.sin(27.13 * Math.PI / 180)];
  const r = rng(1729), MMAX = 7.0, N = Math.round(10 ** (0.5 * MMAX + 0.7));
  const ra = new Float32Array(N * 2), mag = new Float32Array(N), col = new Float32Array(N * 3);
  let n = 0;
  while (n < N) {
    const m = Math.max(-1.4, MMAX + 2 * Math.log10(Math.max(1e-9, r())));
    const z = 2 * r() - 1, phi = 2 * Math.PI * r(), s = Math.sqrt(1 - z * z), v = [s * Math.cos(phi), s * Math.sin(phi), z];
    const b = Math.asin(v[0] * ngp[0] + v[1] * ngp[1] + v[2] * ngp[2]);
    if (m > 3 && r() > (1 + 2.5 * Math.exp(-((b / 0.25) ** 2))) / 3.5) continue;   // the faint ones crowd to the band
    ra[n * 2] = Math.atan2(v[1], v[0]); ra[n * 2 + 1] = Math.asin(z); mag[n] = m;
    const T = Math.min(14000, Math.max(3200, 10 ** (3.72 + 0.12 * (r() + r() + r() - 1.5) * 2)));
    col.set(bbColour(T), n * 3);
    n++;
  }

  const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
  renderer.setPixelRatio(LOW ? 1 : Math.min(2, devicePixelRatio));
  renderer.setSize(innerWidth, innerHeight);
  $('sk-view').appendChild(renderer.domElement);
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(state.fov, innerWidth / innerHeight, 1, 5000);
  addEventListener('resize', () => { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); renderer.setSize(innerWidth, innerHeight); });

  const horizonTex = new THREE.DataTexture(new Float32Array(360), 360, 1, THREE.RedFormat, THREE.FloatType);
  horizonTex.wrapS = THREE.RepeatWrapping; horizonTex.magFilter = THREE.LinearFilter; horizonTex.minFilter = THREE.LinearFilter;
  const MAXT = 20;
  const common = { uLST: { value: 0 }, uLat: { value: 0 }, uK: { value: 0.15 }, uTime: { value: 0 } };
  const ROT = /* glsl */`
uniform float uLST, uLat;
vec3 enuOf(float H, float d) {   // east, north, up of a star at hour angle H and declination d
  vec3 M = vec3(0.0, -sin(uLat), cos(uLat)), E = vec3(1.0, 0.0, 0.0), P = vec3(0.0, cos(uLat), sin(uLat));
  return cos(d) * cos(H) * M - cos(d) * sin(H) * E + sin(d) * P;
}`;
  // the sky's own light: airglow brighter to the horizon, the towns' domes, the Milky Way
  const skyMat = new THREE.ShaderMaterial({
    uniforms: { ...common, uTowns: { value: Array.from({ length: MAXT }, () => new THREE.Vector2()) }, uNT: { value: 0 }, uScale: { value: 1 },
      uBg: { value: 1 }, uNgp: { value: new THREE.Vector3(...ngp) } },
    side: THREE.BackSide, depthWrite: false,
    vertexShader: 'varying vec3 vD; void main() { vD = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
    fragmentShader: `precision highp float;
${ROT}
uniform vec2 uTowns[${MAXT}]; uniform int uNT; uniform float uScale, uBg, uK; uniform vec3 uNgp;
varying vec3 vD;
float hash13(vec3 p3) { p3 = fract(p3 * 0.1031); p3 += dot(p3, p3.zyx + 31.32); return fract((p3.x + p3.y) * p3.z); }
float vnoise(vec3 p) { vec3 i = floor(p), f = fract(p), u = f * f * (3.0 - 2.0 * f);
  return mix(mix(mix(hash13(i), hash13(i + vec3(1,0,0)), u.x), mix(hash13(i + vec3(0,1,0)), hash13(i + vec3(1,1,0)), u.x), u.y),
             mix(mix(hash13(i + vec3(0,0,1)), hash13(i + vec3(1,0,1)), u.x), mix(hash13(i + vec3(0,1,1)), hash13(i + vec3(1,1,1)), u.x), u.y), u.z); }
float fbm(vec3 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 5; i++) { s += a * vnoise(p); p = p * 2.03 + 1.7; a *= 0.5; } return s; }
void main() {
  vec3 d = normalize(vD);
  vec3 enu = vec3(d.x, -d.z, d.y);
  float alt = asin(clamp(enu.z, -1.0, 1.0)), az = atan(enu.x, enu.y);
  float a = max(alt, 0.0);
  float nat = 0.6 + 0.4 / sqrt(1.0 - 0.96 * cos(a) * cos(a));
  float art = 0.0;
  for (int i = 0; i < ${MAXT}; i++) {
    if (i >= uNT) break;
    float da = az - uTowns[i].x; da = atan(sin(da), cos(da));
    art += uTowns[i].y * (0.5 + 11.6 * exp(-a / 0.25) * exp(-da * da / 0.5));
  }
  art *= uScale;
  // the Milky Way, from the equatorial direction (the hour-angle frame back to right ascension)
  vec3 M = vec3(0.0, -sin(uLat), cos(uLat)), E = vec3(1.0, 0.0, 0.0), P = vec3(0.0, cos(uLat), sin(uLat));
  float cdcH = dot(enu, M), cdsH = -dot(enu, E), sd = dot(enu, P);
  float H = atan(cdsH, cdcH), cd = length(vec2(cdcH, cdsH)), ra = uLST - H;
  vec3 eq = vec3(cd * cos(ra), cd * sin(ra), sd);
  float b = asin(clamp(dot(eq, uNgp), -1.0, 1.0));
  vec3 ref = normalize(cross(uNgp, vec3(0.0, 0.0, 1.0)));
  float l = atan(dot(eq, cross(uNgp, ref)), dot(eq, ref));
  float band = exp(-pow(b / 0.16, 2.0)) * (1.0 + 2.0 * exp(-pow(l / 0.7, 2.0))) * (0.55 + 0.9 * fbm(eq * 5.0));
  band *= 1.0 - 0.8 * smoothstep(0.52, 0.68, fbm(eq * 9.0 + 3.0)) * exp(-pow(b / 0.07, 2.0));   // the dark rift
  float mw = (1.1 * band + 0.25 * exp(-pow(b / 0.5, 2.0))) * pow(10.0, -0.4 * uK / (sin(a) + 0.15));
  vec3 c = (vec3(0.38, 0.46, 0.85) * nat + vec3(0.95, 0.72, 0.55) * art + vec3(0.85, 0.86, 0.92) * mw) / pow(uBg, 0.75) * 0.0062;
  gl_FragColor = vec4(pow(c, vec3(1.0 / 2.2)), 1.0);
}`,
  });
  scene.add(new THREE.Mesh(new THREE.SphereGeometry(1500, 96, 48), skyMat));

  // the stars, placed by the star time, hidden below the mountains and below the naked-eye limit
  const sg = new THREE.BufferGeometry();
  sg.setAttribute('position', new THREE.BufferAttribute(new Float32Array(N * 3), 3));
  sg.setAttribute('aRaDec', new THREE.BufferAttribute(ra, 2));
  sg.setAttribute('aMag', new THREE.BufferAttribute(mag, 1));
  sg.setAttribute('aCol', new THREE.BufferAttribute(col, 3));
  const starMat = new THREE.ShaderMaterial({
    uniforms: { ...common, uNELM: { value: 6 }, uHorizon: { value: horizonTex }, uPx: { value: renderer.getPixelRatio() }, uZoom: { value: 1 } },
    transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
    vertexShader: `${ROT}
uniform float uK, uNELM, uPx, uZoom, uTime; uniform sampler2D uHorizon;
attribute vec2 aRaDec; attribute float aMag; attribute vec3 aCol;
varying vec3 vC; varying float vA;
void main() {
  vec3 enu = enuOf(uLST - aRaDec.x, aRaDec.y);
  float alt = degrees(asin(enu.z)), az = atan(enu.x, enu.y);
  float hor = texture2D(uHorizon, vec2(fract(az / 6.2831853), 0.5)).r;
  float X = 1.0 / (sin(radians(max(alt, 0.5))) + 0.50572 * pow(max(alt, 0.5) + 6.07995, -1.6364));
  float vis = uNELM - (aMag + uK * X);
  if (alt < hor || vis < 0.0) { gl_Position = vec4(2.0, 2.0, 2.0, 1.0); gl_PointSize = 0.0; return; }
  vC = aCol;
  vA = clamp(0.2 + 0.24 * vis, 0.0, 1.0) * (1.0 - min(0.5, X / 20.0) * (0.5 + 0.5 * sin(uTime * 13.0 + aMag * 91.0)));   // twinkling, more low down
  gl_PointSize = (1.4 + 0.8 * vis) * uPx * uZoom;
  gl_Position = projectionMatrix * modelViewMatrix * vec4(enu.x * 1000.0, enu.z * 1000.0, -enu.y * 1000.0, 1.0);
}`,
    fragmentShader: 'varying vec3 vC; varying float vA; void main() { vec2 d = gl_PointCoord - 0.5; float r = dot(d, d) * 4.0; if (r > 1.0) discard; gl_FragColor = vec4(vC * vA * exp(-r * 2.5), 1.0); }',
  });
  const stars = new THREE.Points(sg, starMat); stars.frustumCulled = false; scene.add(stars);

  // the mountains: the real horizon's silhouette
  let mountains = null;
  function buildMountains() {
    if (mountains) { scene.remove(mountains); mountains.geometry.dispose(); }
    const pos = [], idx = [];
    for (let i = 0; i <= 360; i++) {
      const az = i * Math.PI / 180, h = site.horizon[i % 360] * Math.PI / 180, lo = -0.6;
      for (const alt of [h, lo]) pos.push(Math.cos(alt) * Math.sin(az) * 900, Math.sin(alt) * 900, -Math.cos(alt) * Math.cos(az) * 900);
      if (i < 360) { const k = i * 2; idx.push(k, k + 1, k + 2, k + 1, k + 3, k + 2); }
    }
    const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setIndex(idx);
    mountains = new THREE.Mesh(g, new THREE.MeshBasicMaterial({ color: 0x020305, side: THREE.DoubleSide }));
    mountains.renderOrder = 3; scene.add(mountains);
  }

  function setSite(i) {
    state.site = i; site = data.sites[i];
    horizonTex.image.data.set(site.horizon); horizonTex.needsUpdate = true;
    common.uLat.value = site.lat * Math.PI / 180;
    towns = data.towns.map(t => {
      const dn = (t.lat - site.lat) * 111.32, de = (t.lon - site.lon) * 111.32 * Math.cos(site.lat * Math.PI / 180), d = Math.hypot(dn, de);
      const az = (Math.atan2(de, dn) * 180 / Math.PI + 360) % 360;
      return { ...t, d, az, I: walker(t.pop, d), behind: site.horizon[Math.round(az) % 360] };
    }).filter(t => t.d <= 100).sort((a, b) => b.I - a.I);
    I45 = towns.reduce((s, t) => s + t.I, 0);
    skyMat.uniforms.uNT.value = Math.min(MAXT, towns.length);
    towns.slice(0, MAXT).forEach((t, k) => skyMat.uniforms.uTowns.value[k].set(t.az * Math.PI / 180, t.I));
    buildMountains();
    for (const b of document.querySelectorAll('#sk-sites button')) b.classList.toggle('on', Number(b.dataset.i) === i);
    update();
  }
  function update() {
    const scale = state.lights * airFactor(state.air);
    const art = 0.5 * I45 * scale, S = S_NATURAL - 2.5 * Math.log10(1 + art);
    const k = extinction(state.air, site.height), lim = nelm(S);
    skyMat.uniforms.uScale.value = scale; skyMat.uniforms.uBg.value = 1 + art;
    common.uK.value = k; starMat.uniforms.uNELM.value = lim;
    numbers = { S, nelm: lim, bortle: bortle(S), k, vis: visibilityKm(state.air, site.height), hidden: site.hidden, I45, art, visible: countVisible(lim, k) };
    $('sk-lights-v').textContent = `×${state.lights.toFixed(2)}`; $('sk-air-v').textContent = `τ ${state.air.toFixed(2)}`;
    $('sk-time-v').textContent = `${state.lst.toFixed(1)} h`;
  }
  function countVisible(lim, k) {
    const lat = site.lat * Math.PI / 180, lst = state.lst * Math.PI / 12;
    let c = 0;
    for (let i = 0; i < N; i++) {
      const H = lst - ra[i * 2], d = ra[i * 2 + 1];
      const up = Math.cos(d) * Math.cos(H) * Math.cos(lat) + Math.sin(d) * Math.sin(lat);
      const alt = Math.asin(up) * 180 / Math.PI;
      if (alt <= 0) continue;
      const e = -Math.cos(d) * Math.sin(H), nn = Math.cos(d) * Math.cos(H) * -Math.sin(lat) + Math.sin(d) * Math.cos(lat);
      const az = (Math.atan2(e, nn) * 180 / Math.PI + 360) % 360;
      if (alt < site.horizon[Math.floor(az) % 360]) continue;
      if (mag[i] + k * airmass(alt) < lim) c++;
    }
    return c;
  }

  // looking round: drag and wheel
  let drag = null;
  renderer.domElement.addEventListener('pointerdown', e => { drag = [e.clientX, e.clientY, state.yaw, state.pitch]; });
  addEventListener('pointerup', () => { drag = null; });
  addEventListener('pointermove', e => {
    if (!drag) return;
    const f = state.fov / innerHeight * Math.PI / 180;
    state.yaw = drag[2] + (e.clientX - drag[0]) * f; state.pitch = Math.max(-0.3, Math.min(1.55, drag[3] + (e.clientY - drag[1]) * f));
  });
  renderer.domElement.addEventListener('wheel', e => { state.fov = Math.max(15, Math.min(100, state.fov * (1 + e.deltaY * 0.001))); e.preventDefault(); }, { passive: false });

  $('sk-sites').innerHTML = data.sites.map((s, i) => `<button type="button" data-i="${i}">${s.name} · ${s.height} m</button>`).join('');
  for (const b of document.querySelectorAll('#sk-sites button')) b.onclick = () => setSite(Number(b.dataset.i));
  $('sk-sub').textContent = 'Night from the Tectonic Arena Sardona: the real mountains, the towns\' real glow by Walker\'s law, the air\'s haze; made-up stars with the real sky\'s numbers.';
  $('sk-lights').value = state.lights; $('sk-air').value = state.air; $('sk-time').value = state.lst;
  $('sk-lights').oninput = e => { state.lights = Number(e.target.value); state.dark = null; $('sk-dark').classList.add('off'); update(); };
  $('sk-air').oninput = e => { state.air = Number(e.target.value); update(); };
  $('sk-time').oninput = e => { state.lst = Number(e.target.value); update(); };
  $('sk-run').onclick = () => { state.run = !state.run; $('sk-run').classList.toggle('off', !state.run); };
  $('sk-dark').onclick = () => {
    if (state.dark === null) { state.dark = state.lights; state.lights = 0; } else { state.lights = state.dark; state.dark = null; }
    $('sk-lights').value = state.lights; $('sk-dark').classList.toggle('off', state.dark === null); update();
  };
  setSite(Math.min(data.sites.length - 1, state.site));

  const clock = new THREE.Clock();
  let since = 0;
  renderer.setAnimationLoop(() => {
    const dt = Math.min(0.05, clock.getDelta());
    common.uTime.value += dt;
    if (state.run) { state.lst = (state.lst + dt * 0.5) % 24; $('sk-time').value = state.lst; since += dt; if (since > 0.5) { since = 0; update(); } }
    common.uLST.value = state.lst * Math.PI / 12;
    camera.fov = state.fov; camera.updateProjectionMatrix(); starMat.uniforms.uZoom.value = Math.sqrt(70 / state.fov) * Math.sqrt(Math.max(1, innerHeight / 720));
    const az = Math.PI - state.yaw;   // the yaw to an azimuth from the north
    const look = new THREE.Vector3(Math.cos(state.pitch) * Math.sin(az), Math.sin(state.pitch), -Math.cos(state.pitch) * Math.cos(az));
    camera.position.set(0, 0, 0); camera.lookAt(look);
    const azDeg = ((az * 180 / Math.PI) % 360 + 360) % 360;
    $('sk-compass').textContent = `◂ ${compass(azDeg - 45)} · ${compass(azDeg)} ${azDeg.toFixed(0)}° · ${compass(azDeg + 45)} ▸`;
    const top = towns[0];
    $('sk-hud').textContent = [`${site.name} · ${site.lat.toFixed(2)}°N ${site.lon.toFixed(2)}°E · ${site.height} m`,
      `THE MOUNTAINS HIDE ${(site.hidden * 100).toFixed(1)}% OF THE SKY`,
      `LIGHTS ×${state.lights.toFixed(2)}${state.lights === 0 ? ' (BEFORE ELECTRIC LIGHT)' : ''} · ${towns.length} TOWNS WITHIN 100 km`,
      `AIR τ ${state.air.toFixed(2)} · VISIBILITY ~${numbers.vis.toFixed(0)} km · EXTINCTION ${numbers.k.toFixed(2)} mag/AIRMASS`,
      `THE ZENITH ~${numbers.S.toFixed(2)} mag/arcsec² · BORTLE ~${numbers.bortle}`,
      `NAKED-EYE LIMIT ~${numbers.nelm.toFixed(1)} mag · ~${numbers.visible.toLocaleString()} STARS ABOVE THE MOUNTAINS`,
      `THE BRIGHTEST GLOW: ${compass(top.az)} ${top.az.toFixed(0)}°, A TOWN OF ~${top.pop.toLocaleString()} AT ${top.d.toFixed(0)} km${top.behind > 3 ? ' (BEHIND THE MOUNTAINS)' : ''}`,
      `STAR TIME ${state.lst.toFixed(1)} h · THE POLE ${site.lat.toFixed(0)}° UP IN THE NORTH`].join('\n');
    renderer.render(scene, camera);
  });
  window.sky = { get numbers() { return numbers; }, walker, nelm, bortle, sites: data.sites.map(s => s.name),
    set(p) { if ('site' in p) setSite(p.site); if ('lights' in p) state.lights = p.lights; if ('air' in p) state.air = p.air; if ('lst' in p) state.lst = p.lst; if ('fov' in p) state.fov = p.fov; update(); },
    look(yawDeg, pitchDeg) { state.yaw = Math.PI - yawDeg * Math.PI / 180; state.pitch = pitchDeg * Math.PI / 180; } };
}
main();
