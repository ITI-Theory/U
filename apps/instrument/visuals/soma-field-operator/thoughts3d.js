// thoughts3d.js: THE THOUGHTS AND THE THEORY IN THE BRAIN (thoughts.html; ISS-136). The author, 30 Nov: "these are my
// thoughts, right? and the ball looks like a brain", then "the chats are a subset of T-T ... will you do this for
// all?". Two layers in the BodyParts3D brain. THE THOUGHTS: every public thread of the chats (public/model/
// development.json) a point of light, in the part its first topic is placed in, on the side its kind of thinking
// leans to. THE THEORY: every claim of the model (public/model/claims.json) a ring, coloured by its evidence, placed by
// the first rule that holds (registry/thought-regions.yaml, carried into development.json by devgraph): the place the
// claim names, the brain regions of the BRECVEMA mechanism it names (Juslin 2013), or its paper's subject (a guess).
// A part's place: the voyage's (voyage-body.js PLACES, the real centres) or the table's estimate. INTERPRETIVE: a
// memory palace, not where the thoughts happen. Not the explorer's glass brain (brain3d.js, ISS-052).
// URL: ?find=limbic&layer=theory

import * as THREE from 'three';
import { thoughtCardHtml, wireThoughtCard, injectThoughtCardStyles } from './thought-card.js';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { loadAnatomy, worldVertices, ANATOMY_CREDIT } from './anatomy3d.js';
import { PLACES } from './voyage-body.js';
import { topicColours } from './graph-network.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const BRAIN_PARTS = ['brain', 'cerebellum', 'brainstem', 'left postcentral gyrus', 'right postcentral gyrus', 'left precentral gyrus',
  'right precentral gyrus', 'left hippocampus', 'right hippocampus'];
const CENTRE = [0, 1.626, -0.032];
const FATE = { implemented: 'BUILT', queued: 'QUEUED', parked: 'PARKED', discarded: 'A DEAD END' };
// a claim's evidence: kernel-verified, open, derived under assumptions, refuted
export const EVIDENCE = { verified: '#56f0a2', open: '#ffd166', assumed: '#4d9bff', refuted: '#ff4d6d' };
export const evidenceOf = state => (state.startsWith('kernel-verified') ? 'verified' : state.startsWith('refuted') ? 'refuted'
  : state.startsWith('derived') ? 'assumed' : 'open');

function seeded(seed) {
  let s = seed >>> 0;
  return () => ((s = (s * 1664525 + 1013904223) >>> 0) / 4294967296);
}

/** A part's anchor on a side: the voyage's place (moved to that side) or the table's estimate; x to the body's left. */
function anchorOf(table, region, part, side) {
  const info = table.parts?.[region]?.[part] ?? {};
  const base = info.place && PLACES[info.place] ? PLACES[info.place].p : info.xyz ?? CENTRE;
  const sign = side === 'L' ? 1 : -1;
  return [Math.abs(base[0]) < 0.01 ? sign * 0.012 : sign * Math.abs(base[0]), base[1], base[2]];
}

/** Points scattered round their anchors, a little sphere each that grows with how many share it; the same every time. */
function scatter(points, seed, base = 0.003) {
  const size = new Map();
  for (const p of points) size.set(p.key, (size.get(p.key) ?? 0) + 1);
  const rand = seeded(seed);
  for (const p of points) {
    const rad = base + 0.0022 * Math.cbrt(size.get(p.key));
    let v;
    do { v = [rand() * 2 - 1, rand() * 2 - 1, rand() * 2 - 1]; } while (v[0] ** 2 + v[1] ** 2 + v[2] ** 2 > 1);
    p.xyz = [p.anchor[0] + v[0] * rad, p.anchor[1] + v[1] * rad, p.anchor[2] + v[2] * rad];
  }
  return points;
}

/** THE THOUGHTS: where each thread goes. A topic on both sides shares its threads between them in turn. Pure. */
export function thoughtPoints(data) {
  const table = data.regions ?? {};
  const regionOf = c => table.topics?.[c] ?? null;
  const partOf = c => {
    const ps = Object.keys(table.parts?.[regionOf(c)] ?? {});
    return ps.includes(table.part_of?.[c]) ? table.part_of[c] : ps[0] ?? null;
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
  const out = [];
  for (const t of data.nodes.filter(n => n.kind === 'idea')) {
    const c = (t.topics ?? [])[0];
    const region = regionOf(c);
    if (!region) continue;
    const part = partOf(c), side = sideOf(c);
    out.push({ layer: 'thoughts', thread: t, topic: c, region, part, side, key: `${region}|${part}|${side}`, anchor: anchorOf(table, region, part, side) });
  }
  return scatter(out, 1130);
}

/** THE THEORY: where each claim goes, by the first rule that holds: the place it names, the BRECVEMA mechanism it
 *  names (Juslin 2013), its paper or book. The sides alternate within a part. Pure. */
export function claimPoints(claims, table) {
  const rules = [...(table.named ?? []).map(r => ({ ...r, how: 'named' })), ...(table.mechanisms ?? []).map(r => ({ ...r, how: 'mechanism' }))]
    .map(r => ({ ...r, re: new RegExp(r.match, 'i') }));
  const turn = new Map();
  const out = [];
  for (const c of claims) {
    const rule = rules.find(r => r.re.test(c.text ?? ''));
    const [region, part] = rule ? [rule.region, rule.part] : table.modules?.[c.module] ?? [];
    if (!region || !table.parts?.[region]?.[part]) continue;
    const k = turn.get(`${region}|${part}`) ?? 0;
    turn.set(`${region}|${part}`, k + 1);
    const side = k % 2 ? 'R' : 'L';
    out.push({ layer: 'theory', claim: c, evidence: evidenceOf(c.state ?? ''), how: rule ? rule.how : 'paper', why: rule?.juslin ?? '',
      matched: rule?.match ?? '', region, part, side, key: `${region}|${part}|${side}`, anchor: anchorOf(table, region, part, side) });
  }
  return scatter(out, 2026, 0.004);
}

function sprite(ring) {
  const c = document.createElement('canvas');
  c.width = c.height = 64;
  const g = c.getContext('2d');
  if (ring) {
    g.strokeStyle = 'rgba(255,255,255,1)'; g.lineWidth = 9;
    g.beginPath(); g.arc(32, 32, 22, 0, 2 * Math.PI); g.stroke();
  } else {
    const grd = g.createRadialGradient(32, 32, 0, 32, 32, 32);
    grd.addColorStop(0, 'rgba(255,255,255,1)'); grd.addColorStop(0.35, 'rgba(255,255,255,.8)'); grd.addColorStop(1, 'rgba(255,255,255,0)');
    g.fillStyle = grd; g.fillRect(0, 0, 64, 64);
  }
  return new THREE.CanvasTexture(c);
}

async function main() {
  const [data, model] = await Promise.all([fetch('./model/development.json').then(r => r.json()), fetch('./model/claims.json').then(r => r.json())]);
  const table = data.regions ?? {};
  const { colour } = topicColours(data.nodes.filter(n => n.kind === 'idea'));
  const layers = { thoughts: thoughtPoints(data), theory: claimPoints(model.claims ?? [], table) };

  const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
  renderer.setPixelRatio(Math.min(2, devicePixelRatio));
  renderer.setSize(innerWidth, innerHeight);
  $('b3-view').appendChild(renderer.domElement);
  const scene = new THREE.Scene();
  scene.background = new THREE.Color('#000000');
  const centre = new THREE.Vector3(...CENTRE);
  const camera = new THREE.PerspectiveCamera(38, innerWidth / innerHeight, 0.005, 10);
  camera.position.copy(centre).add(new THREE.Vector3(0.24, 0.07, 0.24));
  const controls = new OrbitControls(camera, renderer.domElement);
  controls.target.copy(centre);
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

  // the two layers: a cloud each, coloured by topic (the thoughts) or by evidence (the theory)
  const baseColour = p => new THREE.Color(p.layer === 'thoughts' ? colour(p.topic) : EVIDENCE[p.evidence]);
  const clouds = {};
  for (const [name, points] of Object.entries(layers)) {
    const pos = new Float32Array(points.length * 3), col = new Float32Array(points.length * 3);
    const base = points.map(baseColour);
    points.forEach((p, i) => { pos.set(p.xyz, i * 3); col.set(base[i].toArray(), i * 3); });
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    geo.setAttribute('color', new THREE.BufferAttribute(col, 3));
    const size = name === 'thoughts' ? 0.005 : 0.0042;
    const mat = new THREE.PointsMaterial({ size, map: sprite(name === 'theory'), vertexColors: true, transparent: true, depthWrite: false,
      blending: THREE.AdditiveBlending });
    const cloud = new THREE.Points(geo, mat);
    scene.add(cloud);
    clouds[name] = { points, base, col, geo, mat, cloud, size };
  }
  const ring = new THREE.Mesh(new THREE.RingGeometry(0.0035, 0.0045, 24), new THREE.MeshBasicMaterial({ color: '#ffd166', side: THREE.DoubleSide, depthTest: false }));
  ring.visible = false;
  scene.add(ring);

  // the parts' names over their anchors, with how many thoughts and claims are there
  const anchors = new Map();
  for (const p of [...layers.thoughts, ...layers.theory]) {
    if (!anchors.has(p.key)) anchors.set(p.key, { ...p, thoughts: 0, theory: 0 });
    anchors.get(p.key)[p.layer]++;
  }
  const labels = [...anchors.values()].map(a => {
    const el = document.createElement('span');
    const info = table.parts?.[a.region]?.[a.part] ?? {};
    $('b3-labels').appendChild(el);
    return { el, a, name: `${a.side === 'L' ? 'L ' : 'R '}${(info.name ?? a.part).toLowerCase()}`, at: new THREE.Vector3(...a.anchor), region: a.region };
  });

  // the layers and regions shown; the search lights what it finds and dims the rest
  const regions = Object.entries(table.regions ?? {});
  const shown = new Set(regions.map(([k]) => k));
  const on = () => ({ thoughts: $('b3-layer-thoughts').checked, theory: $('b3-layer-theory').checked });
  const counts = [...layers.thoughts, ...layers.theory].reduce((m, p) => ((m[p.region] = (m[p.region] ?? 0) + 1), m), {});
  $('b3-regions').innerHTML = regions.map(([k, r]) => `<label><input type="checkbox" data-region="${k}" checked /> ${r.name} · ${counts[k] ?? 0}</label>`).join('');
  const textOf = p => (p.layer === 'thoughts' ? `${p.thread.label} ${p.thread.title ?? ''} ${(p.thread.topics ?? []).join(' ')}` : `${p.claim.id} ${p.claim.text} ${p.claim.module}`);
  let hits = 0;
  const paint = () => {
    const find = $('b3-find').value.trim().toLowerCase();
    const layerOn = on();
    hits = 0;
    for (const [name, L] of Object.entries(clouds)) {
      L.cloud.visible = layerOn[name];
      L.points.forEach((p, i) => {
        const visible = layerOn[name] && shown.has(p.region);
        const hit = visible && Boolean(find) && textOf(p).toLowerCase().includes(find);
        if (hit) hits++;
        const c = visible ? (find && !hit ? L.base[i].clone().multiplyScalar(0.1) : L.base[i]) : new THREE.Color(0, 0, 0);
        L.col.set(c.toArray(), i * 3);
      });
      L.geo.attributes.color.needsUpdate = true;
    }
    const nT = layerOn.thoughts ? layers.thoughts.filter(p => shown.has(p.region)).length : 0;
    const nC = layerOn.theory ? layers.theory.filter(p => shown.has(p.region)).length : 0;
    $('b3-count').textContent = find ? `${hits} found` : `${nT} thoughts and ${nC} claims shown`;
    for (const l of labels) {
      const parts = [layerOn.thoughts && l.a.thoughts ? `${l.a.thoughts} thoughts` : '', layerOn.theory && l.a.theory ? `${l.a.theory} claims` : ''].filter(Boolean);
      l.el.hidden = !$('b3-names').checked || !shown.has(l.region) || !parts.length;
      l.el.textContent = `${l.name} · ${parts.join(', ')}`;
    }
  };
  document.querySelectorAll('[data-region]').forEach(b => b.addEventListener('change', () => { b.checked ? shown.add(b.dataset.region) : shown.delete(b.dataset.region); paint(); }));
  for (const id of ['b3-layer-thoughts', 'b3-layer-theory', 'b3-names']) $(id).addEventListener('change', paint);
  $('b3-find').addEventListener('input', () => { clearTimeout(paint.t); paint.t = setTimeout(paint, 200); });
  $('b3-turn').addEventListener('change', () => { controls.autoRotate = $('b3-turn').checked; });
  if (params.get('find')) $('b3-find').value = params.get('find');
  if (params.get('layer') === 'theory') $('b3-layer-thoughts').checked = false;
  if (params.get('layer') === 'thoughts') $('b3-layer-theory').checked = false;
  paint();

  // pointing and clicking: the nearest shown light under the pointer, either layer
  const ray = new THREE.Raycaster();
  ray.params.Points.threshold = 0.0025;
  const mouse = new THREE.Vector2();
  const pick = ev => {
    mouse.set((ev.clientX / innerWidth) * 2 - 1, -(ev.clientY / innerHeight) * 2 + 1);
    ray.setFromCamera(mouse, camera);
    const found = [];
    for (const L of Object.values(clouds)) {
      if (!L.cloud.visible) continue;
      for (const h of ray.intersectObject(L.cloud)) if (shown.has(L.points[h.index].region)) found.push({ p: L.points[h.index], d: h.distanceToRay });
    }
    return found.sort((a, b) => a.d - b.d)[0]?.p ?? null;
  };
  renderer.domElement.addEventListener('pointermove', ev => {
    const p = pick(ev);
    const tip = $('b3-tip');
    if (!p) { tip.style.display = 'none'; return; }
    tip.style.display = 'block';
    tip.style.left = `${ev.clientX + 12}px`;
    tip.style.top = `${ev.clientY + 12}px`;
    tip.textContent = p.layer === 'thoughts' ? `${p.thread.label} (${p.topic})` : `${p.claim.id} (${p.evidence})`;
  });
  const where = p => {
    const info = table.parts?.[p.region]?.[p.part] ?? {}, reg = table.regions?.[p.region] ?? {};
    return { info, text: `${p.side === 'L' ? 'left' : 'right'} ${esc((info.name ?? p.part).toLowerCase())}, in ${esc(reg.name ?? p.region)}: ${esc(info.does ?? '')}` };
  };
  const show = p => {
    ring.visible = true;
    ring.position.set(...p.xyz);
    const { info, text } = where(p);
    const fly = info.place ? ` · <a href="./voyage.html?from=heart&to=${encodeURIComponent(info.place)}">FLY THERE ▸</a>` : '';
    if (p.layer === 'thoughts') {
      const t = p.thread;
      // the one thought card (ISS-149, thought-card.js): what was said and where in the chat, beside where it sits here
      injectThoughtCardStyles();
      $('b3-node').innerHTML = thoughtCardHtml(t, { where: p.topic }) + `<p>${text}</p><p><a href="./graph.html?chat=${t.chat}">THE CHAT IN THE GRAPH ▸</a>${fly}</p>`;
      wireThoughtCard($('b3-node'));
      window.thoughts3d.selected = t.id;
    } else {
      const c = p.claim;
      const why = p.how === 'named' ? `here because the claim names it ("${esc(p.matched.split('|')[0])}"): the theory's own place`
        : p.how === 'mechanism' ? `here because the claim names a BRECVEMA mechanism; its brain regions (Juslin 2013): ${esc(p.why)}`
          : `here by its paper or book (${esc(c.module.replace(/^TTLib\.(Papers\.|Chapters\.|Machine\.)?/, ''))}), a guess by subject`;
      $('b3-node').innerHTML = `<h2>${esc(c.id)}</h2><p><span class="b3-tag" style="background:${EVIDENCE[p.evidence]}">${esc(c.state)}</span> a claim · ${esc(c.module.replace(/^TTLib\.(Papers\.|Chapters\.|Machine\.)?/, ''))}</p>`
        + `<p>${esc(c.text)}</p><p>${text}</p><p><i>${why}</i></p><p>${fly.replace(' · ', '')}</p>`
        + `<p><a href="./index.html?screen=usc&claim=${encodeURIComponent(c.id)}">ITS PAPER, ITS ISSUES, ITS CHATS (THE USC SCREEN) ▸</a></p>`;
      window.thoughts3d.selected = c.id;
    }
  };
  renderer.domElement.addEventListener('click', ev => { const p = pick(ev); if (p) show(p); });

  addEventListener('resize', () => {
    camera.aspect = innerWidth / innerHeight;
    camera.updateProjectionMatrix();
    renderer.setSize(innerWidth, innerHeight);
  });
  const v = new THREE.Vector3();
  const clock = new THREE.Clock();
  renderer.setAnimationLoop(() => {
    const s = clock.getElapsedTime();
    clouds.thoughts.mat.size = clouds.thoughts.size * (1 + 0.12 * Math.sin(s * 1.3));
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
  const all = [...layers.thoughts, ...layers.theory];
  window.thoughts3d = { ready: true, anatomy: false, points: layers.thoughts.length, claims: layers.theory.length, parts: anchors.size, selected: null, controls,
    sides: layers.thoughts.reduce((m, p) => ((m[p.side] = (m[p.side] ?? 0) + 1), m), {}),
    how: layers.theory.reduce((m, p) => ((m[p.how] = (m[p.how] ?? 0) + 1), m), {}),
    evidence: layers.theory.reduce((m, p) => ((m[p.evidence] = (m[p.evidence] ?? 0) + 1), m), {}),
    get hits() { return hits; },
    show: id => { const p = all.find(q => (q.thread?.id ?? q.claim?.id) === id); if (p) show(p); return p ? p.part : null; } };
}

function esc(s) { return String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c])); }

main();
