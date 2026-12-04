// branches.js: THE BRANCHING GENERATOR (ISS-159; sherlock/Generators.lean, BRANCHING). Fractal trees whose numbers are
// the brain's own, as Ansell and Kovács measured them (Communications Physics 7, 184, 2024: the human brain's neurons
// are fractal, poised at a critical point between two phases): segment sizes drawn from a power law with τ = 2.2, a
// child's radius by Rall's law (1959: r_p^{3/2} = 2 r_c^{3/2}, so r_c ≈ 0.63 r_p), aimed at d_f ≈ 1.56, the dimension
// that τ = 3 − (γ/ν)/d_f gives. The Lean table checks the numbers (dfImplied_value, rall_three_halves) and writes them
// to public/model/generators.json; `loadNumbers()` reads them, these are the fallback. Each world measures its own
// trees' box-counting dimension and says it: the measured value, not the target.
//   neurons  a forest of neurons on a dark field under fluorescence: warm somas and dendrites, an axon each, teal
//            astrocytes, synapses sparking; they fire in avalanches, each spike passing to its neighbours with a
//            branching ratio σ = 2Φ, so at Φ = 0.5 the network is critical (σ = 1), below it dies out, above it runs away
//   delta    a river delta from above: one channel forking to the sea, the same tree read the other way (a delta
//            distributes what dendrites gather), sediment flowing down it
// Schematic and interpretive, as filaments.js; the claim the scenes make is the paper's (empirical-result), the link
// to the theory's threshold interpretive (docs/agent/THEORY-STATUS.md, Outside Evidence).
import * as THREE from 'three';
import { rng, gauss, strand, tubes, lines, specks, riders, glowTexture } from './filaments.js';

export const NUMBERS = { tau: 2.2, df: 1.56, childRadius: 0.63, source: 'fallback' };
/** Read the Lean table's numbers (generators.json); keeps the fallback when it is missing. */
export async function loadNumbers(base = import.meta.env?.BASE_URL ?? './') {
  try {
    const d = await fetch(`${base}model/generators.json`).then(r => (r.ok ? r.json() : null));
    if (d?.branching) Object.assign(NUMBERS, d.branching, { source: 'generators.json' });
  } catch { /* the fallback stands */ }
  return NUMBERS;
}

/** A segment length from n(s) ~ s^-τ between smin and smax (inverse transform of the power law). */
export const powerLaw = (r, tau, smin, smax) => Math.min(smax, smin * (1 - r()) ** (-1 / (tau - 1)));

/**
 * Grow a tree: segments {a, b, radius, depth}. Each fork gives two children of Rall's radius, turned apart by
 * `spread` about one axis (`plane` keeps them in the xy plane, for a delta seen from above).
 */
export function growTree(r, from, dir, { radius = 1.5, maxDepth = 6, minRadius = 0.05, smin = 4, smax = 40, spread = 0.55, lenScale = 1, plane = false, bend = 0.12, numbers = NUMBERS } = {}) {
  const out = [];
  (function grow(a, d, rad, depth) {
    const b = a.clone().addScaledVector(d, powerLaw(r, numbers.tau, smin, smax) * lenScale);
    out.push({ a, b, radius: rad, depth });
    if (depth >= maxDepth || rad * numbers.childRadius < minRadius) return;
    const axis = plane ? new THREE.Vector3(0, 0, 1) : new THREE.Vector3(gauss(r), gauss(r), gauss(r)).cross(d).normalize();
    const turn = spread * (0.6 + 0.8 * r()), skew = (r() - 0.5) * spread * 0.6;
    for (const sgn of [1, -1]) {
      const c = d.clone().applyAxisAngle(axis, sgn * turn + skew);
      if (!plane) c.add(new THREE.Vector3(gauss(r), gauss(r), gauss(r)).multiplyScalar(bend)).normalize();
      grow(b, c, rad * numbers.childRadius, depth + 1);
    }
  })(from.clone(), dir.clone().normalize(), radius, 0);
  return out;
}

/** Points along segments, every `step` units (the tree as a set, for the box count). */
export function sample(segments, step = 0.5) {
  const pts = [];
  for (const { a, b } of segments) { const n = Math.max(1, Math.ceil(a.distanceTo(b) / step)); for (let k = 0; k <= n; k++) pts.push(a.clone().lerp(b, k / n)); }
  return pts;
}
/** The box-counting dimension: the slope of log N(ε) against log 1/ε, over ε from size/2^lo to size/2^hi. */
export function boxDimension(points, { lo = 2, hi = 6 } = {}) {
  const box = new THREE.Box3().setFromPoints(points), size = box.getSize(new THREE.Vector3()).length();
  const xs = [], ys = [];
  for (let k = lo; k <= hi; k++) {
    const eps = size / 2 ** k, cells = new Set();
    for (const p of points) cells.add(`${Math.floor((p.x - box.min.x) / eps)},${Math.floor((p.y - box.min.y) / eps)},${Math.floor((p.z - box.min.z) / eps)}`);
    xs.push(Math.log(1 / eps)); ys.push(Math.log(cells.size));
  }
  const mx = xs.reduce((s, x) => s + x, 0) / xs.length, my = ys.reduce((s, y) => s + y, 0) / ys.length;
  return xs.reduce((s, x, i) => s + (x - mx) * (ys[i] - my), 0) / xs.reduce((s, x) => s + (x - mx) ** 2, 0);
}

export const PRESETS = {
  neurons: {
    name: 'THE NEURONS', floor: 'whole-brain-cemi', scale: '10⁻¹ m', background: '#030206', fog: ['#0a0612', 0.0052],
    caption: 'A forest of neurons under fluorescence: somas and dendrites (warm), an axon each (red), astrocytes (teal), synapses sparking. Their trees grow by the brain\'s own numbers: segment sizes by a power law with τ = 2.2, each child\'s radius by Rall\'s law (0.63 of its parent). They fire in avalanches: each spike passes on with a branching ratio σ = 2Φ, critical at Φ = 0.5. Schematic.',
    legend: [['#ffb36b', 'SOMAS, DENDRITES'], ['#ff5a4d', 'AXONS'], ['#3de0d0', 'ASTROCYTES'], ['#fff3c4', 'SYNAPSES']],
  },
  delta: {
    name: 'THE DELTA', floor: 'geological', scale: '10⁵ m', background: '#020407', fog: ['#04080c', 0.0024],
    caption: 'A river delta from above: one channel forking to the sea, each fork narrower by the same rule as a dendrite\'s, segment lengths from the same power law; sediment flowing down. The same tree read the other way: a delta spreads what dendrites gather. Schematic.',
    legend: [['#5ee7ff', 'CHANNELS'], ['#e8d3a0', 'SEDIMENT'], ['#2a6cff', 'THE SEA'], ['#6b5a3a', 'THE PLAIN']],
  },
};

const curvesOf = (segs, r, wander) => segs.map(s => strand(s.a, s.b, r, wander));

export function createBranchWorld(preset = 'neurons', { seed = 11, numbers = NUMBERS } = {}) {
  const P = PRESETS[preset] ?? PRESETS.neurons, r = rng(seed + (preset === 'delta' ? 37 : 0));
  const group = new THREE.Group(), mats = [], movers = [];
  let measured = 0, update = () => {};
  if (preset === 'delta') {
    const Z = -240, SEA = -95, TOP = 125;
    // the plain and the sea: one plane, the sea a glow along the delta front
    const ground = new THREE.Mesh(new THREE.PlaneGeometry(760, 520), new THREE.ShaderMaterial({
      fog: true, uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, { uTime: { value: 0 }, uSea: { value: SEA } }]),
      vertexShader: `varying vec3 vP;
        #include <fog_pars_vertex>
        void main() { vP = position; vec4 mvPosition = modelViewMatrix * vec4(position, 1.0); gl_Position = projectionMatrix * mvPosition;
          #include <fog_vertex>
        }`,
      fragmentShader: `uniform float uTime, uSea; varying vec3 vP;
        #include <fog_pars_fragment>
        float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
        float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1,0)), f.x), mix(h(i + vec2(0,1)), h(i + vec2(1,1)), f.x), f.y); }
        void main() {
          vec2 q = vP.xy * 0.02; float n = n2(q) * 0.55 + n2(q * 2.7) * 0.3 + n2(q * 7.3) * 0.15;
          float sea = smoothstep(uSea + 30.0 * (n - 0.5), uSea - 40.0, vP.y);
          vec3 land = mix(vec3(0.05, 0.04, 0.025), vec3(0.16, 0.13, 0.07), n) * (0.8 + 0.4 * smoothstep(-0.2, 0.9, n));
          vec3 water = vec3(0.02, 0.07, 0.22) * (0.7 + 0.5 * n) + vec3(0.05, 0.25, 0.4) * exp(-abs(vP.y - uSea + 10.0) * 0.04) * (0.6 + 0.4 * sin(uTime * 0.6 + vP.x * 0.05));
          gl_FragColor = vec4(mix(land, water, sea), 1.0);
          #include <fog_fragment>
        }`,
    }));
    ground.position.z = Z; group.add(ground); mats.push(ground.material);
    // the channels: one trunk from the top of the frame, forking in the plane, stopped at the sea
    const segs = growTree(r, new THREE.Vector3(0, TOP, Z + 0.6), new THREE.Vector3(0, -1, 0), { radius: 5, maxDepth: 8, minRadius: 0.25, smin: 8, smax: 45, spread: 0.42, plane: true, bend: 0, numbers })
      .filter(s => s.a.y > SEA - 10);
    measured = boxDimension(sample(segs, 1));
    const chans = curvesOf(segs, r, 0.05);
    group.add(tubes(chans, i => Math.max(0.7, segs[i].radius), '#3fd2ff', { pulse: 0.6 })); mats.push(group.children.at(-1).material);
    group.add(lines(chans, '#9ff3ff', 0.75));
    const silt = riders(chans, 420, r, { color: '#e8d3a0', size: 2.2, speed: 0.06 });
    group.add(silt.group); movers.push(silt);
    const pos = [], col = [];   // the plain's scatter: villages of light along the banks, reeds
    for (const c of chans) for (let k = 0; k < 6; k++) { const p = c.getPointAt(r()).add(new THREE.Vector3(gauss(r) * 7, gauss(r) * 7, 0.8)); pos.push(p.x, p.y, p.z); const b = 0.25 + 0.4 * r(); col.push(0.9 * b, 0.75 * b, 0.45 * b); }
    group.add(specks(pos, col, 1.8));
  } else {
    // the neurons: somas in a loose layer; dendrites from each (one apical, longer, up), one axon down with collaterals
    const somas = Array.from({ length: 14 }, (_, i) => new THREE.Vector3(gauss(r) * 120, gauss(r) * 55, -40 - 250 * ((i + r()) / 14)));
    const somaMat = new THREE.SpriteMaterial({ map: glowTexture('#fff3dc', '#ff9a3d'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending });
    const cells = somas.map((s, i) => {
      const segs = [];
      const nd = 5 + Math.floor(r() * 3);
      for (let k = 0; k < nd; k++) {
        const up = k === 0, d = up ? new THREE.Vector3(gauss(r) * 0.2, 1, gauss(r) * 0.2) : new THREE.Vector3(gauss(r), gauss(r) * 0.8 + 0.2, gauss(r));
        segs.push(...growTree(r, s, d, { radius: up ? 1.6 : 1.1, maxDepth: up ? 7 : 5, smin: 3, smax: 24, lenScale: up ? 1.6 : 1, numbers }));
      }
      const axon = growTree(r, s, new THREE.Vector3(gauss(r) * 0.3, -1, gauss(r) * 0.3), { radius: 0.7, maxDepth: 3, smin: 14, smax: 70, spread: 0.35, lenScale: 2.2, bend: 0.05, numbers });
      if (i === 0) measured = boxDimension(sample(segs, 0.4));
      const dCurves = curvesOf(segs, r, 0.1), aCurves = curvesOf(axon, r, 0.04);
      const body = tubes(dCurves.filter((_, k) => segs[k].radius > 0.22), k => Math.max(0.2, segs.filter(q => q.radius > 0.22)[k].radius * 0.55), '#ff9a4d', { pulse: 0.5 });
      const twigs = lines(dCurves.filter((_, k) => segs[k].radius <= 0.22), '#ffb36b', 0.55);
      const ax = tubes(aCurves, 0.32, '#ff5a4d', { pulse: 1.2 });
      const soma = new THREE.Sprite(somaMat); soma.position.copy(s); soma.scale.setScalar(10 + 6 * r());
      group.add(body, twigs, ax, soma); mats.push(body.material, ax.material);
      const tips = segs.filter(q => q.depth >= 4).map(q => q.b);
      return { s, body, ax, soma, base: soma.scale.x, twigs, tips, fire: 0, next: [], due: -1 };
    });
    // astrocytes: small teal stars between them, many short branches
    for (let i = 0; i < 18; i++) {
      const c = new THREE.Vector3(gauss(r) * 140, gauss(r) * 70, -30 - 270 * r());
      const segs = [];
      for (let k = 0; k < 12; k++) segs.push(...growTree(r, c, new THREE.Vector3(gauss(r), gauss(r), gauss(r)), { radius: 0.5, maxDepth: 2, smin: 2, smax: 9, spread: 0.8, numbers }));
      group.add(lines(curvesOf(segs, r, 0.2), '#3de0d0', 0.5));
      const g = new THREE.Sprite(new THREE.SpriteMaterial({ map: glowTexture('#e0fffb', '#3de0d0'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, opacity: 0.8 }));
      g.position.copy(c); g.scale.setScalar(4); group.add(g);
    }
    // synapses: sparks at the dendrites' tips, lit when their neuron fires
    const sp = [], sc = [], owner = [];
    cells.forEach((c, i) => c.tips.forEach(t => { sp.push(t.x, t.y, t.z); sc.push(0.3, 0.27, 0.18); owner.push(i); }));
    const sparks = specks(sp, sc, 1.6); group.add(sparks);
    const colours = sparks.geometry.getAttribute('color');
    // the haze: faint specks at every depth
    const hp = [], hc = [];
    for (let i = 0; i < 5000; i++) { hp.push(gauss(r) * 170, gauss(r) * 100, -10 - 300 * r()); const b = 0.08 + 0.12 * r(); hc.push(b * 1.1, b * 0.8, b); }
    group.add(specks(hp, hc, 1.1));
    // the network: each neuron's four nearest; a spike passes to each with probability σ/4 after a short delay
    cells.forEach((c, i) => { c.next = cells.map((d, j) => [j, c.s.distanceTo(d.s)]).filter(([j]) => j !== i).sort((x, y) => x[1] - y[1]).slice(0, 4).map(([j]) => j); });
    const stats = { sigma: 1, avalanche: 0, last: 0 };
    const tint = new THREE.Color();
    update = (t, dt, phi) => {
      stats.sigma = 2 * phi;
      const quiet = cells.every(c => c.fire < 0.05 && c.due < 0);
      if (quiet) { if (stats.avalanche) stats.last = stats.avalanche; stats.avalanche = 0; if (r() < dt * 0.8) cells[Math.floor(r() * cells.length)].due = t; }
      for (const c of cells) {
        if (c.due >= 0 && t >= c.due) {
          c.due = -1; c.fire = 1; stats.avalanche++;
          for (const j of c.next) if (r() < stats.sigma / 4 && cells[j].due < 0 && cells[j].fire < 0.3) cells[j].due = t + 0.25 + 0.2 * r();
        }
        c.fire *= Math.exp(-dt * 2.2);
        c.soma.scale.setScalar(c.base * (1 + 0.9 * c.fire));
        tint.set('#ff9a4d').multiplyScalar(1 + 2.4 * c.fire); c.body.material.uniforms.uColor.value.copy(tint);
        tint.set('#ff5a4d').multiplyScalar(1 + 3 * c.fire); c.ax.material.uniforms.uColor.value.copy(tint);
        c.twigs.material.opacity = 0.45 + 0.5 * c.fire;
      }
      for (let k = 0; k < owner.length; k++) { const f = cells[owner[k]].fire; colours.setXYZ(k, 0.3 + 1.2 * f, 0.27 + 1.1 * f, 0.18 + 0.8 * f); }
      colours.needsUpdate = true;
    };
    group.userData.stats = stats;
  }
  let last = 0;
  return {
    preset, name: P.name, legend: P.legend, scale: P.scale, floor: P.floor, measured,
    caption: `${P.caption} Measured here: d_f ≈ ${measured.toFixed(2)} (box counting; the paper's neurons 1.1–1.9, the target ${numbers.df}).`,
    stats: group.userData.stats ?? null,
    fog: new THREE.FogExp2(P.fog[0], P.fog[1]), background: new THREE.Color(P.background), group,
    update(t, phi = 0.5) {
      const dt = Math.min(0.1, last ? t - last : 0); last = t;
      for (const m of mats) if (m?.uniforms) { if (m.uniforms.uTime) m.uniforms.uTime.value = t; if (m.uniforms.uPhi) m.uniforms.uPhi.value = phi; }
      for (const mv of movers) mv.step(dt, 0.6 + 1.2 * phi, t);
      update(t, dt, phi);
    },
    dispose() { group.traverse(o => { o.geometry?.dispose?.(); }); },
  };
}

/** The rule in small, for a dome's hologram: one tree (a neuron's dendrites, a delta's channels), polylines. */
export function holo(preset = 'neurons', seed = 4) {
  const r = rng(seed), segs = [];
  if (preset === 'delta') segs.push(...growTree(r, new THREE.Vector3(0, 1, 0), new THREE.Vector3(0, -1, 0), { maxDepth: 7, smin: 0.05, smax: 0.4, spread: 0.42, plane: true, bend: 0 }));
  else for (let k = 0; k < 6; k++) segs.push(...growTree(r, new THREE.Vector3(), new THREE.Vector3(gauss(r), gauss(r) + 0.6, gauss(r)), { maxDepth: 5, smin: 0.04, smax: 0.3 }));
  return segs.map(s => [s.a.toArray(), s.b.toArray()]);
}
