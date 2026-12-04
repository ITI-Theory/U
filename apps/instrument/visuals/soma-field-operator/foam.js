// foam.js: THE FOAM GENERATOR (ISS-159; sherlock/Generators.lean, FOAM: "a cellular foam, holes within holes,
// raymarched; a slice is a terrain"). One rule at two ends of the zoom: space divided into cells (a Voronoi foam: each
// point belongs to its nearest seed), the walls where two cells meet, holes punched through the walls. Raymarched in a
// shell round the ship (no polygons: the foam is a distance function), so it goes on as far as the fog lets you see,
// and the ship's own field keeps a bubble clear round it.
//   bone   inside trabecular bone: plates and struts with holes, the marrow's spaces between; lit as a bone section
//          under fluorescence is, the mineral labelled green (calcein) with red bands (alizarin): the two dyes used to
//          mark where bone was laid down, and when
//   voids  the cosmic voids: the same foam a hundred million light years across, the cells empty, the galaxies on
//          their walls and thickest where walls meet
// Each world samples its own rule and says the porosity it measures (the share of space that is open). Schematic and
// interpretive, as filaments.js and branches.js. `foamHeight(x, z)` is a slice: a heightmap for terrain.
import * as THREE from 'three';
import { rng, gauss, specks } from './filaments.js';

// ---------------------------------------------------------------- the rule, on the CPU (the same as the shader's)
const fract = x => x - Math.floor(x);
const h3 = (x, y, z) => [
  fract(Math.sin(x * 127.1 + y * 311.7 + z * 74.7) * 43758.5453),
  fract(Math.sin(x * 269.5 + y * 183.3 + z * 246.1) * 43758.5453),
  fract(Math.sin(x * 113.5 + y * 271.9 + z * 124.6) * 43758.5453),
];
/** The nearest and second nearest seed's distances (Worley), in cells. */
// (the eight cells round the point, not twenty-seven: the seeds jitter only a quarter cell, so the nearest two are
// almost always among them; ten times cheaper on the GPU, which raymarches it)
export function worley(x, y, z, jit = 0.18) {
  const bx = Math.floor(x - 0.5), by = Math.floor(y - 0.5), bz = Math.floor(z - 0.5);
  let d1 = 8, d2 = 8;
  for (let a = 0; a <= 1; a++) for (let b = 0; b <= 1; b++) for (let c = 0; c <= 1; c++) {
    const o = h3(bx + a, by + b, bz + c), px = bx + a + 0.5 + jit * Math.sin(6.2831 * o[0]) - x, py = by + b + 0.5 + jit * Math.sin(6.2831 * o[1]) - y, pz = bz + c + 0.5 + jit * Math.sin(6.2831 * o[2]) - z;
    const d = px * px + py * py + pz * pz;
    if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) d2 = d;
  }
  return [Math.sqrt(d1), Math.sqrt(d2)];
}
/** The foam's distance: positive in the open, negative inside a wall (units of the preset's cell). */
export function foamSdf(x, y, z, { cell, wall, holes, jit = 0.18 }) {
  const [w1, w2] = worley(x / cell, y / cell, z / cell, jit);
  let d = (w2 - w1) * 0.5 * cell - wall;
  if (holes) { const q = 6.2831 / (cell * 0.55), g = Math.sin(x * q) * Math.cos(y * q) + Math.sin(y * q) * Math.cos(z * q) + Math.sin(z * q) * Math.cos(x * q); d = Math.max(d, (Math.abs(g) - holes * 2.2) * cell * 0.12); }
  return d;
}
/** The share of space that is open, sampled (n points in a cube of `size` cells). */
export function porosity(P, n = 3000, seed = 5) {
  const r = rng(seed), s = P.cell * 6;
  let open = 0;
  for (let i = 0; i < n; i++) if (foamSdf((r() - 0.5) * s, (r() - 0.5) * s, (r() - 0.5) * s, P) > 0) open++;
  return open / n;
}
/** A slice of the foam as a heightmap: 0..1 at (x, z), the walls the ridges (mountains for the made-up worlds). */
export function foamHeight(x, z, { cell = 30, wall = 2.2 } = {}) {
  const [w1, w2] = worley(x / cell, 0.37, z / cell);
  return Math.max(0, Math.min(1, 1 - ((w2 - w1) * 0.5 * cell) / (wall * 4)));
}

export const PRESETS = {
  bone: {
    name: 'THE BONE', floor: 'human-vertebrate', scale: '10⁻³ m', background: '#030406', fog: ['#071009', 0.0042], behind: false,
    cell: 70, wall: 4.2, holes: 0.3, mode: 0,
    caption: 'Inside trabecular bone: plates and struts with holes, the marrow\'s spaces between, a cavern of them. Lit as a bone section under fluorescence: the mineral labelled green (calcein) with red bands (alizarin), the two dyes that mark where and when bone was laid down. One rule: space divided into cells, walls where cells meet, holes through the walls. Schematic.',
    legend: [['#4dff7a', 'MINERAL (CALCEIN)'], ['#ff4d6a', 'GROWTH BANDS (ALIZARIN)'], ['#ffd27a', 'MARROW CELLS']],
    note: 'trabecular bone is commonly given as 50–90% open',
  },
  voids: {
    name: 'THE VOIDS', floor: 'cosmic-filaments', scale: '10²⁴ m', background: '#010106', fog: ['#04031a', 0.0021], behind: false,
    cell: 90, wall: 1.2, holes: 0, mode: 1, jit: 0.3,
    caption: 'The cosmic voids: the same foam, a hundred million light years across. The cells empty; the galaxies on their walls, thickest where the walls meet (the filaments, the nodes). The same rule as the bone\'s: cells, walls where they meet. Schematic.',
    legend: [['#8f7dff', 'THE WALLS'], ['#ffe7c4', 'GALAXIES'], ['#3a2c88', 'THE VOIDS']],
    note: 'the voids fill most of the volume',
  },
};

const vertex = `varying vec3 vW; void main() { vec4 w = modelMatrix * vec4(position, 1.0); vW = w.xyz; gl_Position = projectionMatrix * viewMatrix * w; }`;
const fragment = `
  uniform mat4 uInv; uniform float uTime, uPhi, uCell, uWall, uHoles, uMode, uFogD, uJit; uniform vec3 uFog;
  varying vec3 vW;
  vec3 h3(vec3 p) { return fract(sin(vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6)))) * 43758.5453); }
  vec2 worley(vec3 p) {
    vec3 b = floor(p - 0.5); float d1 = 8.0, d2 = 8.0;
    for (int z = 0; z <= 1; z++) for (int y = 0; y <= 1; y++) for (int x = 0; x <= 1; x++) {
      vec3 c = b + vec3(float(x), float(y), float(z)), o = h3(c);
      vec3 r = c + 0.5 + uJit * sin(6.2831 * o + uTime * 0.04) - p; float d = dot(r, r);
      if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) d2 = d;
    }
    return sqrt(vec2(d1, d2));
  }
  vec3 camO;
  float sdf(vec3 p) {
    vec2 w = worley(p / uCell);
    float d = (w.y - w.x) * 0.5 * uCell - uWall;
    if (uHoles > 0.0) { vec3 q = p * 6.2831 / (uCell * 0.55); float g = dot(sin(q), cos(q.yzx)); d = max(d, (abs(g) - uHoles * 2.2) * uCell * 0.12); }
    return max(d, 7.0 - length(p - camO));          // the ship's field keeps a bubble clear round it
  }
  vec3 normalAt(vec3 p, float e) {
    vec2 k = vec2(1.0, -1.0);
    return normalize(k.xyy * sdf(p + k.xyy * e) + k.yyx * sdf(p + k.yyx * e) + k.yxy * sdf(p + k.yxy * e) + k.xxx * sdf(p + k.xxx * e));
  }
  float hs(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
  void main() {
    camO = (uInv * vec4(cameraPosition, 1.0)).xyz;
    vec3 rd = normalize((uInv * vec4(vW, 1.0)).xyz - camO);
    float t = 0.5, d = 0.0; bool hit = false;
    float far = min(880.0, 3.5 / uFogD);               // where the fog has closed: no further
    if (uMode > 0.5) {
      // THE VOIDS: seen through, wall behind wall (a solid wall would hide all but the cell you are in): the ray crosses
      // the foam, the walls glow where it passes them, galaxies where it crosses one, all dimmed by the distance
      vec3 acc = vec3(0.0); float tt = 1.0;
      for (int s = 0; s < 70; s++) {
        vec3 p = camO + rd * tt; float dd = sdf(p), fade = exp(-tt * uFogD);
        float stepLen = max(abs(dd) * 0.8, 0.7);
        acc += vec3(0.38, 0.3, 1.0) * exp(-abs(dd) / 1.4) * stepLen * 0.012 * fade * (0.7 + 0.6 * uPhi);
        if (abs(dd) < 1.2) {
          vec3 q = p * 0.09, c = floor(q); float hsh = hs(c);
          vec3 f = fract(q) - (0.25 + 0.5 * vec3(hs(c + 1.3), hs(c + 2.7), hs(c + 4.1)));
          acc += vec3(1.0, 0.88, 0.7) * step(0.55, hsh) * exp(-dot(f, f) * 260.0) * fade * (0.8 + 0.8 * uPhi);
        }
        tt += stepLen;
        if (tt > far) break;
      }
      gl_FragColor = vec4(uFog + acc, 1.0);
      return;
    }
    for (int s = 0; s < 60; s++) {
      d = sdf(camO + rd * t);
      if (d < 0.004 * t) { hit = true; break; }
      t += max(d * 0.75, 0.008 * t);
      if (t > far) break;
    }
    vec3 col = uFog;
    if (hit) {
      vec3 p = camO + rd * t, n = normalAt(p, 0.02 * t + 0.05);
      float lit = max(0.0, dot(n, -rd)), rim = pow(1.0 - lit, 2.5);
      vec2 w = worley(p / uCell);
      float lamp = exp(-t * 0.006);                                          // the ship's lamp, falling off
      if (uMode < 0.5) {
        // fluorescence on the dark: the mineral dark, the label (calcein) glowing where the surface turns away, thin red
        // alizarin lines across it (the growth bands), the near walls lit a little by the ship's lamp
        float band = smoothstep(0.92, 1.0, sin(dot(p, vec3(0.31, 0.19, 0.23)) + w.x * 14.0));
        col = vec3(0.03, 0.06, 0.04) * (0.4 + lit) * lamp
            + vec3(0.2, 1.0, 0.45) * pow(rim, 1.8) * (0.55 + 0.6 * uPhi)
            + vec3(1.0, 0.22, 0.36) * band * (0.25 + 0.75 * lit) * 1.3;
      } else {
        // the walls a faint violet sheet, brighter edge on; galaxies small round glows strewn on them
        vec3 q = p * 0.22, c = floor(q), f = fract(q) - 0.5;
        float hsh = hs(c), gal = step(0.35, hsh) * exp(-dot(f, f) * 160.0) * (0.75 + 0.25 * sin(uTime * 1.5 + hsh * 40.0));
        col = vec3(0.38, 0.3, 1.0) * (0.05 + 0.6 * pow(rim, 1.6)) * (0.7 + 0.6 * uPhi) + vec3(1.0, 0.88, 0.7) * gal * (1.6 + uPhi);
      }
      col = mix(uFog, col, exp(-t * uFogD));
    }
    gl_FragColor = vec4(col, 1.0);
  }`;

export function createFoamWorld(preset = 'bone', { seed = 23 } = {}) {
  const P = PRESETS[preset] ?? PRESETS.bone, r = rng(seed + (preset === 'voids' ? 9 : 0));
  const group = new THREE.Group();
  const fog = new THREE.Color(P.fog[0]);
  const mat = new THREE.ShaderMaterial({
    side: THREE.BackSide, depthWrite: false,
    uniforms: { uInv: { value: new THREE.Matrix4() }, uTime: { value: 0 }, uPhi: { value: 0.5 }, uCell: { value: P.cell }, uWall: { value: P.wall }, uHoles: { value: P.holes }, uMode: { value: P.mode }, uJit: { value: P.jit ?? 0.18 }, uFog: { value: new THREE.Vector3(fog.r, fog.g, fog.b) }, uFogD: { value: P.fog[1] } },
    vertexShader: vertex, fragmentShader: fragment,
  });
  const shell = new THREE.Mesh(new THREE.SphereGeometry(900, 48, 24), mat);
  shell.renderOrder = -10; shell.frustumCulled = false;
  shell.onBeforeRender = () => { mat.uniforms.uInv.value.copy(shell.matrixWorld).invert(); };
  group.add(shell);
  // drifters in the open: marrow cells in the bone, dwarf galaxies in the voids
  const pos = [], col = [];
  for (let i = 0; i < 900; i++) {
    const v = new THREE.Vector3(gauss(r), gauss(r), gauss(r)).multiplyScalar(P.cell * 2.2);
    if (foamSdf(v.x, v.y, v.z, P) < 1) continue;
    pos.push(v.x, v.y, v.z);
    const b = 0.3 + 0.5 * r(); if (P.mode === 0) col.push(b, 0.8 * b, 0.45 * b); else col.push(0.7 * b, 0.75 * b, b);
  }
  const drift = specks(pos, col, P.mode === 0 ? 1.4 : 2);
  group.add(drift);
  const measured = porosity(P);
  let last = 0;
  return {
    preset, name: P.name, legend: P.legend, scale: P.scale, floor: P.floor, measured,
    caption: `${P.caption} Measured here: ${Math.round(measured * 100)}% open (${P.note}).`,
    fog: new THREE.FogExp2(P.fog[0], P.fog[1]), background: new THREE.Color(P.background), group,
    update(t, phi = 0.5) {
      const dt = Math.min(0.1, last ? t - last : 0); last = t;
      mat.uniforms.uTime.value = t; mat.uniforms.uPhi.value = phi;
      drift.rotation.y += dt * 0.01 * (0.5 + phi);
    },
    dispose() { group.traverse(o => { o.geometry?.dispose?.(); }); mat.dispose(); },
  };
}

/** The rule in small, for a dome's hologram: points on the foam's walls (short strokes, unit size). */
export function holo(preset = 'bone', seed = 6) {
  const P = PRESETS[preset] ?? PRESETS.bone, r = rng(seed), out = [], s = P.cell * 2.4;
  for (let i = 0; i < 9000 && out.length < 700; i++) {
    const x = (r() - 0.5) * s, y = (r() - 0.5) * s, z = (r() - 0.5) * s;
    if (Math.abs(foamSdf(x, y, z, P)) < P.cell * 0.05) out.push([[x / s, y / s, z / s], [x / s + 0.02, y / s + 0.01, z / s]]);
  }
  return out;
}

/**
 * THE SLICE (the author, 3 Dec: "if we can generate awesome 3D cavern-like structures, we can presumably cut them in
 * half and have mountain templates"): the foam cut by a plane, its walls the ridges, its cells the valleys. A terrain
 * mesh from `foamHeight`, coloured by height (valley, slope, ridge, snow), with a little noise for the rock; seen from
 * above at an angle, for made-up worlds' mountains.
 */
export function createSliceWorld(preset = 'bone', { size = 620, seg = 240, height = 80 } = {}) {
  const P = PRESETS[preset] ?? PRESETS.bone, cell = P.cell * 2.2, wall = P.wall * 4;
  const geo = new THREE.PlaneGeometry(size, size, seg, seg);
  geo.rotateX(-Math.PI / 2);
  const pos = geo.getAttribute('position'), hs = new Float32Array(pos.count);
  for (let i = 0; i < pos.count; i++) {
    const x = pos.getX(i), z = pos.getZ(i);
    const h = 0.88 * foamHeight(x, z, { cell, wall }) ** 2.2 + 0.12 * foamHeight(x * 2.3 + 91, z * 2.3 + 37, { cell, wall });
    hs[i] = h; pos.setY(i, h * height - 40);
  }
  geo.setAttribute('aH', new THREE.Float32BufferAttribute(hs, 1));
  geo.computeVertexNormals();
  const mat = new THREE.ShaderMaterial({
    fog: true, uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, { uTime: { value: 0 } }]),
    vertexShader: `attribute float aH; varying float vH; varying vec3 vN;
      #include <fog_pars_vertex>
      void main() { vH = aH; vN = normalize(normalMatrix * normal); vec4 mvPosition = modelViewMatrix * vec4(position, 1.0); gl_Position = projectionMatrix * mvPosition;
        #include <fog_vertex>
      }`,
    fragmentShader: `varying float vH; varying vec3 vN;
      #include <fog_pars_fragment>
      void main() {
        vec3 c = mix(vec3(0.06, 0.16, 0.1), vec3(0.32, 0.3, 0.26), smoothstep(0.08, 0.35, vH));
        c = mix(c, vec3(0.5, 0.46, 0.42), smoothstep(0.45, 0.75, vH));
        c = mix(c, vec3(0.95, 0.97, 1.0), smoothstep(0.7, 0.82, vH));
        float lit = 0.35 + 0.75 * max(0.0, dot(normalize(vN), normalize(vec3(-0.5, 0.8, 0.3))));
        gl_FragColor = vec4(c * lit, 1.0);
        #include <fog_fragment>
      }`,
  });
  const group = new THREE.Group();
  group.add(new THREE.Mesh(geo, mat));
  return {
    preset: `${preset}-slice`, name: `${P.name}, CUT: A RANGE OF MOUNTAINS`, legend: [['#f2f6ff', 'RIDGES (THE WALLS)'], ['#6b665c', 'SLOPES'], ['#1f3a33', 'VALLEYS (THE CELLS)']],
    scale: 'any', floor: P.floor, measured: 0,
    caption: `The foam cut through by a plane: its walls become the ridges, its cells the valleys, a range of mountains from the same rule as ${preset === 'voids' ? 'the cosmic voids' : 'the bone'} (foamHeight). A template for a made-up world's mountains. Schematic.`,
    fog: new THREE.FogExp2('#0a0f16', 0.0022), background: new THREE.Color('#0a0f16'), group, slice: true,
    update() {},
    dispose() { geo.dispose(); mat.dispose(); },
  };
}

