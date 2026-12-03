// sim.js: THE SIMULATOR (sim.html; ISS-155). The author, 3 Dec: "what about under water, a coral reef? an ice cave? ...
// be nice to have an abstract physical simulator, which is what I seem to be building". Not a scene at a time: a recipe
// of four ingredients (a material, a shape, a flow, a light), read from public/model/anymap.json, where the Lean tool
// wrote them (sherlock/AnyMap/Ingredients.lean, checked in AnyMapQueries), and the OpenCyc classes the recipe shows,
// each drawn by an actor (fish, jellyfish, coral, crystals ...). An ingredient or a class with no renderer here is said,
// never faked: the HUD lists what is drawn and what is not yet. Abstract by rule: a model of a kind of place, never a
// real one. URL: sim.html?recipe=coral-reef|ice-cave|deep-ocean|forest|desert|volcano|crystal-cave|...[&seed=N]

import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { createFx, FX_MODES, FLASHING } from './fx.js';
import { askFlash } from './fx-overlay.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
let seed = Number(params.get('seed') ?? 7);

function rng(s) { return () => { s |= 0; s = (s + 0x6D2B79F5) | 0; let t = Math.imul(s ^ (s >>> 15), 1 | s); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }
function noise2(s) {
  const h = (x, y) => { let n = Math.imul(x, 374761393) ^ Math.imul(y, 668265263) ^ Math.imul(s, 144665); n = Math.imul(n ^ (n >>> 13), 1274126177); return ((n ^ (n >>> 16)) >>> 0) / 4294967296; };
  const f = t => t * t * (3 - 2 * t);
  const v = (x, y) => { const X = Math.floor(x), Y = Math.floor(y), u = f(x - X), w = f(y - Y);
    return (h(X, Y) * (1 - u) + h(X + 1, Y) * u) * (1 - w) + (h(X, Y + 1) * (1 - u) + h(X + 1, Y + 1) * u) * w; };
  return (x, y, oct = 4) => { let t = 0, a = 0.5; for (let i = 0; i < oct; i++) { t += a * v(x, y); x = x * 2.02 + 5.1; y = y * 2.02 + 1.3; a *= 0.5; } return t; };
}

// ---- the ingredients: each id the Lean model names, as the renderer draws it -----------------------------------------
const MATERIALS = {
  rock: { color: 0x6d6258, rough: 0.95, fog: 0x1a1612 }, water: { color: 0x0e5a6e, rough: 0.3, fog: 0x06303d, under: true },
  ice: { color: 0xbfeaff, rough: 0.08, metal: 0.1, fog: 0x0b2a3a, translucent: true }, air: { color: 0x9fb8d0, rough: 1, fog: 0x8fb0cc },
  plasma: { color: 0xff6a1a, rough: 0.6, emissive: 0xff3b00, fog: 0x2a0a02 }, tissue: { color: 0xb8475a, rough: 0.6, fog: 0x2a0710 },
  blood: { color: 0x7a0f1c, rough: 0.5, fog: 0x200307 }, mud: { color: 0x4a3a28, rough: 1, fog: 0x18120c },
  mineral: { color: 0x8f7bd8, rough: 0.15, metal: 0.4, fog: 0x0d0a1c }, sand: { color: 0xd9b26f, rough: 1, fog: 0xe8c98e },
  wood: { color: 0x5a3d22, rough: 0.9, fog: 0x1b2a18 },
};
const SHAPES = ['surface', 'cave', 'tube', 'volume', 'valley', 'tunnel'];
const FLOWS = ['still', 'laminar', 'turbulent', 'currents', 'wind'];
const LIGHTS = ['sun', 'moon', 'lamp', 'glow', 'refracted'];

// ---- the scene -------------------------------------------------------------------------------------------------------
const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setPixelRatio(Math.min(devicePixelRatio, 1.5));
renderer.setSize(innerWidth, innerHeight);
renderer.toneMapping = THREE.ACESFilmicToneMapping;
$('sim-view').append(renderer.domElement);
const camera = new THREE.PerspectiveCamera(60, innerWidth / innerHeight, 0.05, 600);
const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;
addEventListener('resize', () => { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); renderer.setSize(innerWidth, innerHeight); });
let scene = new THREE.Scene();
let tickers = [];
let paused = false;
// the filter over the plain scene (fx.js; the author, 3 Dec: "an abstract filter, using your tree as the base, works fine")
const fx = createFx(renderer, () => scene, () => camera);
// a flashing filter only after its warning (asked on choosing it, not from the address)
fx.set(FLASHING.includes(params.get('fx')) && localStorage.getItem('soma-fx-flash-ok') !== '1' ? 'none' : params.get('fx') ?? 'none');

const mat = (m, extra = {}) => new THREE.MeshStandardMaterial({ color: m.color, roughness: m.rough ?? 0.8, metalness: m.metal ?? 0,
  emissive: m.emissive ?? 0x000000, emissiveIntensity: m.emissive ? 0.8 : 0, transparent: Boolean(m.translucent), opacity: m.translucent ? 0.78 : 1, ...extra });

// a shape of the place, in its first material
function buildShape(shape, m, r, n) {
  const g = new THREE.Group();
  if (shape === 'surface' || shape === 'valley') {
    const geo = new THREE.PlaneGeometry(120, 120, 160, 160);
    geo.rotateX(-Math.PI / 2);
    const p = geo.attributes.position;
    for (let i = 0; i < p.count; i++) {
      const x = p.getX(i), z = p.getZ(i);
      let y = (n(x * 0.03, z * 0.03) - 0.5) * 9;
      if (shape === 'valley') y += Math.min(14, Math.abs(x) * 0.35) - 4;
      p.setY(i, y);
    }
    geo.computeVertexNormals();
    g.add(new THREE.Mesh(geo, mat(m, { flatShading: true })));
    camera.position.set(0, 9, 34); controls.target.set(0, 1, 0);
  } else if (shape === 'cave' || shape === 'tube' || shape === 'tunnel') {
    const len = shape === 'cave' ? 40 : 90, rad = shape === 'cave' ? 9 : 4;
    const geo = new THREE.CylinderGeometry(rad, rad, len, 64, 90, true);
    geo.rotateX(Math.PI / 2);
    const p = geo.attributes.position, v = new THREE.Vector3();
    for (let i = 0; i < p.count; i++) {
      v.fromBufferAttribute(p, i);
      const a = Math.atan2(v.y, v.x), k = 1 + (n(a * 2.2 + 9, v.z * 0.12) - 0.5) * (shape === 'cave' ? 0.9 : 0.35);
      p.setXYZ(i, v.x * k, v.y * k * (shape === 'cave' ? 0.7 : 1), v.z);
    }
    geo.computeVertexNormals();
    g.add(new THREE.Mesh(geo, mat(m, { side: THREE.BackSide, flatShading: shape === 'cave' })));
    camera.position.set(0, 0, len * 0.42); controls.target.set(0, 0, 0);
  } else {
    // volume: open space; a floor far below when the material is not a fluid
    if (!m.under && m !== MATERIALS.air) {
      const floor = new THREE.Mesh(new THREE.CircleGeometry(80, 64).rotateX(-Math.PI / 2), mat(m));
      floor.position.y = -6; g.add(floor);
    }
    camera.position.set(0, 4, 30); controls.target.set(0, 2, 0);
  }
  return g;
}

// the flow: particles that move as the flow says (none when still)
function buildFlow(flow, m, r) {
  if (flow === 'still') return null;
  const N = flow === 'wind' ? 1600 : 2400, pos = new Float32Array(N * 3);
  for (let i = 0; i < N; i++) { pos[i * 3] = (r() - 0.5) * 70; pos[i * 3 + 1] = (r() - 0.3) * 24; pos[i * 3 + 2] = (r() - 0.5) * 70; }
  const geo = new THREE.BufferGeometry(); geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  const pts = new THREE.Points(geo, new THREE.PointsMaterial({ size: flow === 'wind' ? 0.08 : 0.12, color: m.under ? 0xbfefff : 0xffffff, transparent: true, opacity: 0.55, depthWrite: false }));
  tickers.push((t, dt) => {
    for (let i = 0; i < N; i++) {
      let x = pos[i * 3], y = pos[i * 3 + 1], z = pos[i * 3 + 2];
      if (flow === 'laminar') z += dt * 6 * (1 - Math.min(1, (x * x + y * y) / 400));
      else if (flow === 'wind') { x += dt * 14; y += Math.sin(t * 2 + i) * dt * 0.4; }
      else if (flow === 'currents') { x += dt * (1.2 + Math.sin(z * 0.08 + t * 0.3)); y += Math.sin(t * 0.7 + i * 0.37) * dt * 0.3; }
      else { x += Math.sin(y * 0.3 + t * 1.7 + i) * dt * 4; y += Math.cos(z * 0.3 + t * 1.3) * dt * 4; z += Math.sin(x * 0.3 + t) * dt * 4; }
      if (x > 35) x -= 70; if (z > 35) z -= 70; if (z < -35) z += 70; if (y > 20) y -= 26; if (y < -8) y += 26;
      pos[i * 3] = x; pos[i * 3 + 1] = y; pos[i * 3 + 2] = z;
    }
    geo.attributes.position.needsUpdate = true;
  });
  return pts;
}

// the light
function buildLight(light, group, m) {
  if (light === 'sun') { const d = new THREE.DirectionalLight(m.under ? 0x9fe8ff : 0xfff1d6, m.under ? 1.6 : 2.4); d.position.set(20, 40, 10); group.add(d, new THREE.HemisphereLight(0xbfd8ff, 0x302418, 0.7)); }
  else if (light === 'moon') { const d = new THREE.DirectionalLight(0x9fb4ff, 0.6); d.position.set(-10, 30, 5); group.add(d, new THREE.HemisphereLight(0x405080, 0x101010, 0.3)); }
  else if (light === 'lamp') { const l = new THREE.PointLight(0xfff0d0, 60, 40, 1.6); camera.add(l); scene.add(camera); group.add(new THREE.AmbientLight(0x202020, 0.4)); }
  else if (light === 'glow') { group.add(new THREE.AmbientLight(0x1a2a4a, 0.5)); for (let i = 0; i < 6; i++) { const l = new THREE.PointLight([0x39ffd0, 0xff4fd8, 0x6fa8ff][i % 3], 25, 30, 1.8); l.position.set((i - 2.5) * 9, 2 + (i % 2) * 4, (i % 3 - 1) * 8); group.add(l); tickers.push(t => { l.intensity = 18 + 10 * Math.sin(t * 1.3 + i); }); } }
  else if (light === 'refracted') { group.add(new THREE.AmbientLight(0x88ccff, 0.5)); for (let i = 0; i < 5; i++) { const l = new THREE.PointLight(0x9fe8ff, 30, 25, 1.5); group.add(l); tickers.push(t => { l.position.set(Math.sin(t * 0.4 + i * 1.3) * 6, Math.cos(t * 0.3 + i) * 4, (i - 2) * 6); l.intensity = 20 + 15 * Math.sin(t * 2.1 + i * 2); }); } }
}

// ---- the actors: one per OpenCyc class the renderer can draw (abstract, never a portrait of a real thing) -------------
const ACTORS = {
  CoralReef: (g, r) => { for (let i = 0; i < 40; i++) g.add(coral(r, (r() - 0.5) * 50, (r() - 0.5) * 30)); },
  Reef: (g, r) => { for (let i = 0; i < 14; i++) { const b = new THREE.Mesh(new THREE.DodecahedronGeometry(1.5 + r() * 2.5, 1), new THREE.MeshStandardMaterial({ color: 0x8a7f72, roughness: 1, flatShading: true })); b.position.set((r() - 0.5) * 50, -3.5, (r() - 0.5) * 30); g.add(b); } },
  Cnidaria: (g, r) => { for (let i = 0; i < 30; i++) { const a = new THREE.Mesh(new THREE.ConeGeometry(0.25, 1.2, 6, 1, true), new THREE.MeshStandardMaterial({ color: [0xff7ab8, 0xffb347, 0xb48cff][i % 3], emissive: 0x220011, side: THREE.DoubleSide })); a.position.set((r() - 0.5) * 40, -2.5, (r() - 0.5) * 24); g.add(a); tickers.push(t => { a.scale.y = 1 + 0.25 * Math.sin(t * 2 + i); }); } },
  Fish: (g, r) => { for (let i = 0; i < 60; i++) { const f = new THREE.Mesh(new THREE.SphereGeometry(0.35, 8, 6).scale(2.2, 0.8, 0.5), new THREE.MeshStandardMaterial({ color: [0xffd23f, 0x3fd0ff, 0xff6b6b, 0xa0ff8f][i % 4], roughness: 0.4 })); const R = 6 + r() * 14, h = r() * 10 - 1, s = 0.2 + r() * 0.4, o = r() * 6.28; g.add(f); tickers.push(t => { const a = t * s + o; f.position.set(Math.cos(a) * R, h + Math.sin(t + i) * 0.5, Math.sin(a) * R * 0.6); f.rotation.y = -a; }); } },
  Seaweed: (g, r) => { for (let i = 0; i < 40; i++) { const blade = new THREE.Mesh(new THREE.PlaneGeometry(0.4, 5, 1, 8), new THREE.MeshStandardMaterial({ color: 0x2e8b57, side: THREE.DoubleSide, roughness: 0.8 })); const p = blade.geometry.attributes.position, base = Float32Array.from(p.array); blade.position.set((r() - 0.5) * 50, -1.5, (r() - 0.5) * 30); g.add(blade); tickers.push(t => { for (let k = 0; k < p.count; k++) { const y = base[k * 3 + 1] + 2.5; p.setX(k, base[k * 3] + Math.sin(t * 1.2 + y * 0.8 + i) * y * 0.12); } p.needsUpdate = true; }); } },
  Algae: (g, r) => { const N = 400, pos = new Float32Array(N * 3); for (let i = 0; i < N; i++) { pos[i * 3] = (r() - 0.5) * 60; pos[i * 3 + 1] = -3.8; pos[i * 3 + 2] = (r() - 0.5) * 40; } const geo = new THREE.BufferGeometry(); geo.setAttribute('position', new THREE.BufferAttribute(pos, 3)); g.add(new THREE.Points(geo, new THREE.PointsMaterial({ size: 0.35, color: 0x5fbf3f }))); },
  Mollusk: (g, r) => { for (let i = 0; i < 12; i++) { const s = new THREE.Mesh(new THREE.TorusKnotGeometry(0.4, 0.15, 40, 6, 2, 3), new THREE.MeshStandardMaterial({ color: 0xe8d2b0, roughness: 0.5 })); s.position.set((r() - 0.5) * 40, -3.4, (r() - 0.5) * 24); g.add(s); } },
  Jellyfish: (g, r) => { for (let i = 0; i < 14; i++) { const j = new THREE.Group(); const bell = new THREE.Mesh(new THREE.SphereGeometry(1, 20, 10, 0, Math.PI * 2, 0, Math.PI / 2), new THREE.MeshStandardMaterial({ color: 0xc8a8ff, emissive: 0x6a3cff, emissiveIntensity: 0.6, transparent: true, opacity: 0.6, side: THREE.DoubleSide })); j.add(bell); for (let k = 0; k < 8; k++) { const tl = new THREE.Mesh(new THREE.CylinderGeometry(0.02, 0.02, 2.5), new THREE.MeshBasicMaterial({ color: 0xd8c8ff, transparent: true, opacity: 0.5 })); tl.position.set(Math.cos(k) * 0.6, -1.3, Math.sin(k) * 0.6); j.add(tl); } const x = (r() - 0.5) * 40, z = (r() - 0.5) * 30, y0 = 2 + r() * 10; g.add(j); tickers.push(t => { j.position.set(x, y0 + Math.sin(t * 0.5 + i) * 1.5, z); j.scale.set(1 + 0.12 * Math.sin(t * 2 + i), 1, 1 + 0.12 * Math.sin(t * 2 + i)); }); } },
  Ocean: (g) => { const s = new THREE.Mesh(new THREE.PlaneGeometry(200, 200).rotateX(Math.PI / 2), new THREE.MeshBasicMaterial({ color: 0x3fa8c8, transparent: true, opacity: 0.25, side: THREE.DoubleSide })); s.position.y = 22; g.add(s); },
  Sea: () => {},
  Cave: () => {}, Glacier: (g, r) => { for (let i = 0; i < 18; i++) { const c = new THREE.Mesh(new THREE.ConeGeometry(0.3 + r() * 0.5, 2 + r() * 4, 5), new THREE.MeshStandardMaterial({ color: 0xdff6ff, roughness: 0.05, transparent: true, opacity: 0.8 })); c.rotation.x = Math.PI; c.position.set((r() - 0.5) * 12, 5.5, (r() - 0.5) * 30); g.add(c); } },
  // a crack in the wall to one side (in a cave the floor is the camera's way)
  Crevasse: (g) => { const c = new THREE.Mesh(new THREE.PlaneGeometry(0.8, 9), new THREE.MeshBasicMaterial({ color: 0x02080c, side: THREE.DoubleSide })); c.position.set(-7.6, 0, -6); c.rotation.y = Math.PI / 2; g.add(c); },
  Mineral: (g, r) => { for (let i = 0; i < 70; i++) { const c = new THREE.Mesh(new THREE.OctahedronGeometry(0.4 + r() * 1.4, 0).scale(0.6, 1.8, 0.6), new THREE.MeshStandardMaterial({ color: [0xb48cff, 0x7fe0ff, 0xffffff][i % 3], roughness: 0.05, metalness: 0.3, transparent: true, opacity: 0.85 })); const a = r() * 6.28, z = (r() - 0.5) * 30; c.position.set(Math.cos(a) * 7.5, Math.sin(a) * 5, z); c.lookAt(0, 0, z); c.rotateX(Math.PI / 2); g.add(c); } },
  Forest: (g, r) => { for (let i = 0; i < 70; i++) { const tr = new THREE.Group(); const h = 4 + r() * 6; const trunk = new THREE.Mesh(new THREE.CylinderGeometry(0.15, 0.3, h), MATERIALS.wood && mat(MATERIALS.wood)); trunk.position.y = h / 2 - 6; const crown = new THREE.Mesh(new THREE.ConeGeometry(1.4 + r(), h * 0.8, 7), new THREE.MeshStandardMaterial({ color: 0x2f6f3a, roughness: 0.9, flatShading: true })); crown.position.y = h - 4.5; tr.add(trunk, crown); tr.position.set((r() - 0.5) * 70, 0, (r() - 0.5) * 70); if (tr.position.length() > 5) g.add(tr); const ph = r() * 6; tickers.push(t => { tr.rotation.z = Math.sin(t * 1.1 + ph) * 0.03; }); } },
  Fungus: (g, r) => { for (let i = 0; i < 30; i++) { const m = new THREE.Group(); const st = new THREE.Mesh(new THREE.CylinderGeometry(0.06, 0.08, 0.5), new THREE.MeshStandardMaterial({ color: 0xeee6d8 })); const cap = new THREE.Mesh(new THREE.SphereGeometry(0.3, 12, 6, 0, Math.PI * 2, 0, Math.PI / 2), new THREE.MeshStandardMaterial({ color: 0xc0392b })); cap.position.y = 0.25; m.add(st, cap); m.position.set((r() - 0.5) * 40, -5.75, (r() - 0.5) * 40); g.add(m); } },
  Insect: (g, r) => { const N = 120, pos = new Float32Array(N * 3); const geo = new THREE.BufferGeometry(); geo.setAttribute('position', new THREE.BufferAttribute(pos, 3)); g.add(new THREE.Points(geo, new THREE.PointsMaterial({ size: 0.12, color: 0x202020 }))); const o = Array.from({ length: N }, () => [r() * 6.28, r() * 30 - 15, r() * 30 - 15]); tickers.push(t => { for (let i = 0; i < N; i++) { pos[i * 3] = o[i][1] + Math.sin(t * 3 + o[i][0]) * 1.5; pos[i * 3 + 1] = -3 + Math.sin(t * 5 + i) * 0.8; pos[i * 3 + 2] = o[i][2] + Math.cos(t * 2.5 + o[i][0]) * 1.5; } geo.attributes.position.needsUpdate = true; }); },
  Butterfly: (g, r) => { for (let i = 0; i < 16; i++) { const b = new THREE.Group(); const w = new THREE.MeshStandardMaterial({ color: [0xffa31a, 0x3fb0ff, 0xffe14f][i % 3], side: THREE.DoubleSide }); const L = new THREE.Mesh(new THREE.PlaneGeometry(0.5, 0.4), w), R = L.clone(); L.position.x = -0.25; R.position.x = 0.25; b.add(L, R); g.add(b); const x0 = (r() - 0.5) * 30, z0 = (r() - 0.5) * 30, ph = r() * 6; tickers.push(t => { b.position.set(x0 + Math.sin(t * 0.4 + ph) * 4, -2 + Math.sin(t * 0.9 + ph), z0 + Math.cos(t * 0.3 + ph) * 4); L.rotation.y = Math.sin(t * 12 + ph) * 0.9; R.rotation.y = -L.rotation.y; }); } },
  Spider: (g, r) => { for (let i = 0; i < 6; i++) { const web = new THREE.Mesh(new THREE.RingGeometry(0.2, 1.6, 12, 5), new THREE.MeshBasicMaterial({ color: 0xdddddd, wireframe: true, transparent: true, opacity: 0.5 })); web.position.set((r() - 0.5) * 30, -2 + r() * 3, (r() - 0.5) * 30); g.add(web); } },
  Desert: () => {}, Dune: (g, r) => { for (let i = 0; i < 9; i++) { const d = new THREE.Mesh(new THREE.SphereGeometry(8 + r() * 6, 24, 12, 0, Math.PI * 2, 0, Math.PI / 2).scale(1.6, 0.35, 0.8), mat(MATERIALS.sand, { flatShading: true })); d.position.set((r() - 0.5) * 90, -3, (r() - 0.5) * 70); g.add(d); } },
  Volcano: (g) => { const cone = new THREE.Mesh(new THREE.CylinderGeometry(3, 22, 18, 40, 1, true), mat(MATERIALS.rock, { flatShading: true, side: THREE.DoubleSide })); cone.position.set(0, 3, -20); const lava = new THREE.Mesh(new THREE.CircleGeometry(3, 24).rotateX(-Math.PI / 2), new THREE.MeshBasicMaterial({ color: 0xff5a1a })); lava.position.set(0, 11.9, -20); g.add(cone, lava); const glow = new THREE.PointLight(0xff5a1a, 400, 60, 1.6); glow.position.set(0, 15, -20); const key = new THREE.DirectionalLight(0xff8a50, 0.8); key.position.set(10, 20, 20); g.add(glow, key, new THREE.HemisphereLight(0x3a2a40, 0x200800, 0.5));
    const N = 300, pos = new Float32Array(N * 3), geo = new THREE.BufferGeometry(); geo.setAttribute('position', new THREE.BufferAttribute(pos, 3)); g.add(new THREE.Points(geo, new THREE.PointsMaterial({ size: 0.35, color: 0xffa040, transparent: true, opacity: 0.85, depthWrite: false })));
    tickers.push(t => { lava.material.color.setHSL(0.04, 1, 0.45 + 0.1 * Math.sin(t * 3)); glow.intensity = 320 + 120 * Math.sin(t * 4.1); for (let i = 0; i < N; i++) { const k = (t * 0.25 + i / N) % 1; pos[i * 3] = Math.sin(i * 12.9) * (1 + 6 * k); pos[i * 3 + 1] = 12 + 22 * k; pos[i * 3 + 2] = -20 + Math.cos(i * 7.3) * (1 + 6 * k); } geo.attributes.position.needsUpdate = true; }); },
};
function coral(r, x, z) {
  const grp = new THREE.Group(); const col = [0xff7f50, 0xff4fa3, 0xffd23f, 0x9b6bff, 0x4fe3c1][Math.floor(r() * 5)];
  const m = new THREE.MeshStandardMaterial({ color: col, roughness: 0.7, emissive: col, emissiveIntensity: 0.12 });
  const branch = (p, dir, len, depth) => { if (depth > 3) return; const end = p.clone().addScaledVector(dir, len); const c = new THREE.Mesh(new THREE.CylinderGeometry(0.08 * (4 - depth), 0.1 * (4 - depth), len, 5), m); c.position.copy(p).lerp(end, 0.5); c.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), dir); grp.add(c);
    for (let k = 0; k < 2; k++) branch(end, dir.clone().add(new THREE.Vector3(r() - 0.5, 0.4, r() - 0.5)).normalize(), len * 0.7, depth + 1); };
  branch(new THREE.Vector3(x, -4, z), new THREE.Vector3(0, 1, 0), 1.6 + r(), 0);
  return grp;
}

// ---- build a recipe --------------------------------------------------------------------------------------------------
let data = null;
async function build(id) {
  data ??= await fetch('./model/anymap.json').then(r => r.json()).catch(() => null);
  const recipes = data?.recipes ?? [];
  const recipe = recipes.find(x => x.id === id) ?? recipes.find(x => !x.built) ?? recipes[0];
  if (!recipe) { $('sim-name').textContent = 'NO RECIPES (make -C sherlock anymap)'; return; }
  scene = new THREE.Scene(); tickers = []; camera.clear();
  const r = rng(seed), n = noise2(seed);
  const parts = recipe.parts;
  const matId = parts.find(p => MATERIALS[p] && !(p === 'water' && parts.some(q => MATERIALS[q] && q !== 'water'))) ?? parts.find(p => MATERIALS[p]) ?? 'rock';
  const fluid = parts.includes('water') ? MATERIALS.water : parts.includes('air') ? MATERIALS.air : null;
  const m = MATERIALS[matId];
  const shape = parts.find(p => SHAPES.includes(p)) ?? 'volume', flow = parts.find(p => FLOWS.includes(p)) ?? 'still';
  const fogColor = (fluid ?? m).fog;
  scene.background = new THREE.Color(fogColor);
  scene.fog = new THREE.FogExp2(fogColor, fluid?.under ? 0.035 : shape === 'cave' || shape === 'tube' ? 0.03 : 0.012);
  const world = new THREE.Group();
  world.add(buildShape(shape, fluid?.under && shape === 'surface' ? { ...m, color: 0xb8a58a } : m, r, n));
  const fl = buildFlow(flow, fluid ?? m, r); if (fl) world.add(fl);
  for (const l of parts.filter(p => LIGHTS.includes(p))) buildLight(l, world, fluid ?? m);
  const drawn = [], undrawn = [];
  for (const c of recipe.shows) { if (ACTORS[c]) { ACTORS[c](world, r); drawn.push(c); } else undrawn.push(c); }
  const unknownParts = parts.filter(p => !MATERIALS[p] && !SHAPES.includes(p) && !FLOWS.includes(p) && !LIGHTS.includes(p));
  scene.add(world);
  // the HUD: what the recipe is, what Lean says it opens, and what is drawn or not yet
  $('sim-name').textContent = recipe.id.replace('-', ' ').toUpperCase();
  // a recipe the machine already builds (ISS-155: "the built recipes' actors ... link, or share"): its scene, one press away
  const sceneUrl = id => (/\.html/.test(id) ? `./${id}` : `./index.html#voyage=${id.split('/')[0]}${id.includes('/') ? `&${id.split('/')[1]}=1` : ''}${recipe.id === 'river' ? '&kc=river' : ''}`);
  $('sim-sub').innerHTML = `${parts.join(' + ')}${recipe.built ? ` · built as a scene of its own: <a class="sim-built" href="${sceneUrl(recipe.built)}">${recipe.built} ▸</a>` : ''}`;
  $('sim-hud').textContent = [`OPENS ${recipe.opens} OPENCYC CLASSES`, recipe.reaches.length ? `REACHES ${recipe.reaches.join(', ')}` : '',
    `DRAWN ${drawn.join(', ') || 'none'}`, undrawn.length ? `NOT DRAWN YET ${undrawn.join(', ')}` : '', unknownParts.length ? `NO RENDERER ${unknownParts.join(', ')}` : ''].filter(Boolean).join('\n');
  document.body.dataset.recipe = recipe.id;
  document.body.dataset.drawn = drawn.join(' ');
  for (const b of document.querySelectorAll('#sim-recipes button')) b.classList.toggle('off', b.dataset.recipe !== recipe.id);
  const q = new URLSearchParams(location.search); q.set('recipe', recipe.id); q.set('seed', String(seed)); if (fx.mode !== 'none') q.set('fx', fx.mode); else q.delete('fx'); history.replaceState(null, '', `?${q}`);
  window.sim = { recipe: recipe.id, drawn, undrawn, unknownParts, fx: fx.mode, ready: true };
}

fetch('./model/anymap.json').then(r => r.json()).then(d => {
  data = d;
  $('sim-recipes').innerHTML = d.recipes.map(x => `<button type="button" data-recipe="${x.id}" title="${x.parts.join(' + ')} → ${x.shows.join(', ')}; opens ${x.opens} classes${x.built ? `; built: ${x.built}` : ''}">${x.id.replace('-', ' ').toUpperCase()}${x.built ? ' ✓' : ''}</button>`).join('');
  $('sim-recipes').addEventListener('click', e => { const b = e.target.closest('[data-recipe]'); if (b) build(b.dataset.recipe); });
  build(params.get('recipe'));
}).catch(() => build(params.get('recipe')));
const fxSelect = $('sim-fx');
fxSelect.innerHTML = FX_MODES.map(([id, label, title]) => `<option value="${id}" title="${title}">FX: ${label}</option>`).join('');
fxSelect.value = fx.mode;
fxSelect.addEventListener('change', () => { if (!askFlash(fxSelect.value)) { fxSelect.value = fx.mode; return; } fx.set(fxSelect.value); const q = new URLSearchParams(location.search); if (fx.mode !== 'none') q.set('fx', fx.mode); else q.delete('fx'); history.replaceState(null, '', `?${q}`); window.sim = { ...window.sim, fx: fx.mode }; });
$('sim-seed').addEventListener('click', () => { seed = (seed * 7919 + 13) % 100000; build(document.body.dataset.recipe); });
$('sim-pause').addEventListener('click', e => { paused = !paused; e.target.classList.toggle('off', !paused); e.target.textContent = paused ? 'PLAY ▸' : 'PAUSE ❚❚'; });

const clock = new THREE.Clock();
let t = 0;
renderer.setAnimationLoop(() => {
  const dt = Math.min(0.05, clock.getDelta());
  if (!paused) { t += dt; for (const f of tickers) f(t, dt); }
  controls.update();
  fx.render(t);
});
