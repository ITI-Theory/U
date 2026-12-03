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
  const SEAT = new THREE.Vector3(0, 1.22, 0.42);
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
  const glow = new THREE.PointLight('#ff8a2a', 2.2, 3, 2); glow.position.set(0, 0.95, -0.75); scene.add(glow);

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
    dash.position.set(0, 0.84, 0.0);
    cage.add(dash);
    const edge = new THREE.LineSegments(new THREE.EdgesGeometry(geo, 30), holoLine(0.55));
    edge.position.copy(dash.position);
    cage.add(edge);
    // its face: a skirt down to the floor
    const skirt = new THREE.Mesh(new THREE.CylinderGeometry(1.5, 1.2, 0.84, 48, 1, true, Math.PI * 1.08 + Math.PI / 2, Math.PI * 0.84), metal);
    skirt.scale.set(1, 1, 1.25 / 1.5); skirt.position.set(0, 0.42, 0); skirt.rotation.y = Math.PI;
    cage.add(skirt);
    const floor = new THREE.Mesh(new THREE.CircleGeometry(2.6, 48), new THREE.MeshStandardMaterial({ color: '#05060a', metalness: 0.3, roughness: 0.9 }));
    floor.rotation.x = -Math.PI / 2; floor.position.y = 0.02;
    cage.add(floor);
  }

  // ---------------------------------------------------------------- the holograms on the dash
  const holos = new THREE.Group();
  scene.add(holos);
  const DOME = new THREE.Vector3(0, 0.92, -0.86), DOME_R = 0.26;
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
  const TARGET = new THREE.Vector3(-0.66, 0.97, -0.74), SHIPHOLO = new THREE.Vector3(0.66, 0.97, -0.74);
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

  // ---------------------------------------------------------------- the HUD: SVG over the canopy, and Elite's two panels
  const hud = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
  hud.setAttribute('class', 'cp3-hud');
  container.append(hud);
  // Elite's two panels as glass hung in the cockpit (the author, 3 Dec: "the left and right HUDs need to change to
  // glass"): HTML, so sharp and clickable, placed in the scene by CSS3DRenderer beside the great struts, facing the seat;
  // they move with the head as the cage does
  const css = new CSS3DRenderer();
  css.domElement.className = 'cp3-css';
  container.insertBefore(css.domElement, hud);
  // the right pane is THE FLIGHT PLAN (the author, 3 Dec: "on the right we need a LED glass display of the flight plan and
  // level changes ... a flip plan per level"): a split-flap board in amber LEDs, a row a level change; the target's facts
  // go on a small card over its hologram, where Elite shows them
  const nav = document.createElement('section'); nav.className = 'cp3-panel cp3-panel--left';
  const tgt = document.createElement('section'); tgt.className = 'cp3-panel cp3-panel--right cp3-plan';
  const card = document.createElement('section'); card.className = 'cp3-panel cp3-card';
  const PX = 0.0016;                                           // a CSS pixel in the cockpit's metres
  for (const [el, pos, aim, scale] of [[nav, [-0.9, 1.45, -1.02], 0.2, PX], [tgt, [0.88, 1.38, -1.02], -0.2, PX * 1.05], [card, [-0.6, 1.1, -0.7], 0.1, PX * 0.72]]) {
    const o = new CSS3DObject(el);
    o.position.set(...pos);
    o.scale.setScalar(scale);
    // nearly square to the view (a panel turned to face the seat reads as a trapezoid through this lens), pitched as
    // the view is, and turned a little towards the middle: Elite's angle, still readable
    o.rotation.set(-0.12, aim, 0, 'YXZ');
    scene.add(o);
  }
  const hint = document.createElement('p'); hint.className = 'cp3-hint';
  hint.textContent = 'MOUSE: look · CLICK THE DOME: the worlds · ↑ ↓ or the arc: the floor · ← →: the date · 1–5: a world · M: the dome · P: plan this floor · N: next leg · F: full screen · SPACE: the horn · ESC: go outside';
  container.append(hint);
  let W = 1, H = 1;

  function arcPoint(t) {                                       // the televator: a quadratic arc over the canopy
    const x0 = W * 0.22, x1 = W * 0.78, y0 = H * 0.2, cy = H * -0.07;
    const x = (1 - t) ** 2 * x0 + 2 * (1 - t) * t * (W / 2) + t * t * x1;
    const y = (1 - t) ** 2 * y0 + 2 * (1 - t) * t * cy + t * t * y0;
    return [x, y];
  }
  function drawHud() {
    const lv = getLevel(), f = floors[lv], n = floors.length;
    const [ax0, ay0] = arcPoint(0), [ax1, ay1] = arcPoint(1);
    const pts = Array.from({ length: 41 }, (_, k) => arcPoint(k / 40).map(v => v.toFixed(1)).join(' '));
    let s = `<polyline class="cp3-arc" points="${pts.join(',')}" />`;
    for (let i = 0; i < n; i++) {
      const [x, y] = arcPoint(i / (n - 1)), here = i === lv;
      s += `<g class="cp3-tick${here ? ' is-here' : ''}" data-floor="${i}"><line x1="${x}" y1="${y}" x2="${x}" y2="${y + (here ? 18 : i % 5 === 0 ? 12 : 7)}" />`
        + `<rect x="${x - 9}" y="${y - 10}" width="18" height="34" fill="transparent" /><title>${i + 1} · ${esc(floors[i].label)}</title></g>`;
    }
    const [hx, hy] = arcPoint(lv / (n - 1));
    s += `<path class="cp3-here" d="M${hx - 8} ${hy - 16} L${hx + 8} ${hy - 16} L${hx} ${hy - 4} Z" />`
      + `<text class="cp3-floor" x="${W / 2}" y="${H * 0.115 + 12}" text-anchor="middle">FLOOR ${lv + 1}/${n} · ${esc(f.label.toUpperCase())}</text>`
      + `<text class="cp3-small" x="${ax0 + 6}" y="${ay0 - 22}" text-anchor="end">${esc(floors[0].label.toUpperCase())}</text>`
      + `<text class="cp3-small" x="${ax1 - 6}" y="${ay1 - 22}" text-anchor="start">${esc(floors[n - 1].label.toUpperCase())}</text>`
      + `<text class="cp3-small cp3-cyan" x="${W / 2}" y="${H * 0.145 + 12}" text-anchor="middle">THE [T]-ELEVATOR · ↑ ↓ OR CLICK A FLOOR</text>`;
    // SpaceEngine's heading tape, under the arc, and the crosshair
    const yaw = THREE.MathUtils.radToDeg(look.x) * 30, cx = W / 2, ty = H * 0.225;
    s += `<g class="cp3-tape"><line x1="${cx - 160}" y1="${ty}" x2="${cx + 160}" y2="${ty}" />`;
    for (let d = Math.ceil((yaw - 40) / 5) * 5; d <= yaw + 40; d += 5) {
      const x = cx + (d - yaw) * 4;
      s += `<line x1="${x}" y1="${ty}" x2="${x}" y2="${ty - (d % 15 === 0 ? 8 : 4)}" />${d % 15 === 0 ? `<text x="${x}" y="${ty - 11}" text-anchor="middle">${(((d % 360) + 360) % 360).toString().padStart(3, '0')}</text>` : ''}`;
    }
    s += `<path d="M${cx - 5} ${ty + 8} L${cx + 5} ${ty + 8} L${cx} ${ty + 2} Z" /></g>`;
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
    if (v3.z > 1) { g.innerHTML = ''; return; }
    const x = (v3.x + 1) / 2 * W, y = (1 - v3.y) / 2 * H, w = bodies.find(b => b.id === targetId);
    // the bracket round the world as it looks from the seat (its edge, projected), never under 22 px
    const edge = outsideWorld.getWorldPosition(new THREE.Vector3()).add(new THREE.Vector3(1, 0, 0).applyQuaternion(camera.quaternion).multiplyScalar(outsideWorld.geometry.parameters.radius)).project(camera);
    const r = Math.max(22, Math.abs((edge.x + 1) / 2 * W - x) * 1.08);
    g.innerHTML = `<path d="M${x - r} ${y - r + 9} L${x - r} ${y - r} L${x - r + 9} ${y - r} M${x + r - 9} ${y - r} L${x + r} ${y - r} L${x + r} ${y - r + 9} M${x + r} ${y + r - 9} L${x + r} ${y + r} L${x + r - 9} ${y + r} M${x - r + 9} ${y + r} L${x - r} ${y + r} L${x - r} ${y + r - 9}" />`
      // its words to the right, or to the left where the flight plan's glass would be under them
      + (() => { const left = x + r + 190 > W * 0.63, tx = left ? x - r - 8 : x + r + 8, an = left ? 'end' : 'start';
        return `<text x="${tx}" y="${y - 6}" text-anchor="${an}">${esc(w.name)}</text><text class="cp3-small" x="${tx}" y="${y + 9}" text-anchor="${an}">${esc(spaced(w.class).toUpperCase())} · ${fmt(w.radius_km)} KM</text>`; })();
  }
  const fmt = n => Number(n).toLocaleString('en-GB');
  const spaced = c => String(c).replace(/([a-z])([A-Z])/g, '$1 $2');
  function drawPanels() {
    const lv = getLevel(), f = floors[lv], era = eras[getEra()];
    const scale = f.length_scale?.display ?? f.length_scale ?? '';
    nav.innerHTML = `<h3>NAV · THE FLOOR</h3><p class="cp3-big">${lv + 1} · ${esc(f.label.toUpperCase())}</p>
      <dl><dt>SCALE</dt><dd>${esc(String(scale).replace('[object Object]', ''))}</dd><dt>ITS CLOCK</dt><dd>${esc(f.response_time ?? '')}</dd>
      <dt>FIELD</dt><dd>${esc([f.rank, f.form && f.form !== 'other' ? f.form : ''].filter(Boolean).join(', ') || '—')}</dd></dl>
      <div class="cp3-row"><button type="button" data-act="down">▼ DOWN</button><button type="button" data-act="up">▲ UP</button></div>
      <h3>THE DATE</h3><p class="cp3-big">${era ? `${esc(era.label)}` : 'TODAY'}</p><p>${era ? `${esc(era.band?.toUpperCase?.() ?? '')} · ${esc(era.time?.display ?? '')}` : 'now, the band and the era unset'}</p>
      <div class="cp3-row"><button type="button" data-act="earlier">◂ EARLIER</button><button type="button" data-act="later">LATER ▸</button><button type="button" data-act="now">NOW</button></div>`;
    nav.insertAdjacentHTML('beforeend', `<div class="cp3-row"><button type="button" data-act="leave">◂ GO OUTSIDE</button><button type="button" data-act="app">THE APP ▸</button><button type="button" data-act="horn">♪ HORN</button></div>`);
    const w = bodies.find(b => b.id === targetId);
    const g = w.mass_earth && w.radius_km ? w.mass_earth / (w.radius_km / 6371) ** 2 : null;
    const o = w.orbit ?? {};
    card.innerHTML = `<h3>TARGET · ${esc(w.name)} · ${esc(w.kind.toUpperCase())}</h3>
      <dl><dt>CLASS</dt><dd>${esc(spaced(w.class))}</dd><dt>RADIUS</dt><dd>${fmt(w.radius_km)} km</dd>${g ? `<dt>GRAVITY</dt><dd>${g.toFixed(2)} g</dd>` : ''}
      <dt>ORBITS</dt><dd>${esc(w.ParentBody)} · a ${o.SemiMajorAxis} AU · e ${o.Eccentricity ?? 0}</dd>${w.RotationPeriod ? `<dt>DAY</dt><dd>${w.RotationPeriod} h</dd>` : ''}</dl>
      <div class="cp3-row"><button type="button" data-act="dome">${domeOpen ? '◉ CLOSE THE DOME' : '◎ THE WORLDS'}</button></div>`;
    if (!tgt.querySelector('.cp3-board')) {
      tgt.innerHTML = `<h3>FLIGHT PLAN · <span class="cp3-plan-head"></span></h3><div class="cp3-board" aria-label="The flight plan, a row a level change"></div>
        <div class="cp3-row"><button type="button" data-act="plan-add">+ THIS FLOOR</button><button type="button" data-act="plan-fly">▶ FLY THE PLAN</button>
        <button type="button" data-act="plan-next">⏭ NEXT LEG</button><button type="button" data-act="plan-clear">CLEAR</button></div>`;
    }
    const plan = planFloors();
    tgt.querySelector('.cp3-plan-head').textContent = `MY ROUTE · ${plan.length} FLOOR${plan.length === 1 ? '' : 'S'} · NOW ${lv + 1}/${floors.length}${flying ? ' · FLYING' : ''}`;
    tgt.querySelector('[data-act="plan-fly"]').textContent = flying ? '❚❚ HOLD' : '▶ FLY THE PLAN';
    const lines = planRows();
    flap(tgt.querySelector('.cp3-board'), lines.length ? lines : ['   NO PLAN: + THIS FLOOR, OR A ROUTE', '   FROM THE APP (MY ROUTE)']);
  }
  function refresh() { drawHud(); drawPanels(); }

  // ---------------------------------------------------------------- the flight plan: flown legs, and MY ROUTE ahead
  const ROUTE = 'soma-route';
  const flown = [];                                           // { from, to } floor indices, this flight
  let flying = 0;
  const readRoute = () => { try { return JSON.parse(localStorage.getItem(ROUTE) || '[]'); } catch { return []; } };
  const writeRoute = r => { try { localStorage.setItem(ROUTE, JSON.stringify(r.slice(0, 24))); } catch { /* private mode */ } dispatchEvent(new CustomEvent('soma-route')); };
  const floorOfView = v => floors.findIndex(f => f.id === new URLSearchParams(v).get('level'));
  // the plan's floors (a route step without a floor, a place only, is kept in the route but not a level change here)
  const planFloors = () => readRoute().map(st => floorOfView(st.view ?? '')).filter(i => i >= 0);
  const shortName = i => floors[i].label.toUpperCase().replace(/\s*\/\s*/g, '/').replace(/[^A-Z/ -]/g, '').slice(0, 11);
  const decades = (a, b) => {
    const e = i => Number(String(floors[i].length_scale?.display ?? floors[i].length_scale ?? '').match(/10\^?(-?\d+(?:\.\d+)?)/)?.[1] ?? i);
    const d = Math.round(e(b) - e(a));
    return `${d > 0 ? '▲' : d < 0 ? '▼' : '='}${Math.abs(d)}`.padEnd(4);
  };
  // the board's rows: the last legs flown, NOW, then the plan's legs from here, each a level change
  function planRows() {
    const lv = getLevel(), rows = [];
    for (const l of flown.slice(-3)) rows.push({ a: l.from, b: l.to, st: 'FLOWN' });
    const plan = planFloors();
    let from = lv, k = 0;
    for (const to of plan) {
      if (to === from) continue;
      rows.push({ a: from, b: to, st: k === 0 ? 'NEXT' : 'PLAN' });
      from = to; k++;
      if (rows.length >= 9) break;
    }
    return rows.map((r, i) => `${String(i + 1).padStart(2, '0')} ${shortName(r.a).padEnd(11)}▸${shortName(r.b).padEnd(11)} ${decades(r.a, r.b)}${r.st.padEnd(5)}`);
  }
  function logLeg(from, to) { if (from !== to) { flown.push({ from, to }); if (flown.length > 12) flown.shift(); } }
  function nextLeg() {
    const lv = getLevel(), next = planFloors().find(i => i !== lv);
    if (next == null) { flying = 0; return false; }
    goFloor(next);
    // a planned floor reached leaves the plan: the route keeps its places, this leg is done
    const r = readRoute(), at = r.findIndex(st => floorOfView(st.view ?? '') === next);
    if (at >= 0) writeRoute([...r.slice(0, at), ...r.slice(at + 1)]);
    return true;
  }
  function goFloor(i) { const lv = getLevel(); if (i === lv) return; logLeg(lv, i); setLevel(i); }

  // the split-flap board: a cell a character; a changed cell flips through the drum before it settles
  const DRUM = ' ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/▸▲▼=-';
  function flap(board, lines, cols = 38) {
    const rowsEls = board.children;
    lines = [...lines, ...Array(Math.max(0, 9 - lines.length)).fill('')].slice(0, 9);
    lines.forEach((text, r) => {
      let row = rowsEls[r];
      if (!row) { row = document.createElement('div'); row.className = 'cp3-flaprow'; row.innerHTML = '<i></i>'.repeat(cols); board.append(row); }
      row.dataset.st = /NEXT/.test(text) ? 'next' : /FLOWN/.test(text) ? 'flown' : /PLAN/.test(text) ? 'plan' : '';
      const want = text.padEnd(cols).slice(0, cols);
      [...row.children].forEach((cell, c) => {
        const ch = want[c];
        if (cell.dataset.ch === ch) return;
        cell.dataset.ch = ch;
        let n = 3 + ((r * 7 + c) % 5);                      // each cell its own few flips, so the board ripples
        clearInterval(cell._t);
        cell._t = setInterval(() => {
          cell.classList.toggle('is-flip');
          cell.textContent = --n > 0 ? DRUM[(Math.random() * DRUM.length) | 0] : ch;
          if (n <= 0) { clearInterval(cell._t); cell.classList.remove('is-flip'); }
        }, 45);
      });
    });
  }

  // ---------------------------------------------------------------- acts
  function select(id) {
    if (!bodies.some(b => b.id === id)) return;
    targetId = id;
    const q = new URLSearchParams(location.search); q.set('world', id);
    history.replaceState(null, '', `${location.pathname}?${q}`);
    buildOutside(); buildTarget(); drawPanels();
  }
  function toggleDome(on = !domeOpen) { domeOpen = on; map.visible = fan.visible = on; domeTitle.visible = !on; drawPanels(); }
  function act(a) {
    const lv = getLevel();
    if (a === 'up') goFloor(Math.min(floors.length - 1, lv + 1));
    else if (a === 'down') goFloor(Math.max(0, lv - 1));
    else if (a === 'plan-add') writeRoute([...readRoute(), { view: `level=${floors[lv].id}&dim=4`, from: 'cockpit' }]);
    else if (a === 'plan-next') nextLeg();
    else if (a === 'plan-clear') { writeRoute([]); flying = 0; }
    else if (a === 'plan-fly') { if (flying) { clearInterval(flying); flying = 0; } else if (nextLeg()) flying = setInterval(() => { if (!nextLeg()) { clearInterval(flying); flying = 0; } refresh(); }, 2600); }
    else if (a === 'earlier') stepEra(-1);
    else if (a === 'later') stepEra(1);
    else if (a === 'now') stepEra(0);
    else if (a === 'dome') toggleDome();
    else if (a === 'horn') horn();
    else if (a === 'leave') leave();
    else if (a === 'app') openApp();
    refresh();
  }
  container.addEventListener('click', e => { const b = e.target.closest('.cp3-panel [data-act]'); if (b) act(b.dataset.act); });
  hud.addEventListener('click', e => { const t = e.target.closest('[data-floor]'); if (t) { goFloor(Number(t.dataset.floor)); refresh(); } });
  addEventListener('soma-route', () => { if (running) drawPanels(); });
  addEventListener('storage', e => { if (e.key === ROUTE && running) drawPanels(); });
  hud.addEventListener('wheel', e => { e.preventDefault(); act(e.deltaY < 0 ? 'up' : 'down'); }, { passive: false });
  const ray = new THREE.Raycaster(), ndc = new THREE.Vector2();
  function hit(e) {
    const r = canvas.getBoundingClientRect();
    ndc.set((e.clientX - r.left) / r.width * 2 - 1, -((e.clientY - r.top) / r.height) * 2 + 1);
    ray.setFromCamera(ndc, camera);
    const targets = [domeHit, ...(targetBall ? [targetBall] : []), ...(fan.visible ? minis.map(m => m.ball) : [])];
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
    if (o.userData.act === 'world') select(o.userData.id); else toggleDome();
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
    else if (k.toLowerCase() === 'p') act('plan-add');
    else if (k.toLowerCase() === 'f') { if (document.fullscreenElement) document.exitFullscreen?.(); else document.documentElement.requestFullscreen?.({ navigationUI: 'hide' }); }
    else if (k === 'Escape') act('leave');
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
    camera.rotation.set(-0.12 + look.y, look.x, 0, 'YXZ');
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
    glow.intensity = 2 + 0.3 * Math.sin(t * 2.1);
    renderer.render(scene, camera);
    css.render(scene, camera);
    if (now - lastHud > 120) { lastHud = now; const tape = Math.round(look.x * 1000); if (tape !== drawHud.last) { drawHud.last = tape; drawHud(); } }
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
    get plan() { return { floors: planFloors().map(i => floors[i].id), flown: flown.map(l => [floors[l.from].id, floors[l.to].id]), rows: planRows(), flying: Boolean(flying) }; },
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
