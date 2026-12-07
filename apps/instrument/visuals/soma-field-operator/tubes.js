// tubes.js: THE TUBES GENERATOR, FLOW IN TUBES (ISS-159; sherlock/Generators.lean, TUBES: "a tree of tubes carrying a
// flow: radii by Murray's law, the speed with the radius"). One rule at two ends of the zoom: a tree of tubes, at every
// fork the parent's radius cubed the sum of the children's (Murray 1926: the tree that moves a flow for the least work),
// the flow's speed going with the radius (the same law's constant shear at the wall), so what flows in at a fork flows
// out. The flow is the moving light: grains along the tubes, each fork sharing them by the children's r³.
//   arteries  the arterial tree at the human level: the blood out from a trunk to ever finer branches, red cells and a
//             few white ones in the stream, the walls lit
//   plumes    mantle plumes at the planetary level: the same tree upside down, thin tributaries in the hot layer at the
//             core's edge joining into a conduit that rises to a mushroom head under the crust; hot rock, slow
// Each world says what it measured: the forks, and the flow in against the flow out at them. Schematic, interpretive.
import * as THREE from 'three';
import { rng, gauss, specks, strand, tubes } from './filaments.js';

export const PRESETS = {
  arteries: {
    name: 'THE ARTERIES', floor: 'human-vertebrate', scale: '10⁻² m', background: '#05020a', fog: ['#12040c', 0.0042], behind: false,
    // outside the canopy in turn with the bone (the author, 7 Dec: a level cycles its worlds; before, ISS-159: the bone alone)
    wall: '#ff3d7a', cells: ['#ff2a3a', '#dff6ff'], speed: 34, depth: 7, up: false,
    caption: 'The arterial tree: the blood out from a trunk to ever finer branches, red cells and a few white ones in the stream. One rule: at every fork the parent\'s radius cubed is the children\'s summed (Murray\'s law), the speed goes with the radius, so the flow in is the flow out. Schematic.',
    legend: [['#ff3d7a', 'ARTERIAL WALLS'], ['#ff2a3a', 'RED CELLS'], ['#dff6ff', 'WHITE CELLS']],
  },
  plumes: {
    name: 'THE MANTLE PLUMES', floor: 'planetary', scale: '10⁶ m', background: '#060201', fog: ['#1a0703', 0.0034], behind: false,
    outside: false,   // on this page; the planetary level's view outside stays T-2 (the grand tour's stop)
    wall: '#ff8a2a', cells: ['#ffd27a', '#ff5a1a'], speed: 12, depth: 6, up: true,
    caption: 'Mantle plumes: hot rock rising from the core\'s edge, thin tributaries in the hot layer there joining into a conduit that rises three thousand kilometres to a mushroom head under the crust. The arteries\' rule upside down, the flow joining instead of parting: a picture of the rule, not a claim that the mantle keeps Murray\'s law. Schematic.',
    legend: [['#ff8a2a', 'CONDUITS'], ['#ffd27a', 'HOT ROCK RISING'], ['#ff5a1a', 'THE CORE\'S EDGE'], ['#ffb347', 'THE PLUME HEAD']],
  },
};

const MURRAY = 3;   // the exponent: r_parent^3 = Σ r_child^3

/** A tree of tubes from `root` along `dir`: forks by Murray's law, the larger child turning less. Segments in the order
    grown, each with its parent's index (−1 for the trunk). `outward` bends the branches away from the axis (the
    plumes' tributaries fanning across the hot layer). */
export function grow(r, { root, dir, radius, length, depth, spread = 0.55, outward = 0 }) {
  const segs = [];
  const go = (a, d, rad, k, parent) => {
    const len = length * Math.pow(rad / radius, 0.75) * (0.8 + 0.4 * r());
    const b = a.clone().addScaledVector(d, len);
    const i = segs.push({ a, b, r: rad, k, parent, kids: [] }) - 1;
    if (parent >= 0) segs[parent].kids.push(i);
    if (k >= depth) return;
    const f = 0.3 + 0.4 * r();                            // the share of the flow (r³) the first child takes
    const rs = [rad * Math.cbrt(f), rad * Math.cbrt(1 - f)];
    const side = new THREE.Vector3(gauss(r), gauss(r), gauss(r)).cross(d).normalize();
    rs.forEach((rc, j) => {
      const turn = spread * (1.15 - rc / rad) * (j ? -1 : 1) + gauss(r) * 0.12;
      const nd = d.clone().applyAxisAngle(side, turn);
      if (outward) { const o = new THREE.Vector3(b.x - root.x, 0, b.z - root.z); if (o.lengthSq() < 1e-6) o.set(gauss(r), 0, gauss(r)); nd.addScaledVector(o.normalize(), outward).normalize(); }
      go(b.clone(), nd, rc, k + 1, i);
    });
  };
  go(root.clone(), dir.clone().normalize(), radius, 0, -1);
  return segs;
}

/** Murray's law as built: at each fork Σ r_child³ / r_parent³ (1 is the law). */
export function murray(segs) {
  return segs.filter(s => s.kids.length).map(s => s.kids.reduce((t, k) => t + segs[k].r ** MURRAY, 0) / s.r ** MURRAY);
}

export function createTubeWorld(preset = 'arteries', { seed = 17 } = {}) {
  const P = PRESETS[preset] ?? PRESETS.arteries, r = rng(seed + (preset === 'plumes' ? 29 : 0));
  const group = new THREE.Group();
  const trees = P.up
    ? [[-95, -150], [25, -235], [125, -125]].map(([x, z]) => grow(r, { root: new THREE.Vector3(x, 72, z), dir: new THREE.Vector3(0, -1, 0), radius: 9, length: 46, depth: P.depth, spread: 0.5, outward: 0.55 }))
    : [[-40, -25, 20, 0.2, 0.1], [45, 20, 10, -0.22, -0.12], [5, 55, -40, 0, -0.3]].map(([x, y, z, dx, dy]) =>
        grow(r, { root: new THREE.Vector3(x, y, z), dir: new THREE.Vector3(dx, dy, -1), radius: 6.5, length: 62, depth: P.depth }));
  // the curves in the flow's direction: out along the arteries, in and up along the plumes
  const curves = [], rad = [], paths = [];
  for (const segs of trees) {
    const base = curves.length;
    for (const s of segs) { curves.push(P.up ? strand(s.b, s.a, r, 0.06) : strand(s.a, s.b, r, 0.06)); rad.push(s.r); }
    paths.push({ segs, base });
  }
  const walls = tubes(curves, i => rad[i], P.wall, { pulse: 0.8 });
  group.add(walls);
  const mats = [walls.material];
  if (P.up) {
    // the heads under the crust, and the hot layer at the core's edge they rise from
    for (const { segs } of paths) {
      const top = segs[0].a, ring = [];
      for (let k = 0; k <= 24; k++) { const a = k / 24 * Math.PI * 2; ring.push(new THREE.Vector3(top.x + Math.cos(a) * 30, top.y + 8 + Math.sin(a * 3) * 1.5, top.z + Math.sin(a) * 30)); }
      const head = tubes([new THREE.CatmullRomCurve3(ring, true)], 11, '#ffb347', { pulse: 0.5 });
      group.add(head); mats.push(head.material);
    }
    const floor = new THREE.Mesh(new THREE.CircleGeometry(520, 48), new THREE.MeshBasicMaterial({ color: '#ff5a1a', transparent: true, opacity: 0.22, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide }));
    floor.rotation.x = -Math.PI / 2; floor.position.y = -150; group.add(floor);
  }
  // the flow: grains along the tubes; at a fork the next tube by its share of r³ (the flow parts as Murray's law says)
  const N = P.up ? 1600 : 2600, grains = [];
  const pick = (segs, i) => {
    const kids = segs[i].kids, tot = kids.reduce((t, k) => t + segs[k].r ** MURRAY, 0);
    let x = r() * tot;
    for (const k of kids) { x -= segs[k].r ** MURRAY; if (x <= 0) return k; }
    return kids[kids.length - 1];
  };
  // a plume's grain starts at a tributary's end, chosen by its flow, and runs up to the trunk
  const leafOf = segs => { let i = 0; while (segs[i].kids.length) i = pick(segs, i); return i; };
  const pos = new Float32Array(N * 3), col = [];
  const cA = new THREE.Color(P.cells[0]), cB = new THREE.Color(P.cells[1]);
  for (let n = 0; n < N; n++) {
    const p = paths[n % paths.length], white = r() < 0.06;
    grains.push({ p, i: P.up ? leafOf(p.segs) : 0, t: r(), off: new THREE.Vector3(gauss(r), gauss(r), gauss(r)).multiplyScalar(0.35), head: -1 });
    const c = P.up ? cA.clone().lerp(cB, r() * 0.5) : white ? cB : cA;
    col.push(c.r, c.g, c.b);
  }
  const flow = specks(Array.from(pos), col, P.up ? 2.6 : 1.7);
  group.add(flow);
  const at = new THREE.Vector3();
  const forks = trees.flatMap(murray), worst = Math.max(...forks.map(x => Math.abs(x - 1)));
  let last = 0;
  return {
    preset, name: P.name, legend: P.legend, scale: P.scale, floor: P.floor,
    measured: { forks: forks.length, worst },
    caption: `${P.caption} Measured here: ${forks.length} ${P.up ? 'joins' : 'forks'}, the flow in against the flow out within ${(worst * 100).toFixed(3)}%.`,
    fog: new THREE.FogExp2(P.fog[0], P.fog[1]), background: new THREE.Color(P.background), group,
    update(t, phi = 0.5) {
      const dt = Math.min(0.1, last ? t - last : 0); last = t;
      for (const m of mats) { m.uniforms.uTime.value = t; m.uniforms.uPhi.value = phi; }
      const arr = flow.geometry.getAttribute('position');
      for (let n = 0; n < N; n++) {
        const g = grains[n], segs = g.p.segs;
        if (g.head >= 0) {
          // in a plume's head: out under the crust, then back to the hot layer
          g.head += dt * 0.35 * (0.5 + phi);
          const top = segs[0].a, a = g.off.x * 9;
          if (g.head >= 1) { g.head = -1; g.i = leafOf(segs); g.t = 0; }
          else { arr.setXYZ(n, top.x + Math.cos(a) * 30 * g.head, top.y + 8, top.z + Math.sin(a) * 30 * g.head); continue; }
        }
        const s = segs[g.i];
        g.t += dt * P.speed * (0.5 + phi) * (s.r / segs[0].r) / s.a.distanceTo(s.b);
        if (g.t >= 1) {
          g.t = 0;
          if (P.up) { if (s.parent < 0) { g.head = 0; continue; } g.i = s.parent; }   // up the trunk, then the head
          else g.i = s.kids.length ? pick(segs, g.i) : 0;                           // out to a capillary, then again
        }
        curves[g.p.base + g.i].getPoint(g.t, at);
        at.addScaledVector(g.off, segs[g.i].r);
        arr.setXYZ(n, at.x, at.y, at.z);
      }
      arr.needsUpdate = true;
    },
    dispose() { group.traverse(o => { o.geometry?.dispose?.(); }); for (const m of mats) m.dispose(); flow.material.dispose(); },
  };
}

/** The rule in small, for a dome's hologram: the tree's segments, unit size. */
export function holo(preset = 'arteries', seed = 5) {
  const P = PRESETS[preset] ?? PRESETS.arteries, r = rng(seed);
  const segs = grow(r, { root: new THREE.Vector3(0, 0, 0), dir: new THREE.Vector3(0, P.up ? -1 : 0, P.up ? 0 : -1), radius: 1, length: 1, depth: 6, outward: P.up ? 0.55 : 0 });
  const box = new THREE.Box3(); for (const s of segs) { box.expandByPoint(s.a); box.expandByPoint(s.b); }
  const c = box.getCenter(new THREE.Vector3()), k = 1 / Math.max(...box.getSize(new THREE.Vector3()).toArray());
  const n = v => v.clone().sub(c).multiplyScalar(k).toArray();
  return segs.map(s => [n(s.a), n(s.b)]);
}
