// thoughts3d.js: THE THOUGHTS IN THE BRAIN (thoughts.html; ISS-136, step 3's "later": the thoughts as points inside
// the real 3D brain). The author, 30 Nov: "these are my thoughts, right? and the ball looks like a brain". Every public
// thread of the chats (public/model/development.json) a point of light in the BodyParts3D brain, in the part its first
// concept is placed in, on the side its kind of thinking leans to (registry/thought-regions.yaml, carried into the
// data by devgraph). A part's place: the voyage's (voyage-body.js PLACES, the real centres) or the table's estimate.
// INTERPRETIVE: a memory palace, not where the thoughts happen. The brain's shape is sourced (CC BY 4.0). Not the
// explorer's glass brain (brain3d.js, ISS-052), which is a schematic of the limbic system.
// URL: ?find=voyage

import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { loadAnatomy, worldVertices, ANATOMY_CREDIT } from './anatomy3d.js';
import { PLACES } from './voyage-body.js';
import { conceptColours } from './graph-network.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const BRAIN_PARTS = ['brain', 'cerebellum', 'brainstem', 'left postcentral gyrus', 'right postcentral gyrus', 'left precentral gyrus',
  'right precentral gyrus', 'left hippocampus', 'right hippocampus'];
const CENTRE = new THREE.Vector3(0, 1.626, -0.032);
const FATE = { implemented: 'BUILT', queued: 'QUEUED', parked: 'PARKED', discarded: 'A DEAD END' };

function seeded(seed) {
  let s = seed >>> 0;
  return () => ((s = (s * 1664525 + 1013904223) >>> 0) / 4294967296);
}

/** Where each thread goes: [{ thread, concept, region, part, side, anchor, xyz }], from the data and the table. A
 *  concept on both sides shares its threads between them in turn; x is to the body's left. Pure. */
export function thoughtPoints(data) {
  const table = data.regions ?? {};
  const ideas = data.nodes.filter(n => n.kind === 'idea');
  const regionOf = c => table.concepts?.[c] ?? null;
  const partsOf = r => Object.entries(table.parts?.[r] ?? {});
  const partOf = c => {
    const ps = partsOf(regionOf(c));
    const want = table.part_of?.[c];
    return ps.some(([k]) => k === want) ? want : ps[0]?.[0] ?? null;
  };
  const turn = new Map();
  const sideOf = c => {
    const s = table.sides?.[c];
    if (s === 'left') return 'L';
    if (s === 'right') return 'R';
    const k = turn.get(c) ?? 0;
    turn.set(c, k + 1);
    return k % 2 ? 'R' : 'L';
  };
  // a part's anchor on a side: the voyage's place (moved to that side) or the table's estimate
  const anchor = (r, part, side) => {
    const info = table.parts?.[r]?.[part] ?? {};
    const base = info.place && PLACES[info.place] ? PLACES[info.place].p : info.xyz ?? [CENTRE.x, CENTRE.y, CENTRE.z];
    const sign = side === 'L' ? 1 : -1;
    const x = Math.abs(base[0]) < 0.01 ? sign * 0.012 : sign * Math.abs(base[0]);
    return [x, base[1], base[2]];
  };
  const size = new Map();
  const out = [];
  for (const t of ideas) {
    const c = (t.concepts ?? [])[0];
    const r = regionOf(c);
    if (!r) continue;
    const part = partOf(c), side = sideOf(c);
    const key = `${r}|${part}|${side}`;
    size.set(key, (size.get(key) ?? 0) + 1);
    out.push({ thread: t, concept: c, region: r, part, side, key, anchor: anchor(r, part, side) });
  }
  // scattered round the anchor in a little sphere that grows with how many; the same place every time
  const rand = seeded(1130);
  for (const p of out) {
    const rad = 0.003 + 0.0022 * Math.cbrt(size.get(p.key));
    let v;
    do { v = [rand() * 2 - 1, rand() * 2 - 1, rand() * 2 - 1]; } while (v[0] ** 2 + v[1] ** 2 + v[2] ** 2 > 1);
    p.xyz = [p.anchor[0] + v[0] * rad, p.anchor[1] + v[1] * rad, p.anchor[2] + v[2] * rad];
  }
  return out;
}

async function main() {
  const data = await (await fetch('./model/development.json')).json();
  const points = thoughtPoints(data);
  const { colour } = conceptColours(data.nodes.filter(n => n.kind === 'idea'));
  const table = data.regions ?? {};

  const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
  renderer.setPixelRatio(Math.min(2, devicePixelRatio));
  renderer.setSize(innerWidth, innerHeight);
  $('b3-view').appendChild(renderer.domElement);
  const scene = new THREE.Scene();
  scene.background = new THREE.Color('#000000');
  const camera = new THREE.PerspectiveCamera(38, innerWidth / innerHeight, 0.005, 10);
  camera.position.copy(CENTRE).add(new THREE.Vector3(0.24, 0.07, 0.24));
  const controls = new OrbitControls(camera, renderer.domElement);
  controls.target.copy(CENTRE);
  controls.enableDamping = true;
  controls.autoRotate = true;
  controls.autoRotateSpeed = 0.6;
  controls.minDistance = 0.08;
  controls.maxDistance = 0.9;
  scene.add(new THREE.AmbientLight('#ffffff', 0.7));
  const key = new THREE.DirectionalLight('#ffffff', 1.2);
  key.position.set(0.5, 2.5, 0.8);
  scene.add(key);

  // the brain: glass, its edges faintly drawn
  loadAnatomy().then(({ parts }) => {
    for (const name of BRAIN_PARTS) {
      const src = parts[name];
      if (!src) continue;
      // the GLB's positions are quantized under a node transform: rebuilt in world space (metres)
      const geo = new THREE.BufferGeometry();
      geo.setAttribute('position', new THREE.BufferAttribute(worldVertices(src), 3));
      if (src.geometry.index) geo.setIndex(src.geometry.index.clone());
      geo.computeVertexNormals();
      const main = name === 'brain';
      scene.add(new THREE.Mesh(geo, new THREE.MeshStandardMaterial({ color: main ? '#9fb4ff' : '#c9a8ff', transparent: true, opacity: main ? 0.08 : 0.14,
        depthWrite: false, side: THREE.DoubleSide, roughness: 0.4 })));
      scene.add(new THREE.LineSegments(new THREE.EdgesGeometry(geo, 28), new THREE.LineBasicMaterial({ color: '#5ee7ff', transparent: true, opacity: main ? 0.05 : 0.14 })));
    }
    window.thoughts3d.anatomy = true;
  }).catch(e => { $('b3-credit').textContent = `the brain could not load: ${e.message}`; });
  $('b3-credit').textContent = ANATOMY_CREDIT;

  // the thoughts: points of light, coloured by their concept
  const disc = (() => {
    const c = document.createElement('canvas');
    c.width = c.height = 64;
    const g = c.getContext('2d'), grd = g.createRadialGradient(32, 32, 0, 32, 32, 32);
    grd.addColorStop(0, 'rgba(255,255,255,1)'); grd.addColorStop(0.35, 'rgba(255,255,255,.8)'); grd.addColorStop(1, 'rgba(255,255,255,0)');
    g.fillStyle = grd; g.fillRect(0, 0, 64, 64);
    return new THREE.CanvasTexture(c);
  })();
  const pos = new Float32Array(points.length * 3), col = new Float32Array(points.length * 3);
  const base = points.map(p => new THREE.Color(colour(p.concept)));
  points.forEach((p, i) => { pos.set(p.xyz, i * 3); col.set(base[i].toArray(), i * 3); });
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  geo.setAttribute('color', new THREE.BufferAttribute(col, 3));
  const mat = new THREE.PointsMaterial({ size: 0.005, map: disc, vertexColors: true, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending });
  const cloud = new THREE.Points(geo, mat);
  scene.add(cloud);
  const ring = new THREE.Mesh(new THREE.RingGeometry(0.0035, 0.0045, 24), new THREE.MeshBasicMaterial({ color: '#ffd166', side: THREE.DoubleSide, depthTest: false }));
  ring.visible = false;
  scene.add(ring);

  // the parts' names, over their anchors
  const anchors = new Map();
  for (const p of points) {
    if (!anchors.has(p.key)) anchors.set(p.key, { ...p, n: 0 });
    anchors.get(p.key).n++;
  }
  const labels = [...anchors.values()].map(a => {
    const el = document.createElement('span');
    const info = table.parts?.[a.region]?.[a.part] ?? {};
    el.textContent = `${a.side === 'L' ? 'L ' : 'R '}${(info.name ?? a.part).toLowerCase()} · ${a.n}`;
    $('b3-labels').appendChild(el);
    return { el, at: new THREE.Vector3(...a.anchor), region: a.region };
  });

  // the regions: shown or hidden; the search lights its threads and dims the rest
  const regions = Object.entries(table.regions ?? {});
  const shown = new Set(regions.map(([k]) => k));
  const counts = points.reduce((m, p) => ((m[p.region] = (m[p.region] ?? 0) + 1), m), {});
  $('b3-regions').innerHTML = regions.map(([k, r]) => `<label><input type="checkbox" data-region="${k}" checked /> ${r.name} · ${counts[k] ?? 0}</label>`).join('');
  let hits = new Set();
  const paint = () => {
    const find = $('b3-find').value.trim().toLowerCase();
    hits = new Set();
    points.forEach((p, i) => {
      const t = p.thread;
      const on = shown.has(p.region);
      const hit = Boolean(find) && on && `${t.label} ${t.title ?? ''} ${(t.concepts ?? []).join(' ')}`.toLowerCase().includes(find);
      if (hit) hits.add(i);
      const c = on ? (find && !hit ? base[i].clone().multiplyScalar(0.12) : base[i]) : new THREE.Color(0, 0, 0);
      col.set(c.toArray(), i * 3);
    });
    geo.attributes.color.needsUpdate = true;
    $('b3-count').textContent = find ? `${hits.size} found` : `${points.filter(p => shown.has(p.region)).length} thoughts shown, of ${points.length}`;
    labels.forEach(l => { l.el.hidden = !$('b3-names').checked || !shown.has(l.region); });
  };
  document.querySelectorAll('[data-region]').forEach(b => b.addEventListener('change', () => { b.checked ? shown.add(b.dataset.region) : shown.delete(b.dataset.region); paint(); }));
  $('b3-find').addEventListener('input', () => { clearTimeout(paint.t); paint.t = setTimeout(paint, 200); });
  $('b3-names').addEventListener('change', paint);
  $('b3-turn').addEventListener('change', () => { controls.autoRotate = $('b3-turn').checked; });
  if (params.get('find')) $('b3-find').value = params.get('find');
  paint();

  // pointing and clicking: the nearest shown light under the pointer
  const ray = new THREE.Raycaster();
  ray.params.Points.threshold = 0.0025;
  const mouse = new THREE.Vector2();
  const pick = ev => {
    mouse.set((ev.clientX / innerWidth) * 2 - 1, -(ev.clientY / innerHeight) * 2 + 1);
    ray.setFromCamera(mouse, camera);
    const hit = ray.intersectObject(cloud).filter(h => shown.has(points[h.index].region)).sort((a, b) => a.distanceToRay - b.distanceToRay)[0];
    return hit ? hit.index : -1;
  };
  renderer.domElement.addEventListener('pointermove', ev => {
    const i = pick(ev);
    const tip = $('b3-tip');
    if (i < 0) { tip.style.display = 'none'; return; }
    tip.style.display = 'block';
    tip.style.left = `${ev.clientX + 12}px`;
    tip.style.top = `${ev.clientY + 12}px`;
    tip.textContent = `${points[i].thread.label} (${points[i].concept})`;
  });
  const show = i => {
    const p = points[i], t = p.thread, info = table.parts?.[p.region]?.[p.part] ?? {}, reg = table.regions?.[p.region] ?? {};
    ring.visible = true;
    ring.position.set(...p.xyz);
    $('b3-node').innerHTML = `<h2>${esc(t.label)}</h2><p><span class="b3-tag" style="background:${colour(p.concept)}">${FATE[t.fate] ?? t.fate}</span> ${esc(p.concept)}</p>`
      + `<p>${esc(t.title ?? '')}</p>`
      + `<p>${p.side === 'L' ? 'left' : 'right'} ${esc((info.name ?? p.part).toLowerCase())}, in ${esc(reg.name ?? p.region)}: ${esc(info.does ?? '')}</p>`
      + `<p><a href="./graph.html?chat=${t.chat}">THE CHAT ▸</a>${info.place ? ` · <a href="./voyage.html?from=heart&to=${encodeURIComponent(info.place)}">FLY THERE ▸</a>` : ''}</p>`;
    window.thoughts3d.selected = t.id;
  };
  renderer.domElement.addEventListener('click', ev => { const i = pick(ev); if (i >= 0) show(i); });

  addEventListener('resize', () => {
    camera.aspect = innerWidth / innerHeight;
    camera.updateProjectionMatrix();
    renderer.setSize(innerWidth, innerHeight);
  });
  const v = new THREE.Vector3();
  const clock = new THREE.Clock();
  renderer.setAnimationLoop(() => {
    mat.size = 0.005 * (1 + 0.12 * Math.sin(clock.getElapsedTime() * 1.3));
    if (ring.visible) ring.lookAt(camera.position);
    controls.update();
    renderer.render(scene, camera);
    for (const l of labels) {
      if (l.el.hidden) continue;
      v.copy(l.at).project(camera);
      l.el.style.display = v.z < 1 ? '' : 'none';
      l.el.style.left = `${(v.x * 0.5 + 0.5) * innerWidth}px`;
      l.el.style.top = `${(-v.y * 0.5 + 0.5) * innerHeight}px`;
    }
  });
  window.thoughts3d = { ready: true, anatomy: false, points: points.length, parts: anchors.size, selected: null, controls,
    sides: points.reduce((m, p) => ((m[p.side] = (m[p.side] ?? 0) + 1), m), {}), get hits() { return hits.size; },
    show: id => { const i = points.findIndex(p => p.thread.id === id); if (i >= 0) show(i); return i; } };
}

function esc(s) { return String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c])); }

main();
