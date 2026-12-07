// filaments.js: ONE GENERATOR FOR THE ZOOMABLE STRUCTURE (the author, 3 Dec: "a nebular structure that ALSO looks
// similar ... so a zoomable structure too"; the chats, via H-AL: "the cosmic web uses the exact same glowing filament-
// and-node topology as brain neurons"; the look: "fluorescence at bio level looks really cool", neon on dark, "we're
// doing sci-fi, not medicine"). A network of nodes and filaments, light flowing along them, in a fog; the same code at
// two ends of the zoom, only its parameters different:
//   cell  the inside of a cell under a fluorescence microscope (Harvard BioVisions' "cytoskeleton cathedral", the
//         BBC's cell interior): microtubules as GFP-green girders from the centrosome, the nucleus a DAPI-blue horizon
//         with its pores, the actin cortex a red mesh (k nearest neighbours), clathrin cages (geodesic spheres),
//         vesicles riding the girders, kinesins walking two-footed with their cargo, the crowded cytoplasm as specks
//   web   the cosmic web: clusters of galaxies as nodes, the filaments between them (the same k nearest neighbours),
//         galaxies strewn along them, matter flowing in towards the clusters, the voids between
// Schematic and interpretive: the right parts in the right relations, not to scale or count. Each scene says so.
// Used by filaments.html (a page each) and the 3D cockpit (outside the canopy at those levels). Its helpers (the strand,
// the glowing tubes, specks, riders) are shared by the other generators: branches.js, foam.js, cloud.js (worlds.js).
import * as THREE from 'three';
import { mergeGeometries } from 'three/examples/jsm/utils/BufferGeometryUtils.js';

export const rng = seed => { let s = seed >>> 0; return () => (s = (Math.imul(s, 1664525) + 1013904223) >>> 0) / 4294967296; };
export const gauss = r => Math.sqrt(-2 * Math.log(r() + 1e-12)) * Math.cos(2 * Math.PI * r());

/** k nearest neighbours under a length: the network the cell's actin and the cosmic web share. */
export function network(nodes, k, maxLen) {
  const edges = new Set(), out = [];
  nodes.forEach((a, i) => {
    const near = nodes.map((b, j) => [j, a.distanceTo(b)]).filter(([j, d]) => j !== i && d < maxLen).sort((x, y) => x[1] - y[1]).slice(0, k);
    for (const [j] of near) { const key = i < j ? `${i}-${j}` : `${j}-${i}`; if (!edges.has(key)) { edges.add(key); out.push([i, j]); } }
  });
  return out;
}

/** A filament between two points, sagging and wandering a little (a curve, not a rod). */
export function strand(a, b, r, wander) {
  const pts = [a.clone()];
  for (const t of [0.33, 0.66]) {
    const p = a.clone().lerp(b, t);
    p.add(new THREE.Vector3(gauss(r), gauss(r), gauss(r)).multiplyScalar(a.distanceTo(b) * wander));
    pts.push(p);
  }
  pts.push(b.clone());
  return new THREE.CatmullRomCurve3(pts);
}

// glowing tubes: the colour lit at the rims (fresnel), light pulses running along them, faster and brighter with Φ
export function tubeMaterial(color, { pulse = 1 } = {}) {
  return new THREE.ShaderMaterial({
    transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, fog: true,
    uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, { uColor: { value: new THREE.Color(color) }, uTime: { value: 0 }, uPhi: { value: 0.5 }, uPulse: { value: pulse } }]),
    vertexShader: `attribute float aSeed; varying vec2 vUv; varying float vSeed; varying vec3 vN; varying vec3 vV;
      #include <fog_pars_vertex>
      void main() { vUv = uv; vSeed = aSeed; vN = normalize(normalMatrix * normal); vec4 mvPosition = modelViewMatrix * vec4(position, 1.0); vV = normalize(-mvPosition.xyz); gl_Position = projectionMatrix * mvPosition;
        #include <fog_vertex>
      }`,
    fragmentShader: `uniform vec3 uColor; uniform float uTime, uPhi, uPulse; varying vec2 vUv; varying float vSeed; varying vec3 vN; varying vec3 vV;
      #include <fog_pars_fragment>
      void main() {
        float rim = pow(1.0 - abs(dot(normalize(vN), normalize(vV))), 1.6);
        float run = fract(vUv.x * 3.0 - uTime * (0.08 + 0.25 * uPhi) + vSeed);
        float pulse = smoothstep(0.06, 0.0, abs(run - 0.5)) * uPulse * (0.6 + 1.4 * uPhi);
        gl_FragColor = vec4(uColor * (0.25 + 0.9 * rim + 1.6 * pulse), 1.0);
        #include <fog_fragment>
      }`,
  });
}
export function tubes(curves, radius, color, opts) {
  const geos = curves.map((c, i) => {
    const g = new THREE.TubeGeometry(c, Math.max(8, Math.round(c.getLength() / 4)), typeof radius === 'function' ? radius(i) : radius, 8, false);
    g.setAttribute('aSeed', new THREE.Float32BufferAttribute(new Array(g.getAttribute('position').count).fill((i * 0.6180339) % 1), 1));
    return g;
  });
  return new THREE.Mesh(mergeGeometries(geos), tubeMaterial(color, opts));
}
export function lines(curves, color, opacity) {
  const pts = [];
  for (const c of curves) { const p = c.getPoints(10); for (let k = 0; k < p.length - 1; k++) pts.push(p[k], p[k + 1]); }
  return new THREE.LineSegments(new THREE.BufferGeometry().setFromPoints(pts), new THREE.LineBasicMaterial({ color, transparent: true, opacity, blending: THREE.AdditiveBlending, depthWrite: false }));
}
export function glowTexture(inner = '#ffffff', outer = '#88ccff') {
  const c = document.createElement('canvas'); c.width = c.height = 128;
  const ctx = c.getContext('2d'), g = ctx.createRadialGradient(64, 64, 0, 64, 64, 64);
  g.addColorStop(0, inner); g.addColorStop(0.2, inner); g.addColorStop(0.45, outer); g.addColorStop(1, 'rgba(0,0,0,0)');
  ctx.fillStyle = g; ctx.fillRect(0, 0, 128, 128);
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t;
}
// points strewn round curves (galaxies along filaments) or through a volume (the crowded cytoplasm)
export function specks(positions, colors, size) {
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(positions, 3));
  g.setAttribute('color', new THREE.Float32BufferAttribute(colors, 3));
  return new THREE.Points(g, new THREE.PointsMaterial({ size, vertexColors: true, map: glowTexture('#ffffff', 'rgba(255,255,255,0.4)'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, sizeAttenuation: true }));
}
// riders: sprites moving along curves (vesicles on microtubules, matter falling into clusters)
export function riders(curves, n, r, { color, size, speed, from = 0 }) {
  const group = new THREE.Group(), list = [];
  const mat = new THREE.SpriteMaterial({ map: glowTexture('#ffffff', color), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending });
  for (let i = 0; i < n; i++) {
    const s = new THREE.Sprite(mat); s.scale.setScalar(size * (0.6 + 0.8 * r()));
    group.add(s);
    list.push({ s, c: curves[Math.floor(r() * curves.length)], t: r(), v: speed * (0.5 + r()) * (r() < from ? -1 : 1) });
  }
  return { group, step(dt, k = 1) { for (const it of list) { it.t = (it.t + it.v * dt * k + 1) % 1; it.c.getPointAt(it.t, it.s.position); } } };
}

export const PRESETS = {
  cell: {
    name: 'THE CELL', floor: 'cellular-synaptic', behind: false,   // already all round the viewer (the actin cortex a shell)
    scale: '10⁻⁶ m', background: '#02070b', fog: ['#06141c', 0.0058],
    caption: 'Inside a cell, as a fluorescence microscope colours it: microtubules (green) from the centrosome, girders for the motors; the nucleus (blue) on the horizon, its pores lit; the actin cortex (red), a mesh; clathrin cages; vesicles riding the girders; kinesins walking with their cargo; the crowded cytoplasm. Schematic: the parts and their relations, not their numbers.',
    legend: [['#3dff7a', 'MICROTUBULES (GFP)'], ['#3d7bff', 'THE NUCLEUS (DAPI)'], ['#ff3d6a', 'ACTIN (PHALLOIDIN)'], ['#ffc04d', 'VESICLES, KINESIN'], ['#bfeaff', 'CLATHRIN CAGES']],
  },
  web: {
    name: 'THE COSMIC WEB', floor: 'cosmic-web', scale: '10²⁶ m', background: '#010108', fog: ['#030212', 0.0026],
    caption: 'The cosmic web: clusters of galaxies (the nodes) joined by filaments, galaxies strewn along them, matter falling in towards the clusters, voids between. The same generator as the cell\'s actin and microtubules: k nearest neighbours under a length, light flowing along the strands. Schematic.',
    legend: [['#ffe7c4', 'GALAXY CLUSTERS'], ['#8f7dff', 'FILAMENTS'], ['#9fd4ff', 'GALAXIES'], ['#ff7ad9', 'INFALL']],
  },
};

export function createFilamentWorld(preset = 'cell', { seed = 7 } = {}) {
  const P = PRESETS[preset] ?? PRESETS.cell, r = rng(seed + (preset === 'web' ? 101 : 0));
  const group = new THREE.Group(), mats = [], movers = [], spinners = [];
  const keep = m => { mats.push(m.material); return m; };
  if (preset === 'web') {
    // the clusters: nodes in a ball, some heavier (brighter); the filaments: k = 3 nearest under 170
    const nodes = Array.from({ length: 80 }, () => new THREE.Vector3(gauss(r), gauss(r) * 0.8, gauss(r)).multiplyScalar(140).add(new THREE.Vector3(0, 0, -150)));
    const edges = network(nodes, 3, 170);
    const curves = edges.map(([a, b]) => strand(nodes[a], nodes[b], r, 0.12));
    group.add(keep(tubes(curves, i => 0.5 + 1.2 * r(), '#8f7dff', { pulse: 0.8 })));
    group.add(lines(network(nodes, 6, 230).map(([a, b]) => strand(nodes[a], nodes[b], r, 0.2)), '#4a3c9a', 0.25));   // the fainter sheets
    const cl = new THREE.SpriteMaterial({ map: glowTexture('#fff6e6', '#ffb36b'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending });
    nodes.forEach(n => { const s = new THREE.Sprite(cl); s.position.copy(n); s.scale.setScalar(6 + 16 * r() ** 2); group.add(s); });
    const pos = [], col = [];
    for (const c of curves) for (let k = 0; k < 60; k++) {
      const p = c.getPointAt(r()); p.add(new THREE.Vector3(gauss(r), gauss(r), gauss(r)).multiplyScalar(3));
      pos.push(p.x, p.y, p.z); const b = 0.5 + 0.5 * r(); col.push(0.6 * b, 0.8 * b, b);
    }
    group.add(specks(pos, col, 1.6));
    const inflow = riders(curves, 260, r, { color: '#ff7ad9', size: 2.2, speed: 0.05, from: 0.5 });
    group.add(inflow.group); movers.push(inflow);
  } else {
    // THE NUCLEUS on the horizon: DAPI blue, mottled chromatin, its pores lit
    const NUC = new THREE.Vector3(40, -70, -330), NR = 130;
    const nucleus = new THREE.Mesh(new THREE.SphereGeometry(NR, 96, 64), new THREE.ShaderMaterial({
      transparent: true, depthWrite: true, fog: true,
      uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, { uTime: { value: 0 }, uPhi: { value: 0.5 } }]),
      vertexShader: `varying vec3 vP; varying vec3 vN; varying vec3 vV;
        #include <fog_pars_vertex>
        void main() { vP = position; vN = normalize(normalMatrix * normal); vec4 mvPosition = modelViewMatrix * vec4(position, 1.0); vV = normalize(-mvPosition.xyz); gl_Position = projectionMatrix * mvPosition;
          #include <fog_vertex>
        }`,
      fragmentShader: `uniform float uTime, uPhi; varying vec3 vP; varying vec3 vN; varying vec3 vV;
        #include <fog_pars_fragment>
        float h(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
        float n3(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
          return mix(mix(mix(h(i), h(i + vec3(1,0,0)), f.x), mix(h(i + vec3(0,1,0)), h(i + vec3(1,1,0)), f.x), f.y), mix(mix(h(i + vec3(0,0,1)), h(i + vec3(1,0,1)), f.x), mix(h(i + vec3(0,1,1)), h(i + vec3(1,1,1)), f.x), f.y), f.z); }
        void main() {
          vec3 q = normalize(vP) * 6.0;
          float chrom = n3(q) * 0.6 + n3(q * 2.3) * 0.3 + n3(q * 5.1) * 0.1;
          float rim = pow(1.0 - abs(dot(normalize(vN), normalize(vV))), 2.0);
          vec3 c = vec3(0.12, 0.28, 1.0) * (0.12 + 0.55 * smoothstep(0.35, 0.75, chrom) + 1.2 * rim) * (0.85 + 0.3 * uPhi);
          gl_FragColor = vec4(c, 1.0);
          #include <fog_fragment>
        }`,
    }));
    nucleus.position.copy(NUC); group.add(nucleus); mats.push(nucleus.material);
    const pores = [], pc = [];
    for (let i = 0; i < 420; i++) { const v = new THREE.Vector3(gauss(r), gauss(r), gauss(r)).normalize().multiplyScalar(NR * 1.005).add(NUC); pores.push(v.x, v.y, v.z); pc.push(0.6, 0.85, 1); }
    group.add(specks(pores, pc, 2.4));
    // THE MICROTUBULES: girders from the centrosome beside the nucleus, out past the viewer to the cell's edge
    const CENTRO = NUC.clone().add(new THREE.Vector3(-120, 95, 150));
    const ends = Array.from({ length: 22 }, () => { const d = new THREE.Vector3(gauss(r), gauss(r) * 0.7, Math.abs(gauss(r)) * 0.8 + 0.6).normalize(); return CENTRO.clone().add(d.multiplyScalar(300 + 120 * r())); });
    const girders = ends.map(e => strand(CENTRO, e, r, 0.06));
    group.add(keep(tubes(girders, i => 0.45 + 0.35 * r(), '#2fd866', { pulse: 0.7 })));
    const aster = new THREE.Sprite(new THREE.SpriteMaterial({ map: glowTexture('#eaffef', '#3dff7a'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending }));
    aster.position.copy(CENTRO); aster.scale.setScalar(14); group.add(aster);
    // THE ACTIN CORTEX: a red mesh in a shell round the viewer (k = 3 nearest under 42; the same network as the web)
    const anodes = Array.from({ length: 520 }, () => { const d = new THREE.Vector3(gauss(r), gauss(r), gauss(r)).normalize(); return d.multiplyScalar(150 + 90 * r()).add(new THREE.Vector3(0, 0, -60)); });
    const actin = network(anodes, 3, 42).map(([a, b]) => strand(anodes[a], anodes[b], r, 0.15));
    group.add(lines(actin, '#ff4d78', 0.8));
    group.add(keep(tubes(actin.filter((_, i) => i % 4 === 0), 0.22, '#ff3d6a', { pulse: 0.5 })));
    // VESICLES riding the girders, both ways (dynein back, kinesin out)
    const ves = riders(girders, 90, r, { color: '#ffc04d', size: 2.6, speed: 0.012, from: 0.4 });
    group.add(ves.group); movers.push(ves);
    // KINESINS: a cargo sphere carried by two alternating feet, walking a girder
    const foot = new THREE.MeshBasicMaterial({ color: '#ffd27a', transparent: true, opacity: 0.9, blending: THREE.AdditiveBlending, depthWrite: false });
    const kin = Array.from({ length: 7 }, (_, i) => {
      const g = new THREE.Group();
      const cargo = new THREE.Mesh(new THREE.SphereGeometry(1.8 + 0.8 * r(), 24, 16), new THREE.MeshBasicMaterial({ color: '#ff9f2e', transparent: true, opacity: 0.35, blending: THREE.AdditiveBlending, depthWrite: false }));
      const shell = new THREE.Mesh(new THREE.SphereGeometry(cargo.geometry.parameters.radius * 1.02, 24, 16), new THREE.MeshBasicMaterial({ color: '#ffe0a0', wireframe: true, transparent: true, opacity: 0.25, blending: THREE.AdditiveBlending, depthWrite: false }));
      const f1 = new THREE.Mesh(new THREE.CapsuleGeometry(0.3, 1.0, 4, 8), foot), f2 = f1.clone();
      const stalk = new THREE.Mesh(new THREE.CylinderGeometry(0.25, 0.25, 1, 6), foot);
      g.add(cargo, shell, f1, f2, stalk); group.add(g);
      return { g, cargo, f1, f2, stalk, c: girders[(i * 3) % girders.length], t: 0.15 + 0.1 * i % 0.7, v: 0.006 + 0.004 * r() };
    });
    movers.push({ step(dt, k = 1, time = 0) {
      const p = new THREE.Vector3(), tan = new THREE.Vector3(), up = new THREE.Vector3(0, 1, 0);
      for (const it of kin) {
        it.t = (it.t + it.v * dt * k) % 1;
        it.c.getPointAt(it.t, p); it.c.getTangentAt(it.t, tan);
        const side = new THREE.Vector3().crossVectors(tan, up).normalize(), lift = new THREE.Vector3().crossVectors(side, tan).normalize();
        const ph = time * 4 * k + it.t * 60, s1 = Math.sin(ph), s2 = Math.sin(ph + Math.PI);
        it.f1.position.copy(p).addScaledVector(tan, s1 * 0.7).addScaledVector(lift, 0.8 + Math.max(0, s1) * 0.5);
        it.f2.position.copy(p).addScaledVector(tan, s2 * 0.7).addScaledVector(lift, 0.8 + Math.max(0, s2) * 0.5);
        const top = p.clone().addScaledVector(lift, 3);
        it.stalk.position.copy(p).addScaledVector(lift, 2); it.stalk.scale.y = 1.8; it.stalk.lookAt(top); it.stalk.rotateX(Math.PI / 2);
        it.cargo.position.copy(p).addScaledVector(lift, 2.8 + it.cargo.geometry.parameters.radius);
        it.g.children[1].position.copy(it.cargo.position);
      }
    } });
    // CLATHRIN CAGES: geodesic spheres drifting, turning
    const cageMat = new THREE.LineBasicMaterial({ color: '#bfeaff', transparent: true, opacity: 0.8, blending: THREE.AdditiveBlending, depthWrite: false });
    for (let i = 0; i < 16; i++) {
      const c = new THREE.LineSegments(new THREE.EdgesGeometry(new THREE.IcosahedronGeometry(2 + 3 * r(), 1)), cageMat);
      c.position.set(gauss(r) * 110, gauss(r) * 60, -40 - 180 * r());
      group.add(c); spinners.push({ o: c, w: new THREE.Vector3(r() - 0.5, r() - 0.5, r() - 0.5).multiplyScalar(0.6), drift: new THREE.Vector3(gauss(r), gauss(r), gauss(r)).multiplyScalar(0.8) });
    }
    // LIGHT FROM ABOVE: soft shafts through the haze, as the BBC's and BioVisions' cell interiors are lit
    const shaft = new THREE.ShaderMaterial({ transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide,
      vertexShader: 'varying vec2 vUv; void main() { vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
      fragmentShader: 'varying vec2 vUv; void main() { float a = smoothstep(0.0, 0.5, vUv.x) * smoothstep(1.0, 0.5, vUv.x) * smoothstep(0.0, 0.9, vUv.y); gl_FragColor = vec4(vec3(0.25, 0.55, 0.6) * a * 0.18, 1.0); }' });
    for (let i = 0; i < 6; i++) { const m = new THREE.Mesh(new THREE.PlaneGeometry(30 + 40 * r(), 520), shaft); m.position.set(-150 + 300 * r(), 40, -80 - 220 * r()); m.rotation.set(0, r() * Math.PI, 0.25 - 0.5 * r()); group.add(m); }
    // THE CROWD: the cytoplasm thick with molecules, specks at every depth
    const cp = [], cc = [];
    for (let i = 0; i < 9000; i++) {
      const v = new THREE.Vector3(gauss(r) * 160, gauss(r) * 110, -20 - 260 * r()); cp.push(v.x, v.y, v.z);
      const t = r(), b = 0.15 + 0.35 * r(); cc.push((t < 0.33 ? 1 : 0.4) * b, (t > 0.33 && t < 0.66 ? 1 : 0.5) * b, (t > 0.66 ? 1 : 0.6) * b);
    }
    const crowd = specks(cp, cc, 1.3); group.add(crowd); spinners.push({ o: crowd, w: new THREE.Vector3(0, 0.004, 0), drift: new THREE.Vector3() });
  }
  let last = 0;
  return {
    preset, name: P.name, caption: P.caption, legend: P.legend, scale: P.scale, floor: P.floor,
    fog: new THREE.FogExp2(P.fog[0], P.fog[1]), background: new THREE.Color(P.background), group,
    /** t seconds; phi the limbic field (0..1): the pulses faster and brighter, the motors quicker */
    update(t, phi = 0.5) {
      const dt = Math.min(0.1, last ? t - last : 0); last = t;
      for (const m of mats) if (m?.uniforms) { if (m.uniforms.uTime) m.uniforms.uTime.value = t; if (m.uniforms.uPhi) m.uniforms.uPhi.value = phi; }
      for (const mv of movers) mv.step(dt, 0.6 + 1.2 * phi, t);
      for (const s of spinners) { s.o.rotation.x += s.w.x * dt; s.o.rotation.y += s.w.y * dt; s.o.rotation.z += s.w.z * dt; s.o.position.addScaledVector(s.drift, dt); }
    },
    dispose() { group.traverse(o => { o.geometry?.dispose?.(); }); },
  };
}

/** The rule in small, for a dome's hologram: nodes in a ball, each joined to its nearest (polylines, unit size). */
export function holo(preset = 'cell', seed = 3) {
  const r = rng(seed), nodes = Array.from({ length: preset === 'web' ? 60 : 90 }, () => new THREE.Vector3(gauss(r), gauss(r) * 0.8, gauss(r)).multiplyScalar(0.5));
  return network(nodes, 3, 0.6).map(([a, b]) => [nodes[a].toArray(), nodes[b].toArray()]);
}
