// cockpit3d.js: THE COCKPIT IN 3D (ship.html?view=cockpit; the author, 3 Dec: "a 3D cockpit AND a full-screen HUD ... a
// table-like layout surrounded by a glass cage [Elite: Dangerous] ... the curved line in the HUD, that's our televator
// ... the hologram 3D domes, that's our worlds selector: one big one, select it, it projects the 5 worlds, and in front
// the selected one ... combine with SpaceEngine: the 3D map and the orbits with the laser lines ... and its HUD ... it's
// just one screen"). One renderer, one scene, the HUD drawn over it:
//   the cage     canopy struts and glass round the seat, a curved dash like a table; the head follows the mouse a little
//   outside      the stars, a band of the Milky Way, T-0's light, and the selected world ahead (registry/worlds.yaml: its
//                kind and surface drawn by one shader: a moon's maria and craters, a planet's seas, land, ice and cloud,
//                a giant's bands and rings, a tumbling asteroid, a comet's nucleus, coma and tails)
//   THE DOME     the big hologram mid-dash: a click and it projects THE WORLDS: T-0's system inside it as SpaceEngine's
//                map (the orbits as laser lines, a grid for the plane, a stem from each world down to it, moved by
//                Kepler's equation, orbits.js), and the five worlds as small domes fanned above it; a click on one makes
//                it the target: its hologram on the dash (left, as Elite's target), and the world itself outside
//   THE HUD      the televator as the curved line over the canopy (the 21 levels, smallest left; a click, the wheel or
//                ↑ ↓); SpaceEngine's heading tape, crosshair and telemetry; a bracket on the target; Elite's two angled
//                panels, NAV (the level, the date) and TARGET (the world, the horn, leaving)
// Abstract by rule: made-up worlds, a made-up ship; the levels and eras are the model's.
import * as THREE from 'three';
import { position, outline } from './orbits.js';
import { worlds, strata } from './generated/app-data.js';
import { formLines, formFor, FORMS, resample, MORPH } from './vessel-forms.js';
import { CRAFTS, craftFor, hullScale, lengthExp, crewLines } from './crafts.js';
import { DEFAULT_ROUTE, OLD_DEFAULTS, ROUTES } from './route-default.js';
import { WORLDS, createWorld, worldForLevel, worldsForLevel } from './worlds.js';
import { stereoMode, setStereoMode, renderStereo, STEREO_VIEW_MODES, cappedRatio, adaptiveQuality } from './stereo-depth.js';
import { toneWorld, lookOf, bioLook, onBioLook } from './bio-look.js';
import { whilePlaying } from './idle.js';

const HUD = '#ff9a2e', CYAN = '#5ee7ff';
const WORLD_IDS = ['t1', 't2', 't3', 't4', 't5'];
const KIND = { Moon: 0, Planet: 1, GasGiant: 2, Asteroid: 3, Comet: 4 };
const kindOf = w => w.class === 'GasGiant' ? KIND.GasGiant : KIND[w.kind] ?? 0;
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);

// ------------------------------------------------------------------ the worlds' one shader (outside, and as holograms)
const NOISE = `
  float hash(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
  float noise(vec3 x) {
    vec3 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
               mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
  }
  float fbm(vec3 p) { float a = 0.5, s = 0.0; for (int i = 0; i < 6; i++) { s += a * noise(p); p = p * 2.03 + 1.7; a *= 0.5; } return s; }`;

function worldMaterial(w, { holo = false } = {}) {
  const s = w.surface ?? {};
  const c = (k, d) => new THREE.Color(...(s[k] ?? d));
  return new THREE.ShaderMaterial({
    uniforms: {
      uKind: { value: kindOf(w) }, uSeed: { value: ((s.Randomize ?? 7) % 997) * 0.173 }, uTime: { value: 0 },
      uLight: { value: new THREE.Vector3(-0.6, 0.35, 0.7).normalize() }, uHolo: { value: holo ? 1 : 0 },
      uSea: { value: s.seaLevel ?? 0.52 }, uZones: { value: s.stripeZones ?? 9 }, uTwist: { value: s.stripeTwist ?? 0.35 },
      uC0: { value: c('colorLayer0', [0.82, 0.74, 0.6]) }, uC1: { value: c('colorLayer1', [0.7, 0.52, 0.38]) },
      uLow: { value: c('colorLowland', [0.32, 0.3, 0.28]) }, uUp: { value: c('colorUpland', [0.55, 0.53, 0.5]) },
      uShape: { value: new THREE.Vector3(...(w.shape ?? [1, 1, 1])) },
    },
    transparent: holo, depthWrite: !holo, blending: holo ? THREE.AdditiveBlending : THREE.NormalBlending,
    vertexShader: `
      uniform int uKind; uniform float uSeed; uniform vec3 uShape; varying vec3 vP; varying vec3 vN; varying vec3 vV;
      ${NOISE}
      void main() {
        vP = position;
        vec3 p = position;
        if (uKind == 3 || uKind == 4) p = position * (1.0 + 0.28 * (fbm(normalize(position) * 2.2 + uSeed) - 0.5)) * uShape;   // lumpy, its own size kept
        vN = normalize(normalMatrix * normal);
        vec4 mv = modelViewMatrix * vec4(p, 1.0);
        vV = normalize(-mv.xyz);
        gl_Position = projectionMatrix * mv;
      }`,
    fragmentShader: `
      uniform int uKind; uniform float uSeed, uTime, uSea, uZones, uTwist, uHolo; uniform vec3 uLight, uC0, uC1, uLow, uUp;
      varying vec3 vP; varying vec3 vN; varying vec3 vV;
      ${NOISE}
      void main() {
        vec3 n = normalize(vP), q = n * 1.0 + uSeed;
        vec3 col; float lat = n.y;
        if (uKind == 1) {                       // a planet: seas, land by height and latitude, ice caps, cloud
          float h = fbm(q * 1.7);
          vec3 land = mix(vec3(0.16, 0.36, 0.14), vec3(0.52, 0.43, 0.28), smoothstep(0.55, 0.7, h));
          col = h < uSea ? mix(vec3(0.02, 0.07, 0.22), vec3(0.05, 0.2, 0.42), smoothstep(uSea - 0.18, uSea, h)) : land;
          col = mix(col, vec3(0.92), smoothstep(0.8, 0.88, abs(lat) + 0.08 * (h - 0.5)));
          float cl = fbm(n * 3.2 + vec3(uTime * 0.01, 0.0, uSeed));
          col = mix(col, vec3(0.95), smoothstep(0.55, 0.72, cl) * 0.85);
        } else if (uKind == 2) {                // a giant: bands turning at their own speeds, a storm
          float t = fbm(vec3(n.x * 2.0, lat * 9.0, n.z * 2.0) + uSeed);
          float b = sin(lat * uZones * 3.14159 + t * uTwist * 9.0);
          col = mix(uC0, uC1, 0.5 + 0.5 * b);
          col *= 0.85 + 0.3 * fbm(vec3(lat * 30.0, n.x * 3.0, n.z * 3.0));
          float spot = smoothstep(0.16, 0.0, length(vec2(atan(n.z, n.x) - 1.2, (lat + 0.32) * 2.2)));
          col = mix(col, vec3(0.75, 0.32, 0.2), spot * 0.8);
        } else {                                // a moon, an asteroid, a comet's nucleus: maria, craters, dust
          float h = fbm(q * 2.4);
          float crater = smoothstep(0.03, 0.0, abs(noise(q * 9.0) - 0.5)) * 0.35;
          col = mix(uLow, uUp, smoothstep(0.35, 0.65, h)) * (0.8 + crater);
          if (uKind == 0) col *= mix(0.55, 1.0, smoothstep(0.38, 0.46, fbm(q * 1.1)));
          if (uKind == 4) col = col * 0.7 + vec3(0.03, 0.04, 0.05);   // a dark nucleus, but seen against its coma
        }
        vec3 N = normalize(vN);
        float d = max(dot(N, normalize(uLight)), 0.0);
        float rim = pow(1.0 - max(dot(N, vV), 0.0), 3.0);
        vec3 lit = col * (0.04 + 1.05 * smoothstep(-0.05, 0.6, d));
        if (uKind == 1) lit += vec3(0.25, 0.5, 1.0) * rim * (0.25 + d);
        if (uKind == 2) lit += vec3(0.9, 0.8, 0.6) * rim * 0.2 * d;
        if (uHolo > 0.5) {                      // the hologram: its brightness in the HUD's orange, scanlines, an edge
          float l = dot(col, vec3(0.3, 0.59, 0.11));
          float scan = 0.65 + 0.35 * sin(gl_FragCoord.y * 1.6 + uTime * 6.0);
          gl_FragColor = vec4(vec3(1.0, 0.6, 0.18) * (0.25 + l * 1.4) * scan + vec3(1.0, 0.7, 0.3) * rim * 1.2, 0.8);
          return;
        }
        gl_FragColor = vec4(lit, 1.0);
      }`,
  });
}

// a line of text as a sprite (labels in the holograms)
function label(text, { color = HUD, size = 0.03 } = {}) {
  const c = document.createElement('canvas');
  const ctx = c.getContext('2d');
  ctx.font = '600 40px "Space Mono", Consolas, monospace';
  c.width = Math.ceil(ctx.measureText(text).width) + 16; c.height = 56;
  ctx.font = '600 40px "Space Mono", Consolas, monospace';
  ctx.fillStyle = color; ctx.textBaseline = 'middle'; ctx.fillText(text, 8, 30);
  const tex = new THREE.CanvasTexture(c);
  tex.colorSpace = THREE.SRGBColorSpace;
  const sp = new THREE.Sprite(new THREE.SpriteMaterial({ map: tex, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending }));
  sp.scale.set(size * c.width / c.height, size, 1);
  return sp;
}

const holoLine = (opacity = 0.7, color = HUD) => new THREE.LineBasicMaterial({ color, transparent: true, opacity, blending: THREE.AdditiveBlending, depthWrite: false });
const tube = (pts, r, mat) => new THREE.Mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts.map(p => new THREE.Vector3(...p))), 64, r, 10), mat);

/** A hemisphere of light: latitude rings and meridians, and its base ring. */
function domeLines(r, color = HUD, opacity = 0.55) {
  // two drawings a dome (its base ring bright, the rest one set of segments), not seventeen
  const g = new THREE.Group(), seg = [], base = [];
  const push = (arr, pts) => { for (let k = 0; k + 1 < pts.length; k++) arr.push(...pts[k], ...pts[k + 1]); };
  for (const la of [0, 0.35, 0.7, 1.05, 1.35]) {
    const pts = []; for (let k = 0; k <= 64; k++) { const a = k / 64 * Math.PI * 2; pts.push([Math.cos(a) * r * Math.cos(la), r * Math.sin(la), Math.sin(a) * r * Math.cos(la)]); }
    push(la === 0 ? base : seg, pts);
  }
  for (let k = 0; k < 12; k++) {
    const a = k / 12 * Math.PI * 2, pts = [];
    for (let j = 0; j <= 20; j++) { const la = j / 20 * Math.PI / 2; pts.push([Math.cos(a) * r * Math.cos(la), r * Math.sin(la), Math.sin(a) * r * Math.cos(la)]); }
    push(seg, pts);
  }
  for (const [arr, m] of [[seg, holoLine(opacity, color)], [base, holoLine(0.95, color)]]) {
    const geo = new THREE.BufferGeometry(); geo.setAttribute('position', new THREE.Float32BufferAttribute(arr, 3)); g.add(new THREE.LineSegments(geo, m));
  }
  return g;
}

export function createCockpit3d({ container, floors: levels, eras, getLevel, setLevel, getEra, setEra, stepEra, horn, leave, openApp, shipObject }) {
  const bodies = WORLD_IDS.map(id => worlds.find(w => w.id === id)).filter(Boolean);
  const star = worlds.find(w => w.id === 't0');
  const params = new URLSearchParams(location.search);
  let targetId = bodies.some(b => b.id === params.get('world')) ? params.get('world') : 't2';
  let domeOpen = false, running = false, raf = 0, t0 = performance.now(), year = 0;

  // ---------------------------------------------------------------- the renderer and the seat
  const canvas = document.createElement('canvas');
  canvas.className = 'cp3-canvas';
  container.append(canvas);
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true });   // alpha: a chamber shows through the glass
  const quality = adaptiveQuality(() => resize());          // the frame time steers the resolution (stereo-depth.js)
  renderer.setPixelRatio(cappedRatio(innerWidth, innerHeight));
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  const scene = new THREE.Scene();
  scene.background = new THREE.Color('#010207');
  // a world whose shader will not compile on this GPU: said in the console, and the stars instead of a black screen
  let worldFailed = false;
  renderer.debug.onShaderError = (gl, program, vs, fs) => {
    console.error('cockpit: a shader failed on this GPU; outside, the stars instead', gl.getShaderInfoLog(fs) || gl.getShaderInfoLog(vs) || gl.getProgramInfoLog(program));
    worldFailed = true;
  };
  const camera = new THREE.PerspectiveCamera(72, 1, 0.02, 3000);
  const SEAT = new THREE.Vector3(0, 1.34, 0.6);   // high and level: the outside fills the canopy, the desk a strip below (the author, 3 Dec)
  // STANDING (the author, 4 Dec: "rather than a sit-down cockpit, why not standing, so you can see out the front ...
  // under the table"): the eyes higher over the same table, the floor glass; SEAT as it was. Kept.
  const POSES = { stand: 1.7, seat: 1.34 }, POSE_KEY = 'soma-cockpit-pose';
  const POSE_PITCH = { stand: -0.24, seat: 0 };   // standing, the head a little down: the table at the foot of the view
  let pose = (() => { try { return localStorage.getItem(POSE_KEY) === 'seat' ? 'seat' : 'stand'; } catch { return 'stand'; } })();
  SEAT.y = POSES[pose];
  const DASH_Y = 0.78;                             // the table's top
  camera.position.copy(SEAT);
  const look = { x: 0, y: 0, tx: 0, ty: 0 };

  // ---------------------------------------------------------------- outside: the stars, the band, T-0, the world
  const sky = new THREE.Group(); scene.add(sky);
  {
    const n = 7000, pos = new Float32Array(n * 3), col = new Float32Array(n * 3);
    const rnd = (() => { let s = 99; return () => (s = (Math.imul(s, 1664525) + 1013904223) >>> 0) / 4294967296; })();
    for (let i = 0; i < n; i++) {
      // a third of them crowded towards the band (a great circle tilted across the sky)
      let v = new THREE.Vector3(rnd() * 2 - 1, rnd() * 2 - 1, rnd() * 2 - 1).normalize();
      if (i % 3 === 0) { v.y *= 0.12; v.normalize(); v.applyAxisAngle(new THREE.Vector3(0.3, 0, 1).normalize(), 0.9); }
      v.multiplyScalar(1500); pos.set([v.x, v.y, v.z], i * 3);
      const t = rnd(), b = 0.35 + 0.65 * rnd() ** 3;
      const c = new THREE.Color().setRGB(t < 0.2 ? 0.7 : 1, t < 0.2 ? 0.8 : 0.92, t < 0.2 ? 1 : t > 0.8 ? 0.65 : 0.88).multiplyScalar(b);
      col.set([c.r, c.g, c.b], i * 3);
    }
    const g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.BufferAttribute(pos, 3)); g.setAttribute('color', new THREE.BufferAttribute(col, 3));
    sky.add(new THREE.Points(g, new THREE.PointsMaterial({ size: 2.2, sizeAttenuation: false, vertexColors: true, fog: false })));
    // the band's glow: a soft ribbon of light along the same circle
    const band = new THREE.Mesh(new THREE.TorusGeometry(1400, 160, 8, 96), new THREE.MeshBasicMaterial({ color: '#3a2c48', transparent: true, opacity: 0.22, depthWrite: false, blending: THREE.AdditiveBlending }));
    band.rotation.set(Math.PI / 2, 0, 0); band.rotateOnWorldAxis(new THREE.Vector3(0.3, 0, 1).normalize(), 0.9);
    sky.add(band);
  }
  const LIGHT = new THREE.Vector3(-0.78, 0.38, 0.22).normalize();   // from the upper left, a little behind the seat: the world gibbous
  const sun = new THREE.Sprite(new THREE.SpriteMaterial({ map: glowTexture('#fff4d6', '#ffb14a'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending }));
  sun.position.copy(LIGHT).multiplyScalar(900); sun.scale.set(160, 160, 1);
  sky.add(sun);
  scene.add(new THREE.AmbientLight('#26304a', 0.9));
  const key = new THREE.DirectionalLight('#fff1dc', 1.4); key.position.copy(LIGHT); scene.add(key);
  const glow = new THREE.PointLight('#ff8a2a', 2.2, 3, 2); glow.position.set(0, 0.9, -0.75); scene.add(glow);

  // a level with a world of its own (worlds.js: the cell, the neurons, the delta, the cosmic web ...): outside the canopy
  // is that world, its haze round the ship; elsewhere, the stars and the target world
  let ownWorld = null, ownLevel = null, lastLv = -1;
  // A LEVEL'S WORLDS IN TURN (the author, 7 Dec): a level with more than one (the human: the bone, then the arteries)
  // shows the next every CYCLE_MS, behind the shield closing for a moment, as at a jump
  const CYCLE_MS = 45000, CYCLE_SWAP_MS = 1400;
  let ownIndex = 0, cycleAt = 0, cycle = null;
  function swapOutside(id, k = 0) {
    ownLevel = id;
    travel.set(0, 0, 0); tele.visible = false;
    if (ownWorld) { scene.remove(ownWorld.group); ownWorld.dispose(); ownWorld = null; }
    const all = worldsForLevel(id);
    ownIndex = all.length ? k % all.length : 0;
    cycleAt = performance.now();
    const preset = all[ownIndex] ?? null;
    if (preset) {
      ownWorld = createWorld(preset);
      toneWorld(ownWorld.group); lookOf(ownWorld);
      // the generators fill what lies ahead; the cockpit is round, so the same world turned behind (shared geometry
      // and materials: its pulses and firing run with the original's); not for a world already all round (the cell:
      // doubled, its glow washed the canopy white)
      if (WORLDS[preset].behind !== false) { const behind = ownWorld.group.clone(); behind.rotation.y = Math.PI; ownWorld.group.add(behind); }
      // nothing bright within reach of the ship (through the glass floor a cluster right under it was a white-out, 4 Dec)
      ownWorld.group.updateMatrixWorld(true);
      const ship = new THREE.Vector3(0, SEAT.y, SEAT.z), wp = new THREE.Vector3();
      ownWorld.group.traverse(o => { if (o.isSprite && o.getWorldPosition(wp).distanceTo(ship) < 30 + o.scale.x) o.visible = false; });
      scene.add(ownWorld.group); scene.fog = ownWorld.fog; scene.background = ownWorld.background;
    } else { scene.fog = null; scene.background = new THREE.Color('#010207'); }
    sky.visible = outside.visible = !preset;
    if (chamberId) applyChamberLook();
  }
  // THE JUMP between floors (the author, 3 Dec 23:40: "what happens if I zoom out/in: do I see the world in the screen
  // change? ... a hack: activate FORCE fields over the windscreen, flick screens, then open the curtains again ... zoom is
  // best though"). ZOOM (the default): towards where the pilot looks, the old world rushes past (in) or falls to a point
  // (out), stars streak by, the new one comes from the other end; the shield flickers once at the swap. SHIELD: the force
  // field closes over the glass, the scene is swapped behind it, it opens. The style is kept; ⛨ closes the field by hand.
  const JUMP_MS = 1800, DECADES = 1.3, JUMP_KEY = 'soma-cockpit-jump';
  let jumpStyle = (() => { try { return localStorage.getItem(JUMP_KEY) === 'shield' ? 'shield' : 'zoom'; } catch { return 'zoom'; } })();
  let jump = null, fieldByHand = false, shieldLevel = 0, lastSync = 0, shieldPeak = 0;
  // THE MICRO ZOOM (the author, 4 Dec: "shrink the vessel that little bit more, so all looks bigger ... on the HUD a
  // coloured line moves down as I shrink ... it won't be to scale"): within a level, -1 to 1 (1 the vessel smaller), the
  // world grown about the point looked at when it began, up to MICRO_DECADES; it resets at the next level
  const MICRO_DECADES = 0.7;
  let micro = 0, microFocus = null, microRate = 0, lastMicro = 0;
  function setMicro(v) {
    micro = THREE.MathUtils.clamp(v, -1, 1);
    if (Math.abs(micro) < 0.02) { micro = 0; microFocus = null; }
    else if (!microFocus) microFocus = camera.position.clone().addScaledVector(camera.getWorldDirection(new THREE.Vector3()), 60);
  }
  const ease = x => x * x * (3 - 2 * x);
  function placeOutside(sc, focus) {
    for (const [o, base] of [[ownWorld?.group, travel.clone()], [outside, OUTSIDE_AT.clone().add(travel)]]) {
      if (!o) continue;
      o.scale.setScalar(sc);
      o.position.copy(base).sub(focus).multiplyScalar(sc).add(focus);          // scaled about the focus ahead
    }
  }
  function syncOutside(now) {
    const lv = getLevel(), id = levels[lv]?.id, dt = lastSync ? Math.min(0.5, (now - lastSync) / 1000) : 0;
    lastSync = now;
    if (ownLevel === null) { swapOutside(id); lastLv = lv; return; }          // the first: no jump
    if (!jump && id !== ownLevel) {
      const fwd = camera.getWorldDirection(new THREE.Vector3());
      jump = { t0: now, out: lv > lastLv, focus: tele.visible ? tele.position.clone() : camera.position.clone().addScaledVector(fwd, 90), swapped: false, dir: fwd, ms: tour ? Math.max(500, 3200 / tourSpeed) : JUMP_MS };
      micro = 0; microFocus = null; shieldPeak = 0;
      lastLv = lv;
    }
    let shieldWant = fieldByHand ? 1 : 0;
    if (jump) {
      let p = Math.min(1, (now - jump.t0) / jump.ms);
      // SHIELD: the scene changes only behind a closed field: the jump holds at its middle for a frame at least, however
      // slow the frames (a slow machine would otherwise step from before the closing to after the opening)
      if (jumpStyle === 'shield' && !jump.closed && p >= 0.5) { jump.closed = true; p = 0.5; jump.t0 = now - jump.ms * 0.5; }
      if (!jump.swapped && p >= 0.5) { swapOutside(levels[getLevel()]?.id); jump.swapped = true; }
      const sign = jump.out ? -1 : 1;                                            // in: grow; out: shrink
      const k = jumpStyle === 'zoom' ? (p < 0.5 ? ease(p / 0.5) : ease(p / 0.5 - 1) - 1) * DECADES * sign : 0;
      placeOutside(10 ** k, jump.focus);
      warp.material.opacity = jumpStyle === 'zoom' ? Math.sin(Math.PI * p) * 0.9 : 0;
      shieldWant = Math.max(shieldWant, jumpStyle === 'shield' ? Math.min(1, Math.sin(Math.PI * p) * 1.6) : Math.sin(Math.PI * p) ** 8 * 0.5);
      if (p >= 1) { jump = null; placeOutside(1, new THREE.Vector3()); warp.material.opacity = 0; }
    } else placeOutside(10 ** (micro * MICRO_DECADES), microFocus ?? new THREE.Vector3());
    if (!jump && !chamberId && id === ownLevel) {
      if (!cycle && worldsForLevel(id).length > 1 && now - cycleAt > CYCLE_MS) cycle = { t0: now, swapped: false };
      if (cycle) {
        const p = Math.min(1, (now - cycle.t0) / CYCLE_SWAP_MS);
        if (!cycle.swapped && p >= 0.5) { swapOutside(id, ownIndex + 1); cycle.swapped = true; }
        shieldWant = Math.max(shieldWant, Math.sin(Math.PI * p) * 0.9);
        if (p >= 1) cycle = null;
      }
    } else cycle = null;
    if (dt > 0) { microRate += ((micro - lastMicro) * MICRO_DECADES / dt - microRate) * Math.min(1, dt * 4); lastMicro = micro; }
    // in a SHIELD jump the level is the jump's own (the hexagons pop on by it); else eased, by time not by frame
    shieldLevel = jump && jumpStyle === 'shield' ? shieldWant : shieldLevel + (shieldWant - shieldLevel) * (1 - Math.exp(-dt * 6));
    shield.material.uniforms.uShield.value = shieldLevel;
    if (jump) shieldPeak = Math.max(shieldPeak, shieldLevel);
    shield.visible = shieldLevel > 0.003;
    warp.visible = warp.material.opacity > 0.01;
    if (warp.visible) {
      warp.position.copy(camera.position); warp.lookAt(camera.position.clone().add(jump?.dir ?? new THREE.Vector3(0, 0, -1)));
      const a = warp.geometry.getAttribute('position'), v = (jump?.out ? 1 : -1) * 9;   // in: they come at us; out: away
      for (let i = 0; i < a.count; i += 2) {
        let z = a.getZ(i) + v; if (z < -10) z += 330; if (z > 320) z -= 330;
        const len = 6 + 20 * warp.material.opacity;
        a.setZ(i, z); a.setZ(i + 1, z + len);
      }
      a.needsUpdate = true;
    }
  }
  // the streaks: lines in a tube round the line of sight, a little way out from the glass
  const warp = new THREE.LineSegments(new THREE.BufferGeometry(), new THREE.LineBasicMaterial({ color: '#bfefff', transparent: true, opacity: 0, blending: THREE.AdditiveBlending, depthWrite: false, fog: false }));
  {
    const pts = [], rnd = (() => { let q = 5; return () => (q = (Math.imul(q, 1664525) + 1013904223) >>> 0) / 4294967296; })();
    for (let i = 0; i < 700; i++) { const a = rnd() * Math.PI * 2, r = 4 + 60 * rnd() ** 1.5, z = -10 + 330 * rnd(); pts.push(Math.cos(a) * r, Math.sin(a) * r, z, Math.cos(a) * r, Math.sin(a) * r, z + 8); }
    warp.geometry.setAttribute('position', new THREE.Float32BufferAttribute(pts, 3));
    warp.frustumCulled = false; warp.visible = false; scene.add(warp);
  }
  // ---------------------------------------------------------------- THE TOUR: the route flown, with movement
  // (the author, 4 Dec 00:50: "badly missing is actual movement ... for the level changes, the first stop is the nearest
  // televator on screen: take 20 seconds to move the craft to it, then do the level change, then carry on the journey
  // ... in the body maps we have ILS and landing strips, and that's where televators are"). ▶ flies the route: at each
  // level a CRUISE (the ship moving through the world, the leg's own time and speed, the way the pilot looks); then the
  // APPROACH: a televator ahead, where you look, at the end of its landing strip, flown to on an ILS for 20 s (the
  // localizer and glide slope needles centring, the outer, middle and inner markers lit and sounded as the voyage's
  // are); the JUMP through its gate; the next cruise. ❚❚ holds; ■ goes back to the start. ?tourspeed=N flies it N times faster.
  const APPROACH_S = 20, CRUISE_S = 20;
  const tourSpeed = Number(params.get('tourspeed')) > 0 ? Number(params.get('tourspeed')) : 1;
  const travel = new THREE.Vector3(), heading = new THREE.Vector3(0, 0, -1), side = new THREE.Vector3();
  const SHIP_AT = () => new THREE.Vector3(0, SEAT.y, SEAT.z);
  const tourLog = [];
  let tour = null;
  const MARKS = [{ id: 'OM', at: 0.3, hz: 400, color: '#4d7cff', pat: [0.4, 0.15] }, { id: 'MM', at: 0.7, hz: 1300, color: '#ffb347', pat: [0.4, 0.15, 0.12, 0.15] }, { id: 'IM', at: 0.92, hz: 3000, color: '#ffffff', pat: [0.1, 0.1] }];
  let audio = null;
  function ensureAudio() { try { audio ??= new AudioContext(); audio.resume?.(); } catch { audio = null; } }
  function markerTone(m) {                    // the beacon's pattern for a second and a half
    if (!audio) return;
    const o = audio.createOscillator(), g = audio.createGain(); o.frequency.value = m.hz; o.connect(g); g.connect(audio.destination);
    let t = audio.currentTime; g.gain.setValueAtTime(0, t);
    for (let k = 0; t < audio.currentTime + 1.5; k++) { const on = m.pat[k % m.pat.length]; if (k % 2 === 0) { g.gain.setValueAtTime(0.06, t); g.gain.setValueAtTime(0, t + on); } t += on; }
    o.start(); o.stop(t + 0.05);
  }
  // THE CHAMBERS outside the canopy (the MAGICAL TRIP): the explorer's own places, each a stage with its own canvas behind
  // the cockpit's (drawn with a clear background over it: the canopy, the desk and the HUD stay), made when reached and
  // released when left; or the voyage itself in a frame (voyage.html?embed=1). They fly themselves: the look turns the
  // cockpit, not them.
  const CHAMBERS = {
    'brain-hall': async () => (await import('./atrium3d.js')).createAtrium3D('brain'),
    'thought-atrium': async () => (await import('./atrium3d.js')).createAtrium3D('mind'),
    'body-atrium': async () => (await import('./atrium3d.js')).createAtrium3D('heart'),
    'brain-cave': async () => (await import('./cathedral3d.js')).createCathedral3D(),
    cave: async () => (await import('./flight3d.js')).createFlight3D(),
    vessel: async () => (await import('./tunnel3d.js')).createTunnel3D({ vessel: true }),
  };
  const chamberLayer = document.createElement('div');
  chamberLayer.className = 'cp3-chamber';
  container.prepend(chamberLayer);
  let chamber = null, chamberId = null, chamberToken = 0;
  const chambersSeen = [];
  // additive glow must not make the canvas opaque: an additive material adds its colour and leaves the alpha alone, so
  // over a chamber the glass's lines, the domes and the gates glow on it (the canvas is premultiplied), the struts solid
  const patched = new WeakSet();
  function keepAlpha() {
    scene.traverse(o => {
      for (const m of [].concat(o.material ?? [])) {
        if (!m || patched.has(m) || m.blending !== THREE.AdditiveBlending) continue;
        Object.assign(m, { blending: THREE.CustomBlending, blendEquation: THREE.AddEquation, blendSrc: THREE.SrcAlphaFactor, blendDst: THREE.OneFactor, blendSrcAlpha: THREE.ZeroFactor, blendDstAlpha: THREE.OneFactor });
        patched.add(m);
      }
    });
  }
  // THE LOOK for the explorer's chambers (stages of their own, not toned): WARM casts them warm through the layer
  const chamberFilter = () => { chamberLayer.style.filter = bioLook() === 'warm' ? 'sepia(0.7) saturate(1.6) hue-rotate(-14deg) brightness(1.05)' : ''; };
  onBioLook(() => { chamberFilter(); if (ownWorld) { lookOf(ownWorld); if (!chamberId) { scene.fog = ownWorld.fog; scene.background = ownWorld.background; } } });
  function applyChamberLook() {
    chamberFilter();
    keepAlpha();
    scene.background = null; scene.fog = null; sky.visible = outside.visible = false;
    if (ownWorld) ownWorld.group.visible = false;
    renderer.setClearColor(0x000000, 0);
  }
  function releaseStage(g) {
    try { (g.canvas.getContext('webgl2') ?? g.canvas.getContext('webgl'))?.getExtension('WEBGL_lose_context')?.loseContext(); } catch { /* gone */ }
    g.canvas.remove();
  }
  function dropChamber() { chamberToken++; if (chamber?.gl) releaseStage(chamber.gl); chamberLayer.replaceChildren(); chamber = null; }
  async function showChamber(id) {
    if (id === chamberId) return;
    dropChamber();
    const was = chamberId; chamberId = id ?? null;
    if (!chamberId) { if (was) { renderer.setClearColor(0x000000, 1); const f = ownLevel; ownLevel = null; swapOutside(f); } return; }
    applyChamberLook();
    if (tour || flying) chambersSeen.push(chamberId);
    const token = chamberToken;
    if (chamberId.startsWith('voyage:')) {
      const [from, to] = chamberId.slice(7).split('>');
      const f = document.createElement('iframe');
      f.title = 'The voyage'; f.src = `./voyage.html?from=${from}&to=${to}&view=inside${bioLook() === 'neon' ? '&fluor=1' : ''}&embed=1`;   // WARM: its own red palette
      chamberLayer.append(f); chamber = { id: chamberId, frame: f };
      return;
    }
    const g = await CHAMBERS[chamberId]?.().catch(() => null);
    if (token !== chamberToken) { if (g) releaseStage(g); return; }
    if (!g) return;
    chamberLayer.append(g.canvas);
    g.resize(W, H, cappedRatio(W, H, quality.quality));
    chamber = { id: chamberId, gl: g };
  }
  function renderChamber(t) {
    if (!chamber?.gl) return;
    try {
      chamber.gl.render({ time: t, phi, speed: 0.004 + 0.006 * phi, stereo, labels: true, bpm: 72, heart: 0, dim: false, sector: 'cave', world: 'organismal', beat: 0.5 + 0.5 * Math.sin(t * 7.5) });
    } catch (e) { console.warn('chamber', chamber.id, e); dropChamber(); }
  }
  const lookHeading = () => new THREE.Vector3(-Math.sin(pan.x), 0, -Math.cos(pan.x));
  // THE AIRLOCK (an expedition's departure, after Human Universe's "Acceso EXPEDICIÓN 0X »" doors): two dark doors
  // close in front of the canopy, the expedition's sign lit over them; they part, and the first place is behind them
  const airlock = new THREE.Group(); airlock.visible = false; scene.add(airlock);
  const doorL = new THREE.Group(), doorR = new THREE.Group();
  {
    const plate = new THREE.MeshStandardMaterial({ color: '#3a4456', metalness: 0.6, roughness: 0.4, emissive: '#0e1a26' });
    for (const [d, sx] of [[doorL, -1], [doorR, 1]]) {
      const p = new THREE.Mesh(new THREE.BoxGeometry(2.4, 4.2, 0.12), plate); p.position.x = sx * 1.2; d.add(p);
      const edge = new THREE.Mesh(new THREE.BoxGeometry(0.04, 4.0, 0.14), new THREE.MeshBasicMaterial({ color: CYAN })); edge.position.x = sx * 0.03; d.add(edge);
      for (let k = 0; k < 4; k++) { const bar = new THREE.Mesh(new THREE.BoxGeometry(1.6, 0.03, 0.13), new THREE.MeshBasicMaterial({ color: '#5ee7ff' })); bar.position.set(sx * 1.3, -1.2 + k * 0.8, 0); d.add(bar); }
      airlock.add(d);
    }
    const frame = new THREE.Mesh(new THREE.TorusGeometry(3.1, 0.06, 8, 6, Math.PI * 2), new THREE.MeshBasicMaterial({ color: CYAN })); frame.rotation.z = Math.PI / 6; frame.scale.set(1.05, 0.85, 1); airlock.add(frame);
  }
  let airSign = null;
  function startAirlock(spec) {
    const exp = activeRoute.expedition ?? '';
    heading.copy(lookHeading());
    airlock.position.copy(SHIP_AT()).addScaledVector(heading, 3.4).setY(SEAT.y);
    airlock.lookAt(SHIP_AT().setY(SEAT.y));
    if (airSign) { airlock.remove(airSign); airSign.material.map.dispose(); airSign.material.dispose(); }
    airSign = label(`ACCESS · EXPEDITION ${exp} »  ${activeRoute.name.replace(/^EXPEDITION \d+ · /, '').split(' · ')[0]}`, { color: CYAN, size: 0.22 });
    airSign.position.set(0, 0.95, 0.12); airlock.add(airSign);            // on the doors, at eye height
    doorL.position.x = 0; doorR.position.x = 0; airlock.visible = true; keepAlpha();
    if ((spec.chamber ?? null) !== chamberId) showChamber(spec.chamber ?? null);
    else if (chamberId) chambersSeen.push(chamberId);                    // already outside (the route's start): seen too
    tour = { phase: 'airlock', t: 0, dur: 3.2, speed: 0, label: `EXPEDITION ${exp}`, spec };
    tourLog.push('airlock');
    markerTone(MARKS[0]);
  }
  // THE GOLD TUNNEL between two places on a floor (Human Universe's lit corridor): hexagonal frames of gold light
  // rushing past while the one place fades and the next comes up
  const tunnel = new THREE.Group(); tunnel.visible = false; scene.add(tunnel);
  const tunnelFrames = [];
  {
    const gold = new THREE.MeshBasicMaterial({ color: '#ffb347', transparent: true, opacity: 1, blending: THREE.AdditiveBlending, depthWrite: false, fog: false });
    for (let i = 0; i < 16; i++) {
      const f = new THREE.Group();
      for (let k = 0; k < 6; k++) {
        const a = k / 6 * Math.PI * 2 + Math.PI / 6, r = 3.2;
        const bar = new THREE.Mesh(new THREE.BoxGeometry(r * 0.92, 0.07, 0.07), gold);
        bar.position.set(Math.cos(a + Math.PI / 6) * r * 0.87, Math.sin(a + Math.PI / 6) * r * 0.87, 0); bar.rotation.z = a + Math.PI / 6 + Math.PI / 2;
        f.add(bar);
      }
      f.userData.z = i * 4.5; tunnel.add(f); tunnelFrames.push(f);
    }
  }
  function stepTunnel(dt, show) {
    tunnel.visible = show > 0.01;
    if (!tunnel.visible) return;
    tunnel.position.copy(SHIP_AT()); tunnel.lookAt(SHIP_AT().add(heading));
    for (const f of tunnelFrames) { f.userData.z = (f.userData.z - dt * 26 + 72) % 72; f.position.set(0, 0, f.userData.z + 1.5); f.scale.setScalar(1 + 0.004 * f.userData.z); }
    tunnelFrames[0].children[0].material.opacity = Math.min(1, show);
  }
  function startCruise(spec = {}) {
    if ((spec.chamber ?? null) !== chamberId) showChamber(spec.chamber ?? null);
    chamberLayer.style.opacity = '1';
    heading.copy(lookHeading());
    tour = { phase: 'cruise', t: 0, dur: spec.cruise ?? CRUISE_S, speed: spec.speed ?? 3, label: spec.label ?? levels[getLevel()].label.toUpperCase() };
    tourLog.push('cruise');
  }
  function startApproach() {
    const n = nextWaypoint();
    if (!n) { tour = { phase: 'arrived', t: 0, dur: 0, speed: 0, label: tour?.label ?? '' }; flying = false; bar.dataset.run = 'stop'; tourLog.push('arrived'); refresh(); return; }
    const spec = readRoute()[n.k] ?? {};
    if (n.thought) { startThought(n, spec); return; }
    const door = (n.floor < 0 || n.floor === getLevel()) && (spec.chamber || chamberId);   // a place on this level: a doorway
    if (n.floor < 0 && !door) { nextLeg(); startCruise(spec); refresh(); return; }       // a world only: no televator
    heading.copy(lookHeading());
    side.crossVectors(heading, new THREE.Vector3(0, 1, 0)).normalize();
    const d0 = chamberId || spec.chamber ? 60 : Math.max(40, (tour?.speed ?? 3) * APPROACH_S * 1.5);
    const name = door ? `⇢ ${spec.label ?? ''}` : `[T] ${n.floor < getLevel() ? '▼' : '▲'} ${n.floor + 1} ${levels[n.floor].label.toUpperCase()}`;
    buildTele(d0, name, n.floor < getLevel(), door);
    tour = { phase: 'approach', t: 0, dur: spec.approach ?? APPROACH_S, door, speed: tour?.speed ?? 3, label: spec.label ?? levels[n.floor].label.toUpperCase(), d0, dev: (Math.random() < 0.5 ? -1 : 1) * 0.14 * d0, gs: 0.08 * d0, dist: d0, wp: n, spec, marks: new Set(), lit: null, litAt: 0 };
    tourLog.push('approach');
  }
  // A THOUGHT (ISS-162): flown in place, link by link, its chain of concepts across the glass, each link lit as it is
  // passed and drawn as heavy as its stress (set on the waypoint's knob: at the end, along the way, or both); then the
  // waypoint leaves the plan and the cruise goes on. No sensor: the stress is what the person set.
  const THOUGHT_LINK_S = 2.4;
  let thoughtEl = null;
  const linkWeights = th => { const L = th.chain.length - 1, a = Math.max(0, Math.min(1, Number(th.amount) || 0));
    return Array.from({ length: L }, (_, i) => th.where === 'end' ? (i === L - 1 ? a : 0) : th.where === 'both' ? (i === L - 1 ? a : a / 2) : a); };
  const conceptWords = c => String(c).replace(/-/g, ' ').replace(/([a-z0-9])([A-Z])/g, '$1 $2').toLowerCase();
  function drawThought(th, link) {
    if (!thoughtEl) {
      thoughtEl = document.createElement('div');
      thoughtEl.className = 'cp3-thought';
      thoughtEl.style.cssText = 'position:absolute;left:50%;top:22%;transform:translateX(-50%);z-index:25;max-width:86%;padding:8px 14px;'
        + 'font:12px "Space Mono",monospace;color:#e6dcff;background:rgba(10,6,20,.72);border:1px solid rgba(200,162,255,.5);border-radius:6px;'
        + 'display:flex;flex-wrap:wrap;align-items:center;gap:4px 6px;pointer-events:none';
      container.append(thoughtEl);
    }
    const ws = linkWeights(th);
    thoughtEl.hidden = false;
    thoughtEl.innerHTML = `<b style="color:#c8a2ff;letter-spacing:.12em;margin-right:6px">◇ THOUGHT</b>` + th.chain.map((c, i) => {
      const passed = i <= link, rel = i ? `<span style="display:inline-block;width:${18 + 30 * ws[i - 1]}px;height:${2 + 8 * ws[i - 1]}px;background:${i <= link ? '#c8a2ff' : '#3a2f55'};border-radius:2px" title="${c.rel}"></span>` : '';
      return `${rel}<span style="opacity:${passed ? 1 : 0.35}${i === link ? ';color:#fff;text-shadow:0 0 8px #c8a2ff' : ''}">${conceptWords(c.concept)}</span>`;
    }).join('');
  }
  function startThought(n, spec) {
    heading.copy(lookHeading());
    tour = { phase: 'thought', t: 0, dur: THOUGHT_LINK_S * (n.thought.chain.length - 1), speed: 0.6, label: `◇ ${spec.label ?? 'THOUGHT'}`.toUpperCase(), spec, thought: n.thought, link: 0 };
    drawThought(n.thought, 0);
    tourLog.push('thought');
    refresh();
  }
  // A WORM waypoint reached (ISS-158): the document's claim on the glass for a while, the evidence of the jump
  let wormEl = null, wormTimer = 0;
  function showWorm(w) {
    if (!w) return;
    if (!wormEl) {
      wormEl = document.createElement('div');
      wormEl.className = 'cp3-worm';
      wormEl.style.cssText = 'position:absolute;left:50%;top:30%;transform:translateX(-50%);z-index:25;max-width:70%;padding:8px 14px;'
        + 'font:12px "Space Mono",monospace;color:#d9fbff;background:rgba(4,14,20,.74);border:1px solid rgba(94,231,255,.5);border-radius:6px;pointer-events:none';
      container.append(wormEl);
    }
    const name = id => (levels.find(f => f.id === id)?.label ?? id).toUpperCase();
    wormEl.innerHTML = `<b style="color:#5ee7ff;letter-spacing:.12em">◎ WORM</b> ${esc(name(w.from))} → ${esc(name(w.to))}<br><i>"${esc(w.quote)}"</i>`
      + `<br><small style="color:#7d88a6">${esc(w.document)} l.${w.line} · similarity ${Number(w.similarity).toFixed(2)} · interpretive: the document's claim, not a road</small>`;
    wormEl.hidden = false;
    clearTimeout(wormTimer); wormTimer = setTimeout(() => { wormEl.hidden = true; }, 9000);
  }
  function endTour() { if (thoughtEl) thoughtEl.hidden = true; tour = null; tele.visible = false; airlock.visible = false; tunnel.visible = false; travel.set(0, 0, 0); showChamber(null); chamberLayer.style.opacity = '1'; }
  function stepTour(dt, now) {
    if (!tour || !flying) return;
    const ds = dt * tourSpeed;
    tour.t += ds;
    if (tour.phase === 'airlock') {
      const p = Math.min(1, Math.max(0, (tour.t - 1.0) / 1.8)), e = p * p * (3 - 2 * p);
      doorL.position.x = -e * 2.9; doorR.position.x = e * 2.9;
      if (tour.t >= tour.dur) { airlock.visible = false; startCruise(tour.spec); }
      return;
    }
    if (tour.phase === 'cruise') {
      const md = mediumOf(getLevel());
      travel.addScaledVector(heading, -tour.speed * MEDIA[md].speed * ds);
      travel.y = md === 'liquid' ? Math.sin(now / 1400) * 0.5 : md === 'vacuum' ? Math.sin(now / 5000) * 0.2 : 0;   // the sub rides the current
      if (tour.t >= tour.dur) startApproach();
    } else if (tour.phase === 'approach') {
      const p = Math.min(1, tour.t / tour.dur), dist = 3 + (tour.d0 - 3) * (1 - p) ** 1.15;
      travel.addScaledVector(heading, -(tour.dist - dist));
      tour.dist = dist;
      const k = (1 - p) ** 1.5;                                            // the needles centre as the ship lines up
      tele.position.copy(SHIP_AT()).addScaledVector(heading, dist).addScaledVector(side, tour.dev * k).add(new THREE.Vector3(0, -tour.gs * k - 1.2, 0));
      tele.lookAt(SHIP_AT().setY(tele.position.y));
      for (const m of MARKS) if (p >= m.at && !tour.marks.has(m.id)) { tour.marks.add(m.id); tour.lit = m; tour.litAt = now; markerTone(m); }
      if (p >= 1) {
        lastReached = tour.spec;
        if (chamberId || tour.spec.chamber) { tour.phase = 'door'; tour.t = 0; tour.swapped = false; tourLog.push(tour.door ? 'door' : 'jump'); chamberLayer.style.opacity = '0'; }
        else { tour.phase = 'jump'; tourLog.push('jump'); nextLeg(); refresh(); }
      }
    } else if (tour.phase === 'door') {
      // through the doorway (or the televator, with a level's zoom): the chamber fades, the next is made, it fades in
      if (!tour.swapped && tour.t >= 1.2) { tour.swapped = true; tele.visible = false; nextLeg(); showChamber(tour.spec.chamber ?? null); chamberLayer.style.opacity = '1'; refresh(); }
      if (tour.swapped && tour.t >= 2.6 && !jump) startCruise(tour.spec);
    } else if (tour.phase === 'jump') {
      if (!jump && ownLevel === levels[getLevel()]?.id) startCruise(tour.spec);
    } else if (tour.phase === 'thought') {
      travel.addScaledVector(heading, -tour.speed * ds);
      const link = Math.min(tour.thought.chain.length - 1, Math.floor(tour.t / THOUGHT_LINK_S) + 1);
      if (link !== tour.link) { tour.link = link; drawThought(tour.thought, link); }
      if (tour.t >= tour.dur) { lastReached = tour.spec; thoughtEl.hidden = true; nextLeg(); startCruise({}); refresh(); }
    }
  }
  // THE TELEVATOR: a gate facing the approach, a shaft of light through the floors (its rings running down for a zoom in,
  // up for out), its landing strip back towards the ship: the centre line's sequenced flashers and the edge lights
  const tele = new THREE.Group(); tele.visible = false; scene.add(tele);
  const additive = (color, opacity = 1) => new THREE.MeshBasicMaterial({ color, transparent: true, opacity, blending: THREE.AdditiveBlending, depthWrite: false, fog: false });
  const teleRings = [], teleLights = [], teleShaft = new THREE.Group();
  let teleDown = true, teleLabel = null;
  {
    tele.add(new THREE.Mesh(new THREE.TorusGeometry(6, 0.32, 16, 128), additive(CYAN, 0.95)));
    tele.add(new THREE.Mesh(new THREE.TorusGeometry(7.2, 0.08, 8, 128), additive(HUD, 0.8)));
    const veil = new THREE.Mesh(new THREE.CircleGeometry(6, 64), additive('#1a6c80', 0.25)); tele.add(veil);
    teleShaft.add(new THREE.Mesh(new THREE.CylinderGeometry(1.6, 1.6, 260, 32, 1, true), additive('#5ee7ff', 0.18)));
    teleShaft.add(new THREE.Mesh(new THREE.CylinderGeometry(0.4, 0.4, 260, 12, 1, true), additive('#e8fbff', 0.55)));
    for (let i = 0; i < 14; i++) { const r = new THREE.Mesh(new THREE.TorusGeometry(3.2, 0.12, 8, 64), additive(CYAN, 0.7)); r.rotation.x = Math.PI / 2; r.userData.y0 = -130 + i * 20; teleShaft.add(r); teleRings.push(r); }
    tele.add(teleShaft);
  }
  const teleStrip = new THREE.Group(); tele.add(teleStrip);
  function buildTele(d0, name, down, door = false) {
    teleDown = down; teleShaft.visible = !door;           // a doorway between places: the gate and its strip, no shaft
    teleStrip.traverse(o => { o.material?.dispose?.(); });
    teleStrip.clear(); teleLights.length = 0;
    const lamp = new THREE.SpriteMaterial({ map: glowTexture('#ffffff', '#ffd27a'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, fog: false });
    const edge = new THREE.SpriteMaterial({ map: glowTexture('#ffffff', '#5ee7ff'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, fog: false });
    for (let z = 9; z < d0 + 10; z += 5) { const s = new THREE.Sprite(lamp.clone()); s.position.set(0, -5, z); s.scale.setScalar(3); teleStrip.add(s); teleLights.push(s); }
    for (let z = 0; z < d0 + 10; z += 9) for (const x of [-8, 8]) { const s = new THREE.Sprite(edge); s.position.set(x, -5, z); s.scale.setScalar(1.8); teleStrip.add(s); }
    if (teleLabel) { tele.remove(teleLabel); teleLabel.material.map.dispose(); teleLabel.material.dispose(); }
    teleLabel = label(name, { color: door ? '#ff7ad9' : CYAN, size: 1.6 }); teleLabel.material.fog = false; teleLabel.position.set(0, 9.5, 0); tele.add(teleLabel);
    tele.visible = true;
    keepAlpha();
  }
  function animateTele(t) {
    if (!tele.visible) return;
    for (const r of teleRings) r.position.y = ((r.userData.y0 + (teleDown ? -1 : 1) * t * 24) % 260 + 390) % 260 - 130;
    const n = teleLights.length, run = (t * 2.2) % 1;                       // the rabbit: a flash running in towards the gate
    teleLights.forEach((s, i) => { const at = 1 - i / Math.max(1, n - 1); s.material.opacity = 0.25 + 0.75 * Math.max(0, 1 - Math.abs(at - run) * 9); });
  }
  const outside = new THREE.Group();
  const OUTSIDE_AT = new THREE.Vector3(12, 13, -100);
  outside.position.copy(OUTSIDE_AT);
  scene.add(outside);
  let outsideWorld = null;
  function buildOutside() {
    outside.clear();
    const w = bodies.find(b => b.id === targetId);
    const k = kindOf(w);
    const r = { 0: 15, 1: 20, 2: 26, 3: 8, 4: 5 }[k];
    const mat = worldMaterial(w);
    mat.uniforms.uLight.value.copy(LIGHT);
    outsideWorld = new THREE.Mesh(new THREE.SphereGeometry(r, 96, 64), mat);
    outsideWorld.rotation.z = THREE.MathUtils.degToRad(w.Obliquity ?? 10);
    outside.add(outsideWorld);
    if (k === KIND.GasGiant) {                                   // the rings
      const ring = new THREE.Mesh(new THREE.RingGeometry(r * 1.35, r * 2.2, 160, 1), new THREE.ShaderMaterial({
        transparent: true, side: THREE.DoubleSide, depthWrite: false,
        uniforms: { uIn: { value: r * 1.35 }, uOut: { value: r * 2.2 } },
        vertexShader: 'varying vec3 vP; void main() { vP = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
        fragmentShader: `uniform float uIn, uOut; varying vec3 vP;
          void main() { float t = (length(vP.xy) - uIn) / (uOut - uIn);
            float a = (0.35 + 0.35 * sin(t * 60.0) * sin(t * 13.0)) * smoothstep(0.0, 0.05, t) * smoothstep(1.0, 0.9, t) * (t > 0.55 && t < 0.6 ? 0.15 : 1.0);
            gl_FragColor = vec4(vec3(0.85, 0.76, 0.62) * (0.6 + 0.4 * t), a * 0.8); }`,
      }));
      ring.rotation.x = Math.PI / 2 - 0.2; ring.rotation.y = 0.12;
      outside.add(ring);
    }
    if (k === KIND.Comet) {                                     // the coma and two tails, away from T-0
      const coma = new THREE.Sprite(new THREE.SpriteMaterial({ map: glowTexture('#e8fbff', '#7fd0ff'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending }));
      coma.scale.set(40, 40, 1); outside.add(coma);
      // the ion tail straight back from T-0 (blue), the dust tail curving off it (pale): each fading along its length
      const away = new THREE.Vector3(0.55, -0.12, -1).normalize();
      for (const [len, width, color, bend] of [[150, 5, '#8fd8ff', 0], [110, 9, '#ffeccc', 0.35]]) {
        const geo = new THREE.CylinderGeometry(width, 1.2, len, 24, 8, true);
        geo.translate(0, len / 2, 0);
        const tail = new THREE.Mesh(geo, new THREE.ShaderMaterial({
          transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide,
          uniforms: { uColor: { value: new THREE.Color(color) }, uLen: { value: len } },
          vertexShader: 'varying float vT; varying vec3 vN; varying vec3 vV; uniform float uLen; void main() { vT = position.y / uLen; vN = normalize(normalMatrix * normal); vec4 mv = modelViewMatrix * vec4(position, 1.0); vV = normalize(-mv.xyz); gl_Position = projectionMatrix * mv; }',
          fragmentShader: 'varying float vT; varying vec3 vN; varying vec3 vV; uniform vec3 uColor; void main() { float edge = abs(dot(normalize(vN), normalize(vV))); gl_FragColor = vec4(uColor * pow(1.0 - vT, 2.2) * 0.5 * edge, 1.0); }',
        }));
        tail.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), away.clone().add(new THREE.Vector3(0, -bend, bend * 0.4)).normalize());
        outside.add(tail);
      }
    }
  }

  // ---------------------------------------------------------------- the cage: struts, glass, the dash like a table
  const metal = new THREE.MeshStandardMaterial({ color: '#1a1d26', metalness: 0.75, roughness: 0.38 });
  const lit = new THREE.MeshBasicMaterial({ color: CYAN });
  const cage = new THREE.Group();
  scene.add(cage);
  cage.add(tube([[-1.55, 0.82, -0.62], [-1.42, 1.75, -1.02], [-0.8, 2.45, -1.12], [0, 2.62, -1.1], [0.8, 2.45, -1.12], [1.42, 1.75, -1.02], [1.55, 0.82, -0.62]], 0.055, metal));
  for (const sx of [-1, 1]) {
    // the two great struts, from the dash's corners up and back over the head (Elite's V)
    cage.add(tube([[sx * 1.12, 0.84, -0.95], [sx * 0.95, 1.7, -1.1], [sx * 0.5, 2.38, -0.85], [sx * 0.16, 2.6, 0.2]], 0.06, metal));
    cage.add(tube([[sx * 1.55, 0.82, -0.62], [sx * 1.62, 0.84, 0.3], [sx * 1.5, 0.86, 1.2]], 0.05, metal));     // the sills
    cage.add(tube([[sx * 1.42, 1.75, -1.02], [sx * 1.5, 1.95, 0.2], [sx * 1.3, 2.0, 1.3]], 0.045, metal));      // the side ribs
    const ring = new THREE.Mesh(new THREE.TorusGeometry(0.055, 0.008, 8, 32), lit);
    ring.position.set(sx * 0.97, 1.62, -1.06); ring.lookAt(SEAT);
    cage.add(ring);
    // a strip of light along each great strut
    cage.add(tube([[sx * 1.075, 0.9, -0.92], [sx * 0.91, 1.7, -1.06], [sx * 0.48, 2.33, -0.8]], 0.004, new THREE.MeshBasicMaterial({ color: '#b85a14' })));
  }
  // ROUND (the author, 3 Dec 23:40: "make the 3D cockpit fully round, so I can get a full 360 view, and the desk 360
  // too"): the arch and the great struts again behind the seat, mirrored about it
  const back = pts => pts.map(([x, y, z]) => [x, y, 2 * SEAT.z - z]);
  cage.add(tube(back([[-1.55, 0.82, -0.62], [-1.42, 1.75, -1.02], [-0.8, 2.45, -1.12], [0, 2.62, -1.1], [0.8, 2.45, -1.12], [1.42, 1.75, -1.02], [1.55, 0.82, -0.62]]), 0.055, metal));
  for (const sx of [-1, 1]) {
    cage.add(tube(back([[sx * 1.12, 0.84, -0.95], [sx * 0.95, 1.7, -1.1], [sx * 0.5, 2.38, -0.85], [sx * 0.16, 2.6, 0.2]]), 0.06, metal));
    cage.add(tube(back([[sx * 1.075, 0.9, -0.92], [sx * 0.91, 1.7, -1.06], [sx * 0.48, 2.33, -0.8]]), 0.004, new THREE.MeshBasicMaterial({ color: '#b85a14' })));
  }
  // the glass: a canopy bubble all round, seen by its edges (fresnel), a faint sheen and dust
  const glass = new THREE.Mesh(new THREE.SphereGeometry(2.6, 96, 32, 0, Math.PI * 2, 0, Math.PI * 0.62), new THREE.ShaderMaterial({
    transparent: true, depthWrite: false, side: THREE.BackSide, blending: THREE.AdditiveBlending,
    uniforms: { uTime: { value: 0 }, uPhi: { value: 0.5 } },
    vertexShader: 'varying vec3 vN; varying vec3 vV; varying vec3 vW; void main() { vN = normalize(normalMatrix * normal); vec4 mv = modelViewMatrix * vec4(position, 1.0); vV = normalize(-mv.xyz); vW = position; gl_Position = projectionMatrix * mv; }',
    // the canopy is the ship's own field (the vessel is a soma field holding its shape, ship.js's FIELD skin): its field
    // lines, meridians and parallels, a pulse running down them at the heart's rate, all brighter as Φ rises
    fragmentShader: `uniform float uTime, uPhi; varying vec3 vN; varying vec3 vV; varying vec3 vW;
      float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
      void main() { float f = pow(1.0 - abs(dot(normalize(vN), normalize(vV))), 2.5);
        float dust = step(0.997, h(floor(vW.xz * 160.0))) * 0.25;
        vec3 n = normalize(vW); float lon = atan(n.z, n.x), lat = asin(clamp(n.y, -1.0, 1.0));
        float mer = smoothstep(0.985, 1.0, cos(lon * 18.0)), par = smoothstep(0.97, 1.0, cos(lat * 22.0));
        float beat = pow(max(0.0, sin(uTime * 6.2832 * (64.0 + 40.0 * uPhi) / 60.0)), 8.0);
        float pulse = smoothstep(0.08, 0.0, abs(fract(lat * 0.6 - uTime * 0.35) - 0.5));
        float field = (mer + par * 0.6) * (0.05 + 0.1 * uPhi + 0.12 * beat + 0.25 * pulse * mer);
        gl_FragColor = vec4(vec3(0.45, 0.7, 1.0) * (0.03 + f * 0.22) + vec3(0.37, 0.9, 1.0) * field + dust * vec3(0.6), 1.0); }`,
  }));
  glass.position.set(0, 0.8, SEAT.z);
  cage.add(glass);
  // THE FORCE FIELD: hexagons just inside the glass, popping on one by one until the outside is shut, off the same way
  const shield = new THREE.Mesh(new THREE.SphereGeometry(2.5, 96, 48, 0, Math.PI * 2, 0, Math.PI * 0.64), new THREE.ShaderMaterial({
    transparent: true, depthWrite: false, side: THREE.BackSide, uniforms: { uShield: { value: 0 }, uTime: { value: 0 } },
    vertexShader: 'varying vec3 vW; void main() { vW = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
    fragmentShader: `uniform float uShield, uTime; varying vec3 vW;
      float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
      float hexd(vec2 p) { p = abs(p); return max(dot(p, vec2(0.5, 0.8660254)), p.x); }
      void main() {
        vec3 n = normalize(vW); vec2 q = vec2(atan(n.z, n.x) * 7.0, asin(clamp(n.y, -1.0, 1.0)) * 8.0);
        vec2 r = vec2(1.0, 1.7320508), hh = r * 0.5;
        vec2 a = mod(q, r) - hh, b = mod(q - hh, r) - hh, g = dot(a, a) < dot(b, b) ? a : b;
        float on = step(h(floor((q - g) * 4.0)) * 0.9 + 0.05, uShield);
        float edge = smoothstep(0.38, 0.47, hexd(g));
        float wave = 0.5 + 0.5 * sin(q.y * 1.3 - uTime * 4.0);
        vec3 c = mix(vec3(0.02, 0.06, 0.1), vec3(0.37, 0.9, 1.0), edge * (0.6 + 0.4 * wave));
        gl_FragColor = vec4(c, on * (0.93 + 0.07 * edge) + edge * uShield * 0.3);
      }`,
  }));
  shield.position.copy(glass.position); shield.visible = false; shield.renderOrder = 2;
  scene.add(shield);                                   // not the cage's: in FRONT (no cockpit) it closes round the nose
  // the dash: a ring table round the seat, its edges lit; its top dark, brushed in circles, no grid (the author, 4 Dec:
  // "the square lines, kinda distracting ... give the desk some dark texture"); nothing under it but the glass floor
  {
    const s = new THREE.Shape();
    s.absarc(0, SEAT.z, 1.66, 0, Math.PI * 2, false);
    const hole = new THREE.Path(); hole.absarc(0, SEAT.z, 0.95, 0, Math.PI * 2, true); s.holes.push(hole);
    const geo = new THREE.ExtrudeGeometry(s, { depth: 0.07, bevelEnabled: true, bevelSize: 0.012, bevelThickness: 0.012, bevelSegments: 2, curveSegments: 128 });
    geo.rotateX(Math.PI / 2);
    const dash = new THREE.Mesh(geo, new THREE.ShaderMaterial({
      vertexShader: 'varying vec3 vW; varying vec3 vN; void main() { vW = (modelMatrix * vec4(position, 1.0)).xyz; vN = normal; gl_Position = projectionMatrix * viewMatrix * vec4(vW, 1.0); }',
      fragmentShader: `varying vec3 vW; varying vec3 vN;
        float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
        float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1,0)), f.x), mix(h(i + vec2(0,1)), h(i + vec2(1,1)), f.x), f.y); }
        void main() {
          float top = step(0.5, vN.y);
          vec2 q = vW.xz - vec2(0.0, ${SEAT.z.toFixed(2)}); float r = length(q), a = atan(q.y, q.x);
          float brush = n2(vec2(r * 140.0, a * 2.0)) * 0.6 + n2(vec2(r * 420.0, a * 6.0)) * 0.4;   // brushed in circles
          float sheen = pow(max(0.0, cos(a + 1.2)), 5.0);                                            // a soft highlight
          vec3 c = vec3(0.016, 0.018, 0.024) * (0.75 + 0.6 * brush) + top * vec3(0.05, 0.055, 0.07) * sheen * (0.4 + 0.6 * brush);
          gl_FragColor = vec4(c, 1.0); }`,
    }));
    dash.position.set(0, DASH_Y, 0.0);
    cage.add(dash);
    const edge = new THREE.LineSegments(new THREE.EdgesGeometry(geo, 30), holoLine(0.55));
    edge.position.copy(dash.position);
    cage.add(edge);
    // its face: a skirt down to the floor
    // the floor: glass, the world under it; the arena's circles and spokes faint on it (Tron's)
    const floor = new THREE.Mesh(new THREE.CircleGeometry(2.55, 128), new THREE.ShaderMaterial({
      transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide,
      vertexShader: 'varying vec2 vP; void main() { vP = position.xy; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
      fragmentShader: `varying vec2 vP;
        void main() { float r = length(vP), a = atan(vP.y, vP.x);
          float ring = smoothstep(0.012, 0.0, abs(fract(r / 0.3) - 0.5) * 0.3 - 0.144);
          float spoke = smoothstep(0.004, 0.0, abs(fract(a / 0.2618 + 0.5) - 0.5) * r * 0.2618) * step(0.6, r);
          float edge = smoothstep(0.03, 0.0, abs(r - 2.5));
          vec3 c = vec3(0.37, 0.9, 1.0) * (ring * 0.16 + spoke * 0.07 + edge * 0.5) * smoothstep(2.6, 0.4, r + 0.3 * (1.0 - edge));
          gl_FragColor = vec4(c, 1.0); }`,
    }));
    floor.rotation.x = -Math.PI / 2; floor.position.set(0, 0.02, SEAT.z);
    cage.add(floor);
  }

  // ---------------------------------------------------------------- the domes on the table: THE WORLDS, THE SHIP, the journey
  // (the author, 3 Dec 21:09: "the worlds needs a glass dome, like the other two ... if it's two layers, that depicted
  // under the dome too ... what we don't have is a visual of the journey: the waypoints in 3D, around our table, each
  // linked to the next ... the ship dome to the left, our current in the middle, the next dome to the right is the next
  // destination, moving right around our desktop ... our cockpit is either HUD on the glass OR under a dome"). Along the
  // table's front edge, left to right: THE WORLDS, THE SHIP, NOW (big), NEXT, and the waypoints after it, laser-linked.
  const holos = new THREE.Group();
  scene.add(holos);
  const TABLE_Y = 0.78;
  // a point on the table's front arc, t from 0 (far left) to 1 (far right)
  // (round the seat now: 0 to 1 the arc before the pilot as it was; on past 1 the waypoints go on round, behind)
  const onTable = t => { const a = Math.PI * (1.22 + 0.56 * t); return new THREE.Vector3(Math.cos(a) * 1.4, TABLE_Y + 0.004, SEAT.z + Math.sin(a) * 1.4); };
  const SLOTS = { worlds: 0.12, ship: 0.31, now: 0.5, next: [0.67, 0.81, 0.95, 1.12, 1.32, 1.55, 1.8, 2.05, 2.3, 2.55, 2.8, 3.05, 3.3] };
  // a dome's base (the author, 4 Dec: "a neon disk at the base of the domes at the outer edge, with some thin round
  // circles inwards, like the game arena in Tron"): a dark disc, a neon ring at its edge, thin circles in to the centre
  const socket = (g, r, color) => {
    const base = new THREE.Mesh(new THREE.CircleGeometry(r * 1.12, 96), new THREE.ShaderMaterial({
      uniforms: { uColor: { value: new THREE.Color(color) } },
      vertexShader: 'varying vec2 vP; void main() { vP = position.xy; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
      fragmentShader: `uniform vec3 uColor; varying vec2 vP;
        void main() { float r = length(vP) / ${(r * 1.12).toFixed(4)};
          float neon = smoothstep(0.86, 0.93, r) * smoothstep(1.0, 0.95, r);
          float rings = smoothstep(0.012, 0.0, abs(fract(r * 5.0) - 0.5) - 0.488) * step(r, 0.82);
          vec3 c = vec3(0.012, 0.013, 0.02) + uColor * (neon * 1.6 + rings * 0.45 + 0.04 * (1.0 - r));
          gl_FragColor = vec4(c, 1.0); }`,
    }));
    base.rotation.x = -Math.PI / 2; base.position.y = 0.0015; g.add(base);
    const rim = new THREE.Mesh(new THREE.TorusGeometry(r * 1.1, 0.0065, 8, 128), new THREE.MeshBasicMaterial({ color }));
    rim.rotation.x = Math.PI / 2; rim.position.y = 0.003; g.add(rim);
  };
  // a glass hemisphere: clear in the middle, lit at its edge (fresnel), the colour of what it holds
  const glassDome = (r, color) => new THREE.Mesh(new THREE.SphereGeometry(r, 48, 24, 0, Math.PI * 2, 0, Math.PI / 2), new THREE.ShaderMaterial({
    transparent: true, depthWrite: false, side: THREE.DoubleSide, blending: THREE.AdditiveBlending, uniforms: { uColor: { value: new THREE.Color(color) } },
    vertexShader: 'varying vec3 vN; varying vec3 vV; varying float vY; void main() { vN = normalize(normalMatrix * normal); vec4 mv = modelViewMatrix * vec4(position, 1.0); vV = normalize(-mv.xyz); vY = position.y; gl_Position = projectionMatrix * mv; }',
    fragmentShader: 'uniform vec3 uColor; varying vec3 vN; varying vec3 vV; varying float vY; void main() { float f = pow(1.0 - abs(dot(normalize(vN), normalize(vV))), 2.2); gl_FragColor = vec4(uColor * (0.03 + 0.55 * f) + vec3(0.9) * pow(f, 6.0) * 0.25, 1.0); }',
  }));
  /** A dome on the table at slot t: socket, glass, wire ribs; a hit sphere for clicks; its label above. */
  function domeAt(t, r, color, text) {
    const g = new THREE.Group();
    g.position.copy(onTable(t));
    socket(g, r, color);
    g.add(glassDome(r, color), domeLines(r, color, 0.22));
    const hitSphere = new THREE.Mesh(new THREE.SphereGeometry(r, 16, 8, 0, Math.PI * 2, 0, Math.PI / 2), new THREE.MeshBasicMaterial({ visible: false }));
    g.add(hitSphere);
    const l = label(text, { color, size: r > 0.15 ? 0.034 : 0.026 }); l.position.set(0, r + 0.04, 0); g.add(l);
    g.userData = { hit: hitSphere, label: l, r };
    holos.add(g);
    return g;
  }
  // lines (a form's polylines, [x, y, z] each) as a hologram fitted inside a dome of radius r
  function fitLines(lines, r, color, opacity = 0.75) {
    // ONE drawing for all the lines (segments): a line object each was thousands of draw calls a frame once the domes
    // held the generators' rules (5,800 at the stars, 4 Dec: the cockpit black on the author's 4K screen)
    const g = new THREE.Group(), m = holoLine(opacity, color), seg = [];
    for (const l of lines) for (let k = 0; k + 1 < l.length; k++) seg.push(...l[k], ...l[k + 1]);
    const geo = new THREE.BufferGeometry(); geo.setAttribute('position', new THREE.Float32BufferAttribute(seg, 3));
    g.add(new THREE.LineSegments(geo, m));
    const box = new THREE.Box3().setFromObject(g), c = box.getCenter(new THREE.Vector3()), size = box.getSize(new THREE.Vector3());
    const k = (r * 1.15) / Math.max(size.x, size.y, size.z, 1e-6);
    g.children.forEach(o => o.geometry.translate(-c.x, -c.y, -c.z));
    g.scale.setScalar(k);
    g.position.y = Math.min(r * 0.5, r - size.y * k / 2 - 0.004) ;
    return g;
  }

  // THE WORLDS: two layers under one dome: T-0's system on its floor (SpaceEngine's map: laser-line orbits, the plane's
  // grid, a stem from each world) and above it the five worlds on a ring, one the target; a click on one targets it
  const WR = 0.15;
  const worldsDome = domeAt(SLOTS.worlds, WR, HUD, 'THE WORLDS');
  const map = new THREE.Group();
  worldsDome.add(map);
  const MAP_R = WR * 0.9;
  const radial = au => MAP_R * Math.log1p(au / 0.35) / Math.log1p(36 / 0.35);
  const toMap = ([x, y, z]) => { const r = Math.hypot(x, y), k = r > 0 ? radial(r) / r : 0; return new THREE.Vector3(x * k, 0.01 + z * k * 3, -y * k); };
  {
    for (const au of [0.5, 1, 2, 5, 10, 20, 35]) {
      const pts = []; for (let k = 0; k <= 96; k++) { const a = k / 96 * Math.PI * 2; pts.push(new THREE.Vector3(Math.cos(a) * radial(au), 0.01, Math.sin(a) * radial(au))); }
      map.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts), holoLine(0.16, CYAN)));
    }
    const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: glowTexture('#fff6dc', '#ffb14a'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending }));
    s.scale.set(0.04, 0.04, 1); s.position.y = 0.01; map.add(s);
  }
  const marks = bodies.map(w => {
    const isMoon = w.ParentBody !== 'T-0';
    if (!isMoon) map.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints(outline(w.orbit, 160).map(toMap)), holoLine(0.65)));
    const dot = new THREE.Sprite(new THREE.SpriteMaterial({ map: glowTexture('#ffe2b8', '#ff8a2a'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending }));
    dot.scale.set(0.016, 0.016, 1);
    const stem = new THREE.Line(new THREE.BufferGeometry().setFromPoints([new THREE.Vector3(), new THREE.Vector3()]), holoLine(0.8, CYAN));
    map.add(dot, stem);
    return { w, isMoon, dot, stem };
  });
  const ring = new THREE.Group(); ring.position.y = WR * 0.62; worldsDome.add(ring);   // the second layer
  const minis = bodies.map((w, i) => {
    const a = i / bodies.length * Math.PI * 2;
    const ball = new THREE.Mesh(new THREE.SphereGeometry(0.022, 24, 16), worldMaterial(w, { holo: true }));
    ball.position.set(Math.cos(a) * WR * 0.5, 0, Math.sin(a) * WR * 0.5);
    ball.userData = { act: 'world', id: w.id };
    const l = label(w.name, { size: 0.011 }); l.position.copy(ball.position).add(new THREE.Vector3(0, 0.03, 0));
    ring.add(ball, l);
    return { w, ball };
  });

  // THE SHIP: the vessel's own field lines, fitted to its dome, turning; the ship is a soma field
  const SR = 0.12;
  const shipDome = domeAt(SLOTS.ship, SR, CYAN, 'THE SHIP');
  if (shipObject) {
    const lines = [];
    shipObject.traverse(o => {
      if (!(o.isLine || o.isLineSegments) || !o.visible) return;
      const p = o.geometry.getAttribute('position'); if (!p) return;
      const pts = []; for (let k = 0; k < p.count; k++) pts.push([p.getX(k), p.getY(k), p.getZ(k)]);
      if (o.isLineSegments) for (let k = 0; k + 1 < pts.length; k += 2) lines.push([pts[k], pts[k + 1]]); else lines.push(pts);
    });
    if (lines.length) { const h = fitLines(lines, SR, CYAN, 0.22); h.rotation.x = -0.25; shipDome.add(h); shipDome.userData.holo = h; }
  }

  // THE JOURNEY: NOW in the middle, its level's own body (vessel-forms.js) in amber; NEXT and the waypoints after it to the
  // right, in cyan, each its level's body or its world; laser lines from each to the next; a click on one flies there
  const journey = new THREE.Group(); holos.add(journey);
  let journeyKey = '';
  function holoFor(wp, r, color) {
    if (wp.world) { const w = bodies.find(b => b.id === wp.world); if (w) { const b = new THREE.Mesh(new THREE.SphereGeometry(r * 0.5, 32, 24), worldMaterial(w, { holo: true })); b.position.y = r * 0.5; return b; } }
    const id = wp.floor >= 0 ? levels[wp.floor].id : null;
    // a level with a world of its own: its generator's rule in small (the zoomable idea on the table, ISS-159)
    const gen = id && worldForLevel(id);
    if (gen && WORLDS[gen].holo) return fitLines(WORLDS[gen].holo(), r, color, 0.8);
    return fitLines(formLines(id ? formFor(id) : 'ship'), r, color, 0.7);
  }
  function buildJourney() {
    const lv = getLevel(), route = readRoute();
    const ahead = [];
    for (const [k, st] of route.entries()) {
      const q = new URLSearchParams(st.view ?? ''), f = levelOfView(st.view ?? ''), w = q.get('world');
      if ((f >= 0 && f !== lv) || (w && w !== targetId) || (!w && f < 0 && q.get('voyage'))) ahead.push({ k, floor: f, world: w, place: q.get('voyage'), label: st.label });
      if (ahead.length >= SLOTS.next.length) break;
    }
    const key = JSON.stringify([lv, targetId, ahead]);
    if (key === journeyKey) return;
    journeyKey = key;
    journey.traverse(o => { o.geometry?.dispose?.(); });
    journey.clear();
    holos.children.filter(o => o.userData?.journey).forEach(o => holos.remove(o));
    const now = domeAt(SLOTS.now, 0.22, HUD, `NOW · ${lv + 1} ${levels[lv].label.toUpperCase()}`);
    now.userData.journey = true; now.userData.act = 'now';
    now.add(Object.assign(holoFor({ floor: lv }, 0.22, HUD), { name: 'holo' }));
    const pts = [onTable(SLOTS.now).setY(TABLE_Y + 0.01)];
    ahead.forEach((wp, i) => {
      const name = wp.label ?? [wp.floor >= 0 ? levels[wp.floor].label.toUpperCase() : null, wp.world ? bodies.find(b => b.id === wp.world)?.name : null, wp.place?.toUpperCase()].filter(Boolean).join(' · ');
      const dr = i === 0 ? 0.15 : i < 3 ? 0.11 : 0.09;
      const d = domeAt(SLOTS.next[i], dr, i === 0 ? CYAN : '#3b9fb3', `${i === 0 ? 'NEXT' : `+${i}`} · ${name}`);
      d.userData.journey = true; d.userData.act = 'waypoint'; d.userData.k = wp.k;
      d.add(Object.assign(holoFor(wp, dr, CYAN), { name: 'holo' }));
      pts.push(onTable(SLOTS.next[i]).setY(TABLE_Y + 0.01));
    });
    // the legs: laser lines along the table from NOW through each waypoint, and a faint tether from the ship to NOW
    if (pts.length > 1) {
      const curve = new THREE.CatmullRomCurve3(pts);
      journey.add(new THREE.Mesh(new THREE.TubeGeometry(curve, 96, 0.004, 6), new THREE.MeshBasicMaterial({ color: CYAN, transparent: true, opacity: 0.85, blending: THREE.AdditiveBlending })));
    }
    journey.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints([onTable(SLOTS.ship).setY(TABLE_Y + 0.01), onTable(SLOTS.now).setY(TABLE_Y + 0.01)]), holoLine(0.35, HUD)));
  }
  function flyToWaypoint(k) {
    const r = readRoute(), st = r[k]; if (!st) return;
    const q = new URLSearchParams(st.view ?? ''), f = levelOfView(st.view ?? '');
    if (q.get('world')) select(q.get('world'));
    setEraTo(eraOfView(st.view ?? ''));
    showWorm(st.worm);
    if (f >= 0) goLevel(f);
    writeRoute(r.slice(k + 1));                  // the waypoints before it are passed, it is reached
  }

  // ---------------------------------------------------------------- THE HUD on the glass, and everything else IN the cockpit
  // (the author, 3 Dec 20:25: "the HUD becomes a proper HUD, and all else is IN the cockpit"; Elite's chaff and
  // point-defence gauges curving down the sides of the glass: "one of them vertical represents the levels, with a marker
  // where we are, and where the next destination level is: two triangle cursors"; the other a setting, Φ for now)
  const hud = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
  hud.setAttribute('class', 'cp3-hud');
  container.append(hud);
  // THE EFB's tablet on the dash: a click (or Tab) and it opens as the EFB (efb.html, MSFS's Electronic Flight Bag)
  const tablet = new THREE.Group();
  {
    const face = document.createElement('canvas'); face.width = 512; face.height = 340;
    const c = face.getContext('2d');
    c.fillStyle = '#0b0f17'; c.fillRect(0, 0, 512, 340);
    c.fillStyle = '#141b28'; c.fillRect(0, 0, 70, 340); c.fillRect(0, 300, 512, 40);
    c.strokeStyle = '#ff9a2e'; c.lineWidth = 4; c.beginPath();
    for (const [x, y] of [[110, 260], [190, 200], [270, 220], [350, 120], [440, 80]]) c.lineTo(x, y);
    c.stroke();
    c.fillStyle = '#5ee7ff'; for (const [x, y] of [[110, 260], [190, 200], [270, 220], [350, 120], [440, 80]]) { c.beginPath(); c.arc(x, y, 8, 0, 7); c.fill(); }
    c.fillStyle = '#c9d4f2'; c.font = 'bold 30px monospace'; c.fillText('EFB', 96, 50);
    for (let k = 0; k < 5; k++) { c.fillStyle = '#ff9a2e'; c.fillRect(20, 40 + k * 52, 30, 30); }
    const tex = new THREE.CanvasTexture(face); tex.colorSpace = THREE.SRGBColorSpace;
    const body = new THREE.Mesh(new THREE.BoxGeometry(0.21, 0.145, 0.01), [metal, metal, metal, metal, new THREE.MeshBasicMaterial({ map: tex }), metal]);
    body.userData.act = 'efb';
    tablet.add(body);
    const stand = new THREE.Mesh(new THREE.BoxGeometry(0.05, 0.08, 0.012), metal);
    stand.position.set(0, -0.06, -0.03); stand.rotation.x = 0.6; tablet.add(stand);
    tablet.position.set(0.3, DASH_Y + 0.035, -0.4);         // lying near the seat, below the domes' line
    tablet.lookAt(SEAT); tablet.rotateX(-0.85);
    scene.add(tablet);
    tablet.userData.hit = body;
  }
  const efb = document.createElement('section');
  efb.className = 'cp3-efb is-m';
  efb.hidden = true;
  efb.innerHTML = `<header><b>EFB</b><span>THE ELECTRONIC FLIGHT BAG</span><span class="cp3-efb__sizes">${['s', 'm', 'l'].map(z => `<button type="button" data-size="${z}">${z.toUpperCase()}</button>`).join('')}</span>
    <button type="button" data-efb="pop" title="Pop it out into its own window (a second screen, a tablet)">⇗</button><button type="button" data-efb="close" title="Put it down (Tab)">×</button></header>
    <iframe title="The EFB" src="about:blank"></iframe>`;
  container.append(efb);
  function openEfb(on = efb.hidden) {
    efb.hidden = !on;
    const f = efb.querySelector('iframe');
    if (on && f.getAttribute('src') === 'about:blank') f.src = './efb.html?embed=1';
    if (on) publish();
  }
  efb.addEventListener('click', e => {
    const z = e.target.closest('[data-size]'); if (z) { efb.className = `cp3-efb is-${z.dataset.size}`; return; }
    const b = e.target.closest('[data-efb]'); if (!b) return;
    if (b.dataset.efb === 'pop') { window.open('./efb.html', 'soma-efb', 'popup,width=1120,height=760'); openEfb(false); }
    else openEfb(false);
  });
  // the taskbar: look round with the arrows (held), back to the front, the EFB, full screen; the keys in its tooltip
  const bar = document.createElement('nav');
  bar.className = 'cp3-taskbar';
  bar.innerHTML = `<span>ROUTE</span><button type="button" data-bar="routes" title="The route: THE GRAND TOUR (the cosmic web to the cell) or THE MAGICAL TRIP (inside the brain to inside the lungs, through the neon chambers); a click loads the other">GRAND TOUR</button><button type="button" data-run="start" title="Fly the route: a leg every few seconds">▶</button><button type="button" data-run="pause" title="Pause: hold here">❚❚</button><button type="button" data-run="stop" title="Stop: back to where the route began">■</button><i></i><span>LOOK</span>${[['l', '◀', 'Look left'], ['u', '▲', 'Look up'], ['d', '▼', 'Look down'], ['r', '▶', 'Look right'], ['c', '⊙', 'Look ahead']].map(([k, t, h]) => `<button type="button" data-look="${k}" title="${h}">${t}</button>`).join('')}
    <i></i><span>VIEW</span>${[['cockpit', 'COCKPIT', 'In the seat, under the canopy'], ['follow', 'FOLLOW', 'Outside, behind the vessel: the LOOK arrows and the mouse go round it'], ['front', 'FRONT', 'At the vessel\'s tip: no cockpit, just the window']].map(([k, t, h]) => `<button type="button" data-view="${k}" title="${h} (V)">${t}</button>`).join('')}<button type="button" data-bar="hud" title="The HUD on the glass, on or off (H)">HUD</button><button type="button" data-bar="pose" title="Stand (the table at your waist, the world under the glass floor) or sit">STAND</button>
    <i></i><span>JUMP</span><button type="button" data-jump="zoom" title="Between levels: zoom, towards where you look">ZOOM</button><button type="button" data-jump="shield" title="Between levels: the force field closes, the scene changes, it opens">SHIELD</button><button type="button" data-bar="field" title="The force field over the glass, by hand (G)">⛨</button>
    <i></i><button type="button" data-bar="stereo" title="3D for a 3D projector or TV and its glasses (S): OFF, HALF (side by side, squeezed: the usual HDMI 3D input), FULL (side by side, each eye native). The same setting as the engine room's; its DEPTH slider sets the depth">3D</button>
    <i></i><button type="button" data-bar="efb" title="The EFB (Tab)">▭ EFB</button><button type="button" data-bar="full" title="Full screen (F)">⛶ FULL</button>
    <span class="cp3-keys" title="↑ ↓ the level · ← → the date · N the next leg · P plan this level · M the dome · 1–5 a world · Tab the EFB · V the view · H the HUD · G the force field · S 3D · the wheel or Shift ↑ ↓ the micro zoom · drag to look round · Space the horn · F full screen · Esc outside">KEYS ⓘ</span>`;
  container.append(bar);
  for (const b of [...bar.querySelectorAll('button'), ...efb.querySelectorAll('button')]) b.classList.add('ui-own');
  // the look, as the pilot left it (the author raised it: kept), a little up by default
  const LOOK_KEY = 'soma-cockpit-look';
  const pan = (() => { try { const v = JSON.parse(localStorage.getItem(LOOK_KEY) || 'null'); if (v && Number.isFinite(v.x) && Number.isFinite(v.y)) return v; } catch { /* none */ } return { x: 0, y: 0.08 }; })();
  const saveLook = () => { try { localStorage.setItem(LOOK_KEY, JSON.stringify({ x: +pan.x.toFixed(3), y: +pan.y.toFixed(3) })); } catch { /* private */ } };
  // THE VIEW (the author, 3 Dec 23:20: "a HUD on/off, default on; and an outside view: follow, and in front ... right at
  // the tip of the vessel, so it basically turns off the cockpit, just a window view"): COCKPIT (the seat), FOLLOW (behind
  // and above the vessel, the look going round it), FRONT (at its nose, the cockpit gone); each kept, as the HUD's switch
  const VIEW_KEY = 'soma-cockpit-view', HUD_KEY = 'soma-cockpit-hud', VIEWS = ['cockpit', 'follow', 'front'];
  let view = (() => { try { const v = localStorage.getItem(VIEW_KEY); return VIEWS.includes(v) ? v : 'cockpit'; } catch { return 'cockpit'; } })();
  let hudOn = (() => { try { return localStorage.getItem(HUD_KEY) !== 'off'; } catch { return true; } })();
  // the vessel seen from outside: ship.js's own, cloned (its materials shared), turned to face ahead and scaled so its
  // canopy is round the seat; the cockpit sits inside it, under its glass
  const VESSEL = { scale: 4, canopy: new THREE.Vector3(0, 1.45, -0.15) };
  const vessel = shipObject ? shipObject.clone(true) : null;
  let NOSE = new THREE.Vector3(0, 1.3, -1.6);
  if (vessel) {
    vessel.rotation.set(0, Math.PI, 0); vessel.scale.setScalar(VESSEL.scale); vessel.position.set(0, 0, 0); vessel.updateMatrixWorld(true);
    const box = new THREE.Box3().setFromObject(vessel), c = box.getCenter(new THREE.Vector3()), size = box.getSize(new THREE.Vector3());
    // the canopy is 0.3 of the way back from the nose, on top: put that point at the seat's glass
    const canopyNow = new THREE.Vector3(c.x, box.max.y - size.y * 0.18, box.min.z + size.z * 0.3);
    vessel.position.copy(VESSEL.canopy).sub(canopyNow);
    vessel.updateMatrixWorld(true);
    const b2 = new THREE.Box3().setFromObject(vessel);
    NOSE = new THREE.Vector3((b2.min.x + b2.max.x) / 2, (b2.min.y + b2.max.y) / 2 + 0.1, b2.min.z - 0.25);
    vessel.visible = false;
    scene.add(vessel);
  }
  // THE OUTSIDE HULL (ISS-158): seen from FOLLOW, the vessel is the level's own body (DEFAULT) or its medium's craft
  // (SCI-FI), and THE SCALE RULE holds: the canopy (the cockpit) stays the pilot's size, the hull shrinks to a bubble
  // round it below human scale and grows round it above (crafts.js hullScale). Where the level has no body of its own,
  // the ship itself (ship.js's, cloned above).
  const hullMat = new THREE.LineBasicMaterial({ color: '#ffb347', transparent: true, opacity: 0.85 });
  const outsideHull = new THREE.Group(); outsideHull.visible = false; scene.add(outsideHull);
  const canopyBubble = new THREE.LineSegments(new THREE.WireframeGeometry(new THREE.SphereGeometry(0.8, 16, 10)),
    new THREE.LineBasicMaterial({ color: '#5ee7ff', transparent: true, opacity: 0.55 }));
  canopyBubble.position.copy(VESSEL.canopy); canopyBubble.visible = false; scene.add(canopyBubble);
  let outsideHullId = null, outsideKey = '';
  // THE HANDOVERS (ISS-158): in SCI-FI, a leg that changes the craft morphs it on the way (the car becomes a plane, The
  // Man with the Golden Gun; the plane a rocket): both resampled to the same 64 lines of 48 points, eased over 1.6 s
  const HANDOVER_MS = 1600;
  let handover = null, lastCraft = null;
  const segmentsOf = pts => {
    const out = new Float32Array(MORPH.lines * (MORPH.points - 1) * 6);
    let o = 0;
    for (let l = 0; l < MORPH.lines; l++) for (let i = 1; i < MORPH.points; i++) {
      const a = (l * MORPH.points + i - 1) * 3, b = (l * MORPH.points + i) * 3;
      out.set(pts.subarray(a, a + 3), o); out.set(pts.subarray(b, b + 3), o + 3); o += 6;
    }
    return out;
  };
  function stepHandover(now) {
    if (!handover) return;
    const p = Math.min(1, (now - handover.t0) / HANDOVER_MS), e = p * p * (3 - 2 * p), pos = handover.geo.attributes.position;
    for (let k = 0; k < handover.from.length; k++) pos.array[k] = handover.from[k] + (handover.to[k] - handover.from[k]) * e;
    pos.needsUpdate = true;
    if (p >= 1) { handover = null; refresh(); }
  }
  function linesGeometry(lines) {
    const pos = [];
    for (const l of lines) for (let i = 1; i < l.length; i++) pos.push(...l[i - 1], ...l[i]);
    const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); return g;
  }
  // THE FIGURE FOR SCALE (ISS-159): a crew member standing beside the vessel, the pilot's size (the cockpit's), so
  // the vessel and the world have a size from FOLLOW; on by default (`soma-crew-figure`, the generator pages' too)
  const FIGURE_KEY = 'soma-crew-figure';
  let figureOn = (() => { try { return localStorage.getItem(FIGURE_KEY) !== 'off'; } catch { return true; } })();
  const crew = new THREE.LineSegments(linesGeometry(crewLines()), new THREE.LineBasicMaterial({ color: '#5ee7ff', transparent: true, opacity: 0.9 }));
  crew.position.set(VESSEL.canopy.x + 2.2, VESSEL.canopy.y - 1.6, VESSEL.canopy.z + 0.6); crew.visible = false; scene.add(crew);
  function setFigure(on) { figureOn = Boolean(on); try { localStorage.setItem(FIGURE_KEY, figureOn ? 'on' : 'off'); } catch { /* private mode */ } applyOutsideVisibility(); publish(); }
  function applyOutsideVisibility() {
    const follow = view === 'follow', own = outsideHull.children.length > 0;
    outsideHull.visible = follow && own; canopyBubble.visible = follow && own;
    if (vessel) vessel.visible = follow && !own;
    crew.visible = follow && figureOn;
  }
  function updateOutsideHull() {
    const L = levels[getLevel()], c = craftNow(), key = `${theme}|${L?.id}`;
    if (key === outsideKey) return;
    outsideKey = key;
    for (const o of [...outsideHull.children]) { o.geometry?.dispose(); outsideHull.remove(o); }
    const lines = theme === 'scifi' ? CRAFTS[c.id].lines() : (c.id === 'ship' ? null : formLines(c.id));
    outsideHullId = lines ? c.id : 'ship';
    const was = lastCraft;
    lastCraft = theme === 'scifi' ? c.id : null;
    if (lines && theme === 'scifi' && was && was !== c.id) {
      const from = segmentsOf(resample(CRAFTS[was].lines())), to = segmentsOf(resample(lines));
      const geo = new THREE.BufferGeometry(); geo.setAttribute('position', new THREE.Float32BufferAttribute(from.slice(), 3));
      outsideHull.add(new THREE.LineSegments(geo, hullMat));
      handover = { from, to, geo, t0: performance.now(), name: `${CRAFTS[was].name} BECOMES ${CRAFTS[c.id].name}` };
    } else if (lines) outsideHull.add(new THREE.LineSegments(linesGeometry(lines), hullMat));
    const s = c.scale;
    outsideHull.rotation.set(0, Math.PI, 0); outsideHull.scale.setScalar(s);
    outsideHull.position.set(VESSEL.canopy.x, VESSEL.canopy.y - 0.3 * s, VESSEL.canopy.z - 0.6 + 2 * s);   // the nose just ahead of the canopy
    applyOutsideVisibility();
  }
  function setTheme(th) {
    theme = th === 'scifi' ? 'scifi' : 'default';
    try { localStorage.setItem(THEME_KEY, theme); } catch { /* private mode */ }
    outsideKey = ''; updateOutsideHull(); refresh();
  }
  function setView(v, keep = true) {
    if (!VIEWS.includes(v)) return;
    view = v;
    const inside = v === 'cockpit';
    cage.visible = holos.visible = tablet.visible = v !== 'front';
    applyOutsideVisibility();
    for (const b of bar.querySelectorAll('[data-view]')) b.classList.toggle('is-on', b.dataset.view === v);
    container.classList.toggle('cp3-outside', !inside);
    if (keep) try { localStorage.setItem(VIEW_KEY, v); } catch { /* private */ }
  }
  function setHud(on = !hudOn) {
    hudOn = on;
    container.classList.toggle('cp3-nohud', !on);
    bar.querySelector('[data-bar="hud"]')?.classList.toggle('is-on', on);
    try { localStorage.setItem(HUD_KEY, on ? 'on' : 'off'); } catch { /* private */ }
  }
  function setJump(st) {
    jumpStyle = st === 'shield' ? 'shield' : 'zoom';
    for (const b of bar.querySelectorAll('[data-jump]')) b.classList.toggle('is-on', b.dataset.jump === jumpStyle);
    try { localStorage.setItem(JUMP_KEY, jumpStyle); } catch { /* private */ }
  }
  // 3D (the author, 4 Dec: "if I get out my projector and 3D shutter glasses, do I get 3D?"): the app's stereo setting;
  // the eyes' separation by the view's scale (the seat's 6.4 cm; the vessel seen whole; the world from the nose), times
  // the DEPTH; the HUD, a flat overlay, is hidden in stereo (each eye would see half of it)
  let stereo = stereoMode();
  const stereoCam = new THREE.StereoCamera();
  const STEREO_BASE = { cockpit: 0.064, follow: 0.6, front: 1.5 };
  // the screen plane (StereoCamera converges on camera.focus): the canopy's glass; the vessel; the world ahead
  const STEREO_FOCUS = { cockpit: 2.4, follow: 30, front: 60 };
  function setStereo(mode, keep = true) {
    if (!STEREO_VIEW_MODES.includes(mode)) return;
    stereo = mode;
    container.classList.toggle('cp3-stereo', mode !== 'off');
    const b = bar.querySelector('[data-bar="stereo"]'); if (b) { b.textContent = mode === 'off' ? '3D' : `3D ${mode.toUpperCase()}`; b.classList.toggle('is-on', mode !== 'off'); }
    if (keep) setStereoMode(mode);
  }
  addEventListener('storage', e => { if (e.key === 'soma-stereo') setStereo(stereoMode(), false); });
  function setPose(p) {
    pose = p === 'seat' ? 'seat' : 'stand'; SEAT.y = POSES[pose];
    const b = bar.querySelector('[data-bar="pose"]'); if (b) b.textContent = pose === 'stand' ? 'STAND' : 'SEAT';
    try { localStorage.setItem(POSE_KEY, pose); } catch { /* private */ }
  }
  function setField(on = !fieldByHand) { fieldByHand = on; bar.querySelector('[data-bar="field"]')?.classList.toggle('is-on', on); }
  let panTimer = 0;
  const panStep = k => {
    if (k === 'c') { pan.x = 0; pan.y = 0.08; saveLook(); return; }
    pan.x = THREE.MathUtils.euclideanModulo(pan.x + (k === 'l' ? 0.04 : k === 'r' ? -0.04 : 0) + Math.PI, Math.PI * 2) - Math.PI;   // all round
    pan.y = THREE.MathUtils.clamp(pan.y + (k === 'u' ? 0.03 : k === 'd' ? -0.03 : 0), -0.5, 0.45);
  };
  bar.addEventListener('pointerdown', e => {
    const b = e.target.closest('[data-look]'); if (!b) return;
    panStep(b.dataset.look); clearInterval(panTimer);
    if (b.dataset.look !== 'c') panTimer = setInterval(() => panStep(b.dataset.look), 30);
  });
  addEventListener('pointerup', () => { if (panTimer) { clearInterval(panTimer); panTimer = 0; saveLook(); } });
  bar.addEventListener('click', e => {
    const r = e.target.closest('button[data-run]'); if (r) { run(r.dataset.run); return; }   // (the bar has data-run too: its state)
    const v = e.target.closest('[data-view]'); if (v) { setView(v.dataset.view); return; }
    const j = e.target.closest('[data-jump]'); if (j) { setJump(j.dataset.jump); return; }
    const b = e.target.closest('[data-bar]'); if (!b) return;
    if (b.dataset.bar === 'efb') openEfb();
    else if (b.dataset.bar === 'hud') setHud();
    else if (b.dataset.bar === 'pose') setPose(pose === 'stand' ? 'seat' : 'stand');
    else if (b.dataset.bar === 'routes') { run('stop'); loadDefault(ROUTES[(ROUTES.indexOf(activeRoute) + 1) % ROUTES.length]); refresh(); }
    else if (b.dataset.bar === 'field') setField();
    else if (b.dataset.bar === 'stereo') setStereo(STEREO_VIEW_MODES[(STEREO_VIEW_MODES.indexOf(stereo) + 1) % STEREO_VIEW_MODES.length]);
    else if (document.fullscreenElement) document.exitFullscreen?.(); else document.documentElement.requestFullscreen?.({ navigationUI: 'hide' });
  });
  let W = 1, H = 1;

  // ---------------------------------------------------------------- the route: waypoints, each a zoom (a level), a world, a place
  // MY ROUTE (tour.js's `soma-route`, the same route the app, the worlds and the [T]-Elevator show): a waypoint is a
  // view; its floor (level=) makes it a zoom change, its world (world=) a target, its place (voyage=) a stop in the app
  const ROUTE = 'soma-route';
  const flown = [];                                           // { from, to, at } level indices, this flight
  let flying = false;
  whilePlaying(() => flying);                                 // a journey flying is watched: no idle pause till it ends
  const readRoute = () => { try { return JSON.parse(localStorage.getItem(ROUTE) || '[]'); } catch { return []; } };
  const writeRoute = r => { try { localStorage.setItem(ROUTE, JSON.stringify(r.slice(0, 24))); } catch { /* private mode */ } dispatchEvent(new CustomEvent('soma-route')); };
  const levelOfView = v => levels.findIndex(f => f.id === new URLSearchParams(v).get('level'));
  const planLevels = () => readRoute().map(st => levelOfView(st.view ?? '')).filter(i => i >= 0);
  const eraOfView = v => { const id = new URLSearchParams(v).get('era'); return id ? eras.findIndex(e => e.id === id) : -1; };
  const setEraTo = i => { if (i < 0 || i === getEra()) return; if (setEra) setEra(i); refresh(); };
  // the next waypoint: the first in the route that is not where we are (a zoom, or a world to target)
  function nextWaypoint() {
    const lv = getLevel();
    for (const [k, st] of readRoute().entries()) {
      const q = new URLSearchParams(st.view ?? ''), f = levelOfView(st.view ?? ''), w = q.get('world');
      const era = eraOfView(st.view ?? '');                      // a DATE waypoint (ISS-158): TIME, as JOURNEY's CONDITIONS
      if (era >= 0 && era !== getEra() && f < 0 && !w) return { k, floor: -1, world: null, place: null, label: st.label ?? null, chamber: null, era };
      if (st.thought?.chain?.length > 1) return { k, floor: -1, world: null, place: null, label: st.label ?? null, chamber: null, thought: st.thought };
      if ((f >= 0 && f !== lv) || (w && w !== targetId) || (st.chamber && st.chamber !== chamberId)) return { k, floor: f, world: w, place: q.get('voyage'), label: st.label ?? null, chamber: st.chamber ?? null };
    }
    return null;
  }
  function logLeg(from, to) { if (from !== to) { flown.push({ from, to, at: Date.now() }); if (flown.length > 40) flown.shift(); keepFlight(); } }
  // THE PILOT BOOK (ISS-158): every flight kept on this machine as it is flown (the EFB shows it, open or not): when, its
  // legs, and the route as it stood when the flight began (a route is used up as it is flown)
  let flightId = 0;
  function keepFlight() {
    let book = []; try { book = JSON.parse(localStorage.getItem('soma-pilot-book') || '[]'); } catch { /* private mode */ }
    if (!flightId) flightId = flown[0].at;
    const legs = flown.map(l => ({ from: levels[l.from].id, to: levels[l.to].id, at: l.at }));
    const i = book.findIndex(f => f.id === flightId);
    const route = i >= 0 ? book[i].route : readRoute().map(s => s.label ?? s.view ?? '').slice(0, 24);
    if (i >= 0) book[i] = { id: flightId, legs, route }; else book.push({ id: flightId, legs, route });
    try { localStorage.setItem('soma-pilot-book', JSON.stringify(book.slice(-50))); } catch { /* private mode */ }
  }
  let rate = 0, lastLegAt = 0, lastLegDec = 0, began = null, lastReached = null;
  // AT REST (the author, 7 Dec: the cockpit as a room, rule 12 ONE WAY TO FLY): opened from ROOMS (?rest=1) the cockpit is
  // there to sit in, look out of and use the EFB; nothing moves until a journey is set off from JOURNEY
  const atRest = params.get('rest') === '1';
  let restNote = null;
  function sayAtRest() {
    if (!restNote) {
      restNote = document.createElement('div');
      restNote.className = 'cp3-rest';
      restNote.style.cssText = 'position:absolute;left:50%;top:64px;transform:translateX(-50%);z-index:30;padding:6px 14px;font:12px "Space Mono",monospace;'
        + 'letter-spacing:.08em;color:#e2c27e;background:rgba(6,10,20,.85);border:1px solid rgba(226,194,126,.45);border-radius:4px';
      restNote.innerHTML = 'AT REST · the cockpit as a room: look around, the EFB · to fly, <a href="./journey.html" style="color:#5ee7ff">SET OFF A JOURNEY ▸</a>';
      container.append(restNote);
    }
    restNote.animate([{ opacity: 0.4 }, { opacity: 1 }], { duration: 400 });
  }
  function goLevel(i) {
    if (atRest) { sayAtRest(); return; }
    const lv = getLevel(); if (i === lv || i < 0) return;
    lastLegDec = decadesBetween(lv, i); lastLegAt = performance.now();
    logLeg(lv, i); setLevel(i); publish();
  }
  const expOf = i => Number(String(levels[i]?.length_scale?.display ?? levels[i]?.length_scale ?? '').match(/10\^?(-?\d+(?:\.\d+)?)/)?.[1] ?? i);
  const decadesBetween = (a, b) => Math.round(expOf(b) - expOf(a));
  function run(cmd) {
    if (cmd === 'start' && atRest) { location.href = './journey.html'; return; }
    if (cmd === 'start') {
      if (flying) return;
      if (tour && tour.phase !== 'arrived') flying = true;              // on from the pause
      else {
        began ??= { level: getLevel(), world: targetId, route: readRoute() };
        if (!nextWaypoint()) return refresh();
        const here = levelOfView(activeRoute.start.view) === getLevel() && readRoute().length === activeRoute.waypoints.length ? activeRoute.start : (lastReached ?? {});
        flying = true; tourLog.length = 0; chambersSeen.length = 0; startAirlock(here);
      }
      ensureAudio();
    } else if (cmd === 'pause') flying = false;
    else if (cmd === 'stop') {
      flying = false; endTour();
      if (began) { writeRoute(began.route); select(began.world); setLevel(began.level); began = null; }
    }
    bar.dataset.run = flying ? 'start' : cmd === 'pause' && began ? 'pause' : 'stop';
    refresh();
  }
  // the default route (route-default.js), loaded when the cockpit opens with none and no level of its own in the address
  // (a fresh start, START: THE COCKPIT): the cockpit goes to its start, the waypoints ahead; STOP comes back here
  const PRESET_KEY = 'soma-route-preset';
  let activeRoute = ROUTES.find(r => r.key === params.get('route')) ?? (() => { try { return ROUTES.find(r => r.key === localStorage.getItem(PRESET_KEY)); } catch { return null; } })() ?? DEFAULT_ROUTE;
  function loadDefault(route = activeRoute) {
    activeRoute = route; try { localStorage.setItem(PRESET_KEY, route.key); } catch { /* private */ }
    const b = bar.querySelector('[data-bar="routes"]'); if (b) b.textContent = `EXP ${route.expedition} · ${route.key === 'magic' ? 'MAGICAL TRIP' : 'GRAND TOUR'}`;
    writeRoute(route.waypoints.map(w => ({ ...w, from: route.id })));
    const f = levelOfView(route.start.view);
    if (f >= 0) setLevel(f);
    // a chamber left outside by the other route goes (the airlock opens on the start's own)
    if (chamberId && chamberId !== (route.start.chamber ?? null)) showChamber(null);
    began = { level: getLevel(), world: targetId, route: readRoute() };
  }
  function seedDefault() {
    const r = readRoute(), old = r.length && r.every(w => OLD_DEFAULTS.includes(w.from));
    if (params.get('route') && ROUTES.some(x => x.key === params.get('route'))) loadDefault();
    else if (!params.get('level') && (!r.length || old)) loadDefault();
    const b = bar.querySelector('[data-bar="routes"]'); if (b) b.textContent = `EXP ${activeRoute.expedition} · ${activeRoute.key === 'magic' ? 'MAGICAL TRIP' : 'GRAND TOUR'}`;
  }
  function nextLeg() {
    const n = nextWaypoint();
    if (!n) { flying = false; return false; }
    lastReached = readRoute()[n.k] ?? null;
    setEraTo(eraOfView(lastReached?.view ?? ''));
    showWorm(lastReached?.worm);
    if (n.world && bodies.some(b => b.id === n.world)) select(n.world);
    if (n.floor >= 0) goLevel(n.floor);
    // a waypoint reached leaves the plan, as a nav system sequences to the next
    const r = readRoute(); r.splice(n.k, 1); writeRoute(r);
    return true;
  }

  // ---------------------------------------------------------------- the right gauge: a setting (Φ for now; the date; none)
  const GAUGES = [['phi', 'Φ · THE FIELD'], ['date', 'THE DATE'], ['none', 'NONE']];
  let gauge = (() => { try { const g = localStorage.getItem('soma-cockpit-gauge'); return GAUGES.some(x => x[0] === g) ? g : 'phi'; } catch { return 'phi'; } })();
  const setGauge = g => { gauge = GAUGES.some(x => x[0] === g) ? g : 'phi'; try { localStorage.setItem('soma-cockpit-gauge', gauge); } catch { /* private */ } refresh(); };
  let phi = THREE.MathUtils.clamp(Number(params.get('phi') ?? 0.5) || 0.5, 0, 1);
  const setPhi = v => { phi = THREE.MathUtils.clamp(Math.round(v * 20) / 20, 0, 1); const q = new URLSearchParams(location.search); q.set('phi', phi.toFixed(2)); history.replaceState(null, '', `${location.pathname}?${q}`); refresh(); };

  // the gauges' curves: down the sides of the glass, bowing out as the canopy does (t 0 at the top)
  const gaugePoint = (side, t) => {
    const x0 = side < 0 ? W * 0.17 : W * 0.83, xc = side < 0 ? W * 0.115 : W * 0.885, y0 = H * 0.24, y1 = H * 0.74;
    return [(1 - t) ** 2 * x0 + 2 * (1 - t) * t * xc + t * t * x0, (1 - t) ** 2 * y0 + 2 * (1 - t) * t * ((y0 + y1) / 2) + t * t * y1];
  };
  const curve = side => Array.from({ length: 33 }, (_, k) => gaugePoint(side, k / 32).map(v => v.toFixed(1)).join(' ')).join(',');
  const short = i => levels[i].label.toUpperCase().replace(/\s*\/\s*/g, '/');
  // THE VESSEL BY ITS MEDIUM (ISS-158; the author, 9 Dec: "a sub in a coral reef ... the same machine ... different
  // displays"; then "from gas->liquid->solid ... plane->car->sub->mole->microscope ... SUN? plasma"): each level's medium
  // is the state of matter its vessel moves through (registry/levels `medium:`); it sets how the machine moves and the
  // display under the glass. Below the molecule no state of matter exists: the microscope looks, it does not travel.
  const MEDIA = {
    gas: { name: 'GAS', speed: 1, display: 'ATTITUDE' },
    surface: { name: 'SURFACE', speed: 0.8, display: 'ROAD' },
    liquid: { name: 'LIQUID', speed: 0.55, display: 'SONAR' },
    solid: { name: 'SOLID', speed: 0.3, display: 'STRATA' },
    plasma: { name: 'PLASMA', speed: 1.2, display: 'HEAT SHIELD' },
    vacuum: { name: 'VACUUM', speed: 1.6, display: 'SCANNER' },
    particle: { name: 'PARTICLES', speed: 0.25, display: 'RETICLE' },
  };
  const mediumOf = i => (MEDIA[levels[i]?.medium] ? levels[i].medium : 'gas');
  // THE THEME (SETTINGS, the EFB's AIRCRAFT): DEFAULT, the vessel takes the level's own body (vessel-forms.js); SCI-FI,
  // the craft for its medium (crafts.js). Either way the same soma field holding a shape.
  const THEME_KEY = 'soma-vessel-theme';
  let theme = (() => { try { return localStorage.getItem(THEME_KEY) === 'scifi' ? 'scifi' : 'default'; } catch { return 'default'; } })();
  const craftNow = () => {
    const L = levels[getLevel()], md = mediumOf(getLevel());
    const id = theme === 'scifi' ? craftFor(md, lengthExp(L)) : formFor(L?.id);
    return { id, name: theme === 'scifi' ? CRAFTS[id].name : (FORMS[id]?.name ?? 'THE SHIP'), scale: hullScale(lengthExp(L)) };
  };
  function mediumHud(cx) {
    const m = mediumOf(getLevel()), M = MEDIA[m], y = H * 0.86, r = Math.min(W * 0.07, H * 0.09), L = levels[getLevel()];
    let g = `<g class="cp3-medium" data-medium="${m}"><text class="cp3-small" x="${cx - r * 1.8}" y="${y + 4}" text-anchor="end">${M.name} · ${esc(craftNow().name)} · ${M.display}</text>`;
    if (handover) g += `<text class="cp3-small cp3-handover" x="${cx - r * 1.8}" y="${y + 20}" text-anchor="end" fill="#5ee7ff">${esc(handover.name)}</text>`;
    if (m === 'vacuum') {           // Elite's scanner: an ellipse, the worlds on stalks
      g += `<ellipse class="cp3-seg" cx="${cx}" cy="${y}" rx="${r * 1.6}" ry="${r * 0.5}" fill="none" /><ellipse class="cp3-seg" cx="${cx}" cy="${y}" rx="${r * 0.8}" ry="${r * 0.25}" fill="none" />`;
      bodies.slice(0, 8).forEach((b, k) => { const a = (k / 8) * Math.PI * 2 + 0.4, x = cx + Math.cos(a) * r * 1.3, yy = y + Math.sin(a) * r * 0.4, h = ((k * 37) % 11 - 5) * 2.4;
        g += `<line class="cp3-seg" x1="${x}" y1="${yy}" x2="${x}" y2="${yy - h}" /><circle cx="${x}" cy="${yy - h}" r="${b.id === targetId ? 3.5 : 2.2}" fill="${b.id === targetId ? '#fff' : '#ffcf9a'}" />`; });
    } else if (m === 'liquid') {    // the sub's sonar: rings and a sweep
      g += [1, 0.66, 0.33].map(k => `<circle class="cp3-seg" cx="${cx}" cy="${y}" r="${r * k}" fill="none" />`).join('')
        + `<line class="cp3-sweep" x1="${cx}" y1="${y}" x2="${cx}" y2="${y - r}" stroke="#5ee7ff"><animateTransform attributeName="transform" type="rotate" from="0 ${cx} ${y}" to="360 ${cx} ${y}" dur="3s" repeatCount="indefinite" /></line>`;
    } else if (m === 'surface') {   // the car's road: two edges to a vanishing point, the centre line running
      g += `<line class="cp3-seg" x1="${cx - r * 1.8}" y1="${y + r * 0.6}" x2="${cx - 6}" y2="${y - r * 0.6}" /><line class="cp3-seg" x1="${cx + r * 1.8}" y1="${y + r * 0.6}" x2="${cx + 6}" y2="${y - r * 0.6}" />`
        + `<line class="cp3-road" x1="${cx}" y1="${y + r * 0.6}" x2="${cx}" y2="${y - r * 0.6}" stroke="#ffd166" stroke-dasharray="8 8"><animate attributeName="stroke-dashoffset" from="0" to="-16" dur="0.6s" repeatCount="indefinite" /></line>`;
    } else if (m === 'solid') {     // the Mole's strata: the column, deeper is older (or deeper in), the drill head going down
      const col = strata?.[L?.id];
      const layers = col?.layers ?? [];
      const top = y - r * 0.9, hh = (r * 1.8) / Math.max(1, layers.length), x0 = cx - r * 0.25, w = r * 0.5;
      g += `<text class="cp3-small" x="${cx + r * 0.4}" y="${top - 6}">${esc(col?.title ?? 'THE STRATA')}</text>`;
      layers.forEach((ly, k) => {
        const yy = top + k * hh;
        if (ly.thrust) g += `<line class="cp3-thrust" x1="${x0 - 8}" y1="${yy + hh / 2}" x2="${x0 + w + 8}" y2="${yy + hh / 2}" stroke="#ff5a5a" stroke-dasharray="5 3" /><text class="cp3-small" x="${x0 + w + 12}" y="${yy + hh / 2 + 4}" fill="#ff8a8a">${esc(ly.name)}: ${esc(ly.what)}</text>`;
        else g += `<rect class="cp3-seg" x="${x0}" y="${yy + 1}" width="${w}" height="${hh - 2}" fill="rgba(255,179,71,${0.08 + 0.05 * (k % 3)})" /><text class="cp3-small" x="${x0 + w + 12}" y="${yy + hh / 2 + 4}">${esc(ly.name)} · ${ly.age_ma ? `${ly.period}, ${ly.age_ma[0]}–${ly.age_ma[1]} Ma` : `${ly.depth_km[0]}–${ly.depth_km[1]} km`}</text>`;
      });
      g += `<path class="cp3-mole" d="M${x0 - 14} ${top} l8 -5 v10 z" fill="#ffd166"><animateTransform attributeName="transform" type="translate" from="0 0" to="0 ${r * 1.8}" dur="20s" repeatCount="indefinite" /></path>`;
    } else if (m === 'plasma') {    // the probe's heat shield: the Sun's surface temperature (IAU 2015: 5772 K) on an arc
      g += `<path class="cp3-seg" d="M${cx - r} ${y + r * 0.3} A ${r} ${r} 0 0 1 ${cx + r} ${y + r * 0.3}" fill="none" /><path d="M${cx - r} ${y + r * 0.3} A ${r} ${r} 0 0 1 ${cx + r * 0.6} ${y - r * 0.55}" fill="none" stroke="#ff7a3a" stroke-width="4" />`
        + `<text class="cp3-small" x="${cx}" y="${y + r * 0.3}" text-anchor="middle">THE SURFACE 5,772 K</text>`;
    } else if (m === 'particle') {  // the microscope's reticle: the field of view and its scale bar, the magnification
      const ex = lengthExp(L);
      g += `<circle class="cp3-seg" cx="${cx}" cy="${y}" r="${r}" fill="none" /><line class="cp3-seg" x1="${cx - r}" y1="${y}" x2="${cx + r}" y2="${y}" /><line class="cp3-seg" x1="${cx}" y1="${y - r}" x2="${cx}" y2="${y + r}" />`
        + `<line x1="${cx + r * 0.2}" y1="${y + r * 0.7}" x2="${cx + r * 0.7}" y2="${y + r * 0.7}" stroke="#ffd166" stroke-width="3" /><text class="cp3-small" x="${cx + r * 0.45}" y="${y + r * 0.62}" text-anchor="middle">10^${ex} m · ×10^${-ex}</text>`;
    } else {                        // the plane's attitude: the horizon and its pitch ladder
      g += `<line class="cp3-seg" x1="${cx - r * 1.6}" y1="${y}" x2="${cx + r * 1.6}" y2="${y}" />`
        + [-2, -1, 1, 2].map(k => `<line class="cp3-seg" x1="${cx - r * 0.4}" y1="${y + k * r * 0.25}" x2="${cx + r * 0.4}" y2="${y + k * r * 0.25}" />`).join('');
    }
    return g + '</g>';
  }
  function drawHud() {
    const lv = getLevel(), n = levels.length, nx = nextWaypoint();
    let s = `<polyline class="cp3-gauge" points="${curve(-1)}" />`;
    // THE LEVELS: the largest at the top; a tick a level, ▶ where we are, ▷ the next waypoint's level
    for (let i = 0; i < n; i++) {
      const [x, y] = gaugePoint(-1, 1 - i / (n - 1)), here = i === lv;
      s += `<g class="cp3-tick${here ? ' is-here' : ''}" data-floor="${i}"><line x1="${x}" y1="${y}" x2="${x + (here ? 14 : i % 5 === 0 ? 10 : 6)}" y2="${y}" />`
        + `<rect x="${x - 16}" y="${y - 6}" width="34" height="12" fill="transparent" /><title>${i + 1} · ${esc(levels[i].label)}</title></g>`;
    }
    const [hx, hy] = gaugePoint(-1, 1 - lv / (n - 1));
    s += `<path class="cp3-cursor" d="M${hx - 20} ${hy - 6} L${hx - 8} ${hy} L${hx - 20} ${hy + 6} Z" /><text class="cp3-glabel is-here" x="${hx + 18}" y="${hy + 4}">${lv + 1} ${esc(short(lv))}</text>`;
    if (nx?.floor >= 0 && nx.floor !== lv) {
      const [px, py] = gaugePoint(-1, 1 - nx.floor / (n - 1));
      s += `<path class="cp3-cursor is-next" d="M${px - 20} ${py - 6} L${px - 8} ${py} L${px - 20} ${py + 6} Z" /><text class="cp3-glabel is-next" x="${px + 18}" y="${py + 4}">NEXT ${nx.floor + 1} ${esc(short(nx.floor))}</text>`;
    }
    if (micro) {                                         // the micro zoom: a line from ▶ towards the next level down (or up)
      const [mx, my] = gaugePoint(-1, THREE.MathUtils.clamp(1 - (lv - micro * 0.9) / (n - 1), 0, 1));
      s += `<line class="cp3-micro" x1="${mx - 22}" y1="${my}" x2="${mx + 16}" y2="${my}" /><text class="cp3-glabel cp3-microt" x="${mx + 20}" y="${my + 4}">μ ${micro > 0 ? '▼' : '▲'}${Math.round(Math.abs(micro) * 100)}%</text>`;
    }
    const [tx0, ty0] = gaugePoint(-1, 0);
    s += `<text class="cp3-small" x="${tx0}" y="${ty0 - 14}" text-anchor="middle">THE LEVELS</text>`;
    // the right gauge, as set: Φ in segments (Elite's point-defence bars), or the date's eras, or none
    if (gauge !== 'none') {
      s += `<polyline class="cp3-gauge" points="${curve(1)}" />`;
      const [rx0, ry0] = gaugePoint(1, 0);
      if (gauge === 'phi') {
        const seg = 20;
        for (let k = 0; k < seg; k++) {
          const t = 1 - (k + 0.5) / seg, [x, y] = gaugePoint(1, t), on = (k + 0.5) / seg <= phi;
          s += `<line class="cp3-seg${on ? ' is-on' : ''}" x1="${x - 4}" y1="${y}" x2="${x - 16}" y2="${y}" />`;
        }
        const [px, py] = gaugePoint(1, 1 - phi);
        s += `<text class="cp3-glabel is-here" x="${px - 22}" y="${py + 4}" text-anchor="end">Φ ${phi.toFixed(2)}</text>`;
        s += `<rect class="cp3-gaugehit" data-gauge="phi" x="${W * 0.8}" y="${H * 0.22}" width="${W * 0.1}" height="${H * 0.54}" fill="transparent" />`;
      } else {
        const e = getEra(), m = eras.length;
        for (let k = 0; k < m; k += Math.max(1, Math.round(m / 24))) { const [x, y] = gaugePoint(1, k / (m - 1)); s += `<line class="cp3-seg" x1="${x - 4}" y1="${y}" x2="${x - 10}" y2="${y}" />`; }
        // ▷ the next waypoint's date (a DATE waypoint, or a waypoint's era) beside ▶ now: the time bar
        const ne = readRoute().map(st => eraOfView(st.view ?? '')).find(i => i >= 0 && i !== e) ?? -1;
        if (ne >= 0) { const [nx, ny] = gaugePoint(1, ne / (m - 1)); s += `<path class="cp3-cursor is-next" d="M${nx + 20} ${ny - 6} L${nx + 8} ${ny} L${nx + 20} ${ny + 6} Z" fill="none" /><text class="cp3-glabel" x="${nx - 16}" y="${ny + 4}" text-anchor="end">▷ ${esc(eras[ne].label.toUpperCase())}</text>`; }
        const [ex, ey] = gaugePoint(1, e < 0 ? 1 : e / (m - 1));
        s += `<path class="cp3-cursor" d="M${ex + 20} ${ey - 6} L${ex + 8} ${ey} L${ex + 20} ${ey + 6} Z" /><text class="cp3-glabel is-here" x="${ex - 16}" y="${ey + 4}" text-anchor="end">${esc(e < 0 ? 'TODAY' : eras[e].label.toUpperCase())}</text>`;
      }
      s += `<text class="cp3-small" x="${rx0}" y="${ry0 - 14}" text-anchor="middle">${esc(GAUGES.find(g => g[0] === gauge)[1])}</text>`;
    }
    // the info strips along the top of the glass (Elite's): where, what next; the target and the clock
    const w = bodies.find(b => b.id === targetId), clock = new Date().toTimeString().slice(0, 8);
    s += `<polyline class="cp3-strip" points="${W * 0.2},${H * 0.085} ${W * 0.43},${H * 0.06}" /><polyline class="cp3-strip" points="${W * 0.57},${H * 0.06} ${W * 0.8},${H * 0.085}" />`
      + `<text class="cp3-stript" x="${W * 0.205}" y="${H * 0.075}" transform="rotate(-3.6 ${W * 0.205} ${H * 0.075})">NAV · ${lv + 1}/${n} ${esc(levels[lv].label.toUpperCase())}${nx ? ` · NEXT ${esc(nx.floor >= 0 ? short(nx.floor) : nx.thought ? `◇ ${nx.label ?? 'THOUGHT'}`.toUpperCase() : (nx.world ?? '').toUpperCase())}` : ' · NO ROUTE'}</text>`
      + `<text class="cp3-stript" x="${W * 0.795}" y="${H * 0.075}" text-anchor="end" transform="rotate(3.6 ${W * 0.795} ${H * 0.075})">INFO · TARGET ${esc(w.name)} ${esc(spaced(w.class).toUpperCase())} · ${clock}</text>`;
    const cx = W / 2, cy = H / 2;
    // the compass: which way we look (the look's yaw), Garmin's heading tape under the strips, N E S W named
    const hdg = ((-THREE.MathUtils.radToDeg(look.x + pan.x) % 360) + 360) % 360, ty = H * 0.13;
    s += `<g class="cp3-tape"><line x1="${cx - 170}" y1="${ty}" x2="${cx + 170}" y2="${ty}" />`;
    for (let d = Math.ceil((hdg - 42) / 5) * 5; d <= hdg + 42; d += 5) {
      const x = cx + (d - hdg) * 4, dd = ((d % 360) + 360) % 360, card = { 0: 'N', 90: 'E', 180: 'S', 270: 'W' }[dd];
      s += `<line x1="${x}" y1="${ty}" x2="${x}" y2="${ty - (d % 10 === 0 ? 8 : 4)}" />${card || d % 30 === 0 ? `<text x="${x}" y="${ty - 11}" text-anchor="middle"${card ? ' class="is-card"' : ''}>${card ?? String(dd).padStart(3, '0')}</text>` : ''}`;
    }
    s += `<rect class="cp3-box" x="${cx - 22}" y="${ty + 4}" width="44" height="15" /><text class="cp3-boxt" x="${cx}" y="${ty + 15}" text-anchor="middle">${String(Math.round(hdg) % 360).padStart(3, '0')}°</text></g>`;
    // the pitch ladder: a rung every 5°, moving with the look's pitch
    const pitch = THREE.MathUtils.radToDeg(-0.06 + (view === 'cockpit' ? POSE_PITCH[pose] : 0) + look.y + pan.y), ppd = H / 72;
    s += '<g class="cp3-ladder">';
    for (let d = -20; d <= 20; d += 5) {
      if (!d) continue;
      const y = cy - (d - pitch) * ppd;                 // the rung d° above the horizon; looking up moves it down
      if (y < H * 0.24 || y > H * 0.6) continue;          // above the domes' labels
      const w = d % 10 ? 30 : 52;
      s += `<path d="M${cx - 60 - w} ${y + (d < 0 ? -5 : 5)} L${cx - 60 - w} ${y} L${cx - 60} ${y} M${cx + 60} ${y} L${cx + 60 + w} ${y} L${cx + 60 + w} ${y + (d < 0 ? -5 : 5)}"${d < 0 ? ' stroke-dasharray="6 4"' : ''} /><text x="${cx - 66 - w}" y="${y + 4}" text-anchor="end">${Math.abs(d)}</text>`;
    }
    s += '</g>';
    // the zoom rate (Garmin's airspeed box): decades a second while a leg is flown, settling back to nought
    const since = (performance.now() - lastLegAt) / 1000;
    rate = since < 2.5 ? lastLegDec / 2.5 * (1 - since / 2.5) * 2 : 0;
    if (Math.abs(microRate) > Math.abs(rate)) rate = -microRate;   // shrinking is down the levels: ▼
    s += `<g class="cp3-boxg"><text class="cp3-small" x="${cx - 240}" y="${cy - 26}">ZOOM RATE</text><rect class="cp3-box" x="${cx - 240}" y="${cy - 18}" width="92" height="24" /><text class="cp3-boxt big" x="${cx - 194}" y="${cy}" text-anchor="middle">${rate > 0.05 ? '▲' : rate < -0.05 ? '▼' : ' '}${Math.abs(rate).toFixed(1)}</text><text class="cp3-small" x="${cx - 240}" y="${cy + 20}">DECADES / S</text></g>`;
    // the scale (Garmin's altitude box): this level's length, a power of ten
    s += `<g class="cp3-boxg"><text class="cp3-small" x="${cx + 148}" y="${cy - 26}">SCALE</text><rect class="cp3-box" x="${cx + 148}" y="${cy - 18}" width="92" height="24" /><text class="cp3-boxt big" x="${cx + 194}" y="${cy}" text-anchor="middle">10^${expOf(lv)} m</text><text class="cp3-small" x="${cx + 148}" y="${cy + 20}">LEVEL ${lv + 1}/${n}${micro ? ` · μ${micro > 0 ? '▼' : '▲'}${Math.round(Math.abs(micro) * 100)}%` : ''}</text></g>`;
    // the next waypoint (Garmin's WPT / DIS / ETE)
    if (nx) {
      const dis = nx.floor >= 0 ? decadesBetween(lv, nx.floor) : 0;
      const name = nx.label ?? (nx.floor >= 0 ? short(nx.floor) : bodies.find(b => b.id === nx.world)?.name ?? '');
      s += `<g class="cp3-wpt"><rect class="cp3-box" x="${W * 0.2}" y="${H * 0.105}" width="230" height="44" /><text class="cp3-boxt" x="${W * 0.2 + 8}" y="${H * 0.105 + 16}">WPT ${esc(name.slice(0, 22))}</text>`
        + `<text class="cp3-boxt" x="${W * 0.2 + 8}" y="${H * 0.105 + 34}">DIS ${dis > 0 ? '▲' : dis < 0 ? '▼' : ''}${Math.abs(dis)} DEC · ETE ${tour && tour.phase !== 'arrived' ? `${Math.max(0, Math.ceil(((tour.phase === 'cruise' ? tour.dur - tour.t + APPROACH_S : tour.dur - tour.t)) / tourSpeed))} S` : '--'}</text></g>`;
    }
    s += `<g class="cp3-cross"><line x1="${cx - 22}" y1="${H / 2}" x2="${cx - 8}" y2="${H / 2}" /><line x1="${cx + 8}" y1="${H / 2}" x2="${cx + 22}" y2="${H / 2}" /><line x1="${cx}" y1="${H / 2 - 22}" x2="${cx}" y2="${H / 2 - 8}" /><line x1="${cx}" y1="${H / 2 + 8}" x2="${cx}" y2="${H / 2 + 22}" /></g>`;
    if (tour) s += tourHud(cx, cy);
    s += mediumHud(cx);
    s += '<g class="cp3-bracket"></g>';
    hud.innerHTML = s;
  }
  // the tour on the HUD: the phase and its clock under the zoom rate; on the approach the ILS (Garmin's: the localizer
  // and the glide slope, a diamond each), the marker lamps, the distance, and a bracket on the televator
  function tourHud(cx, cy) {
    const left = Math.max(0, (tour.dur - tour.t) / tourSpeed), mmss = `${Math.floor(left / 60)}:${String(Math.floor(left % 60)).padStart(2, '0')}`;
    const what = { airlock: 'THE AIRLOCK', cruise: 'CRUISE', approach: 'APPROACH', jump: 'THE JUMP', door: 'THE GOLD TUNNEL', thought: 'A THOUGHT', arrived: `EXPEDITION ${activeRoute.expedition} COMPLETE` }[tour.phase];
    let s = `<g class="cp3-boxg"><text class="cp3-small" x="${cx - 240}" y="${cy + 44}">${what}${flying || tour.phase === 'arrived' ? '' : ' · HELD'}</text><rect class="cp3-box" x="${cx - 240}" y="${cy + 50}" width="92" height="24" /><text class="cp3-boxt big" x="${cx - 194}" y="${cy + 68}" text-anchor="middle">${tour.phase === 'cruise' || tour.phase === 'approach' || tour.phase === 'thought' ? mmss : '--'}</text><text class="cp3-small" x="${cx - 240}" y="${cy + 90}">${esc((tour.label ?? '').slice(0, 22))}</text></g>`;
    if (tour.phase !== 'approach') return s;
    const p = Math.min(1, tour.t / tour.dur), k = (1 - p) ** 1.5, x0 = cx + 148, y0 = cy + 44, sz = 92;
    const loc = THREE.MathUtils.clamp(tour.dev * k / (0.14 * tour.d0), -1, 1), gs = THREE.MathUtils.clamp(-tour.gs * k / (0.08 * tour.d0), -1, 1);
    s += `<g class="cp3-ils"><rect class="cp3-box" x="${x0}" y="${y0}" width="${sz}" height="${sz}" /><line x1="${x0 + sz / 2}" y1="${y0 + 6}" x2="${x0 + sz / 2}" y2="${y0 + sz - 6}" /><line x1="${x0 + 6}" y1="${y0 + sz / 2}" x2="${x0 + sz - 6}" y2="${y0 + sz / 2}" />`
      + `<path class="cp3-dia" d="M${x0 + sz / 2 + loc * 38} ${y0 + sz - 10} l6 6 l-6 6 l-6 -6 Z" /><path class="cp3-dia" d="M${x0 + sz - 10} ${y0 + sz / 2 + gs * 38} l6 6 l-6 6 l-6 -6 Z" transform="translate(0 -6)" />`
      + `<text class="cp3-small" x="${x0}" y="${y0 - 6}">ILS · LOC · G/S · ${Math.round(tour.dist)} U</text>`;
    MARKS.forEach((m, i) => { const on = tour.lit === m && performance.now() - tour.litAt < 3000 && Math.floor((performance.now() - tour.litAt) / 250) % 2 === 0; s += `<circle cx="${x0 + 14 + i * 32}" cy="${y0 + sz + 14}" r="8" fill="${on ? m.color : 'none'}" stroke="${m.color}" /><text class="cp3-small" x="${x0 + 26 + i * 32}" y="${y0 + sz + 18}">${m.id}</text>`; });
    s += '</g>';
    v3.copy(tele.position).project(camera);
    if (v3.z < 1 && Math.abs(v3.x) < 1.1 && Math.abs(v3.y) < 1.1) { const tx = (v3.x + 1) / 2 * W, ty = (1 - v3.y) / 2 * H; s += `<path class="cp3-teleb" d="M${tx} ${ty - 16} L${tx + 16} ${ty} L${tx} ${ty + 16} L${tx - 16} ${ty} Z" />`; }
    return s;
  }
  // the target's bracket: where the world is on the screen, its name and what it is
  const v3 = new THREE.Vector3();
  function drawBracket() {
    const g = hud.querySelector('.cp3-bracket');
    if (!g || !outsideWorld || !outside.visible) { if (g) g.innerHTML = ''; return; }
    outsideWorld.getWorldPosition(v3).project(camera);
    if (v3.z > 1 || Math.abs(v3.x) > 1.2 || Math.abs(v3.y) > 1.2) { g.innerHTML = ''; return; }
    const x = (v3.x + 1) / 2 * W, y = (1 - v3.y) / 2 * H, w = bodies.find(b => b.id === targetId);
    const edge = outsideWorld.getWorldPosition(new THREE.Vector3()).add(new THREE.Vector3(1, 0, 0).applyQuaternion(camera.quaternion).multiplyScalar(outsideWorld.geometry.parameters.radius)).project(camera);
    const r = Math.max(22, Math.abs((edge.x + 1) / 2 * W - x) * 1.08);
    g.innerHTML = `<path d="M${x - r} ${y - r + 9} L${x - r} ${y - r} L${x - r + 9} ${y - r} M${x + r - 9} ${y - r} L${x + r} ${y - r} L${x + r} ${y - r + 9} M${x + r} ${y + r - 9} L${x + r} ${y + r} L${x + r - 9} ${y + r} M${x - r + 9} ${y + r} L${x - r} ${y + r} L${x - r} ${y + r - 9}" />`
      + `<text x="${x + r + 8}" y="${y - 6}">${esc(w.name)}</text><text class="cp3-small" x="${x + r + 8}" y="${y + 9}">${esc(spaced(w.class).toUpperCase())} · ${fmt(w.radius_km)} KM</text>`;
  }
  const fmt = n => Number(n).toLocaleString('en-GB');
  const spaced = c => String(c).replace(/([a-z])([A-Z])/g, '$1 $2');
  function drawPanels() { buildJourney(); }
  function refresh() { updateOutsideHull(); drawHud(); drawPanels(); publish(); }

  // ---------------------------------------------------------------- the EFB's line to the cockpit (one channel, any window)
  const efbLine = 'BroadcastChannel' in globalThis ? new BroadcastChannel('soma-cockpit') : null;
  function publish() {
    efbLine?.postMessage({
      type: 'state', floor: levels[getLevel()].id, world: targetId, phi, gauge, theme, medium: mediumOf(getLevel()), craft: craftNow().name, figure: figureOn, era: eras[getEra()]?.label ?? null,
      floors: levels.map(f => ({ id: f.id, label: f.label, scale: String(f.length_scale?.display ?? f.length_scale ?? '').replace('[object Object]', '') })),
      worlds: bodies.map(b => ({ id: b.id, name: b.name, kind: b.kind, cls: spaced(b.class), note: b.note })),
      flown: flown.map(l => ({ from: levels[l.from].id, to: levels[l.to].id, at: l.at })),
    });
  }
  efbLine?.addEventListener('message', ({ data: m }) => {
    if (!running || !m) return;
    if (m.type === 'hello') publish();
    else if (m.type === 'go') goLevel(levels.findIndex(f => f.id === m.floor));
    else if (m.type === 'world') select(m.id);
    else if (m.type === 'next') nextLeg();
    else if (m.type === 'gauge') setGauge(m.gauge);
    else if (m.type === 'theme') setTheme(m.theme);
    else if (m.type === 'figure') setFigure(m.on);
    else if (m.type === 'goto') flyToWaypoint(m.k);
    else if (m.type === 'default') { run('stop'); loadDefault(ROUTES.find(r => r.key === m.key) ?? DEFAULT_ROUTE); }
    else if (m.type === 'act' && ['up', 'down', 'earlier', 'later', 'now', 'horn', 'leave', 'app'].includes(m.act)) { act(m.act); return; }
    else if (m.type === 'run') { run(m.cmd); return; }
    else return;
    refresh();
  });

  // ---------------------------------------------------------------- acts
  function select(id) {
    if (!bodies.some(b => b.id === id)) return;
    targetId = id;
    const q = new URLSearchParams(location.search); q.set('world', id);
    history.replaceState(null, '', `${location.pathname}?${q}`);
    buildOutside(); refresh();
  }
  function act(a) {
    const lv = getLevel();
    if (a === 'up') goLevel(Math.min(levels.length - 1, lv + 1));
    else if (a === 'down') goLevel(Math.max(0, lv - 1));
    else if (a === 'plan-add') writeRoute([...readRoute(), { view: `level=${levels[lv].id}&dim=4`, from: 'cockpit' }]);
    else if (a === 'plan-next') nextLeg();
    else if (a === 'efb') openEfb();
    else if (a === 'gauge') setGauge(GAUGES[(GAUGES.findIndex(g => g[0] === gauge) + 1) % GAUGES.length][0]);
    else if (a === 'earlier') stepEra(-1);
    else if (a === 'later') stepEra(1);
    else if (a === 'now') stepEra(0);
    else if (a === 'horn') horn();
    else if (a === 'leave') leave();
    else if (a === 'app') openApp();
    refresh();
  }
  container.addEventListener('click', e => {
    const w = e.target.closest('.cp3-screen [data-world]'); if (w) { select(w.dataset.world); return; }
    const b = e.target.closest('.cp3-screen [data-act]'); if (b) act(b.dataset.act);
  });
  hud.addEventListener('click', e => {
    const t = e.target.closest('[data-floor]'); if (t) { goLevel(Number(t.dataset.floor)); refresh(); return; }
    const g = e.target.closest('[data-gauge]');
    if (g) { const r = g.getBoundingClientRect(); setPhi(1 - (e.clientY - r.top) / r.height); }
  });
  // the route changed elsewhere (the EFB, the app): the gauges and the screens follow
  addEventListener('soma-route', () => { if (running) refresh(); });
  addEventListener('storage', e => { if (e.key === ROUTE && running) refresh(); });
  hud.addEventListener('wheel', e => {
    e.preventDefault();
    if (e.target.closest('[data-gauge]')) setPhi(phi + (e.deltaY < 0 ? 0.05 : -0.05)); else act(e.deltaY < 0 ? 'up' : 'down');
  }, { passive: false });
  const ray = new THREE.Raycaster(), ndc = new THREE.Vector2();
  function hit(e) {
    const r = canvas.getBoundingClientRect();
    ndc.set((e.clientX - r.left) / r.width * 2 - 1, -((e.clientY - r.top) / r.height) * 2 + 1);
    ray.setFromCamera(ndc, camera);
    const domes = holos.children.filter(g => g.userData?.act === 'waypoint');
    const targets = [tablet.userData.hit, ...minis.map(m => m.ball), ...domes.map(g => g.userData.hit)];
    const o = ray.intersectObjects(targets, false)[0]?.object;
    const d = o && domes.find(g => g.userData.hit === o);
    return d ? { userData: { act: 'waypoint', k: d.userData.k } } : o;
  }
  canvas.addEventListener('wheel', e => { e.preventDefault(); setMicro(micro - e.deltaY * 0.0012); }, { passive: false });
  // drag to look round (the whole way); a click that did not drag still picks
  let drag = null;
  canvas.addEventListener('pointerdown', e => { drag = { x: e.clientX, y: e.clientY, moved: 0 }; });
  addEventListener('pointerup', () => { if (drag?.moved > 4) saveLook(); setTimeout(() => { drag = null; }, 0); });
  canvas.addEventListener('pointermove', e => {
    if (drag && e.buttons & 1) {
      const dx = e.clientX - drag.x, dy = e.clientY - drag.y; drag.moved += Math.abs(dx) + Math.abs(dy); drag.x = e.clientX; drag.y = e.clientY;
      pan.x = THREE.MathUtils.euclideanModulo(pan.x + dx * 0.004 + Math.PI, Math.PI * 2) - Math.PI;
      pan.y = THREE.MathUtils.clamp(pan.y + dy * 0.003, -0.5, 0.45);
    }
    look.tx = -((e.clientX / innerWidth) - 0.5) * 0.5;
    look.ty = -((e.clientY / innerHeight) - 0.5) * 0.24;
    canvas.style.cursor = hit(e) ? 'pointer' : '';
  });
  canvas.addEventListener('click', e => {
    if (drag?.moved > 4) return;
    const o = hit(e);
    if (!o) return;
    if (o.userData.act === 'world') select(o.userData.id); else if (o.userData.act === 'efb') openEfb(true); else if (o.userData.act === 'waypoint') { flyToWaypoint(o.userData.k); refresh(); }
  });
  function onKey(e) {
    if (!running || e.target.closest?.('input, textarea, select')) return;
    const k = e.key;
    if (e.shiftKey && (k === 'ArrowUp' || k === 'ArrowDown')) setMicro(micro + (k === 'ArrowDown' ? 0.1 : -0.1));
    else if (k === 'ArrowUp' || k === 'PageUp') act('up');
    else if (k === 'ArrowDown' || k === 'PageDown') act('down');
    else if (k === 'ArrowLeft') act('earlier');
    else if (k === 'ArrowRight') act('later');
    else if (k === ' ') act('horn');
    else if (k.toLowerCase() === 'n') act('plan-next');
    else if (k === 'Tab') openEfb();
    else if (k.toLowerCase() === 'p') act('plan-add');
    else if (k.toLowerCase() === 'h') setHud();
    else if (k.toLowerCase() === 'g') setField();
    else if (k.toLowerCase() === 's') setStereo(STEREO_VIEW_MODES[(STEREO_VIEW_MODES.indexOf(stereo) + 1) % STEREO_VIEW_MODES.length]);
    else if (k.toLowerCase() === 'v') setView(VIEWS[(VIEWS.indexOf(view) + 1) % VIEWS.length]);
    else if (k.toLowerCase() === 'f') { if (document.fullscreenElement) document.exitFullscreen?.(); else document.documentElement.requestFullscreen?.({ navigationUI: 'hide' }); }
    else if (k === 'Escape') { if (!efb.hidden) openEfb(false); else act('leave'); }
    else if (/^[1-5]$/.test(k)) select(WORLD_IDS[Number(k) - 1]);
    else return;
    e.preventDefault();
  }
  addEventListener('keydown', onKey);
  // Esc pressed inside the EFB's frame (efb.js forwards it, same origin only): the tablet put down
  addEventListener('message', e => { if (e.origin === location.origin && e.data?.type === 'efb-key' && e.data.key === 'Escape' && running && !efb.hidden) { openEfb(false); document.activeElement?.blur?.(); window.focus(); } });

  function resize() {
    W = container.clientWidth || innerWidth; H = container.clientHeight || innerHeight;
    renderer.setPixelRatio(cappedRatio(W, H, quality.quality));
    renderer.setSize(W, H, false);
    camera.aspect = W / H; camera.updateProjectionMatrix();
    hud.setAttribute('viewBox', `0 0 ${W} ${H}`);
    chamber?.gl?.resize(W, H, cappedRatio(W, H, quality.quality));
    drawHud();
  }
  addEventListener('resize', resize);

  // ---------------------------------------------------------------- the loop
  let lastHud = 0, lastFrame = 0;
  function frame(now) {
    if (!running) return;
    const t = (now - t0) / 1000;
    look.x += (look.tx - look.x) * 0.06; look.y += (look.ty - look.y) * 0.06;
    if (view === 'follow') {
      // behind and above, the look going round the vessel; the vessel's centre the aim
      const yaw = look.x * 2 + pan.x, pitch = THREE.MathUtils.clamp(0.1 + look.y + pan.y, -0.3, 1.2), d = 30;
      const aim = vessel ? vessel.position.clone().add(new THREE.Vector3(0, 1.2, -2.5)) : new THREE.Vector3(0, 1.2, -2.5);
      camera.position.set(aim.x + Math.sin(yaw) * Math.cos(pitch) * d, aim.y + Math.sin(pitch) * d, aim.z + Math.cos(yaw) * Math.cos(pitch) * d);
      camera.lookAt(aim);
    } else {
      camera.position.copy(view === 'front' ? NOSE : SEAT);
      camera.rotation.set(-0.06 + (view === 'cockpit' ? POSE_PITCH[pose] : 0) + look.y + pan.y, look.x + pan.x, 0, 'YXZ');
    }
    year = t * 0.25;                                          // the map's clock: a year every four seconds
    const pos = {};
    for (const m of marks.filter(x => !x.isMoon)) pos[m.w.name] = position(m.w.orbit, year);
    for (const m of marks) {
      const p = m.isMoon ? (() => { const pp = pos[m.w.ParentBody] ?? [0, 0, 0], d = position(m.w.orbit, year); return [pp[0] + d[0] * 60, pp[1] + d[1] * 60, pp[2] + d[2] * 60]; })() : pos[m.w.name];
      const v = toMap(p);
      m.dot.position.copy(v);
      m.stem.geometry.setFromPoints([v, new THREE.Vector3(v.x, 0.01, v.z)]);
      m.dot.material.color.set(m.w.id === targetId ? '#ffffff' : '#ffcf9a');
      m.dot.scale.setScalar(m.w.id === targetId ? 0.026 : 0.016);
    }
    map.rotation.y = t * 0.05; ring.rotation.y = -t * 0.12;
    for (const m of minis) { m.ball.rotation.y = t * 0.4; m.ball.material.uniforms.uTime.value = t; m.ball.scale.setScalar(m.w.id === targetId ? 1.5 : 1); }
    if (shipDome.userData.holo) shipDome.userData.holo.rotation.y = t * 0.35;
    for (const g of holos.children) { const h = g.getObjectByName?.('holo'); if (h) { h.rotation.y = t * (g.userData.act === 'now' ? 0.3 : 0.45); if (h.material?.uniforms?.uTime) h.material.uniforms.uTime.value = t; } }
    glass.material.uniforms.uTime.value = t; glass.material.uniforms.uPhi.value = phi;
    if (lastFrame) quality.step(now - lastFrame);
    const fdt = Math.min(0.1, lastFrame ? (now - lastFrame) / 1000 : 0);
    stepTour(fdt, now); lastFrame = now;
    stepHandover(now);
    stepTunnel(fdt * tourSpeed, tour?.phase === 'door' ? Math.sin(Math.PI * Math.min(1, tour.t / 2.6)) * 1.4 : 0);
    animateTele(t);
    renderChamber(t);
    if (chamberId && (now | 0) % 1000 < 20) keepAlpha();                // what was built since (the journey's domes, a gate)
    syncOutside(now);
    if (worldFailed && ownWorld) { worldFailed = false; scene.remove(ownWorld.group); ownWorld.dispose(); ownWorld = null; scene.fog = null; scene.background = new THREE.Color('#010207'); sky.visible = outside.visible = true; }
    shield.material.uniforms.uTime.value = t;
    shield.position.set(0, (view === 'front' ? NOSE.y : SEAT.y) - 0.54, view === 'front' ? NOSE.z + 0.6 : SEAT.z);
    ownWorld?.update(t, phi);
    if (outsideWorld) { outsideWorld.rotation.y = t * 0.012; outsideWorld.material.uniforms.uTime.value = t; }
    glow.intensity = 1.6 + 1.2 * phi + 0.3 * Math.sin(t * (1.4 + 2 * phi));   // the console breathes with Φ
    camera.focus = STEREO_FOCUS[view];
    renderStereo(renderer, scene, camera, stereoCam, STEREO_BASE[view], stereo);
    if (now - lastHud > 100) { lastHud = now; drawHud(); }   // the compass, the rates and the clock
    drawBracket();
    raf = requestAnimationFrame(frame);
  }

  buildOutside();
  return {
    start() { if (running) return; running = true; container.classList.add('cp3-on'); setView(view, false); setHud(hudOn); setJump(jumpStyle); setStereo(stereo, false); setPose(pose); resize(); seedDefault(); refresh(); raf = requestAnimationFrame(frame); if (atRest) sayAtRest(); if (params.get('fly') === '1') setTimeout(() => run('start'), 1500); },   // HANGAR's FLY: the plan flown on arrival
    setView, setHud, setJump, setField, setStereo, setPose,
    get pose() { return pose; }, get look() { return bioLook(); }, get drawn() { const i = renderer.info.render; return { calls: i.calls, triangles: i.triangles, points: i.points, lines: i.lines }; }, get pixels() { return { ratio: +renderer.getPixelRatio().toFixed(2), w: canvas.width, h: canvas.height, quality: +quality.quality.toFixed(2) }; }, get nowHolo() { const g = holos.children.find(x => x.userData?.act === 'now')?.getObjectByName('holo'); let n = 0; g?.traverse(o => { if (o.isLineSegments) n += o.geometry.getAttribute('position').count / 2; }); return n; },   // nowHolo: its strokes
    get chamber() { return chamberId; }, get route() { return activeRoute.key; },
    get tour() { return tour ? { phase: tour.phase, t: +tour.t.toFixed(2), dur: tour.dur, label: tour.label, log: [...tourLog], tele: tele.visible, chambers: [...chambersSeen] } : { phase: 'none', log: [...tourLog] }; },
    get stereo() { return stereo; }, get micro() { return micro; }, setMicro,
    get jump() { return { style: jumpStyle, busy: !!jump, shield: +shieldLevel.toFixed(2), peak: +shieldPeak.toFixed(2), byHand: fieldByHand }; },
    get view() { return view; }, get hud() { return hudOn; }, get vessel() { return !!vessel; },
    stop() { running = false; cancelAnimationFrame(raf); container.classList.remove('cp3-on', 'cp3-nohud', 'cp3-outside', 'cp3-stereo'); },
    refresh,
    select,
    get running() { return running; },
    get target() { return targetId; },
    get plan() { const n = nextWaypoint(); return { floors: planLevels().map(i => levels[i].id), flown: flown.map(l => [levels[l.from].id, levels[l.to].id]), next: n ? { floor: levels[n.floor]?.id ?? null, world: n.world, era: n.era >= 0 ? eras[n.era].id : null } : null }; },
    get gauge() { return gauge; }, get phi() { return phi; }, get medium() { return mediumOf(getLevel()); }, get craft() { const c = craftNow(); return { theme, id: c.id, name: c.name, scale: c.scale, hull: outsideHullId, handover: handover?.name ?? null, figure: crew.visible, figureOn }; }, setTheme, get efbOpen() { return !efb.hidden; },
    openEfb,
    get outside() { return ownWorld ? ownWorld.preset : 'world'; },
    /** The level's worlds in turn: which, and the next now (for the checks). */
    get outsideTurn() { return { worlds: ownLevel ? worldsForLevel(ownLevel) : [], index: ownIndex }; },
    cycleNow() { cycleAt = -Infinity; },
    get journey() { return holos.children.filter(g => g.userData?.journey).map(g => g.userData.act); },
  };
}

function glowTexture(inner, outer) {
  const c = document.createElement('canvas'); c.width = c.height = 128;
  const ctx = c.getContext('2d'), g = ctx.createRadialGradient(64, 64, 0, 64, 64, 64);
  g.addColorStop(0, inner); g.addColorStop(0.18, inner); g.addColorStop(0.4, outer); g.addColorStop(1, 'rgba(0,0,0,0)');
  ctx.fillStyle = g; ctx.fillRect(0, 0, 128, 128);
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t;
}
