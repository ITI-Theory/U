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
//   THE HUD      the televator as the curved line over the canopy (the 21 floors, smallest left; a click, the wheel or
//                ↑ ↓); SpaceEngine's heading tape, crosshair and telemetry; a bracket on the target; Elite's two angled
//                panels, NAV (the floor, the date) and TARGET (the world, the horn, leaving)
// Abstract by rule: made-up worlds, a made-up ship; the floors and eras are the model's.
import * as THREE from 'three';
import { CSS3DRenderer, CSS3DObject } from 'three/examples/jsm/renderers/CSS3DRenderer.js';
import { position, outline } from './orbits.js';
import { worlds } from './generated/app-data.js';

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
  const g = new THREE.Group(), m = holoLine(opacity, color);
  for (const la of [0, 0.35, 0.7, 1.05, 1.35]) {
    const pts = []; for (let k = 0; k <= 64; k++) { const a = k / 64 * Math.PI * 2; pts.push(new THREE.Vector3(Math.cos(a) * r * Math.cos(la), r * Math.sin(la), Math.sin(a) * r * Math.cos(la))); }
    g.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts), la === 0 ? holoLine(0.95, color) : m));
  }
  for (let k = 0; k < 12; k++) {
    const a = k / 12 * Math.PI * 2, pts = [];
    for (let j = 0; j <= 20; j++) { const la = j / 20 * Math.PI / 2; pts.push(new THREE.Vector3(Math.cos(a) * r * Math.cos(la), r * Math.sin(la), Math.sin(a) * r * Math.cos(la))); }
    g.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts), m));
  }
  return g;
}

export function createCockpit3d({ container, floors, eras, getLevel, setLevel, getEra, stepEra, horn, leave, openApp, shipObject }) {
  const bodies = WORLD_IDS.map(id => worlds.find(w => w.id === id)).filter(Boolean);
  const star = worlds.find(w => w.id === 't0');
  const params = new URLSearchParams(location.search);
  let targetId = bodies.some(b => b.id === params.get('world')) ? params.get('world') : 't2';
  let domeOpen = false, running = false, raf = 0, t0 = performance.now(), year = 0;

  // ---------------------------------------------------------------- the renderer and the seat
  const canvas = document.createElement('canvas');
  canvas.className = 'cp3-canvas';
  container.append(canvas);
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
  renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  const scene = new THREE.Scene();
  scene.background = new THREE.Color('#010207');
  const camera = new THREE.PerspectiveCamera(72, 1, 0.02, 3000);
  const SEAT = new THREE.Vector3(0, 1.34, 0.6);   // high and level: the outside fills the canopy, the desk a strip below (the author, 3 Dec)
  const DASH_Y = 0.78;                             // the table's top
  camera.position.copy(SEAT);
  const look = { x: 0, y: 0, tx: 0, ty: 0 };

  // ---------------------------------------------------------------- outside: the stars, the band, T-0, the world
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
    scene.add(new THREE.Points(g, new THREE.PointsMaterial({ size: 2.2, sizeAttenuation: false, vertexColors: true })));
    // the band's glow: a soft ribbon of light along the same circle
    const band = new THREE.Mesh(new THREE.TorusGeometry(1400, 160, 8, 96), new THREE.MeshBasicMaterial({ color: '#3a2c48', transparent: true, opacity: 0.22, depthWrite: false, blending: THREE.AdditiveBlending }));
    band.rotation.set(Math.PI / 2, 0, 0); band.rotateOnWorldAxis(new THREE.Vector3(0.3, 0, 1).normalize(), 0.9);
    scene.add(band);
  }
  const LIGHT = new THREE.Vector3(-0.78, 0.38, 0.22).normalize();   // from the upper left, a little behind the seat: the world gibbous
  const sun = new THREE.Sprite(new THREE.SpriteMaterial({ map: glowTexture('#fff4d6', '#ffb14a'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending }));
  sun.position.copy(LIGHT).multiplyScalar(900); sun.scale.set(160, 160, 1);
  scene.add(sun);
  scene.add(new THREE.AmbientLight('#26304a', 0.9));
  const key = new THREE.DirectionalLight('#fff1dc', 1.4); key.position.copy(LIGHT); scene.add(key);
  const glow = new THREE.PointLight('#ff8a2a', 2.2, 3, 2); glow.position.set(0, 0.9, -0.75); scene.add(glow);

  const outside = new THREE.Group();
  outside.position.set(12, 13, -100);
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
  // the glass: a canopy bubble, seen by its edges (fresnel), a faint sheen and dust
  const glass = new THREE.Mesh(new THREE.SphereGeometry(2.3, 64, 32, Math.PI * 0.05, Math.PI * 0.9, 0, Math.PI * 0.62), new THREE.ShaderMaterial({
    transparent: true, depthWrite: false, side: THREE.BackSide, blending: THREE.AdditiveBlending,
    vertexShader: 'varying vec3 vN; varying vec3 vV; varying vec3 vW; void main() { vN = normalize(normalMatrix * normal); vec4 mv = modelViewMatrix * vec4(position, 1.0); vV = normalize(-mv.xyz); vW = position; gl_Position = projectionMatrix * mv; }',
    fragmentShader: `varying vec3 vN; varying vec3 vV; varying vec3 vW;
      float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
      void main() { float f = pow(1.0 - abs(dot(normalize(vN), normalize(vV))), 2.5);
        float dust = step(0.997, h(floor(vW.xz * 160.0))) * 0.25;
        gl_FragColor = vec4(vec3(0.45, 0.7, 1.0) * (0.03 + f * 0.22) + dust * vec3(0.6), 1.0); }`,
  }));
  glass.position.set(0, 0.8, 0.1); glass.rotation.y = Math.PI;
  cage.add(glass);
  // the dash: a crescent table before the seat, its edge lit, its face dark
  {
    const s = new THREE.Shape();
    const a0 = Math.PI * 1.08, a1 = Math.PI * 1.92;
    for (let k = 0; k <= 48; k++) { const a = a0 + (a1 - a0) * k / 48; (k ? s.lineTo : s.moveTo).call(s, Math.cos(a) * 1.5, Math.sin(a) * 1.25); }
    for (let k = 48; k >= 0; k--) { const a = a0 + (a1 - a0) * k / 48; s.lineTo(Math.cos(a) * 0.62, Math.sin(a) * 0.52); }
    const geo = new THREE.ExtrudeGeometry(s, { depth: 0.07, bevelEnabled: true, bevelSize: 0.012, bevelThickness: 0.012, bevelSegments: 2, curveSegments: 4 });
    geo.rotateX(Math.PI / 2);
    const dash = new THREE.Mesh(geo, new THREE.ShaderMaterial({
      vertexShader: 'varying vec3 vW; varying vec3 vN; void main() { vW = (modelMatrix * vec4(position, 1.0)).xyz; vN = normal; gl_Position = projectionMatrix * viewMatrix * vec4(vW, 1.0); }',
      fragmentShader: `varying vec3 vW; varying vec3 vN;
        void main() { vec2 g = abs(fract(vW.xz * 14.0) - 0.5); float line = smoothstep(0.47, 0.5, max(g.x, g.y));
          float top = step(0.5, vN.y);   // the table's top
          float near = smoothstep(1.6, 0.4, length(vW.xz - vec2(0.0, -0.86)));
          vec3 c = vec3(0.025, 0.028, 0.04) + top * (line * vec3(0.5, 0.24, 0.06) * (0.07 + 0.75 * near) + vec3(0.05, 0.03, 0.02) * near);
          gl_FragColor = vec4(c, 1.0); }`,
    }));
    dash.position.set(0, DASH_Y, 0.0);
    cage.add(dash);
    const edge = new THREE.LineSegments(new THREE.EdgesGeometry(geo, 30), holoLine(0.55));
    edge.position.copy(dash.position);
    cage.add(edge);
    // its face: a skirt down to the floor
    const skirt = new THREE.Mesh(new THREE.CylinderGeometry(1.5, 1.2, DASH_Y, 48, 1, true, Math.PI * 1.08 + Math.PI / 2, Math.PI * 0.84), metal);
    skirt.scale.set(1, 1, 1.25 / 1.5); skirt.position.set(0, DASH_Y / 2, 0); skirt.rotation.y = Math.PI;
    cage.add(skirt);
    const floor = new THREE.Mesh(new THREE.CircleGeometry(2.6, 48), new THREE.MeshStandardMaterial({ color: '#05060a', metalness: 0.3, roughness: 0.9 }));
    floor.rotation.x = -Math.PI / 2; floor.position.y = 0.02;
    cage.add(floor);
  }

  // ---------------------------------------------------------------- the holograms on the dash
  const holos = new THREE.Group();
  scene.add(holos);
  const DOME = new THREE.Vector3(0, 0.78 + 0.004, -0.86), DOME_R = 0.26;
  // a socket in the table for each hologram: a dark recess and its lit rim, the dome standing in it (flush, not floating)
  const socket = (at, r, color) => {
    const g = new THREE.Group(); g.position.copy(at).setY(0.78 + 0.001);
    const well = new THREE.Mesh(new THREE.CircleGeometry(r * 1.08, 64), new THREE.MeshBasicMaterial({ color: '#030305' }));
    well.rotation.x = -Math.PI / 2; g.add(well);
    const rim = new THREE.Mesh(new THREE.TorusGeometry(r * 1.1, 0.006, 8, 96), new THREE.MeshBasicMaterial({ color }));
    rim.rotation.x = Math.PI / 2; g.add(rim);
    holos.add(g);
  };
  socket(DOME, DOME_R, HUD);
  const dome = new THREE.Group();
  dome.position.copy(DOME);
  holos.add(dome);
  dome.add(domeLines(DOME_R));
  const domeHit = new THREE.Mesh(new THREE.SphereGeometry(DOME_R, 16, 8, 0, Math.PI * 2, 0, Math.PI / 2), new THREE.MeshBasicMaterial({ visible: false }));
  domeHit.userData.act = 'dome';
  dome.add(domeHit);
  const domeTitle = label('THE WORLDS · CLICK', { size: 0.026 });
  domeTitle.position.set(0, DOME_R + 0.05, 0);
  dome.add(domeTitle);
  // inside the dome: T-0's system as SpaceEngine draws its map
  const map = new THREE.Group();
  dome.add(map);
  const MAP_R = DOME_R * 0.9;
  const radial = au => MAP_R * Math.log1p(au / 0.35) / Math.log1p(36 / 0.35);
  const toMap = ([x, y, z]) => { const r = Math.hypot(x, y), k = r > 0 ? radial(r) / r : 0; return new THREE.Vector3(x * k, 0.02 + z * k * 3, -y * k); };
  {
    const grid = new THREE.Group();                          // the plane: rings and spokes
    for (const au of [0.5, 1, 2, 5, 10, 20, 35]) {
      const pts = []; for (let k = 0; k <= 96; k++) { const a = k / 96 * Math.PI * 2; pts.push(new THREE.Vector3(Math.cos(a) * radial(au), 0.02, Math.sin(a) * radial(au))); }
      grid.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts), holoLine(0.16, CYAN)));
    }
    for (let k = 0; k < 12; k++) { const a = k / 12 * Math.PI * 2; grid.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints([new THREE.Vector3(0, 0.02, 0), new THREE.Vector3(Math.cos(a) * MAP_R, 0.02, Math.sin(a) * MAP_R)]), holoLine(0.1, CYAN))); }
    map.add(grid);
    const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: glowTexture('#fff6dc', '#ffb14a'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending }));
    s.scale.set(0.05, 0.05, 1); s.position.y = 0.02; map.add(s);
    const l = label(star?.name ?? 'T-0', { size: 0.016 }); l.position.set(0, 0.05, 0); map.add(l);
  }
  const marks = bodies.map(w => {
    const isMoon = w.ParentBody !== 'T-0';
    const g = new THREE.Group();
    if (!isMoon) map.add(new THREE.Line(new THREE.BufferGeometry().setFromPoints(outline(w.orbit, 160).map(toMap)), holoLine(0.65)));  // the laser-line orbit
    const dot = new THREE.Sprite(new THREE.SpriteMaterial({ map: glowTexture('#ffe2b8', '#ff8a2a'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending }));
    dot.scale.set(0.022, 0.022, 1);
    const stem = new THREE.Line(new THREE.BufferGeometry().setFromPoints([new THREE.Vector3(), new THREE.Vector3()]), holoLine(0.8, CYAN));
    const name = label(w.name, { size: 0.014 });
    g.add(dot, name);
    map.add(g, stem);
    return { w, isMoon, g, dot, stem, name };
  });
  map.visible = false;
  // the five worlds projected above the dome, each a small dome with its world turning inside
  const fan = new THREE.Group();
  fan.position.copy(DOME).add(new THREE.Vector3(0, 0.25, 0.08));
  holos.add(fan);
  const minis = bodies.map((w, i) => {
    const g = new THREE.Group();
    const a = (i - (bodies.length - 1) / 2) * 0.36;
    g.position.set(Math.sin(a) * 0.62, Math.cos(a) * 0.08 - 0.08, -Math.cos(a) * 0.1);
    g.add(domeLines(0.07, HUD, 0.4));
    const ball = new THREE.Mesh(new THREE.SphereGeometry(0.042, 32, 24), worldMaterial(w, { holo: true }));
    ball.position.y = 0.04; ball.userData = { act: 'world', id: w.id };
    g.add(ball);
    const l = label(`${w.name} · ${w.kind === 'Planet' && w.class === 'GasGiant' ? 'GIANT' : w.kind.toUpperCase()}`, { size: 0.016 });
    l.position.set(0, -0.025, 0); g.add(l);
    fan.add(g);
    return { w, g, ball };
  });
  fan.visible = false;
  // the target's hologram (left, as Elite's) and the ship's (right)
  const TARGET = new THREE.Vector3(-0.62, 0.78 + 0.004, -0.72), SHIPHOLO = new THREE.Vector3(0.62, 0.78 + 0.004, -0.72);
  socket(TARGET, 0.12, HUD); socket(SHIPHOLO, 0.12, CYAN);
  const targetStand = new THREE.Group(); targetStand.position.copy(TARGET); holos.add(targetStand);
  targetStand.add(domeLines(0.12, HUD, 0.35));
  let targetBall = null, targetName = null;
  function buildTarget() {
    if (targetBall) { targetStand.remove(targetBall, targetName); targetBall.material.dispose(); }
    const w = bodies.find(b => b.id === targetId);
    targetBall = new THREE.Mesh(new THREE.SphereGeometry(0.075, 48, 32), worldMaterial(w, { holo: true }));
    targetBall.position.y = 0.09; targetBall.userData = { act: 'dome' };
    targetName = label(`TARGET · ${w.name}`, { size: 0.02 }); targetName.position.set(0, 0.21, 0);
    targetStand.add(targetBall, targetName);
  }
  const shipStand = new THREE.Group(); shipStand.position.copy(SHIPHOLO); holos.add(shipStand);
  shipStand.add(domeLines(0.12, CYAN, 0.3));
  if (shipObject) {
    const h = shipObject.clone(true);
    const m = holoLine(0.16, CYAN);   // the hull's many lines add up: each faint
    h.traverse(o => { if (o.isLine || o.isLineSegments) o.material = m; else if (o.isMesh || o.isPoints) o.visible = false; });
    h.scale.setScalar(0.042); h.position.y = 0.08;
    shipStand.add(h);
    shipStand.userData.holo = h;
  }
  const shipName = label('THE VESSEL', { color: CYAN, size: 0.02 }); shipName.position.set(0, 0.21, 0); shipStand.add(shipName);

  // ---------------------------------------------------------------- THE HUD on the glass, and everything else IN the cockpit
  // (the author, 3 Dec 20:25: "the HUD becomes a proper HUD, and all else is IN the cockpit"; Elite's chaff and
  // point-defence gauges curving down the sides of the glass: "one of them vertical represents the levels, with a marker
  // where we are, and where the next destination level is: two triangle cursors"; the other a setting, Φ for now)
  const hud = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
  hud.setAttribute('class', 'cp3-hud');
  container.append(hud);
  const css = new CSS3DRenderer();
  css.domElement.className = 'cp3-css';
  container.insertBefore(css.domElement, hud);
  // the two screens set in the console (Elite's lower left and right): TARGET and SHIP; HTML placed in the scene
  const left = document.createElement('section'); left.className = 'cp3-screen cp3-screen--left';
  const right = document.createElement('section'); right.className = 'cp3-screen cp3-screen--right';
  for (const [el, sx] of [[left, -1], [right, 1]]) {
    const o = new CSS3DObject(el);
    o.position.set(sx * 0.9, DASH_Y + 0.17, -0.36);
    o.scale.setScalar(0.00108);
    o.rotation.set(-0.3, -sx * 0.42, 0, 'YXZ');            // tilted back on the console's wing, turned to the seat, still readable
    scene.add(o);
  }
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
    tablet.position.set(0.34, DASH_Y + 0.07, -0.5);
    tablet.lookAt(SEAT); tablet.rotateX(-0.35);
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
  bar.innerHTML = `<span>LOOK</span>${[['l', '◀', 'Look left'], ['u', '▲', 'Look up'], ['d', '▼', 'Look down'], ['r', '▶', 'Look right'], ['c', '⊙', 'Look ahead']].map(([k, t, h]) => `<button type="button" data-look="${k}" title="${h}">${t}</button>`).join('')}
    <i></i><button type="button" data-bar="efb" title="The EFB (Tab)">▭ EFB</button><button type="button" data-bar="full" title="Full screen (F)">⛶ FULL</button>
    <span class="cp3-keys" title="↑ ↓ the floor · ← → the date · N the next leg · P plan this floor · M the dome · 1–5 a world · Tab the EFB · Space the horn · F full screen · Esc outside">KEYS ⓘ</span>`;
  container.append(bar);
  for (const b of [...bar.querySelectorAll('button'), ...efb.querySelectorAll('button')]) b.classList.add('ui-own');
  const pan = { x: 0, y: 0 };
  let panTimer = 0;
  const panStep = k => {
    if (k === 'c') { pan.x = pan.y = 0; return; }
    pan.x = THREE.MathUtils.clamp(pan.x + (k === 'l' ? 0.04 : k === 'r' ? -0.04 : 0), -1.3, 1.3);
    pan.y = THREE.MathUtils.clamp(pan.y + (k === 'u' ? 0.03 : k === 'd' ? -0.03 : 0), -0.5, 0.45);
  };
  bar.addEventListener('pointerdown', e => {
    const b = e.target.closest('[data-look]'); if (!b) return;
    panStep(b.dataset.look); clearInterval(panTimer);
    if (b.dataset.look !== 'c') panTimer = setInterval(() => panStep(b.dataset.look), 30);
  });
  addEventListener('pointerup', () => clearInterval(panTimer));
  bar.addEventListener('click', e => {
    const b = e.target.closest('[data-bar]'); if (!b) return;
    if (b.dataset.bar === 'efb') openEfb();
    else if (document.fullscreenElement) document.exitFullscreen?.(); else document.documentElement.requestFullscreen?.({ navigationUI: 'hide' });
  });
  let W = 1, H = 1;

  // ---------------------------------------------------------------- the route: waypoints, each a zoom (a floor), a world, a place
  // MY ROUTE (tour.js's `soma-route`, the same route the app, the worlds and the [T]-Elevator show): a waypoint is a
  // view; its floor (level=) makes it a zoom change, its world (world=) a target, its place (voyage=) a stop in the app
  const ROUTE = 'soma-route';
  const flown = [];                                           // { from, to, at } floor indices, this flight
  let flying = 0;
  const readRoute = () => { try { return JSON.parse(localStorage.getItem(ROUTE) || '[]'); } catch { return []; } };
  const writeRoute = r => { try { localStorage.setItem(ROUTE, JSON.stringify(r.slice(0, 24))); } catch { /* private mode */ } dispatchEvent(new CustomEvent('soma-route')); };
  const floorOfView = v => floors.findIndex(f => f.id === new URLSearchParams(v).get('level'));
  const planFloors = () => readRoute().map(st => floorOfView(st.view ?? '')).filter(i => i >= 0);
  // the next waypoint: the first in the route that is not where we are (a zoom, or a world to target)
  function nextWaypoint() {
    const lv = getLevel();
    for (const [k, st] of readRoute().entries()) {
      const q = new URLSearchParams(st.view ?? ''), f = floorOfView(st.view ?? ''), w = q.get('world');
      if ((f >= 0 && f !== lv) || (w && w !== targetId)) return { k, floor: f, world: w, place: q.get('voyage'), label: st.label ?? null };
    }
    return null;
  }
  function logLeg(from, to) { if (from !== to) { flown.push({ from, to, at: Date.now() }); if (flown.length > 40) flown.shift(); } }
  function goFloor(i) { const lv = getLevel(); if (i === lv || i < 0) return; logLeg(lv, i); setLevel(i); publish(); }
  function nextLeg() {
    const n = nextWaypoint();
    if (!n) { clearInterval(flying); flying = 0; return false; }
    if (n.world && bodies.some(b => b.id === n.world)) select(n.world);
    if (n.floor >= 0) goFloor(n.floor);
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
  const short = i => floors[i].label.toUpperCase().replace(/\s*\/\s*/g, '/');
  function drawHud() {
    const lv = getLevel(), n = floors.length, nx = nextWaypoint();
    let s = `<polyline class="cp3-gauge" points="${curve(-1)}" />`;
    // THE FLOORS: the largest at the top; a tick a floor, ▶ where we are, ▷ the next waypoint's floor
    for (let i = 0; i < n; i++) {
      const [x, y] = gaugePoint(-1, 1 - i / (n - 1)), here = i === lv;
      s += `<g class="cp3-tick${here ? ' is-here' : ''}" data-floor="${i}"><line x1="${x}" y1="${y}" x2="${x + (here ? 14 : i % 5 === 0 ? 10 : 6)}" y2="${y}" />`
        + `<rect x="${x - 16}" y="${y - 6}" width="34" height="12" fill="transparent" /><title>${i + 1} · ${esc(floors[i].label)}</title></g>`;
    }
    const [hx, hy] = gaugePoint(-1, 1 - lv / (n - 1));
    s += `<path class="cp3-cursor" d="M${hx - 20} ${hy - 6} L${hx - 8} ${hy} L${hx - 20} ${hy + 6} Z" /><text class="cp3-glabel is-here" x="${hx + 18}" y="${hy + 4}">${lv + 1} ${esc(short(lv))}</text>`;
    if (nx?.floor >= 0) {
      const [px, py] = gaugePoint(-1, 1 - nx.floor / (n - 1));
      s += `<path class="cp3-cursor is-next" d="M${px - 20} ${py - 6} L${px - 8} ${py} L${px - 20} ${py + 6} Z" /><text class="cp3-glabel is-next" x="${px + 18}" y="${py + 4}">NEXT ${nx.floor + 1} ${esc(short(nx.floor))}</text>`;
    }
    const [tx0, ty0] = gaugePoint(-1, 0);
    s += `<text class="cp3-small" x="${tx0}" y="${ty0 - 14}" text-anchor="middle">THE FLOORS</text>`;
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
        const [ex, ey] = gaugePoint(1, e < 0 ? 1 : e / (m - 1));
        s += `<path class="cp3-cursor" d="M${ex + 20} ${ey - 6} L${ex + 8} ${ey} L${ex + 20} ${ey + 6} Z" /><text class="cp3-glabel is-here" x="${ex - 16}" y="${ey + 4}" text-anchor="end">${esc(e < 0 ? 'TODAY' : eras[e].label.toUpperCase())}</text>`;
      }
      s += `<text class="cp3-small" x="${rx0}" y="${ry0 - 14}" text-anchor="middle">${esc(GAUGES.find(g => g[0] === gauge)[1])}</text>`;
    }
    // the info strips along the top of the glass (Elite's): where, what next; the target and the clock
    const w = bodies.find(b => b.id === targetId), clock = new Date().toTimeString().slice(0, 8);
    s += `<polyline class="cp3-strip" points="${W * 0.2},${H * 0.085} ${W * 0.43},${H * 0.06}" /><polyline class="cp3-strip" points="${W * 0.57},${H * 0.06} ${W * 0.8},${H * 0.085}" />`
      + `<text class="cp3-stript" x="${W * 0.205}" y="${H * 0.075}" transform="rotate(-3.6 ${W * 0.205} ${H * 0.075})">NAV · ${lv + 1}/${n} ${esc(floors[lv].label.toUpperCase())}${nx ? ` · NEXT ${esc(nx.floor >= 0 ? short(nx.floor) : (nx.world ?? '').toUpperCase())}` : ' · NO ROUTE'}</text>`
      + `<text class="cp3-stript" x="${W * 0.795}" y="${H * 0.075}" text-anchor="end" transform="rotate(3.6 ${W * 0.795} ${H * 0.075})">INFO · TARGET ${esc(w.name)} ${esc(spaced(w.class).toUpperCase())} · ${clock}</text>`;
    const cx = W / 2;
    s += `<g class="cp3-cross"><line x1="${cx - 22}" y1="${H / 2}" x2="${cx - 8}" y2="${H / 2}" /><line x1="${cx + 8}" y1="${H / 2}" x2="${cx + 22}" y2="${H / 2}" /><line x1="${cx}" y1="${H / 2 - 22}" x2="${cx}" y2="${H / 2 - 8}" /><line x1="${cx}" y1="${H / 2 + 8}" x2="${cx}" y2="${H / 2 + 22}" /></g>`;
    s += '<g class="cp3-bracket"></g>';
    hud.innerHTML = s;
  }
  // the target's bracket: where the world is on the screen, its name and what it is
  const v3 = new THREE.Vector3();
  function drawBracket() {
    const g = hud.querySelector('.cp3-bracket');
    if (!g || !outsideWorld) return;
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
  function drawPanels() {
    const lv = getLevel(), f = floors[lv], era = eras[getEra()], nx = nextWaypoint();
    const scale = String(f.length_scale?.display ?? f.length_scale ?? '').replace('[object Object]', '');
    const w = bodies.find(b => b.id === targetId);
    const g = w.mass_earth && w.radius_km ? w.mass_earth / (w.radius_km / 6371) ** 2 : null;
    const o = w.orbit ?? {};
    left.innerHTML = `<h3>TARGET · ${esc(w.name)}</h3><p class="cp3-big">${esc(w.kind.toUpperCase())} · ${esc(spaced(w.class))}</p>
      <dl><dt>RADIUS</dt><dd>${fmt(w.radius_km)} km</dd>${g ? `<dt>GRAVITY</dt><dd>${g.toFixed(2)} g</dd>` : ''}
      <dt>ORBITS</dt><dd>${esc(w.ParentBody)} · a ${o.SemiMajorAxis} AU · e ${o.Eccentricity ?? 0}</dd>${w.RotationPeriod ? `<dt>DAY</dt><dd>${w.RotationPeriod} h</dd>` : ''}</dl>
      <div class="cp3-row">${bodies.map((b, k) => `<button type="button" data-world="${b.id}" class="${b.id === targetId ? 'is-on' : ''}" title="${esc(b.note)}">${k + 1} ${esc(b.name)}</button>`).join('')}</div>
      <div class="cp3-row"><button type="button" data-act="dome">${domeOpen ? '◉ CLOSE THE DOME' : '◎ THE WORLDS'}</button></div>`;
    right.innerHTML = `<h3>SHIP · FLOOR ${lv + 1}/${floors.length}</h3><p class="cp3-big">${esc(f.label.toUpperCase())}</p>
      <dl><dt>SCALE</dt><dd>${esc(scale)}</dd><dt>CLOCK</dt><dd>${esc(f.response_time ?? '')}</dd><dt>DATE</dt><dd>${era ? esc(era.label) : 'today'}</dd>
      <dt>NEXT</dt><dd>${nx ? esc(nx.floor >= 0 ? `${nx.floor + 1} ${short(nx.floor)}` : '') + (nx.world ? ` · ${esc(nx.world.toUpperCase())}` : '') : 'no route: the EFB'}</dd></dl>
      <div class="cp3-row"><button type="button" data-act="down">▼</button><button type="button" data-act="up">▲</button><button type="button" data-act="earlier">◂ DATE</button><button type="button" data-act="later">DATE ▸</button><button type="button" data-act="plan-next">⏭ NEXT</button></div>
      <div class="cp3-row"><button type="button" data-act="efb">▭ EFB</button><button type="button" data-act="gauge">GAUGE: ${esc(GAUGES.find(x => x[0] === gauge)[1])} ⇄</button><button type="button" data-act="horn">♪</button></div>
      <div class="cp3-row"><button type="button" data-act="leave">◂ OUTSIDE</button><button type="button" data-act="app">THE APP ▸</button></div>`;
    // the cockpit's own buttons keep their own look (the app's look, theme.js, passes .ui-own by)
    for (const b of [...left.querySelectorAll('button'), ...right.querySelectorAll('button')]) b.classList.add('ui-own');
  }
  function refresh() { drawHud(); drawPanels(); publish(); }

  // ---------------------------------------------------------------- the EFB's line to the cockpit (one channel, any window)
  const efbLine = 'BroadcastChannel' in globalThis ? new BroadcastChannel('soma-cockpit') : null;
  function publish() {
    efbLine?.postMessage({
      type: 'state', floor: floors[getLevel()].id, world: targetId, phi, gauge, era: eras[getEra()]?.label ?? null,
      floors: floors.map(f => ({ id: f.id, label: f.label, scale: String(f.length_scale?.display ?? f.length_scale ?? '').replace('[object Object]', '') })),
      worlds: bodies.map(b => ({ id: b.id, name: b.name, kind: b.kind, cls: spaced(b.class), note: b.note })),
      flown: flown.map(l => ({ from: floors[l.from].id, to: floors[l.to].id, at: l.at })),
    });
  }
  efbLine?.addEventListener('message', ({ data: m }) => {
    if (!running || !m) return;
    if (m.type === 'hello') publish();
    else if (m.type === 'go') goFloor(floors.findIndex(f => f.id === m.floor));
    else if (m.type === 'world') select(m.id);
    else if (m.type === 'next') nextLeg();
    else if (m.type === 'gauge') setGauge(m.gauge);
    else return;
    refresh();
  });

  // ---------------------------------------------------------------- acts
  function select(id) {
    if (!bodies.some(b => b.id === id)) return;
    targetId = id;
    const q = new URLSearchParams(location.search); q.set('world', id);
    history.replaceState(null, '', `${location.pathname}?${q}`);
    buildOutside(); buildTarget(); refresh();
  }
  function toggleDome(on = !domeOpen) { domeOpen = on; map.visible = fan.visible = on; domeTitle.visible = !on; drawPanels(); }
  function act(a) {
    const lv = getLevel();
    if (a === 'up') goFloor(Math.min(floors.length - 1, lv + 1));
    else if (a === 'down') goFloor(Math.max(0, lv - 1));
    else if (a === 'plan-add') writeRoute([...readRoute(), { view: `level=${floors[lv].id}&dim=4`, from: 'cockpit' }]);
    else if (a === 'plan-next') nextLeg();
    else if (a === 'efb') openEfb();
    else if (a === 'gauge') setGauge(GAUGES[(GAUGES.findIndex(g => g[0] === gauge) + 1) % GAUGES.length][0]);
    else if (a === 'earlier') stepEra(-1);
    else if (a === 'later') stepEra(1);
    else if (a === 'now') stepEra(0);
    else if (a === 'dome') toggleDome();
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
    const t = e.target.closest('[data-floor]'); if (t) { goFloor(Number(t.dataset.floor)); refresh(); return; }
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
    const targets = [domeHit, tablet.userData.hit, ...(targetBall ? [targetBall] : []), ...(fan.visible ? minis.map(m => m.ball) : [])];
    return ray.intersectObjects(targets, false)[0]?.object;
  }
  canvas.addEventListener('pointermove', e => {
    look.tx = -((e.clientX / innerWidth) - 0.5) * 0.5;
    look.ty = -((e.clientY / innerHeight) - 0.5) * 0.24;
    canvas.style.cursor = hit(e) ? 'pointer' : '';
  });
  canvas.addEventListener('click', e => {
    const o = hit(e);
    if (!o) return;
    if (o.userData.act === 'world') select(o.userData.id); else if (o.userData.act === 'efb') openEfb(true); else toggleDome();
  });
  function onKey(e) {
    if (!running || e.target.closest?.('input, textarea, select')) return;
    const k = e.key;
    if (k === 'ArrowUp' || k === 'PageUp') act('up');
    else if (k === 'ArrowDown' || k === 'PageDown') act('down');
    else if (k === 'ArrowLeft') act('earlier');
    else if (k === 'ArrowRight') act('later');
    else if (k === ' ') act('horn');
    else if (k.toLowerCase() === 'm') act('dome');
    else if (k.toLowerCase() === 'n') act('plan-next');
    else if (k === 'Tab') openEfb();
    else if (k.toLowerCase() === 'p') act('plan-add');
    else if (k.toLowerCase() === 'f') { if (document.fullscreenElement) document.exitFullscreen?.(); else document.documentElement.requestFullscreen?.({ navigationUI: 'hide' }); }
    else if (k === 'Escape') { if (!efb.hidden) openEfb(false); else act('leave'); }
    else if (/^[1-5]$/.test(k)) select(WORLD_IDS[Number(k) - 1]);
    else return;
    e.preventDefault();
  }
  addEventListener('keydown', onKey);

  function resize() {
    W = container.clientWidth || innerWidth; H = container.clientHeight || innerHeight;
    renderer.setSize(W, H, false);
    css.setSize(W, H);
    camera.aspect = W / H; camera.updateProjectionMatrix();
    hud.setAttribute('viewBox', `0 0 ${W} ${H}`);
    drawHud();
  }
  addEventListener('resize', resize);

  // ---------------------------------------------------------------- the loop
  let lastHud = 0;
  function frame(now) {
    if (!running) return;
    const t = (now - t0) / 1000;
    look.x += (look.tx - look.x) * 0.06; look.y += (look.ty - look.y) * 0.06;
    camera.position.copy(SEAT);
    camera.rotation.set(-0.06 + look.y + pan.y, look.x + pan.x, 0, 'YXZ');
    year = t * 0.25;                                          // the map's clock: a year every four seconds
    if (map.visible) {
      const pos = Object.fromEntries(marks.map(m => [m.w.name, null]));
      for (const m of marks.filter(x => !x.isMoon)) pos[m.w.name] = position(m.w.orbit, year);
      for (const m of marks) {
        const p = m.isMoon ? (() => { const pp = pos[m.w.ParentBody] ?? [0, 0, 0], d = position(m.w.orbit, year); return [pp[0] + d[0] * 60, pp[1] + d[1] * 60, pp[2] + d[2] * 60]; })() : pos[m.w.name];
        const v = toMap(p);
        m.g.position.copy(v); m.name.position.set(0, 0.022, 0);
        m.stem.geometry.setFromPoints([v, new THREE.Vector3(v.x, 0.02, v.z)]);
        m.dot.material.color.set(m.w.id === targetId ? '#ffffff' : '#ffcf9a');
        m.dot.scale.setScalar(m.w.id === targetId ? 0.034 : 0.022);
      }
      map.rotation.y = t * 0.05;
    }
    for (const m of minis) { m.ball.rotation.y = t * 0.4; m.ball.material.uniforms.uTime.value = t; m.g.scale.setScalar(m.w.id === targetId ? 1.25 : 1); }
    if (targetBall) { targetBall.rotation.y = t * 0.3; targetBall.material.uniforms.uTime.value = t; }
    if (shipStand.userData.holo) shipStand.userData.holo.rotation.y = t * 0.4;
    if (outsideWorld) { outsideWorld.rotation.y = t * 0.012; outsideWorld.material.uniforms.uTime.value = t; }
    glow.intensity = 1.6 + 1.2 * phi + 0.3 * Math.sin(t * (1.4 + 2 * phi));   // the console breathes with Φ
    renderer.render(scene, camera);
    css.render(scene, camera);
    if (now - lastHud > 1000) { lastHud = now; drawHud(); }   // the clock in the strip
    drawBracket();
    raf = requestAnimationFrame(frame);
  }

  buildOutside(); buildTarget();
  return {
    start() { if (running) return; running = true; container.classList.add('cp3-on'); resize(); refresh(); raf = requestAnimationFrame(frame); },
    stop() { running = false; cancelAnimationFrame(raf); container.classList.remove('cp3-on'); },
    refresh,
    select,
    get running() { return running; },
    get target() { return targetId; },
    get domeOpen() { return domeOpen; },
    get plan() { const n = nextWaypoint(); return { floors: planFloors().map(i => floors[i].id), flown: flown.map(l => [floors[l.from].id, floors[l.to].id]), next: n ? { floor: floors[n.floor]?.id ?? null, world: n.world } : null }; },
    get gauge() { return gauge; }, get phi() { return phi; }, get efbOpen() { return !efb.hidden; },
    openEfb,
    toggleDome,
  };
}

function glowTexture(inner, outer) {
  const c = document.createElement('canvas'); c.width = c.height = 128;
  const ctx = c.getContext('2d'), g = ctx.createRadialGradient(64, 64, 0, 64, 64, 64);
  g.addColorStop(0, inner); g.addColorStop(0.18, inner); g.addColorStop(0.4, outer); g.addColorStop(1, 'rgba(0,0,0,0)');
  ctx.fillStyle = g; ctx.fillRect(0, 0, 128, 128);
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t;
}
