// voyage.js: THE VOYAGE (voyage.html; ISS-127): the Fantastic Voyage the author asked for on 21 Nov. The whole
// body's arterial tree seen from outside; a flight plan A -> (C) -> B flown inside the vessels on autopilot, with
// a manual detour (WASD or arrows, drag to look; R back on the plan); at the end the zoom operator shrinks the
// ship (σ 8 -> 5) into the microcirculation's cathedrals: the arterioles, the capillary bed of the place (the
// alveoli's honeycomb, a glomerulus, the gut's villi, a fingertip's loops, the brain's capillaries among neurons),
// and the inside of a cell (the cytoskeleton's girders, a mitochondrion, the nucleus). A HUD over it all
// (Sherlock's lines, a spacecraft's tapes): the heading, the plan, the vessel, the scale.
// The anatomy is data (voyage-body.js: sourced, simplified); the branching a rule (simulated); the look
// interpretive. URL: ?from=heart&to=brain&via=lung-l&sigma=8&view=inside&fluor=1

import * as THREE from 'three';
import { PLACES, SCALES, TOTALS, VESSELS, flightPlan, legs, treeTotals, generations } from './voyage-body.js';
import { SENSATIONS, sensationOf, pingHz, HOMUNCULUS } from './bodymap-data.js';
import { midiOutSetting, buoyMessage, BUOY_CHANNEL } from './midi-out.js';

const $ = id => document.getElementById(id);
const P = k => new THREE.Vector3(...PLACES[k].p);
const seeded = seed => { let s = seed >>> 0; return () => (s = (Math.imul(s, 1664525) + 1013904223) >>> 0) / 4294967296; };
const params = new URLSearchParams(location.search);
// in the cockpit (?embed=1: the MAGICAL TRIP's last chamber): the picture only, the cockpit's HUD over it
if (params.get('embed') === '1') document.body.classList.add('vy-embed');
const PALETTE = {
  normal: { bg: '#07020a', wall: [150, 30, 45], membrane: [255, 120, 140], nucleus: [110, 30, 90], cell: '#d0283a', glow: '#ff6b7a', vein: '#4d7cff' },
  fluor: { bg: '#000000', wall: [10, 40, 30], membrane: [60, 255, 160], nucleus: [40, 90, 255], cell: '#ff3df5', glow: '#5effb0', vein: '#3fd0ff' },
};

// ---------------------------------------------------------------- the renderer
const canvas = $('vy-view');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, logarithmicDepthBuffer: true }); // YOU at 2 µm in a 25 mm aorta: a near plane a million times closer than the far
const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(70, 1, 0.00005, 20);
const ambient = new THREE.AmbientLight('#ffffff', 0.35);
const lamp = new THREE.PointLight('#ffffff', 2.2, 0, 1.2);
scene.add(ambient, lamp);
function resize() {
  const w = innerWidth, h = innerHeight;
  renderer.setPixelRatio(Math.min(2, devicePixelRatio || 1));
  renderer.setSize(w, h, false);
  camera.aspect = w / h;
  camera.updateProjectionMatrix();
}
addEventListener('resize', resize);
resize();

const state = { plan: [], from: 'heart', via: '', to: 'brain', view: 'outside', sigma: 8, fluor: false, u: 0, speed: 0.05,
  manual: false, off: new THREE.Vector2(), look: new THREE.Vector2(), arrived: false, bedTime: 0, travelled: 0, youLog: 0, youShown: 0 };
// YOU (ISS-127; the author, 1 Dec: "if im in an artery, can i make the vessel and me smaller, that then makes the chamber
// huge"): the ship's own size anywhere in the vessels, 2 mm to 2 µm (youLog 0 to 3, ten times a step). Shrunk, it
// moves fewer metres but as many of its own lengths, the red cells come to their real size (7.5 µm across: discs larger
// than the ship, as in the film) and the vessel is a cavern. Interpretive: the size is ours to choose; the cells' and
// vessels' sizes are real.
const YOU0 = 0.002, RBC_R = 3.75e-6;
const youLen = (log = state.youShown) => YOU0 * Math.pow(10, -log);
const fmtLen = m => (m >= 1e-3 ? `${(m * 1e3).toFixed(m >= 1e-2 ? 0 : 1)} mm` : `${(m * 1e6).toFixed(m >= 1e-5 ? 0 : 1)} µm`);
const logLerp = (a, b, k) => Math.exp(Math.log(a) * (1 - k) + Math.log(b) * k);
// a red cell as drawn: enlarged at full size to be seen (as it always was), the enlargement shrinking with you, real
// (3.75 µm across the half) from about 7 µm down; the HUD says when it is drawn larger than it is
const cellDrawn = (r, len) => Math.max(RBC_R, Math.min(r * 0.04, 0.0003) * (len / YOU0)); // at full size about 80× (0.3 mm), so they are seen, not a wall of them

// a wall texture: endothelial cells (Voronoi plates with an oval nucleus), painted per palette, and its relief (the
// author, 1 Dec, after the 1966 stills: "more detail on the wall ... 3D walls themselves that match the OpenStax docs"):
// OpenStax A&P 20.1, the tunica intima's endothelium, simple squamous cells, flat, polygonal, drawn out along the flow,
// each nucleus bulging into the lumen, the borders grooved. The relief a normal map (lit, not displaced).
function wallTexture(pal, seed = 7) {
  const N = 512, rand = seeded(seed);
  const height = new Float32Array(N * N);
  const c = document.createElement('canvas');
  c.width = c.height = N;
  const g = c.getContext('2d');
  const img = g.createImageData(N, N);
  const pts = Array.from({ length: 64 }, () => [rand() * N, rand() * N, 0.55 + 0.4 * rand()]);
  for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
    let d1 = 1e9, d2 = 1e9, best = 0;
    for (let k = 0; k < pts.length; k++) {
      let dx = Math.abs(x - pts[k][0]), dy = Math.abs(y - pts[k][1]);
      dx = Math.min(dx, N - dx); dy = Math.min(dy, N - dy) * 1.8;
      const d = Math.hypot(dx, dy);
      if (d < d1) { d2 = d1; d1 = d; best = k; } else if (d < d2) d2 = d;
    }
    const edge = Math.max(0, 1 - (d2 - d1) / 6);
    const nuc = d1 < 12 * pts[best][2] ? 1 : 0;
    const dome = Math.exp(-((d1 / (13 * pts[best][2])) ** 2));
    height[y * N + x] = 0.35 * Math.min(1, (d2 - d1) / 10) + 0.65 * dome - 0.25 * edge;
    const m = (a, b, t) => a + (b - a) * t;
    const col = pal.wall.map((v, i) => m(m(v, pal.nucleus[i], nuc * 0.8), pal.membrane[i], edge));
    const o = 4 * (y * N + x);
    img.data[o] = col[0]; img.data[o + 1] = col[1]; img.data[o + 2] = col[2]; img.data[o + 3] = 255;
  }
  g.putImageData(img, 0, 0);
  const t = new THREE.CanvasTexture(c);
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.colorSpace = THREE.SRGBColorSpace;
  t.anisotropy = 8;
  // the normal map from the height field (wrapped differences)
  const nc = document.createElement('canvas'); nc.width = nc.height = N;
  const ng = nc.getContext('2d'), ni = ng.createImageData(N, N), H = (x, y) => height[((y + N) % N) * N + ((x + N) % N)];
  for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
    const dx = (H(x + 1, y) - H(x - 1, y)) * 6, dy = (H(x, y + 1) - H(x, y - 1)) * 6, l = Math.hypot(dx, dy, 1), o = 4 * (y * N + x);
    ni.data[o] = 128 + 127 * (-dx / l); ni.data[o + 1] = 128 + 127 * (dy / l); ni.data[o + 2] = 128 + 127 * (1 / l); ni.data[o + 3] = 255;
  }
  ng.putImageData(ni, 0, 0);
  const nt = new THREE.CanvasTexture(nc);
  nt.wrapS = nt.wrapT = THREE.RepeatWrapping;
  nt.anisotropy = 8;
  t.userData.normal = nt;
  return t;
}

// ---------------------------------------------------------------- the outside: the body and its tree
const outside = new THREE.Group();
scene.add(outside);
const bodyMat = new THREE.MeshBasicMaterial({ color: '#5ee7ff', wireframe: true, transparent: true, opacity: 0.05 });
const bodyCapsules = [];
for (const [g, pos, s] of [
  [new THREE.SphereGeometry(0.1, 18, 14), [0, 1.66, 0.02], [0.9, 1.1, 1]],
  [new THREE.CapsuleGeometry(0.15, 0.42, 6, 16), [0, 1.22, 0], [1.1, 1, 0.65]],
  [new THREE.CapsuleGeometry(0.045, 0.62, 4, 10), [0.22, 1.12, 0], [1, 1, 1]], [new THREE.CapsuleGeometry(0.045, 0.62, 4, 10), [-0.22, 1.12, 0], [1, 1, 1]],
  [new THREE.CapsuleGeometry(0.07, 0.8, 4, 12), [0.09, 0.45, 0], [1, 1, 1]], [new THREE.CapsuleGeometry(0.07, 0.8, 4, 12), [-0.09, 0.45, 0], [1, 1, 1]],
]) {
  const m = new THREE.Mesh(g, bodyMat);
  m.position.set(...pos); m.scale.set(...s);
  if (Math.abs(pos[0]) === 0.22) m.rotation.z = Math.sign(pos[0]) * 0.12;
  outside.add(m);
  bodyCapsules.push(m);
}
// the real body round the tree (BodyParts3D: the skin a shell, the skeleton, the organs, the brain; anatomy3d.js);
// the capsules stay if it cannot load
const anatomy = { loaded: false, parts: {} };
import('./anatomy3d.js').then(async ({ loadAnatomy, ANATOMY_CREDIT }) => {
  const { root, parts } = await loadAnatomy();
  outside.add(root);
  for (const m of bodyCapsules) m.visible = false;
  anatomy.loaded = true;
  anatomy.parts = parts;
  if ($('vy-anatomy')) $('vy-anatomy').textContent = ANATOMY_CREDIT;
}).catch(() => { /* the capsules */ });

// SHERLOCK'S GLASSES (the chats' sherlock-glasses, 20 Nov: "the glasses display in Sherlock"): words beside what is
// looked at. In the outside view each organ BodyParts3D gives is named where it is, with its height in the body and
// its size, measured from the model (sourced as anatomy; the look interpretive).
const GLASSES = ['heart', 'left lung', 'right lung', 'liver', 'stomach', 'small intestine', 'large intestine', 'left kidney', 'right kidney',
  'urinary bladder', 'brain', 'cerebellum', 'left postcentral gyrus', 'aorta', 'left femur', 'right tibia'];
const glassesBox = new THREE.Box3(), glassesV = new THREE.Vector3(), glassesSize = new THREE.Vector3();
function drawGlasses() {
  const layer = $('vy-glasses');
  if (!layer) return;
  const on = $('vy-glasses-on')?.checked && state.view === 'outside' && !bedOf() && anatomy.loaded;
  layer.hidden = !on;
  if (!on) return;
  const found = [];
  for (const name of GLASSES) {
    const m = anatomy.parts[name];
    if (!m) continue;
    m.updateWorldMatrix(true, false);
    glassesBox.setFromObject(m);
    glassesBox.getCenter(glassesV);
    glassesBox.getSize(glassesSize);
    const height = glassesV.y, size = Math.max(glassesSize.x, glassesSize.y, glassesSize.z);
    const p = glassesV.clone().project(camera);
    if (p.z > 1 || Math.abs(p.x) > 0.95 || Math.abs(p.y) > 0.95) continue;
    found.push({ name, height, size, x: (p.x + 1) / 2 * innerWidth, y: (1 - p.y) / 2 * innerHeight, side: p.x < 0 ? -1 : 1 });
  }
  // the words stacked down each side, never on each other: a column per side, in the organs' order top to bottom
  const lines = [], tags = [];
  for (const side of [-1, 1]) {
    const col = found.filter(f => f.side === side).sort((a, b) => a.y - b.y);
    const cx = side < 0 ? Math.min(...col.map(f => f.x), innerWidth) - 90 : Math.max(...col.map(f => f.x), 0) + 90;
    let last = -Infinity;
    for (const f of col) {
      const ty = Math.max(f.y - 14, last + 34);
      last = ty;
      lines.push(`<line x1="${f.x}" y1="${f.y}" x2="${cx}" y2="${ty + 8}"/><circle cx="${f.x}" cy="${f.y}" r="2.5"/>`);
      tags.push(`<div class="vy-g-tag" style="left:${side < 0 ? cx - 194 : cx + 4}px;top:${ty - 4}px;text-align:${side < 0 ? 'right' : 'left'}"><b>${f.name}</b><br>${(f.height * 100).toFixed(0)} cm up · ${(f.size * 100).toFixed(1)} cm</div>`);
    }
  }
  layer.innerHTML = `<svg class="vy-g-lines" viewBox="0 0 ${innerWidth} ${innerHeight}">${lines.join('')}</svg>${tags.join('')}`;
  layer.dataset.count = String(tags.length);
}
const vesselMeshes = [];
for (const [a, b, d] of VESSELS) {
  const pulmonary = a === 'pulmonary-trunk' || b === 'pulmonary-trunk';
  const curve = new THREE.LineCurve3(P(a), P(b));
  const mesh = new THREE.Mesh(new THREE.TubeGeometry(curve, 2, Math.max(0.002, d / 2000) * 1.6, 10, false),
    new THREE.MeshStandardMaterial({ color: pulmonary ? '#4d7cff' : '#e0283a', emissive: pulmonary ? '#16226a' : '#5a0a12', roughness: 0.5 }));
  mesh.userData = { pulmonary };
  vesselMeshes.push(mesh);
  outside.add(mesh);
}
// below the named vessels the tree goes on by Murray's law: drawn for seven generations, then a glow (the beds)
const twigs = (() => {
  const rand = seeded(11), verts = [], cols = [];
  const ends = Object.entries(PLACES).filter(([, p]) => p.kind === 'organ').map(([k]) => k);
  const dirOf = k => { const v = VESSELS.find(([, b]) => b === k); return P(k).sub(P(v[0])).normalize(); };
  for (const k of ends) {
    const grow = (o, dir, len, gen) => {
      if (gen > 7) return;
      for (let s = 0; s < 2; s++) {
        const d = dir.clone().add(new THREE.Vector3(rand() - 0.5, rand() - 0.5, rand() - 0.5).multiplyScalar(1.1)).normalize();
        const e = o.clone().addScaledVector(d, len);
        verts.push(o.x, o.y, o.z, e.x, e.y, e.z);
        const t = gen / 7;
        cols.push(1, 0.25 + 0.5 * t, 0.3 + 0.6 * t, 1, 0.25 + 0.5 * t, 0.3 + 0.6 * t);
        grow(e, d, len * 0.72, gen + 1);
      }
    };
    grow(P(k), dirOf(k), 0.035, 1);
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(verts, 3));
  g.setAttribute('color', new THREE.Float32BufferAttribute(cols, 3));
  return new THREE.LineSegments(g, new THREE.LineBasicMaterial({ vertexColors: true, transparent: true, opacity: 0.55 }));
})();
outside.add(twigs);
const routeLine = new THREE.Mesh(new THREE.BufferGeometry(), new THREE.MeshBasicMaterial({ color: '#5ee7ff', transparent: true, opacity: 0.85 }));
const ship = new THREE.Mesh(new THREE.SphereGeometry(0.012, 12, 10), new THREE.MeshBasicMaterial({ color: '#ffd166' }));
outside.add(routeLine, ship);

// ---------------------------------------------------------------- inside: the vessel along the plan
const inside = new THREE.Group();
scene.add(inside);
let curve = null, radii = [], tube = null, tubeMat = null, cells = null, bubbles = null;
// a bubble: a bright rim, clear inside
let bubbleTex = null;
function bubbleSprite() {
  if (bubbleTex) return bubbleTex;
  const c = document.createElement('canvas'); c.width = c.height = 64;
  const x = c.getContext('2d'), g = x.createRadialGradient(32, 32, 4, 32, 32, 30);
  g.addColorStop(0, 'rgba(255,255,255,0.05)'); g.addColorStop(0.7, 'rgba(255,255,255,0.25)'); g.addColorStop(0.88, 'rgba(255,255,255,1)'); g.addColorStop(1, 'rgba(255,255,255,0)');
  x.fillStyle = g; x.beginPath(); x.arc(32, 32, 31, 0, 6.283); x.fill();
  x.fillStyle = 'rgba(255,255,255,0.9)'; x.beginPath(); x.arc(24, 22, 4, 0, 6.283); x.fill();
  return (bubbleTex = new THREE.CanvasTexture(c));
}
const CELLS = 260;
const cellGeo = new THREE.SphereGeometry(1, 14, 8);
cellGeo.scale(1, 0.32, 1);
// the section is not round (the author, 1 Dec: "not just round but squashed shape"): wider than tall, a flatter floor;
// AX and AY the half-widths in radii; side and up from the same frame for the wall, the ship, the cells and the bubbles
const AX = 1.2, AY = 0.74;
function frameAt(u) {
  const tan = curve.getTangentAt(u);
  const side = Math.abs(tan.y) > 0.995 ? new THREE.Vector3(1, 0, 0) : new THREE.Vector3().crossVectors(tan, up).normalize();
  return { tan, side, upv: new THREE.Vector3().crossVectors(side, tan).normalize() };
}
// THE JOINS (the author: "do the same to the larger joins ... with that web like fabric"; the 1966 stills): where two
// vessels meet the way opens into a chamber, a third wider (the heart, where the plan starts, twice), its walls hung
// with veils of fibre (joinWebs)
const JOIN_W = 0.18;
function joinBulge(u) {
  const n = radii.length;
  if (n < 2) return 1;
  let b = 1;
  for (let i = 0; i < n - 1; i++) {
    const heart = i === 0 && /heart/.test(state.plan[0] ?? '');
    if (i === 0 && !heart) continue;
    const w = JOIN_W / (n - 1), d = (u - i / (n - 1)) / w;
    b += (heart ? 1 : 0.33) * Math.exp(-d * d);
  }
  return b;
}
function radiusAt(u) {
  if (!radii.length) return 0.005;
  const f = u * (radii.length - 1), i = Math.min(radii.length - 2, Math.floor(f)), s = f - i, e = s * s * (3 - 2 * s);
  return (radii[i] + (radii[i + 1] - radii[i]) * e) * joinBulge(u);
}
// a point on the wall's section: (u, the angle round, the fraction of the way out)
function sectionPoint(u, th, rho) {
  const c = curve.getPointAt(u), r = radiusAt(u), { side, upv } = frameAt(u);
  return c.addScaledVector(side, Math.cos(th) * rho * r * AX).addScaledVector(upv, Math.sin(th) * rho * r * AY);
}
// the veils at the joins: curtains of fine fibre along the chamber's walls, the middle kept clear, dark rings caught in
// them (cells), as the 1966 film's (the reticular fibres of connective tissue, OpenStax 4.3, are the nearest real thing:
// interpretive); at the heart its own fabric, the trabeculae and the chordae tendineae (OpenStax 19.1: sourced)
let ringTex = null;
function joinWebs(pal) {
  const n = radii.length;
  if (n < 2) return;
  const rand = seeded(11 + n), fibres = [], rings = [];
  for (let i = 0; i < n - 1; i++) {
    const heart = i === 0 && /heart/.test(state.plan[0] ?? '');
    if (i === 0 && !heart) continue;
    const u0 = i / (n - 1), w = JOIN_W / (n - 1), veils = heart ? 14 : 8;
    for (let v = 0; v < veils; v++) {
      const uc = Math.max(0.002, Math.min(0.998, u0 + (rand() * 2 - 1) * w * 1.1));
      const thc = rand() * Math.PI * 2, span = 0.7 + rand() * 0.9; // a chord no closer to the axis than cos(span/2)
      const strands = heart ? 10 : 16;
      let prev = null;
      for (let s = 0; s < strands; s++) {
        const us = Math.max(0.001, Math.min(0.999, uc + (s / strands - 0.5) * w * 0.5 + (rand() - 0.5) * w * 0.05));
        const a = thc - span / 2 + (rand() - 0.5) * 0.15, b = thc + span / 2 + (rand() - 0.5) * 0.15;
        const A = sectionPoint(us, a, 0.98), B = sectionPoint(Math.max(0.001, Math.min(0.999, us + (rand() - 0.5) * w * 0.15)), b, 0.98);
        const mid = sectionPoint(us, thc, 0.98), tan = curve.getTangentAt(us), rs = radiusAt(us);
        const pts = [];
        for (let k = 0; k <= 16; k++) {
          const f = k / 16, P = A.clone().lerp(B, f);
          // a sag toward the wall and a waver, so a strand hangs rather than ruled
          P.lerp(mid, 0.25 * Math.sin(Math.PI * f));
          P.addScaledVector(tan, (rand() - 0.5) * rs * 0.04);
          pts.push(P);
        }
        for (let k = 0; k < 16; k++) fibres.push(pts[k], pts[k + 1]);
        if (prev) for (let k = 2; k < 15; k += 3) if (rand() < 0.6) fibres.push(prev[k], pts[k + (rand() < 0.5 ? 1 : -1)]);
        if (rand() < (heart ? 0.15 : 0.35)) rings.push(pts[2 + Math.floor(rand() * 12)]);
        prev = pts;
      }
    }
  }
  if (!fibres.length) { inside.userData.web = { fibres: 0, rings: 0 }; return; }
  const fg = new THREE.BufferGeometry().setFromPoints(fibres);
  const web = new THREE.LineSegments(fg, new THREE.LineBasicMaterial({ color: new THREE.Color(...pal.membrane.map(x => Math.min(255, x + 90) / 255)),
    transparent: true, opacity: 0.55, depthWrite: false }));
  web.frustumCulled = false;
  inside.add(web);
  if (!ringTex) {
    const c = document.createElement('canvas'); c.width = c.height = 64;
    const x = c.getContext('2d'); x.strokeStyle = 'rgba(20,6,12,0.95)'; x.lineWidth = 7; x.beginPath(); x.arc(32, 32, 22, 0, 6.283); x.stroke();
    x.fillStyle = 'rgba(20,6,12,0.5)'; x.beginPath(); x.arc(32, 32, 8, 0, 6.283); x.fill();
    ringTex = new THREE.CanvasTexture(c);
  }
  if (rings.length) {
    const ringPts = new THREE.Points(new THREE.BufferGeometry().setFromPoints(rings), new THREE.PointsMaterial({ map: ringTex, size: radii[0] * 0.08, transparent: true, depthWrite: false, sizeAttenuation: true }));
    ringPts.frustumCulled = false;
    inside.add(ringPts);
  }
  inside.userData.web = { fibres: fibres.length / 2, rings: rings.length };
}
function buildPlan() {
  const plan = flightPlan(state.from, state.to, state.via || null);
  if (!plan) throw new Error('voyage: no way');
  state.plan = plan;
  // the points; a leg flown back the way it came is offset a little, so the curve has no cusp
  const pts = plan.map((k, i) => {
    const v = P(k);
    if (i > 0 && i + 1 < plan.length && plan[i - 1] === plan[i + 1]) v.add(new THREE.Vector3(0.006, 0, 0.006));
    if (plan.slice(0, i).includes(k)) v.add(new THREE.Vector3(-0.004, 0.003, 0));
    return v;
  });
  curve = new THREE.CatmullRomCurve3(pts, false, 'centripetal');
  const L = legs(plan);
  radii = [];
  for (let i = 0; i < plan.length; i++) {
    const near = [L.legs[i - 1]?.d, L.legs[i]?.d].filter(Boolean);
    radii.push(Math.max(...near) / 2000);
  }
  state.length = curve.getLength();
  // the tube, its radius following the vessels
  inside.clear();
  const SEG = Math.max(240, Math.round(state.length * 500)), RAD = 40;
  const g = new THREE.TubeGeometry(curve, SEG, 1, RAD, false);
  const pos = g.attributes.position;
  for (let i = 0; i <= SEG; i++) {
    const u = i / SEG, c = curve.getPointAt(u), r = radiusAt(u), { side, upv } = frameAt(u);
    // the squash breathes a little along the way, and the wall is not a perfect curve
    const ax = AX * (1 + 0.05 * Math.sin(i * 0.05)), ay = AY * (1 + 0.06 * Math.cos(i * 0.037));
    for (let j = 0; j <= RAD; j++) {
      const k = i * (RAD + 1) + j, th = (j / RAD) * Math.PI * 2, wob = 1 + 0.035 * Math.sin(3 * th + i * 0.7) + 0.02 * Math.sin(5 * th - i * 0.31); // whole turns: the ring closes
      pos.setXYZ(k, c.x + (side.x * Math.cos(th) * ax + upv.x * Math.sin(th) * ay) * r * wob, c.y + (side.y * Math.cos(th) * ax + upv.y * Math.sin(th) * ay) * r * wob,
        c.z + (side.z * Math.cos(th) * ax + upv.z * Math.sin(th) * ay) * r * wob);
    }
  }
  g.computeVertexNormals();
  // the seam (the author: "you see the join, normally on top, now on left"): the ring's first and last vertex are one
  // point, their normals averaged so the light has no line
  { const nrm = g.attributes.normal, a = new THREE.Vector3(), b = new THREE.Vector3();
    for (let i = 0; i <= SEG; i++) { const k0 = i * (RAD + 1), k1 = k0 + RAD; a.fromBufferAttribute(nrm, k0).add(b.fromBufferAttribute(nrm, k1)).normalize(); nrm.setXYZ(k0, a.x, a.y, a.z); nrm.setXYZ(k1, a.x, a.y, a.z); } }
  const pal = PALETTE[state.fluor ? 'fluor' : 'normal'];
  const map = wallTexture(pal);
  map.repeat.set(Math.max(8, Math.round(state.length * 120)), 4);
  map.userData.normal.repeat.copy(map.repeat);
  tubeMat = new THREE.MeshStandardMaterial({ map, normalMap: map.userData.normal, normalScale: new THREE.Vector2(1.6, 1.6), side: THREE.DoubleSide, roughness: 0.55,
    emissive: new THREE.Color(pal.glow), emissiveIntensity: 0.08 });
  tube = new THREE.Mesh(g, tubeMat);
  inside.add(tube);
  cells = new THREE.InstancedMesh(cellGeo, new THREE.MeshStandardMaterial({ color: pal.cell, roughness: 0.4, emissive: pal.cell, emissiveIntensity: 0.15 }), CELLS);
  cells.userData.seeds = Array.from({ length: CELLS }, (_, k) => ({ u: Math.random(), a: Math.random() * 6.283, r: Math.random(), spin: Math.random() * 6.283 }));
  cells.frustumCulled = false; // they move round the ship: the bounds measured once would cull them
  inside.add(cells);
  // FLOW BUBBLES: the blood's flow made visible, carried in the vessel's laminar profile (Poiseuille: fastest on the
  // axis, still at the wall), so the middle's bubbles overtake the ship and the wall's fall behind; the beat surges them
  const N = 600, bp = new Float32Array(N * 3), bg = new THREE.BufferGeometry();
  bg.setAttribute('position', new THREE.BufferAttribute(bp, 3));
  bubbles = new THREE.Points(bg, new THREE.PointsMaterial({ map: bubbleSprite(), color: pal.glow, size: 0.0005, transparent: true, opacity: 0.85,
    depthWrite: false, blending: THREE.AdditiveBlending, sizeAttenuation: true }));
  bubbles.frustumCulled = false;
  bubbles.userData.seeds = Array.from({ length: N }, () => ({ du: Math.random() * 2 - 1, a: Math.random() * 6.283, r: Math.sqrt(Math.random()) }));
  inside.add(bubbles);
  joinWebs(pal);
  // the route drawn on the outside view
  routeLine.geometry.dispose();
  routeLine.geometry = new THREE.TubeGeometry(curve, 200, 0.004, 6, false);
  state.u = 0; state.arrived = false; state.travelled = 0; state.off.set(0, 0); state.manual = false;
  marker.passed.clear(); marker.lit = null;
  scene.background = new THREE.Color(pal.bg);
  fillSelects();
  hud();
}

// ---------------------------------------------------------------- the cathedrals: the microcirculation and the cell
// Each bed in its own unit (1 = 10 µm); built on demand, one at a time.
const bedGroup = new THREE.Group();
scene.add(bedGroup);
let bedKey = '';
function tubeAlong(pts, r, mat, closed = false) {
  return new THREE.Mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts, closed), Math.max(24, pts.length * 12), r, 20, closed), mat);  // 20 sides: round, not octagonal, close up
}
function capillaryMat(pal) {
  return new THREE.MeshStandardMaterial({ color: new THREE.Color(...pal.membrane.map(v => v / 255)), transparent: true, opacity: 0.45, roughness: 0.3,
    emissive: pal.glow, emissiveIntensity: 0.25, side: THREE.DoubleSide });
}
function redCells(pal, paths, n = 60) {
  const m = new THREE.InstancedMesh(cellGeo, new THREE.MeshStandardMaterial({ color: pal.cell, emissive: pal.cell, emissiveIntensity: 0.2 }), n);
  m.userData.flow = Array.from({ length: n }, (_, k) => ({ path: paths[k % paths.length], u: Math.random() }));
  return m;
}
function buildBed(which) {
  const key = `${which}|${state.fluor}`;
  if (key === bedKey) return;
  bedKey = key;
  bedGroup.clear();
  const pal = PALETTE[state.fluor ? 'fluor' : 'normal'];
  const rand = seeded(which.length * 97 + 3);
  const mat = capillaryMat(pal);
  const curves = [];
  const add = (pts, r = 0.45) => { const t = tubeAlong(pts, r, mat); bedGroup.add(t); curves.push(new THREE.CatmullRomCurve3(pts)); };
  bedGroup.userData = { kind: which };
  if (which === 'alveoli') {
    // the honeycomb cathedral: air sacs about 200 µm across, walls a net of capillaries, open to each other
    const sac = new THREE.SphereGeometry(10, 28, 20);
    const wall = new THREE.MeshStandardMaterial({ color: '#ffd9e0', transparent: true, opacity: 0.16, side: THREE.DoubleSide, emissive: pal.glow, emissiveIntensity: 0.12 });
    for (let i = -1; i <= 1; i++) for (let j = -1; j <= 1; j++) for (let k = -1; k <= 1; k++) {
      if ((i + j + k) % 2 !== 0 && rand() < 0.5) continue;
      const s = new THREE.Mesh(sac, wall);
      s.position.set(i * 17 + (j % 2) * 8, j * 15, k * 17);
      bedGroup.add(s);
      for (let q = 0; q < 5; q++) {
        const a = rand() * 6.283, b = rand() * 3.14;
        const pts = Array.from({ length: 6 }, (_, t) => {
          const aa = a + t * 0.35, bb = b + Math.sin(t) * 0.3;
          return new THREE.Vector3(Math.sin(bb) * Math.cos(aa), Math.cos(bb), Math.sin(bb) * Math.sin(aa)).multiplyScalar(10.05).add(s.position);
        });
        add(pts, 0.32);
      }
    }
  } else if (which === 'bone') {
    // inside bone: compact bone's osteons (rings of lamellae round a central canal with its vessel, the osteocytes in
    // their lacunae between the rings), giving way at the back to spongy bone's struts (trabeculae) with the marrow
    const lam = new THREE.MeshStandardMaterial({ color: '#efe6cf', transparent: true, opacity: 0.18, side: THREE.DoubleSide, emissive: pal.glow, emissiveIntensity: 0.06 });
    const cellMat = new THREE.MeshStandardMaterial({ color: '#c9a86b', emissive: '#5a3c10' });
    for (let q = 0; q < 7; q++) {
      const cx = (q % 4 - 1.5) * 12 + (rand() - 0.5) * 2, cy = (Math.floor(q / 4) - 0.5) * 12 + (rand() - 0.5) * 2;
      for (let k = 1; k <= 4; k++) {
        const shell = new THREE.Mesh(new THREE.CylinderGeometry(1.2 + k * 1.1, 1.2 + k * 1.1, 70, 32, 1, true), lam);
        shell.rotation.x = Math.PI / 2; shell.position.set(cx, cy, 0);
        bedGroup.add(shell);
      }
      add([new THREE.Vector3(cx, cy, 35), new THREE.Vector3(cx, cy, 0), new THREE.Vector3(cx, cy, -35)], 0.5);
      for (let k = 0; k < 14; k++) {
        const a = rand() * 6.283, r = 1.8 + Math.floor(rand() * 4) * 1.1;
        const o = new THREE.Mesh(new THREE.SphereGeometry(0.35, 8, 6), cellMat);
        o.scale.set(1, 0.5, 1.8); o.position.set(cx + Math.cos(a) * r, cy + Math.sin(a) * r, (rand() - 0.5) * 60);
        bedGroup.add(o);
      }
    }
    const strut = new THREE.MeshStandardMaterial({ color: '#f3ead6', roughness: 0.8, emissive: pal.glow, emissiveIntensity: 0.05 });
    const nodes = Array.from({ length: 40 }, () => new THREE.Vector3((rand() - 0.5) * 40, (rand() - 0.5) * 30, -45 - rand() * 30));
    for (const n of nodes) for (const m of nodes) if (n !== m && n.distanceTo(m) < 9 && rand() < 0.35) bedGroup.add(tubeAlong([n, m], 0.45, strut));
    const marrow = new THREE.MeshStandardMaterial({ color: '#d0283a', emissive: '#5a0a12', roughness: 0.5 });
    for (let k = 0; k < 120; k++) {
      const c = new THREE.Mesh(new THREE.SphereGeometry(0.45 + rand() * 0.3, 10, 8), k % 5 ? marrow : new THREE.MeshStandardMaterial({ color: '#ffe08a', emissive: '#6a5000' }));
      c.position.set((rand() - 0.5) * 40, (rand() - 0.5) * 30, -45 - rand() * 30);
      bedGroup.add(c);
    }
  } else if (which === 'cartilage') {
    // inside cartilage: a glassy matrix, the chondrocytes in their lacunae, often in pairs or small groups; no blood
    // vessels at all (cartilage is fed by diffusion: why it heals slowly)
    bedGroup.add(new THREE.Mesh(new THREE.SphereGeometry(60, 32, 24), new THREE.MeshStandardMaterial({ color: '#b9d7ff', transparent: true, opacity: 0.07, side: THREE.BackSide })));
    const cap = new THREE.MeshStandardMaterial({ color: '#dbe9ff', transparent: true, opacity: 0.25 });
    const cell = new THREE.MeshStandardMaterial({ color: '#8fb6ff', emissive: '#22408a', emissiveIntensity: 0.5 });
    for (let q = 0; q < 40; q++) {
      const c = new THREE.Vector3((rand() - 0.5) * 50, (rand() - 0.5) * 34, (rand() - 0.5) * 50);
      const n = 1 + Math.floor(rand() * 3);
      const lac = new THREE.Mesh(new THREE.SphereGeometry(1.6 + n * 0.6, 16, 12), cap);
      lac.position.copy(c);
      bedGroup.add(lac);
      for (let k = 0; k < n; k++) {
        const m = new THREE.Mesh(new THREE.SphereGeometry(0.9, 14, 10), cell);
        m.position.copy(c).add(new THREE.Vector3((k - (n - 1) / 2) * 1.6, 0, 0));
        bedGroup.add(m);
      }
    }
  } else if (which === 'fat') {
    // inside fat (the heel's pad, under the skin): adipocytes about 100 µm across, each one big droplet of fat with the
    // nucleus pressed flat to its edge (the "signet ring"), packed like foam; a capillary beside every cell; in the
    // heel, sheets of collagen (septa) close them into chambers, the cushion that takes each step
    const drop = new THREE.MeshStandardMaterial({ color: '#ffe9a8', transparent: true, opacity: 0.5, roughness: 0.2, emissive: '#c89a20', emissiveIntensity: 0.35, depthWrite: false });
    const nuc = new THREE.MeshStandardMaterial({ color: '#8f7bff', emissive: '#3a2a9a' });
    const ball = new THREE.SphereGeometry(5, 22, 16), nucGeo = new THREE.SphereGeometry(1, 12, 8);
    for (let i = -3; i <= 3; i++) for (let j = -2; j <= 2; j++) for (let k = -3; k <= 3; k++) {
      const x = i * 10.4 + (j % 2) * 5.2, y = j * 9.6, z = k * 10.4;
      if (Math.abs(x) < 7 && Math.abs(y) < 7) continue; // the way through
      const c = new THREE.Mesh(ball, drop);
      c.position.set(x + (rand() - 0.5), y + (rand() - 0.5), z + (rand() - 0.5));
      c.scale.set(1 + (rand() - 0.5) * 0.12, 1 + (rand() - 0.5) * 0.12, 1 + (rand() - 0.5) * 0.12);
      bedGroup.add(c);
      const a = rand() * 6.283, b = rand() * 3.14, n = new THREE.Vector3(Math.sin(b) * Math.cos(a), Math.cos(b), Math.sin(b) * Math.sin(a));
      const m = new THREE.Mesh(nucGeo, nuc);
      m.scale.set(1.4, 1.4, 0.35);
      m.position.copy(c.position).addScaledVector(n, 4.9);
      m.lookAt(c.position);
      bedGroup.add(m);
    }
    for (let q = 0; q < 8; q++) {
      const x = (q % 4 - 1.5) * 10.4, y = (q < 4 ? -1 : 1) * 4.8;
      add([-36, -12, 12, 36].map(z => new THREE.Vector3(x + (rand() - 0.5) * 2, y + (rand() - 0.5) * 2, z)), 0.42);
    }
    const collagen = new THREE.MeshStandardMaterial({ color: '#f3e7d3', emissive: pal.glow, emissiveIntensity: 0.1, roughness: 0.8 });
    for (const zs of [-36]) for (let q = 0; q < 9; q++) {
      const y = (q / 8 - 0.5) * 44;
      bedGroup.add(tubeAlong([-40, -10, 10, 40].map(x => new THREE.Vector3(x, y + (rand() - 0.5) * 2, zs + (rand() - 0.5) * 2)), 0.22, collagen));
    }
  } else if (which === 'whitematter') {
    // inside white matter: the brain's wiring, bundles of myelinated axons crossing (no cell bodies: those are the grey
    // matter's), the oligodendrocytes that wrap them; a signal running (DTI's tracts, seen from inside)
    const myel = new THREE.MeshStandardMaterial({ color: '#d9d4c6', emissive: pal.glow, emissiveIntensity: 0.08, roughness: 0.85 });
    const axons = [];
    for (const [dir, n] of [[new THREE.Vector3(0, 0, 1), 26], [new THREE.Vector3(1, 0.2, 0).normalize(), 16], [new THREE.Vector3(0, 1, 0.3).normalize(), 12]]) {
      const side = new THREE.Vector3().crossVectors(dir, new THREE.Vector3(0.3, 0.5, 0.8)).normalize(), up = new THREE.Vector3().crossVectors(dir, side);
      for (let q = 0; q < n; q++) {
        const o = side.clone().multiplyScalar((rand() - 0.5) * 70).addScaledVector(up, (rand() - 0.5) * 70);
        const pts = [-60, -20, 20, 60].map(t => o.clone().addScaledVector(dir, t).add(new THREE.Vector3(rand() - 0.5, rand() - 0.5, rand() - 0.5)));
        bedGroup.add(tubeAlong(pts, 0.45 + rand() * 0.3, myel));
        axons.push(new THREE.CatmullRomCurve3(pts));
      }
    }
    const oligo = new THREE.MeshStandardMaterial({ color: '#b388ff', emissive: '#4a2a9a' });
    for (let q = 0; q < 14; q++) {
      const s = new THREE.Mesh(new THREE.SphereGeometry(1.1, 14, 10), oligo);
      s.position.set((rand() - 0.5) * 30, (rand() - 0.5) * 30, (rand() - 0.5) * 60);
      bedGroup.add(s);
    }
    bedGroup.userData.axons = axons;
    bedGroup.userData.signal = true;
  } else if (which === 'tendon') {
    // inside a tendon: bundles of collagen fibres running one way, each crimped (the wave that lets it stretch), the
    // tendon cells (tenocytes) long and flat between them, a few capillaries; the Achilles' is the body's strongest
    const fibre = new THREE.MeshStandardMaterial({ color: '#f3e7d3', emissive: pal.glow, emissiveIntensity: 0.12, roughness: 0.7 });
    for (let q = 0; q < 60; q++) {
      const x = (rand() - 0.5) * 34, y = (rand() - 0.5) * 22, ph = rand() * 6.283, amp = 0.35 + rand() * 0.3;
      const pts = Array.from({ length: 30 }, (_, t) => new THREE.Vector3(x + Math.sin(t * 0.9 + ph) * amp, y + Math.cos(t * 0.45 + ph) * amp * 0.4, 30 - t * 2.2));
      bedGroup.add(tubeAlong(pts, 0.55 + rand() * 0.35, fibre));
    }
    const cellMat = new THREE.MeshStandardMaterial({ color: '#8f7bff', emissive: '#3a2a9a', roughness: 0.6 });
    for (let q = 0; q < 26; q++) {
      const c = new THREE.Mesh(new THREE.CapsuleGeometry(0.35, 3.2, 6, 10), cellMat);
      c.position.set((rand() - 0.5) * 32, (rand() - 0.5) * 20, (rand() - 0.5) * 50);
      c.rotation.x = Math.PI / 2;
      bedGroup.add(c);
    }
    for (let q = 0; q < 4; q++) add([new THREE.Vector3((rand() - 0.5) * 30, (rand() - 0.5) * 18, 30), new THREE.Vector3((rand() - 0.5) * 30, (rand() - 0.5) * 18, 0), new THREE.Vector3((rand() - 0.5) * 30, (rand() - 0.5) * 18, -30)], 0.42);
  } else if (which === 'nerve') {
    // inside a nerve: axons in their myelin (the white sheath, wound in segments), the gaps between them (the nodes of
    // Ranvier) where the signal jumps; a signal running down one axon (pins and needles: they fire unasked; numbness:
    // they fall quiet)
    const myelin = new THREE.MeshStandardMaterial({ color: '#f5f2ea', emissive: pal.glow, emissiveIntensity: 0.1, roughness: 0.5, transparent: true, opacity: 0.85 });
    const axon = new THREE.MeshStandardMaterial({ color: '#ffd166', emissive: '#7a5200', emissiveIntensity: 0.4 });
    const axons = [];
    for (let q = 0; q < 9; q++) {
      const x = (q % 3 - 1) * 9 + (rand() - 0.5) * 2, y = (Math.floor(q / 3) - 1) * 9 + (rand() - 0.5) * 2;
      const core = new THREE.Mesh(new THREE.CylinderGeometry(0.6, 0.6, 90, 12), axon);
      core.rotation.x = Math.PI / 2; core.position.set(x, y, 0);
      bedGroup.add(core);
      for (let z = -42; z < 42; z += 8) {
        const seg = new THREE.Mesh(new THREE.CylinderGeometry(2.2, 2.2, 7, 24), myelin);
        seg.rotation.x = Math.PI / 2; seg.position.set(x, y, z + 4);
        bedGroup.add(seg);
      }
      axons.push(new THREE.CatmullRomCurve3([new THREE.Vector3(x, y, 45), new THREE.Vector3(x, y, -45)]));
    }
    bedGroup.userData.axons = axons;
    bedGroup.userData.signal = true;
  } else if (which === 'muscle') {
    // inside a muscle: fibres side by side, each striped (the sarcomeres, the contractile units, about 2.5 µm apart)
    const stripes = document.createElement('canvas');
    stripes.width = 8; stripes.height = 64;
    const sg = stripes.getContext('2d');
    for (let y = 0; y < 64; y += 8) { sg.fillStyle = '#c0394b'; sg.fillRect(0, y, 8, 5); sg.fillStyle = '#ffb3c1'; sg.fillRect(0, y + 5, 8, 3); }
    const tex = new THREE.CanvasTexture(stripes);
    tex.wrapS = tex.wrapT = THREE.RepeatWrapping;
    tex.repeat.set(1, 18);
    const mat = new THREE.MeshStandardMaterial({ map: tex, emissive: pal.glow, emissiveIntensity: 0.08, roughness: 0.6 });
    for (let q = 0; q < 30; q++) {
      const f = new THREE.Mesh(new THREE.CylinderGeometry(2.4, 2.4, 80, 20), mat);
      f.rotation.x = Math.PI / 2;
      f.position.set((q % 6 - 2.5) * 5.2 + (rand() - 0.5), (Math.floor(q / 6) - 2) * 5.2 + (rand() - 0.5), 0);
      bedGroup.add(f);
    }
    for (let q = 0; q < 6; q++) add([new THREE.Vector3((rand() - 0.5) * 28, (rand() - 0.5) * 24, 40), new THREE.Vector3((rand() - 0.5) * 28, (rand() - 0.5) * 24, -40)], 0.4);
  } else if (which === 'glomerulus') {
    // a knot of capillary loops inside Bowman's capsule (about 200 µm)
    bedGroup.add(new THREE.Mesh(new THREE.SphereGeometry(11, 32, 24), new THREE.MeshStandardMaterial({ color: '#fff0c8', transparent: true, opacity: 0.12, side: THREE.DoubleSide })));
    for (let q = 0; q < 14; q++) {
      const pts = Array.from({ length: 9 }, () => new THREE.Vector3((rand() - 0.5) * 14, (rand() - 0.5) * 14, (rand() - 0.5) * 14));
      add(pts, 0.4);
    }
  } else if (which === 'villi') {
    // the gut's lining: fingers about 0.5 mm tall, each with its capillary loop
    const finger = new THREE.CapsuleGeometry(1.6, 9, 6, 14);
    const fm = new THREE.MeshStandardMaterial({ color: '#ffb3a7', transparent: true, opacity: 0.35, emissive: pal.glow, emissiveIntensity: 0.1 });
    for (let i = -3; i <= 3; i++) for (let k = -3; k <= 3; k++) {
      const f = new THREE.Mesh(finger, fm);
      f.position.set(i * 5 + rand(), -6, k * 5 + rand());
      bedGroup.add(f);
      const o = f.position;
      add([new THREE.Vector3(o.x - 0.8, o.y - 5, o.z), new THREE.Vector3(o.x - 0.8, o.y + 3, o.z), new THREE.Vector3(o.x, o.y + 5.2, o.z), new THREE.Vector3(o.x + 0.8, o.y + 3, o.z), new THREE.Vector3(o.x + 0.8, o.y - 5, o.z)], 0.3);
    }
  } else if (which === 'cell') {
    // inside a cell: the cytoskeleton's girders (microtubules from the centrosome, actin near the edge), a
    // mitochondrion, the nucleus with its pores, in the fog of the cytoplasm
    const tubeMatC = new THREE.MeshStandardMaterial({ color: '#9fe7ff', emissive: pal.glow, emissiveIntensity: 0.35, roughness: 0.4 });
    const centre = new THREE.Vector3(0, 0, -6);
    for (let q = 0; q < 70; q++) {
      const d = new THREE.Vector3(rand() - 0.5, rand() - 0.5, rand() - 0.5).normalize();
      const pts = [centre.clone(), centre.clone().addScaledVector(d, 8).add(new THREE.Vector3(rand(), rand(), rand())), centre.clone().addScaledVector(d, 22)];
      bedGroup.add(tubeAlong(pts, 0.12, tubeMatC));
    }
    const actin = new THREE.MeshStandardMaterial({ color: '#ffb3f0', emissive: '#ff5ec8', emissiveIntensity: 0.3 });
    for (let q = 0; q < 50; q++) {
      const a = new THREE.Vector3((rand() - 0.5) * 40, (rand() - 0.5) * 40, (rand() - 0.5) * 40);
      bedGroup.add(tubeAlong([a, a.clone().add(new THREE.Vector3((rand() - 0.5) * 12, (rand() - 0.5) * 12, (rand() - 0.5) * 12))], 0.05, actin));
    }
    const nucleus = new THREE.Mesh(new THREE.SphereGeometry(6, 40, 30), new THREE.MeshStandardMaterial({ color: '#6f5bff', emissive: '#2b1c8a', roughness: 0.8 }));
    nucleus.position.set(9, -3, -22);
    bedGroup.add(nucleus);
    const mito = new THREE.Mesh(new THREE.CapsuleGeometry(1, 4, 8, 16), new THREE.MeshStandardMaterial({ color: '#ff9f43', emissive: '#7a3200' }));
    mito.position.set(-5, 2, -10); mito.rotation.set(0.5, 0.2, 1.1);
    bedGroup.add(mito);
  } else {
    // arterioles, a capillary bed (skin's loops, the brain's net among neurons): tubes one red cell wide
    const span = which === 'arterioles' ? 30 : 22, r = which === 'arterioles' ? 1.4 : 0.42;
    for (let q = 0; q < (which === 'arterioles' ? 10 : 34); q++) {
      let p = new THREE.Vector3((rand() - 0.5) * span, (rand() - 0.5) * span, (rand() - 0.5) * span);
      const pts = [p.clone()];
      for (let t = 0; t < 6; t++) { p = p.clone().add(new THREE.Vector3((rand() - 0.5) * 9, (rand() - 0.5) * 9, (rand() - 0.5) * 9)); pts.push(p); }
      add(pts, r);
    }
    if (which === 'neuron') {
      const nm = new THREE.MeshStandardMaterial({ color: '#ffd166', emissive: '#7a5200' });
      for (let q = 0; q < 6; q++) {
        const s = new THREE.Mesh(new THREE.SphereGeometry(1.4, 16, 12), nm);
        s.position.set((rand() - 0.5) * 20, (rand() - 0.5) * 20, (rand() - 0.5) * 20);
        bedGroup.add(s);
        for (let k = 0; k < 5; k++) bedGroup.add(tubeAlong([s.position.clone(), s.position.clone().add(new THREE.Vector3((rand() - 0.5) * 14, (rand() - 0.5) * 14, (rand() - 0.5) * 14))], 0.12, nm));
      }
    }
  }
  if (curves.length) {
    const rc = redCells(pal, curves, which === 'arterioles' ? 40 : 90);
    rc.userData.scale = which === 'arterioles' ? 0.35 : 0.36;
    bedGroup.add(rc);
    bedGroup.userData.cells = rc;
  }
  bedGroup.userData.curves = curves;
}
const bedOf = () => {
  if (state.sigma >= 8) return null;
  if (state.sigma >= 7) return 'arterioles';
  if (state.sigma >= 6) return BED_PARAM || (PLACES[state.plan.at(-1)]?.bed ?? 'capillaries');
  return 'cell';
};

// ---------------------------------------------------------------- the SOMABUOY (ISS-146): launched where a feeling is,
// it stays and pings at the sensation's rhythm: the source of that poke (the J of the field equation, placed). Named for
// the sonobuoy, dropped from a craft to float and ping. Its tone after an ILS marker beacon's: each buoy a pattern.
const BED_PARAM = ['tendon', 'nerve', 'muscle', 'bone', 'cartilage', 'fat', 'whitematter', 'villi', 'alveoli', 'glomerulus', 'skin', 'neuron', 'arterioles', 'capillaries'].includes(params.get('bed')) ? params.get('bed') : '';
const BUOY = SENSATIONS.some(s => s.id === params.get('buoy')) ? { sensation: params.get('buoy'), intensity: Math.max(0, Math.min(3, Number(params.get('i')) || 2)), spot: params.get('spot') || '' } : null;
const buoys = [];
let audio = null, lastTone = 0, lastAir = 0;
function ping(b) {
  const now = performance.now();
  if ($('vy-air')?.checked && now - lastAir > 1000) {
    lastAir = now;
    air?.postMessage({ type: 'poke', strength: 0.2 + 0.25 * b.intensity, from: 'voyage', mid: `vy-${now}-${Math.random().toString(36).slice(2)}` });
  }
  // the music: each ping a note on channel 3, into Live when MIDI OUT is on (midi-out.js)
  if (midi) {
    const m = buoyMessage(b.sensation, b.intensity);
    try { midi.send(m); midi.send([0x80 + BUOY_CHANNEL - 1, m[1], 0], now + 120); midiNotes += 1; } catch { /* the port went away */ }
  }
  if (!$('vy-sound')?.checked || now - lastTone < 400) return;
  lastTone = now;
  try {
    audio ??= new AudioContext();
    const t = audio.currentTime, f = { throbbing: 400, booming: 110, tingling: 3000, numb: 220, sharp: 1300 }[b.sensation] ?? 660;
    const o = audio.createOscillator(), gn = audio.createGain();
    o.type = 'sine'; o.frequency.value = f;
    gn.gain.setValueAtTime(0, t);
    gn.gain.linearRampToValueAtTime(0.06 + 0.03 * b.intensity, t + 0.02);
    gn.gain.exponentialRampToValueAtTime(0.0005, t + 0.35);
    o.connect(gn).connect(audio.destination);
    o.start(t); o.stop(t + 0.36);
  } catch { /* no sound: the light still pings */ }
}
const air = 'BroadcastChannel' in globalThis ? new BroadcastChannel('soma-screens') : null;
let midi = null, midiNotes = 0;
async function openMidi(access = null) {
  const port = midiOutSetting();
  let status;
  if (port === null) status = 'off (switch MIDI OUT on in the Engine Room)';
  else {
    try {
      access ??= await navigator.requestMIDIAccess?.();
      const outs = access ? [...access.outputs.values()] : [];
      midi = outs.find(o => !port || o.name.toLowerCase().includes(port.toLowerCase())) ?? null;
      status = midi ? `channel ${BUOY_CHANNEL} → ${midi.name}` : `no port "${port}"`;
    } catch { status = 'refused: allow MIDI for this site'; }
  }
  if ($('vy-midi')) $('vy-midi').textContent = `MIDI: ${status}`;
}

// ---------------------------------------------------------------- the ILS (ISS-146): the approach to the place
// The flight plan as an instrument landing: the localizer and glide slope needles show the detour off the centre
// line; the marker lamps light as the approach passes them, with the real beacons' tones (outer: blue, 400 Hz
// dashes; middle: amber, 1,300 Hz dot-dash; inner: white, 3,000 Hz dots; all on 75 MHz), sourced as ILS practice.
const MARKERS = [
  { id: 'O', at: 0.55, colour: '#4d9bff', hz: 400, keys: [[0, 0.3], [0.5, 0.3], [1.0, 0.3]] },
  { id: 'M', at: 0.85, colour: '#f6c75a', hz: 1300, keys: [[0, 0.08], [0.2, 0.3], [0.6, 0.08], [0.8, 0.3]] },
  { id: 'I', at: 0.96, colour: '#ffffff', hz: 3000, keys: Array.from({ length: 8 }, (_, k) => [k * 0.15, 0.07]) },
];
const marker = { passed: new Set(), lit: null, litAt: -10 };
function markerTone(m) {
  if (!$('vy-sound')?.checked) return;
  try {
    audio ??= new AudioContext();
    const t0 = audio.currentTime;
    for (const [at, len] of m.keys) {
      const o = audio.createOscillator(), gn = audio.createGain();
      o.type = 'sine'; o.frequency.value = m.hz;
      gn.gain.setValueAtTime(0, t0 + at);
      gn.gain.linearRampToValueAtTime(0.05, t0 + at + 0.01);
      gn.gain.setValueAtTime(0.05, t0 + at + len - 0.01);
      gn.gain.linearRampToValueAtTime(0, t0 + at + len);
      o.connect(gn).connect(audio.destination);
      o.start(t0 + at); o.stop(t0 + at + len + 0.02);
    }
  } catch { /* no sound: the lamp still lights */ }
}
function stepMarkers(t) {
  for (const m of MARKERS) {
    if (state.u >= m.at && !marker.passed.has(m.id)) {
      marker.passed.add(m.id);
      marker.lit = m; marker.litAt = t;
      markerTone(m);
    }
  }
  if (state.u < MARKERS[0].at) marker.passed.clear();
}
function launchBuoy() {
  if (!BUOY || !bedOf()) return;
  const sen = sensationOf(BUOY.sensation);
  const g = new THREE.Group();
  const hullMat = new THREE.LineBasicMaterial({ color: sen.colour });
  g.add(new THREE.LineSegments(new THREE.WireframeGeometry(new THREE.CapsuleGeometry(0.35, 1.1, 4, 10)), hullMat));
  const lamp = new THREE.Mesh(new THREE.SphereGeometry(0.18, 12, 10), new THREE.MeshBasicMaterial({ color: sen.colour }));
  lamp.position.y = 0.8;
  const ring = new THREE.Mesh(new THREE.SphereGeometry(1, 20, 14), new THREE.MeshBasicMaterial({ color: sen.colour, wireframe: true, transparent: true, opacity: 0.5 }));
  g.add(lamp, ring);
  const ahead = new THREE.Vector3(0, 0, -6).applyQuaternion(camera.quaternion);
  g.position.copy(camera.position).add(ahead);
  scene.add(g);
  const b = { ...BUOY, group: g, lamp, ring, born: clock.elapsedTime, bed: bedOf(), last: -1 };
  buoys.push(b);
  try {
    const all = JSON.parse(localStorage.getItem('usm-somabuoys-v1') ?? '[]').filter(x => x.spot !== BUOY.spot || !BUOY.spot);
    all.push({ spot: BUOY.spot, sensation: BUOY.sensation, intensity: BUOY.intensity, bed: b.bed, to: state.plan.at(-1), at: new Date().toISOString() });
    localStorage.setItem('usm-somabuoys-v1', JSON.stringify(all));
  } catch { /* private browsing: the buoy stays for this visit */ }
  $('vy-launch').textContent = 'SOMABUOY ON STATION ✓';
  hud();
}
function stepBuoys(t) {
  for (const b of buoys) {
    const hz = pingHz(b.sensation), ph = ((t - b.born) * hz) % 1, n = Math.floor((t - b.born) * hz);
    b.group.position.y += Math.sin(t * 0.8) * 0.002;
    b.group.rotation.y = t * 0.3;
    const quiet = b.sensation === 'numb';
    b.ring.scale.setScalar(0.5 + ph * (quiet ? 2 : 4 + b.intensity * 2));
    b.ring.material.opacity = (1 - ph) * (quiet ? 0.15 : 0.55);
    b.lamp.material.color.set(ph < 0.12 ? '#ffffff' : sensationOf(b.sensation).colour);
    if (n !== b.last) { b.last = n; ping(b); }
  }
}
// the nerve's signal: a light running down an axon (pins and needles: many, unasked; numbness: none)
const signalDots = [];
function stepSignal(t, dt) {
  const curves = bedGroup.userData.axons ?? [];
  if (!bedGroup.visible || !bedGroup.userData.signal || !curves.length) { for (const d of signalDots) d.mesh.visible = false; return; }
  const want = BUOY?.sensation === 'numb' ? 0 : BUOY?.sensation === 'tingling' ? 12 : 3;
  while (signalDots.length < want) {
    const mesh = new THREE.Mesh(new THREE.SphereGeometry(0.9, 12, 10), new THREE.MeshBasicMaterial({ color: '#ffffff' }));
    scene.add(mesh);
    signalDots.push({ mesh, c: Math.floor(Math.random() * curves.length), u: Math.random() });
  }
  signalDots.forEach((d, k) => {
    d.mesh.visible = k < want;
    d.u += dt * (BUOY?.sensation === 'tingling' ? 0.6 + Math.random() * 0.4 : 0.25);
    if (d.u > 1) { d.u = 0; d.c = Math.floor(Math.random() * curves.length); }
    d.mesh.position.copy(curves[d.c].getPointAt(d.u));
  });
}

// ---------------------------------------------------------------- input: the manual detour
const keys = new Set();
addEventListener('keydown', e => {
  if (e.target.closest?.('select, input')) return;
  const k = e.key.toLowerCase();
  if (['w', 'a', 's', 'd', 'arrowup', 'arrowdown', 'arrowleft', 'arrowright'].includes(k)) { keys.add(k); state.manual = true; e.preventDefault(); }
  if (k === 'r') { state.manual = false; }
  if (k === '-' || k === '_') setYou(state.youLog + 0.25);
  if (k === '=' || k === '+') setYou(state.youLog - 0.25);
  if (k === 'b') launchBuoy();
  if (k === 't') through('classical');
  if (k === 'q') through('quantum');
  if (k === ' ') { state.paused = !state.paused; e.preventDefault(); }
});
addEventListener('keyup', e => keys.delete(e.key.toLowerCase()));
let drag = null;
canvas.addEventListener('pointerdown', e => { drag = [e.clientX, e.clientY]; canvas.setPointerCapture(e.pointerId); });
canvas.addEventListener('pointermove', e => {
  if (!drag) return;
  state.look.x = Math.max(-1.2, Math.min(1.2, state.look.x + (e.clientX - drag[0]) * 0.004));
  state.look.y = Math.max(-0.9, Math.min(0.9, state.look.y + (e.clientY - drag[1]) * 0.004));
  drag = [e.clientX, e.clientY];
  if (state.view === 'inside') state.manual = true;
});
canvas.addEventListener('pointerup', () => { drag = null; });

// ---------------------------------------------------------------- the panel
function fillSelects() {
  for (const [id, val, blank] of [['vy-from', state.from, false], ['vy-via', state.via, true], ['vy-to', state.to, false]]) {
    const s = $(id);
    if (!s.options.length) {
      if (blank) s.add(new Option('(none)', ''));
      for (const [k, p] of Object.entries(PLACES)) if (p.kind || blank) s.add(new Option(p.name, k));
    }
    // a place reached through the wall may be a vessel, not a stop on the lists: it joins the list
    if (val && ![...s.options].some(o => o.value === val) && PLACES[val]) s.add(new Option(PLACES[val].name, val));
    s.value = val;
  }
}
$('vy-fly').onclick = () => {
  state.from = $('vy-from').value; state.via = $('vy-via').value; state.to = $('vy-to').value;
  state.sigma = 8; $('vy-sigma').value = 8; state.view = 'inside';
  buildPlan();
};
$('vy-view-btn').onclick = () => { state.view = state.view === 'inside' ? 'outside' : 'inside'; hud(); };
$('vy-sigma').oninput = e => { state.sigma = Number(e.target.value); state.bedTime = 0; state.autoShrink = false; hud(); };
$('vy-fluor').onchange = e => {
  const { u, arrived } = state;
  state.fluor = e.target.checked;
  buildPlan();
  Object.assign(state, { u, arrived });
  bedKey = '';
};
$('vy-autopilot').onclick = () => { state.manual = false; };
$('vy-through').onclick = () => through('classical');
$('vy-tunnel').onclick = () => through('quantum');

// ---------------------------------------------------------------- THROUGH THE WALL (the author, 1 Dec: "can we stop the
// craft, and turn left through a blood vessel, and come out wherever ... we stop, shrink, move, grow, that's another
// approach, and might, at a stretch, do quantum tunnelling")
// CLASSICAL: stop, shrink to a white cell's size, drift to the wall the way you look, squeeze between two endothelial
// cells (how a white cell leaves the blood: diapedesis, OpenStax A&P 21.2; sourced), cross the tissue, come out in the
// nearest place that way (a new plan from there to B), grow. QUANTUM: the real odds first (the WKB estimate
// T ≈ exp(−2d√(2mV)/ħ), a 1 eV barrier): for the ship through this wall, and for an electron through a membrane (1 nm);
// then through anyway, the model's tunnelling (through the barrier, not over it; interpretive).
const HBAR = 1.0546e-34, EV = 1.602e-19, ME = 9.109e-31;
const log10T = (m, d, V = EV) => (-2 * d * Math.sqrt(2 * m * V)) / HBAR / Math.LN10;
const sleep = ms => new Promise(r => setTimeout(r, ms));
let crossing = null;
function crossingSay(html) { const el = $('vy-crossing'); el.hidden = !html; el.innerHTML = html || ''; }
function veil(kind) { const v = $('vy-veil'); v.className = kind || ''; v.style.opacity = kind ? 1 : 0; }
// the place beyond the wall the way you look: the nearest (by distance over the angle) not on the way ahead
function beyond(dir) {
  const here = camera.position, i = Math.max(0, Math.floor(state.u * (state.plan.length - 1)));
  const ahead = new Set(state.plan.slice(i + 1)), now = state.plan[i];
  // the way you look first; if nothing lies that way, wider, then the places ahead too (never where you are)
  for (const [minC, skipAhead] of [[0.2, true], [-0.3, true], [-0.3, false]]) {
    let best = null, score = Infinity;
    for (const [k, p] of Object.entries(PLACES)) {
      if (k === now || (skipAhead && ahead.has(k) && k !== state.to)) continue;
      const v = P(k).sub(here), d = v.length(), c = v.normalize().dot(dir);
      if (c < minC || d < 0.01) continue;
      const s = d / ((c + 1.4) ** 2);
      if (s < score) { score = s; best = { key: k, d: d }; }
    }
    if (best) return best;
  }
  return null;
}
async function through(kind) {
  if (crossing || state.view !== 'inside' || !curve || bedOf()) return null;
  crossing = kind;
  const { tan, side, upv } = frameAt(state.u);
  // the way you look, across the vessel; looking ahead, the left wall (the author: "turn left")
  const lat = new THREE.Vector2(state.look.x, -state.look.y);
  if (lat.length() < 0.15) lat.set(-1, 0);
  lat.normalize();
  const dir = side.clone().multiplyScalar(lat.x).addScaledVector(upv, lat.y).normalize();
  const target = beyond(dir);
  const r = radiusAt(state.u), wall = Math.max(0.5e-6, 0.16 * r); // a wall about a twelfth of the vessel's width (an aorta's 2 mm)
  const was = { you: state.youLog };
  state.hold = true; state.manual = true; // held: no way on, the camera live; manual: the autopilot does not pull back
  const name = target ? PLACES[target.key].name : 'nowhere nearer';
  const result = { kind, to: target?.key ?? null };
  if (kind === 'classical') {
    crossingSay(`<b>STOP</b> · then <b>SHRINK</b> to a white cell's size`);
    setYou(2.4); await sleep(2600);
    crossingSay(`<b>MOVE</b> to the wall: between two of its cells, as a white cell leaves the blood (diapedesis; OpenStax 21.2)`);
    const from = state.off.clone(), to = lat.clone().multiplyScalar(0.97);
    for (let k = 1; k <= 30; k++) { state.off.lerpVectors(from, to, k / 30); await sleep(60); }
    veil('tissue');
    crossingSay(`<b>THE TISSUE</b> · ${(target ? target.d * 1000 : 0).toFixed(0)} mm of it, the fibres and the fluid between the cells, to <b>${name}</b>`);
    await sleep(2200);
  } else {
    const mShip = 1000 * Math.pow(youLen(state.youLog), 3) * 0.3; // the ship's mass: a third of its length cubed, as water
    const tShip = log10T(mShip, wall), tE = log10T(ME, 1e-9);
    crossingSay(`<b>TUNNEL</b> · through the barrier, not over it<br>the odds for the ship (${fmtLen(youLen(state.youLog))}, ${mShip.toExponential(1)} kg) through this wall (${fmtLen(wall)}): 1 in 10^${(-tShip).toExponential(2)}<br>for an electron through a membrane (1 nm, 1 eV): 1 in ${Math.round(Math.pow(10, -tE)).toLocaleString('en')}<br><i>at a stretch: the model's tunnelling, the barrier crossed whole (interpretive)</i>`);
    result.log10Ship = tShip; result.electron = Math.pow(10, tE);
    await sleep(3200);
    veil('wave');
    await sleep(1800);
  }
  if (target) {
    state.from = target.key; state.via = '';
    if (state.from === state.to) state.to = Object.keys(PLACES).find(k => k !== state.from && PLACES[k].kind) ?? state.to;
    buildPlan();
  }
  state.view = 'inside';
  veil(null);
  if (kind === 'classical') { crossingSay(`<b>GROW</b> · out at ${name}`); setYou(was.you); await sleep(2400); }
  else { crossingSay(`<b>OUT</b> at ${name}`); await sleep(1600); }
  crossingSay('');
  state.hold = false; state.manual = false; state.off.set(0, 0);
  crossing = null;
  return result;
}
function setYou(v) {
  state.youLog = Math.max(0, Math.min(3, Math.round(v * 100) / 100));
  $('vy-you').value = state.youLog;
  $('vy-you-out').textContent = fmtLen(youLen(state.youLog));
  const u = new URL(location.href); if (state.youLog) u.searchParams.set('you', String(state.youLog)); else u.searchParams.delete('you'); history.replaceState(null, '', u);
}
$('vy-you').oninput = e => setYou(Number(e.target.value));

// ---------------------------------------------------------------- the HUD (an SVG over the canvas)
const svgNS = 'http://www.w3.org/2000/svg';
const hudSvg = $('vy-hud');
function hudText(id, x, y, anchor = 'start', size = 12) {
  let t = hudSvg.querySelector(`#${id}`);
  if (!t) {
    t = document.createElementNS(svgNS, 'text');
    t.id = id; t.setAttribute('x', x); t.setAttribute('y', y); t.setAttribute('text-anchor', anchor); t.setAttribute('font-size', size);
    hudSvg.appendChild(t);
  }
  return t;
}
const heading = { hdg: 0, pitch: 0 };
function hud() {
  const W = innerWidth;
  hudSvg.setAttribute('viewBox', `0 0 ${W} ${innerHeight}`);
  // the heading tape: ticks every 10°, centred on the heading
  let tape = hudSvg.querySelector('#vy-tape');
  if (!tape) { tape = document.createElementNS(svgNS, 'g'); tape.id = 'vy-tape'; hudSvg.appendChild(tape); }
  tape.innerHTML = '';
  const cx = W / 2, px = 4;
  for (let d = -60; d <= 60; d += 10) {
    const a = Math.round(heading.hdg / 10) * 10 + d;
    const x = cx + (a - heading.hdg) * px;
    const l = document.createElementNS(svgNS, 'line');
    l.setAttribute('x1', x); l.setAttribute('x2', x); l.setAttribute('y1', 18); l.setAttribute('y2', a % 30 === 0 ? 30 : 25);
    tape.appendChild(l);
    if (a % 30 === 0) { const t = document.createElementNS(svgNS, 'text'); t.setAttribute('x', x); t.setAttribute('y', 44); t.setAttribute('text-anchor', 'middle'); t.textContent = String((a + 360) % 360).padStart(3, '0'); tape.appendChild(t); }
  }
  const caret = document.createElementNS(svgNS, 'path');
  caret.setAttribute('d', `M${cx - 6} 12 L${cx} 18 L${cx + 6} 12`);
  tape.appendChild(caret);
  hudText('vy-hdg', cx, 62, 'middle').textContent = `HDG ${String(Math.round((heading.hdg + 360) % 360)).padStart(3, '0')}°  PITCH ${Math.round(heading.pitch)}°`;
  const L = state.plan.length ? legs(state.plan) : { length: 0 };
  const via = state.via ? ` ➔ ${PLACES[state.via].name} [C]` : '';
  hudText('vy-plan', 18, innerHeight - 92).textContent = `FLIGHT PLAN: ${PLACES[state.from].name} [A]${via} ➔ ${PLACES[state.to].name} [B]`;
  const i = Math.min(state.plan.length - 2, Math.floor(state.u * (state.plan.length - 1)));
  const here = state.plan[Math.max(0, i)], next = state.plan[Math.max(0, i) + 1];
  const d = here && next ? legs([here, next]).legs[0].d : null;
  const scale = SCALES.find(s => s.sigma === Math.round(state.sigma)) ?? SCALES[0];
  hudText('vy-now', 18, innerHeight - 72).textContent = state.sigma >= 8
    ? `NOW: ${PLACES[here]?.name ?? ''} ➔ ${PLACES[next]?.name ?? ''}${d ? `  Ø ${d} mm` : ''}`
    : `NOW: ${state.sigma === 6 && BED_PARAM ? `INSIDE THE ${BED_PARAM.toUpperCase()} (cells and fibres, µm)` : `${scale.name} (${scale.size}) · ${bedOf()?.toUpperCase()}`}${buoys.length ? ' · SOMABUOY ON STATION' : ''}`;
  hudText('vy-prog', 18, innerHeight - 52).textContent = `PROGRESS ${Math.round(100 * state.u)}%  ·  ${(state.u * (state.length ?? 0) * 100).toFixed(1)} of ${((state.length ?? 0) * 100).toFixed(1)} cm (the plan's ${L.length ? (L.length * 100).toFixed(0) : 0} cm straight)`;
  hudText('vy-mode', W - 18, innerHeight - 72, 'end').textContent = `${state.view === 'outside' ? 'OUTSIDE' : state.manual ? 'MANUAL · R RE-ENGAGES' : 'AUTOPILOT'}${state.paused ? ' · PAUSED' : ''}`;
  hudText('vy-sigma-t', W - 18, innerHeight - 52, 'end').textContent = `σ ${state.sigma}  ${scale.name}  ${scale.size}`;
  const rNow = curve ? radiusAt(state.u) : 0, lenNow = youLen(state.youLog);
  hudText('vy-you-t', W - 18, innerHeight - 92, 'end').textContent = state.view === 'inside' && state.sigma >= 8 && rNow
    ? `YOU ${fmtLen(lenNow)} · THIS VESSEL ${fmtLen(2 * rNow)} ACROSS, ${Math.round(2 * rNow / lenNow).toLocaleString('en')} OF YOU · A RED CELL ${(2 * RBC_R / lenNow) >= 1 ? `${(2 * RBC_R / lenNow).toFixed(1)}× YOU` : `1/${Math.round(lenNow / (2 * RBC_R))} OF YOU`}${cellDrawn(rNow, lenNow) > RBC_R * 1.05 ? ` (DRAWN ×${Math.round(cellDrawn(rNow, lenNow) / RBC_R)} TO BE SEEN)` : ''}`
    : '';
  // the ILS: localizer and glide slope needles (fly towards them), the marker lamps
  let ils = hudSvg.querySelector('#vy-ils');
  if (!ils) { ils = document.createElementNS(svgNS, 'g'); ils.id = 'vy-ils'; hudSvg.appendChild(ils); }
  const showIls = state.view === 'inside' && state.sigma >= 8 && curve;
  ils.style.display = showIls ? '' : 'none';
  if (showIls) {
    const x0 = W - 160, y0 = 380, s = 120, cx = x0 + s / 2, cy = y0 + s / 2;
    const lx = cx - state.off.x * 55, gy = cy + state.off.y * 55, now = clock.elapsedTime;
    const dots = [-2, -1, 1, 2].map(k => `<circle cx="${cx + k * 22}" cy="${cy}" r="2" fill="#5ee7ff"/><circle cx="${cx}" cy="${cy + k * 22}" r="2" fill="#5ee7ff"/>`).join('');
    const lamps = MARKERS.map((m, k) => {
      const on = marker.lit === m && now - marker.litAt < 3 && Math.floor((now - marker.litAt) * 4) % 2 === 0;
      return `<circle cx="${x0 + 22 + k * 38}" cy="${y0 + s + 22}" r="11" fill="${on ? m.colour : 'none'}" stroke="${m.colour}"/><text x="${x0 + 22 + k * 38}" y="${y0 + s + 26}" text-anchor="middle" style="fill:${on ? '#070a16' : m.colour}">${m.id}</text>`;
    }).join('');
    ils.innerHTML = `<rect x="${x0}" y="${y0}" width="${s}" height="${s}" fill="rgba(5,7,14,.55)" stroke="#5ee7ff"/>${dots}`
      + `<line x1="${lx}" x2="${lx}" y1="${y0 + 6}" y2="${y0 + s - 6}" style="stroke:#f6c75a;stroke-width:2"/>`
      + `<line x1="${x0 + 6}" x2="${x0 + s - 6}" y1="${gy}" y2="${gy}" style="stroke:#f6c75a;stroke-width:2"/>`
      + `<text x="${x0}" y="${y0 - 6}">ILS · LOC · G/S</text>${lamps}`;
  }
  $('vy-sigma-out').textContent = `${state.sigma} · ${scale.name}`;
  // the mini map: the body from the front, the plan and the ship
  const mm = $('vy-map');
  if (mm && curve) {
    const toMap = v => [60 + v.x * 150, 268 - v.y * 150];
    mm.querySelector('#vy-map-route').setAttribute('points', curve.getSpacedPoints(80).map(v => toMap(v).join(',')).join(' '));
    const s = toMap(curve.getPointAt(Math.min(1, state.u)));
    mm.querySelector('#vy-map-ship').setAttribute('cx', s[0]); mm.querySelector('#vy-map-ship').setAttribute('cy', s[1]);
  }
}

// ---------------------------------------------------------------- the loop
const clock = new THREE.Clock();
const tmp = new THREE.Vector3(), up = new THREE.Vector3(0, 1, 0), dummy = new THREE.Object3D();
let hudTick = 0;
function frame() {
  const dt = Math.min(0.05, clock.getDelta()), t = clock.elapsedTime;
  const beat = Math.pow(Math.max(0, Math.sin(t * Math.PI * 2 * 70 / 60)), 8);
  const bed = bedOf();
  outside.visible = state.view === 'outside' && !bed;
  inside.visible = state.view === 'inside' && !bed;
  bedGroup.visible = Boolean(bed);
  if (bed) {
    buildBed(bed);
    // drift slowly through the cathedral
    state.bedTime += dt * (state.paused ? 0 : 1);
    // arrived on the autopilot, the zoom operator goes on shrinking, a stage every 12 s, down to the cell
    if (state.autoShrink && state.bedTime > 12 && state.sigma > (BUOY ? 6 : 5)) { state.sigma -= 1; $('vy-sigma').value = state.sigma; state.bedTime = 0; }
    const R = bed === 'cell' ? 14 : 24;
    camera.position.set(Math.sin(state.bedTime * 0.05) * R * 0.6, Math.sin(state.bedTime * 0.03) * 4, Math.cos(state.bedTime * 0.05) * R * 0.6);
    camera.near = 0.01; camera.far = 400; camera.updateProjectionMatrix();
    camera.lookAt(new THREE.Vector3(state.look.x * 10, -state.look.y * 10, bed === 'cell' ? -10 : 0));
    scene.fog = new THREE.FogExp2(PALETTE[state.fluor ? 'fluor' : 'normal'].bg, bed === 'cell' ? 0.03 : 0.012);
    const rc = bedGroup.userData.cells;
    if (rc) {
      rc.userData.flow.forEach((f, k) => {
        f.u = (f.u + dt * 0.05 * (1 + beat)) % 1;
        dummy.position.copy(f.path.getPointAt(f.u));
        dummy.scale.setScalar(rc.userData.scale);
        dummy.lookAt(dummy.position.clone().add(f.path.getTangentAt(f.u)));
        dummy.rotateX(Math.PI / 2);
        dummy.updateMatrix();
        rc.setMatrixAt(k, dummy.matrix);
      });
      rc.instanceMatrix.needsUpdate = true;
    }
    lamp.position.copy(camera.position);
  } else if (state.view === 'outside') {
    scene.fog = null;
    camera.near = 0.01; camera.far = 20; camera.updateProjectionMatrix();
    const a = t * 0.12 + state.look.x;
    camera.position.set(Math.sin(a) * 2.6, 1.0 - state.look.y * 0.8, Math.cos(a) * 2.6);
    camera.lookAt(0, 0.95, 0);
    if (curve) ship.position.copy(curve.getPointAt(Math.min(1, state.u)));
    for (const m of vesselMeshes) m.material.emissiveIntensity = 0.6 + 1.2 * beat;
    lamp.position.set(2, 3, 3);
    lamp.intensity = 2.2;
  } else if (curve) {
    // inside: the autopilot flies the plan; the detour moves off the centre line, inside the wall
    if (!state.paused && !state.arrived) {
      const r = radiusAt(state.u);
      // slower in the caverns (the author's UAT, 1 Dec: "a big cavern ... slow down in the cavern"): the heart's chambers
      // and the aorta at about half speed, the narrow vessels at full
      const cavern = Math.max(0.4, Math.min(1, 0.006 / Math.max(1e-6, r)));
      // YOU: smaller, fewer metres a second, about as many of your own lengths
      const v = state.hold ? 0 : state.speed * cavern * (0.7 + 0.6 * beat) * dt * Math.pow(10, -0.9 * state.youShown);
      state.u = Math.min(1, state.u + v / state.length);
      state.travelled += v;
      if (state.u >= 1) state.arrived = true;
      stepMarkers(t);
      const kx = (keys.has('d') || keys.has('arrowright') ? 1 : 0) - (keys.has('a') || keys.has('arrowleft') ? 1 : 0);
      const ky = (keys.has('w') || keys.has('arrowup') ? 1 : 0) - (keys.has('s') || keys.has('arrowdown') ? 1 : 0);
      if (state.manual) state.off.add(new THREE.Vector2(kx, ky).multiplyScalar(dt * 0.9 * Math.pow(10, -0.9 * state.youShown)));
      else {
        // on the autopilot the ship holds the centre line; shrunk, it sinks to the vessel's floor, as the Proteus hugs
        // the wall: a floor of giant wall cells below, the vault above, the scale read from what is near
        const floor = new THREE.Vector2(0, -0.72 * Math.min(1, state.youShown / 1.5));
        state.off.sub(floor).multiplyScalar(Math.exp(-dt * 2)).add(floor);
        state.look.multiplyScalar(Math.exp(-dt * 2));
      }
      if (state.off.length() > 0.8) state.off.setLength(0.8);
      const c = curve.getPointAt(state.u), { tan, side, upv } = frameAt(state.u);
      camera.position.copy(c).addScaledVector(side, state.off.x * r * AX).addScaledVector(upv, state.off.y * r * AY);
      const look = c.clone().addScaledVector(tan, r * 4).addScaledVector(side, state.look.x * r * 3).addScaledVector(upv, -state.look.y * r * 3 + state.off.y * r * AY * 0.6);
      camera.near = Math.min(r * 0.02, youLen() * 0.05); camera.far = 2; camera.updateProjectionMatrix();
      camera.lookAt(look);
      heading.hdg = THREE.MathUtils.radToDeg(Math.atan2(tan.x, tan.z));
      heading.pitch = THREE.MathUtils.radToDeg(Math.asin(Math.max(-1, Math.min(1, tan.y))));
      // at the end of the plan the zoom operator shrinks the ship: σ 7, the arterioles
      // the arrival takes over, as an autoland does (the author's UAT, 1 Dec: "looks broke" when a drag had left MANUAL on):
      // back on the centre line, the look ahead, and on down into the bed
      if (state.arrived && state.sigma === 8) {
        state.sigma = 7; $('vy-sigma').value = 7; state.bedTime = 0;
        state.manual = false; state.off.set(0, 0); state.look.set(0, 0); state.autoShrink = true;
      }
    }
    scene.fog = new THREE.FogExp2(PALETTE[state.fluor ? 'fluor' : 'normal'].bg, 1 / (radiusAt(state.u) * 30));
    tubeMat.emissiveIntensity = 0.06 + 0.25 * beat;
    // the ship's lamp a little above you, so the wall's cells cast their relief (lit head-on a relief is flat)
    { const { upv } = frameAt(state.u); lamp.position.copy(camera.position).addScaledVector(upv, radiusAt(state.u) * AY * 0.35); }
    // exposed for the vessel's size, not the metre: the wall about as bright in the aorta as in an arteriole, the colours
    // kept (2.2 at a few millimetres saturated everything: the washed-out pink); nearer the wall, the same exposure
    lamp.intensity = (Number(params.get('lamp')) || 7) * Math.pow(radiusAt(state.u) * AY, 1.2) * Math.pow(Math.max(0.1, 1 - state.off.length()), 1.2);
    state.youShown += (state.youLog - state.youShown) * Math.min(1, dt * 2.5); // the shrink is seen, not a cut
    const kYou = state.youShown / 3, len = youLen(), rHere = radiusAt(state.u);
    const camLat = state.off.clone().multiplyScalar(rHere);
    // the red cells: carried with the flow around the ship; shrunk, a window round you, at their real size
    if (cells) {
      const r = rHere, win = logLerp(0.04, 0.0003, kYou), Rc = Math.min(0.8 * r, win / 2), cc = camLat.clone().multiplyScalar(1 - Rc / (0.8 * r));
      const cellR = cellDrawn(r, len);
      cells.userData.seeds.forEach((s, k) => {
        const uu = (state.u + (s.u - 0.15) * (win / Math.max(0.2, state.length))) % 1;
        const uc = Math.max(0, Math.min(1, uu)), c = curve.getPointAt(uc), { side, upv } = frameAt(uc);
        const rr = Rc * Math.sqrt(s.r);
        dummy.position.copy(c).addScaledVector(side, (cc.x + Math.cos(s.a) * rr) * AX).addScaledVector(upv, (cc.y + Math.sin(s.a) * rr) * AY);
        dummy.scale.setScalar(cellR);
        dummy.rotation.set(s.spin + t * 0.5, s.spin, 0);
        dummy.updateMatrix();
        cells.setMatrixAt(k, dummy.matrix);
        s.u = (s.u + dt * 0.08) % 1;
      });
      cells.instanceMatrix.needsUpdate = true;
    }
    // the flow bubbles: a window round you, as wide as 40 of you; laminar, the beat surging it
    if (bubbles) {
      const r = rHere, Wb = Math.min(0.02, 40 * len), R = Math.min(0.95 * r, Wb), cb = camLat.clone().multiplyScalar(1 - R / (0.95 * r));
      const vShip = state.paused || state.arrived || state.hold ? 0 : state.speed * Math.max(0.4, Math.min(1, 0.006 / Math.max(1e-6, r))) * (0.7 + 0.6 * beat) * Math.pow(10, -0.9 * state.youShown);
      const vMax = 1.3 * Math.max(vShip, state.speed * 0.3 * Math.pow(10, -0.9 * state.youShown)) * (0.8 + 0.6 * beat);
      const near = Wb < 0.5 * r, c0 = curve.getPointAt(state.u), { tan: t0, side: s0, upv: u0 } = frameAt(state.u);
      const pos = bubbles.geometry.attributes.position, p = new THREE.Vector3();
      bubbles.userData.seeds.forEach((s, k) => {
        const lx = cb.x + Math.cos(s.a) * s.r * R, ly = cb.y + Math.sin(s.a) * s.r * R, rho = Math.min(1, Math.hypot(lx, ly) / r);
        s.du += ((vMax * (1 - rho * rho) - vShip) * dt) / Wb;
        if (s.du > 1 || s.du < -1) { s.du = s.du > 1 ? -1 : 1; s.a = Math.random() * 6.283; s.r = Math.sqrt(Math.random()); }
        if (near) p.copy(c0).addScaledVector(t0, s.du * Wb).addScaledVector(s0, lx * AX).addScaledVector(u0, ly * AY);
        else {
          const uu = Math.max(0, Math.min(1, state.u + (s.du * Wb) / state.length)), c = curve.getPointAt(uu), { side: sd, upv: uv } = frameAt(uu);
          p.copy(c).addScaledVector(sd, lx * AX).addScaledVector(uv, ly * AY);
        }
        pos.setXYZ(k, p.x, p.y, p.z);
      });
      pos.needsUpdate = true;
      bubbles.material.size = Wb * 0.022; // the same look at every size: as big against the window round you
    }
  }
  renderer.render(scene, camera);
  stepBuoys(t);
  stepSignal(t, dt);
  for (const b of buoys) b.group.visible = bedOf() === b.bed;
  if ((hudTick += dt) > 0.1) { hudTick = 0; hud(); }
  drawGlasses();
  requestAnimationFrame(frame);
}

// ---------------------------------------------------------------- start
state.from = PLACES[params.get('from')] ? params.get('from') : 'heart';
state.to = PLACES[params.get('to')] ? params.get('to') : 'brain';
// a voyage to where it would start (?to=heart, the heart's address in the USM's model) comes the other way
if (state.from === state.to) state.from = state.to === 'heart' ? 'brain' : 'heart';
state.via = PLACES[params.get('via')] ? params.get('via') : '';
state.view = params.get('view') === 'inside' ? 'inside' : 'outside';
state.fluor = params.get('fluor') === '1';
$('vy-fluor').checked = state.fluor;
const s0 = Number(params.get('sigma'));
if ([5, 6, 7, 8].includes(s0)) state.sigma = s0;
$('vy-sigma').value = state.sigma;
{ const y0 = Number(params.get('you')); if (y0 > 0 && y0 <= 3) { state.youLog = state.youShown = y0; } setYou(state.youLog); }
buildPlan();
const tt = treeTotals();
$('vy-totals').textContent = `${TOTALS.quoted}; ${TOTALS.note}. Here, Murray's law hung under these named vessels (${(tt.named_m).toFixed(1)} m of them) down to 8 µm gives about ${(tt.capillaries / 1e9).toFixed(0)} billion capillaries (from a 25 mm aorta, ${generations(25)} halvings): the counts' order.`;
$('vy-back').onclick = () => { location.href = params.get('back') === 'bodymap' ? './bodymap.html' : params.get('back') === 'ship' ? './ship.html?view=cockpit&rest=1' : './index.html'; };
if (params.get('back') === 'bodymap') $('vy-back').textContent = '◂ THE BODY MAP';
if (params.get('back') === 'ship') $('vy-back').textContent = '◂ THE COCKPIT';
if (BUOY) {
  $('vy-buoy').hidden = false;
  $('vy-buoy-what').textContent = `${sensationOf(BUOY.sensation).label.toLowerCase()}, ${['none', 'mild', 'moderate', 'severe'][BUOY.intensity]}: inside, ${BED_PARAM || 'the bed'}${params.get('map') ? `; in the brain, ${params.get('map')}` : ''}`;
  $('vy-launch').onclick = launchBuoy;
  openMidi();
}
// the homunculus (ISS-146): at the somatosensory strip, Penfield's order down it, the place mapped lit
if (HOMUNCULUS.includes(params.get('part') ?? '') && /^s1-/.test(params.get('to') ?? '')) {
  const box = $('vy-homunculus');
  box.hidden = false;
  box.innerHTML = `<b>THE STRIP, TOP TO SIDE</b> (Penfield)<ol>${HOMUNCULUS.map(p => `<li${p === params.get('part') ? ' class="is-here"' : ''}>${p}</li>`).join('')}</ol>`;
}
// for the checks and the tour language: the state, and a way to fly
window.voyage = { get state() { return { plan: [...state.plan], u: state.u, sigma: state.sigma, view: state.view, bed: bedOf(), manual: state.manual, buoys: buoys.map(b => ({ sensation: b.sensation, bed: b.bed, pings: b.last + 1 })), markers: [...marker.passed], midiNotes, anatomy: anatomy.loaded }; },
  openMidi,
  launch: launchBuoy,
  fly(from, to, via = '') { state.from = from; state.to = to; state.via = via; state.view = 'inside'; state.sigma = 8; buildPlan(); },
  set sigma(s) { state.sigma = s; $('vy-sigma').value = s; },
  set speed(v) { state.speed = v; },
  set you(v) { setYou(v); },
  get web() { return inside.userData.web ?? null; },
  through,
  set look(v) { state.look.set(v[0], v[1]); },
  get you() { return { log: state.youLog, shown: state.youShown, length: youLen(state.youLog), bubbles: bubbles?.userData.seeds.length ?? 0, cellScale: cells ? new THREE.Matrix4().fromArray(cells.instanceMatrix.array.slice(0, 16)).getMaxScaleOnAxis() : 0 }; } };
requestAnimationFrame(frame);
