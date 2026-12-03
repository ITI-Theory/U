// flight3d.js: the FLY stop of the mind-body explorer (ISS-052). A slow flight forward
// through a fractal world that matches the sector of the current level (H-AL's "Fractal
// Flight": one natural form per sector, uat/RC3/hal-flight-2026-10-10.md):
//   cosmological  the cosmic web: galaxies on filaments around voids
//   micro-physical the quantum foam: flickering bubbles on an interference lattice
//   organismal    an inner sea: fractal coral and flowers, plankton in a current
//   collective    a murmuration: a flock flowing like a fluid over a plain
//   geological    folded strata of rock, dust in the wind
//   network / systemic  a lattice of nodes with gold channels
//   river         the River Film's container: a jungle river going upriver at dusk (The
//                 Tensor, SETTING: RIVER); it narrows towards the encounter and widens on
//                 the way back, fear darkens the water, safety warms the light, the mist
//                 closes in as language falls away
// Everything drifts with one flow field (the fluid), speed rises with Phi, POKE is a surge.
// The world is two copies of one tile that leapfrog past the camera. Mono or stereo (SBS).

import { stereoDepth, updateStereo } from './stereo-depth.js';
import * as THREE from 'three';
import { applyLook } from './look.js';

const TILE = 60;
const mod = (n, m) => ((n % m) + m) % m;

function seeded(seed) {
  let s = seed >>> 0;
  return () => (s = (Math.imul(s, 1664525) + 1013904223) >>> 0) / 4294967296;
}

const WORLDS = {
  cosmological: { fog: '#03040c', name: 'THE COSMIC WEB', motes: '#9fd8ff' },
  'micro-physical': { fog: '#070414', name: 'THE QUANTUM FOAM', motes: '#cfe8ff' },
  organismal: { fog: '#031a22', name: 'THE INNER SEA', motes: '#bff6e8' },
  collective: { fog: '#141225', name: 'THE MURMURATION', motes: '#e8e0ff' },
  geological: { fog: '#140c08', name: 'THE FOLDED STRATA', motes: '#ffd9b0' },
  network: { fog: '#0a0a14', name: 'THE NETWORK', motes: '#ffe6a0' },
  mind: { fog: '#05030c', name: 'THE MANDELBULB · THE MIND', motes: '#ffb6e8' },
  cave: { fog: '#07020f', name: 'THE NEON CAVE · INSIDE THE FRACTAL', motes: '#ff7ad9' },
  stargate: { fog: '#000000', name: 'THE STARGATE · BEYOND THE INFINITE', motes: '#ffffff' },
  river: { fog: '#1b1f16', name: 'THE RIVER · UPRIVER', motes: '#ffe9a8' },
};
WORLDS.systemic = WORLDS.network;
WORLDS['named-solution'] = WORLDS.organismal;
export const worldName = sector => (WORLDS[sector] ?? WORLDS.organismal).name;
// the world of a level: its sector, except where a level reads better as another world
const LEVEL_WORLDS = { 'cellular-synaptic': 'organismal', molecular: 'organismal', 'whole-brain-cemi': 'mind', 'human-vertebrate': 'organismal', dyad: 'organismal', 'animal-swarm': 'collective', 'human-group': 'collective' };
export const worldFor = (levelId, sector) => LEVEL_WORLDS[levelId] ?? (WORLDS[sector] ? sector : 'organismal');

function points(positions, colors, size, opacity = 0.9) {
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(positions, 3));
  if (colors) g.setAttribute('color', new THREE.Float32BufferAttribute(colors, 3));
  return new THREE.Points(g, new THREE.PointsMaterial({ size, vertexColors: Boolean(colors), color: colors ? '#ffffff' : '#ffffff', transparent: true, opacity, depthWrite: false, blending: THREE.AdditiveBlending, sizeAttenuation: true }));
}

function lines(positions, color, opacity) {
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(positions, 3));
  return new THREE.LineSegments(g, new THREE.LineBasicMaterial({ color, transparent: true, opacity, depthWrite: false, blending: THREE.AdditiveBlending }));
}

// ---------------------------------------------------------------- tiles per sector

function cosmicWeb(rand) {
  const group = new THREE.Group();
  const nodes = Array.from({ length: 70 }, () => [(rand() - 0.5) * 40, (rand() - 0.5) * 22, -rand() * TILE]);
  const pos = [];
  const col = [];
  const c = new THREE.Color();
  for (const [i, a] of nodes.entries()) {
    const near = nodes.map((b, j) => [j, Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2])]).filter(([j]) => j !== i).sort((x, y) => x[1] - y[1]).slice(0, 3);
    for (const [j, d] of near) {
      if (j < i || d > 16) continue;
      const b = nodes[j];
      const n = Math.round(d * 9);
      for (let k = 0; k < n; k++) {
        const s = k / n;
        const jitter = 0.35 * Math.sin(Math.PI * s);
        pos.push(a[0] + (b[0] - a[0]) * s + (rand() - 0.5) * jitter, a[1] + (b[1] - a[1]) * s + (rand() - 0.5) * jitter, a[2] + (b[2] - a[2]) * s + (rand() - 0.5) * jitter);
        c.setHSL(0.58 + 0.08 * rand(), 0.8, 0.45 + 0.3 * rand());
        col.push(c.r, c.g, c.b);
      }
    }
  }
  group.add(points(pos, col, 0.16, 0.9));
  const gpos = [];
  const gcol = [];
  for (const [x, y, z] of nodes) {
    for (let k = 0; k < 40; k++) {
      const r = 0.9 * Math.pow(rand(), 2);
      const a = rand() * Math.PI * 2;
      gpos.push(x + Math.cos(a) * r, y + (rand() - 0.5) * r * 0.5, z + Math.sin(a) * r);
      c.setHSL(0.08 + 0.1 * rand(), 0.9, 0.7);
      gcol.push(c.r, c.g, c.b);
    }
  }
  group.add(points(gpos, gcol, 0.22, 1));
  return group;
}

function quantumFoam(rand) {
  const group = new THREE.Group();
  const geometry = new THREE.SphereGeometry(1, 12, 8);
  const material = new THREE.MeshBasicMaterial({ color: '#8fb6ff', wireframe: true, transparent: true, opacity: 0.18, depthWrite: false, blending: THREE.AdditiveBlending });
  const count = 260;
  const foam = new THREE.InstancedMesh(geometry, material, count);
  const m = new THREE.Matrix4();
  const seeds = [];
  for (let i = 0; i < count; i++) {
    const p = [(rand() - 0.5) * 30, (rand() - 0.5) * 18, -rand() * TILE];
    seeds.push({ p, r: 0.2 + 1.4 * rand() ** 2, f: 0.5 + 2 * rand(), ph: rand() * 6.28 });
    m.makeTranslation(...p);
    foam.setMatrixAt(i, m);
  }
  group.add(foam);
  const lat = [];
  for (let z = 0; z > -TILE; z -= 3) {
    for (let x = -15; x <= 15; x += 3) lat.push(x, -9, z, x, 9, z);
    for (let y = -9; y <= 9; y += 3) lat.push(-15, y, z, 15, y, z);
  }
  group.add(lines(lat, '#6a4cff', 0.07));
  group.userData.animate = t => {
    const s = new THREE.Vector3();
    const q = new THREE.Quaternion();
    for (const [i, b] of seeds.entries()) {
      const k = b.r * (0.4 + 0.6 * Math.abs(Math.sin(t * b.f + b.ph)));
      m.compose(new THREE.Vector3(...b.p), q, s.set(k, k, k));
      foam.setMatrixAt(i, m);
    }
    foam.instanceMatrix.needsUpdate = true;
  };
  return group;
}

// a fractal branch (L-system-like), as line segments; flowers at the tips
function branch(out, tips, rand, x, y, z, dir, len, depth) {
  const end = [x + dir[0] * len, y + dir[1] * len, z + dir[2] * len];
  out.push(x, y, z, ...end);
  if (depth === 0) {
    tips.push(end);
    return;
  }
  const n = 2 + (rand() < 0.4 ? 1 : 0);
  for (let i = 0; i < n; i++) {
    const a = rand() * Math.PI * 2;
    const spread = 0.55;
    const d = new THREE.Vector3(dir[0] + Math.cos(a) * spread, dir[1] + 0.25, dir[2] + Math.sin(a) * spread).normalize();
    branch(out, tips, rand, ...end, [d.x, d.y, d.z], len * (0.62 + 0.15 * rand()), depth - 1);
  }
}

function innerSea(rand) {
  const group = new THREE.Group();
  const seg = [];
  const tips = [];
  for (let i = 0; i < 46; i++) {
    const floor = rand() < 0.75;
    const x = (rand() - 0.5) * 34;
    const z = -rand() * TILE;
    const y = floor ? -7 : 7;
    const dir = floor ? [0, 1, 0] : [0, -1, 0];
    const startTips = tips.length;
    branch(seg, tips, rand, x, y, z, dir, 1.4 + rand() * 1.4, 4);
    if (!floor) for (let k = startTips; k < tips.length; k++) tips[k][1] = Math.min(tips[k][1], 7);
  }
  group.add(lines(seg, '#ff7aa8', 0.5));
  const fpos = [];
  const fcol = [];
  const c = new THREE.Color();
  for (const [x, y, z] of tips) {
    const hue = rand();
    for (let p = 0; p < 7; p++) {
      const a = (p / 7) * Math.PI * 2;
      for (let k = 1; k <= 3; k++) {
        fpos.push(x + Math.cos(a) * 0.09 * k, y + 0.04 * k, z + Math.sin(a) * 0.09 * k);
        c.setHSL(hue, 0.85, 0.55 + 0.1 * k);
        fcol.push(c.r, c.g, c.b);
      }
    }
  }
  group.add(points(fpos, fcol, 0.14, 1));
  const sand = new THREE.Mesh(new THREE.PlaneGeometry(40, TILE, 40, 60), new THREE.MeshBasicMaterial({ color: '#1c6f78', wireframe: true, transparent: true, opacity: 0.12 }));
  sand.rotation.x = -Math.PI / 2;
  sand.position.set(0, -7.2, -TILE / 2);
  group.add(sand);
  return group;
}

function murmuration(rand) {
  const group = new THREE.Group();
  const plain = new THREE.Mesh(new THREE.PlaneGeometry(60, TILE, 30, 40), new THREE.MeshBasicMaterial({ color: '#5a4a9a', wireframe: true, transparent: true, opacity: 0.14 }));
  plain.rotation.x = -Math.PI / 2;
  plain.position.set(0, -8, -TILE / 2);
  group.add(plain);
  const n = 2400;
  const home = [];
  for (let i = 0; i < n; i++) {
    const cluster = Math.floor(rand() * 3);
    home.push({ cx: (cluster - 1) * 9, cz: -10 - cluster * 18, u: rand() * 6.28, v: rand() * 6.28, r: 2 + 3 * rand() });
  }
  // THE MURMURATION's birds (ISS-150; the author: "animal swarm fly looks like stars"): each a chevron, nose along its
  // flight, banked a little; a wave of shade rolls through the flock as birds turn edge-on, as a real murmuration
  // ripples dark across the sky
  const wing = new THREE.BufferGeometry();
  wing.setAttribute('position', new THREE.BufferAttribute(new Float32Array([
    0, 0, 0.13, -0.3, 0.05, -0.1, -0.05, 0, -0.02,
    0, 0, 0.13, 0.05, 0, -0.02, 0.3, 0.05, -0.1]), 3));
  const flock = new THREE.InstancedMesh(wing, new THREE.MeshBasicMaterial({ color: '#ffffff', side: THREE.DoubleSide }), n);
  flock.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
  group.add(flock);
  const at = (h, t, out) => {
    const u = h.u + t * 0.3;
    const v = h.v + t * 0.21;
    const wob = 1 + 0.35 * Math.sin(t * 0.4 + h.cx);
    return out.set(h.cx + Math.sin(u) * Math.cos(v) * h.r * 2.2 * wob + 3 * Math.sin(t * 0.25 + h.cz),
      2 + Math.sin(v * 2) * h.r * 0.5 + 1.5 * Math.cos(t * 0.3 + h.cx),
      h.cz + Math.cos(u) * h.r * 1.3);
  };
  const bird = new THREE.Object3D(), ahead = new THREE.Vector3(), shade = new THREE.Color(), base = new THREE.Color('#e8e0ff');
  group.userData.animate = t => {
    for (const [i, h] of home.entries()) {
      at(h, t, bird.position);
      bird.lookAt(at(h, t + 0.05, ahead));
      const wave = Math.sin(bird.position.x * 0.35 - bird.position.z * 0.2 + t * 1.3);
      bird.rotateZ(0.6 * wave);
      bird.scale.setScalar(0.38);
      bird.updateMatrix();
      flock.setMatrixAt(i, bird.matrix);
      flock.setColorAt(i, shade.copy(base).multiplyScalar(0.3 + 0.7 * (0.5 + 0.5 * Math.cos(1.6 * wave))));
    }
    flock.instanceMatrix.needsUpdate = true;
    if (flock.instanceColor) flock.instanceColor.needsUpdate = true;
  };
  group.userData.animate(0);
  return group;
}

function foldedStrata(rand) {
  const group = new THREE.Group();
  const c = new THREE.Color();
  for (let k = 0; k < 9; k++) {
    const g = new THREE.PlaneGeometry(50, TILE, 50, 60);
    g.rotateX(-Math.PI / 2);
    const p = g.attributes.position;
    const amp = 1.5 + rand() * 2;
    const ph = rand() * 6;
    for (let i = 0; i < p.count; i++) {
      const x = p.getX(i);
      const z = p.getZ(i);
      p.setY(i, -9 + k * 1.1 + amp * Math.sin(z * 0.12 + ph + 0.3 * Math.sin(x * 0.1)) * Math.exp(-((x / 22) ** 2)));
    }
    c.setHSL(0.05 + 0.03 * k, 0.6, 0.35 + 0.03 * k);
    const mesh = new THREE.Mesh(g, new THREE.MeshBasicMaterial({ color: c.clone(), wireframe: true, transparent: true, opacity: 0.22 }));
    mesh.position.z = -TILE / 2;
    group.add(mesh);
  }
  return group;
}

function networkWorld(rand) {
  const group = new THREE.Group();
  const nodes = Array.from({ length: 90 }, () => [(rand() - 0.5) * 30, (rand() - 0.5) * 18, -rand() * TILE]);
  const seg = [];
  for (const [i, a] of nodes.entries()) {
    for (const [j, b] of nodes.entries()) {
      if (j <= i) continue;
      const d = Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]);
      if (d < 7.5) seg.push(...a, a[0], b[1], a[2], a[0], b[1], a[2], ...b);
    }
  }
  group.add(lines(seg, '#ffd166', 0.35));
  group.add(points(nodes.flat(), null, 0.4, 1));
  return group;
}

// a soft round sprite (mist), drawn once
let softDotTexture = null;
function softDot() {
  if (softDotTexture) return softDotTexture;
  const c = document.createElement('canvas');
  c.width = c.height = 64;
  const g = c.getContext('2d');
  const grad = g.createRadialGradient(32, 32, 0, 32, 32, 32);
  grad.addColorStop(0, 'rgba(255,255,255,1)');
  grad.addColorStop(0.4, 'rgba(255,255,255,0.35)');
  grad.addColorStop(1, 'rgba(255,255,255,0)');
  g.fillStyle = grad;
  g.fillRect(0, 0, 64, 64);
  softDotTexture = new THREE.CanvasTexture(c);
  return softDotTexture;
}

// The river: water (waves shaded by their slope), two jungle banks of hills and trees, mist.
// The banks are named so the renderer can move them (the river narrows with story-time).
function river(rand) {
  const group = new THREE.Group();
  const W = 70;
  const water = new THREE.PlaneGeometry(W, TILE, 70, 90);
  water.rotateX(-Math.PI / 2);
  const wp = water.attributes.position;
  const wc = new Float32Array(wp.count * 3);
  water.setAttribute('color', new THREE.BufferAttribute(wc, 3));
  const waterMesh = new THREE.Mesh(water, new THREE.MeshBasicMaterial({ vertexColors: true, color: '#ffffff' }));
  waterMesh.position.set(0, -2, -TILE / 2);
  waterMesh.name = 'water';
  group.add(waterMesh);
  const trunk = new THREE.ConeGeometry(0.9, 4.5, 6);
  trunk.translate(0, 2.25, 0);
  for (const side of [-1, 1]) {
    const bank = new THREE.Group();
    bank.name = side < 0 ? 'bankL' : 'bankR';
    const hill = new THREE.PlaneGeometry(26, TILE, 26, 60);
    hill.rotateX(-Math.PI / 2);
    const hp = hill.attributes.position;
    const hc = new Float32Array(hp.count * 3);
    const c = new THREE.Color();
    for (let i = 0; i < hp.count; i++) {
      const x = hp.getX(i) * side + 13;          // 0 at the water's edge, 26 inland
      const z = hp.getZ(i);
      const h = Math.min(6, x * 0.35) + 1.2 * Math.sin(z * 0.21 + x * 0.3) + 0.6 * Math.sin(z * 0.63);
      hp.setY(i, -2.2 + Math.max(0, h));
      const v = 0.006 + 0.012 * Math.min(1, x / 10) + 0.004 * Math.sin(z * 0.1);
      hc.set([v * 0.8, v * 1.4, v * 0.7], i * 3);
    }
    hill.setAttribute('color', new THREE.BufferAttribute(hc, 3));
    const hillMesh = new THREE.Mesh(hill, new THREE.MeshBasicMaterial({ vertexColors: true }));
    hillMesh.position.set(side * 13, 0, -TILE / 2);
    bank.add(hillMesh);
    // the jungle: dark cones, denser and taller towards the water's edge
    const n = 320;
    const trees = new THREE.InstancedMesh(trunk, new THREE.MeshBasicMaterial({ color: '#16261a' }), n);
    const m = new THREE.Matrix4();
    const q = new THREE.Quaternion();
    const s = new THREE.Vector3();
    for (let i = 0; i < n; i++) {
      const x = Math.pow(rand(), 1.6) * 24 + 0.4;
      const z = -rand() * TILE;
      const h = Math.min(6, x * 0.35) + 1.2 * Math.sin(z * 0.21 + x * 0.3) + 0.6 * Math.sin(z * 0.63);
      const k = 0.6 + rand() * 1.4 + (x < 5 ? 0.6 : 0);
      s.set(k * (0.7 + rand() * 0.6), k * (0.8 + rand() * 1.2), k * (0.7 + rand() * 0.6));
      m.compose(new THREE.Vector3(side * x, -2.3 + Math.max(0, h), z + TILE / 2), q, s);
      trees.setMatrixAt(i, m);
      const f = 0.45 + rand() * 0.55;
      c.setRGB(f * (0.8 + rand() * 0.2), f, f * (0.75 + rand() * 0.2), THREE.LinearSRGBColorSpace);
      trees.setColorAt(i, c);
    }
    trees.position.set(0, 0, -TILE / 2);
    bank.add(trees);
    group.add(bank);
  }
  // mist over the water
  const mist = [];
  for (let i = 0; i < 700; i++) mist.push((rand() - 0.5) * 30, -1.95 + rand() * 1.0, -rand() * TILE);
  const mg = new THREE.BufferGeometry();
  mg.setAttribute('position', new THREE.Float32BufferAttribute(mist, 3));
  const mistPoints = new THREE.Points(mg, new THREE.PointsMaterial({
    size: 1.6, map: softDot(), color: '#dfe6d0', transparent: true, opacity: 0.05, depthWrite: false, sizeAttenuation: true,
  }));
  mistPoints.name = 'mist';
  group.add(mistPoints);
  group.userData.animate = t => {
    const tint = group.userData.tint ?? { r: 0.2, g: 0.25, b: 0.22 };
    for (let i = 0; i < wp.count; i++) {
      const x = wp.getX(i);
      const z = wp.getZ(i);
      const y = 0.09 * Math.sin(x * 0.7 + t * 1.1 + z * 0.35) + 0.06 * Math.sin(z * 1.3 - t * 1.7 + x * 0.2);
      wp.setY(i, y);
      const slope = 0.7 * Math.cos(x * 0.7 + t * 1.1 + z * 0.35) + 0.5 * Math.cos(z * 1.3 - t * 1.7 + x * 0.2);
      const glint = Math.max(0, slope) ** 8 * 0.25;
      const b = 0.75 + 0.25 * slope;
      wc[i * 3] = tint.r * b + glint;
      wc[i * 3 + 1] = tint.g * b + glint * 0.9;
      wc[i * 3 + 2] = tint.b * b + glint * 0.7;
    }
    wp.needsUpdate = true;
    water.attributes.color.needsUpdate = true;
  };
  return group;
}

// THE FLUID (ISS-052: "fluid as a real flow solver"): the motes ride an incompressible 2D flow
// across the view, solved each frame on a coarse grid by Stam's stable fluids (semi-Lagrangian
// advection, a pressure projection by Jacobi iterations, so the flow is divergence-free), periodic at
// the edges. Three slow stirrers keep it moving, harder as the field Φ rises; POKE throws a vortex in.
// The forward drift (the flight's speed) is added on top. A picture of a flow, not a model of one.
function createFluid(W = 48, H = 28, spanX = 24, spanY = 14) {
  const n = W * H, h = spanX / W;
  let u = new Float32Array(n), v = new Float32Array(n);
  const u0 = new Float32Array(n), v0 = new Float32Array(n), p = new Float32Array(n), div = new Float32Array(n);
  const id = (i, j) => (((j % H) + H) % H) * W + (((i % W) + W) % W);
  const bilerp = (f, x, y) => {
    const i = Math.floor(x), j = Math.floor(y), a = x - i, c = y - j;
    return (1 - a) * (1 - c) * f[id(i, j)] + a * (1 - c) * f[id(i + 1, j)] + (1 - a) * c * f[id(i, j + 1)] + a * c * f[id(i + 1, j + 1)];
  };
  function swirl(cx, cy, strength, R, dt) {   // tangential push round (cx, cy), in cells
    for (let j = Math.floor(cy - R); j <= cy + R; j++) {
      for (let i = Math.floor(cx - R); i <= cx + R; i++) {
        const dx = i - cx, dy = j - cy, d = Math.hypot(dx, dy);
        if (d < 0.5 || d > R) continue;
        const f = strength * (1 - d / R) * dt;
        const k = id(i, j);
        u[k] += (-dy / d) * f;
        v[k] += (dx / d) * f;
      }
    }
  }
  return {
    // velocities in cells per second; stirrers: [{ x, y (cells), strength, r }]
    step(dt, stirrers) {
      for (const st of stirrers) swirl(st.x, st.y, st.strength, st.r, dt);
      u0.set(u); v0.set(v);
      for (let j = 0; j < H; j++) for (let i = 0; i < W; i++) {
        const k = j * W + i;
        u[k] = bilerp(u0, i - dt * u0[k], j - dt * v0[k]);
        v[k] = bilerp(v0, i - dt * u0[k], j - dt * v0[k]);
      }
      for (let j = 0; j < H; j++) for (let i = 0; i < W; i++) {
        div[j * W + i] = -0.5 * (u[id(i + 1, j)] - u[id(i - 1, j)] + v[id(i, j + 1)] - v[id(i, j - 1)]);
      }
      p.fill(0);
      for (let it = 0; it < 20; it++) {
        for (let j = 0; j < H; j++) for (let i = 0; i < W; i++) {
          p[j * W + i] = (div[j * W + i] + p[id(i - 1, j)] + p[id(i + 1, j)] + p[id(i, j - 1)] + p[id(i, j + 1)]) / 4;
        }
      }
      for (let j = 0; j < H; j++) for (let i = 0; i < W; i++) {
        const k = j * W + i;
        u[k] = 0.995 * (u[k] - 0.5 * (p[id(i + 1, j)] - p[id(i - 1, j)]));
        v[k] = 0.995 * (v[k] - 0.5 * (p[id(i, j + 1)] - p[id(i, j - 1)]));
      }
    },
    // the flow at a world point (x across, y up), in world units per second
    at(x, y) {
      const cx = (x + spanX / 2) / h, cy = (y + spanY / 2) / h;
      return [bilerp(u, cx, cy) * h, bilerp(v, cx, cy) * h];
    },
    vortex(x, y, strength) { swirl((x + spanX / 2) / h, (y + spanY / 2) / h, strength, 7, 1); },
    get size() { return [W, H]; },
  };
}

const BUILDERS = { river, cosmological: cosmicWeb, 'micro-physical': quantumFoam, organismal: innerSea, collective: murmuration, geological: foldedStrata, network: networkWorld, systemic: networkWorld, 'named-solution': innerSea };

// ---------------------------------------------------------------- the Mandelbulb, raymarched

// A full-screen quad whose shader marches a ray per pixel into a power-p Mandelbulb
// (distance estimate). The ray comes from the eye camera being rendered, so stereo works.
// FLY dives into it: the camera falls towards a point on the surface, its distance
// shrinking exponentially (faster with Phi, POKE pushes deeper), at a fixed high detail;
// at the limit of float precision a burst, and a new dive. The shape holds still during
// a dive (power, morph and detail are fixed when it starts).
// With an emotional score (The Tensor) the camera orbits instead, as the score sets.
const BULB_FRAG = `
precision highp float;
uniform vec2 uRes;
uniform vec4 uView;          // viewport x, y, w, h in pixels
uniform mat4 uCamWorld;
uniform mat4 uProjInv;
uniform float uPower;
uniform float uTime;
uniform float uPhi;
uniform float uSurge;
uniform float uScore;   // 1 when an emotional score drives the picture (The Tensor)
uniform float uIters;   // iterations (detail) during a dive
uniform float uMorph;   // the slow twist of the shape (fixed during a dive)
uniform float uFade;    // 0 clear, 1 the burst between dives
uniform float uTexture; // kappa_t: 0 smooth and tonal, 1 granular (grain and hard edges)
float grain() { return fract(sin(dot(gl_FragCoord.xy + floor(uTime * 24.0) * 7.31, vec2(12.9898, 78.233))) * 43758.5453) - 0.5; }
uniform float uS, uF, uA, uG, uPV;
float de(vec3 p, out float trap) {
  vec3 z = p; float dr = 1.0; float r = 0.0; trap = 1e9;
  float iters = uScore > 0.5 ? 3.0 + 6.0 * uPV : uIters;
  for (int i = 0; i < 18; i++) {
    if (float(i) >= iters) break;
    r = length(z);
    if (r > 2.0) break;
    float th = acos(clamp(z.z / r, -1.0, 1.0)) * uPower + uMorph;
    float ph = atan(z.y, z.x) * uPower;
    dr = pow(r, uPower - 1.0) * uPower * dr + 1.0;
    float zr = pow(r, uPower);
    z = zr * vec3(sin(th) * cos(ph), sin(th) * sin(ph), cos(th)) + p;
    trap = min(trap, length(z.xy));
  }
  return 0.5 * log(r) * r / dr;
}
void main() {
  vec2 ndc = ((gl_FragCoord.xy - uView.xy) / uView.zw) * 2.0 - 1.0;
  vec4 target = uProjInv * vec4(ndc, 1.0, 1.0);
  vec3 dir = normalize((uCamWorld * vec4(normalize(target.xyz / target.w), 0.0)).xyz);
  vec3 ro = (uCamWorld * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
  float t = 0.0; float trap = 0.0; float steps = 0.0; bool hit = false;
  for (int i = 0; i < 110; i++) {
    vec3 p = ro + dir * t;
    float d = de(p, trap);
    if (d < 0.0008 * t) { hit = true; break; }
    t += d * 0.9;
    steps += 1.0;
    if (t > 8.0) break;
  }
  vec3 bg = vec3(0.02, 0.012, 0.05) + 0.05 * vec3(0.6, 0.2, 0.9) * (1.0 - abs(dir.y));
  vec3 flash = vec3(1.0, 0.86, 0.96);
  if (!hit) { gl_FragColor = vec4(mix(bg + vec3(0.9, 0.3, 0.7) * 0.004 * steps * (0.6 + uSurge) + 0.12 * uTexture * grain(), flash, uFade), 1.0); return; }
  vec3 p = ro + dir * t;
  float tt;
  vec2 e = vec2(0.0006 * t, 0.0);
  vec3 n = normalize(vec3(de(p + e.xyy, tt) - de(p - e.xyy, tt), de(p + e.yxy, tt) - de(p - e.yxy, tt), de(p + e.yyx, tt) - de(p - e.yyx, tt)));
  vec3 cool = mix(vec3(0.25, 0.35, 1.0), vec3(1.0, 0.3, 0.75), clamp(trap, 0.0, 1.0));
  vec3 warm = mix(vec3(1.0, 0.55, 0.2), vec3(1.0, 0.2, 0.45), clamp(trap, 0.0, 1.0));
  vec3 base = mix(cool, warm, uPhi);
  float light = 1.0;
  float rim = 0.25;
  if (uScore > 0.5) {
    // The Tensor's visual map: safety warm and light, fear cold with hard edges,
    // grief desaturated, awe the power (set on the CPU)
    base = mix(cool, warm, uS);
    base = mix(base, vec3(0.35, 0.55, 1.0), 0.55 * uF);
    base = mix(base, vec3(dot(base, vec3(0.3, 0.59, 0.11))), 0.8 * uG);
    light = 0.45 + 0.75 * uS + 0.3 * uA;
    rim = 0.15 + 0.7 * uF;
  }
  rim *= 1.0 + 1.5 * uTexture;
  float diff = clamp(dot(n, normalize(vec3(0.6, 0.8, 0.4))), 0.0, 1.0);
  diff = mix(diff, step(0.5, diff) * 0.8 + 0.2 * diff, 0.6 * uTexture);
  float ao = 1.0 - steps / 110.0;
  vec3 col = light * base * (0.25 + 0.75 * diff) * ao + rim * pow(1.0 - abs(dot(n, -dir)), 3.0) * vec3(1.0, 0.8, 1.0);
  col = mix(col, bg, clamp(t / 8.0, 0.0, 1.0));
  col += 0.3 * uTexture * grain() * (0.4 + col);
  gl_FragColor = vec4(mix(col, flash, uFade), 1.0);
}`;

function createBulb() {
  const material = new THREE.ShaderMaterial({
    vertexShader: 'void main() { gl_Position = vec4(position.xy, 0.0, 1.0); }',
    fragmentShader: BULB_FRAG,
    uniforms: {
      uRes: { value: new THREE.Vector2() }, uView: { value: new THREE.Vector4() },
      uCamWorld: { value: new THREE.Matrix4() }, uProjInv: { value: new THREE.Matrix4() },
      uPower: { value: 8 }, uTime: { value: 0 }, uPhi: { value: 0 }, uSurge: { value: 0 },
      uScore: { value: 0 }, uS: { value: 0 }, uF: { value: 0 }, uA: { value: 0 }, uG: { value: 0 }, uPV: { value: 0 },
      uIters: { value: 9 }, uMorph: { value: 0 }, uFade: { value: 0 }, uTexture: { value: 0 },
    },
    depthTest: false, depthWrite: false,
  });
  const quad = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), material);
  quad.frustumCulled = false;
  const scene = new THREE.Scene();
  scene.add(quad);
  const ortho = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);
  return {
    render(renderer, eye, view, state) {
      const u = material.uniforms;
      u.uView.value.copy(view);
      eye.updateMatrixWorld();
      u.uCamWorld.value.copy(eye.matrixWorld);
      u.uProjInv.value.copy(eye.projectionMatrixInverse);
      const sc = state.score;
      u.uScore.value = sc ? 1 : 0;
      if (sc) for (const k of ['S', 'F', 'A', 'G', 'PV']) u[`u${k}`].value = sc[k];
      u.uPower.value = sc ? 2 + 6 * sc.A : state.power;
      u.uIters.value = state.iters ?? 9;
      u.uMorph.value = state.morph ?? state.time * 0.05;
      u.uFade.value = state.fade ?? 0;
      u.uTexture.value = state.texture ?? 0;
      u.uTime.value = state.time;
      u.uPhi.value = state.phi;
      u.uSurge.value = state.surge;
      renderer.render(scene, ortho);
    },
  };
}

// ---------------------------------------------------------------- the neon cave, raymarched

// Inside a fractal (author, 17 Oct: "psytrance 3d mandelbulb fractal neon cave"): an
// Apollonian packing (sphere inversions folded into a lattice, an endless cave of
// bubbles and arches) with a tunnel carved along a winding path, so the flight never
// hits a wall. Dark stone; neon veins where the orbit trap runs thin (cyan, magenta,
// violet, lime); a glow gathered along every ray; pulses of light travelling down the
// tunnel; violet haze. With a score: awe opens the cave (the inversion scale), safety
// warms the neon, fear narrows the tunnel and turns it cold and hard, grief takes the
// colour out, pre-verbal deepens the fractal; Phi is the speed and the glow, POKE a flash.
// THE BEAT (beat.js) is uBeat: a kick lights the veins. FRACTAL FEATURES (ISS-155: "a cave of one fractal, its
// features of another"): Menger-sponge crystals set into the tunnel's wall, one every 1.3 along it, turned round
// it by the golden angle, at three quarters of its radius (so the flight line stays clear however fear narrows it);
// gold, turning slowly, swelling on the beat.
export const CAVE_PERIOD = 40;
export function cavePath(z) {
  return [0.32 * Math.sin(z * 0.15708) + 0.12 * Math.sin(z * 0.471239), 0.22 * Math.sin(z * 0.314159 + 1.0)];
}
const CAVE_FRAG = `
precision highp float;
uniform vec4 uView;
uniform mat4 uCamWorld;
uniform mat4 uProjInv;
uniform float uTime, uPhi, uSurge, uScore, uFade, uTexture, uBeat;
uniform float uS, uF, uA, uG, uPV;
vec2 path(float z) { return vec2(0.32 * sin(z * 0.15708) + 0.12 * sin(z * 0.471239), 0.22 * sin(z * 0.314159 + 1.0)); }
float grain() { return fract(sin(dot(gl_FragCoord.xy + floor(uTime * 24.0) * 7.31, vec2(12.9898, 78.233))) * 43758.5453) - 0.5; }
vec3 neon(float t) {
  t = fract(t) * 4.0;
  vec3 c0 = vec3(0.0, 0.95, 1.0), c1 = vec3(1.0, 0.1, 0.8), c2 = vec3(0.5, 0.15, 1.0), c3 = vec3(0.55, 1.0, 0.1);
  if (t < 1.0) return mix(c0, c1, smoothstep(0.0, 1.0, t));
  if (t < 2.0) return mix(c1, c2, smoothstep(1.0, 2.0, t));
  if (t < 3.0) return mix(c2, c3, smoothstep(2.0, 3.0, t));
  return mix(c3, c0, smoothstep(3.0, 4.0, t));
}
float caveScale() { return uScore > 0.5 ? 1.08 + 0.32 * uA : 1.15 + 0.12 * sin(uTime * 0.03); }
float tubeR() { return uScore > 0.5 ? 0.2 - 0.09 * uF : 0.2; }
float gCut; // 1 where the carved tunnel, not the fractal, is the nearest surface
float gFeat; // 1 where a crystal (the second fractal) is the nearest surface
// a Menger sponge of half-size s centred on the origin (three levels)
float menger(vec3 p, float s) {
  p /= s;
  vec3 q = abs(p);
  float d = max(q.x, max(q.y, q.z)) - 1.0, sc = 1.0;
  for (int m = 0; m < 3; m++) {
    vec3 a = mod(p * sc, 2.0) - 1.0;
    sc *= 3.0;
    vec3 r = abs(1.0 - 3.0 * abs(a));
    float c = (min(max(r.x, r.y), min(max(r.y, r.z), max(r.z, r.x))) - 1.0) / sc;
    d = max(d, c);
  }
  return d * s;
}
mat2 rot(float a) { float c = cos(a), s = sin(a); return mat2(c, -s, s, c); }
float crystal(vec3 p) {
  float cell = floor(p.z / 1.3), zc = (cell + 0.5) * 1.3, a = cell * 2.39996;
  vec3 c = vec3(path(zc) + tubeR() * 0.74 * vec2(cos(a), sin(a)), zc);
  vec3 l = p - c;
  l.xy *= rot(uTime * 0.3 + cell);
  l.yz *= rot(uTime * 0.21 + cell * 0.7);
  return menger(l, 0.034 * (1.0 + 0.35 * uBeat));
}
float de(vec3 p, out vec4 orb) {
  vec3 q = p;
  float sc = 1.0; orb = vec4(1e3);
  float s = caveScale();
  float iters = uScore > 0.5 ? 6.0 + 3.0 * uPV : 8.0;
  for (int i = 0; i < 9; i++) {
    if (float(i) >= iters) break;
    q = -1.0 + 2.0 * fract(0.5 * q + 0.5);
    float r2 = dot(q, q);
    orb = min(orb, vec4(abs(q), r2));
    float k = s / r2;
    q *= k; sc *= k;
  }
  float d = 0.25 * abs(q.y) / sc;
  float cut = tubeR() - length(p.xy - path(p.z));
  gCut = step(d, cut);
  float cave = max(d, cut), f = crystal(p);
  gFeat = step(f, cave);
  return min(cave, f);
}
void main() {
  vec2 ndc = ((gl_FragCoord.xy - uView.xy) / uView.zw) * 2.0 - 1.0;
  vec4 target = uProjInv * vec4(ndc, 1.0, 1.0);
  vec3 dir = normalize((uCamWorld * vec4(normalize(target.xyz / target.w), 0.0)).xyz);
  vec3 ro = (uCamWorld * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
  float hue0 = uScore > 0.5 ? mix(0.55, 0.22, uS) + 0.25 * uF : 0.02 * uTime;
  float glowK = 0.6 + 1.4 * uPhi + 2.5 * uSurge + 1.5 * uBeat;
  vec3 glow = vec3(0.0);
  float t = 0.0, steps = 0.0; bool hit = false; vec4 orb;
  for (int i = 0; i < 100; i++) {
    vec3 p = ro + dir * t;
    float d = de(p, orb);
    // the glow gathers from the fractal only, not right beside the camera, and by the length
    // travelled (not per step), so rays grazing a wall do not pile it up
    glow += (1.0 - gCut) * (1.0 - gFeat) * smoothstep(0.03, 0.35, t) * neon(hue0 + orb.w * 0.6 + p.z * 0.02) * exp(-d * 90.0) * min(d * 0.85, 0.02) * 1.6;
    glow += gFeat * vec3(1.0, 0.8, 0.45) * exp(-d * 140.0) * min(d, 0.02) * (1.0 + 2.0 * uBeat);
    if (d < 0.00035 * (1.0 + t * 4.0)) { hit = true; break; }
    t += d * 0.85;
    steps += 1.0;
    if (t > 5.0) break;
  }
  vec3 fogC = vec3(0.03, 0.008, 0.07) + vec3(0.12, 0.02, 0.18) * uSurge;
  vec3 col = fogC;
  if (hit) {
    vec3 p = ro + dir * t;
    float cutHit = gCut, featHit = gFeat;
    vec4 o2;
    float e = 0.0004 * (1.0 + t * 4.0);
    vec3 n = normalize(vec3(
      de(p + vec3(e, 0, 0), o2) - de(p - vec3(e, 0, 0), o2),
      de(p + vec3(0, e, 0), o2) - de(p - vec3(0, e, 0), o2),
      de(p + vec3(0, 0, e), o2) - de(p - vec3(0, 0, e), o2)));
    float ao = clamp(1.0 - steps / 70.0, 0.0, 1.0);
    vec3 L = normalize(vec3(path(p.z + 0.3) - p.xy, -0.4));
    float diff = clamp(dot(n, L), 0.0, 1.0);
    vec3 hue = neon(hue0 + orb.w * 0.6 + p.z * 0.02);
    vec3 stone = vec3(0.025, 0.02, 0.05) + 0.08 * hue * (1.0 - 0.7 * cutHit);
    float hard = (30.0 + 120.0 * (uScore > 0.5 ? uF : 0.3) + 80.0 * uTexture) * (1.0 + 3.0 * cutHit);
    // on the tunnel's cut faces (dark glass) the fractal's cross-section shows as thin lines
    // (not orb.y: the packing's floors lie on y planes, where it would light the whole floor)
    float vein = exp(-min(orb.x, orb.z) * hard) * (1.0 - 0.4 * cutHit);
    float pulse = pow(0.5 + 0.5 * sin(p.z * 3.0 + uTime * (1.5 + 3.0 * uPhi)), 6.0);
    vec3 emit = hue * vein * (0.9 + 1.4 * uPhi + 2.0 * pulse + 2.0 * uSurge + 2.0 * uBeat);
    // the walls beside the camera stay dark silhouettes, framing the lit depth
    emit *= 0.2 + 0.8 * smoothstep(0.04, 0.35, t);
    float rim = pow(1.0 - abs(dot(n, -dir)), 3.0);
    col = stone * (0.2 + 0.8 * diff) * ao + emit * (0.4 + 0.6 * ao) + rim * 0.25 * (1.0 - 0.8 * cutHit) * hue;
    if (featHit > 0.5) {
      // a crystal: gold glass with the neon's hue in it, its faces lit by the tunnel's light, its rim bright
      vec3 cry = mix(vec3(1.0, 0.82, 0.45), neon(hue0 + 0.5 + p.z * 0.05), 0.35);
      col = cry * (0.25 + 0.75 * diff) * (0.6 + 0.4 * ao) + cry * rim * (1.2 + 1.5 * uBeat) + cry * (0.15 + 0.6 * uBeat);
    }
    col = mix(col, fogC, 1.0 - exp(-t * 0.55));
  }
  col += glow * glowK;
  if (uScore > 0.5) {
    float warm = uS * 0.35;
    col = mix(col, col * vec3(1.25, 0.85, 0.7), warm);
    col = mix(col, vec3(dot(col, vec3(0.3, 0.59, 0.11))), 0.85 * uG);
  }
  col += 0.25 * uTexture * grain() * (0.3 + col);
  col = col / (1.0 + col) * 1.35;
  col = pow(clamp(col, 0.0, 1.0), vec3(0.85));
  gl_FragColor = vec4(mix(col, vec3(1.0, 0.86, 0.96), uFade), 1.0);
}`;

// ---------------------------------------------------------------- the stargate, slit-scan

// THE STARGATE (ISS-150; the author, 2 Dec: "think space odyssey colour race at the end"): Trumbull's slit-scan
// corridor from 2001, the floor and the ceiling two planes of light streaming past in lanes, in the app's colours,
// towards a white vanishing point; awe is the speed and the whitening (as Φ reaches 1 the colours burn out to
// white), THE BEAT a flash along the lanes. Drawn, not raymarched: each pixel's ray meets one plane once.
const STARGATE_FRAG = `
precision highp float;
uniform vec4 uView;
uniform mat4 uCamWorld;
uniform mat4 uProjInv;
uniform float uTime, uPhi, uBeat, uSurge;
float hash(float n) { return fract(sin(n * 127.1) * 43758.5453); }
vec3 lane(float h) {
  vec3 c0 = vec3(0.37, 0.91, 1.0), c1 = vec3(1.0, 0.24, 0.81), c2 = vec3(0.7, 0.42, 1.0), c3 = vec3(1.0, 0.82, 0.4), c4 = vec3(0.35, 1.0, 0.55);
  float k = floor(h * 5.0);
  return k < 1.0 ? c0 : k < 2.0 ? c1 : k < 3.0 ? c2 : k < 4.0 ? c3 : c4;
}
void main() {
  vec2 ndc = ((gl_FragCoord.xy - uView.xy) / uView.zw) * 2.0 - 1.0;
  vec4 target = uProjInv * vec4(ndc, 1.0, 1.0);
  vec3 dir = normalize((uCamWorld * vec4(normalize(target.xyz / target.w), 0.0)).xyz);
  vec3 ro = (uCamWorld * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
  vec3 col = vec3(0.0);
  float side = sign(dir.y);
  if (abs(dir.y) > 1e-4) {
    float t = (side * 1.0 - ro.y) / dir.y;
    vec3 p = ro + dir * t;
    float lanes = p.x * 4.0;
    float id = floor(lanes) + (side > 0.0 ? 97.0 : 0.0), fx = fract(lanes), h = hash(id);
    float flow = p.z * (0.22 + 0.3 * h) + uTime * (1.5 + 5.0 * uPhi + 4.0 * uSurge) * (0.6 + 0.8 * h);
    float streak = pow(fract(flow), 4.0);   // a comet: a bright head, a fading tail
    float edge = smoothstep(0.0, 0.22, fx) * smoothstep(1.0, 0.78, fx);
    float pulse = 1.0 + 2.5 * uBeat * step(0.5, hash(id + floor(uTime * 2.0)));
    col = lane(fract(h + 0.07 * uTime)) * edge * (0.06 + 1.6 * streak) * pulse;
    col *= exp(-t * 0.018) * (0.4 + 0.6 * smoothstep(0.0, 0.35, abs(dir.y)) + 0.0);
    col *= smoothstep(0.0, 0.03, abs(dir.y));
  }
  // the vanishing point: a white glow ahead, brighter with awe
  float ahead = max(0.0, dot(dir, vec3(0.0, 0.0, -1.0)));
  col += vec3(1.0, 0.95, 0.9) * pow(ahead, 120.0) * (0.6 + 2.0 * uPhi);
  col = mix(col, vec3(dot(col, vec3(0.33)) * 1.6 + 0.1 * uPhi), pow(uPhi, 5.0) * 0.6);   // white only near awe's peak
  col = col / (1.0 + col) * 1.25;
  gl_FragColor = vec4(pow(clamp(col, 0.0, 1.0), vec3(0.9)), 1.0);
}`;

function createStargate() {
  const material = new THREE.ShaderMaterial({
    vertexShader: 'void main() { gl_Position = vec4(position.xy, 0.0, 1.0); }',
    fragmentShader: STARGATE_FRAG,
    uniforms: { uView: { value: new THREE.Vector4() }, uCamWorld: { value: new THREE.Matrix4() }, uProjInv: { value: new THREE.Matrix4() },
      uTime: { value: 0 }, uPhi: { value: 0 }, uBeat: { value: 0 }, uSurge: { value: 0 } },
    depthTest: false, depthWrite: false,
  });
  const quad = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), material);
  quad.frustumCulled = false;
  const scene = new THREE.Scene();
  scene.add(quad);
  const ortho = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);
  return {
    render(renderer, eye, view, state) {
      const u = material.uniforms;
      u.uView.value.copy(view);
      eye.updateMatrixWorld();
      u.uCamWorld.value.copy(eye.matrixWorld);
      u.uProjInv.value.copy(eye.projectionMatrixInverse);
      u.uTime.value = state.time;
      u.uPhi.value = state.phi;
      u.uBeat.value = state.beat ?? 0;
      u.uSurge.value = state.surge ?? 0;
      renderer.render(scene, ortho);
    },
  };
}

function createCave() {
  const material = new THREE.ShaderMaterial({
    vertexShader: 'void main() { gl_Position = vec4(position.xy, 0.0, 1.0); }',
    fragmentShader: CAVE_FRAG,
    uniforms: {
      uView: { value: new THREE.Vector4() }, uCamWorld: { value: new THREE.Matrix4() }, uProjInv: { value: new THREE.Matrix4() },
      uTime: { value: 0 }, uPhi: { value: 0 }, uSurge: { value: 0 }, uScore: { value: 0 }, uFade: { value: 0 }, uTexture: { value: 0 }, uBeat: { value: 0 },
      uS: { value: 0 }, uF: { value: 0 }, uA: { value: 0 }, uG: { value: 0 }, uPV: { value: 0 },
    },
    depthTest: false, depthWrite: false,
  });
  const quad = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), material);
  quad.frustumCulled = false;
  const scene = new THREE.Scene();
  scene.add(quad);
  const ortho = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);
  return {
    render(renderer, eye, view, state) {
      const u = material.uniforms;
      u.uView.value.copy(view);
      eye.updateMatrixWorld();
      u.uCamWorld.value.copy(eye.matrixWorld);
      u.uProjInv.value.copy(eye.projectionMatrixInverse);
      const sc = state.score;
      u.uScore.value = sc ? 1 : 0;
      if (sc) for (const k of ['S', 'F', 'A', 'G', 'PV']) u[`u${k}`].value = sc[k];
      u.uTime.value = state.time;
      u.uPhi.value = state.phi;
      u.uSurge.value = state.surge;
      u.uFade.value = state.fade ?? 0;
      u.uTexture.value = state.texture ?? 0;
      u.uBeat.value = state.beat ?? 0;
      renderer.render(scene, ortho);
    },
  };
}

// The same distance estimate on the CPU (double precision), to find where a dive lands.
function bulbDE(px, py, pz, power, morph, iters) {
  let x = px, y = py, z = pz, dr = 1, r = 0;
  for (let i = 0; i < iters; i++) {
    r = Math.hypot(x, y, z);
    if (r > 2) break;
    const th = Math.acos(Math.max(-1, Math.min(1, z / r))) * power + morph;
    const ph = Math.atan2(y, x) * power;
    dr = r ** (power - 1) * power * dr + 1;
    const zr = r ** power;
    x = zr * Math.sin(th) * Math.cos(ph) + px;
    y = zr * Math.sin(th) * Math.sin(ph) + py;
    z = zr * Math.cos(th) + pz;
  }
  return 0.5 * Math.log(r) * r / dr;
}

const DIVE_START = 1.2;    // camera distance from the surface when a dive begins
const DIVE_END = 3e-5;     // about the limit of float precision in the shader (zoom x40,000)
// One detail for the whole dive: a coarser surface early on would bulge past the camera
// (explorer-check: the camera stays outside the fractal on every dive).
const DIVE_ITERS = 16;

// A dive: a surface point P, marched from a random direction v; the camera then sits
// at P - D v, looking at P and rolling slowly about the line of sight.
function newDive(rand, phi, time, power = 8 + 2 * phi) {
  const morph = time * 0.05;
  const iters = DIVE_ITERS;
  for (let attempt = 0; attempt < 8; attempt++) {
    const u = rand() * 2 - 1, a = rand() * Math.PI * 2, s = Math.sqrt(1 - u * u);
    const dir = [-s * Math.cos(a), -u * 0.6, -s * Math.sin(a)];
    const len = Math.hypot(...dir);
    for (let k = 0; k < 3; k++) dir[k] /= len;
    let t = 0, hit = false, p = null;
    for (let i = 0; i < 400; i++) {
      p = [-dir[0] * 2.6 + dir[0] * t, -dir[1] * 2.6 + dir[1] * t, -dir[2] * 2.6 + dir[2] * t];
      const d = bulbDE(p[0], p[1], p[2], power, morph, iters);
      if (d < 2e-6) { hit = true; break; }
      t += d * 0.9;
      if (t > 5) break;
    }
    if (!hit) continue;
    // the line of sight that found the point marched through empty space: the camera
    // falls back along it, so it is always outside (the local normal is not: the
    // fractal's other bulges cross it further out)
    const v = dir;
    const helper = Math.abs(v[1]) < 0.9 ? [0, 1, 0] : [1, 0, 0];
    const t1 = [v[1] * helper[2] - v[2] * helper[1], v[2] * helper[0] - v[0] * helper[2], v[0] * helper[1] - v[1] * helper[0]];
    const l1 = Math.hypot(...t1);
    for (let k = 0; k < 3; k++) t1[k] /= l1;
    const t2 = [v[1] * t1[2] - v[2] * t1[1], v[2] * t1[0] - v[0] * t1[2], v[0] * t1[1] - v[1] * t1[0]];
    return { p, v, t1, t2, power, morph, d: Math.min(DIVE_START, t * 0.95), s: 0 };
  }
  return null;
}

// for scripts/explorer-check.mjs
export const diveMath = { bulbDE, newDive, seeded, DIVE_START, DIVE_END, iters: () => DIVE_ITERS };

export function createFlight3D() {
  let renderer;
  try {
    renderer = new THREE.WebGLRenderer({ antialias: true, alpha: false });
  } catch {
    return null;
  }
  const canvas = renderer.domElement;
  canvas.className = 'explorer__gl';
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(60, 1, 0.05, 80);
  camera.focus = 6;
  const stereoCamera = new THREE.StereoCamera();
  stereoCamera.eyeSep = 0.12;
  const size = new THREE.Vector2();
  let tiles = [];
  let sector = '';
  let bulb = null;
  let cave = null;
  let gate = null;
  let caveZ = 0;
  let orbit = 0;
  let travelled = 0;
  let surge = 0;
  let last = 0;
  let dive = null;      // the current dive into the Mandelbulb (FLY at the mind)
  let fade = 0;         // the burst between dives (1 = full flash)
  let fading = 0;       // +1 fading out to the burst, -1 fading back in
  const diveRand = seeded(23);

  // motes: the fluid, drifting in one flow field around the camera
  const MOTES = 1600;
  const motePos = new Float32Array(MOTES * 3);
  const rand = seeded(5);
  for (let i = 0; i < MOTES; i++) {
    motePos[i * 3] = (rand() - 0.5) * 24;
    motePos[i * 3 + 1] = (rand() - 0.5) * 14;
    motePos[i * 3 + 2] = -rand() * 40;
  }
  const motes = points(motePos, null, 0.05, 0.6);
  scene.add(motes);
  const fluid = createFluid();

  // the pathway (ISS-127; the author, 1 Dec: flight-path boxes as in a flight sim and real HUDs): magenta boxes along
  // the glide ahead, as Garmin's synthetic vision draws a flight plan, the next four bright; B shows or hides them
  // (kept in this browser). A box d ahead is where the camera will be when the world has carried it there.
  const BOXES = 12, GAP = 6;
  const boxGeo = new THREE.BufferGeometry().setFromPoints([[-0.8, -0.5], [0.8, -0.5], [0.8, 0.5], [-0.8, 0.5], [-0.8, -0.5]].map(([x, y]) => new THREE.Vector3(x, y, 0)));
  const pathway = new THREE.Group();
  for (let i = 0; i < BOXES; i++) pathway.add(new THREE.Line(boxGeo, new THREE.LineBasicMaterial({ color: 0xff4fd8, transparent: true, opacity: 0.8, fog: false })));
  scene.add(pathway);
  let pathwayOn = (() => { try { return localStorage.getItem('soma-fly-pathway') !== '0'; } catch { return true; } })();
  let cruise = 2;
  addEventListener('keydown', e => {
    if ((e.key === 'b' || e.key === 'B') && !e.ctrlKey && !e.metaKey && !/INPUT|TEXTAREA|SELECT/.test(document.activeElement?.tagName ?? '')) {
      pathwayOn = !pathwayOn;
      try { localStorage.setItem('soma-fly-pathway', pathwayOn ? '1' : '0'); } catch { /* not kept */ }
    }
  });
  const glide = tt => [Math.sin(tt * 0.11) * 2.2, Math.sin(tt * 0.07) * 1.2];
  globalThis.flightPathway = { get on() { return pathwayOn; }, get shown() { return pathway.visible; }, get lit() { return pathway.children.filter(b => b.material.opacity > 0.9).length; } };

  function build(next) {
    sector = next;
    for (const t of tiles) scene.remove(t);
    const world = WORLDS[sector] ?? WORLDS.organismal;
    if (sector === 'mind' || sector === 'cave' || sector === 'stargate') {
      tiles = [];
      return;
    }
    const make = BUILDERS[sector] ?? innerSea;
    const rnd = seeded(sector.length * 97 + 11);
    const tile = make(rnd);
    tiles = [tile, tile.clone()];
    if (tile.userData.animate) tiles[1].userData.animate = null;
    for (const t of tiles) scene.add(t);
    scene.background = new THREE.Color(world.fog);
    scene.fog = new THREE.Fog(world.fog, 8, 52);
    motes.material.color.set(world.motes);
  }

  function renderEye(eye) {
    renderer.render(scene, eye);
  }

  return {
    canvas,
    resize(w, h, dpr) {
      renderer.setPixelRatio(dpr);
      renderer.setSize(w, h, false);
    },
    poke(strength = 1) {
      surge = Math.max(surge, 0.6 + 0.6 * strength);
      fluid.vortex((Math.random() - 0.5) * 14, (Math.random() - 0.5) * 8, (Math.random() < 0.5 ? -1 : 1) * (14 + 10 * strength));
    },
    // state: { sector, phi, time, stereo }
    render(state) {
      if (state.sector !== sector) {
        build(state.sector);
        dive = null; fade = 0; fading = 0;
        camera.near = 0.05; camera.up.set(0, 1, 0); stereoCamera.eyeSep = 0.12;
      }
      const dt = Math.min(0.05, last ? state.time - last : 0.016);
      last = state.time;
      surge = Math.max(0, surge - dt * 0.6);
      const speed = 1.2 + 3.5 * state.phi + 8 * surge;
      travelled += speed * dt;
      const drawRay = (obj, rayState) => {
        renderer.getSize(size);
        const pr = renderer.getPixelRatio();
        if (state.stereo === 'half' || state.stereo === 'full') {
          camera.aspect = state.stereo === 'half' ? size.x / size.y : size.x / 2 / size.y;
          camera.updateProjectionMatrix();
          camera.updateMatrixWorld();
          stereoCamera.update(camera);
          renderer.setScissorTest(true);
          for (const [x, eye] of [[0, stereoCamera.cameraL], [size.x / 2, stereoCamera.cameraR]]) {
            renderer.setViewport(x, 0, size.x / 2, size.y);
            renderer.setScissor(x, 0, size.x / 2, size.y);
            obj.render(renderer, eye, new THREE.Vector4(x * pr, 0, (size.x / 2) * pr, size.y * pr), rayState);
          }
          renderer.setScissorTest(false);
          renderer.setViewport(0, 0, size.x, size.y);
        } else {
          camera.aspect = size.x / size.y;
          camera.updateProjectionMatrix();
          obj.render(renderer, camera, new THREE.Vector4(0, 0, size.x * pr, size.y * pr), rayState);
        }
      };
      pathway.visible = false;
      if (state.sector === 'stargate') {
        gate ??= createStargate();
        // straight down the corridor, rolling slowly; the planes are endless, so the camera stays put and time moves
        camera.position.set(0, 0, 0);
        const roll = 0.12 * Math.sin(state.time * 0.11);
        camera.up.set(Math.sin(roll), Math.cos(roll), 0);
        camera.lookAt(0, 0, -1);
        camera.near = 0.05;
        this.depth = 0;
        drawRay(gate, { phi: state.phi, time: state.time, surge, beat: state.beat ?? 0 });
        return;
      }
      if (state.sector === 'cave') {
        // the flight down the carved tunnel: forward is -z; the path repeats every CAVE_PERIOD
        // (the cave's lattice does too), so the camera's z stays small and the shader precise
        cave ??= createCave();
        const sc = state.score;
        const caveSpeed = 0.12 * speed * (sc ? 0.6 + 0.8 * sc.C : 1) * (sc ? 1 - 0.5 * sc.G : 1);
        caveZ = mod(caveZ - caveSpeed * dt, CAVE_PERIOD);
        const z = caveZ - CAVE_PERIOD;
        const [x, y] = cavePath(z);
        const [ax, ay] = cavePath(z - 0.7);
        camera.position.set(x, y, z);
        const bank = 0.35 * Math.sin(state.time * 0.07) + 2.5 * (ax - x);
        camera.up.set(Math.sin(bank), Math.cos(bank), 0);
        camera.lookAt(ax, ay, z - 0.7);
        camera.near = 0.005;
        stereoCamera.eyeSep = 0.015 * stereoDepth();
        this.depth = 0;
        drawRay(cave, { phi: state.phi, time: state.time, surge, score: sc ?? null, texture: state.texture ?? 0, beat: state.beat ?? 0, fade: 0 });
        return;
      }
      if (state.sector === 'mind') {
        bulb ??= createBulb();
        const tt = state.time;
        const sc = state.score;
        let bulbState;
        if (sc) {
          // The Tensor: a slow spiral in towards the surface and back out; a surge pushes in.
          // Curiosity: how far in the camera explores; grief: a slower orbit.
          const reach = 0.25 + 0.6 * sc.C;
          const radius = 2.15 - reach * (0.5 + 0.5 * Math.sin(tt * 0.045)) - 0.3 * surge;
          orbit += 0.06 * (1 - 0.7 * sc.G) * dt;
          camera.up.set(0, 1, 0);
          camera.position.set(Math.sin(orbit) * radius, 0.35 * Math.sin(tt * 0.04), Math.cos(orbit) * radius);
          camera.lookAt(0, 0, 0);
          bulbState = { phi: state.phi, time: tt, surge, score: sc, power: 8, iters: 9, morph: tt * 0.05, fade: 0, texture: state.texture ?? 0 };
        } else {
          // FLY: dive into the Mandelbulb
          // driven by the model (explorer.js mindDrive): H sets the power of each new dive
          const md = state.model;
          const modelPower = md ? Math.max(5, Math.min(11, 8 + 2.5 * md.H)) : undefined;
          dive ??= newDive(diveRand, state.phi, tt, modelPower);
          if (md?.crossed && dive && !fading) { fading = 1; surge = Math.max(surge, 0.8); }
          if (dive && !fading) {
            const k = 0.12 + 0.35 * state.phi + 1.4 * surge;
            dive.d *= Math.exp(-k * dt);
            dive.s += dt;
            if (dive.d < DIVE_END) { fading = 1; surge = Math.max(surge, 0.8); }
          }
          if (fading === 1) {
            fade = Math.min(1, fade + dt / 1.2);
            if (fade >= 1) { dive = newDive(diveRand, state.phi, tt, modelPower); fading = -1; }
          } else if (fading === -1) {
            fade = Math.max(0, fade - dt / 1.5);
            if (fade <= 0) fading = 0;
          }
          if (dive) {
            const { p, v, t1, t2 } = dive;
            camera.position.set(p[0] - v[0] * dive.d, p[1] - v[1] * dive.d, p[2] - v[2] * dive.d);
            // |grad H| sets how fast the view rolls
            dive.roll = (dive.roll ?? 0) + dt * (0.12 + (md ? 0.9 * md.grad : 0));
            const roll = dive.roll;
            camera.up.set(...[0, 1, 2].map(i => Math.cos(roll) * t2[i] - Math.sin(roll) * t1[i]));
            camera.lookAt(p[0], p[1], p[2]);
          }
          const depth = dive ? DIVE_START / dive.d : 1;
          this.depth = depth;
          bulbState = { phi: md ? Math.max(0, Math.min(1, md.heat)) : state.phi, time: tt, surge, score: null, power: dive?.power ?? 8,
            iters: diveMath.iters(depth), morph: dive?.morph ?? tt * 0.05, fade };
        }
        // the eye separation and the near plane follow the dive (stereo stays fusable deep in)
        stereoCamera.eyeSep = (!sc && dive ? Math.min(0.12, 0.04 * dive.d) : 0.12) * stereoDepth();
        camera.near = Math.max(1e-6, Math.min(0.05, (dive?.d ?? 1) * 0.1));
        drawRay(bulb, bulbState);
        return;
      }
      if (!tiles.length) return;
      const offset = mod(travelled, TILE);
      tiles[0].position.z = offset;
      tiles[1].position.z = offset - TILE;
      // the copy whose tile has the animation drives both (they share geometry through clone)
      tiles[0].userData.animate?.(state.time);
      // the fluid (a solved flow, createFluid), and the forward drift
      const t = state.time;
      const [FW, FH] = fluid.size;
      const stir = 0.6 + 2.6 * state.phi;
      fluid.step(dt, [0, 1, 2].map(k => ({ x: FW / 2 + Math.cos(t * 0.05 + k * 2.1) * FW * 0.3, y: FH / 2 + Math.sin(t * 0.04 + k * 2.1) * FH * 0.3, strength: (k % 2 ? -1 : 1) * stir, r: 9 })));
      for (let i = 0; i < MOTES; i++) {
        const k = i * 3;
        const [fu, fv] = fluid.at(motePos[k], motePos[k + 1]);
        motePos[k] += fu * dt;
        motePos[k + 1] += fv * dt;
        if (motePos[k] > 12) motePos[k] -= 24; else if (motePos[k] < -12) motePos[k] += 24;
        if (motePos[k + 1] > 7) motePos[k + 1] -= 14; else if (motePos[k + 1] < -7) motePos[k + 1] += 14;
        motePos[k + 2] += speed * dt;
        if (motePos[k + 2] > 2) {
          motePos[k + 2] -= 42;
          motePos[k] = (Math.random() - 0.5) * 24;
          motePos[k + 1] = (Math.random() - 0.5) * 14;
        }
      }
      motes.geometry.attributes.position.needsUpdate = true;
      if (sector === 'river') {
        // The Tensor drives the river: narrow (0 open .. 1 the narrowest, at the encounter),
        // light (safety), fear (darker water), mist (as language falls away)
        const applyRiver = rv => {
          const half = 10 - 7 * rv.narrow;
          for (const tile of tiles) {
            const l = tile.getObjectByName('bankL');
            const r = tile.getObjectByName('bankR');
            if (l) l.position.x = -(half - 0.4);
            if (r) r.position.x = half - 0.4;
          }
          const warm = new THREE.Color('#e8a860');
          const cold = new THREE.Color('#2a3a48');
          const sky = cold.clone().lerp(warm, rv.light * 0.8).multiplyScalar(0.35 + 0.45 * rv.light);
          scene.background = sky;
          scene.fog = new THREE.Fog(sky, 2 + 6 * (1 - rv.mist), 18 + 40 * (1 - rv.mist));
          // the water reflects the sky, darker with fear (linear colour values)
          tiles[0].userData.tint = { r: 0.01 + 0.35 * sky.r * (1 - 0.7 * rv.fear), g: 0.012 + 0.35 * sky.g * (1 - 0.7 * rv.fear), b: 0.012 + 0.32 * sky.b * (1 - 0.4 * rv.fear) };
          tiles[0].userData.animate?.(state.time);
          // the boat: low on the water, swaying a little, keeping to the middle as the banks close in
          camera.position.set(Math.sin(t * 0.07) * 0.08 * half, -1.15 + 0.05 * Math.sin(t * 1.3), 0);
          camera.lookAt(Math.sin(t * 0.07 + 0.5) * 0.08 * half, -1.3, -12);
          camera.rotateZ(Math.sin(t * 0.6) * 0.012);
          applyLook(camera);
        };
        if (state.twin) {
          // the twin view: two films of one field side by side, the left (state.river) and the
          // right (state.twin), each its own river, one clock
          renderer.getSize(size);
          camera.aspect = size.x / 2 / size.y;
          camera.updateProjectionMatrix();
          renderer.setScissorTest(true);
          for (const [x, rv] of [[0, state.river], [size.x / 2, state.twin]]) {
            applyRiver(rv);
            renderer.setViewport(x, 0, size.x / 2, size.y);
            renderer.setScissor(x, 0, size.x / 2, size.y);
            renderEye(camera);
          }
          renderer.setScissorTest(false);
          renderer.setViewport(0, 0, size.x, size.y);
          return;
        }
        applyRiver(state.river ?? { narrow: 0.3, light: 0.6, fear: 0.2, mist: 0.3 });
      } else {
        // a gentle banking glide, never a jolt (H-AL: smooth motion only)
        camera.position.set(Math.sin(t * 0.11) * 2.2, Math.sin(t * 0.07) * 1.2, 0);
        camera.lookAt(Math.sin(t * 0.11 + 0.6) * 2.2, Math.sin(t * 0.07 + 0.4) * 1.2, -10);
        cruise += (speed - cruise) * Math.min(1, dt * 0.5);
        pathway.visible = pathwayOn;
        if (pathwayOn) {
          const order = pathway.children.map((box, i) => {
            const d = mod(i * GAP - travelled, BOXES * GAP) + 0.6;
            const [bx, by] = glide(t + d / Math.max(0.5, cruise));
            box.position.set(bx, by, -d);
            box.lookAt(bx, by, -d - 1);
            return { box, d };
          }).sort((a, b) => a.d - b.d);
          order.forEach(({ box, d }, k) => { box.material.opacity = (k < 4 ? 0.95 : 0.22) * Math.min(1, (BOXES * GAP - d) / 12); });
        }
        camera.rotateZ(Math.sin(t * 0.09) * 0.06);
        applyLook(camera);
      }
      renderer.getSize(size);
      if (state.stereo === 'half' || state.stereo === 'full') {
        camera.aspect = state.stereo === 'half' ? size.x / size.y : size.x / 2 / size.y;
        camera.updateProjectionMatrix();
        camera.updateMatrixWorld();
        updateStereo(stereoCamera, camera, 0.12);
        renderer.setScissorTest(true);
        for (const [x, eye] of [[0, stereoCamera.cameraL], [size.x / 2, stereoCamera.cameraR]]) {
          renderer.setViewport(x, 0, size.x / 2, size.y);
          renderer.setScissor(x, 0, size.x / 2, size.y);
          renderEye(eye);
        }
        renderer.setScissorTest(false);
        renderer.setViewport(0, 0, size.x, size.y);
        return;
      }
      camera.aspect = size.x / size.y;
      camera.updateProjectionMatrix();
      renderEye(camera);
    },
  };
}
